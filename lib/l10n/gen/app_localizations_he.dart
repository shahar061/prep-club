// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appName => 'Prep Club';

  @override
  String get tagline => 'הופכים רילס לתפריט של השבוע הבא.';

  @override
  String get loginBody =>
      'שומרים מתכונים שמוצאים, בוחרים יחד את מנות השבוע ונכנסים לסופר עם רשימה אחת.';

  @override
  String get continueApple => 'המשך עם Apple';

  @override
  String get continueGoogle => 'המשך עם Google';

  @override
  String get emailLink => 'כניסה עם קוד במייל';

  @override
  String get inviteHint =>
      'קיבלתם קוד הזמנה מבן/בת הזוג? מזינים אותו מיד אחרי הכניסה.';

  @override
  String get navPool => 'מאגר';

  @override
  String get navPlan => 'תכנון';

  @override
  String get navList => 'רשימה';

  @override
  String get navKitchen => 'מטבח';

  @override
  String cookDayIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'עוד $days ימים ליום הבישול',
      one: 'יום הבישול מחר',
      zero: 'היום יום הבישול!',
    );
    return '$_temp0';
  }

  @override
  String get poolTitle => 'מאגר המתכונים שלנו';

  @override
  String streakShort(int weeks) {
    return '$weeks שבועות';
  }

  @override
  String streakLabel(int weeks) {
    return 'רצף של $weeks שבועות בישול';
  }

  @override
  String get nextWeeksMenu => 'התפריט לשבוע הבא';

  @override
  String ofTotal(int count, int total) {
    return '$count מתוך $total';
  }

  @override
  String partnerSwiped(int count) {
    return 'בן/בת הזוג בחר/ה $count. תורך!';
  }

  @override
  String get planTogether => 'מתכננים יחד';

  @override
  String searchHint(int count) {
    return 'חיפוש ב-$count מתכונים';
  }

  @override
  String get addFromLink => 'הוספת מתכון מקישור';

  @override
  String get filterAll => 'הכל';

  @override
  String get filterNotTried => 'עוד לא ניסינו';

  @override
  String get filterQuick => 'עד 30 דק׳';

  @override
  String get filterVeggie => 'צמחוני';

  @override
  String get sourceReel => 'רילס';

  @override
  String get sourceTiktok => 'TikTok';

  @override
  String get sourceManual => 'הוקלד';

  @override
  String get badgeNew => 'חדש';

  @override
  String minutesShort(int minutes) {
    return '$minutes דק׳';
  }

  @override
  String hoursShort(String hours) {
    return '$hours שע׳';
  }

  @override
  String portions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count מנות',
      one: 'מנה אחת',
    );
    return '$_temp0';
  }

  @override
  String cookedTimes(int count) {
    return 'בישלנו $count פעמים';
  }

  @override
  String get lovedIt => 'אהבנו';

  @override
  String get freezesWell => 'מצוין להקפאה';

  @override
  String get notTriedYet => 'עוד לא ניסינו';

  @override
  String get emptyPoolTitle => 'אין כאן מתכונים עדיין';

  @override
  String get emptyPoolBody => 'נסו סינון אחר, או הוסיפו מתכון מרילס.';

  @override
  String get importTitle => 'הוספת מתכון';

  @override
  String get importIntro =>
      'הדביקו קישור לרילס באינסטגרם או לטיקטוק. נוריד את הסרטון ונהפוך אותו לכרטיס מתכון.';

  @override
  String get importLinkLabel => 'קישור';

  @override
  String get importPaste => 'הדבקה';

  @override
  String get importStart => 'קדימה';

  @override
  String importSharedFrom(String source) {
    return 'שותף מ-$source';
  }

  @override
  String get importCooking => 'מבשלים לכם את המתכון…';

  @override
  String get importStepFetch => 'מורידים את הסרטון והכיתוב';

  @override
  String get importStepWatch => 'צופים, מקשיבים וכותבים';

  @override
  String get importDraft => 'טיוטה';

  @override
  String importCounts(int ingredients, int steps) {
    return '$ingredients מצרכים · $steps שלבים';
  }

  @override
  String importGuessNote(String name) {
    return 'הכמות של $name לא נאמרה, אז זה הניחוש שלנו.';
  }

  @override
  String get importSave => 'שמירה במאגר';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String get importCloseHint => 'אפשר לסגור. המתכון יחכה לכם במסך המאגר.';

  @override
  String get importNotSupported => 'הקישור הזה לא מאינסטגרם או מטיקטוק.';

  @override
  String get importTip =>
      'הכי מהר: לוחצים \"שיתוף\" על רילס או טיקטוק ובוחרים ב-Prep Club.';

  @override
  String get importSaved => 'נשמר במאגר!';

  @override
  String get importAnother => 'לנסות קישור אחר';

  @override
  String get watchVideo => 'לצפייה בסרטון';

  @override
  String get difficultyEasy => 'קל';

  @override
  String get difficultyMedium => 'בינוני';

  @override
  String get difficultyHard => 'מאתגר';

  @override
  String get freezesOk => 'אפשר להקפיא';

  @override
  String get notCookedYet => 'עוד לא בישלנו';

  @override
  String cookedCount(int count) {
    return 'בישלנו $count פעמים';
  }

  @override
  String get ingredients => 'מצרכים';

  @override
  String get steps => 'שלבים';

  @override
  String get addToNextWeek => 'הוספה לשבוע הבא';

  @override
  String get onNextWeeksMenu => 'בתפריט של השבוע הבא';

  @override
  String get fewerPortions => 'פחות מנות';

  @override
  String get morePortions => 'יותר מנות';

  @override
  String get guessedAmount => 'כמות משוערת: כדאי לבדוק';

  @override
  String get recipeNotFound => 'המתכון הזה כבר לא במאגר.';

  @override
  String get back => 'חזרה';

  @override
  String pickedOf(int count, int total) {
    return 'נבחרו $count מתוך $total';
  }

  @override
  String get planTitle => 'מה מבשלים?';

  @override
  String get planSubtitle => 'כששניכם אומרים כן, זה נכנס לתפריט.';

  @override
  String get partnerSaidYes => 'בן/בת הזוג אמר/ה כן';

  @override
  String get swipeNo => 'לא השבוע';

  @override
  String get swipeYes => 'כן, מבשלים';

  @override
  String get itsAMatch => 'יש התאמה!';

  @override
  String matchBody(String name) {
    return 'שניכם רוצים $name. זה בתפריט של השבוע הבא.';
  }

  @override
  String xpForBoth(int xp) {
    return '+$xp XP לשניכם';
  }

  @override
  String get keepSwiping => 'ממשיכים';

  @override
  String get seeMenu => 'לתפריט';

  @override
  String get deckEmptyTitle => 'עברתם על הכל';

  @override
  String get deckEmptyBody => 'הוסיפו עוד מתכונים, או עברו שוב על אלה שדילגתם.';

  @override
  String get startOver => 'להתחיל מחדש';

  @override
  String cookDayDate(String date) {
    return 'יום בישול: $date';
  }

  @override
  String dishesOf(int count, int total) {
    return '$count מתוך $total מנות';
  }

  @override
  String portionsTotal(int count) {
    return '$count מנות';
  }

  @override
  String cookTimeTotal(String hours) {
    return '~$hours שעות בישול';
  }

  @override
  String get pickOneMore => 'בחרו עוד אחת (או הפתיעו אותנו)';

  @override
  String get buildList => 'יצירת רשימת קניות';

  @override
  String buildListHint(int count) {
    return '$count פריטים, מאוחדים ומסודרים לפי מחלקות';
  }

  @override
  String get removeDish => 'הסרה מהתפריט';

  @override
  String get menuEmpty => 'התפריט עדיין ריק. החליקו כדי לתכנן יחד.';

  @override
  String get shoppingTitle => 'רשימת קניות';

  @override
  String inCart(int done, int total) {
    return '$done מתוך $total בעגלה';
  }

  @override
  String get aisleVeg => 'ירקות ופירות';

  @override
  String get aisleMeat => 'בשר ודגים';

  @override
  String get aisleDairy => 'חלב וביצים';

  @override
  String get aisleBakery => 'מאפייה';

  @override
  String get aislePantry => 'מזווה';

  @override
  String get aisleFrozen => 'קפואים';

  @override
  String get aisleOther => 'אחר';

  @override
  String get listEmpty => 'הרשימה ריקה. קודם הוסיפו מנות לתפריט של השבוע הבא.';

  @override
  String inDishes(int count) {
    return 'ב-$count מנות';
  }

  @override
  String get allInCart => 'הכל בעגלה. עבודת צוות!';

  @override
  String get uncheckAll => 'ביטול כל הסימונים';

  @override
  String get kitchenTitle => 'המטבח שלנו';

  @override
  String levelN(int level) {
    return 'שלב $level';
  }

  @override
  String get levelName1 => 'שוטפי כלים';

  @override
  String get levelName2 => 'טבחי פס';

  @override
  String get levelName3 => 'טבחי הכנות';

  @override
  String get levelName4 => 'סו־שפים';

  @override
  String get levelName5 => 'שפים ראשיים';

  @override
  String get levelName6 => 'שפים בכירים';

  @override
  String get levelName7 => 'אגדות המטבח';

  @override
  String xpToNext(int xp, int next, String name) {
    return '$xp / $next XP עד $name';
  }

  @override
  String get maxLevel => 'הגעתם לשלב העליון!';

  @override
  String get streakTitle => 'רצף ימי בישול';

  @override
  String weeksInARow(int count) {
    return '$count שבועות';
  }

  @override
  String get skipExplainer =>
      'שבוע מקווקו = דילוג שניצל. יש דילוג חינם אחד בחודש, כך שחופשה לא שוברת את הרצף.';

  @override
  String get badgesTitle => 'תגים';

  @override
  String get badgeFirstReel => 'רילס ראשון';

  @override
  String get badgeFreezerHero => 'גיבורי המקפיא';

  @override
  String get badgeTenNew => '10 מנות חדשות';

  @override
  String get badgeVeggieWeek => 'שבוע צמחוני';

  @override
  String get badgePerfectMonth => 'חודש מושלם';

  @override
  String badgeLocked(String name) {
    return '$name (נעול)';
  }

  @override
  String get statCooked => 'מנות בושלו';

  @override
  String get statInPool => 'במאגר';

  @override
  String get statNeverTried => 'עוד לא נוסו';

  @override
  String get inviteTitle => 'קוד הזמנה למטבח';

  @override
  String get share => 'שיתוף';

  @override
  String get codeCopied => 'קוד ההזמנה הועתק';

  @override
  String get settingsTitle => 'הגדרות';

  @override
  String get profile => 'הפרופיל שלך';

  @override
  String get profileHint => 'שם, תמונה, שיטת כניסה';

  @override
  String get language => 'שפה';

  @override
  String get english => 'English';

  @override
  String get hebrew => 'עברית';

  @override
  String get recipesWrittenIn => 'שפת המתכונים';

  @override
  String get sameAsApp => 'כמו האפליקציה';

  @override
  String get units => 'יחידות';

  @override
  String get metric => 'מטרי (גרם, מ״ל)';

  @override
  String get ourKitchen => 'המטבח שלנו';

  @override
  String get members => 'חברים';

  @override
  String membersValue(int count) {
    return '$count · הזמנה';
  }

  @override
  String get cookDay => 'יום בישול';

  @override
  String get shoppingDay => 'יום קניות';

  @override
  String get dishesPerWeek => 'מנות בשבוע';

  @override
  String get notificationsAndFun => 'התראות וכיף';

  @override
  String get notifPlan => 'תזכורת לתכנון';

  @override
  String get notifPlanHint => 'חמישי 19:00';

  @override
  String get notifList => 'רשימת הקניות מוכנה';

  @override
  String get notifListHint => 'שישי בבוקר';

  @override
  String get notifReady => 'המתכון יובא';

  @override
  String get notifReadyHint => 'כשרילס מעובד';

  @override
  String get notifStreak => 'תזכורת רצף';

  @override
  String get notifStreakHint => 'בשבת, אם לא סומן כלום';

  @override
  String get notifParty => 'חגיגות';

  @override
  String get notifPartyHint => 'קונפטי וצלילים בהתאמה';

  @override
  String get haptics => 'רטט';

  @override
  String get hapticsHint => 'רטט קטן בלחיצה';

  @override
  String get pushLimit => 'אנחנו שולחים לכל היותר 3 התראות בשבוע.';

  @override
  String get signOut => 'יציאה';

  @override
  String get deleteAccount => 'מחיקת החשבון והנתונים';

  @override
  String get comingSoon => 'בקרוב';

  @override
  String get you => 'את/ה';

  @override
  String get emailTitle => 'כניסה עם מייל';

  @override
  String get emailHint => 'נשלח לכם קוד חד־פעמי במייל. בלי סיסמה לזכור.';

  @override
  String get emailField => 'מייל';

  @override
  String get sendCode => 'שלחו קוד';

  @override
  String codeSentTo(String email) {
    return 'שלחנו קוד אל $email';
  }

  @override
  String get codeField => 'הקוד מהמייל';

  @override
  String get verifyCode => 'כניסה';

  @override
  String get useOtherEmail => 'מייל אחר';

  @override
  String get resendCode => 'שלחו קוד חדש';

  @override
  String demoCodeHint(String code) {
    return 'מצב הדגמה: הקוד הוא $code';
  }

  @override
  String get errInvalidEmail => 'כתובת המייל לא נראית תקינה.';

  @override
  String get errWrongCode => 'הקוד לא עבד. בדקו אותו או בקשו קוד חדש.';

  @override
  String get errTooMany => 'יותר מדי ניסיונות. חכו כמה דקות ונסו שוב.';

  @override
  String get errNetwork => 'אין חיבור לשרת. בדקו את החיבור לאינטרנט.';

  @override
  String get errUnknown => 'משהו השתבש. נסו שוב.';

  @override
  String get loadingKitchen => 'פותחים את המטבח שלכם…';

  @override
  String get retry => 'נסו שוב';

  @override
  String get setupTitle => 'מקימים את המטבח';

  @override
  String get setupBody =>
      'מטבח אחד לזוג: מאגר המתכונים, התפריט ורשימת הקניות משותפים.';

  @override
  String get yourName => 'השם שלכם';

  @override
  String get yourNameHint => 'כדי שבן/בת הזוג ידעו מי בחר מה';

  @override
  String get createKitchen => 'פותחים מטבח חדש';

  @override
  String get createKitchenHint => 'תקבלו קוד לשלוח לבן/בת הזוג.';

  @override
  String get kitchenName => 'שם המטבח';

  @override
  String get defaultKitchenName => 'המטבח שלנו';

  @override
  String get createCta => 'יצירת מטבח';

  @override
  String get joinKitchen => 'מצטרפים למטבח של בן/בת הזוג';

  @override
  String get joinKitchenHint => 'בקשו מהם את הקוד מלשונית המטבח.';

  @override
  String get inviteCodeField => 'קוד הזמנה';

  @override
  String get joinCta => 'הצטרפות למטבח';

  @override
  String get errInvalidCode => 'אין מטבח עם הקוד הזה. בדקו ונסו שוב.';

  @override
  String get errKitchenFull => 'המטבח הזה מלא.';

  @override
  String get errTooManyCodes => 'יותר מדי קודים שגויים. נסו שוב בעוד שעה.';

  @override
  String get errNameRequired => 'קודם הוסיפו את השם שלכם.';

  @override
  String get inviteWaiting => 'שלחו את זה לבן/בת הזוג כדי לחלוק מאגר אחד.';

  @override
  String inviteShareText(String code) {
    return 'הצטרפו למטבח שלנו ב-Prep Club עם הקוד $code';
  }

  @override
  String get membersTitle => 'חברי המטבח';

  @override
  String youSuffix(String name) {
    return '$name (את/ה)';
  }

  @override
  String get newCode => 'קוד חדש';

  @override
  String get newCodeHint => 'יוצר קוד חדש. הקוד הישן יפסיק לעבוד.';

  @override
  String get joinOtherKitchen => 'הצטרפות למטבח אחר';

  @override
  String get leaveKitchen => 'עזיבת המטבח';

  @override
  String leaveKitchenConfirm(String kitchen) {
    return 'לעזוב את $kitchen? אם אתם האחרונים בו, הוא יימחק עם כל המתכונים שבו.';
  }

  @override
  String switchKitchenConfirm(String kitchen) {
    return 'הצטרפות למטבח אחר מוציאה אתכם מ$kitchen. אם אתם האחרונים בו, הוא יימחק עם כל המתכונים שבו.';
  }

  @override
  String get leave => 'עזיבה';

  @override
  String get cancel => 'ביטול';

  @override
  String get save => 'שמירה';

  @override
  String get deleteAccountConfirm =>
      'פעולה זו מוחקת את החשבון ומנתקת אתכם. בן/בת הזוג נשארים עם המטבח.';

  @override
  String get delete => 'מחיקה';

  @override
  String get newPoolTitle => 'המאגר שלכם ריק';

  @override
  String get newPoolBody => 'הוסיפו מתכון והוא יופיע בשני הטלפונים.';

  @override
  String addStarters(int count) {
    return 'להתחיל עם $count קלאסיקות';
  }

  @override
  String get loveRecipe => 'אהבנו את זה';

  @override
  String get unloveRecipe => 'ביטול האהבה';

  @override
  String get moreActions => 'עוד';

  @override
  String get markCooked => 'בישלנו את זה';

  @override
  String get removeFromPool => 'הסרה מהמאגר';

  @override
  String recipeRemoved(String name) {
    return '$name הוסר מהמאגר';
  }

  @override
  String get undo => 'ביטול';

  @override
  String get importPickVideo => 'סרטון מהטלפון שלי';

  @override
  String get importRunning => 'מבשלים לכם מתכון…';

  @override
  String get importReady => 'מוכן לשמירה';

  @override
  String get importFailedTitle => 'הפעם זה לא הצליח';

  @override
  String get importErrUnavailable =>
      'לא הצלחנו לפתוח את הפוסט. אולי הוא פרטי, או שהאתר חסם אותנו. שמרו את הסרטון בטלפון והוסיפו אותו משם.';

  @override
  String get importErrNotRecipe => 'לא מצאנו בו מתכון.';

  @override
  String get importErrNoCredit =>
      'נגמר הקרדיט ל-AI. טענו את OpenRouter כדי להמשיך לייבא.';

  @override
  String get importErrTooMany => 'הגעתם ל-30 ייבואים ביום. נסו שוב מחר.';

  @override
  String get importErrTooLarge => 'הסרטון גדול מ-45MB. קצרו אותו ונסו שוב.';

  @override
  String get importErrNotSetUp => 'הייבוא עדיין לא הופעל.';

  @override
  String get importDismiss => 'לא לשמור';
}
