import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n.dart';
import '../../core/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import '../../data/recipes_repository.dart';
import '../household/household_controller.dart';
import 'kitchen_controller.dart';

class KitchenScreen extends ConsumerWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final k = ref.watch(kitchenProvider);
    final household = ref.watch(householdProvider).value;
    final initials = ref.watch(memberInitialsProvider);
    final recipes = ref.watch(recipesProvider);
    final level = k.level;
    final next = level.next;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(header: true, child: Text(l.kitchenTitle, style: AppTheme.display(locale))),
              ),
              ChunkyIconButton(
                icon: Icons.settings_outlined,
                tooltip: l.settingsTitle,
                color: AppColors.white,
                size: 46,
                onPressed: () => context.push(Routes.settings),
              ),
            ],
          ),
          if (household != null && household.waitingForPartner) ...[
            const SizedBox(height: 16),
            _InviteCard(household: household),
          ],
          const SizedBox(height: 16),
          // Level + XP
          ChunkyCard(
            color: AppColors.grape,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Pill(l.levelN(level.number), fontSize: 13),
                          const SizedBox(height: 6),
                          Text(l.levelName(level.number), style: AppTheme.display(locale, size: 26)),
                        ],
                      ),
                    ),
                    AvatarPair(initials: initials, size: 40),
                  ],
                ),
                const SizedBox(height: 14),
                ChunkyProgress(value: next == null ? 1 : (k.xp - level.minXp) / (next.minXp - level.minXp), height: 18),
                const SizedBox(height: 8),
                Text(
                  next == null ? l.maxLevel : l.xpToNext(k.xp, next.minXp, l.levelName(next.number)),
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Streak
          ChunkyCard(
            color: AppColors.sun,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.local_fire_department_rounded, color: AppColors.tomato, size: 30),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l.streakTitle, style: text.titleMedium)),
                    Text(l.weeksInARow(k.streakWeeks), style: AppTheme.display(locale, size: 22)),
                  ],
                ),
                const SizedBox(height: 12),
                ExcludeSemantics(
                  child: Row(
                    children: [
                      for (var i = 0; i < 8; i++) ...[
                        Expanded(child: _WeekDot(state: _weekState(i, k))),
                        if (i < 7) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(l.skipExplainer, style: text.bodySmall?.copyWith(color: AppColors.ink)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(l.badgesTitle, style: text.titleLarge),
          const SizedBox(height: 10),
          SizedBox(
            height: 112,
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              children: [
                for (final b in KitchenBadge.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: _BadgeTile(badge: b, earned: k.badges.contains(b)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Stat(value: k.dishesCooked, label: l.statCooked, color: AppColors.mint),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Stat(value: recipes.length, label: l.statInPool, color: AppColors.pink),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Stat(value: recipes.where((r) => !r.tried).length, label: l.statNeverTried, color: AppColors.white),
                ),
              ],
            ),
          ),
          if (household != null && !household.waitingForPartner) ...[
            const SizedBox(height: 16),
            _InviteCard(household: household),
          ],
        ],
      ),
    );
  }

  /// The last 8 weeks, oldest first: cooked, skip used, or upcoming.
  _Week _weekState(int i, KitchenState k) {
    if (k.skipUsedWeeks.contains(i)) return _Week.skipped;
    final cookedFrom = 8 - 1 - k.streakWeeks - k.skipUsedWeeks.length;
    if (i == 7) return _Week.upcoming;
    return i >= cookedFrom ? _Week.cooked : _Week.missed;
  }
}

enum _Week { cooked, skipped, missed, upcoming }

class _WeekDot extends StatelessWidget {
  const _WeekDot({required this.state});

  final _Week state;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _Week.cooked => AppColors.tomato,
      _Week.skipped => AppColors.sun,
      _Week.missed => AppColors.cream,
      _Week.upcoming => AppColors.white,
    };
    return AspectRatio(
      aspectRatio: 1,
      child: state == _Week.skipped
          ? CustomPaint(painter: _DashedCircle())
          : Container(
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
              ),
              child: state == _Week.cooked ? const Icon(Icons.check_rounded, size: 16, color: AppColors.ink) : null,
            ),
    );
  }
}

class _DashedCircle extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final rect = Offset.zero & size;
    const segments = 10;
    const sweep = 2 * 3.14159 / segments;
    for (var i = 0; i < segments; i++) {
      canvas.drawArc(rect.deflate(1), i * sweep, sweep * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge, required this.earned});

  final KitchenBadge badge;
  final bool earned;

  static const _icons = {
    KitchenBadge.firstReel: (Icons.movie_filter_outlined, AppColors.pink),
    KitchenBadge.freezerHero: (Icons.ac_unit_rounded, AppColors.mint),
    KitchenBadge.tenNewDishes: (Icons.workspace_premium_outlined, AppColors.sun),
    KitchenBadge.veggieWeek: (Icons.eco_outlined, AppColors.lime),
    KitchenBadge.perfectMonth: (Icons.calendar_month_outlined, AppColors.grape),
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (icon, color) = _icons[badge]!;
    final name = l.badge(badge);
    return Semantics(
      label: earned ? name : l.badgeLocked(name),
      excludeSemantics: true,
      child: SizedBox(
        width: 88,
        child: Column(
          children: [
            Opacity(
              opacity: earned ? 1 : 0.35,
              child: ChunkyCard(
                color: earned ? color : AppColors.line,
                radius: 22,
                shadow: earned ? 4 : 0,
                padding: const EdgeInsets.all(14),
                child: Icon(earned ? icon : Icons.lock_outline_rounded, size: 30, color: AppColors.ink),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: earned ? AppColors.ink : AppColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return ChunkyCard(
      color: color,
      radius: 18,
      shadow: 3,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Text('$value', style: AppTheme.display(locale, size: 26)),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.ink),
          ),
        ],
      ),
    );
  }
}

/// The kitchen's invite code, to copy or share with a partner.
class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.household});

  final Household household;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final code = household.inviteCode;
    return ChunkyCard(
      color: AppColors.lime,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.inviteTitle, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    GestureDetector(
                      onLongPress: () {
                        Clipboard.setData(ClipboardData(text: code));
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.codeCopied)));
                      },
                      child: Text(code, textDirection: TextDirection.ltr, style: AppTheme.display(const Locale('en'), size: 26)),
                    ),
                  ],
                ),
              ),
              ChunkyCard(
                color: AppColors.white,
                radius: AppShape.pill,
                shadow: 3,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                onTap: () => SharePlus.instance.share(ShareParams(text: l.inviteShareText(code))),
                semanticLabel: l.share,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.ios_share_rounded, size: 18, color: AppColors.ink),
                    const SizedBox(width: 6),
                    Text(l.share, style: text.labelLarge),
                  ],
                ),
              ),
            ],
          ),
          if (household.waitingForPartner) ...[
            const SizedBox(height: 8),
            Text(l.inviteWaiting, style: text.bodySmall?.copyWith(color: AppColors.ink)),
          ],
        ],
      ),
    );
  }
}
