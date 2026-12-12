import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/catalyst_ui.dart';
import 'auth_controller.dart';

class MaintenanceScreen extends ConsumerStatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  ConsumerState<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends ConsumerState<MaintenanceScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now().toUtc();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now().toUtc());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatRemaining(DateTime endsAt) {
    final diff = endsAt.toUtc().difference(_now);
    if (diff.isNegative) return 'Completing soon';
    final hours = diff.inHours;
    final mins = diff.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = diff.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${hours.toString().padLeft(2, '0')}:$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final boot = ref.watch(bootControllerProvider).value;
    final endsAt = boot?.activeMaintenanceEndsAt;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(CatalystSpacing.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: CatalystCard(
                padding: const EdgeInsets.all(CatalystSpacing.s24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c.warning.withValues(alpha: 0.14),
                            borderRadius:
                                BorderRadius.circular(CatalystRadius.control),
                          ),
                          child: Icon(
                            LucideIcons.wrench,
                            size: 20,
                            color: c.warning,
                          ),
                        ),
                        const SizedBox(width: CatalystSpacing.s12),
                        Expanded(
                          child: Text(
                            l10n.maintenanceTitle,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: CatalystSpacing.s16),
                    Text(
                      boot?.activeMaintenanceMessage ??
                          'Scheduled maintenance is in progress.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    if (endsAt != null) ...[
                      const SizedBox(height: CatalystSpacing.s20),
                      Container(
                        padding: const EdgeInsets.all(CatalystSpacing.s16),
                        decoration: BoxDecoration(
                          color: c.surfaceRaised,
                          borderRadius:
                              BorderRadius.circular(CatalystRadius.control),
                          border: Border.all(color: c.borderHairline),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                l10n.maintenanceRemainingLabel,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            const SizedBox(width: CatalystSpacing.s8),
                            Text(
                              _formatRemaining(endsAt),
                              style: catalystMonoStyle(
                                context,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: CatalystSpacing.s24),
                    Row(
                      children: [
                        Expanded(
                          child: CatalystButton(
                            label: 'Check status',
                            variant: CatalystButtonVariant.secondary,
                            icon: LucideIcons.refreshCw,
                            onPressed: () => ref
                                .read(bootControllerProvider.notifier)
                                .refresh(),
                          ),
                        ),
                        if (boot?.authenticated == true) ...[
                          const SizedBox(width: CatalystSpacing.s12),
                          Expanded(
                            child: CatalystButton(
                              label: l10n.signOutAction,
                              variant: CatalystButtonVariant.ghost,
                              onPressed: () => ref
                                  .read(bootControllerProvider.notifier)
                                  .signOut(),
                            ),
                          ),
                        ],
                      ],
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
