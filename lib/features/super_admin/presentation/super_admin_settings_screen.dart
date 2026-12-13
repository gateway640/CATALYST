import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/super_admin_models.dart';
import 'super_admin_controller.dart';

class SuperAdminSettingsScreen extends ConsumerStatefulWidget {
  const SuperAdminSettingsScreen({super.key});

  @override
  ConsumerState<SuperAdminSettingsScreen> createState() =>
      _SuperAdminSettingsScreenState();
}

class _SuperAdminSettingsScreenState
    extends ConsumerState<SuperAdminSettingsScreen> {
  final _minVersionCtrl = TextEditingController();
  final _announcementCtrl = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _minVersionCtrl.dispose();
    _announcementCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(PlatformSettingsModel current) async {
    setState(() => _saving = true);
    try {
      await ref.read(superAdminRepositoryProvider).updatePlatformSettings(
            maintenanceEnabled: current.maintenanceEnabled,
            maintenanceMessage: current.maintenanceMessage,
            maintenanceEndsAt: current.maintenanceEndsAt,
            minAppVersion: _minVersionCtrl.text.trim().isEmpty
                ? '1.0.0'
                : _minVersionCtrl.text.trim(),
            platformAnnouncement: _announcementCtrl.text,
          );
      ref.invalidate(platformSettingsProvider);
      await ref.read(bootControllerProvider.notifier).refresh();
      if (mounted) {
        CatalystToast.show(
          context,
          'Platform configuration saved.',
          tone: CatalystToastTone.success,
        );
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, e.toString(), tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(platformSettingsProvider);
    final templatesAsync = ref.watch(_globalOmrTemplatesProvider);

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        settingsAsync.when(
          loading: () => const CatalystSkeletonLoader(height: 180),
          error: (e, _) => CatalystErrorState(message: e.toString()),
          data: (ps) {
            if (!_initialized) {
              _initialized = true;
              _minVersionCtrl.text = ps.minAppVersion;
              _announcementCtrl.text = ps.platformAnnouncement ?? '';
            }
            return CatalystCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'App version gate & announcements',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: CatalystSpacing.s16),
                  CatalystTextField(
                    label: 'Minimum supported app version (semver)',
                    controller: _minVersionCtrl,
                    hint: '1.0.0',
                    helperText:
                        'Clients below this version are blocked from accessing the platform.',
                  ),
                  const SizedBox(height: CatalystSpacing.s16),
                  CatalystTextField(
                    label: 'Platform announcement (shown on login)',
                    controller: _announcementCtrl,
                    maxLines: 3,
                    hint: 'Leave empty to hide announcement banner',
                  ),
                  const SizedBox(height: CatalystSpacing.s20),
                  CatalystButton(
                    label: 'Save configuration',
                    isLoading: _saving,
                    onPressed: () => _save(ps),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: CatalystSpacing.s24),
        CatalystCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Global Catalyst OMR Sheet Templates',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: CatalystSpacing.s8),
              Text(
                'Canonical printable layouts synchronized across Flutter PDF and Python OpenCV OMR evaluation.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: CatalystSpacing.s12),
              templatesAsync.when(
                loading: () => const CatalystSkeletonLoader(height: 80),
                error: (e, _) => Text('Error loading templates: $e'),
                data: (tpls) => Column(
                  children: tpls
                      .map((t) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(t['name']?.toString() ?? 'Template'),
                            subtitle: Text(
                              '${t['question_count']} Questions • ${t['option_count']} Options • ${t['pin_digits']}-digit PIN grid',
                            ),
                            trailing: const CatalystBadge(
                              label: 'GLOBAL',
                              tone: CatalystBadgeTone.accent,
                            ),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final _globalOmrTemplatesProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchGlobalOmrTemplates(),
);
