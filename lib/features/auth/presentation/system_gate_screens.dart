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
    final c = context.colors;
    final currentVersion = ref.watch(appVersionProvider).value ?? '1.0.0';
    final minVersion =
        ref.watch(bootControllerProvider).value?.minAppVersion ?? '1.0.0';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(CatalystSpacing.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: CatalystCard(
                padding: const EdgeInsets.all(CatalystSpacing.s24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(LucideIcons.download, size: 28, color: c.accent),
                    const SizedBox(height: CatalystSpacing.s16),
                    Text(
                      l10n.updateRequiredTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: CatalystSpacing.s8),
                    Text(
                      l10n.updateRequiredBody,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: CatalystSpacing.s16),
                    Text(
                      'Installed: $currentVersion  •  Required: $minVersion',
                      style: catalystMonoStyle(context, fontSize: 12),
                    ),
                    const SizedBox(height: CatalystSpacing.s20),
                    CatalystButton(
                      label: 'Re-check version',
                      variant: CatalystButtonVariant.secondary,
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
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(CatalystSpacing.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: CatalystCard(
                padding: const EdgeInsets.all(CatalystSpacing.s24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(LucideIcons.shieldAlert, size: 28, color: c.danger),
                    const SizedBox(height: CatalystSpacing.s16),
                    Text(
                      'Account unavailable',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: CatalystSpacing.s8),
                    Text(
                      'Your profile has been suspended or deactivated. Contact your institution administrator.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: CatalystSpacing.s20),
                    CatalystButton(
                      label: 'Sign out',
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
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CatalystSkeletonLoader(height: 24, width: 160),
              SizedBox(height: CatalystSpacing.s12),
              CatalystSkeletonLoader(height: 14, width: 240),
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
    return Scaffold(
      body: CatalystErrorState(
        message: message,
        onRetry: () => ref.read(bootControllerProvider.notifier).refresh(),
      ),
    );
  }
}
