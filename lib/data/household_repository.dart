import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Someone in the kitchen.
class Member {
  const Member({required this.id, required this.name});

  final String id;
  final String name;

  String get initial => name.trim().isEmpty ? '?' : String.fromCharCode(name.trim().runes.first).toUpperCase();

  Map<String, Object?> toJson() => {'id': id, 'name': name};

  factory Member.fromJson(Map<String, Object?> j) => Member(id: j['id']! as String, name: j['name']! as String);
}

/// The shared kitchen two (or a few) people cook from.
class Household {
  const Household({required this.id, required this.name, required this.inviteCode, required this.members, required this.myId});

  final String id;
  final String name;
  final String inviteCode;

  /// Oldest member first; the kitchen's creator leads.
  final List<Member> members;
  final String myId;

  Member? get me => members.where((m) => m.id == myId).firstOrNull;

  /// Me first, then everyone else, for avatars.
  List<Member> get meFirst => [?me, ...members.where((m) => m.id != myId)];

  bool get waitingForPartner => members.length < 2;

  Household copyWith({String? name, String? inviteCode, List<Member>? members}) => Household(
    id: id,
    name: name ?? this.name,
    inviteCode: inviteCode ?? this.inviteCode,
    members: members ?? this.members,
    myId: myId,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'inviteCode': inviteCode,
    'members': [for (final m in members) m.toJson()],
  };

  factory Household.fromJson(Map<String, Object?> j, String myId) => Household(
    id: j['id']! as String,
    name: j['name']! as String,
    inviteCode: j['inviteCode']! as String,
    members: [for (final m in j['members']! as List) Member.fromJson((m as Map).cast())],
    myId: myId,
  );
}

enum HouseholdFailureKind { invalidCode, kitchenFull, tooManyAttempts, alreadyInKitchen, network, unknown }

class HouseholdFailure implements Exception {
  const HouseholdFailure(this.kind, [this.detail]);

  final HouseholdFailureKind kind;
  final String? detail;

  @override
  String toString() => 'HouseholdFailure($kind${detail == null ? '' : ': $detail'})';
}

abstract interface class HouseholdRepository {
  /// The signed-in user's kitchen, or null if they haven't made or joined one.
  Future<Household?> fetchMine(String userId);

  /// Fires when the kitchen or its member list changes on the server
  /// (a partner joins, renames it, rotates the code).
  Stream<void> changes(String kitchenId);

  Future<Household> create(String userId, {required String kitchenName, required String myName});

  /// Joins by invite code, leaving any current kitchen.
  Future<Household> join(String userId, {required String code, required String myName});

  Future<void> leave();

  Future<String> rotateInviteCode();

  Future<void> renameKitchen(String kitchenId, String name);

  Future<void> setMyName(String userId, String name);

  /// Deletes the account and its data on the server. The caller signs out after.
  Future<void> deleteAccount();
}

class SupabaseHouseholdRepository implements HouseholdRepository {
  SupabaseHouseholdRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<Household?> fetchMine(String userId) => _guard(() async {
    final me = await _client.from('kitchen_members').select('kitchen_id').eq('user_id', userId).maybeSingle();
    if (me == null) return null;
    final kitchenId = me['kitchen_id'] as String;
    final kitchen = await _client.from('kitchens').select('id, name, invite_code').eq('id', kitchenId).single();
    final rows = await _client
        .from('kitchen_members')
        .select('user_id, joined_at')
        .eq('kitchen_id', kitchenId)
        .order('joined_at');
    final ids = [for (final r in rows) r['user_id'] as String];
    final profiles = await _client.from('profiles').select('id, display_name').inFilter('id', ids);
    final names = {for (final p in profiles) p['id'] as String: p['display_name'] as String};
    return Household(
      id: kitchenId,
      name: kitchen['name'] as String,
      inviteCode: kitchen['invite_code'] as String,
      members: [for (final id in ids) Member(id: id, name: names[id] ?? '')],
      myId: userId,
    );
  });

  @override
  Stream<void> changes(String kitchenId) {
    late final sb.RealtimeChannel channel;
    final controller = StreamController<void>(onCancel: () => _client.removeChannel(channel));
    void ping(_) => controller.add(null);
    channel = _client
        .channel('kitchen:$kitchenId')
        .onPostgresChanges(
          event: sb.PostgresChangeEvent.all,
          schema: 'public',
          table: 'kitchen_members',
          filter: sb.PostgresChangeFilter(type: sb.PostgresChangeFilterType.eq, column: 'kitchen_id', value: kitchenId),
          callback: ping,
        )
        .onPostgresChanges(
          event: sb.PostgresChangeEvent.update,
          schema: 'public',
          table: 'kitchens',
          filter: sb.PostgresChangeFilter(type: sb.PostgresChangeFilterType.eq, column: 'id', value: kitchenId),
          callback: ping,
        )
        .subscribe();
    return controller.stream;
  }

  @override
  Future<Household> create(String userId, {required String kitchenName, required String myName}) async {
    await setMyName(userId, myName);
    await _guard(() => _client.rpc<dynamic>('create_kitchen', params: {'kitchen_name': kitchenName}));
    return (await fetchMine(userId))!;
  }

  @override
  Future<Household> join(String userId, {required String code, required String myName}) async {
    await setMyName(userId, myName);
    final joined = await _guard(() => _client.rpc<dynamic>('join_kitchen', params: {'code': code}));
    // The function returns a row of nulls when no kitchen has that code.
    if (joined == null || (joined is Map && joined['id'] == null)) {
      throw const HouseholdFailure(HouseholdFailureKind.invalidCode);
    }
    return (await fetchMine(userId))!;
  }

  @override
  Future<void> leave() => _guard(() => _client.rpc<dynamic>('leave_kitchen'));

  @override
  Future<String> rotateInviteCode() => _guard(() async => await _client.rpc<dynamic>('rotate_invite_code') as String);

  @override
  Future<void> renameKitchen(String kitchenId, String name) =>
      _guard(() => _client.from('kitchens').update({'name': name.trim()}).eq('id', kitchenId));

  @override
  Future<void> setMyName(String userId, String name) =>
      _guard(() => _client.from('profiles').update({'display_name': name.trim()}).eq('id', userId));

  @override
  Future<void> deleteAccount() => _guard(() => _client.rpc<dynamic>('delete_my_account'));

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on sb.PostgrestException catch (e) {
      throw HouseholdFailure(switch (e.message) {
        'kitchen_full' => HouseholdFailureKind.kitchenFull,
        'too_many_attempts' => HouseholdFailureKind.tooManyAttempts,
        'already_in_kitchen' => HouseholdFailureKind.alreadyInKitchen,
        _ => HouseholdFailureKind.unknown,
      }, e.message);
    } on sb.AuthException catch (e) {
      throw HouseholdFailure(HouseholdFailureKind.unknown, e.message);
    } on HouseholdFailure {
      rethrow;
    } catch (e) {
      // Socket errors, timeouts and the like.
      throw HouseholdFailure(HouseholdFailureKind.network, '$e');
    }
  }
}

/// Demo mode: the kitchen lives in preferences. Any invite code joins a demo
/// kitchen with a sample partner already in it.
class DemoHouseholdRepository implements HouseholdRepository {
  DemoHouseholdRepository(this._prefs);

  static const _kKitchen = 'demo.kitchen';
  static const demoPartner = Member(id: 'demo-partner', name: 'Partner');

  final SharedPreferences _prefs;

  @override
  Future<Household?> fetchMine(String userId) async {
    final raw = _prefs.getString(_kKitchen);
    if (raw == null) return null;
    return Household.fromJson((jsonDecode(raw) as Map).cast(), userId);
  }

  @override
  Stream<void> changes(String kitchenId) => const Stream.empty();

  @override
  Future<Household> create(String userId, {required String kitchenName, required String myName}) => _save(
    Household(
      id: 'demo-kitchen',
      name: kitchenName.trim(),
      inviteCode: 'PREP-DEMO42',
      members: [Member(id: userId, name: myName.trim())],
      myId: userId,
    ),
  );

  @override
  Future<Household> join(String userId, {required String code, required String myName}) async {
    if (code.replaceAll(RegExp('[^A-Za-z0-9]'), '').length < 6) throw const HouseholdFailure(HouseholdFailureKind.invalidCode);
    return _save(
      Household(
        id: 'demo-kitchen',
        name: 'Our kitchen',
        inviteCode: code.trim().toUpperCase(),
        members: [
          demoPartner,
          Member(id: userId, name: myName.trim()),
        ],
        myId: userId,
      ),
    );
  }

  @override
  Future<void> leave() => _prefs.remove(_kKitchen);

  @override
  Future<String> rotateInviteCode() async {
    final h = (await fetchMine(''))!;
    final code = 'PREP-${(DateTime.now().millisecondsSinceEpoch % 900000 + 100000)}';
    await _save(h.copyWith(inviteCode: code));
    return code;
  }

  @override
  Future<void> renameKitchen(String kitchenId, String name) async {
    final h = await fetchMine('');
    if (h != null) await _save(h.copyWith(name: name.trim()));
  }

  @override
  Future<void> setMyName(String userId, String name) async {
    final h = await fetchMine(userId);
    if (h == null) return;
    await _save(
      h.copyWith(
        members: [for (final m in h.members) m.id == userId ? Member(id: userId, name: name.trim()) : m],
      ),
    );
  }

  @override
  Future<void> deleteAccount() => leave();

  Future<Household> _save(Household h) async {
    await _prefs.setString(_kKitchen, jsonEncode(h.toJson()));
    return h;
  }
}
