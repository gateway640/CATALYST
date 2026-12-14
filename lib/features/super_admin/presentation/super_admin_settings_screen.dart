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
  // Institution profile controllers
  final _instNameCtrl = TextEditingController();
  final _shortCodeCtrl = TextEditingController();
  final _pinLenCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  bool _instInitialized = false;
  bool _savingInst = false;

  // Shared policy controllers
  final _announcementCtrl = TextEditingController();
  final _attThresholdCtrl = TextEditingController();
  final _editWindowCtrl = TextEditingController();
  bool _allowOverrides = false;
  bool _requireSaResultApproval = false;
  String _crossSchoolMode = 'either_or_super';
  bool _policyInitialized = false;
  bool _savingPolicies = false;

  @override
  void dispose() {
    _instNameCtrl.dispose();
    _shortCodeCtrl.dispose();
    _pinLenCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _websiteCtrl.dispose();
    _announcementCtrl.dispose();
    _attThresholdCtrl.dispose();
    _editWindowCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmAndSaveInstitution() async {
    var confirmed = false;
    final proceed = await showCleanStatefulSidePanel<bool>(
      context: context,
      title: 'Confirm College Profile Update',
      subtitle: 'Applies globally to login branding, PDFs & certificates',
      width: 440,
      builder: (ctx, _) => CleanCard(
        padding: const EdgeInsets.all(14),
        child: Text(
          '${_instNameCtrl.text.trim()} (${_shortCodeCtrl.text.trim().toUpperCase()}) • PIN Length: ${_pinLenCtrl.text.trim()}',
          style: TextStyle(fontSize: 13.5, color: ctx.clean.textPrimary),
        ),
      ),
      footerBuilder: (ctx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'Confirm updating official institution identity & PIN format.',
              style: TextStyle(fontSize: 12.5),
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
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Save',
                size: CleanButtonSize.compact,
                onPressed: confirmed ? () => Navigator.of(ctx).pop(true) : null,
              ),
            ],
          ),
        ],
      ),
    );
    if (proceed != true) return;
    setState(() => _savingInst = true);
    try {
      await ref.read(superAdminRepositoryProvider).updateInstitution(
            name: _instNameCtrl.text,
            shortCode: _shortCodeCtrl.text,
            pinLength: int.tryParse(_pinLenCtrl.text.trim()) ?? 10,
            contactEmail: _emailCtrl.text,
            contactPhone: _phoneCtrl.text,
            address: _addressCtrl.text,
            website: _websiteCtrl.text,
          );
      ref.invalidate(institutionProvider);
      await ref.read(bootControllerProvider.notifier).refresh();
      if (mounted) {
        CatalystToast.show(context, 'Institution profile saved.',
            tone: CatalystToastTone.success);
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, e.toString(),
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _savingInst = false);
    }
  }

  Future<void> _confirmAndSavePolicies(InstitutionSettingsModel current) async {
    final preview = _announcementCtrl.text.trim();
    var confirmedCheck = false;

    final proceed = await showCleanStatefulSidePanel<bool>(
      context: context,
      title: 'Confirm College Governance Policies',
      subtitle: 'Applies across all schools & sign-in portals',
      width: 460,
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
                'POLICY SUMMARY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '• Attendance threshold: ${_attThresholdCtrl.text}% (edit window ${_editWindowCtrl.text}h)\n'
                '• School overrides allowed: ${_allowOverrides ? 'Yes' : 'No'}\n'
                '• Chairperson result sign-off required: ${_requireSaResultApproval ? 'Yes' : 'No'}\n'
                '• Cross-school approval: $_crossSchoolMode\n'
                '• Login banner: ${preview.isEmpty ? 'Hidden' : preview}',
                style: TextStyle(fontSize: 13, color: c.textPrimary),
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
              'Confirm publishing these college-wide governance rules.',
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
    setState(() => _savingPolicies = true);
    try {
      await ref.read(superAdminRepositoryProvider).updateInstitutionSettings(
            maintenanceEnabled: current.maintenanceEnabled,
            maintenanceMessage: current.maintenanceMessage,
            maintenanceEndsAt: current.maintenanceEndsAt,
            platformAnnouncement: preview,
            attendanceThresholdPct:
                double.tryParse(_attThresholdCtrl.text.trim()) ??
                    current.attendanceThresholdPct,
            attendanceEditWindowHours:
                int.tryParse(_editWindowCtrl.text.trim()) ??
                    current.attendanceEditWindowHours,
            allowSchoolPolicyOverrides: _allowOverrides,
            requireSuperAdminResultApproval: _requireSaResultApproval,
            crossSchoolApprovalMode: _crossSchoolMode,
          );
      ref.invalidate(institutionSettingsProvider);
      await ref.read(bootControllerProvider.notifier).refresh();
      if (mounted) {
        CatalystToast.show(
          context,
          'College governance policies saved.',
          tone: CatalystToastTone.success,
        );
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, e.toString(), tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _savingPolicies = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final instAsync = ref.watch(institutionProvider);
    final settingsAsync = ref.watch(institutionSettingsProvider);
    final templatesAsync = ref.watch(_globalOmrTemplatesProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(institutionProvider);
        ref.invalidate(institutionSettingsProvider);
        ref.invalidate(_globalOmrTemplatesProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          instAsync.when(
            loading: () => const ShadSkeleton(height: 180),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(institutionProvider),
            ),
            data: (inst) {
              if (!_instInitialized) {
                _instInitialized = true;
                _instNameCtrl.text = inst.name;
                _shortCodeCtrl.text = inst.shortCode;
                _pinLenCtrl.text = inst.pinLength.toString();
                _emailCtrl.text = inst.contactEmail ?? '';
                _phoneCtrl.text = inst.contactPhone ?? '';
                _addressCtrl.text = inst.address ?? '';
                _websiteCtrl.text = inst.website ?? '';
              }
              return CleanCard(
                padding: const EdgeInsets.all(16),
                title: 'Fixed Institution Identity & Branding',
                subtitle:
                    'Shown across the sign-in screen, student report cards, receipts & certificates',
                trailing: CleanStatusBadge(
                  label: inst.shortCode,
                  tone: CleanStatusTone.blue,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (_, box) {
                        final stacked = box.maxWidth < 640;
                        final nameField = CatalystTextField(
                          label: 'College / University Name',
                          controller: _instNameCtrl,
                        );
                        final codeField = CatalystTextField(
                          label: 'Short Code',
                          controller: _shortCodeCtrl,
                        );
                        final pinField = CatalystTextField(
                          label: 'PIN Length',
                          controller: _pinLenCtrl,
                          keyboardType: TextInputType.number,
                        );
                        if (stacked) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              nameField,
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(child: codeField),
                                  const SizedBox(width: 10),
                                  Expanded(child: pinField),
                                ],
                              ),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(flex: 3, child: nameField),
                            const SizedBox(width: 10),
                            Expanded(child: codeField),
                            const SizedBox(width: 10),
                            SizedBox(width: 120, child: pinField),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    LayoutBuilder(
                      builder: (_, box) {
                        final stacked = box.maxWidth < 640;
                        final emailField = CatalystTextField(
                          label: 'Contact Email',
                          controller: _emailCtrl,
                        );
                        final phoneField = CatalystTextField(
                          label: 'Contact Phone',
                          controller: _phoneCtrl,
                        );
                        final websiteField = CatalystTextField(
                          label: 'Website',
                          controller: _websiteCtrl,
                        );
                        if (stacked) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              emailField,
                              const SizedBox(height: 10),
                              phoneField,
                              const SizedBox(height: 10),
                              websiteField,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: emailField),
                            const SizedBox(width: 10),
                            Expanded(child: phoneField),
                            const SizedBox(width: 10),
                            Expanded(child: websiteField),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    CatalystTextField(
                      label: 'Campus Address',
                      controller: _addressCtrl,
                      minLines: 2,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerRight,
                      child: CleanButton(
                        label: 'Save Institution Profile',
                        size: CleanButtonSize.compact,
                        isLoading: _savingInst,
                        onPressed: _confirmAndSaveInstitution,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          settingsAsync.when(
            loading: () => const ShadSkeleton(height: 220),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(institutionSettingsProvider),
            ),
            data: (ins) {
              if (!_policyInitialized) {
                _policyInitialized = true;
                _announcementCtrl.text = ins.platformAnnouncement ?? '';
                _attThresholdCtrl.text = ins.attendanceThresholdPct.toString();
                _editWindowCtrl.text = ins.attendanceEditWindowHours.toString();
                _allowOverrides = ins.allowSchoolPolicyOverrides;
                _requireSaResultApproval = ins.requireSuperAdminResultApproval;
                _crossSchoolMode = ins.crossSchoolApprovalMode;
              }
              return CleanCard(
                padding: const EdgeInsets.all(16),
                title: 'Shared College Policies & Approvals',
                subtitle:
                    'Defaults used by every school unless per-school overrides are enabled',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (_, box) {
                        final stacked = box.maxWidth < 680;
                        final thresholdField = CatalystTextField(
                          label: 'Default Attendance Threshold (%)',
                          controller: _attThresholdCtrl,
                          keyboardType: TextInputType.number,
                        );
                        final windowField = CatalystTextField(
                          label: 'Attendance Edit Window (Hours)',
                          controller: _editWindowCtrl,
                          keyboardType: TextInputType.number,
                        );
                        final modeField = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cross-School Approval Rule',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: c.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            CleanDropdown<String>(
                              value: _crossSchoolMode,
                              minMenuWidth: 230,
                              expandTrigger: true,
                              options: const [
                                CleanDropdownOption(
                                  value: 'either_or_super',
                                  label: 'Both School Admins OR Principal',
                                ),
                                CleanDropdownOption(
                                  value: 'both_school_admins',
                                  label: 'Both School Admins Required',
                                ),
                                CleanDropdownOption(
                                  value: 'super_admin_only',
                                  label: 'Principal / Super Admin Only',
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _crossSchoolMode = v),
                            ),
                          ],
                        );
                        if (stacked) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              thresholdField,
                              const SizedBox(height: 10),
                              windowField,
                              const SizedBox(height: 10),
                              modeField,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: thresholdField),
                            const SizedBox(width: 10),
                            Expanded(child: windowField),
                            const SizedBox(width: 10),
                            Expanded(child: modeField),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Allow Schools to override college-wide academic years, holidays & grading schemes',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                        CleanSwitch(
                          value: _allowOverrides,
                          onChanged: (v) =>
                              setState(() => _allowOverrides = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Require Super Admin final approval before publishing any school exam result',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                        CleanSwitch(
                          value: _requireSaResultApproval,
                          onChanged: (v) =>
                              setState(() => _requireSaResultApproval = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    CatalystTextField(
                      label: 'Login screen announcement banner',
                      controller: _announcementCtrl,
                      minLines: 3,
                      maxLines: 5,
                      hint:
                          'Enter a college-wide notice shown on login portals, or leave empty to hide...',
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (_announcementCtrl.text.trim().isNotEmpty)
                          CleanButton(
                            label: 'Clear notice',
                            variant: CleanButtonVariant.ghost,
                            size: CleanButtonSize.compact,
                            icon: LucideIcons.x,
                            onPressed: () =>
                                setState(() => _announcementCtrl.clear()),
                          )
                        else
                          const SizedBox.shrink(),
                        CleanButton(
                          label: 'Save Governance Policies',
                          size: CleanButtonSize.compact,
                          isLoading: _savingPolicies,
                          onPressed: () => _confirmAndSavePolicies(ins),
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
            title: 'College-Wide OMR Sheet Templates',
            subtitle:
                'Canonical printable layouts shared across all schools (OpenCV & PDF)',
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
                emptyTitle: 'No OMR templates',
                emptyMessage: 'OMR templates will appear here once configured.',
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
                    cellBuilder: (_, t) => CleanStatusBadge(
                      label: t['school_id'] == null ? 'College Default' : 'School',
                      tone: t['school_id'] == null
                          ? CleanStatusTone.blue
                          : CleanStatusTone.neutral,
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
                    CleanStatusBadge(
                      label: t['school_id'] == null ? 'College Default' : 'School',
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
