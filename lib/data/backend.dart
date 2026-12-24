import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../core/env.dart';
import '../features/settings/settings_controller.dart';
import 'auth_repository.dart';
import 'household_repository.dart';
import 'import_repository.dart';
import 'pool_repository.dart';

/// Starts Supabase when the build has its keys. Call once before runApp.
Future<void> initBackend() async {
  if (!Env.hasBackend) return;
  await sb.Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabaseKey);
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (Env.hasBackend) return SupabaseAuthRepository(sb.Supabase.instance.client);
  return DemoAuthRepository(ref.watch(sharedPrefsProvider));
});

final householdRepositoryProvider = Provider<HouseholdRepository>((ref) {
  if (Env.hasBackend) return SupabaseHouseholdRepository(sb.Supabase.instance.client);
  return DemoHouseholdRepository(ref.watch(sharedPrefsProvider));
});

final poolRepositoryProvider = Provider<PoolRepository>((ref) {
  if (Env.hasBackend) return SupabasePoolRepository(sb.Supabase.instance.client);
  return DemoPoolRepository();
});

/// How long each step of a demo import takes. Tests make it shorter.
final importStepDelayProvider = Provider<Duration>((ref) => const Duration(milliseconds: 1500));

final importRepositoryProvider = Provider<ImportRepository>((ref) {
  if (Env.hasBackend) return SupabaseImportRepository(sb.Supabase.instance.client, Env.importWorkerUrl);
  return DemoImportRepository(ref.watch(importStepDelayProvider));
});
