import 'package:flutter/widgets.dart';

import '../data/auth_repository.dart';
import '../data/household_repository.dart';
import '../data/import_repository.dart';
import '../data/models.dart';
import '../data/pool_repository.dart';
import '../features/kitchen/kitchen_controller.dart';
import '../l10n/gen/app_localizations.dart';

export '../l10n/gen/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Display helpers that need translations.
extension LabelsX on AppLocalizations {
  /// User-facing text for a failed sign-in, kitchen, pool or import action.
  String error(Object e) => switch (e) {
    AuthFailure(kind: AuthFailureKind.invalidEmail) => errInvalidEmail,
    AuthFailure(kind: AuthFailureKind.wrongCode) => errWrongCode,
    AuthFailure(kind: AuthFailureKind.tooManyRequests) => errTooMany,
    AuthFailure(kind: AuthFailureKind.network) ||
    HouseholdFailure(kind: HouseholdFailureKind.network) ||
    PoolFailure(kind: PoolFailureKind.network) ||
    ImportFailure(kind: ImportFailureKind.network) => errNetwork,
    HouseholdFailure(kind: HouseholdFailureKind.invalidCode) => errInvalidCode,
    HouseholdFailure(kind: HouseholdFailureKind.kitchenFull) => errKitchenFull,
    HouseholdFailure(kind: HouseholdFailureKind.tooManyAttempts) => errTooManyCodes,
    ImportFailure(kind: ImportFailureKind.tooMany) => importErrTooMany,
    ImportFailure(kind: ImportFailureKind.tooLarge) => importErrTooLarge,
    ImportFailure(kind: ImportFailureKind.notSetUp) => importErrNotSetUp,
    _ => errUnknown,
  };

  String importProblem(ImportProblem p) => switch (p) {
    ImportProblem.unavailable => importErrUnavailable,
    ImportProblem.notRecipe => importErrNotRecipe,
    ImportProblem.noCredit => importErrNoCredit,
    ImportProblem.unknown => errUnknown,
  };

  String source(RecipeSource s) => switch (s) {
    RecipeSource.reel => sourceReel,
    RecipeSource.tiktok => sourceTiktok,
    RecipeSource.manual => sourceManual,
  };

  String duration(int minutes) {
    if (minutes < 60) return minutesShort(minutes);
    final h = minutes / 60;
    return hoursShort(h == h.roundToDouble() ? h.toInt().toString() : h.toStringAsFixed(1));
  }

  String difficulty(Difficulty d) => switch (d) {
    Difficulty.easy => difficultyEasy,
    Difficulty.medium => difficultyMedium,
    Difficulty.hard => difficultyHard,
  };

  String aisle(Aisle a) => switch (a) {
    Aisle.veg => aisleVeg,
    Aisle.meat => aisleMeat,
    Aisle.dairy => aisleDairy,
    Aisle.bakery => aisleBakery,
    Aisle.pantry => aislePantry,
    Aisle.frozen => aisleFrozen,
    Aisle.other => aisleOther,
  };

  String levelName(int level) => switch (level) {
    1 => levelName1,
    2 => levelName2,
    3 => levelName3,
    4 => levelName4,
    5 => levelName5,
    6 => levelName6,
    _ => levelName7,
  };

  String badge(KitchenBadge b) => switch (b) {
    KitchenBadge.firstReel => badgeFirstReel,
    KitchenBadge.freezerHero => badgeFreezerHero,
    KitchenBadge.tenNewDishes => badgeTenNew,
    KitchenBadge.veggieWeek => badgeVeggieWeek,
    KitchenBadge.perfectMonth => badgePerfectMonth,
  };

  /// Second line on a recipe card: "35 min · loved it".
  String recipeMeta(Recipe r) {
    final String tail;
    if (r.loved) {
      tail = lovedIt;
    } else if (r.timesCooked > 0) {
      tail = cookedTimes(r.timesCooked);
    } else if (r.freezes && r.portions >= 6) {
      tail = freezesWell;
    } else {
      tail = portions(r.portions);
    }
    return '${duration(r.minutes)} · $tail';
  }
}
