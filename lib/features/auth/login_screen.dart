import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final auth = ref.read(authProvider.notifier);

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
                  ChunkyButton(
                    label: l.continueApple,
                    icon: Icons.apple,
                    color: AppColors.ink,
                    foreground: AppColors.cream,
                    onPressed: () => auth.signIn(SignInMethod.apple),
                  ),
                  const SizedBox(height: 12),
                  ChunkyButton(
                    label: l.continueGoogle,
                    icon: Icons.g_mobiledata_rounded,
                    color: AppColors.white,
                    onPressed: () => auth.signIn(SignInMethod.google),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () => auth.signIn(SignInMethod.email),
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
