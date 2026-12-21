import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import 'household_controller.dart';

/// Asks for one line of text. Returns null on cancel.
Future<String?> showTextPrompt(
  BuildContext context, {
  required String title,
  required String label,
  required String confirm,
  String initial = '',
  String? message,
  bool code = false,
}) {
  final controller = TextEditingController(text: initial);
  final l = context.l10n;
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message != null) ...[Text(message), const SizedBox(height: 12)],
          TextField(
            controller: controller,
            autofocus: true,
            maxLength: 40,
            textCapitalization: code ? TextCapitalization.characters : TextCapitalization.words,
            textDirection: code ? TextDirection.ltr : null,
            decoration: InputDecoration(labelText: label, hintText: code ? 'PREP-XXXXXX' : null, counterText: ''),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        TextButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(confirm)),
      ],
    ),
  ).whenComplete(controller.dispose);
}

Future<bool> showConfirm(BuildContext context, {required String message, required String confirm}) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFFB3261E)),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Who's in the kitchen, its invite code, and the ways out of it.
class MembersSheet extends ConsumerStatefulWidget {
  const MembersSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.cream,
    builder: (_) => const MembersSheet(),
  );

  @override
  ConsumerState<MembersSheet> createState() => _MembersSheetState();
}

class _MembersSheetState extends ConsumerState<MembersSheet> {
  bool _busy = false;

  HouseholdController get _ctrl => ref.read(householdProvider.notifier);

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on HouseholdFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.error(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinOther(Household h) async {
    final l = context.l10n;
    final code = await showTextPrompt(
      context,
      title: l.joinOtherKitchen,
      label: l.inviteCodeField,
      confirm: l.joinCta,
      message: l.switchKitchenConfirm(h.name),
      code: true,
    );
    if (code == null || code.trim().isEmpty || !mounted) return;
    await _run(() async {
      await _ctrl.join(code: code, myName: h.me?.name ?? '');
      if (mounted) Navigator.pop(context);
    });
  }

  Future<void> _leave(Household h) async {
    final l = context.l10n;
    if (!await showConfirm(context, message: l.leaveKitchenConfirm(h.name), confirm: l.leave) || !mounted) return;
    // Close first: leaving sends the app back to kitchen setup.
    final ctrl = _ctrl;
    final messenger = ScaffoldMessenger.of(context);
    final errorText = l.error;
    Navigator.pop(context);
    try {
      await ctrl.leave();
    } on HouseholdFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final h = ref.watch(householdProvider).value;
    if (h == null) return const SizedBox(height: 120);
    const colors = [AppColors.sun, AppColors.pink, AppColors.mint, AppColors.grape, AppColors.lime, AppColors.white];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.membersTitle, style: AppTheme.display(locale, size: 28)),
            const SizedBox(height: 12),
            for (final (i, m) in h.meFirst.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: InitialAvatar(m.initial, color: colors[i % colors.length], size: 40),
                title: Text(m.id == h.myId ? l.youSuffix(m.name) : m.name, style: text.titleMedium),
              ),
            const SizedBox(height: 12),
            ChunkyCard(
              color: AppColors.lime,
              shadow: 3,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.inviteTitle, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        Text(
                          h.inviteCode,
                          textDirection: TextDirection.ltr,
                          style: AppTheme.display(const Locale('en'), size: 24),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.share,
                    onPressed: () => SharePlus.instance.share(ShareParams(text: l.inviteShareText(h.inviteCode))),
                    icon: const Icon(Icons.ios_share_rounded, color: AppColors.ink),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: !_busy,
              leading: const Icon(Icons.autorenew_rounded, color: AppColors.ink),
              title: Text(l.newCode),
              subtitle: Text(l.newCodeHint),
              onTap: () => _run(_ctrl.rotateInviteCode),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: !_busy,
              leading: const Icon(Icons.vpn_key_outlined, color: AppColors.ink),
              title: Text(l.joinOtherKitchen),
              onTap: () => _joinOther(h),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: !_busy,
              leading: const Icon(Icons.logout_rounded, color: Color(0xFFB3261E)),
              title: Text(l.leaveKitchen, style: const TextStyle(color: Color(0xFFB3261E))),
              onTap: () => _leave(h),
            ),
          ],
        ),
      ),
    );
  }
}
