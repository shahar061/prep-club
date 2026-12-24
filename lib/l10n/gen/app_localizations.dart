import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_he.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('he'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Prep Club'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Turn reels into next week\'s menu.'**
  String get tagline;

  /// No description provided for @loginBody.
  ///
  /// In en, this message translates to:
  /// **'Save the recipes you find, pick the week\'s dishes together, and walk into the supermarket with one list.'**
  String get loginBody;

  /// No description provided for @continueApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueApple;

  /// No description provided for @continueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueGoogle;

  /// No description provided for @emailLink.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an email code'**
  String get emailLink;

  /// No description provided for @inviteHint.
  ///
  /// In en, this message translates to:
  /// **'Got an invite code from your partner? You\'ll enter it right after signing in.'**
  String get inviteHint;

  /// No description provided for @navPool.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get navPool;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get navList;

  /// No description provided for @navKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get navKitchen;

  /// No description provided for @cookDayIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Cook day is today!} =1{Cook day is tomorrow} other{Cook day in {days} days}}'**
  String cookDayIn(int days);

  /// No description provided for @poolTitle.
  ///
  /// In en, this message translates to:
  /// **'Our recipe pool'**
  String get poolTitle;

  /// No description provided for @streakShort.
  ///
  /// In en, this message translates to:
  /// **'{weeks} wk'**
  String streakShort(int weeks);

  /// No description provided for @streakLabel.
  ///
  /// In en, this message translates to:
  /// **'{weeks}-week cook-day streak'**
  String streakLabel(int weeks);

  /// No description provided for @nextWeeksMenu.
  ///
  /// In en, this message translates to:
  /// **'Next week\'s menu'**
  String get nextWeeksMenu;

  /// No description provided for @ofTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} / {total}'**
  String ofTotal(int count, int total);

  /// No description provided for @partnerSwiped.
  ///
  /// In en, this message translates to:
  /// **'Partner swiped {count}. Your turn!'**
  String partnerSwiped(int count);

  /// No description provided for @planTogether.
  ///
  /// In en, this message translates to:
  /// **'Plan together'**
  String get planTogether;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search {count} recipes'**
  String searchHint(int count);

  /// No description provided for @addFromLink.
  ///
  /// In en, this message translates to:
  /// **'Add a recipe from a link'**
  String get addFromLink;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterNotTried.
  ///
  /// In en, this message translates to:
  /// **'Not tried yet'**
  String get filterNotTried;

  /// No description provided for @filterQuick.
  ///
  /// In en, this message translates to:
  /// **'Under 30 min'**
  String get filterQuick;

  /// No description provided for @filterVeggie.
  ///
  /// In en, this message translates to:
  /// **'Veggie'**
  String get filterVeggie;

  /// No description provided for @sourceReel.
  ///
  /// In en, this message translates to:
  /// **'Reel'**
  String get sourceReel;

  /// No description provided for @sourceTiktok.
  ///
  /// In en, this message translates to:
  /// **'TikTok'**
  String get sourceTiktok;

  /// No description provided for @sourceManual.
  ///
  /// In en, this message translates to:
  /// **'Typed in'**
  String get sourceManual;

  /// No description provided for @badgeNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get badgeNew;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hoursShort(String hours);

  /// No description provided for @portions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 portion} other{{count} portions}}'**
  String portions(int count);

  /// No description provided for @cookedTimes.
  ///
  /// In en, this message translates to:
  /// **'cooked {count}×'**
  String cookedTimes(int count);

  /// No description provided for @lovedIt.
  ///
  /// In en, this message translates to:
  /// **'loved it'**
  String get lovedIt;

  /// No description provided for @freezesWell.
  ///
  /// In en, this message translates to:
  /// **'freezes well'**
  String get freezesWell;

  /// No description provided for @notTriedYet.
  ///
  /// In en, this message translates to:
  /// **'not tried yet'**
  String get notTriedYet;

  /// No description provided for @emptyPoolTitle.
  ///
  /// In en, this message translates to:
  /// **'No recipes here yet'**
  String get emptyPoolTitle;

  /// No description provided for @emptyPoolBody.
  ///
  /// In en, this message translates to:
  /// **'Try another filter, or add one from a reel.'**
  String get emptyPoolBody;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a recipe'**
  String get importTitle;

  /// No description provided for @importIntro.
  ///
  /// In en, this message translates to:
  /// **'Paste a link to an Instagram reel or a TikTok. We grab the video and turn it into a recipe card.'**
  String get importIntro;

  /// No description provided for @importLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get importLinkLabel;

  /// No description provided for @importPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get importPaste;

  /// No description provided for @importStart.
  ///
  /// In en, this message translates to:
  /// **'Cook it up'**
  String get importStart;

  /// No description provided for @importSharedFrom.
  ///
  /// In en, this message translates to:
  /// **'Shared from {source}'**
  String importSharedFrom(String source);

  /// No description provided for @importCooking.
  ///
  /// In en, this message translates to:
  /// **'Cooking up your recipe…'**
  String get importCooking;

  /// No description provided for @importStepFetch.
  ///
  /// In en, this message translates to:
  /// **'Getting the video and caption'**
  String get importStepFetch;

  /// No description provided for @importStepWatch.
  ///
  /// In en, this message translates to:
  /// **'Watching, listening and writing it down'**
  String get importStepWatch;

  /// No description provided for @importDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get importDraft;

  /// No description provided for @importCounts.
  ///
  /// In en, this message translates to:
  /// **'{ingredients} ingredients · {steps} steps'**
  String importCounts(int ingredients, int steps);

  /// No description provided for @importGuessNote.
  ///
  /// In en, this message translates to:
  /// **'The amount of {name} wasn\'t said, so this is our guess.'**
  String importGuessNote(String name);

  /// No description provided for @importSave.
  ///
  /// In en, this message translates to:
  /// **'Save to our pool'**
  String get importSave;

  /// No description provided for @xpGain.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String xpGain(int xp);

  /// No description provided for @importCloseHint.
  ///
  /// In en, this message translates to:
  /// **'You can close this. The recipe will be waiting on the pool screen.'**
  String get importCloseHint;

  /// No description provided for @importNotSupported.
  ///
  /// In en, this message translates to:
  /// **'That link isn\'t from Instagram or TikTok.'**
  String get importNotSupported;

  /// No description provided for @importTip.
  ///
  /// In en, this message translates to:
  /// **'Quicker: tap Share on a reel or TikTok and pick Prep Club.'**
  String get importTip;

  /// No description provided for @importSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to the pool!'**
  String get importSaved;

  /// No description provided for @importAnother.
  ///
  /// In en, this message translates to:
  /// **'Try another link'**
  String get importAnother;

  /// No description provided for @watchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get watchVideo;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @freezesOk.
  ///
  /// In en, this message translates to:
  /// **'Freezes OK'**
  String get freezesOk;

  /// No description provided for @notCookedYet.
  ///
  /// In en, this message translates to:
  /// **'Not cooked yet'**
  String get notCookedYet;

  /// No description provided for @cookedCount.
  ///
  /// In en, this message translates to:
  /// **'Cooked {count}×'**
  String cookedCount(int count);

  /// No description provided for @ingredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// No description provided for @addToNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Add to next week'**
  String get addToNextWeek;

  /// No description provided for @onNextWeeksMenu.
  ///
  /// In en, this message translates to:
  /// **'On next week\'s menu'**
  String get onNextWeeksMenu;

  /// No description provided for @fewerPortions.
  ///
  /// In en, this message translates to:
  /// **'Fewer portions'**
  String get fewerPortions;

  /// No description provided for @morePortions.
  ///
  /// In en, this message translates to:
  /// **'More portions'**
  String get morePortions;

  /// No description provided for @guessedAmount.
  ///
  /// In en, this message translates to:
  /// **'Guessed amount: check it'**
  String get guessedAmount;

  /// No description provided for @recipeNotFound.
  ///
  /// In en, this message translates to:
  /// **'This recipe isn\'t in the pool anymore.'**
  String get recipeNotFound;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @pickedOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} picked'**
  String pickedOf(int count, int total);

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'What are we cooking?'**
  String get planTitle;

  /// No description provided for @planSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When you both say yes, it goes on the menu.'**
  String get planSubtitle;

  /// No description provided for @partnerSaidYes.
  ///
  /// In en, this message translates to:
  /// **'Partner said yes'**
  String get partnerSaidYes;

  /// No description provided for @swipeNo.
  ///
  /// In en, this message translates to:
  /// **'Not this week'**
  String get swipeNo;

  /// No description provided for @swipeYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, let\'s cook it'**
  String get swipeYes;

  /// No description provided for @itsAMatch.
  ///
  /// In en, this message translates to:
  /// **'It\'s a match!'**
  String get itsAMatch;

  /// No description provided for @matchBody.
  ///
  /// In en, this message translates to:
  /// **'You both want {name}. It\'s on next week\'s menu.'**
  String matchBody(String name);

  /// No description provided for @xpForBoth.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP for both of you'**
  String xpForBoth(int xp);

  /// No description provided for @keepSwiping.
  ///
  /// In en, this message translates to:
  /// **'Keep swiping'**
  String get keepSwiping;

  /// No description provided for @seeMenu.
  ///
  /// In en, this message translates to:
  /// **'See the menu'**
  String get seeMenu;

  /// No description provided for @deckEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen them all'**
  String get deckEmptyTitle;

  /// No description provided for @deckEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add more recipes, or go back through the ones you skipped.'**
  String get deckEmptyBody;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// No description provided for @cookDayDate.
  ///
  /// In en, this message translates to:
  /// **'Cook day: {date}'**
  String cookDayDate(String date);

  /// No description provided for @dishesOf.
  ///
  /// In en, this message translates to:
  /// **'{count} / {total} dishes'**
  String dishesOf(int count, int total);

  /// No description provided for @portionsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} portions'**
  String portionsTotal(int count);

  /// No description provided for @cookTimeTotal.
  ///
  /// In en, this message translates to:
  /// **'~{hours} h cook time'**
  String cookTimeTotal(String hours);

  /// No description provided for @pickOneMore.
  ///
  /// In en, this message translates to:
  /// **'Pick one more (or surprise us)'**
  String get pickOneMore;

  /// No description provided for @buildList.
  ///
  /// In en, this message translates to:
  /// **'Build shopping list'**
  String get buildList;

  /// No description provided for @buildListHint.
  ///
  /// In en, this message translates to:
  /// **'{count} items, merged and grouped by aisle'**
  String buildListHint(int count);

  /// No description provided for @removeDish.
  ///
  /// In en, this message translates to:
  /// **'Remove from menu'**
  String get removeDish;

  /// No description provided for @menuEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the menu yet. Swipe to plan together.'**
  String get menuEmpty;

  /// No description provided for @shoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get shoppingTitle;

  /// No description provided for @inCart.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} in the cart'**
  String inCart(int done, int total);

  /// No description provided for @aisleVeg.
  ///
  /// In en, this message translates to:
  /// **'Veg & fruit'**
  String get aisleVeg;

  /// No description provided for @aisleMeat.
  ///
  /// In en, this message translates to:
  /// **'Meat & fish'**
  String get aisleMeat;

  /// No description provided for @aisleDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy & eggs'**
  String get aisleDairy;

  /// No description provided for @aisleBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get aisleBakery;

  /// No description provided for @aislePantry.
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get aislePantry;

  /// No description provided for @aisleFrozen.
  ///
  /// In en, this message translates to:
  /// **'Frozen'**
  String get aisleFrozen;

  /// No description provided for @aisleOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get aisleOther;

  /// No description provided for @listEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your list is empty. Add dishes to next week\'s menu first.'**
  String get listEmpty;

  /// No description provided for @inDishes.
  ///
  /// In en, this message translates to:
  /// **'in {count} dishes'**
  String inDishes(int count);

  /// No description provided for @allInCart.
  ///
  /// In en, this message translates to:
  /// **'All in the cart. Nice teamwork!'**
  String get allInCart;

  /// No description provided for @uncheckAll.
  ///
  /// In en, this message translates to:
  /// **'Uncheck all'**
  String get uncheckAll;

  /// No description provided for @kitchenTitle.
  ///
  /// In en, this message translates to:
  /// **'Our kitchen'**
  String get kitchenTitle;

  /// No description provided for @levelN.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelN(int level);

  /// No description provided for @levelName1.
  ///
  /// In en, this message translates to:
  /// **'Dishwashers'**
  String get levelName1;

  /// No description provided for @levelName2.
  ///
  /// In en, this message translates to:
  /// **'Line cooks'**
  String get levelName2;

  /// No description provided for @levelName3.
  ///
  /// In en, this message translates to:
  /// **'Prep cooks'**
  String get levelName3;

  /// No description provided for @levelName4.
  ///
  /// In en, this message translates to:
  /// **'Sous chefs'**
  String get levelName4;

  /// No description provided for @levelName5.
  ///
  /// In en, this message translates to:
  /// **'Head chefs'**
  String get levelName5;

  /// No description provided for @levelName6.
  ///
  /// In en, this message translates to:
  /// **'Executive chefs'**
  String get levelName6;

  /// No description provided for @levelName7.
  ///
  /// In en, this message translates to:
  /// **'Kitchen legends'**
  String get levelName7;

  /// No description provided for @xpToNext.
  ///
  /// In en, this message translates to:
  /// **'{xp} / {next} XP to {name}'**
  String xpToNext(int xp, int next, String name);

  /// No description provided for @maxLevel.
  ///
  /// In en, this message translates to:
  /// **'Top level reached!'**
  String get maxLevel;

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'Cook-day streak'**
  String get streakTitle;

  /// No description provided for @weeksInARow.
  ///
  /// In en, this message translates to:
  /// **'{count} weeks'**
  String weeksInARow(int count);

  /// No description provided for @skipExplainer.
  ///
  /// In en, this message translates to:
  /// **'Dashed week = a skip you used. You get one free skip a month, so a holiday never breaks the streak.'**
  String get skipExplainer;

  /// No description provided for @badgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badgesTitle;

  /// No description provided for @badgeFirstReel.
  ///
  /// In en, this message translates to:
  /// **'First reel'**
  String get badgeFirstReel;

  /// No description provided for @badgeFreezerHero.
  ///
  /// In en, this message translates to:
  /// **'Freezer hero'**
  String get badgeFreezerHero;

  /// No description provided for @badgeTenNew.
  ///
  /// In en, this message translates to:
  /// **'10 new dishes'**
  String get badgeTenNew;

  /// No description provided for @badgeVeggieWeek.
  ///
  /// In en, this message translates to:
  /// **'Veggie week'**
  String get badgeVeggieWeek;

  /// No description provided for @badgePerfectMonth.
  ///
  /// In en, this message translates to:
  /// **'Perfect month'**
  String get badgePerfectMonth;

  /// No description provided for @badgeLocked.
  ///
  /// In en, this message translates to:
  /// **'{name} (locked)'**
  String badgeLocked(String name);

  /// No description provided for @statCooked.
  ///
  /// In en, this message translates to:
  /// **'dishes cooked'**
  String get statCooked;

  /// No description provided for @statInPool.
  ///
  /// In en, this message translates to:
  /// **'in the pool'**
  String get statInPool;

  /// No description provided for @statNeverTried.
  ///
  /// In en, this message translates to:
  /// **'never tried'**
  String get statNeverTried;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen invite code'**
  String get inviteTitle;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied'**
  String get codeCopied;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profile;

  /// No description provided for @profileHint.
  ///
  /// In en, this message translates to:
  /// **'Name, photo, sign-in method'**
  String get profileHint;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @hebrew.
  ///
  /// In en, this message translates to:
  /// **'עברית'**
  String get hebrew;

  /// No description provided for @recipesWrittenIn.
  ///
  /// In en, this message translates to:
  /// **'Recipes written in'**
  String get recipesWrittenIn;

  /// No description provided for @sameAsApp.
  ///
  /// In en, this message translates to:
  /// **'Same as app'**
  String get sameAsApp;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @metric.
  ///
  /// In en, this message translates to:
  /// **'Metric (g, ml)'**
  String get metric;

  /// No description provided for @ourKitchen.
  ///
  /// In en, this message translates to:
  /// **'Our kitchen'**
  String get ourKitchen;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @membersValue.
  ///
  /// In en, this message translates to:
  /// **'{count} · Invite'**
  String membersValue(int count);

  /// No description provided for @cookDay.
  ///
  /// In en, this message translates to:
  /// **'Cook day'**
  String get cookDay;

  /// No description provided for @shoppingDay.
  ///
  /// In en, this message translates to:
  /// **'Shopping day'**
  String get shoppingDay;

  /// No description provided for @dishesPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Dishes per week'**
  String get dishesPerWeek;

  /// No description provided for @notificationsAndFun.
  ///
  /// In en, this message translates to:
  /// **'Notifications and fun'**
  String get notificationsAndFun;

  /// No description provided for @notifPlan.
  ///
  /// In en, this message translates to:
  /// **'Planning nudge'**
  String get notifPlan;

  /// No description provided for @notifPlanHint.
  ///
  /// In en, this message translates to:
  /// **'Thursday 19:00'**
  String get notifPlanHint;

  /// No description provided for @notifList.
  ///
  /// In en, this message translates to:
  /// **'Shopping list ready'**
  String get notifList;

  /// No description provided for @notifListHint.
  ///
  /// In en, this message translates to:
  /// **'Friday morning'**
  String get notifListHint;

  /// No description provided for @notifReady.
  ///
  /// In en, this message translates to:
  /// **'Recipe imported'**
  String get notifReady;

  /// No description provided for @notifReadyHint.
  ///
  /// In en, this message translates to:
  /// **'When a reel is processed'**
  String get notifReadyHint;

  /// No description provided for @notifStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak reminder'**
  String get notifStreak;

  /// No description provided for @notifStreakHint.
  ///
  /// In en, this message translates to:
  /// **'Saturday if nothing is marked'**
  String get notifStreakHint;

  /// No description provided for @notifParty.
  ///
  /// In en, this message translates to:
  /// **'Celebrations'**
  String get notifParty;

  /// No description provided for @notifPartyHint.
  ///
  /// In en, this message translates to:
  /// **'Confetti and sounds on a match'**
  String get notifPartyHint;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get haptics;

  /// No description provided for @hapticsHint.
  ///
  /// In en, this message translates to:
  /// **'Little buzz on taps'**
  String get hapticsHint;

  /// No description provided for @pushLimit.
  ///
  /// In en, this message translates to:
  /// **'We send at most 3 notifications a week.'**
  String get pushLimit;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account and data'**
  String get deleteAccount;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @emailTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get emailTitle;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email you a one-time code. No password to remember.'**
  String get emailHint;

  /// No description provided for @emailField.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailField;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {email}'**
  String codeSentTo(String email);

  /// No description provided for @codeField.
  ///
  /// In en, this message translates to:
  /// **'Code from the email'**
  String get codeField;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get verifyCode;

  /// No description provided for @useOtherEmail.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get useOtherEmail;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get resendCode;

  /// No description provided for @demoCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: the code is {code}'**
  String demoCodeHint(String code);

  /// No description provided for @errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email doesn\'t look right.'**
  String get errInvalidEmail;

  /// No description provided for @errWrongCode.
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t work. Check it or ask for a new one.'**
  String get errWrongCode;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a few minutes and try again.'**
  String get errTooMany;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection.'**
  String get errNetwork;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errUnknown;

  /// No description provided for @loadingKitchen.
  ///
  /// In en, this message translates to:
  /// **'Opening your kitchen…'**
  String get loadingKitchen;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your kitchen'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'One kitchen per couple: you share the recipe pool, the menu and the shopping list.'**
  String get setupBody;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @yourNameHint.
  ///
  /// In en, this message translates to:
  /// **'So your partner knows who picked what'**
  String get yourNameHint;

  /// No description provided for @createKitchen.
  ///
  /// In en, this message translates to:
  /// **'Start a new kitchen'**
  String get createKitchen;

  /// No description provided for @createKitchenHint.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get a code to send your partner.'**
  String get createKitchenHint;

  /// No description provided for @kitchenName.
  ///
  /// In en, this message translates to:
  /// **'Kitchen name'**
  String get kitchenName;

  /// No description provided for @defaultKitchenName.
  ///
  /// In en, this message translates to:
  /// **'Our kitchen'**
  String get defaultKitchenName;

  /// No description provided for @createCta.
  ///
  /// In en, this message translates to:
  /// **'Create kitchen'**
  String get createCta;

  /// No description provided for @joinKitchen.
  ///
  /// In en, this message translates to:
  /// **'Join my partner\'s kitchen'**
  String get joinKitchen;

  /// No description provided for @joinKitchenHint.
  ///
  /// In en, this message translates to:
  /// **'Ask them for the code on their Kitchen tab.'**
  String get joinKitchenHint;

  /// No description provided for @inviteCodeField.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCodeField;

  /// No description provided for @joinCta.
  ///
  /// In en, this message translates to:
  /// **'Join kitchen'**
  String get joinCta;

  /// No description provided for @errInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'No kitchen has that code. Check it and try again.'**
  String get errInvalidCode;

  /// No description provided for @errKitchenFull.
  ///
  /// In en, this message translates to:
  /// **'That kitchen is full.'**
  String get errKitchenFull;

  /// No description provided for @errTooManyCodes.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Try again in an hour.'**
  String get errTooManyCodes;

  /// No description provided for @errNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Add your name first.'**
  String get errNameRequired;

  /// No description provided for @inviteWaiting.
  ///
  /// In en, this message translates to:
  /// **'Send this to your partner so you share one pool.'**
  String get inviteWaiting;

  /// No description provided for @inviteShareText.
  ///
  /// In en, this message translates to:
  /// **'Join our kitchen on Prep Club with the code {code}'**
  String inviteShareText(String code);

  /// No description provided for @membersTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen members'**
  String get membersTitle;

  /// No description provided for @youSuffix.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String youSuffix(String name);

  /// No description provided for @newCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get newCode;

  /// No description provided for @newCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Makes a fresh code. The old one stops working.'**
  String get newCodeHint;

  /// No description provided for @joinOtherKitchen.
  ///
  /// In en, this message translates to:
  /// **'Join a different kitchen'**
  String get joinOtherKitchen;

  /// No description provided for @leaveKitchen.
  ///
  /// In en, this message translates to:
  /// **'Leave this kitchen'**
  String get leaveKitchen;

  /// No description provided for @leaveKitchenConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave {kitchen}? If you\'re the last one in it, it\'s deleted with all its recipes.'**
  String leaveKitchenConfirm(String kitchen);

  /// No description provided for @switchKitchenConfirm.
  ///
  /// In en, this message translates to:
  /// **'Joining another kitchen takes you out of {kitchen}. If you\'re the last one in it, it\'s deleted with all its recipes.'**
  String switchKitchenConfirm(String kitchen);

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account and signs you out. Your partner keeps the kitchen.'**
  String get deleteAccountConfirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @newPoolTitle.
  ///
  /// In en, this message translates to:
  /// **'Your pool is empty'**
  String get newPoolTitle;

  /// No description provided for @newPoolBody.
  ///
  /// In en, this message translates to:
  /// **'Add a recipe and it shows up on both your phones.'**
  String get newPoolBody;

  /// No description provided for @addStarters.
  ///
  /// In en, this message translates to:
  /// **'Start with {count} classics'**
  String addStarters(int count);

  /// No description provided for @loveRecipe.
  ///
  /// In en, this message translates to:
  /// **'We love this one'**
  String get loveRecipe;

  /// No description provided for @unloveRecipe.
  ///
  /// In en, this message translates to:
  /// **'Take back the love'**
  String get unloveRecipe;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreActions;

  /// No description provided for @markCooked.
  ///
  /// In en, this message translates to:
  /// **'We cooked it'**
  String get markCooked;

  /// No description provided for @removeFromPool.
  ///
  /// In en, this message translates to:
  /// **'Remove from the pool'**
  String get removeFromPool;

  /// No description provided for @recipeRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} left the pool'**
  String recipeRemoved(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @importPickVideo.
  ///
  /// In en, this message translates to:
  /// **'Use a video from my phone'**
  String get importPickVideo;

  /// No description provided for @importRunning.
  ///
  /// In en, this message translates to:
  /// **'Cooking up a recipe…'**
  String get importRunning;

  /// No description provided for @importReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to save'**
  String get importReady;

  /// No description provided for @importFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'That one didn\'t work'**
  String get importFailedTitle;

  /// No description provided for @importErrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open this post. It may be private, or the site turned us away. Save the video to your phone and add it from there.'**
  String get importErrUnavailable;

  /// No description provided for @importErrNotRecipe.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find a recipe in it.'**
  String get importErrNotRecipe;

  /// No description provided for @importErrNoCredit.
  ///
  /// In en, this message translates to:
  /// **'The AI credit has run out. Top up OpenRouter to keep importing.'**
  String get importErrNoCredit;

  /// No description provided for @importErrTooMany.
  ///
  /// In en, this message translates to:
  /// **'That\'s 30 imports in a day. Try again tomorrow.'**
  String get importErrTooMany;

  /// No description provided for @importErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That video is over 30 MB. Trim it and try again.'**
  String get importErrTooLarge;

  /// No description provided for @importErrNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Importing isn\'t switched on yet.'**
  String get importErrNotSetUp;

  /// No description provided for @importDismiss.
  ///
  /// In en, this message translates to:
  /// **'Don\'t save it'**
  String get importDismiss;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'he'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'he':
      return AppLocalizationsHe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
