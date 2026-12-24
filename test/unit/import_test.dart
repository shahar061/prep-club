import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prep_club/data/import_repository.dart';
import 'package:prep_club/data/models.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

void main() {
  group('database rows', () {
    // What worker/recipe.py writes.
    const draft = {
      'title': 'Lemon orzo',
      'minutes': 40,
      'portions': 6,
      'difficulty': 'medium',
      'vegetarian': true,
      'freezes': false,
      'main_tag': null,
      'ingredients': [
        {'name': 'Orzo', 'quantity': 400, 'unit': 'g', 'aisle': 'pantry', 'guessed': true},
        {'name': 'Salt', 'quantity': null, 'unit': '', 'aisle': 'pantry', 'guessed': false},
      ],
      'steps': ['Bake.'],
    };
    final now = DateTime.utc(2026, 12, 24, 12);
    Map<String, dynamic> row(Map<String, Object?> values) => {
      'id': 'uuid',
      'source': 'reel',
      'source_url': 'https://www.instagram.com/reel/abc/',
      'status': 'fetching',
      'draft': null,
      'error': null,
      'updated_at': '2026-12-24T11:59:00+00:00',
      ...values,
    };

    test('a ready draft becomes a recipe', () {
      final job = importFromRow(row({'status': 'ready', 'draft': jsonDecode(jsonEncode(draft))}), now: now);
      final recipe = job.draft!;
      expect((recipe.title, recipe.minutes, recipe.portions, recipe.vegetarian), ('Lemon orzo', 40, 6, true));
      expect(recipe.difficulty, Difficulty.medium);
      expect(recipe.source, RecipeSource.reel);
      expect(recipe.sourceUrl, 'https://www.instagram.com/reel/abc/');
      expect(recipe.ingredients.first.guessed, isTrue);
      expect(recipe.ingredients.last.quantity, isNull);
      expect(recipe.isNew, isTrue);
    });

    test('failures say why, and unknown reasons fall back', () {
      ImportJob failed(String error) => importFromRow(row({'status': 'failed', 'error': error}), now: now);
      expect(failed('unavailable').problem, ImportProblem.unavailable);
      expect(failed('something new').problem, ImportProblem.unknown);
      expect(importFromRow(row({'status': 'ready'}), now: now).stage, ImportStage.failed);
    });

    test('an import that stopped moving counts as failed', () {
      expect(importFromRow(row({}), now: now).busy, isTrue);
      final stuck = importFromRow(row({'updated_at': '2026-12-24T11:00:00+00:00'}), now: now);
      expect((stuck.stage, stuck.problem), (ImportStage.failed, ImportProblem.unknown));
    });
  });

  group('calling the worker', () {
    late List<http.Request> requests;
    late int status;

    ImportRepository repo({String url = 'https://worker.example'}) => SupabaseImportRepository(
      sb.SupabaseClient('https://db.example', 'key'),
      url,
      httpClient: MockClient((r) async {
        requests.add(r);
        return http.Response('{"id": "import-1"}', status);
      }),
    );

    setUp(() {
      requests = [];
      status = 202;
    });

    Matcher fails(ImportFailureKind kind) => throwsA(isA<ImportFailure>().having((f) => f.kind, 'kind', kind));

    test('a link goes as JSON, a video as itself', () async {
      const link = 'https://www.instagram.com/reel/abc/';
      expect(await repo().startLink(link, RecipeSource.reel, 'he'), 'import-1');
      expect(requests.single.url.toString(), 'https://worker.example/imports');
      expect(jsonDecode(requests.single.body), {'url': link, 'language': 'he'});

      final folder = await Directory.systemTemp.createTemp();
      addTearDown(() => folder.delete(recursive: true));
      final video = File('${folder.path}/v.mp4')..writeAsBytesSync([1, 2, 3]);
      await repo().startVideo(video.path, 'he');
      expect(requests.last.url.toString(), 'https://worker.example/imports?language=he');
      expect(requests.last.headers['content-type'], startsWith('video/mp4'));
      expect(requests.last.bodyBytes, [1, 2, 3]);
    });

    test('refusals are told apart', () async {
      Future<String> start() => repo().startLink('https://vm.tiktok.com/x', RecipeSource.tiktok, 'en');
      status = 429;
      await expectLater(start(), fails(ImportFailureKind.tooMany));
      status = 502;
      await expectLater(start(), fails(ImportFailureKind.unknown));
      requests.clear();
      await expectLater(
        repo(url: '').startLink('https://vm.tiktok.com/x', RecipeSource.tiktok, 'en'),
        fails(ImportFailureKind.notSetUp),
      );
      expect(requests, isEmpty);
    });
  });
}
