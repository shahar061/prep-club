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
    // What import-api/src/recipe.ts writes.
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

  group('calling the server', () {
    const userId = '00000000-0000-0000-0000-0000000000a1';
    late List<http.BaseRequest> requests;
    late List<Map<String, dynamic>> bodies;
    late int status;

    /// A signed-in phone whose every request lands in [requests].
    Future<ImportRepository> repo({String url = 'https://api.example'}) async {
      final client = MockClient.streaming((r, body) async {
        final bytes = await body.toBytes();
        requests.add(r is http.Request ? r : http.Request(r.method, r.url));
        final storage = r.url.host == 'db.example';
        final answer = storage ? (r.method == 'DELETE' ? '[]' : '{"Key": "k", "Id": "i"}') : '{"id": "import-1"}';
        if (!storage) bodies.add(jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>);
        return http.StreamedResponse(Stream.value(utf8.encode(answer)), storage ? 200 : status);
      });
      final supabase = sb.SupabaseClient('https://db.example', 'key', httpClient: client);
      String part(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
      final token = '${part({'alg': 'HS256'})}.${part({'exp': 4102444800, 'sub': userId})}.c2ln';
      await supabase.auth.recoverSession(
        jsonEncode({
          'access_token': token,
          'refresh_token': 'r',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': 4102444800,
          'user': {'id': userId, 'aud': '', 'app_metadata': {}, 'user_metadata': {}, 'created_at': '2026-12-24T00:00:00Z'},
        }),
      );
      return SupabaseImportRepository(supabase, url, httpClient: client);
    }

    setUp(() {
      requests = [];
      bodies = [];
      status = 202;
    });

    Matcher fails(ImportFailureKind kind) => throwsA(isA<ImportFailure>().having((f) => f.kind, 'kind', kind));

    Future<File> video() async {
      final folder = await Directory.systemTemp.createTemp();
      addTearDown(() => folder.delete(recursive: true));
      return File('${folder.path}/v.mov')..writeAsBytesSync([1, 2, 3]);
    }

    test('a link goes straight to the server', () async {
      const link = 'https://www.instagram.com/reel/abc/';
      expect(await (await repo()).startLink(link, RecipeSource.reel, 'he'), 'import-1');
      expect(requests.single.url.toString(), 'https://api.example/api/imports');
      expect(requests.single.headers['Authorization'], startsWith('Bearer ey'));
      expect(bodies.single, {'url': link, 'language': 'he'});
    });

    test('a video goes through my folder in storage', () async {
      expect(await (await repo()).startVideo((await video()).path, 'he'), 'import-1');
      final path = bodies.single['video'] as String;
      expect(path, matches('^$userId/[0-9]+[.]mp4\$'));
      expect(requests.first.url.path, '/storage/v1/object/import-videos/$path');
      expect(requests, hasLength(2));
    });

    test('a refused video does not stay in storage', () async {
      status = 429;
      await expectLater((await repo()).startVideo((await video()).path, 'he'), fails(ImportFailureKind.tooMany));
      await pumpEventQueue();
      expect(requests.last.method, 'DELETE');
    });

    test('refusals are told apart', () async {
      final phone = await repo();
      Future<String> start() => phone.startLink('https://vm.tiktok.com/x', RecipeSource.tiktok, 'en');
      status = 429;
      await expectLater(start(), fails(ImportFailureKind.tooMany));
      status = 502;
      await expectLater(start(), fails(ImportFailureKind.unknown));
      requests.clear();
      await expectLater(
        (await repo(url: '')).startLink('https://vm.tiktok.com/x', RecipeSource.tiktok, 'en'),
        fails(ImportFailureKind.notSetUp),
      );
      expect(requests, isEmpty);
    });
  });
}
