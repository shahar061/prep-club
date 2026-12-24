import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../core/env.dart';

/// The signed-in person, as far as the app cares.
class AppUser {
  const AppUser({required this.id, this.email, this.name});

  final String id;
  final String? email;

  /// Name from the sign-in provider (Google), used to prefill the profile.
  final String? name;
}

enum AuthFailureKind { invalidEmail, wrongCode, tooManyRequests, cancelled, network, unknown }

class AuthFailure implements Exception {
  const AuthFailure(this.kind, [this.detail]);

  final AuthFailureKind kind;
  final String? detail;

  @override
  String toString() => 'AuthFailure($kind${detail == null ? '' : ': $detail'})';
}

abstract interface class AuthRepository {
  AppUser? get currentUser;

  /// Emits whenever someone signs in or out (including session expiry).
  Stream<AppUser?> get userChanges;

  bool get googleAvailable;

  /// Emails a one-time sign-in code. Creates the account on first use.
  Future<void> sendEmailCode(String email);

  Future<void> verifyEmailCode(String email, String code);

  Future<void> signInWithGoogle();

  Future<void> signOut();
}

bool looksLikeEmail(String email) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());

/// Supabase Auth: email one-time codes, and Google through the native
/// account picker (its ID token is handed to Supabase).
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final sb.SupabaseClient _client;
  bool _googleReady = false;

  sb.GoTrueClient get _auth => _client.auth;

  static AppUser? _toUser(sb.User? u) => u == null
      ? null
      : AppUser(id: u.id, email: u.email, name: (u.userMetadata?['full_name'] ?? u.userMetadata?['name']) as String?);

  @override
  AppUser? get currentUser => _toUser(_auth.currentUser);

  @override
  Stream<AppUser?> get userChanges =>
      _auth.onAuthStateChange.map((e) => _toUser(e.session?.user)).distinct((a, b) => a?.id == b?.id);

  @override
  bool get googleAvailable => Env.googleWebClientId.isNotEmpty;

  @override
  Future<void> sendEmailCode(String email) async {
    if (!looksLikeEmail(email)) throw const AuthFailure(AuthFailureKind.invalidEmail);
    await _guard(() => _auth.signInWithOtp(email: email.trim()));
  }

  @override
  Future<void> verifyEmailCode(String email, String code) async {
    await _guard(() => _auth.verifyOTP(email: email.trim(), token: code.trim(), type: sb.OtpType.email));
  }

  @override
  Future<void> signInWithGoogle() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      await google.initialize(serverClientId: Env.googleWebClientId);
      _googleReady = true;
    }
    final GoogleSignInAccount account;
    try {
      account = await google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) throw const AuthFailure(AuthFailureKind.cancelled);
      throw AuthFailure(AuthFailureKind.unknown, e.description);
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) throw const AuthFailure(AuthFailureKind.unknown, 'Google returned no ID token');
    await _guard(() => _auth.signInWithIdToken(provider: sb.OAuthProvider.google, idToken: idToken));
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    if (_googleReady) await GoogleSignIn.instance.signOut();
  }

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on sb.AuthRetryableFetchException catch (e) {
      throw AuthFailure(AuthFailureKind.network, e.message);
    } on sb.AuthException catch (e) {
      final code = e.code ?? '';
      if (e.statusCode == '429' || code.contains('rate_limit')) {
        throw AuthFailure(AuthFailureKind.tooManyRequests, e.message);
      }
      if (code == 'otp_expired' || code == 'invalid_credentials' || e.message.toLowerCase().contains('token')) {
        throw AuthFailure(AuthFailureKind.wrongCode, e.message);
      }
      if (code == 'email_address_invalid' || code == 'validation_failed') {
        throw AuthFailure(AuthFailureKind.invalidEmail, e.message);
      }
      throw AuthFailure(AuthFailureKind.unknown, e.message);
    } on TimeoutException catch (e) {
      throw AuthFailure(AuthFailureKind.network, e.message);
    }
  }
}

/// Demo mode (no Supabase configured): any email and the code 123456 sign
/// you in, and Google signs you in straight away. Kept in preferences so a
/// restart stays signed in.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository(this._prefs) {
    final id = _prefs.getString(_kUser);
    if (id != null) _user = AppUser(id: id, email: _prefs.getString(_kEmail), name: _prefs.getString(_kName));
  }

  static const demoCode = '123456';
  static const _kUser = 'demo.user';
  static const _kEmail = 'demo.email';
  static const _kName = 'demo.name';

  final SharedPreferences _prefs;
  final _changes = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get userChanges => _changes.stream;

  @override
  bool get googleAvailable => true;

  @override
  Future<void> sendEmailCode(String email) async {
    if (!looksLikeEmail(email)) throw const AuthFailure(AuthFailureKind.invalidEmail);
  }

  @override
  Future<void> verifyEmailCode(String email, String code) async {
    if (code.trim() != demoCode) throw const AuthFailure(AuthFailureKind.wrongCode);
    await _set(AppUser(id: 'demo-${email.trim().toLowerCase()}', email: email.trim()));
  }

  @override
  Future<void> signInWithGoogle() => _set(const AppUser(id: 'demo-google', email: 'you@gmail.com', name: 'Shahar'));

  @override
  Future<void> signOut() => _set(null);

  Future<void> _set(AppUser? user) async {
    if (user == null) {
      await Future.wait([_prefs.remove(_kUser), _prefs.remove(_kEmail), _prefs.remove(_kName)]);
    } else {
      await _prefs.setString(_kUser, user.id);
      if (user.email != null) await _prefs.setString(_kEmail, user.email!);
      if (user.name != null) await _prefs.setString(_kName, user.name!);
    }
    _user = user;
    _changes.add(user);
  }
}
