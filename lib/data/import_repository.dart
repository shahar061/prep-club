import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../core/theme/app_colors.dart';
import 'models.dart';
import 'pool_repository.dart';

enum ImportStage { fetching, watching, ready, failed }

/// Why an import that did start came to nothing.
enum ImportProblem { unavailable, notRecipe, noCredit, unknown }

/// One link or video on its way to becoming a recipe.
class ImportJob {
  const ImportJob({required this.id, required this.stage, required this.source, this.url, this.draft, this.problem});

  final String id;
  final ImportStage stage;

  /// [RecipeSource.manual] for a video file.
  final RecipeSource source;
  final String? url;

  /// Set once [stage] is ready.
  final Recipe? draft;

  /// Set when [stage] is failed.
  final ImportProblem? problem;

  bool get busy => stage == ImportStage.fetching || stage == ImportStage.watching;
}

enum ImportFailureKind { network, tooMany, tooLarge, notSetUp, unknown }

/// An import that couldn't even start.
class ImportFailure implements Exception {
  const ImportFailure(this.kind, [this.detail]);

  final ImportFailureKind kind;
  final String? detail;

  @override
  String toString() => 'ImportFailure($kind${detail == null ? '' : ': $detail'})';
}

/// Same limit as the import-videos bucket and the import server.
const maxVideoBytes = 45 * 1000 * 1000;

/// Turns links and videos into draft recipes. The work happens on the server
/// and goes on when the app is closed.
abstract interface class ImportRepository {
  /// Starts an import and returns its id. [language] is the one to write the
  /// recipe in.
  Future<String> startLink(String url, RecipeSource source, String language);

  Future<String> startVideo(String path, String language);

  /// My imports that are neither saved nor dismissed, newest first.
  Future<List<ImportJob>> fetchOpen();

  /// Marks an import as dealt with.
  Future<void> close(String id);
}

class SupabaseImportRepository implements ImportRepository {
  SupabaseImportRepository(this._client, this._apiUrl, {http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final sb.SupabaseClient _client;

  /// Where import-api is deployed; empty until it is.
  final String _apiUrl;
  final http.Client _http;

  @override
  Future<String> startLink(String url, RecipeSource source, String language) => _guard(() => _start({'url': url}, language));

  /// Vercel takes small requests only, so the video goes through storage. The
  /// server deletes it when the import is done.
  @override
  Future<String> startVideo(String path, String language) => _guard(() async {
    if (_apiUrl.isEmpty) throw const ImportFailure(ImportFailureKind.notSetUp);
    final file = File(path);
    if (await file.length() > maxVideoBytes) throw const ImportFailure(ImportFailureKind.tooLarge);
    final videos = _client.storage.from('import-videos');
    final name = '${_client.auth.currentUser!.id}/${DateTime.now().microsecondsSinceEpoch}.mp4';
    await videos.upload(name, file, fileOptions: const sb.FileOptions(contentType: 'video/mp4'));
    try {
      return await _start({'video': name}, language);
    } on ImportFailure {
      // Refused, so the server won't clean up.
      unawaited(videos.remove([name]).then((_) {}, onError: (_) {}));
      rethrow;
    }
  });

  Future<String> _start(Map<String, String> what, String language) async {
    if (_apiUrl.isEmpty) throw const ImportFailure(ImportFailureKind.notSetUp);
    var session = _client.auth.currentSession;
    if (session?.isExpired ?? false) session = (await _client.auth.refreshSession()).session;
    final response = await _http
        .post(
          Uri.parse(_apiUrl).replace(path: '/api/imports'),
          headers: {'Authorization': 'Bearer ${session?.accessToken}', 'Content-Type': 'application/json'},
          body: jsonEncode({...what, 'language': language}),
        )
        .timeout(const Duration(seconds: 45));
    return switch (response.statusCode) {
      202 => (jsonDecode(response.body) as Map)['id'] as String,
      429 => throw const ImportFailure(ImportFailureKind.tooMany),
      _ => throw ImportFailure(ImportFailureKind.unknown, '${response.statusCode}'),
    };
  }

  @override
  Future<List<ImportJob>> fetchOpen() => _guard(() async {
    final weekAgo = DateTime.now().toUtc().subtract(const Duration(days: 7));
    final rows = await _client
        .from('recipe_imports')
        .select()
        .isFilter('closed_at', null)
        .gte('created_at', weekAgo.toIso8601String())
        .order('created_at', ascending: false);
    return [for (final r in rows) importFromRow(r)];
  });

  @override
  Future<void> close(String id) =>
      _guard(() => _client.from('recipe_imports').update({'closed_at': DateTime.now().toUtc().toIso8601String()}).eq('id', id));

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ImportFailure {
      rethrow;
    } on sb.PostgrestException catch (e) {
      throw ImportFailure(ImportFailureKind.unknown, e.message);
    } on sb.AuthException catch (e) {
      throw ImportFailure(ImportFailureKind.unknown, e.message);
    } on sb.StorageException catch (e) {
      throw ImportFailure(ImportFailureKind.unknown, e.message);
    } on Exception catch (e) {
      // Socket errors, timeouts and the like.
      throw ImportFailure(ImportFailureKind.network, '$e');
    }
  }
}

/// An import that hasn't moved for this long lost its server.
const _staleAfter = Duration(minutes: 15);

/// Reads a `recipe_imports` row.
ImportJob importFromRow(Map<String, dynamic> row, {DateTime? now}) {
  final source = RecipeSource.values.asNameMap()[row['source']] ?? RecipeSource.manual;
  final url = row['source_url'] as String?;
  final json = row['draft'];
  var stage = ImportStage.values.asNameMap()[row['status']] ?? ImportStage.fetching;
  if (stage == ImportStage.ready && json is! Map) stage = ImportStage.failed;
  var problem = switch (row['error']) {
    _ when stage != ImportStage.failed => null,
    'unavailable' => ImportProblem.unavailable,
    'not_a_recipe' => ImportProblem.notRecipe,
    'no_credit' => ImportProblem.noCredit,
    _ => ImportProblem.unknown,
  };
  final draft = stage == ImportStage.ready ? _draftFromJson((json as Map).cast(), source, url) : null;
  final idle = (now ?? DateTime.now()).difference(DateTime.parse(row['updated_at'] as String));
  if ((stage == ImportStage.fetching || stage == ImportStage.watching) && idle > _staleAfter) {
    stage = ImportStage.failed;
    problem = ImportProblem.unknown;
  }
  return ImportJob(id: row['id'] as String, stage: stage, source: source, url: url, draft: draft, problem: problem);
}

/// A draft has the same keys as a `recipes` row, minus what the pool adds.
Recipe _draftFromJson(Map<String, dynamic> draft, RecipeSource source, String? url) {
  final title = draft['title'] as String;
  final color = AppColors.recipeSwatches[title.runes.fold(0, (a, b) => a + b) % AppColors.recipeSwatches.length];
  return recipeFromRow({
    ...draft,
    'id': 'draft',
    'source': source.name,
    'source_url': url,
    'color': (color.toARGB32() & 0xFFFFFF).toRadixString(16),
    'loved': false,
    'times_cooked': 0,
    'created_at': DateTime.now().toIso8601String(),
  });
}

/// Demo mode: every link turns into the same noodles, in memory.
class DemoImportRepository implements ImportRepository {
  DemoImportRepository(this._stepDelay);

  final Duration _stepDelay;
  final _jobs = <String, ({DateTime started, RecipeSource source, String? url})>{};
  int _nextId = 1;

  @override
  Future<String> startLink(String url, RecipeSource source, String language) async => _add(source, url);

  @override
  Future<String> startVideo(String path, String language) async => _add(RecipeSource.manual, null);

  String _add(RecipeSource source, String? url) {
    final id = 'demo-import-${_nextId++}';
    _jobs[id] = (started: DateTime.now(), source: source, url: url);
    return id;
  }

  @override
  Future<List<ImportJob>> fetchOpen() async => [
    for (final MapEntry(key: id, value: job) in _jobs.entries.toList().reversed)
      switch (DateTime.now().difference(job.started)) {
        final t when t < _stepDelay => ImportJob(id: id, stage: ImportStage.fetching, source: job.source, url: job.url),
        final t when t < _stepDelay * 2 => ImportJob(id: id, stage: ImportStage.watching, source: job.source, url: job.url),
        _ => ImportJob(id: id, stage: ImportStage.ready, source: job.source, url: job.url, draft: demoDraft(job.source, job.url)),
      },
  ];

  @override
  Future<void> close(String id) async => _jobs.remove(id);
}

Recipe demoDraft(RecipeSource source, String? url) => Recipe(
  id: 'draft',
  title: 'Spicy peanut noodles',
  source: source,
  sourceUrl: url,
  minutes: 20,
  portions: 4,
  vegetarian: true,
  isNew: true,
  mainTag: 'Noodles',
  color: AppColors.sun,
  ingredients: const [
    Ingredient(name: 'Udon noodles', quantity: 400, unit: 'g', aisle: Aisle.pantry),
    Ingredient(name: 'Peanut butter', quantity: 3, unit: 'tbsp', aisle: Aisle.pantry),
    Ingredient(name: 'Soy sauce', quantity: 2, unit: 'tbsp', aisle: Aisle.pantry),
    Ingredient(name: 'Chili crisp', quantity: 1, unit: 'tbsp', aisle: Aisle.pantry, guessed: true),
    Ingredient(name: 'Cucumber', quantity: 1, aisle: Aisle.veg),
    Ingredient(name: 'Spring onions', quantity: 2, aisle: Aisle.veg),
  ],
  steps: const [
    'Cook the noodles, then rinse under cold water.',
    'Whisk peanut butter, soy sauce, chili crisp and a splash of hot water.',
    'Toss the noodles in the sauce and top with cucumber and spring onions.',
  ],
);
