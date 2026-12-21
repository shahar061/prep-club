import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in main() with the real instance.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider must be overridden'),
);

enum NotificationKind { planNudge, listReady, recipeReady, streakReminder, celebrations }

class SettingsState {
  const SettingsState({
    this.languageCode,
    this.haptics = true,
    this.notifications = const {
      NotificationKind.planNudge: true,
      NotificationKind.listReady: true,
      NotificationKind.recipeReady: true,
      NotificationKind.streakReminder: false,
      NotificationKind.celebrations: true,
    },
    this.cookDay = DateTime.saturday,
    this.shoppingDay = DateTime.friday,
    this.dishesPerWeek = 5,
  });

  /// Null means "follow the phone's language".
  final String? languageCode;
  final bool haptics;
  final Map<NotificationKind, bool> notifications;
  final int cookDay;
  final int shoppingDay;
  final int dishesPerWeek;

  Locale? get locale => languageCode == null ? null : Locale(languageCode!);

  SettingsState copyWith({String? languageCode, bool? haptics, Map<NotificationKind, bool>? notifications, int? dishesPerWeek}) =>
      SettingsState(
        languageCode: languageCode ?? this.languageCode,
        haptics: haptics ?? this.haptics,
        notifications: notifications ?? this.notifications,
        cookDay: cookDay,
        shoppingDay: shoppingDay,
        dishesPerWeek: dishesPerWeek ?? this.dishesPerWeek,
      );
}

class SettingsController extends Notifier<SettingsState> {
  static const _kLang = 'settings.language';
  static const _kHaptics = 'settings.haptics';
  static const _kDishes = 'settings.dishesPerWeek';
  static String _kNotif(NotificationKind k) => 'settings.notify.${k.name}';

  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  SettingsState build() {
    final prefs = ref.watch(sharedPrefsProvider);
    const defaults = SettingsState();
    return SettingsState(
      languageCode: prefs.getString(_kLang),
      haptics: prefs.getBool(_kHaptics) ?? defaults.haptics,
      dishesPerWeek: prefs.getInt(_kDishes) ?? defaults.dishesPerWeek,
      notifications: {for (final k in NotificationKind.values) k: prefs.getBool(_kNotif(k)) ?? defaults.notifications[k]!},
    );
  }

  void setLanguage(String code) {
    _prefs.setString(_kLang, code);
    state = state.copyWith(languageCode: code);
  }

  void setHaptics(bool on) {
    _prefs.setBool(_kHaptics, on);
    state = state.copyWith(haptics: on);
  }

  void setNotification(NotificationKind kind, bool on) {
    _prefs.setBool(_kNotif(kind), on);
    state = state.copyWith(notifications: {...state.notifications, kind: on});
  }

  void setDishesPerWeek(int n) {
    final v = n.clamp(1, 10);
    _prefs.setInt(_kDishes, v);
    state = state.copyWith(dishesPerWeek: v);
  }
}

final settingsProvider = NotifierProvider<SettingsController, SettingsState>(SettingsController.new);

/// Days from [now] until the next [weekday] (0 when it is today).
int daysUntil(int weekday, DateTime now) => (weekday - now.weekday) % 7;
