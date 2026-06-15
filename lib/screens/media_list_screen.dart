// Shared media list screen used by both Movies and TV Shows screens.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/media_provider.dart';
import '../models/media_item.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class MediaListScreen extends StatefulWidget {
  final String mediaType; // 'Movie' or 'TV Show'

  const MediaListScreen({super.key, required this.mediaType});

  @override
  State<MediaListScreen> createState() => _MediaListScreenState();
}

class _MediaListScreenState extends State<MediaListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<MediaProvider>();
      provider.clearFilters();
      if (widget.mediaType == 'Movie') {
        provider.loadMovies();
      } else {
        provider.loadTvShows();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get isMovie => widget.mediaType == 'Movie';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isMovie ? 'Movies' : 'TV Shows'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _AddButton(
              onTap: () => Navigator.pushNamed(
                context,
                '/add',
                arguments: widget.mediaType,
              ).then((_) {
                final p = context.read<MediaProvider>();
                if (isMovie) {
                  p.loadMovies();
                } else {
                  p.loadTvShows();
                }
              }),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search + filter bar ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                Consumer<MediaProvider>(
                  builder: (ctx, provider, _) => AppSearchBar(
                    controller: _searchController,
                    hint: 'Search ${isMovie ? "movies" : "TV shows"}…',
                    onChanged: provider.setSearchQuery,
                  ),
                ),
                const SizedBox(height: 10),
                // Genre filter chips
                Consumer<MediaProvider>(
                  builder: (ctx, provider, _) {
                    final genres = provider.availableGenres;
                    if (genres.length <= 1) return const SizedBox.shrink();
                    return SizedBox(
                      height: 34,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: genres.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final g = genres[i];
                          final selected = provider.filterGenre == g;
                          return GestureDetector(
                            onTap: () => provider.setFilterGenre(g),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppTheme.primary
                                    : AppTheme.bgCardLight,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: selected
                                      ? AppTheme.primary
                                      : AppTheme.divider,
                                ),
                              ),
                              child: Text(
                                g,
                                style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : AppTheme.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          // ── List ───────────────────────────────────────────────────────────
          Expanded(
            child: Consumer<MediaProvider>(
              builder: (ctx, provider, _) {
                if (provider.isLoading) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: AppTheme.primary));
                }
                final items = provider.displayedItems;
                if (items.isEmpty) {
                  return EmptyState(
                    emoji: isMovie ? '🎬' : '📺',
                    title: 'No ${isMovie ? "movies" : "TV shows"} found',
                    subtitle: provider.searchQuery.isNotEmpty
                        ? 'Try a different search term'
                        : 'Add your first ${isMovie ? "movie" : "TV show"}!',
                    action: provider.searchQuery.isEmpty
                        ? ElevatedButton.icon(
                            icon: const Icon(Icons.add),
                            label: Text(
                                'Add ${isMovie ? "Movie" : "TV Show"}'),
                            onPressed: () => Navigator.pushNamed(
                              context,
                              '/add',
                              arguments: widget.mediaType,
                            ).then((_) {
                              final p = context.read<MediaProvider>();
                              if (isMovie) {
                                p.loadMovies();
                              } else {
                                p.loadTvShows();
                              }
                            }),
                          )
                        : null,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                  itemCount: items.length,
                  itemBuilder: (_, i) =>
                      _buildCard(context, items[i], provider),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(
      BuildContext context, MediaItem item, MediaProvider provider) {
    return MediaCard(
      item: item,
      onTap: () => Navigator.pushNamed(context, '/detail', arguments: item)
          .then((_) {
        if (isMovie) {
          provider.loadMovies();
        } else {
          provider.loadTvShows();
        }
      }),
      onEdit: () => Navigator.pushNamed(context, '/edit', arguments: item)
          .then((_) {
        if (isMovie) {
          provider.loadMovies();
        } else {
          provider.loadTvShows();
        }
      }),
      onDelete: () async {
        final confirmed =
            await showDeleteConfirmDialog(context, item.title);
        if (confirmed && context.mounted) {
          final ok = await provider.removeMedia(item.id!);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(ok
                    ? '"${item.title}" deleted'
                    : 'Failed to delete'),
                backgroundColor:
                    ok ? AppTheme.bgCard : Colors.redAccent,
              ),
            );
          }
        }
      },
      onToggleFavorite: () => provider.toggleFavorite(item),
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primary, Color(0xFF9C59FF)],
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            Icon(Icons.add, color: Colors.white, size: 16),
            SizedBox(width: 4),
            Text('Add',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
