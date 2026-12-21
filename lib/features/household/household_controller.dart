import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/backend.dart';
import '../../data/household_repository.dart';
import '../auth/auth_controller.dart';

export '../../data/household_repository.dart' show Household, HouseholdFailure, HouseholdFailureKind, Member;

/// The signed-in user's shared kitchen: null until they create or join one.
/// Stays live: when a partner joins, this updates on both phones.
class HouseholdController extends AsyncNotifier<Household?> {
  HouseholdRepository get _repo => ref.read(householdRepositoryProvider);
  String get _userId => ref.read(authProvider).user!.id;

  StreamSubscription<void>? _changes;

  @override
  Future<Household?> build() async {
    final userId = ref.watch(authProvider.select((s) => s.user?.id));
    ref.onDispose(() => _changes?.cancel());
    if (userId == null) return null;
    final household = await ref.watch(householdRepositoryProvider).fetchMine(userId);
    _follow(household);
    return household;
  }

  void _follow(Household? h) {
    _changes?.cancel();
    _changes = h == null ? null : _repo.changes(h.id).listen((_) => refresh());
  }

  void _set(Household? h) {
    if (h?.id != state.value?.id) _follow(h);
    state = AsyncData(h);
  }

  /// Re-reads the kitchen without going through a loading state.
  Future<void> refresh() async {
    try {
      _set(await _repo.fetchMine(_userId));
    } on HouseholdFailure {
      // Keep what we have; the next change or app start tries again.
    }
  }

  Future<void> create({required String kitchenName, required String myName}) async =>
      _set(await _repo.create(_userId, kitchenName: kitchenName, myName: myName));

  Future<void> join({required String code, required String myName}) async =>
      _set(await _repo.join(_userId, code: code, myName: myName));

  Future<void> leave() async {
    await _repo.leave();
    _set(null);
  }

  Future<void> rotateInviteCode() async {
    final code = await _repo.rotateInviteCode();
    final h = state.value;
    if (h != null) _set(h.copyWith(inviteCode: code));
  }

  Future<void> renameKitchen(String name) async {
    final h = state.value!;
    await _repo.renameKitchen(h.id, name);
    _set(h.copyWith(name: name.trim()));
  }

  Future<void> setMyName(String name) async {
    await _repo.setMyName(_userId, name);
    final h = state.value;
    if (h != null) {
      _set(
        h.copyWith(
          members: [for (final m in h.members) m.id == h.myId ? Member(id: m.id, name: name.trim()) : m],
        ),
      );
    }
  }

  /// Deletes the account on the server, then signs out locally.
  Future<void> deleteAccount() async {
    await _repo.deleteAccount();
    await ref.read(authProvider.notifier).signOut();
  }
}

final householdProvider = AsyncNotifierProvider<HouseholdController, Household?>(HouseholdController.new);

/// Members' initials, me first, for avatar pairs.
final memberInitialsProvider = Provider<List<String>>((ref) {
  final h = ref.watch(householdProvider).value;
  return h == null ? const [] : [for (final m in h.meFirst) m.initial];
});
