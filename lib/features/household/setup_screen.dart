import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import '../auth/auth_controller.dart';
import 'household_controller.dart';

enum _Mode { create, join }

/// First stop after signing in: say your name, then start a kitchen or join
/// your partner's with their code.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  late final TextEditingController _name;
  TextEditingController? _kitchen;
  final _code = TextEditingController();
  _Mode _mode = _Mode.create;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _name = TextEditingController(text: user?.name ?? '');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _kitchen ??= TextEditingController(text: context.l10n.defaultKitchenName);
  }

  @override
  void dispose() {
    _name.dispose();
    _kitchen?.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = context.l10n;
    if (_name.text.trim().isEmpty) {
      setState(() => _error = l.errNameRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final household = ref.read(householdProvider.notifier);
    try {
      if (_mode == _Mode.create) {
        final kitchenName = _kitchen!.text.trim().isEmpty ? l.defaultKitchenName : _kitchen!.text;
        await household.create(kitchenName: kitchenName, myName: _name.text);
      } else {
        await household.join(code: _code.text, myName: _name.text);
      }
      // The router moves on to the app once the kitchen exists.
    } on HouseholdFailure catch (e) {
      if (mounted) setState(() => _error = l.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;

    Widget option(_Mode mode, Color color, IconData icon, String title, String hint, Widget field) {
      final selected = _mode == mode;
      return ChunkyCard(
        color: selected ? color : AppColors.white,
        shadow: selected ? 4 : 2,
        onTap: selected
            ? null
            : () => setState(() {
                _mode = mode;
                _error = null;
              }),
        semanticLabel: selected ? null : title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.ink),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: text.titleMedium)),
                Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: AppColors.ink),
              ],
            ),
            const SizedBox(height: 4),
            Text(hint, style: text.bodySmall?.copyWith(color: AppColors.ink)),
            if (selected) ...[const SizedBox(height: 12), field],
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            Semantics(header: true, child: Text(l.setupTitle, style: AppTheme.display(locale, size: 36))),
            const SizedBox(height: 8),
            Text(l.setupBody, style: text.bodyLarge?.copyWith(color: AppColors.inkSoft)),
            const SizedBox(height: 24),
            TextField(
              key: const Key('name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.givenName],
              maxLength: 40,
              decoration: InputDecoration(labelText: l.yourName, helperText: l.yourNameHint, counterText: ''),
            ),
            const SizedBox(height: 20),
            option(
              _Mode.create,
              AppColors.lime,
              Icons.soup_kitchen_outlined,
              l.createKitchen,
              l.createKitchenHint,
              TextField(
                key: const Key('kitchenName'),
                controller: _kitchen,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l.kitchenName, counterText: ''),
              ),
            ),
            const SizedBox(height: 14),
            option(
              _Mode.join,
              AppColors.mint,
              Icons.vpn_key_outlined,
              l.joinKitchen,
              l.joinKitchenHint,
              TextField(
                key: const Key('inviteCode'),
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                textDirection: TextDirection.ltr,
                style: AppTheme.display(const Locale('en'), size: 22),
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(hintText: 'PREP-XXXXXX'),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: text.bodyMedium?.copyWith(color: const Color(0xFFB3261E), fontWeight: FontWeight.w600),
                ),
              ),
            ],
            const SizedBox(height: 20),
            ChunkyButton(
              label: _mode == _Mode.create ? l.createCta : l.joinCta,
              onPressed: _busy ? null : _submit,
              trailing: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.ink),
                    )
                  : null,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => ref.read(authProvider.notifier).signOut(),
              style: TextButton.styleFrom(foregroundColor: AppColors.inkSoft, minimumSize: const Size.fromHeight(48)),
              child: Text(l.signOut),
            ),
          ],
        ),
      ),
    );
  }
}
