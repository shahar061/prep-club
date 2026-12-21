// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Prep Club';

  @override
  String get tagline => 'Turn reels into next week\'s menu.';

  @override
  String get loginBody =>
      'Save the recipes you find, pick the week\'s dishes together, and walk into the supermarket with one list.';

  @override
  String get continueApple => 'Continue with Apple';

  @override
  String get continueGoogle => 'Continue with Google';

  @override
  String get emailLink => 'Email me a sign-in link';

  @override
  String get inviteHint =>
      'Got an invite code from your partner? You\'ll join their kitchen right after signing in.';

  @override
  String get navPool => 'Pool';

  @override
  String get navPlan => 'Plan';

  @override
  String get navList => 'List';

  @override
  String get navKitchen => 'Kitchen';

  @override
  String cookDayIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Cook day in $days days',
      one: 'Cook day is tomorrow',
      zero: 'Cook day is today!',
    );
    return '$_temp0';
  }

  @override
  String get poolTitle => 'Our recipe pool';

  @override
  String streakShort(int weeks) {
    return '$weeks wk';
  }

  @override
  String streakLabel(int weeks) {
    return '$weeks-week cook-day streak';
  }

  @override
  String get nextWeeksMenu => 'Next week\'s menu';

  @override
  String ofTotal(int count, int total) {
    return '$count / $total';
  }

  @override
  String partnerSwiped(int count) {
    return 'Partner swiped $count. Your turn!';
  }

  @override
  String get planTogether => 'Plan together';

  @override
  String searchHint(int count) {
    return 'Search $count recipes';
  }

  @override
  String get addFromLink => 'Add a recipe from a link';

  @override
  String get filterAll => 'All';

  @override
  String get filterNotTried => 'Not tried yet';

  @override
  String get filterQuick => 'Under 30 min';

  @override
  String get filterVeggie => 'Veggie';

  @override
  String get sourceReel => 'Reel';

  @override
  String get sourceTiktok => 'TikTok';

  @override
  String get sourceManual => 'Typed in';

  @override
  String get badgeNew => 'NEW';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String hoursShort(String hours) {
    return '$hours h';
  }

  @override
  String portions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portions',
      one: '1 portion',
    );
    return '$_temp0';
  }

  @override
  String cookedTimes(int count) {
    return 'cooked $count×';
  }

  @override
  String get lovedIt => 'loved it';

  @override
  String get freezesWell => 'freezes well';

  @override
  String get notTriedYet => 'not tried yet';

  @override
  String get emptyPoolTitle => 'No recipes here yet';

  @override
  String get emptyPoolBody => 'Try another filter, or add one from a reel.';

  @override
  String get importTitle => 'Add a recipe';

  @override
  String get importIntro =>
      'Paste a link to an Instagram reel or a TikTok. We grab the video and turn it into a recipe card.';

  @override
  String get importLinkLabel => 'Link';

  @override
  String get importPaste => 'Paste';

  @override
  String get importStart => 'Cook it up';

  @override
  String importSharedFrom(String source) {
    return 'Shared from $source';
  }

  @override
  String get importCooking => 'Cooking up your recipe…';

  @override
  String get importStepFetch => 'Grabbed the video and caption';

  @override
  String get importStepWatch => 'Watched and listened';

  @override
  String get importStepWrite => 'Writing ingredients and steps';

  @override
  String get importDraft => 'Draft';

  @override
  String importCounts(int ingredients, int steps) {
    return '$ingredients ingredients · $steps steps';
  }

  @override
  String importGuessNote(String name) {
    return 'The amount of $name wasn\'t said. We guessed: you can fix it on the recipe.';
  }

  @override
  String get importSave => 'Save to our pool';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String get importCloseHint =>
      'You can close the app. We\'ll ping you when it\'s ready.';

  @override
  String get importNotSupported => 'That link isn\'t from Instagram or TikTok.';

  @override
  String get importTip => 'Soon: tap Share on any reel and pick Prep Club.';

  @override
  String get importSaved => 'Saved to the pool!';

  @override
  String get importAnother => 'Try another link';

  @override
  String get watchVideo => 'Watch video';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get freezesOk => 'Freezes OK';

  @override
  String get notCookedYet => 'Not cooked yet';

  @override
  String cookedCount(int count) {
    return 'Cooked $count×';
  }

  @override
  String get ingredients => 'Ingredients';

  @override
  String get steps => 'Steps';

  @override
  String get addToNextWeek => 'Add to next week';

  @override
  String get onNextWeeksMenu => 'On next week\'s menu';

  @override
  String get fewerPortions => 'Fewer portions';

  @override
  String get morePortions => 'More portions';

  @override
  String get guessedAmount => 'Guessed amount: check it';

  @override
  String get recipeNotFound => 'This recipe isn\'t in the pool anymore.';

  @override
  String get back => 'Back';

  @override
  String pickedOf(int count, int total) {
    return '$count of $total picked';
  }

  @override
  String get planTitle => 'What are we cooking?';

  @override
  String get planSubtitle => 'When you both say yes, it goes on the menu.';

  @override
  String get partnerSaidYes => 'Partner said yes';

  @override
  String get swipeNo => 'Not this week';

  @override
  String get swipeYes => 'Yes, let\'s cook it';

  @override
  String get itsAMatch => 'It\'s a match!';

  @override
  String matchBody(String name) {
    return 'You both want $name. It\'s on next week\'s menu.';
  }

  @override
  String xpForBoth(int xp) {
    return '+$xp XP for both of you';
  }

  @override
  String get keepSwiping => 'Keep swiping';

  @override
  String get seeMenu => 'See the menu';

  @override
  String get deckEmptyTitle => 'You\'ve seen them all';

  @override
  String get deckEmptyBody =>
      'Add more recipes, or go back through the ones you skipped.';

  @override
  String get startOver => 'Start over';

  @override
  String cookDayDate(String date) {
    return 'Cook day: $date';
  }

  @override
  String dishesOf(int count, int total) {
    return '$count / $total dishes';
  }

  @override
  String portionsTotal(int count) {
    return '$count portions';
  }

  @override
  String cookTimeTotal(String hours) {
    return '~$hours h cook time';
  }

  @override
  String get pickOneMore => 'Pick one more (or surprise us)';

  @override
  String get buildList => 'Build shopping list';

  @override
  String buildListHint(int count) {
    return '$count items, merged and grouped by aisle';
  }

  @override
  String get removeDish => 'Remove from menu';

  @override
  String get menuEmpty => 'Nothing on the menu yet. Swipe to plan together.';

  @override
  String get shoppingTitle => 'Shopping list';

  @override
  String inCart(int done, int total) {
    return '$done of $total in the cart';
  }

  @override
  String get aisleVeg => 'Veg & fruit';

  @override
  String get aisleMeat => 'Meat & fish';

  @override
  String get aisleDairy => 'Dairy & eggs';

  @override
  String get aisleBakery => 'Bakery';

  @override
  String get aislePantry => 'Pantry';

  @override
  String get aisleFrozen => 'Frozen';

  @override
  String get aisleOther => 'Other';

  @override
  String get listEmpty =>
      'Your list is empty. Add dishes to next week\'s menu first.';

  @override
  String inDishes(int count) {
    return 'in $count dishes';
  }

  @override
  String get allInCart => 'All in the cart. Nice teamwork!';

  @override
  String get uncheckAll => 'Uncheck all';

  @override
  String get kitchenTitle => 'Our kitchen';

  @override
  String levelN(int level) {
    return 'Level $level';
  }

  @override
  String get levelName1 => 'Dishwashers';

  @override
  String get levelName2 => 'Line cooks';

  @override
  String get levelName3 => 'Prep cooks';

  @override
  String get levelName4 => 'Sous chefs';

  @override
  String get levelName5 => 'Head chefs';

  @override
  String get levelName6 => 'Executive chefs';

  @override
  String get levelName7 => 'Kitchen legends';

  @override
  String xpToNext(int xp, int next, String name) {
    return '$xp / $next XP to $name';
  }

  @override
  String get maxLevel => 'Top level reached!';

  @override
  String get streakTitle => 'Cook-day streak';

  @override
  String weeksInARow(int count) {
    return '$count weeks';
  }

  @override
  String get skipExplainer =>
      'Dashed week = a skip you used. You get one free skip a month, so a holiday never breaks the streak.';

  @override
  String get badgesTitle => 'Badges';

  @override
  String get badgeFirstReel => 'First reel';

  @override
  String get badgeFreezerHero => 'Freezer hero';

  @override
  String get badgeTenNew => '10 new dishes';

  @override
  String get badgeVeggieWeek => 'Veggie week';

  @override
  String get badgePerfectMonth => 'Perfect month';

  @override
  String badgeLocked(String name) {
    return '$name (locked)';
  }

  @override
  String get statCooked => 'dishes cooked';

  @override
  String get statInPool => 'in the pool';

  @override
  String get statNeverTried => 'never tried';

  @override
  String get inviteTitle => 'Kitchen invite code';

  @override
  String get share => 'Share';

  @override
  String get codeCopied => 'Invite code copied';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get profile => 'Your profile';

  @override
  String get profileHint => 'Name, photo, sign-in method';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get hebrew => 'עברית';

  @override
  String get recipesWrittenIn => 'Recipes written in';

  @override
  String get sameAsApp => 'Same as app';

  @override
  String get units => 'Units';

  @override
  String get metric => 'Metric (g, ml)';

  @override
  String get ourKitchen => 'Our kitchen';

  @override
  String get members => 'Members';

  @override
  String membersValue(int count) {
    return '$count · Invite';
  }

  @override
  String get cookDay => 'Cook day';

  @override
  String get shoppingDay => 'Shopping day';

  @override
  String get dishesPerWeek => 'Dishes per week';

  @override
  String get notificationsAndFun => 'Notifications and fun';

  @override
  String get notifPlan => 'Planning nudge';

  @override
  String get notifPlanHint => 'Thursday 19:00';

  @override
  String get notifList => 'Shopping list ready';

  @override
  String get notifListHint => 'Friday morning';

  @override
  String get notifReady => 'Recipe imported';

  @override
  String get notifReadyHint => 'When a reel is processed';

  @override
  String get notifStreak => 'Streak reminder';

  @override
  String get notifStreakHint => 'Saturday if nothing is marked';

  @override
  String get notifParty => 'Celebrations';

  @override
  String get notifPartyHint => 'Confetti and sounds on a match';

  @override
  String get haptics => 'Haptics';

  @override
  String get hapticsHint => 'Little buzz on taps';

  @override
  String get pushLimit => 'We send at most 3 notifications a week.';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account and data';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get you => 'You';
}
