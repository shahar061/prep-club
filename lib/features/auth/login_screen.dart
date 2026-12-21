import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import '../../core/env.dart';
import '../../data/auth_repository.dart' show DemoAuthRepository;
import 'auth_controller.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final auth = ref.read(authProvider.notifier);

    // Sign in with Apple arrives with the iOS release (Phase 7).
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight - 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  const _StickerHero(),
                  const SizedBox(height: 28),
                  Text(l.appName, style: AppTheme.display(locale, size: 44)),
                  const SizedBox(height: 10),
                  Text(l.tagline, style: AppTheme.display(locale, size: 24, weight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Text(l.loginBody, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.inkSoft)),
                  const SizedBox(height: 28),
                  if (auth.googleAvailable) ...[
                    ChunkyButton(
                      label: l.continueGoogle,
                      icon: Icons.g_mobiledata_rounded,
                      color: AppColors.white,
                      onPressed: () => _google(context, ref),
                    ),
                    const SizedBox(height: 6),
                  ],
                  TextButton(
                    onPressed: () => EmailSignInSheet.show(context),
                    style: TextButton.styleFrom(foregroundColor: AppColors.ink, minimumSize: const Size.fromHeight(48)),
                    child: Text(l.emailLink, style: const TextStyle(decoration: TextDecoration.underline)),
                  ),
                  const SizedBox(height: 12),
                  ChunkyCard(
                    color: AppColors.mint,
                    shadow: 0,
                    radius: AppShape.radiusM,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(Icons.vpn_key_outlined, color: AppColors.ink),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(l.inviteHint, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.ink)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _google(BuildContext context, WidgetRef ref) async {
  try {
    await ref.read(authProvider.notifier).signInWithGoogle();
  } on AuthFailure catch (e) {
    if (e.kind == AuthFailureKind.cancelled || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.error(e))));
  }
}

/// Two steps in one sheet: type your email, then the code we mailed you.
class EmailSignInSheet extends ConsumerStatefulWidget {
  const EmailSignInSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.cream,
    builder: (_) => const EmailSignInSheet(),
  );

  @override
  ConsumerState<EmailSignInSheet> createState() => _EmailSignInSheetState();
}

class _EmailSignInSheetState extends ConsumerState<EmailSignInSheet> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() => _run(() async {
    await ref.read(authProvider.notifier).sendEmailCode(_email.text);
    _code.clear();
    if (mounted) setState(() => _codeSent = true);
  });

  Future<void> _verify() => _run(() async {
    await ref.read(authProvider.notifier).verifyEmailCode(_email.text, _code.text);
    if (mounted) Navigator.of(context).pop();
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.emailTitle, style: AppTheme.display(locale, size: 28)),
          const SizedBox(height: 6),
          Text(
            _codeSent ? l.codeSentTo(_email.text.trim()) : l.emailHint,
            style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
          ),
          if (_codeSent && !Env.hasBackend) ...[
            const SizedBox(height: 4),
            Text(l.demoCodeHint(DemoAuthRepository.demoCode), style: text.bodySmall),
          ],
          const SizedBox(height: 16),
          if (!_codeSent)
            TextField(
              key: const Key('email'),
              controller: _email,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              textDirection: TextDirection.ltr,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(labelText: l.emailField, errorText: _error),
            )
          else
            TextField(
              key: const Key('code'),
              controller: _code,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              textDirection: TextDirection.ltr,
              maxLength: 10,
              onSubmitted: (_) => _verify(),
              style: AppTheme.display(const Locale('en'), size: 24),
              decoration: InputDecoration(labelText: l.codeField, errorText: _error, counterText: ''),
            ),
          const SizedBox(height: 16),
          ChunkyButton(
            label: _codeSent ? l.verifyCode : l.sendCode,
            onPressed: _busy ? null : (_codeSent ? _verify : _send),
            trailing: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.ink))
                : null,
          ),
          if (_codeSent)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _busy ? null : () => setState(() => _codeSent = false),
                  style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                  child: Text(l.useOtherEmail),
                ),
                TextButton(
                  onPressed: _busy ? null : _send,
                  style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                  child: Text(l.resendCode),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Three tilted food "stickers" as a playful hero, drawn with shapes only.
class _StickerHero extends StatelessWidget {
  const _StickerHero();

  @override
  Widget build(BuildContext context) {
    Widget sticker(Color color, IconData icon, double turn) => Transform.rotate(
      angle: turn,
      child: ChunkyCard(
        color: color,
        radius: 24,
        padding: const EdgeInsets.all(18),
        child: Icon(icon, size: 40, color: AppColors.ink),
      ),
    );
    return ExcludeSemantics(
      child: SizedBox(
        height: 120,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            sticker(AppColors.pink, Icons.ramen_dining_outlined, -0.12),
            const SizedBox(width: 10),
            Padding(padding: const EdgeInsets.only(bottom: 30), child: sticker(AppColors.sun, Icons.egg_alt_outlined, 0.08)),
            const SizedBox(width: 10),
            sticker(AppColors.lime, Icons.local_grocery_store_outlined, -0.05),
          ],
        ),
      ),
    );
  }
}
