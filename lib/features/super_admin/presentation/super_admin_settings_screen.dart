import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
  final _announcementCtrl = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _announcementCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmAndSave(PlatformSettingsModel current) async {
    final preview = _announcementCtrl.text.trim();
    var confirmedCheck = false;

    final proceed = await showCleanStatefulSidePanel<bool>(
      context: context,
      title: 'Confirm Settings Update',
      subtitle: 'Login announcement & platform broadcast configuration',
      width: 440,
      builder: (panelCtx, _) {
        final c = panelCtx.clean;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.canvasBackground,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(color: c.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ANNOUNCEMENT PREVIEW',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                preview.isEmpty
                    ? 'Hidden — banner will be cleared on all login screens.'
                    : preview,
                style: TextStyle(
                  fontSize: 13.5,
                  color: preview.isEmpty ? c.textMuted : c.textPrimary,
                ),
              ),
            ],
          ),
        );
      },
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmedCheck,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm publishing this configuration across all login portals.',
              style: TextStyle(
                fontSize: 12.5,
                color: panelCtx.clean.textPrimary,
              ),
            ),
            onChanged: (v) => setPanel(() => confirmedCheck = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed: () => Navigator.of(panelCtx).pop(false),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Save',
                size: CleanButtonSize.compact,
                onPressed: confirmedCheck
                    ? () => Navigator.of(panelCtx).pop(true)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );

    if (proceed != true) return;
    setState(() => _saving = true);
    try {
      await ref.read(superAdminRepositoryProvider).updatePlatformSettings(
            maintenanceEnabled: current.maintenanceEnabled,
            maintenanceMessage: current.maintenanceMessage,
            maintenanceEndsAt: current.maintenanceEndsAt,
            minAppVersion: current.minAppVersion,
            platformAnnouncement: preview,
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
    final c = context.clean;
    final settingsAsync = ref.watch(platformSettingsProvider);
    final templatesAsync = ref.watch(_globalOmrTemplatesProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(platformSettingsProvider);
        ref.invalidate(_globalOmrTemplatesProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          settingsAsync.when(
            loading: () => const ShadSkeleton(height: 200),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(platformSettingsProvider),
            ),
            data: (ps) {
              if (!_initialized) {
                _initialized = true;
                _announcementCtrl.text = ps.platformAnnouncement ?? '';
              }
              return CleanCard(
                padding: const EdgeInsets.all(16),
                title: 'Platform Login Announcement',
                subtitle:
                    'Global banner shown across Admin, Faculty, and Student sign-in portals',
                trailing: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _announcementCtrl,
                  builder: (_, val, _) {
                    final active = val.text.trim().isNotEmpty;
                    return CleanStatusBadge(
                      label: active ? 'Active' : 'Hidden',
                      tone: active
                          ? CleanStatusTone.success
                          : CleanStatusTone.neutral,
                    );
                  },
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CatalystTextField(
                      label: 'Platform announcement message',
                      controller: _announcementCtrl,
                      minLines: 4,
                      maxLines: 6,
                      hint:
                          'Enter a campus-wide notice shown on login portals, or leave empty to hide...',
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _announcementCtrl,
                          builder: (_, val, _) {
                            if (val.text.trim().isEmpty) {
                              return Text(
                                'Displayed on login cards when non-empty',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.textMuted,
                                ),
                              );
                            }
                            return CleanButton(
                              label: 'Clear notice',
                              variant: CleanButtonVariant.ghost,
                              size: CleanButtonSize.compact,
                              icon: LucideIcons.x,
                              onPressed: () => _announcementCtrl.clear(),
                            );
                          },
                        ),
                        CleanButton(
                          label: 'Save Platform Settings',
                          size: CleanButtonSize.compact,
                          isLoading: _saving,
                          onPressed: () => _confirmAndSave(ps),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Global Catalyst OMR Sheet Templates',
            subtitle:
                'Canonical printable layouts synchronized across Flutter PDF & OpenCV evaluation',
            trailing: CleanButton(
              label: 'Refresh',
              icon: LucideIcons.refreshCw,
              variant: CleanButtonVariant.outline,
              size: CleanButtonSize.compact,
              onPressed: () => ref.invalidate(_globalOmrTemplatesProvider),
            ),
            child: templatesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: ShadSkeleton(height: 160),
              ),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(_globalOmrTemplatesProvider),
              ),
              data: (tpls) => CatalystDataTable<Map<String, dynamic>>(
                items: tpls,
                embedded: true,
                pageSize: 8,
                emptyTitle: 'No global OMR templates',
                emptyMessage: 'Global templates will appear here once seeded.',
                columns: [
                  CatalystColumn(
                    label: 'Template',
                    sortValue: (t) => (t['name'] ?? '').toString(),
                    cellBuilder: (_, t) => Text(
                      t['name']?.toString() ?? 'Template',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Questions',
                    sortValue: (t) => (t['question_count'] as num?)?.toInt() ?? 0,
                    cellBuilder: (_, t) => Text(
                      '${t['question_count']} Questions',
                      style: TextStyle(
                        fontSize: 13,
                        color: c.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Options',
                    sortValue: (t) => (t['option_count'] as num?)?.toInt() ?? 0,
                    cellBuilder: (_, t) => Text(
                      '${t['option_count']} Options',
                      style: TextStyle(
                        fontSize: 13,
                        color: c.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'PIN Grid',
                    sortValue: (t) => (t['pin_digits'] as num?)?.toInt() ?? 0,
                    cellBuilder: (_, t) => Text(
                      '${t['pin_digits']}-digit PIN',
                      style: TextStyle(
                        fontSize: 13,
                        color: c.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Scope',
                    numeric: true,
                    cellBuilder: (_, _) => const CleanStatusBadge(
                      label: 'Global',
                      tone: CleanStatusTone.blue,
                    ),
                  ),
                ],
                mobileCardBuilder: (_, t) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t['name']?.toString() ?? 'Template',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${t['question_count']}Q • ${t['option_count']} options • ${t['pin_digits']}-digit PIN',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const CleanStatusBadge(
                      label: 'Global',
                      tone: CleanStatusTone.blue,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final _globalOmrTemplatesProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchGlobalOmrTemplates(),
);
