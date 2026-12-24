import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import '../../data/recipes_repository.dart';
import '../kitchen/kitchen_controller.dart';
import 'import_controller.dart';

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key, this.initialUrl});

  /// Set when the app is opened from the share sheet (Phase 4).
  final String? initialUrl;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  late final _controller = TextEditingController(text: widget.initialUrl);

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialUrl != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) setState(() => _controller.text = data!.text!.trim());
  }

  void _start() {
    FocusScope.of(context).unfocus();
    ref.read(importProvider.notifier).start(_controller.text);
  }

  Future<void> _save() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final String? id;
    try {
      id = await ref.read(importProvider.notifier).save();
    } on PoolFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.error(e))));
      return;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (id == null || !mounted) return;
    final router = GoRouter.of(context);
    router.pop();
    router.push(Routes.recipe(id));
    messenger.showSnackBar(SnackBar(content: Text('${l.importSaved} ${l.xpGain(XpReward.importRecipe)}')));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final state = ref.watch(importProvider);
    final text = Theme.of(context).textTheme;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !state.busy) ref.read(importProvider.notifier).reset();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.importTitle),
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              if (state.stage == ImportStage.idle || state.stage == ImportStage.failed) ...[
                Text(l.importIntro, style: text.bodyLarge?.copyWith(color: AppColors.inkSoft)),
                const SizedBox(height: 16),
                TextField(
                  controller: _controller,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  onSubmitted: (_) => _start(),
                  decoration: InputDecoration(
                    labelText: l.importLinkLabel,
                    hintText: 'https://www.instagram.com/reel/…',
                    errorText: state.error == ImportError.notSupported ? l.importNotSupported : null,
                    suffixIcon: TextButton(onPressed: _paste, child: Text(l.importPaste)),
                  ),
                ),
                const SizedBox(height: 16),
                ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) => ChunkyButton(
                    label: l.importStart,
                    icon: Icons.auto_awesome_rounded,
                    onPressed: _controller.text.trim().isEmpty ? null : _start,
                  ),
                ),
                const SizedBox(height: 18),
                ChunkyCard(
                  color: AppColors.mint,
                  shadow: 0,
                  radius: AppShape.radiusM,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.ios_share_rounded, color: AppColors.ink),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(l.importTip, style: text.bodySmall?.copyWith(color: AppColors.ink)),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                if (state.source != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Pill(l.importSharedFrom(l.source(state.source!)), fontSize: 13),
                  ),
                const SizedBox(height: 10),
                Text(l.importCooking, style: AppTheme.display(locale, size: 28)),
                const SizedBox(height: 16),
                ChunkyCard(
                  child: Column(
                    children: [
                      _StepLine(label: l.importStepFetch, stage: ImportStage.fetching, current: state.stage),
                      _StepLine(label: l.importStepWatch, stage: ImportStage.watching, current: state.stage),
                      _StepLine(label: l.importStepWrite, stage: ImportStage.writing, current: state.stage),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: state.draft == null
                      ? Padding(
                          key: const ValueKey('hint'),
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(l.importCloseHint, textAlign: TextAlign.center, style: text.bodySmall),
                        )
                      : _DraftCard(
                          key: const ValueKey('draft'),
                          onSave: _saving ? null : _save,
                          onAnother: _saving ? null : () => ref.read(importProvider.notifier).reset(),
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.label, required this.stage, required this.current});

  final String label;
  final ImportStage stage;
  final ImportStage current;

  @override
  Widget build(BuildContext context) {
    final done = current.index > stage.index;
    final active = current == stage;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            height: 26,
            child: done
                ? const InitialAvatar('✓', color: AppColors.lime, size: 26)
                : active
                ? const CircularProgressIndicator(strokeWidth: 3, color: AppColors.tomato)
                : Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.dash, width: AppShape.borderWidth),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: done || active ? AppColors.ink : AppColors.inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DraftCard extends ConsumerWidget {
  const _DraftCard({super.key, required this.onSave, required this.onAnother});

  /// Null while the draft is being saved.
  final VoidCallback? onSave;
  final VoidCallback? onAnother;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final draft = ref.watch(importProvider).draft!;
    final guessed = draft.ingredients.where((i) => i.guessed).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChunkyCard(
          color: draft.color,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Pill(l.importDraft),
              const SizedBox(height: 8),
              Text(draft.title, style: AppTheme.display(locale, size: 24)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Pill(l.duration(draft.minutes), color: AppColors.white),
                  Pill(l.portions(draft.portions), color: AppColors.white),
                  if (draft.mainTag != null) Pill(draft.mainTag!, color: AppColors.white),
                ],
              ),
              const SizedBox(height: 12),
              Text(l.importCounts(draft.ingredients.length, draft.steps.length), style: text.titleSmall),
              const SizedBox(height: 4),
              Text(
                draft.ingredients.map((i) => i.name).join(', '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
        if (guessed.isNotEmpty) ...[
          const SizedBox(height: 12),
          ChunkyCard(
            color: AppColors.cream,
            shadow: 0,
            radius: AppShape.radiusM,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.help_outline_rounded, color: AppColors.tomato),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(l.importGuessNote(guessed.first.name), style: text.bodySmall?.copyWith(color: AppColors.ink)),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        ChunkyButton(
          label: l.importSave,
          onPressed: onSave,
          trailing: Pill(l.xpGain(XpReward.importRecipe), color: AppColors.lime, fontSize: 13),
        ),
        TextButton(
          onPressed: onAnother,
          style: TextButton.styleFrom(foregroundColor: AppColors.ink, minimumSize: const Size.fromHeight(48)),
          child: Text(l.importAnother),
        ),
      ],
    );
  }
}
