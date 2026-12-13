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
  final _collegeSearchCtrl = TextEditingController();
  bool _initialized = false;
  bool _globalEnabled = false;
  DateTime? _endsAt;
  bool _saving = false;
  String _collegeQuery = '';

  @override
  void dispose() {
    _messageCtrl.dispose();
    _collegeSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickEndTime() async {
    final picked = await showCleanDateTimePanel(
      context: context,
      initialDateTime: _endsAt,
      title: 'Maintenance End Time',
      subtitle: 'Displayed with countdown banner while maintenance is enabled',
    );
    if (picked != null && mounted) {
      setState(() => _endsAt = picked);
    }
  }

  Future<void> _confirmAndSaveGlobal(PlatformSettingsModel current) async {
    final msg = _messageCtrl.text.trim().isEmpty
        ? current.maintenanceMessage
        : _messageCtrl.text.trim();
    var confirmedCheck = false;

    final proceed = await showCleanStatefulSidePanel<bool>(
      context: context,
      title: _globalEnabled
          ? 'Confirm Global Maintenance Lockout'
          : 'Confirm Restoring Platform Access',
      subtitle: 'Global Postgres RLS enforcement',
      width: 440,
      builder: (panelCtx, _) {
        final c = panelCtx.clean;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _globalEnabled ? c.warningBg : c.successBg,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(
              color: _globalEnabled ? c.warningBorder : c.successBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _globalEnabled
                    ? 'ALL TENANTS WILL BE BLOCKED'
                    : 'PLATFORM WILL BE OPERATIONAL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: _globalEnabled ? c.warning : c.success,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                msg,
                style: TextStyle(fontSize: 13, color: c.textPrimary),
              ),
              if (_endsAt != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Expected end: ${_endsAt!.toLocal().toString().substring(0, 16)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: c.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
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
              _globalEnabled
                  ? 'I confirm enabling global maintenance across every campus (Super Admin stays active).'
                  : 'I confirm disabling global maintenance and restoring campus access.',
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
                label:
                    _globalEnabled ? 'Enable Global Lockout' : 'Apply Changes',
                variant: _globalEnabled
                    ? CleanButtonVariant.destructive
                    : CleanButtonVariant.primary,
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
            maintenanceEnabled: _globalEnabled,
            maintenanceMessage: msg,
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

  Future<void> _confirmCollegeSwitch(CollegeModel college, bool nextVal) async {
    final current =
        college.settings ?? CollegeSettingsModel(collegeId: college.id);
    final msgCtrl = TextEditingController(
      text: current.maintenanceMessage?.trim().isNotEmpty == true
          ? current.maintenanceMessage
          : 'Institution portal maintenance in progress.',
    );
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: nextVal
          ? 'Enable Maintenance Mode'
          : 'Restore Live Campus Portal',
      subtitle: '${college.name} (${college.code.toUpperCase()})',
      width: 440,
      builder: (panelCtx, _) => nextVal
          ? CatalystTextField(
              label: 'Maintenance notice for this college',
              controller: msgCtrl,
              minLines: 4,
              maxLines: 5,
            )
          : Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: panelCtx.clean.successBg,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: panelCtx.clean.successBorder),
              ),
              child: Text(
                'Disabling per-college maintenance restores portal access for all admins, faculty, and students at ${college.name}.',
                style: TextStyle(
                  fontSize: 13,
                  color: panelCtx.clean.textPrimary,
                ),
              ),
            ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              nextVal
                  ? 'Confirm isolating ${college.name} and blocking Admin, Faculty, and Student access.'
                  : 'Confirm bringing ${college.name} back online for all users.',
              style: TextStyle(
                fontSize: 12.5,
                color: panelCtx.clean.textPrimary,
              ),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: nextVal ? 'Enable Maintenance' : 'Bring Live',
                variant: nextVal
                    ? CleanButtonVariant.destructive
                    : CleanButtonVariant.primary,
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .updateCollegeSettings(
                                current.copyWith(
                                  maintenanceEnabled: nextVal,
                                  maintenanceMessage: nextVal
                                      ? msgCtrl.text.trim()
                                      : current.maintenanceMessage,
                                ),
                              );
                          ref.invalidate(collegesListProvider(false));
                          if (panelCtx.mounted) {
                            Navigator.of(panelCtx).pop();
                          }
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              nextVal
                                  ? '${college.name} placed in maintenance.'
                                  : '${college.name} restored live.',
                              tone: CatalystToastTone.success,
                            );
                          }
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, e.toString(),
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    msgCtrl.dispose();
  }

  String _cap(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final settingsAsync = ref.watch(platformSettingsProvider);
    final collegesAsync = ref.watch(collegesListProvider(false));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(platformSettingsProvider);
        ref.invalidate(collegesListProvider(false));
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
                _globalEnabled = ps.maintenanceEnabled;
                _messageCtrl.text = ps.maintenanceMessage;
                _endsAt = ps.maintenanceEndsAt;
              }
              return CleanCard(
                padding: const EdgeInsets.all(16),
                title: 'Global Maintenance Mode',
                subtitle:
                    'Blocks all College Admins, Faculty & Students via Postgres RLS while Super Admin stays active',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CleanStatusBadge(
                      label: _globalEnabled ? 'Blocked' : 'Operational',
                      tone: _globalEnabled
                          ? CleanStatusTone.warning
                          : CleanStatusTone.success,
                    ),
                    const SizedBox(width: 10),
                    CleanSwitch(
                      value: _globalEnabled,
                      onChanged: (v) => setState(() => _globalEnabled = v),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CatalystTextField(
                      label: 'User-facing maintenance message',
                      controller: _messageCtrl,
                      minLines: 4,
                      maxLines: 6,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            CleanButton(
                              label: _endsAt == null
                                  ? 'Set expected end time'
                                  : 'Ends: ${_endsAt!.toLocal().toString().substring(0, 16)}',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              icon: LucideIcons.clock,
                              onPressed: _pickEndTime,
                            ),
                            if (_endsAt != null)
                              CleanButton(
                                label: 'Clear time',
                                variant: CleanButtonVariant.ghost,
                                size: CleanButtonSize.compact,
                                onPressed: () => setState(() => _endsAt = null),
                              ),
                          ],
                        ),
                        CleanButton(
                          label: 'Save Global Maintenance',
                          size: CleanButtonSize.compact,
                          isLoading: _saving,
                          onPressed: () => _confirmAndSaveGlobal(ps),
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
            title: 'Per-College Maintenance Overrides',
            subtitle:
                'Isolate individual campuses without disrupting other tenants',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (ctx, constraints) {
                    final isCompact = constraints.maxWidth < 600;
                    final searchField = CleanSearchInput(
                      height: 36,
                      controller: _collegeSearchCtrl,
                      hint: 'Search colleges by name or code...',
                      onChanged: (v) => setState(
                          () => _collegeQuery = v.trim().toLowerCase()),
                    );
                    final refreshBtn = CleanButton(
                      label: 'Refresh',
                      icon: LucideIcons.refreshCw,
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      onPressed: () => ref.invalidate(collegesListProvider(false)),
                    );

                    if (isCompact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          searchField,
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: refreshBtn,
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        SizedBox(width: 280, child: searchField),
                        const Spacer(),
                        refreshBtn,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                collegesAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: ShadSkeleton(height: 180),
                  ),
                  error: (e, _) => CatalystErrorState(
                    message: e.toString(),
                    onRetry: () => ref.invalidate(collegesListProvider(false)),
                  ),
                  data: (colleges) {
                    final filtered = colleges.where((col) {
                      if (_collegeQuery.isEmpty) return true;
                      return col.name.toLowerCase().contains(_collegeQuery) ||
                          col.code.toLowerCase().contains(_collegeQuery);
                    }).toList();

                    return CatalystDataTable<CollegeModel>(
                      items: filtered,
                      embedded: true,
                      pageSize: 8,
                      emptyTitle: 'No colleges found',
                      emptyMessage:
                          'Try clearing the search query or create a college first.',
                      columns: [
                        CatalystColumn(
                          label: 'College',
                          sortValue: (col) => col.name,
                          cellBuilder: (_, col) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  col.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: c.surfaceMuted,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  col.code.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn(
                          label: 'Plan Status',
                          sortValue: (col) => col.settings?.status ?? 'active',
                          cellBuilder: (_, col) {
                            final st = col.settings?.status ?? 'active';
                            return CleanStatusBadge(
                              label: _cap(st),
                              tone: st == 'active'
                                  ? CleanStatusTone.success
                                  : CleanStatusTone.warning,
                            );
                          },
                        ),
                        CatalystColumn(
                          label: 'Maintenance',
                          sortValue: (col) =>
                              (col.settings?.maintenanceEnabled ?? false)
                                  ? 1
                                  : 0,
                          cellBuilder: (_, col) {
                            final on =
                                col.settings?.maintenanceEnabled ?? false;
                            return CleanStatusBadge(
                              label: on ? 'Maintenance On' : 'Live',
                              tone: on
                                  ? CleanStatusTone.warning
                                  : CleanStatusTone.success,
                            );
                          },
                        ),
                        CatalystColumn(
                          label: 'Portal Switch',
                          numeric: true,
                          cellBuilder: (_, col) => CleanSwitch(
                            value: col.settings?.maintenanceEnabled ?? false,
                            onChanged: (val) => _confirmCollegeSwitch(col, val),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, col) {
                        final on = col.settings?.maintenanceEnabled ?? false;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    col.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    col.code.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            CleanSwitch(
                              value: on,
                              onChanged: (val) =>
                                  _confirmCollegeSwitch(col, val),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
