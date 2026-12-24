import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository.dart';
import '../../data/backend.dart';

export '../../data/auth_repository.dart' show AppUser, AuthFailure, AuthFailureKind;

class AuthState {
  const AuthState({this.user});

  final AppUser? user;

  bool get signedIn => user != null;
}

/// Who is signed in. Follows the auth repository, so a session that expires
/// or is revoked elsewhere signs the app out too.
class AuthController extends Notifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    final repo = ref.watch(authRepositoryProvider);
    final sub = repo.userChanges.listen((user) => state = AuthState(user: user));
    ref.onDispose(sub.cancel);
    return AuthState(user: repo.currentUser);
  }

  bool get googleAvailable => _repo.googleAvailable;

  Future<void> sendEmailCode(String email) => _repo.sendEmailCode(email);

  Future<void> verifyEmailCode(String email, String code) async {
    await _repo.verifyEmailCode(email, code);
    state = AuthState(user: _repo.currentUser);
  }

  Future<void> signInWithGoogle() async {
    await _repo.signInWithGoogle();
    state = AuthState(user: _repo.currentUser);
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);
