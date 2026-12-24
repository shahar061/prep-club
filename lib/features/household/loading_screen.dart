import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/chunky.dart';
import '../auth/auth_controller.dart';
import 'household_controller.dart';

/// Shown right after sign-in while the kitchen loads, and when it can't.
class LoadingScreen extends ConsumerWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final household = ref.watch(householdProvider);
    final error = household.hasError && !household.isLoading ? household.error : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error == null) ...[
                  const CircularProgressIndicator(color: AppColors.tomato),
                  const SizedBox(height: 20),
                  Text(l.loadingKitchen, style: text.titleMedium),
                ] else ...[
                  const Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.ink),
                  const SizedBox(height: 16),
                  Text(l.error(error), style: text.titleMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  ChunkyButton(label: l.retry, onPressed: () => ref.invalidate(householdProvider)),
                  TextButton(
                    onPressed: () => ref.read(authProvider.notifier).signOut(),
                    style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                    child: Text(l.signOut),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
