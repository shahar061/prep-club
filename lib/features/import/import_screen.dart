import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import '../../data/models.dart';
import '../../data/recipes_repository.dart';
import '../../data/share_inbox.dart';
import '../kitchen/kitchen_controller.dart';
import 'import_controller.dart';

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key, this.jobId, this.shared});

  /// Opens an import that is already under way.
  final String? jobId;

  /// Starts importing this right away (from the share sheet).
  final SharedItem? shared;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _controller = TextEditingController();
  late String? _jobId = widget.jobId;
  bool _starting = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.shared case final shared?) {
      final text = shared.text;
      if (text != null) _controller.text = findLink(text) ?? text;
      _starting = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => shared.videoPath == null ? _startLink() : _startVideo(shared.videoPath!),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null && mounted) setState(() => _controller.text = findLink(text) ?? text.trim());
  }

  Future<void> _startLink([String? url]) async {
    final link = url ?? findLink(_controller.text);
    if (link == null) {
      setState(() {
        _starting = false;
        _error = context.l10n.importNotSupported;
      });
      return;
    }
    await _start((imports, language) => imports.startLink(link, language));
  }

  Future<void> _startVideo(String path) => _start((imports, language) => imports.startVideo(path, language));

  Future<void> _pickVideo() async {
    final path = await ref.read(videoPickerProvider)();
    if (path != null && mounted) await _startVideo(path);
  }

  Future<void> _start(Future<String> Function(ImportsController imports, String language) start) async {
    FocusScope.of(context).unfocus();
    final l = context.l10n;
    final imports = ref.read(importsProvider.notifier);
    // A new try replaces the failed one on screen.
    final before = _jobId;
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      final id = await start(imports, Localizations.localeOf(context).languageCode);
      if (before != null) unawaited(imports.dismiss(before));
      if (mounted) setState(() => _jobId = id);
    } on ImportFailure catch (e) {
      if (mounted) setState(() => _error = l.error(e));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _save(ImportJob job) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _saving = true);
    final String id;
    try {
      id = await ref.read(importsProvider.notifier).save(job);
    } on PoolFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.error(e))));
      if (mounted) setState(() => _saving = false);
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text('${l.importSaved} ${l.xpGain(XpReward.importRecipe)}')));
    if (!mounted) return;
    router.pop();
    router.push(Routes.recipe(id));
  }

  /// Back to the form. A draft or a running import stays on the pool screen.
  void _another({String? dismiss}) {
    if (dismiss != null) ref.read(importsProvider.notifier).dismiss(dismiss);
    _controller.clear();
    setState(() {
      _jobId = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final id = _jobId;
    final job = id == null ? null : ref.watch(importByIdProvider(id));

    return Scaffold(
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
          children: _starting
              ? _progress(null)
              : switch (job?.stage) {
                  null => _form(),
                  ImportStage.failed => _failed(job!),
                  _ => _progress(job),
                },
        ),
      ),
    );
  }

  List<Widget> _form() {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return [
      Text(l.importIntro, style: text.bodyLarge?.copyWith(color: AppColors.inkSoft)),
      const SizedBox(height: 16),
      TextField(
        controller: _controller,
        keyboardType: TextInputType.url,
        autocorrect: false,
        onSubmitted: (_) => _startLink(),
        decoration: InputDecoration(
          labelText: l.importLinkLabel,
          hintText: 'https://www.instagram.com/reel/…',
          errorText: _error,
          errorMaxLines: 3,
          suffixIcon: TextButton(onPressed: _paste, child: Text(l.importPaste)),
        ),
      ),
      const SizedBox(height: 16),
      ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => ChunkyButton(
          label: l.importStart,
          icon: Icons.auto_awesome_rounded,
          onPressed: _controller.text.trim().isEmpty ? null : _startLink,
        ),
      ),
      const SizedBox(height: 6),
      _QuietButton(label: l.importPickVideo, icon: Icons.video_library_outlined, onPressed: _pickVideo),
      // Sharing to the app on iOS needs a share extension, which it doesn't have yet.
      if (defaultTargetPlatform == TargetPlatform.android) ...[
        const SizedBox(height: 12),
        ChunkyCard(
          color: AppColors.mint,
          shadow: 0,
          radius: AppShape.radiusM,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.share_rounded, color: AppColors.ink),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l.importTip, style: text.bodySmall?.copyWith(color: AppColors.ink)),
              ),
            ],
          ),
        ),
      ],
    ];
  }

  /// Null while the import is being sent to the server.
  List<Widget> _progress(ImportJob? job) {
    final l = context.l10n;
    final stage = job?.stage ?? ImportStage.fetching;
    return [
      if (job != null && job.source != RecipeSource.manual)
        Align(alignment: AlignmentDirectional.centerStart, child: Pill(l.importSharedFrom(l.source(job.source)), fontSize: 13)),
      const SizedBox(height: 10),
      if (job?.draft == null) ...[
        Text(l.importCooking, style: AppTheme.display(Localizations.localeOf(context), size: 28)),
        const SizedBox(height: 16),
        ChunkyCard(
          child: Column(
            children: [
              _StepLine(label: l.importStepFetch, stage: ImportStage.fetching, current: stage),
              _StepLine(label: l.importStepWatch, stage: ImportStage.watching, current: stage),
            ],
          ),
        ),
        // Until it is sent, closing the app would lose it.
        if (job != null)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(l.importCloseHint, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          ),
      ] else
        _DraftCard(draft: job!.draft!, onSave: _saving ? null : () => _save(job), onAnother: _saving ? null : _another),
      if (job?.draft != null)
        _QuietButton(
          label: l.importDismiss,
          onPressed: _saving ? null : () => _another(dismiss: job!.id),
        ),
    ];
  }

  List<Widget> _failed(ImportJob job) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final url = job.url;
    return [
      ChunkyCard(
        color: AppColors.pink,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.importFailedTitle, style: AppTheme.display(Localizations.localeOf(context), size: 24)),
            const SizedBox(height: 8),
            Text(l.importProblem(job.problem!), style: text.bodyLarge),
            if (url != null) ...[
              const SizedBox(height: 8),
              Text(url, maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr, style: text.bodySmall),
            ],
          ],
        ),
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(_error!, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
      const SizedBox(height: 16),
      ChunkyButton(label: l.importPickVideo, icon: Icons.video_library_outlined, onPressed: _pickVideo),
      const SizedBox(height: 6),
      if (url != null) _QuietButton(label: l.retry, onPressed: () => _startLink(url)),
      _QuietButton(
        label: l.importAnother,
        onPressed: () => _another(dismiss: job.id),
      ),
    ];
  }
}

class _QuietButton extends StatelessWidget {
  const _QuietButton({required this.label, required this.onPressed, this.icon});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    style: TextButton.styleFrom(foregroundColor: AppColors.ink, minimumSize: const Size.fromHeight(48)),
    icon: icon == null ? null : Icon(icon),
    label: Text(label),
  );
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

class _DraftCard extends StatelessWidget {
  const _DraftCard({required this.draft, required this.onSave, required this.onAnother});

  final Recipe draft;

  /// Null while the draft is being saved.
  final VoidCallback? onSave;
  final VoidCallback? onAnother;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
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
        _QuietButton(label: l.importAnother, onPressed: onAnother),
      ],
    );
  }
}
