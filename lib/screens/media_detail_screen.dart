// Media Detail Screen — shows all info about a single item.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/media_provider.dart';
import '../models/media_item.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class MediaDetailScreen extends StatelessWidget {
  const MediaDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final item = ModalRoute.of(context)!.settings.arguments as MediaItem;
    final genreColor = AppTheme.genreColor(item.genre);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Sliver app bar with gradient ────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppTheme.bgDark,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Gradient backdrop
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          genreColor.withAlpha(80),
                          AppTheme.bgDark,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  // Big emoji
                  Center(
                    child: Text(
                      item.mediaType == 'Movie' ? '🎬' : '📺',
                      style: const TextStyle(fontSize: 80),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  item.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: item.isFavorite ? AppTheme.secondary : Colors.white70,
                ),
                tooltip: 'Toggle Favorite',
                onPressed: () async {
                  await context.read<MediaProvider>().toggleFavorite(item);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.white70),
                tooltip: 'Edit',
                onPressed: () {
                  Navigator.pushNamed(context, '/edit', arguments: item)
                      .then((_) => Navigator.pop(context));
                },
              ),
            ],
          ),

          // ── Content ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + type badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _Badge(
                        label: item.mediaType,
                        color: genreColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Info row
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      _InfoChip(
                          icon: Icons.category_outlined,
                          label: item.genre,
                          color: genreColor),
                      _InfoChip(
                          icon: Icons.calendar_today_outlined,
                          label: item.releaseYear.toString(),
                          color: AppTheme.primary),
                      _InfoChip(
                          icon: Icons.star,
                          label: '${item.rating}/10',
                          color: AppTheme.gold),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Status badges
                  Row(
                    children: [
                      _StatusCard(
                        icon: item.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        label: item.isFavorite ? 'Favorite' : 'Not Favorite',
                        color: item.isFavorite
                            ? AppTheme.secondary
                            : AppTheme.textMuted,
                      ),
                      const SizedBox(width: 12),
                      _StatusCard(
                        icon: item.isWatched
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        label: item.isWatched ? 'Watched' : 'Unwatched',
                        color: item.isWatched
                            ? AppTheme.accent
                            : AppTheme.textMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Description
                  const Text(
                    'Description',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.divider),
                    ),
                    child: Text(
                      item.description,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Timestamps
                  _TimestampRow(label: 'Added', value: _formatDate(item.createdAt)),
                  if (item.updatedAt != null)
                    _TimestampRow(
                        label: 'Updated', value: _formatDate(item.updatedAt!)),

                  const SizedBox(height: 32),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                          onPressed: () {
                            Navigator.pushNamed(context, '/edit',
                                    arguments: item)
                                .then((_) => Navigator.pop(context));
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Delete'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                          ),
                          onPressed: () async {
                            final confirmed = await showDeleteConfirmDialog(
                                context, item.title);
                            if (confirmed && context.mounted) {
                              final ok = await context
                                  .read<MediaProvider>()
                                  .removeMedia(item.id!);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(ok
                                        ? 'Deleted'
                                        : 'Failed to delete'),
                                  ),
                                );
                                if (ok) Navigator.pop(context);
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return iso;
    }
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _StatusCard(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _TimestampRow extends StatelessWidget {
  final String label;
  final String value;
  const _TimestampRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600),
          ),
          Text(value,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}
