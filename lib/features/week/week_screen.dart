import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import '../../data/plan_repository.dart';
import '../../data/recipes_repository.dart';
import '../../data/shopping_repository.dart';
import '../settings/settings_controller.dart';

/// Next week's menu: the matched dishes, totals, and the jump to the list.
class WeekScreen extends ConsumerWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider);
    final menu = ref.watch(menuProvider);
    final recipes = ref.watch(recipesProvider);
    final items = ref.watch(shoppingListProvider);

    final now = DateTime.now();
    final cookDate = DateTime(now.year, now.month, now.day).add(Duration(days: daysUntil(settings.cookDay, now)));
    final dateLabel = DateFormat.MMMEd(locale.toLanguageTag()).format(cookDate);

    final entries = [
      for (final m in menu)
        if (recipes.where((r) => r.id == m.recipeId).firstOrNull case final r?) (entry: m, recipe: r),
    ];
    final totalPortions = entries.fold<int>(0, (s, e) => s + e.entry.portions);
    final totalMinutes = entries.fold<int>(0, (s, e) => s + e.recipe.minutes);
    final hours = (totalMinutes / 60);
    final hoursLabel = hours == hours.roundToDouble() ? hours.toInt().toString() : hours.toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(title: Text(l.cookDayDate(dateLabel), style: text.titleMedium)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Semantics(header: true, child: Text(l.nextWeeksMenu, style: AppTheme.display(locale))),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(l.dishesOf(entries.length, settings.dishesPerWeek), color: AppColors.lime, fontSize: 13),
              Pill(l.portionsTotal(totalPortions), color: AppColors.white, fontSize: 13),
              Pill(l.cookTimeTotal(hoursLabel), color: AppColors.white, fontSize: 13),
            ],
          ),
          const SizedBox(height: 16),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(l.menuEmpty, textAlign: TextAlign.center, style: text.bodyLarge),
            ),
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Dismissible(
                key: ValueKey(e.recipe.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => ref.read(menuProvider.notifier).remove(e.recipe.id),
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete_outline_rounded, color: AppColors.ink),
                ),
                child: ChunkyCard(
                  padding: const EdgeInsets.all(12),
                  radius: 18,
                  onTap: () => context.push(Routes.recipe(e.recipe.id)),
                  semanticLabel: e.recipe.title,
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: e.recipe.color,
                          borderRadius: BorderRadius.circular(AppShape.radiusS),
                          border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.recipe.title, style: text.titleSmall),
                            const SizedBox(height: 2),
                            Text(l.portions(e.entry.portions), style: text.bodySmall),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l.removeDish,
                        icon: const Icon(Icons.close_rounded, color: AppColors.inkSoft),
                        onPressed: () => ref.read(menuProvider.notifier).remove(e.recipe.id),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (entries.length < settings.dishesPerWeek)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _DashedButton(label: l.pickOneMore, onTap: () => context.go(Routes.plan)),
            ),
          const SizedBox(height: 8),
          ChunkyButton(
            label: l.buildList,
            icon: Icons.shopping_cart_checkout_rounded,
            color: AppColors.tomato,
            onPressed: items.isEmpty ? null : () => context.go(Routes.list),
          ),
          const SizedBox(height: 6),
          Text(l.buildListHint(items.length), textAlign: TextAlign.center, style: text.bodySmall),
        ],
      ),
    );
  }
}

class _DashedButton extends StatelessWidget {
  const _DashedButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: CustomPaint(
          painter: _DashedBorderPainter(),
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add_rounded, color: AppColors.inkSoft),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.inkSoft),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.inkSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)));
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 12) {
        canvas.drawPath(metric.extractPath(d, d + 7), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
