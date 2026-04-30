import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/providers/routines_provider.dart';
import '../../data/models/routine_model.dart';
import '../widgets/xp_progress_bar.dart';
import '../widgets/streak_card.dart';
import '../widgets/routine_card.dart';

class RoutinesDashboardScreen extends ConsumerWidget {
  const RoutinesDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final routinesAsync = ref.watch(routinesNotifierProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final now = DateTime.now();
    final dateLabel = DateFormat('EEEE d MMM', 'fr_FR').format(now);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: profileAsync.when(
                  loading: () => _buildHeaderSkeleton(theme),
                  error: (_, __) => const SizedBox(),
                  data: (profile) => _buildHeader(theme, profile, dateLabel),
                ),
              ),
            ),

            // ── XP Bar ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: profileAsync.when(
                loading: () => const SizedBox(height: 80),
                error: (_, __) => const SizedBox(),
                data: (profile) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: XpProgressBar(
                    level: profile['level'] as int,
                    xp: profile['xp'] as int,
                    xpToNext: profile['xp_to_next'] as int,
                  ),
                ),
              ),
            ),

            // ── Streak Card ────────────────────────────────────
            SliverToBoxAdapter(
              child: profileAsync.when(
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
                data: (profile) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: StreakCard(
                    streakDays: profile['streak_days'] as int,
                    longestStreak: profile['longest_streak'] as int,
                  ),
                ),
              ),
            ),

            // ── Section titre routines ─────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Aujourd\'hui', style: theme.textTheme.titleLarge),
                    routinesAsync.when(
                      loading: () => const SizedBox(),
                      error: (_, __) => const SizedBox(),
                      data: (routines) {
                        final done = routines.where((r) => r.isCompletedToday).length;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: done == routines.length && routines.isNotEmpty
                                ? AppColors.emerald.withOpacity(0.15)
                                : AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$done / ${routines.length}',
                            style: TextStyle(
                              color: done == routines.length && routines.isNotEmpty
                                  ? AppColors.emerald
                                  : AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // ── Liste des routines ─────────────────────────────
            routinesAsync.when(
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => const _RoutineSkeleton(),
                  childCount: 4,
                ),
              ),
              error: (error, _) => SliverToBoxAdapter(
                child: _ErrorState(message: error.toString()),
              ),
              data: (routines) {
                if (routines.isEmpty) {
                  return SliverToBoxAdapter(child: _EmptyState(
                    onCreateTap: () => context.push(AppRoutes.createRoutine),
                  ));
                }
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final routine = routines[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: RoutineCard(
                            routine: routine,
                            onToggle: () {
                              ref
                                  .read(routinesNotifierProvider.notifier)
                                  .toggleRoutine(
                                      routine.id, routine.isCompletedToday);
                            },
                          ).animate(delay: (index * 60).ms).fadeIn().slideX(
                              begin: 0.05, end: 0),
                        );
                      },
                      childCount: routines.length,
                    ),
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),

      // ── FAB Ajouter ──────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createRoutine),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Nouvelle routine',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildHeader(
      ThemeData theme, Map<String, dynamic> profile, String dateLabel) {
    final firstName = (profile['full_name'] as String? ?? 'Toi').split(' ').first;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bonjour, $firstName ✨',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Chaque jour construit qui tu seras.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
        Text(
          dateLabel,
          style: theme.textTheme.labelMedium,
        ),
      ],
    );
  }

  Widget _buildHeaderSkeleton(ThemeData theme) {
    return const Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SkeletonBox(width: 160, height: 24),
            SizedBox(height: 6),
            _SkeletonBox(width: 200, height: 14),
          ],
        ),
      ],
    );
  }
}

// ── Widgets auxiliaires ───────────────────────────────────────────

class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;

  const _SkeletonBox({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightBorder,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class _RoutineSkeleton extends StatelessWidget {
  const _RoutineSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkCard
              : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkBorder
                : AppColors.lightBorder,
          ),
        ),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(duration: 1200.ms, color: Colors.white10);
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onCreateTap;
  const _EmptyState({required this.onCreateTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Text('🎯', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Aucune routine', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Crée ta première routine et commence à gagner des XP !',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onCreateTap,
            child: const Text('Créer ma première routine'),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: AppColors.coral, size: 48),
          const SizedBox(height: 16),
          Text('Erreur de chargement', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(message, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
