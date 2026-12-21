import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/chunky.dart';
import '../auth/auth_controller.dart';
import '../household/household_controller.dart';
import '../household/members_sheet.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);
    final household = ref.watch(householdProvider).value;
    final me = household?.me;
    final email = ref.watch(authProvider.select((a) => a.user?.email));

    String weekday(int d) => DateFormat.EEEE(locale.toLanguageTag()).format(DateTime(2024, 1, d)); // 1 Jan 2024 = Monday

    final toggles = [
      (NotificationKind.planNudge, l.notifPlan, l.notifPlanHint),
      (NotificationKind.listReady, l.notifList, l.notifListHint),
      (NotificationKind.recipeReady, l.notifReady, l.notifReadyHint),
      (NotificationKind.streakReminder, l.notifStreak, l.notifStreakHint),
      (NotificationKind.celebrations, l.notifParty, l.notifPartyHint),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle, style: AppTheme.display(locale, size: 26))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          ChunkyCard(
            color: AppColors.sun,
            padding: const EdgeInsets.all(14),
            onTap: () => _editName(context, ref, me?.name ?? ''),
            semanticLabel: '${l.yourName}: ${me?.name ?? ''}',
            child: Row(
              children: [
                InitialAvatar(me?.initial ?? '?', color: AppColors.white, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(me?.name ?? l.profile, style: text.titleMedium),
                      Text(email ?? l.profileHint, style: text.bodySmall?.copyWith(color: AppColors.ink)),
                    ],
                  ),
                ),
                Icon(Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded),
              ],
            ),
          ),
          _Section(
            title: l.language,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    for (final (code, label) in [('en', l.english), ('he', l.hebrew)])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChunkyChip(
                            label: label,
                            selected: locale.languageCode == code,
                            onTap: () => ctrl.setLanguage(code),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _Row(label: l.recipesWrittenIn, value: l.sameAsApp),
              _Row(label: l.units, value: l.metric, last: true),
            ],
          ),
          _Section(
            title: l.ourKitchen,
            children: [
              _Row(
                label: household?.name ?? l.members,
                value: l.membersValue(household?.members.length ?? 1),
                onTap: () => MembersSheet.show(context),
              ),
              _Row(label: l.cookDay, value: weekday(s.cookDay)),
              _Row(label: l.shoppingDay, value: weekday(s.shoppingDay)),
              _Row(
                label: l.dishesPerWeek,
                last: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: '−',
                      onPressed: s.dishesPerWeek > 1 ? () => ctrl.setDishesPerWeek(s.dishesPerWeek - 1) : null,
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                    Text('${s.dishesPerWeek}', style: text.titleMedium),
                    IconButton(
                      tooltip: '+',
                      onPressed: s.dishesPerWeek < 10 ? () => ctrl.setDishesPerWeek(s.dishesPerWeek + 1) : null,
                      icon: const Icon(Icons.add_circle_outline_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _Section(
            title: l.notificationsAndFun,
            footer: l.pushLimit,
            children: [
              for (final (kind, label, hint) in toggles)
                _Toggle(label: label, hint: hint, value: s.notifications[kind]!, onChanged: (v) => ctrl.setNotification(kind, v)),
              _Toggle(label: l.haptics, hint: l.hapticsHint, value: s.haptics, onChanged: ctrl.setHaptics, last: true),
            ],
          ),
          const SizedBox(height: 24),
          ChunkyButton(
            label: l.signOut,
            color: AppColors.white,
            icon: Icons.logout_rounded,
            onPressed: () => ref.read(authProvider.notifier).signOut(),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => _deleteAccount(context, ref),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFB3261E), minimumSize: const Size.fromHeight(48)),
            child: Text(l.deleteAccount),
          ),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context, WidgetRef ref, String current) async {
    final l = context.l10n;
    final name = await showTextPrompt(context, title: l.yourName, label: l.yourName, confirm: l.save, initial: current);
    if (name == null || name.trim().isEmpty || !context.mounted) return;
    try {
      await ref.read(householdProvider.notifier).setMyName(name);
    } on HouseholdFailure catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.error(e))));
    }
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    if (!await showConfirm(context, message: l.deleteAccountConfirm, confirm: l.delete) || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(householdProvider.notifier).deleteAccount();
    } on HouseholdFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.error(e))));
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.footer});

  final String title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
            child: Semantics(header: true, child: Text(title, style: text.titleMedium)),
          ),
          ChunkyCard(
            padding: EdgeInsets.zero,
            radius: 18,
            shadow: 3,
            child: Column(children: children),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, top: 8),
              child: Text(footer!, style: text.bodySmall),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, this.value, this.trailing, this.onTap, this.last = false});

  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: AppColors.line, width: 1.5)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
            ),
            if (value != null) Text(value!, style: text.bodyMedium?.copyWith(color: AppColors.inkSoft)),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _Toggle extends ConsumerWidget {
  const _Toggle({required this.label, required this.hint, required this.value, required this.onChanged, this.last = false});

  final String label;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.dash, width: 1.5)),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: (v) {
          tapHaptic(ref);
          onChanged(v);
        },
        title: Text(label, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
        subtitle: Text(hint, style: text.bodySmall),
        activeThumbColor: AppColors.ink,
        activeTrackColor: AppColors.lime,
        inactiveTrackColor: AppColors.line,
        inactiveThumbColor: AppColors.inkSoft,
        trackOutlineColor: const WidgetStatePropertyAll(AppColors.ink),
      ),
    );
  }
}
