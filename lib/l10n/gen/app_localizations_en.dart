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
  String get emailLink => 'Sign in with an email code';

  @override
  String get inviteHint =>
      'Got an invite code from your partner? You\'ll enter it right after signing in.';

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
  String get importStepFetch => 'Getting the video and caption';

  @override
  String get importStepWatch => 'Watching, listening and writing it down';

  @override
  String get importDraft => 'Draft';

  @override
  String importCounts(int ingredients, int steps) {
    return '$ingredients ingredients · $steps steps';
  }

  @override
  String importGuessNote(String name) {
    return 'The amount of $name wasn\'t said, so this is our guess.';
  }

  @override
  String get importSave => 'Save to our pool';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String get importCloseHint =>
      'You can close this. The recipe will be waiting on the pool screen.';

  @override
  String get importNotSupported => 'That link isn\'t from Instagram or TikTok.';

  @override
  String get importTip =>
      'Quicker: tap Share on a reel or TikTok and pick Prep Club.';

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

  @override
  String get emailTitle => 'Sign in with email';

  @override
  String get emailHint =>
      'We\'ll email you a one-time code. No password to remember.';

  @override
  String get emailField => 'Email';

  @override
  String get sendCode => 'Send code';

  @override
  String codeSentTo(String email) {
    return 'We sent a code to $email';
  }

  @override
  String get codeField => 'Code from the email';

  @override
  String get verifyCode => 'Sign in';

  @override
  String get useOtherEmail => 'Use another email';

  @override
  String get resendCode => 'Send a new code';

  @override
  String demoCodeHint(String code) {
    return 'Demo mode: the code is $code';
  }

  @override
  String get errInvalidEmail => 'That email doesn\'t look right.';

  @override
  String get errWrongCode =>
      'That code didn\'t work. Check it or ask for a new one.';

  @override
  String get errTooMany => 'Too many tries. Wait a few minutes and try again.';

  @override
  String get errNetwork => 'Can\'t reach the server. Check your connection.';

  @override
  String get errUnknown => 'Something went wrong. Try again.';

  @override
  String get loadingKitchen => 'Opening your kitchen…';

  @override
  String get retry => 'Try again';

  @override
  String get setupTitle => 'Set up your kitchen';

  @override
  String get setupBody =>
      'One kitchen per couple: you share the recipe pool, the menu and the shopping list.';

  @override
  String get yourName => 'Your name';

  @override
  String get yourNameHint => 'So your partner knows who picked what';

  @override
  String get createKitchen => 'Start a new kitchen';

  @override
  String get createKitchenHint => 'You\'ll get a code to send your partner.';

  @override
  String get kitchenName => 'Kitchen name';

  @override
  String get defaultKitchenName => 'Our kitchen';

  @override
  String get createCta => 'Create kitchen';

  @override
  String get joinKitchen => 'Join my partner\'s kitchen';

  @override
  String get joinKitchenHint => 'Ask them for the code on their Kitchen tab.';

  @override
  String get inviteCodeField => 'Invite code';

  @override
  String get joinCta => 'Join kitchen';

  @override
  String get errInvalidCode =>
      'No kitchen has that code. Check it and try again.';

  @override
  String get errKitchenFull => 'That kitchen is full.';

  @override
  String get errTooManyCodes => 'Too many wrong codes. Try again in an hour.';

  @override
  String get errNameRequired => 'Add your name first.';

  @override
  String get inviteWaiting =>
      'Send this to your partner so you share one pool.';

  @override
  String inviteShareText(String code) {
    return 'Join our kitchen on Prep Club with the code $code';
  }

  @override
  String get membersTitle => 'Kitchen members';

  @override
  String youSuffix(String name) {
    return '$name (you)';
  }

  @override
  String get newCode => 'New code';

  @override
  String get newCodeHint => 'Makes a fresh code. The old one stops working.';

  @override
  String get joinOtherKitchen => 'Join a different kitchen';

  @override
  String get leaveKitchen => 'Leave this kitchen';

  @override
  String leaveKitchenConfirm(String kitchen) {
    return 'Leave $kitchen? If you\'re the last one in it, it\'s deleted with all its recipes.';
  }

  @override
  String switchKitchenConfirm(String kitchen) {
    return 'Joining another kitchen takes you out of $kitchen. If you\'re the last one in it, it\'s deleted with all its recipes.';
  }

  @override
  String get leave => 'Leave';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get deleteAccountConfirm =>
      'This deletes your account and signs you out. Your partner keeps the kitchen.';

  @override
  String get delete => 'Delete';

  @override
  String get newPoolTitle => 'Your pool is empty';

  @override
  String get newPoolBody => 'Add a recipe and it shows up on both your phones.';

  @override
  String addStarters(int count) {
    return 'Start with $count classics';
  }

  @override
  String get loveRecipe => 'We love this one';

  @override
  String get unloveRecipe => 'Take back the love';

  @override
  String get moreActions => 'More';

  @override
  String get markCooked => 'We cooked it';

  @override
  String get removeFromPool => 'Remove from the pool';

  @override
  String recipeRemoved(String name) {
    return '$name left the pool';
  }

  @override
  String get undo => 'Undo';

  @override
  String get importPickVideo => 'Use a video from my phone';

  @override
  String get importRunning => 'Cooking up a recipe…';

  @override
  String get importReady => 'Ready to save';

  @override
  String get importFailedTitle => 'That one didn\'t work';

  @override
  String get importErrUnavailable =>
      'We couldn\'t open this post. It may be private, or the site turned us away. Save the video to your phone and add it from there.';

  @override
  String get importErrNotRecipe => 'We couldn\'t find a recipe in it.';

  @override
  String get importErrNoCredit =>
      'The AI credit has run out. Top up OpenRouter to keep importing.';

  @override
  String get importErrTooMany =>
      'That\'s 30 imports in a day. Try again tomorrow.';

  @override
  String get importErrTooLarge =>
      'That video is over 45 MB. Trim it and try again.';

  @override
  String get importErrNotSetUp => 'Importing isn\'t switched on yet.';

  @override
  String get importDismiss => 'Don\'t save it';
}
