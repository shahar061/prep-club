import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models.dart';
import '../../data/recipes_repository.dart';
import '../kitchen/kitchen_controller.dart';

enum ImportStage { idle, fetching, watching, writing, ready, failed }

enum ImportError { notSupported }

class ImportState {
  const ImportState({this.stage = ImportStage.idle, this.url, this.source, this.draft, this.error});

  final ImportStage stage;
  final String? url;
  final RecipeSource? source;
  final Recipe? draft;
  final ImportError? error;

  bool get busy => stage == ImportStage.fetching || stage == ImportStage.watching || stage == ImportStage.writing;
}

/// Works out which app a shared link came from, or null if we can't import it.
RecipeSource? detectSource(String input) {
  final uri = Uri.tryParse(input.trim());
  if (uri == null || !uri.hasScheme || !(uri.scheme == 'http' || uri.scheme == 'https')) return null;
  final host = uri.host.toLowerCase();
  if (host == 'instagram.com' || host.endsWith('.instagram.com')) return RecipeSource.reel;
  if (host == 'tiktok.com' || host.endsWith('.tiktok.com')) return RecipeSource.tiktok;
  return null;
}

/// How long each simulated stage takes. Tests set this to zero.
final importStepDelayProvider = Provider<Duration>((ref) => const Duration(milliseconds: 1100));

/// Phase 1 simulation of the reel import. Phase 4 replaces [_run] with a call
/// to the Cloud Run worker (yt-dlp + an LLM via OpenRouter) and listens to
/// the import row's status through Supabase Realtime.
class ImportController extends Notifier<ImportState> {
  int _runId = 0;

  @override
  ImportState build() {
    ref.onDispose(() => _runId++);
    return const ImportState();
  }

  Future<bool> start(String url) async {
    final source = detectSource(url);
    if (source == null) {
      state = ImportState(stage: ImportStage.failed, url: url, error: ImportError.notSupported);
      return false;
    }
    final run = ++_runId;
    final delay = ref.read(importStepDelayProvider);
    for (final stage in [ImportStage.fetching, ImportStage.watching, ImportStage.writing]) {
      state = ImportState(stage: stage, url: url, source: source);
      await Future<void>.delayed(delay);
      if (run != _runId) return false;
    }
    state = ImportState(stage: ImportStage.ready, url: url, source: source, draft: _sampleDraft(url, source));
    return true;
  }

  /// Saves the draft into the pool and returns its id. Throws [PoolFailure]
  /// and keeps the draft when it can't be saved.
  Future<String?> save() async {
    final draft = state.draft;
    if (draft == null) return null;
    final [saved] = await ref.read(poolControllerProvider).add([draft]);
    ref.read(kitchenProvider.notifier).addXp(XpReward.importRecipe);
    reset();
    return saved.id;
  }

  void reset() {
    _runId++;
    state = const ImportState();
  }

  Recipe _sampleDraft(String url, RecipeSource source) => Recipe(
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
}

final importProvider = NotifierProvider<ImportController, ImportState>(ImportController.new);
