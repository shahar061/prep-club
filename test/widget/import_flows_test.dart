import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prep_club/data/backend.dart';
import 'package:prep_club/data/models.dart';
import 'package:prep_club/data/share_inbox.dart';
import 'package:prep_club/features/import/import_controller.dart';

import '../fake_imports.dart';
import '../helpers.dart';

const _reel = 'https://www.instagram.com/reel/abc/';

void main() {
  /// Running imports show a spinner, so pumpAndSettle would never return.
  Future<void> pumpABit(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pumpWith(WidgetTester tester, FakeImportServer server, {String? language, String? video, bool signedIn = true}) =>
      pumpApp(
        tester,
        language: language,
        signedIn: signedIn,
        overrides: [importRepositoryProvider.overrideWithValue(server), videoPickerProvider.overrideWithValue(() async => video)],
      );

  Future<void> startFromForm(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Add a recipe from a link'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Look at this! $_reel');
    await tester.pump();
    await tester.tap(find.text('Cook it up'));
    await pumpABit(tester);
  }

  /// Plays the Android side of the share sheet.
  void Function(Map<String, String>) shareSheet(WidgetTester tester, [Map<String, String>? waiting]) {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(ShareInbox.channel, (call) async {
      final item = waiting;
      waiting = null;
      return item;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(ShareInbox.channel, null));
    return (item) {
      waiting = item;
      messenger.handlePlatformMessage(
        ShareInbox.channel.name,
        const StandardMethodCodec().encodeMethodCall(const MethodCall('shared')),
        (_) {},
      );
    };
  }

  testWidgets('an import goes on after leaving the screen and waits in the pool', (tester) async {
    final server = FakeImportServer();
    await pumpWith(tester, server);
    await startFromForm(tester);
    expect(server.started, [(_reel, 'en')]);
    expect(find.text('Getting the video and caption'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await pumpABit(tester);
    expect(find.text('Cooking up a recipe…'), findsOneWidget);

    server.finish('import-1');
    await tester.pumpAndSettle();
    expect(find.text('Ready to save'), findsOneWidget);
    await tester.tap(find.text('Spicy peanut noodles'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save to our pool'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to our pool'));
    await tester.pumpAndSettle();
    expect(find.text('Add to next week'), findsOneWidget);
    expect(server.closed, ['import-1']);
  });

  testWidgets('a failed link can be replaced by a saved video', (tester) async {
    final server = FakeImportServer();
    await pumpWith(tester, server, video: '/cache/reel.mp4');
    await startFromForm(tester);
    server.finish('import-1', problem: ImportProblem.unavailable);
    await tester.pumpAndSettle();
    expect(find.textContaining("We couldn't open this post"), findsOneWidget);

    await tester.tap(find.text('Use a video from my phone'));
    await pumpABit(tester);
    expect(server.started.last, ('/cache/reel.mp4', 'en'));
    expect(server.closed, ['import-1']);
    server.finish('import-2');
    await tester.pumpAndSettle();
    expect(find.text('Save to our pool'), findsOneWidget);
  });

  testWidgets('says why an import could not start, and keeps the link', (tester) async {
    final server = FakeImportServer()..refuse = const ImportFailure(ImportFailureKind.tooMany);
    await pumpWith(tester, server);
    await startFromForm(tester);
    expect(find.text("That's 30 imports in a day. Try again tomorrow."), findsOneWidget);
    expect(find.textContaining(_reel), findsOneWidget);
  });

  testWidgets('a reel shared to the open app starts importing', (tester) async {
    final server = FakeImportServer();
    final share = shareSheet(tester);
    await pumpWith(tester, server, language: 'he');
    share({'text': 'סרטון של דנה $_reel'});
    await pumpABit(tester);
    expect(server.started, [(_reel, 'he')]);
    server.finish('import-1');
    await tester.pumpAndSettle();
    expect(find.text('Spicy peanut noodles'), findsOneWidget);
  });

  testWidgets('sharing opens the app, and closing the import lands in the pool', (tester) async {
    final server = _InstantImports();
    shareSheet(tester, {'video': '/cache/shared/1.mp4'});
    await pumpWith(tester, server);
    expect(server.started, [('/cache/shared/1.mp4', 'en')]);
    expect(find.text('Save to our pool'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Our recipe pool'), findsOneWidget);
  });

  testWidgets('something shared while signed out waits for sign-in and a kitchen', (tester) async {
    final server = _InstantImports();
    shareSheet(tester, {'text': _reel});
    await pumpWith(tester, server, signedIn: false);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(server.started, isEmpty);
    await tester.tap(find.text('Create kitchen'));
    await tester.pumpAndSettle();
    expect(server.started, [(_reel, 'en')]);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Our recipe pool'), findsOneWidget);
  });

  testWidgets('sharing something else explains itself', (tester) async {
    final share = shareSheet(tester);
    await pumpWith(tester, FakeImportServer());
    share({'text': 'https://youtube.com/shorts/1'});
    await tester.pumpAndSettle();
    expect(find.text("That link isn't from Instagram or TikTok."), findsOneWidget);
  });

  testWidgets('running, ready and failed imports fit in Hebrew', (tester) async {
    final server = FakeImportServer(const [
      ImportJob(id: 'a', stage: ImportStage.watching, source: RecipeSource.reel, url: _reel),
      ImportJob(id: 'b', stage: ImportStage.watching, source: RecipeSource.tiktok, url: _reel),
      ImportJob(id: 'c', stage: ImportStage.watching, source: RecipeSource.reel, url: _reel),
    ]);
    server
      ..finish('b')
      ..finish('c', problem: ImportProblem.unavailable);
    server.jobs.removeAt(0);
    await pumpWith(tester, server, language: 'he');
    expect(find.text('מוכן לשמירה'), findsOneWidget);
    await tester.tap(find.text('הפעם זה לא הצליח'));
    await tester.pumpAndSettle();
    expect(find.text('סרטון מהטלפון שלי'), findsOneWidget);
  });
}

/// Finishes every import as soon as it starts.
class _InstantImports extends FakeImportServer {
  @override
  Future<String> startVideo(String path, String language) async => _finished(await super.startVideo(path, language));

  @override
  Future<String> startLink(String url, RecipeSource source, String language) async =>
      _finished(await super.startLink(url, source, language));

  String _finished(String id) {
    finish(id);
    return id;
  }
}
