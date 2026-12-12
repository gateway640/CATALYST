import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/super_admin_models.dart';
import 'super_admin_controller.dart';

class SuperAdminMaintenanceScreen extends ConsumerStatefulWidget {
  const SuperAdminMaintenanceScreen({super.key});

  @override
  ConsumerState<SuperAdminMaintenanceScreen> createState() =>
      _SuperAdminMaintenanceScreenState();
}

class _SuperAdminMaintenanceScreenState
    extends ConsumerState<SuperAdminMaintenanceScreen> {
  final _messageCtrl = TextEditingController();
  bool _initialized = false;
  bool _globalEnabled = false;
  DateTime? _endsAt;
  bool _saving = false;

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickEndTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      initialDate: _endsAt?.toLocal() ?? now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _endsAt?.toLocal() ?? now.add(const Duration(hours: 1)),
      ),
    );
    if (time == null) return;
    setState(() {
      _endsAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _saveGlobal(PlatformSettingsModel current) async {
    setState(() => _saving = true);
    try {
      await ref.read(superAdminRepositoryProvider).updatePlatformSettings(
            maintenanceEnabled: _globalEnabled,
            maintenanceMessage: _messageCtrl.text.trim().isEmpty
                ? current.maintenanceMessage
                : _messageCtrl.text.trim(),
            maintenanceEndsAt: _endsAt,
            minAppVersion: current.minAppVersion,
            platformAnnouncement: current.platformAnnouncement,
          );
      ref.invalidate(platformSettingsProvider);
      await ref.read(bootControllerProvider.notifier).refresh();
      if (mounted) {
        CatalystToast.show(
          context,
          'Global maintenance settings saved.',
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
    final collegesAsync = ref.watch(collegesListProvider(false));

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        settingsAsync.when(
          loading: () => const CatalystSkeletonLoader(height: 200),
          error: (e, _) => CatalystErrorState(
            message: e.toString(),
            onRetry: () => ref.invalidate(platformSettingsProvider),
          ),
          data: (ps) {
            if (!_initialized) {
              _initialized = true;
              _globalEnabled = ps.maintenanceEnabled;
              _messageCtrl.text = ps.maintenanceMessage;
              _endsAt = ps.maintenanceEndsAt;
            }
            return CatalystCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Global maintenance mode',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: CatalystSpacing.s4),
                            Text(
                              'Enforced inside Postgres RLS. Blocks all College Admins, Faculty, and Students while Super Admin remains operational.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _globalEnabled,
                        onChanged: (v) => setState(() => _globalEnabled = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s16),
                  CatalystTextField(
                    label: 'User-facing maintenance message',
                    controller: _messageCtrl,
                    maxLines: 2,
                  ),
                  const SizedBox(height: CatalystSpacing.s12),
                  Row(
                    children: [
                      CatalystButton(
                        label: _endsAt == null
                            ? 'Set expected end time'
                            : 'Ends: ${_endsAt!.toLocal().toString().substring(0, 16)}',
                        variant: CatalystButtonVariant.secondary,
                        size: CatalystButtonSize.compact,
                        icon: LucideIcons.clock,
                        onPressed: _pickEndTime,
                      ),
                      if (_endsAt != null) ...[
                        const SizedBox(width: CatalystSpacing.s8),
                        CatalystButton(
                          label: 'Clear time',
                          variant: CatalystButtonVariant.ghost,
                          size: CatalystButtonSize.compact,
                          onPressed: () => setState(() => _endsAt = null),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s16),
                  CatalystButton(
                    label: 'Save global maintenance',
                    isLoading: _saving,
                    onPressed: () => _saveGlobal(ps),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: CatalystSpacing.s24),
        Text(
          'Per-college maintenance overrides',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: CatalystSpacing.s12),
        collegesAsync.when(
          loading: () => const CatalystSkeletonLoader(height: 160),
          error: (e, _) => CatalystErrorState(message: e.toString()),
          data: (colleges) => Column(
            children: [
              for (final col in colleges) ...[
                CatalystCard(
                  padding: const EdgeInsets.all(CatalystSpacing.s16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              col.name,
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            Text(
                              col.code,
                              style: catalystMonoStyle(context, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: col.settings?.maintenanceEnabled ?? false,
                        onChanged: (val) async {
                          final current = col.settings ??
                              CollegeSettingsModel(collegeId: col.id);
                          await ref
                              .read(superAdminRepositoryProvider)
                              .updateCollegeSettings(
                                current.copyWith(
                                  maintenanceEnabled: val,
                                  maintenanceMessage: val
                                      ? 'Institution portal maintenance in progress.'
                                      : current.maintenanceMessage,
                                ),
                              );
                          ref.invalidate(collegesListProvider(false));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: CatalystSpacing.s8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
