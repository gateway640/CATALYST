import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/catalyst_ui.dart';
import 'auth_controller.dart';

class ForceUpdateScreen extends ConsumerWidget {
  const ForceUpdateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.clean;
    final currentVersion = ref.watch(appVersionProvider).value ?? '1.0.0';
    final minVersion =
        ref.watch(bootControllerProvider).value?.minAppVersion ?? '1.0.0';

    return Scaffold(
      backgroundColor: c.canvasBackground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: CleanCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.surfaceMuted,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.borderLight),
                        ),
                        child: Icon(
                          LucideIcons.download,
                          size: 18,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.updateRequiredTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.updateRequiredBody,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: c.canvasBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: c.borderLight),
                      ),
                      child: Text(
                        'Installed: $currentVersion  •  Required: $minVersion',
                        style: catalystMonoStyle(context, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 20),
                    CleanButton(
                      label: 'Re-check version',
                      fullWidth: true,
                      onPressed: () =>
                          ref.read(bootControllerProvider.notifier).refresh(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AccountBlockedScreen extends ConsumerWidget {
  const AccountBlockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    return Scaffold(
      backgroundColor: c.canvasBackground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: CleanCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.destructiveBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.destructiveBorder),
                        ),
                        child: Icon(
                          LucideIcons.shieldAlert,
                          size: 18,
                          color: c.destructive,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Account unavailable',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your profile has been suspended or deactivated. Contact your institution administrator.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    CleanButton(
                      label: 'Sign out',
                      fullWidth: true,
                      onPressed: () =>
                          ref.read(bootControllerProvider.notifier).signOut(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BootLoadingScreen extends StatelessWidget {
  const BootLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Scaffold(
      backgroundColor: c.canvasBackground,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShadSkeleton(height: 22, width: 150),
              SizedBox(height: 10),
              ShadSkeleton(height: 14, width: 220),
            ],
          ),
        ),
      ),
    );
  }
}

class BootErrorScreen extends ConsumerWidget {
  const BootErrorScreen({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    return Scaffold(
      backgroundColor: c.canvasBackground,
      body: CatalystErrorState(
        message: message,
        onRetry: () => ref.read(bootControllerProvider.notifier).refresh(),
      ),
    );
  }
}
