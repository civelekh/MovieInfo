// Statistics Screen — visual overview of the collection.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/media_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MediaProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: Consumer<MediaProvider>(
        builder: (ctx, provider, _) {
          if (provider.isLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppTheme.primary));
          }

          final total =
              provider.totalMovies + provider.totalTvShows;
          final watchedPct = total == 0
              ? 0.0
              : provider.totalWatched / total;
          final favPct = total == 0
              ? 0.0
              : provider.totalFavorites / total;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // ── Overview grid ───────────────────────────────────────────
              const _SectionHeader('Overview'),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  StatCard(
                    label: 'Total Items',
                    value: total.toString(),
                    icon: Icons.movie_filter_outlined,
                    color: AppTheme.primary,
                  ),
                  StatCard(
                    label: 'Movies',
                    value: provider.totalMovies.toString(),
                    icon: Icons.local_movies_outlined,
                    color: const Color(0xFF9C59FF),
                  ),
                  StatCard(
                    label: 'TV Shows',
                    value: provider.totalTvShows.toString(),
                    icon: Icons.live_tv_outlined,
                    color: AppTheme.secondary,
                  ),
                  StatCard(
                    label: 'Favorites',
                    value: provider.totalFavorites.toString(),
                    icon: Icons.favorite_outline,
                    color: const Color(0xFFFF4757),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ── Watch progress ──────────────────────────────────────────
              const _SectionHeader('Watch Progress'),
              const SizedBox(height: 12),
              _ProgressCard(
                title: 'Watched',
                watched: provider.totalWatched,
                total: total,
                percent: watchedPct,
                watchedColor: AppTheme.accent,
                unwatchedColor: AppTheme.divider,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Watched',
                      value: provider.totalWatched.toString(),
                      icon: Icons.check_circle_outline,
                      color: AppTheme.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Unwatched',
                      value: provider.totalUnwatched.toString(),
                      icon: Icons.radio_button_unchecked,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ── Favorites progress ──────────────────────────────────────
              const _SectionHeader('Favorites Rate'),
              const SizedBox(height: 12),
              _ProgressCard(
                title: 'Favorited',
                watched: provider.totalFavorites,
                total: total,
                percent: favPct,
                watchedColor: AppTheme.secondary,
                unwatchedColor: AppTheme.divider,
              ),
              const SizedBox(height: 28),

              // ── Genre breakdown ─────────────────────────────────────────
              if (provider.allItems.isNotEmpty) ...[
                const _SectionHeader('Genre Breakdown'),
                const SizedBox(height: 12),
                _GenreBreakdown(items: provider.allItems
                    .map((i) => i.genre)
                    .toList()),
                const SizedBox(height: 32),
              ],
            ],
          );
        },
      ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final String title;
  final int watched;
  final int total;
  final double percent;
  final Color watchedColor;
  final Color unwatchedColor;

  const _ProgressCard({
    required this.title,
    required this.watched,
    required this.total,
    required this.percent,
    required this.watchedColor,
    required this.unwatchedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$watched / $total $title',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(percent * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  color: watchedColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent.isNaN ? 0 : percent,
              backgroundColor: unwatchedColor,
              valueColor: AlwaysStoppedAnimation(watchedColor),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

class _GenreBreakdown extends StatelessWidget {
  final List<String> items;
  const _GenreBreakdown({required this.items});

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final g in items) {
      counts[g] = (counts[g] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: sorted.map((e) {
        final pct = e.value / items.length;
        final color = AppTheme.genreColor(e.key);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                          color: color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text(e.key,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13)),
                  ]),
                  Text(
                    '${e.value}',
                    style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct,
                  backgroundColor: color.withAlpha(30),
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 5,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
