import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import '../../data/models.dart';
import '../../data/shopping_repository.dart';

const _aisleColors = {
  Aisle.veg: AppColors.mint,
  Aisle.meat: AppColors.pink,
  Aisle.dairy: AppColors.white,
  Aisle.bakery: AppColors.sun,
  Aisle.pantry: AppColors.sun,
  Aisle.frozen: AppColors.grape,
  Aisle.other: AppColors.line,
};

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final items = ref.watch(shoppingListProvider);
    final checked = ref.watch(checkedItemsProvider);
    final done = items.where((i) => checked.contains(i.key)).length;

    final groups = <Aisle, List<ShoppingItem>>{};
    for (final item in items) {
      groups.putIfAbsent(item.aisle, () => []).add(item);
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(header: true, child: Text(l.shoppingTitle, style: AppTheme.display(locale))),
              ),
              if (done > 0)
                TextButton(
                  onPressed: ref.read(checkedItemsProvider.notifier).clear,
                  style: TextButton.styleFrom(foregroundColor: AppColors.inkSoft),
                  child: Text(l.uncheckAll),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: [
                  const Icon(Icons.shopping_basket_outlined, size: 48, color: AppColors.ink),
                  const SizedBox(height: 10),
                  Text(l.listEmpty, textAlign: TextAlign.center, style: text.bodyLarge),
                ],
              ),
            )
          else ...[
            ChunkyCard(
              color: done == items.length ? AppColors.lime : AppColors.white,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(done == items.length ? l.allInCart : l.inCart(done, items.length), style: text.titleMedium),
                  ),
                  const SizedBox(height: 10),
                  ChunkyProgress(value: items.isEmpty ? 0 : done / items.length, track: AppColors.cream),
                ],
              ),
            ),
            const SizedBox(height: 18),
            for (final entry in groups.entries) ...[
              Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: _aisleColors[entry.key],
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(header: true, child: Text(l.aisle(entry.key), style: text.titleMedium)),
                ],
              ),
              const SizedBox(height: 8),
              ChunkyCard(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                radius: 18,
                shadow: 3,
                child: Column(
                  children: [
                    for (var i = 0; i < entry.value.length; i++)
                      _ItemRow(
                        item: entry.value[i],
                        checked: checked.contains(entry.value[i].key),
                        last: i == entry.value.length - 1,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({required this.item, required this.checked, required this.last});

  final ShoppingItem item;
  final bool checked;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final color = checked ? AppColors.inkMuted : AppColors.ink;
    return Semantics(
      checked: checked,
      label: '${item.name}, ${formatQuantity(item.quantity, item.unit)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () {
          tapHaptic(ref);
          ref.read(checkedItemsProvider.notifier).toggle(item.key);
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            border: last ? null : const Border(bottom: BorderSide(color: AppColors.line, width: 1.5)),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: checked ? AppColors.lime : AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
                ),
                child: checked ? const Icon(Icons.check_rounded, size: 18, color: AppColors.ink) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: text.bodyLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w500,
                        decoration: checked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (item.fromRecipes > 1) Text(l.inDishes(item.fromRecipes), style: text.bodySmall?.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              Text(formatQuantity(item.quantity, item.unit), style: text.titleSmall?.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
