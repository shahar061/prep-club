import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import '../../data/models.dart';
import '../../data/plan_repository.dart';
import '../../data/recipes_repository.dart';
import '../../data/sample_data.dart';
import '../import/import_controller.dart';
import '../kitchen/kitchen_controller.dart';
import '../settings/settings_controller.dart';

class PoolScreen extends ConsumerWidget {
  const PoolScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final settings = ref.watch(settingsProvider);
    final streak = ref.watch(kitchenProvider.select((k) => k.streakWeeks));
    final pool = ref.watch(poolProvider);
    final total = ref.watch(recipesProvider).length;
    final recipes = ref.watch(filteredRecipesProvider);
    final query = ref.watch(poolQueryProvider);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.cookDayIn(daysUntil(settings.cookDay, DateTime.now())),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.inkSoft, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Semantics(header: true, child: Text(l.poolTitle, style: AppTheme.display(locale))),
                        ],
                      ),
                    ),
                    Semantics(
                      label: l.streakLabel(streak),
                      excludeSemantics: true,
                      child: ChunkyCard(
                        color: AppColors.sun,
                        radius: AppShape.pill,
                        shadow: 3,
                        padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_fire_department_rounded, color: AppColors.tomato, size: 20),
                            const SizedBox(width: 4),
                            Text(l.streakShort(streak), style: Theme.of(context).textTheme.titleSmall),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const _MenuCard(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: ref.read(poolQueryProvider.notifier).setText,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l.searchHint(total),
                          prefixIcon: const Icon(Icons.search, color: AppColors.ink),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ChunkyIconButton(
                      icon: Icons.add_rounded,
                      tooltip: l.addFromLink,
                      onPressed: () => context.push(Routes.import),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (final job in ref.watch(importsProvider)) _ImportCard(job: job),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final (f, label) in [
                    (PoolFilter.all, l.filterAll),
                    (PoolFilter.notTried, l.filterNotTried),
                    (PoolFilter.quick, l.filterQuick),
                    (PoolFilter.veggie, l.filterVeggie),
                  ])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChunkyChip(
                        label: label,
                        selected: query.filter == f,
                        onTap: () => ref.read(poolQueryProvider.notifier).setFilter(f),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          if (!pool.hasValue)
            SliverToBoxAdapter(child: _PoolNotLoaded(error: pool.error))
          else if (total == 0)
            const SliverToBoxAdapter(child: _NewPool())
          else if (recipes.isEmpty)
            SliverToBoxAdapter(child: _EmptyPool(onAdd: () => context.push(Routes.import)))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverGrid.builder(
                itemCount: recipes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 186,
                ),
                itemBuilder: (context, i) => RecipeCard(recipe: recipes[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _MenuCard extends ConsumerWidget {
  const _MenuCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final count = ref.watch(currentMenuProvider).length;
    final target = ref.watch(settingsProvider.select((s) => s.dishesPerWeek));

    return ChunkyCard(
      color: AppColors.grape,
      onTap: () => context.go(Routes.plan),
      semanticLabel: '${l.nextWeeksMenu}, ${l.ofTotal(count, target)}. ${l.planTogether}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.nextWeeksMenu, style: AppTheme.display(locale, size: 20))),
              Pill(l.ofTotal(count, target), fontSize: 14),
            ],
          ),
          const SizedBox(height: 10),
          ChunkyProgress(value: count / target),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.partnerSwiped(8),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(width: 8),
              Text(l.planTogether, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.ink),
            ],
          ),
        ],
      ),
    );
  }
}

/// An import that is running, waiting to be saved, or failed.
class _ImportCard extends StatelessWidget {
  const _ImportCard({required this.job});

  final ImportJob job;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final title = switch (job.stage) {
      ImportStage.ready => job.draft!.title,
      ImportStage.failed => l.importFailedTitle,
      _ => l.importRunning,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ChunkyCard(
        color: switch (job.stage) {
          ImportStage.ready => AppColors.lime,
          ImportStage.failed => AppColors.pink,
          _ => AppColors.white,
        },
        radius: AppShape.radiusM,
        shadow: 3,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => context.push(Routes.importJob(job.id)),
        semanticLabel: job.stage == ImportStage.ready ? '$title, ${l.importReady}' : title,
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: switch (job.stage) {
                ImportStage.ready => const Icon(Icons.auto_awesome_rounded, color: AppColors.ink),
                ImportStage.failed => const Icon(Icons.error_outline_rounded, color: AppColors.ink),
                _ => const CircularProgressIndicator(strokeWidth: 3, color: AppColors.tomato),
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                  if (job.stage == ImportStage.ready) Text(l.importReady, style: text.bodySmall?.copyWith(color: AppColors.ink)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.ink),
          ],
        ),
      ),
    );
  }
}

/// Grid card: color block with source pill, title and a short meta line.
class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return ChunkyCard(
      padding: EdgeInsets.zero,
      radius: 20,
      clip: true,
      onTap: () => context.push(Routes.recipe(recipe.id)),
      semanticLabel: '${recipe.title}, ${l.recipeMeta(recipe)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: recipe.color,
              border: const Border(
                bottom: BorderSide(color: AppColors.ink, width: AppShape.borderWidth),
              ),
            ),
            child: Stack(
              children: [
                PositionedDirectional(top: 8, start: 8, child: Pill(l.source(recipe.source))),
                if (recipe.isNew) PositionedDirectional(bottom: 8, end: 8, child: Pill(l.badgeNew, color: AppColors.lime)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleSmall?.copyWith(height: 1.2)),
                  const Spacer(),
                  Text(l.recipeMeta(recipe), maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown until the pool has been read once: a spinner, or what went wrong.
class _PoolNotLoaded extends ConsumerWidget {
  const _PoolNotLoaded({required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final error = this.error;
    if (error == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator(color: AppColors.tomato)),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: ChunkyCard(
        color: AppColors.white,
        child: Column(
          children: [
            const Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.ink),
            const SizedBox(height: 8),
            Text(l.error(error), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            ChunkyButton(label: l.retry, onPressed: () => ref.invalidate(kitchenPoolProvider), height: 52),
          ],
        ),
      ),
    );
  }
}

/// A kitchen with no recipes at all: add the first one, or take the starters.
class _NewPool extends ConsumerStatefulWidget {
  const _NewPool();

  @override
  ConsumerState<_NewPool> createState() => _NewPoolState();
}

class _NewPoolState extends ConsumerState<_NewPool> {
  bool _adding = false;

  Future<void> _addStarters() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _adding = true);
    try {
      await ref.read(poolControllerProvider).add(starterRecipes);
    } on PoolFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.error(e))));
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: ChunkyCard(
        color: AppColors.white,
        child: Column(
          children: [
            const Icon(Icons.menu_book_rounded, size: 40, color: AppColors.ink),
            const SizedBox(height: 8),
            Text(l.newPoolTitle, textAlign: TextAlign.center, style: text.titleLarge),
            const SizedBox(height: 4),
            Text(l.newPoolBody, textAlign: TextAlign.center, style: text.bodySmall),
            const SizedBox(height: 14),
            ChunkyButton(label: l.addFromLink, icon: Icons.add_rounded, onPressed: () => context.push(Routes.import), height: 52),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _adding ? null : _addStarters,
              style: TextButton.styleFrom(foregroundColor: AppColors.ink, minimumSize: const Size.fromHeight(48)),
              child: Text(l.addStarters(starterRecipes.length)),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPool extends StatelessWidget {
  const _EmptyPool({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: ChunkyCard(
        color: AppColors.white,
        child: Column(
          children: [
            const Icon(Icons.search_off_rounded, size: 40, color: AppColors.ink),
            const SizedBox(height: 8),
            Text(l.emptyPoolTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(l.emptyPoolBody, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            ChunkyButton(label: l.addFromLink, icon: Icons.add_rounded, onPressed: onAdd, height: 52),
          ],
        ),
      ),
    );
  }
}
