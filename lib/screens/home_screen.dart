// Home Screen — shows summary stats and navigation cards.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/media_provider.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── App bar ─────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TV & Movie',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const Text(
                          'Movie Info',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Add button
                    _GradientFab(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/add').then(
                        (_) => context.read<MediaProvider>().loadAll(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Stats grid ──────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Consumer<MediaProvider>(
                  builder: (context, provider, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Collection',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.4,
                          children: [
                            _HomeStatCard(
                              label: 'Movies',
                              value: provider.totalMovies,
                              emoji: '🎬',
                              gradient: const [
                                Color(0xFF6C63FF),
                                Color(0xFF9C59FF)
                              ],
                            ),
                            _HomeStatCard(
                              label: 'TV Shows',
                              value: provider.totalTvShows,
                              emoji: '📺',
                              gradient: const [
                                Color(0xFFFF6584),
                                Color(0xFFFF8C69)
                              ],
                            ),
                            _HomeStatCard(
                              label: 'Favorites',
                              value: provider.totalFavorites,
                              emoji: '❤️',
                              gradient: const [
                                Color(0xFFFF4757),
                                Color(0xFFFF6B81)
                              ],
                            ),
                            _HomeStatCard(
                              label: 'Watched',
                              value: provider.totalWatched,
                              emoji: '✅',
                              gradient: const [
                                Color(0xFF43E97B),
                                Color(0xFF38F9D7)
                              ],
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // ── Navigation cards ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                child: const Text(
                  'Browse',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _NavCard(
                    emoji: '🎬',
                    title: 'Movies',
                    subtitle: 'Browse your movie collection',
                    gradient: const [Color(0xFF6C63FF), Color(0xFF9C59FF)],
                    onTap: () => Navigator.pushNamed(context, '/movies').then(
                        (_) => context.read<MediaProvider>().loadAll()),
                  ),
                  const SizedBox(height: 12),
                  _NavCard(
                    emoji: '📺',
                    title: 'TV Shows',
                    subtitle: 'Browse your TV series collection',
                    gradient: const [Color(0xFFFF6584), Color(0xFFFF8C69)],
                    onTap: () => Navigator.pushNamed(context, '/tvshows').then(
                        (_) => context.read<MediaProvider>().loadAll()),
                  ),
                  const SizedBox(height: 12),
                  _NavCard(
                    emoji: '❤️',
                    title: 'Favorites',
                    subtitle: 'Your most loved titles',
                    gradient: const [Color(0xFFFF4757), Color(0xFFFF6B81)],
                    onTap: () =>
                        Navigator.pushNamed(context, '/favorites').then(
                            (_) => context.read<MediaProvider>().loadAll()),
                  ),
                  const SizedBox(height: 12),
                  _NavCard(
                    emoji: '📊',
                    title: 'Statistics',
                    subtitle: 'View your collection insights',
                    gradient: const [Color(0xFF43E97B), Color(0xFF38F9D7)],
                    onTap: () =>
                        Navigator.pushNamed(context, '/statistics').then(
                            (_) => context.read<MediaProvider>().loadAll()),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _HomeStatCard extends StatelessWidget {
  final String label;
  final int value;
  final String emoji;
  final List<Color> gradient;

  const _HomeStatCard({
    required this.label,
    required this.value,
    required this.emoji,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withAlpha(200),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _NavCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.divider),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientFab extends StatelessWidget {
  final VoidCallback onPressed;
  const _GradientFab({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primary, Color(0xFF9C59FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 24),
      ),
    );
  }
}
