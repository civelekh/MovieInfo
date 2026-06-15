// Favorites Screen — shows only favorited media items with search.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/media_provider.dart';
import '../models/media_item.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<MediaProvider>();
      provider.clearFilters();
      provider.loadFavorites();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Consumer<MediaProvider>(
              builder: (ctx, provider, _) => Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.secondary.withAlpha(30),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: AppTheme.secondary.withAlpha(80)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.favorite,
                          color: AppTheme.secondary, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        provider.totalFavorites.toString(),
                        style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Consumer<MediaProvider>(
              builder: (ctx, provider, _) => AppSearchBar(
                controller: _searchController,
                hint: 'Search favorites…',
                onChanged: provider.setSearchQuery,
              ),
            ),
          ),
          // ── List ────────────────────────────────────────────────────────
          Expanded(
            child: Consumer<MediaProvider>(
              builder: (ctx, provider, _) {
                if (provider.isLoading) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: AppTheme.secondary));
                }
                final items = provider.displayedItems;
                if (items.isEmpty) {
                  return EmptyState(
                    emoji: '❤️',
                    title: provider.searchQuery.isNotEmpty
                        ? 'No results found'
                        : 'No Favorites Yet',
                    subtitle: provider.searchQuery.isNotEmpty
                        ? 'Try a different search term'
                        : 'Tap the ❤️ on any item to add it here',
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
      onTap: () =>
          Navigator.pushNamed(context, '/detail', arguments: item).then(
        (_) {
          provider.clearFilters();
          provider.loadFavorites();
        },
      ),
      onEdit: () =>
          Navigator.pushNamed(context, '/edit', arguments: item).then(
        (_) {
          provider.clearFilters();
          provider.loadFavorites();
        },
      ),
      onDelete: () async {
        final confirmed =
            await showDeleteConfirmDialog(context, item.title);
        if (confirmed && context.mounted) {
          await provider.removeMedia(item.id!);
        }
      },
      onToggleFavorite: () async {
        await provider.toggleFavorite(item);
        // Reload favorites since the item may no longer be in the list
        provider.loadFavorites();
      },
    );
  }
}
