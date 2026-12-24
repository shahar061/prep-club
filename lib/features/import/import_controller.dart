import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/backend.dart';
import '../../data/import_repository.dart';
import '../../data/models.dart';
import '../../data/recipes_repository.dart';
import '../auth/auth_controller.dart';
import '../kitchen/kitchen_controller.dart';

export '../../data/import_repository.dart' show ImportFailure, ImportFailureKind, ImportJob, ImportProblem, ImportStage;

/// Works out which app a link came from, or null if we can't import it.
RecipeSource? detectSource(String input) {
  final uri = Uri.tryParse(input.trim());
  if (uri == null || !uri.hasScheme || !(uri.scheme == 'http' || uri.scheme == 'https')) return null;
  final host = uri.host.toLowerCase();
  if (host == 'instagram.com' || host.endsWith('.instagram.com')) return RecipeSource.reel;
  if (host == 'tiktok.com' || host.endsWith('.tiktok.com')) return RecipeSource.tiktok;
  return null;
}

/// The first link we can import in a text, since apps share a link with words
/// around it.
String? findLink(String text) {
  for (final match in RegExp(r'https?://\S+', caseSensitive: false).allMatches(text)) {
    final link = match[0]!.replaceFirst(RegExp(r'''[.,;:!?)\]}"'»]+$'''), '');
    if (detectSource(link) != null) return link;
  }
  return null;
}

/// How often to ask how running imports are doing.
final importPollProvider = Provider<Duration>((ref) => const Duration(seconds: 2));

/// Lets the user pick a video from their phone; null when they back out.
final videoPickerProvider = Provider<Future<String?> Function()>(
  (ref) =>
      () async => (await ImagePicker().pickVideo(source: ImageSource.gallery))?.path,
);

/// My imports that still need something: running, ready to save, or failed.
/// They live on the server, so they are still here after the app was closed.
class ImportsController extends Notifier<List<ImportJob>> {
  Timer? _poll;

  /// Goes up whenever we change the list ourselves, so that an answer to an
  /// older question doesn't undo it.
  int _version = 0;

  ImportRepository get _repo => ref.read(importRepositoryProvider);

  @override
  List<ImportJob> build() {
    ref.watch(importRepositoryProvider);
    final userId = ref.watch(authProvider.select((s) => s.user?.id));
    _version++;
    ref.onDispose(() => _poll?.cancel());
    if (userId != null) Timer.run(refresh);
    return const [];
  }

  Future<void> refresh() async {
    if (!ref.mounted) return;
    final version = _version;
    try {
      final jobs = await _repo.fetchOpen();
      if (ref.mounted && version == _version) state = jobs;
    } on ImportFailure {
      // Keep what we have; the next round tries again.
    }
    if (ref.mounted) _schedule();
  }

  void _schedule() {
    _poll?.cancel();
    if (state.any((j) => j.busy)) _poll = Timer(ref.read(importPollProvider), refresh);
  }

  /// Starts importing [link] and returns the import's id. Throws
  /// [ImportFailure] when it can't start.
  Future<String> startLink(String link, String language) {
    final source = detectSource(link)!;
    return _started(_repo.startLink(link, source, language), source, link);
  }

  Future<String> startVideo(String path, String language) =>
      _started(_repo.startVideo(path, language), RecipeSource.manual, null);

  Future<String> _started(Future<String> start, RecipeSource source, String? url) async {
    final id = await start;
    if (!ref.mounted) return id;
    _version++;
    state = [ImportJob(id: id, stage: ImportStage.fetching, source: source, url: url), ...state];
    _schedule();
    return id;
  }

  /// Saves a draft into the pool and returns the recipe's id. Throws
  /// [PoolFailure] and keeps the draft when it can't be saved.
  Future<String> save(ImportJob job) async {
    final [saved] = await ref.read(poolControllerProvider).add([job.draft!]);
    ref.read(kitchenProvider.notifier).addXp(XpReward.importRecipe);
    unawaited(dismiss(job.id));
    return saved.id;
  }

  /// Drops an import from the list for good.
  Future<void> dismiss(String id) async {
    _version++;
    state = [
      for (final j in state)
        if (j.id != id) j,
    ];
    try {
      await _repo.close(id);
    } on ImportFailure {
      // It comes back on the next start, where it can be dismissed again.
    }
    _version++;
    _schedule();
  }
}

final importsProvider = NotifierProvider<ImportsController, List<ImportJob>>(ImportsController.new);

final importByIdProvider = Provider.family<ImportJob?, String>(
  (ref, id) => ref.watch(importsProvider).where((j) => j.id == id).firstOrNull,
);
