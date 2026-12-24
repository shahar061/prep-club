import 'package:prep_club/data/import_repository.dart';
import 'package:prep_club/data/models.dart';

/// Stands in for the import server and its table. Imports stay in "fetching"
/// until a test moves them along.
class FakeImportServer implements ImportRepository {
  FakeImportServer([List<ImportJob> jobs = const []]) : jobs = List.of(jobs);

  final List<ImportJob> jobs;

  /// What was started: links and video paths, with the language.
  final started = <(String, String)>[];
  final closed = <String>[];
  ImportFailure? refuse;

  Future<String> _start(String what, String language, RecipeSource source, String? url) async {
    if (refuse case final failure?) throw failure;
    started.add((what, language));
    final id = 'import-${started.length}';
    jobs.insert(0, ImportJob(id: id, stage: ImportStage.fetching, source: source, url: url));
    return id;
  }

  @override
  Future<String> startLink(String url, RecipeSource source, String language) => _start(url, language, source, url);

  @override
  Future<String> startVideo(String path, String language) => _start(path, language, RecipeSource.manual, null);

  @override
  Future<List<ImportJob>> fetchOpen() async => List.of(jobs);

  @override
  Future<void> close(String id) async {
    closed.add(id);
    jobs.removeWhere((j) => j.id == id);
  }

  void finish(String id, {ImportProblem? problem}) {
    final i = jobs.indexWhere((j) => j.id == id);
    final ImportJob(:source, :url) = jobs[i];
    jobs[i] = ImportJob(
      id: id,
      stage: problem == null ? ImportStage.ready : ImportStage.failed,
      source: source,
      url: url,
      draft: problem == null ? demoDraft(source, url) : null,
      problem: problem,
    );
  }
}
