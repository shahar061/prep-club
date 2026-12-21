import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/settings_controller.dart';

enum SignInMethod { apple, google, email }

class AuthState {
  const AuthState({this.signedIn = false, this.displayName, this.method});

  final bool signedIn;
  final String? displayName;
  final SignInMethod? method;
}

/// Phase 1 stand-in for Supabase Auth: remembers a local "signed in" flag so
/// the flows can be tried end to end. Replaced by real sign-in in Phase 2.
class AuthController extends Notifier<AuthState> {
  static const _kSignedIn = 'auth.signedIn';
  static const _kMethod = 'auth.method';

  @override
  AuthState build() {
    final prefs = ref.watch(sharedPrefsProvider);
    final signedIn = prefs.getBool(_kSignedIn) ?? false;
    final method = prefs.getString(_kMethod);
    return AuthState(signedIn: signedIn, method: method == null ? null : SignInMethod.values.byName(method));
  }

  Future<void> signIn(SignInMethod method) async {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setBool(_kSignedIn, true);
    await prefs.setString(_kMethod, method.name);
    state = AuthState(signedIn: true, method: method);
  }

  Future<void> signOut() async {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.remove(_kSignedIn);
    await prefs.remove(_kMethod);
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);
