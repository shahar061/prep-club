import 'package:flutter_riverpod/flutter_riverpod.dart';

/// XP handed out for actions. Small numbers on purpose: it's a nudge,
/// not a grind.
abstract final class XpReward {
  static const importRecipe = 10;
  static const match = 15;
  static const cookDay = 50;
  static const shoppingDone = 20;
}

enum KitchenBadge { firstReel, freezerHero, tenNewDishes, veggieWeek, perfectMonth }

/// Kitchen levels, shared by both partners.
class KitchenLevel {
  const KitchenLevel(this.number, this.minXp);

  final int number;
  final int minXp;

  static const all = [
    KitchenLevel(1, 0),
    KitchenLevel(2, 60),
    KitchenLevel(3, 150),
    KitchenLevel(4, 250),
    KitchenLevel(5, 500),
    KitchenLevel(6, 800),
    KitchenLevel(7, 1200),
  ];

  static KitchenLevel forXp(int xp) => all.lastWhere((l) => xp >= l.minXp);

  KitchenLevel? get next => number < all.length ? all[number] : null;
}

class KitchenState {
  const KitchenState({
    required this.xp,
    required this.streakWeeks,
    required this.skipUsedWeeks,
    required this.badges,
    required this.dishesCooked,
    required this.inviteCode,
    required this.memberInitials,
  });

  final int xp;
  final int streakWeeks;

  /// Indexes (0 = oldest of the last 8 weeks) where a free skip was used.
  final Set<int> skipUsedWeeks;
  final Set<KitchenBadge> badges;
  final int dishesCooked;
  final String inviteCode;
  final List<String> memberInitials;

  KitchenLevel get level => KitchenLevel.forXp(xp);

  KitchenState copyWith({int? xp, Set<KitchenBadge>? badges}) => KitchenState(
    xp: xp ?? this.xp,
    streakWeeks: streakWeeks,
    skipUsedWeeks: skipUsedWeeks,
    badges: badges ?? this.badges,
    dishesCooked: dishesCooked,
    inviteCode: inviteCode,
    memberInitials: memberInitials,
  );
}

/// Shared household progress. Sample values in Phase 1; Phase 6 moves this
/// to Supabase so both phones see the same XP.
class KitchenController extends Notifier<KitchenState> {
  @override
  KitchenState build() => const KitchenState(
    xp: 340,
    streakWeeks: 6,
    skipUsedWeeks: {3},
    badges: {KitchenBadge.firstReel, KitchenBadge.freezerHero, KitchenBadge.tenNewDishes},
    dishesCooked: 38,
    inviteCode: 'PREP-4821',
    memberInitials: ['S', 'P'],
  );

  /// Adds XP and returns true when it pushed the kitchen to a new level.
  bool addXp(int amount) {
    final before = state.level.number;
    state = state.copyWith(xp: state.xp + amount);
    return state.level.number > before;
  }

  void award(KitchenBadge badge) => state = state.copyWith(badges: {...state.badges, badge});
}

final kitchenProvider = NotifierProvider<KitchenController, KitchenState>(KitchenController.new);
