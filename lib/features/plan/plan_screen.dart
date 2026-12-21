import 'dart:math' as math;

import 'package:flutter/services.dart';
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
import '../kitchen/kitchen_controller.dart';
import '../settings/settings_controller.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final swipe = ref.watch(swipeProvider);
    ref.watch(recipesProvider);
    final menuCount = ref.watch(menuProvider).length;
    final target = ref.watch(settingsProvider.select((s) => s.dishesPerWeek));
    final deck = ref.read(swipeProvider.notifier).deck();
    final card = swipe.index < deck.length ? deck[swipe.index] : null;
    final matched = swipe.lastMatchId == null ? null : ref.watch(recipeByIdProvider(swipe.lastMatchId!));

    return Stack(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: Pill(l.pickedOf(menuCount, target), color: AppColors.lime, fontSize: 13)),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () => context.push(Routes.week),
                      style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                      icon: const Icon(Icons.restaurant_menu_rounded, size: 20),
                      label: Text(l.nextWeeksMenu),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Semantics(header: true, child: Text(l.planTitle, style: AppTheme.display(locale))),
                const SizedBox(height: 4),
                Text(l.planSubtitle, style: text.bodyMedium?.copyWith(color: AppColors.inkSoft)),
                const SizedBox(height: 18),
                Expanded(
                  child: card == null
                      ? _DeckEmpty(onRestart: ref.read(swipeProvider.notifier).restart)
                      : _SwipeCard(
                          key: ValueKey(card.id),
                          recipe: card,
                          partnerYes: ref.read(swipeProvider.notifier).partnerSaidYes(card.id),
                          onDecision: (yes) => _decide(ref, card, yes),
                        ),
                ),
                const SizedBox(height: 16),
                if (card != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChunkyIconButton(
                        icon: Icons.close_rounded,
                        tooltip: l.swipeNo,
                        color: AppColors.white,
                        size: 68,
                        onPressed: () => _decide(ref, card, false),
                      ),
                      const SizedBox(width: 28),
                      ChunkyIconButton(
                        icon: Icons.favorite_rounded,
                        tooltip: l.swipeYes,
                        color: AppColors.lime,
                        size: 68,
                        onPressed: () => _decide(ref, card, true),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        if (matched != null)
          _MatchOverlay(
            recipe: matched,
            onKeep: ref.read(swipeProvider.notifier).clearMatch,
            onMenu: () {
              ref.read(swipeProvider.notifier).clearMatch();
              context.push(Routes.week);
            },
          ),
      ],
    );
  }

  void _decide(WidgetRef ref, Recipe recipe, bool yes) {
    final notifier = ref.read(swipeProvider.notifier);
    if (!yes) {
      notifier.no();
      return;
    }
    final match = notifier.yes(recipe);
    final settings = ref.read(settingsProvider);
    if (match && settings.haptics) HapticFeedback.mediumImpact();
  }
}

class _SwipeCard extends StatefulWidget {
  const _SwipeCard({super.key, required this.recipe, required this.partnerYes, required this.onDecision});

  final Recipe recipe;
  final bool partnerYes;
  final ValueChanged<bool> onDecision;

  @override
  State<_SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<_SwipeCard> with SingleTickerProviderStateMixin {
  double _dx = 0;
  double _releasedAt = 0;
  late final AnimationController _back = AnimationController(vsync: this, duration: const Duration(milliseconds: 220))
    ..addListener(() => setState(() => _dx = _releasedAt * (1 - Curves.easeOut.transform(_back.value))));

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _end(DragEndDetails d, double width) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final threshold = width * 0.28;
    final fling = d.primaryVelocity ?? 0;
    final logicalDx = rtl ? -_dx : _dx;
    final logicalV = rtl ? -fling : fling;
    if (logicalDx > threshold || logicalV > 900) {
      widget.onDecision(true);
    } else if (logicalDx < -threshold || logicalV < -900) {
      widget.onDecision(false);
    } else {
      _releasedAt = _dx;
      _back.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final r = widget.recipe;
    return LayoutBuilder(
      builder: (context, c) {
        final tilt = (_dx / c.maxWidth) * 0.25;
        return GestureDetector(
          onHorizontalDragUpdate: (d) => setState(() => _dx += d.delta.dx),
          onHorizontalDragEnd: (d) => _end(d, c.maxWidth),
          child: Transform.translate(
            offset: Offset(_dx, 0),
            child: Transform.rotate(
              angle: tilt - 0.02,
              child: ChunkyCard(
                padding: EdgeInsets.zero,
                radius: 28,
                shadow: 6,
                clip: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Container(
                        color: r.color,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Pill(l.source(r.source), fontSize: 13),
                                const SizedBox(width: 8),
                                if (widget.partnerYes)
                                  Flexible(
                                    child: Pill(
                                      l.partnerSaidYes,
                                      color: AppColors.lime,
                                      icon: Icons.favorite_rounded,
                                      fontSize: 13,
                                    ),
                                  ),
                              ],
                            ),
                            Expanded(
                              child: Center(
                                child: Icon(
                                  Icons.restaurant_rounded,
                                  size: math.min(96, c.maxHeight * 0.25),
                                  color: AppColors.ink.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: AppColors.ink, width: AppShape.borderWidth),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.title, style: AppTheme.display(locale, size: 24)),
                          const SizedBox(height: 6),
                          Text(
                            [l.duration(r.minutes), l.portions(r.portions), if (r.freezes) l.freezesWell].join(' · '),
                            style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DeckEmpty extends StatelessWidget {
  const _DeckEmpty({required this.onRestart});

  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Center(
      child: ChunkyCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.celebration_outlined, size: 44, color: AppColors.ink),
            const SizedBox(height: 8),
            Text(l.deckEmptyTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(l.deckEmptyBody, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            ChunkyButton(label: l.startOver, color: AppColors.sun, onPressed: onRestart, height: 52),
          ],
        ),
      ),
    );
  }
}

class _MatchOverlay extends StatelessWidget {
  const _MatchOverlay({required this.recipe, required this.onKeep, required this.onMenu});

  final Recipe recipe;
  final VoidCallback onKeep;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Positioned.fill(
      child: GestureDetector(
        // Blocks taps to the deck underneath; tapping outside the card closes it.
        behavior: HitTestBehavior.opaque,
        onTap: onKeep,
        child: ColoredBox(
          color: AppColors.ink.withValues(alpha: 0.55),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduceMotion ? 1 : 0.85, end: 1),
                duration: const Duration(milliseconds: 260),
                curve: Curves.elasticOut,
                builder: (context, s, child) => Transform.scale(scale: s, child: child),
                child: Semantics(
                  liveRegion: true,
                  child: ChunkyCard(
                    color: AppColors.sun,
                    radius: 28,
                    shadow: 6,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Transform.rotate(
                          angle: -0.05,
                          child: Text(l.itsAMatch, textAlign: TextAlign.center, style: AppTheme.display(locale, size: 34)),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l.matchBody(recipe.title),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 12),
                        Center(child: Pill(l.xpForBoth(XpReward.match), color: AppColors.lime, fontSize: 14)),
                        const SizedBox(height: 18),
                        ChunkyButton(label: l.seeMenu, onPressed: onMenu, height: 52),
                        const SizedBox(height: 10),
                        ChunkyButton(label: l.keepSwiping, color: AppColors.white, onPressed: onKeep, height: 52),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
