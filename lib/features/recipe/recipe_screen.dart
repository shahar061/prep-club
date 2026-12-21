import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import '../../data/models.dart';
import '../../data/plan_repository.dart';
import '../../data/recipes_repository.dart';
import '../../data/shopping_repository.dart';
import '../kitchen/kitchen_controller.dart';

class RecipeScreen extends ConsumerStatefulWidget {
  const RecipeScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  ConsumerState<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends ConsumerState<RecipeScreen> {
  int? _portions;
  bool _showSteps = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final recipe = ref.watch(recipeByIdProvider(widget.recipeId));

    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l.recipeNotFound, style: text.titleMedium),
          ),
        ),
      );
    }

    final menu = ref.watch(menuProvider);
    final onMenu = menu.any((m) => m.recipeId == recipe.id);
    final portions = _portions ?? recipe.portions;
    final factor = portions / recipe.portions;
    final initials = ref.watch(kitchenProvider.select((k) => k.memberInitials));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: recipe.color,
                border: const Border(
                  bottom: BorderSide(color: AppColors.ink, width: AppShape.borderWidth),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ChunkyIconButton(
                            icon: Directionality.of(context) == TextDirection.rtl
                                ? Icons.arrow_forward_rounded
                                : Icons.arrow_back_rounded,
                            tooltip: l.back,
                            color: AppColors.cream,
                            size: 46,
                            onPressed: () => context.pop(),
                          ),
                          const Spacer(),
                          if (recipe.sourceUrl != null)
                            ChunkyCard(
                              color: AppColors.cream,
                              radius: AppShape.pill,
                              shadow: 3,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              onTap: () => launchUrl(Uri.parse(recipe.sourceUrl!), mode: LaunchMode.externalApplication),
                              semanticLabel: l.watchVideo,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.play_circle_outline_rounded, size: 20, color: AppColors.ink),
                                  const SizedBox(width: 6),
                                  Text(l.watchVideo, style: text.labelMedium),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Pill(l.duration(recipe.minutes), icon: Icons.timer_outlined, fontSize: 13),
                          Pill(l.difficulty(recipe.difficulty), fontSize: 13),
                          if (recipe.freezes) Pill(l.freezesOk, icon: Icons.ac_unit_rounded, color: AppColors.mint, fontSize: 13),
                          if (recipe.vegetarian) Pill(l.filterVeggie, color: AppColors.lime, fontSize: 13),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverList.list(
              children: [
                Semantics(header: true, child: Text(recipe.title, style: AppTheme.display(locale, size: 28))),
                const SizedBox(height: 12),
                Row(
                  children: [
                    AvatarPair(initials: initials, size: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        recipe.tried ? l.cookedCount(recipe.timesCooked) : l.notCookedYet,
                        style: text.bodyMedium?.copyWith(color: AppColors.inkSoft, fontWeight: FontWeight.w500),
                      ),
                    ),
                    _PortionStepper(portions: portions, onChanged: (p) => setState(() => _portions = p)),
                  ],
                ),
                const SizedBox(height: 18),
                _Tabs(showSteps: _showSteps, onChanged: (v) => setState(() => _showSteps = v)),
                const SizedBox(height: 12),
                if (!_showSteps)
                  for (final ing in recipe.ingredients) _IngredientRow(ingredient: ing, factor: factor)
                else
                  for (var i = 0; i < recipe.steps.length; i++) _StepRow(n: i + 1, text: recipe.steps[i]),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: onMenu
              ? ChunkyButton(
                  label: l.onNextWeeksMenu,
                  icon: Icons.check_rounded,
                  color: AppColors.lime,
                  onPressed: () => ref.read(menuProvider.notifier).remove(recipe.id),
                  trailing: const Icon(Icons.close_rounded, color: AppColors.ink, size: 20),
                )
              : ChunkyButton(
                  label: l.addToNextWeek,
                  icon: Icons.add_rounded,
                  onPressed: () => ref.read(menuProvider.notifier).add(recipe.id, portions),
                ),
        ),
      ),
    );
  }
}

class _PortionStepper extends StatelessWidget {
  const _PortionStepper({required this.portions, required this.onChanged});

  final int portions;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget btn(IconData icon, String label, int next) => IconButton(
      tooltip: label,
      onPressed: next < 1 || next > 20 ? null : () => onChanged(next),
      icon: Icon(icon, color: AppColors.ink),
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppShape.pill),
        border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove_rounded, l.fewerPortions, portions - 1),
          Semantics(liveRegion: true, child: Text(l.portions(portions), style: Theme.of(context).textTheme.labelMedium)),
          btn(Icons.add_rounded, l.morePortions, portions + 1),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.showSteps, required this.onChanged});

  final bool showSteps;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget tab(String label, bool selected, VoidCallback onTap) => Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.sun : Colors.transparent,
              borderRadius: BorderRadius.circular(AppShape.pill),
              border: selected ? Border.all(color: AppColors.ink, width: AppShape.borderWidth) : null,
            ),
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppShape.pill),
        border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
      ),
      child: Row(
        children: [tab(l.ingredients, !showSteps, () => onChanged(false)), tab(l.steps, showSteps, () => onChanged(true))],
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.ingredient, required this.factor});

  final Ingredient ingredient;
  final double factor;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final qty = ingredient.quantity == null ? null : ingredient.quantity! * factor;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.dash, width: 1.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(color: AppColors.tomato, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(ingredient.name, style: text.bodyLarge)),
          if (ingredient.guessed)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Tooltip(
                message: l.guessedAmount,
                child: const Icon(Icons.help_outline_rounded, size: 18, color: AppColors.tomato),
              ),
            ),
          Text(formatQuantity(qty, ingredient.unit), style: text.titleSmall),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.n, required this.text});

  final int n;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InitialAvatar('$n', color: AppColors.sun, size: 30),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.4))),
        ],
      ),
    );
  }
}
