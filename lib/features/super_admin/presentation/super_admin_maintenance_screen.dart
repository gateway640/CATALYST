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
  final _schoolSearchCtrl = TextEditingController();
  bool _initialized = false;
  bool _globalEnabled = false;
  DateTime? _endsAt;
  bool _saving = false;
  String _schoolQuery = '';

  @override
  void dispose() {
    _messageCtrl.dispose();
    _schoolSearchCtrl.dispose();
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

  Future<void> _confirmAndSaveGlobal(InstitutionSettingsModel current) async {
    final msg = _messageCtrl.text.trim().isEmpty
        ? current.maintenanceMessage
        : _messageCtrl.text.trim();
    var confirmedCheck = false;

    final proceed = await showCleanStatefulSidePanel<bool>(
      context: context,
      title: _globalEnabled
          ? 'Confirm Whole-College Maintenance'
          : 'Confirm Restoring College Access',
      subtitle: 'Institution-wide Postgres RLS enforcement',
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
                    ? 'ALL SCHOOLS WILL BE BLOCKED'
                    : 'INSTITUTION PORTAL WILL BE OPERATIONAL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: _globalEnabled ? c.warning : c.success,
                ),
              ),
              const SizedBox(height: 6),
              Text(msg, style: TextStyle(fontSize: 13, color: c.textPrimary)),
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
                  ? 'Confirm blocking all School Admins, Faculty & Students (Chairperson remains active).'
                  : 'Confirm disabling whole-college maintenance and restoring access.',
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
                    _globalEnabled ? 'Enable Whole-College Lockout' : 'Apply Changes',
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
      await ref.read(superAdminRepositoryProvider).setMaintenance(
            scope: 'college',
            enabled: _globalEnabled,
            message: msg,
            endsAt: _endsAt,
          );
      ref.invalidate(institutionSettingsProvider);
      await ref.read(bootControllerProvider.notifier).refresh();
      if (mounted) {
        CatalystToast.show(
          context,
          'Whole-college maintenance updated.',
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

  Future<void> _confirmSchoolSwitch(SchoolModel school, bool nextVal) async {
    final msgCtrl = TextEditingController(
      text: school.maintenanceMessage?.trim().isNotEmpty == true
          ? school.maintenanceMessage
          : 'This school portal is temporarily under scheduled maintenance.',
    );
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: nextVal ? 'Enable School Maintenance' : 'Restore Live School Portal',
      subtitle: '${school.name} (${school.code.toUpperCase()})',
      width: 440,
      builder: (panelCtx, _) => nextVal
          ? CatalystTextField(
              label: 'Maintenance notice for ${school.name}',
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
                'Disabling school maintenance restores portal access for all School Admins, Faculty, and Students of ${school.name}.',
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
                  ? 'Confirm isolating ${school.name} without affecting other schools.'
                  : 'Confirm bringing ${school.name} back online.',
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
                              .setMaintenance(
                                scope: 'school',
                                schoolId: school.id,
                                enabled: nextVal,
                                message: nextVal
                                    ? msgCtrl.text.trim()
                                    : school.maintenanceMessage,
                              );
                          ref.invalidate(schoolsListProvider(false));
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              nextVal
                                  ? '${school.name} placed in maintenance.'
                                  : '${school.name} restored live.',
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

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final settingsAsync = ref.watch(institutionSettingsProvider);
    final schoolsAsync = ref.watch(schoolsListProvider(false));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(institutionSettingsProvider);
        ref.invalidate(schoolsListProvider(false));
      },
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          settingsAsync.when(
            loading: () => const ShadSkeleton(height: 200),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(institutionSettingsProvider),
            ),
            data: (ins) {
              if (!_initialized) {
                _initialized = true;
                _globalEnabled = ins.maintenanceEnabled;
                _messageCtrl.text = ins.maintenanceMessage;
                _endsAt = ins.maintenanceEndsAt;
              }
              return CleanCard(
                padding: const EdgeInsets.all(16),
                title: 'Whole-College Maintenance Mode',
                subtitle:
                    'Blocks all School Admins, Faculty & Students via Postgres RLS while Chairperson stays active',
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
                          label: 'Save Whole-College Maintenance',
                          size: CleanButtonSize.compact,
                          isLoading: _saving,
                          onPressed: () => _confirmAndSaveGlobal(ins),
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
            title: 'Per-School Maintenance Controls',
            subtitle:
                'Place a single school into maintenance without disrupting other schools in the college',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (ctx, constraints) {
                    final isCompact = constraints.maxWidth < 600;
                    final searchField = CleanSearchInput(
                      height: 36,
                      controller: _schoolSearchCtrl,
                      hint: 'Search schools by name or code...',
                      onChanged: (v) =>
                          setState(() => _schoolQuery = v.trim().toLowerCase()),
                    );
                    final refreshBtn = CleanButton(
                      label: 'Refresh',
                      icon: LucideIcons.refreshCw,
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      onPressed: () => ref.invalidate(schoolsListProvider(false)),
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
                schoolsAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: ShadSkeleton(height: 180),
                  ),
                  error: (e, _) => CatalystErrorState(
                    message: e.toString(),
                    onRetry: () => ref.invalidate(schoolsListProvider(false)),
                  ),
                  data: (schools) {
                    final filtered = schools.where((sch) {
                      if (_schoolQuery.isEmpty) return true;
                      return sch.name.toLowerCase().contains(_schoolQuery) ||
                          sch.code.toLowerCase().contains(_schoolQuery);
                    }).toList();

                    return CatalystDataTable<SchoolModel>(
                      items: filtered,
                      embedded: true,
                      pageSize: 8,
                      emptyTitle: 'No schools found',
                      emptyMessage:
                          'Try clearing the search query or create a school first.',
                      columns: [
                        CatalystColumn(
                          label: 'School',
                          sortValue: (sch) => sch.name,
                          cellBuilder: (_, sch) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  sch.name,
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
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: c.surfaceMuted,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  sch.code.toUpperCase(),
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
                          label: 'School Status',
                          sortValue: (sch) => sch.status,
                          cellBuilder: (_, sch) => CleanStatusBadge(
                            label: sch.status == 'active'
                                ? 'Active'
                                : 'Suspended',
                            tone: sch.status == 'active'
                                ? CleanStatusTone.success
                                : CleanStatusTone.danger,
                          ),
                        ),
                        CatalystColumn(
                          label: 'Maintenance',
                          sortValue: (sch) => sch.maintenanceEnabled ? 1 : 0,
                          cellBuilder: (_, sch) => CleanStatusBadge(
                            label: sch.maintenanceEnabled
                                ? 'Maintenance On'
                                : 'Live',
                            tone: sch.maintenanceEnabled
                                ? CleanStatusTone.warning
                                : CleanStatusTone.success,
                          ),
                        ),
                        CatalystColumn(
                          label: 'Portal Switch',
                          numeric: true,
                          cellBuilder: (_, sch) => CleanSwitch(
                            value: sch.maintenanceEnabled,
                            onChanged: (val) => _confirmSchoolSwitch(sch, val),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, sch) => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sch.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  sch.code.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CleanSwitch(
                            value: sch.maintenanceEnabled,
                            onChanged: (val) => _confirmSchoolSwitch(sch, val),
                          ),
                        ],
                      ),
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
