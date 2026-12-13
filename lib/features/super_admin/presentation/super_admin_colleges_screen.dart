import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../domain/super_admin_models.dart';
import 'super_admin_controller.dart';

class SuperAdminCollegesScreen extends ConsumerStatefulWidget {
  const SuperAdminCollegesScreen({super.key});

  @override
  ConsumerState<SuperAdminCollegesScreen> createState() =>
      _SuperAdminCollegesScreenState();
}

class _SuperAdminCollegesScreenState
    extends ConsumerState<SuperAdminCollegesScreen> {
  final _searchCtrl = TextEditingController();
  bool _showDeleted = false;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(collegesListProvider(_showDeleted));
    ref.invalidate(platformMetricsProvider);
    ref.invalidate(platformAnalyticsProvider);
  }

  Future<void> _openCreateCollegePanel() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final adminNameCtrl = TextEditingController();
    final adminEmailCtrl = TextEditingController();
    final adminPassCtrl = TextEditingController();
    var saving = false;
    var confirmed = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create College & Primary Admin',
      subtitle: 'Provision a new isolated tenant campus and initial admin login',
      width: 480,
      builder: (ctx, setPanel) => Form(
        key: formKey,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CatalystTextField(
                label: 'College name',
                controller: nameCtrl,
                hint: 'Godavari Global University',
                validator: (v) =>
                    (v == null || v.trim().length < 2) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              CatalystTextField(
                label: 'College code (lowercase alphanumeric)',
                controller: codeCtrl,
                hint: 'ggu',
                validator: (v) =>
                    !RegExp(r'^[a-z0-9]{2,16}$').hasMatch((v ?? '').trim())
                        ? 'Use 2–16 lowercase letters or digits'
                        : null,
              ),
              const SizedBox(height: 12),
              CatalystTextField(
                label: 'Contact email (optional)',
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 18),
              const ShadDivider(),
              const SizedBox(height: 14),
              Text(
                'Primary College Admin',
                style: Theme.of(ctx).textTheme.titleSmall,
              ),
              const SizedBox(height: 12),
              CatalystTextField(
                label: 'Admin full name',
                controller: adminNameCtrl,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              CatalystTextField(
                label: 'Admin email',
                controller: adminEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Valid email required'
                    : null,
              ),
              const SizedBox(height: 12),
              CatalystTextField(
                label: 'Temporary password (min 8 chars)',
                controller: adminPassCtrl,
                obscureText: true,
                validator: (v) =>
                    (v == null || v.length < 8) ? 'Min 8 characters' : null,
              ),
            ],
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
              'Confirm college code (immutable once created) and primary admin credentials.',
              style: TextStyle(fontSize: 12.5, color: panelCtx.clean.textPrimary),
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
                onPressed: saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Create',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        if (!(formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .createCollegeWithAdmin(
                                name: nameCtrl.text,
                                code: codeCtrl.text,
                                contactEmail: emailCtrl.text,
                                adminName: adminNameCtrl.text,
                                adminEmail: adminEmailCtrl.text,
                                adminTempPassword: adminPassCtrl.text,
                              );
                          if (panelCtx.mounted) {
                            Navigator.of(panelCtx).pop();
                          }
                          _refresh();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'College and admin created.',
                              tone: CatalystToastTone.success,
                            );
                          }
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              e.toString(),
                              tone: CatalystToastTone.danger,
                            );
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

    nameCtrl.dispose();
    codeCtrl.dispose();
    emailCtrl.dispose();
    adminNameCtrl.dispose();
    adminEmailCtrl.dispose();
    adminPassCtrl.dispose();
  }

  Future<void> _openFlagsAndQuotasPanel(CollegeModel college) async {
    final current =
        college.settings ?? CollegeSettingsModel(collegeId: college.id);
    var status = current.status;
    var plan = current.plan;
    var omr = current.omrEnabled;
    var ai = current.aiEnabled;
    var quizzes = current.quizzesEnabled;
    var fees = current.feesEnabled;
    var certs = current.certificatesEnabled;
    final maxStudentsCtrl =
        TextEditingController(text: '${current.maxStudents}');
    final maxFacultyCtrl =
        TextEditingController(text: '${current.maxFaculty}');
    final storageCtrl =
        TextEditingController(text: '${current.storageQuotaMb}');
    var saving = false;
    var confirmed = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Limits & Feature Flags',
      subtitle: '${college.name} (${college.code.toUpperCase()})',
      width: 460,
      builder: (ctx, setPanel) {
        final c = ctx.clean;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CleanDropdown<String>(
                label: 'Tenant status',
                height: 40,
                expandTrigger: true,
                value: status,
                options: const [
                  CleanDropdownOption(value: 'active', label: 'Active'),
                  CleanDropdownOption(value: 'suspended', label: 'Suspended'),
                  CleanDropdownOption(value: 'expired', label: 'Expired'),
                ],
                onChanged: (v) => setPanel(() => status = v),
              ),
              const SizedBox(height: 12),
              CleanDropdown<String>(
                label: 'Subscription plan',
                height: 40,
                expandTrigger: true,
                value: plan,
                options: const [
                  CleanDropdownOption(value: 'trial', label: 'Trial'),
                  CleanDropdownOption(value: 'starter', label: 'Starter'),
                  CleanDropdownOption(value: 'growth', label: 'Growth'),
                  CleanDropdownOption(value: 'enterprise', label: 'Enterprise'),
                ],
                onChanged: (v) => setPanel(() => plan = v),
              ),
              const SizedBox(height: 18),
              Text(
                'ENABLED MODULES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              _FlagToggleRow(
                label: 'OMR scanning module',
                subtitle: 'Printable bubble sheets & OpenCV grading',
                value: omr,
                onChanged: (v) => setPanel(() => omr = v),
              ),
              Divider(height: 1, color: c.borderSubtle),
              _FlagToggleRow(
                label: 'AI exam preparation',
                subtitle: 'Student syllabus tutoring & mock tests',
                value: ai,
                onChanged: (v) => setPanel(() => ai = v),
              ),
              Divider(height: 1, color: c.borderSubtle),
              _FlagToggleRow(
                label: 'Quizzes module',
                subtitle: 'Timed online quizzes & auto-grading',
                value: quizzes,
                onChanged: (v) => setPanel(() => quizzes = v),
              ),
              Divider(height: 1, color: c.borderSubtle),
              _FlagToggleRow(
                label: 'Fees module',
                subtitle: 'Fee structures, receipts & dues tracking',
                value: fees,
                onChanged: (v) => setPanel(() => fees = v),
              ),
              Divider(height: 1, color: c.borderSubtle),
              _FlagToggleRow(
                label: 'Certificates module',
                subtitle: 'QR-verified downloadable certificates',
                value: certs,
                onChanged: (v) => setPanel(() => certs = v),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: CatalystTextField(
                      label: 'Max students',
                      controller: maxStudentsCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CatalystTextField(
                      label: 'Max faculty',
                      controller: maxFacultyCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CatalystTextField(
                label: 'Storage quota (MB)',
                controller: storageCtrl,
                keyboardType: TextInputType.number,
              ),
            ],
          );
      },
      footerBuilder: (panelCtx, setPanel) {
        final c = panelCtx.clean;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              value: confirmed,
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                'Confirm applying status, plan, feature flags, and seat quotas.',
                style: TextStyle(fontSize: 12.5, color: c.textPrimary),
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
                  label: 'Confirm & Save',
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
                                    status: status,
                                    plan: plan,
                                    omrEnabled: omr,
                                    aiEnabled: ai,
                                    quizzesEnabled: quizzes,
                                    feesEnabled: fees,
                                    certificatesEnabled: certs,
                                    maxStudents:
                                        int.tryParse(maxStudentsCtrl.text) ??
                                            500,
                                    maxFaculty:
                                        int.tryParse(maxFacultyCtrl.text) ??
                                            50,
                                    storageQuotaMb:
                                        int.tryParse(storageCtrl.text) ??
                                            2048,
                                  ),
                                );
                            if (panelCtx.mounted) {
                              Navigator.of(panelCtx).pop();
                            }
                            _refresh();
                            if (mounted) {
                              CatalystToast.show(
                                context,
                                'Limits & feature flags updated.',
                                tone: CatalystToastTone.success,
                              );
                            }
                          } catch (e) {
                            setPanel(() => saving = false);
                            if (mounted) {
                              CatalystToast.show(
                                context,
                                e.toString(),
                                tone: CatalystToastTone.danger,
                              );
                            }
                          }
                        }
                      : null,
                ),
              ],
            ),
          ],
        );
      },
    );
    maxStudentsCtrl.dispose();
    maxFacultyCtrl.dispose();
    storageCtrl.dispose();
  }

  Future<void> _openImpersonatePanel(CollegeModel college) async {
    final reasonCtrl = TextEditingController(text: 'Platform support review');
    var starting = false;
    var confirmed = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Support View (Read-Only)',
      subtitle: '${college.name} (${college.code.toUpperCase()})',
      width: 440,
      builder: (ctx, setPanel) {
        final c = ctx.clean;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.warningBg,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: c.warningBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(LucideIcons.eye, size: 16, color: c.warning),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'You will enter the College Admin portal in read-only mode. Every impersonation session is recorded in the audit log.',
                        style: TextStyle(fontSize: 12.5, color: c.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              CatalystTextField(
                label: 'Support reason (logged in audit_logs)',
                controller: reasonCtrl,
                minLines: 2,
                maxLines: 3,
              ),
            ],
          );
      },
      footerBuilder: (panelCtx, setPanel) {
        final c = panelCtx.clean;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              value: confirmed,
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                'Confirm entering logged read-only support view for ${college.name}.',
                style: TextStyle(fontSize: 12.5, color: c.textPrimary),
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
                      starting ? null : () => Navigator.of(panelCtx).pop(),
                ),
                const SizedBox(width: 8),
                CleanButton(
                  label: 'Enter Support View',
                  icon: LucideIcons.eye,
                  size: CleanButtonSize.compact,
                  isLoading: starting,
                  onPressed: confirmed
                      ? () async {
                          setPanel(() => starting = true);
                          try {
                            await ref
                                .read(impersonationProvider.notifier)
                                .start(
                                  college.id,
                                  reason: reasonCtrl.text.trim().isEmpty
                                      ? 'Support review'
                                      : reasonCtrl.text.trim(),
                                );
                            if (panelCtx.mounted) {
                              Navigator.of(panelCtx).pop();
                            }
                            if (mounted) context.go('/college-admin');
                          } catch (e) {
                            setPanel(() => starting = false);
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
        );
      },
    );
    reasonCtrl.dispose();
  }

  Future<void> _openEditCollegePanel(CollegeModel col) async {
    final nameCtrl = TextEditingController(text: col.name);
    final emailCtrl = TextEditingController(text: col.contactEmail ?? '');
    final phoneCtrl = TextEditingController(text: col.contactPhone ?? '');
    final addressCtrl = TextEditingController(text: col.address ?? '');
    final pinLenCtrl = TextEditingController(text: '${col.pinLength}');
    final threshCtrl =
        TextEditingController(text: '${col.attendanceThresholdPct}');
    final subDaysCtrl = TextEditingController(text: '365');
    final confirmCodeCtrl = TextEditingController();
    final confirmDeleteWordCtrl = TextEditingController();
    var saving = false;
    var saveConfirmed = false;
    var deleting = false;
    var dangerUnlocked = false;
    var acknowledgeChecked = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Edit College — ${col.code.toUpperCase()}',
      subtitle: col.name,
      width: 480,
      builder: (ctx, setPanel) {
        final c = ctx.clean;
          final codeMatches =
              confirmCodeCtrl.text.trim().toLowerCase() == col.code.toLowerCase();
          final deleteWordMatches =
              confirmDeleteWordCtrl.text.trim() == 'DELETE';
          final canArchive = col.deletedAt == null &&
              dangerUnlocked &&
              acknowledgeChecked &&
              codeMatches &&
              deleteWordMatches &&
              !deleting;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CatalystTextField(label: 'College Name', controller: nameCtrl),
              const SizedBox(height: 12),
              CatalystTextField(label: 'Address', controller: addressCtrl),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CatalystTextField(
                        label: 'Contact Email', controller: emailCtrl),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CatalystTextField(
                        label: 'Contact Phone', controller: phoneCtrl),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CatalystTextField(
                      label: 'PIN Length',
                      controller: pinLenCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CatalystTextField(
                      label: 'Min Attendance %',
                      controller: threshCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CatalystTextField(
                label: 'Extend Subscription (days from today)',
                controller: subDaysCtrl,
                keyboardType: TextInputType.number,
              ),
              if (col.deletedAt == null) ...[
                const SizedBox(height: 24),
                Divider(height: 1, color: c.borderLight),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.destructiveBg.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(color: c.destructiveBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(LucideIcons.shieldAlert,
                              size: 16, color: c.destructive),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Danger Zone — Archive College',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.destructive,
                              ),
                            ),
                          ),
                          CleanSwitch(
                            value: dangerUnlocked,
                            onChanged: (v) => setPanel(() {
                              dangerUnlocked = v;
                              if (!v) {
                                acknowledgeChecked = false;
                                confirmCodeCtrl.clear();
                                confirmDeleteWordCtrl.clear();
                              }
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Multi-step verification required before removing a campus.',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                      if (dangerUnlocked) ...[
                        const SizedBox(height: 12),
                        CheckboxListTile(
                          value: acknowledgeChecked,
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            'I confirm all College Admin, Faculty, and Student access for ${col.name} will be suspended.',
                            style:
                                TextStyle(fontSize: 12.5, color: c.textPrimary),
                          ),
                          onChanged: (v) =>
                              setPanel(() => acknowledgeChecked = v ?? false),
                        ),
                        const SizedBox(height: 10),
                        CatalystTextField(
                          label: 'Step 2: Type college code (${col.code})',
                          controller: confirmCodeCtrl,
                          hint: col.code,
                          onChanged: (_) => setPanel(() {}),
                        ),
                        const SizedBox(height: 10),
                        CatalystTextField(
                          label: 'Step 3: Type DELETE to authorize',
                          controller: confirmDeleteWordCtrl,
                          hint: 'DELETE',
                          onChanged: (_) => setPanel(() {}),
                        ),
                        const SizedBox(height: 14),
                        CleanButton(
                          label: 'Archive College Permanently',
                          variant: CleanButtonVariant.destructive,
                          size: CleanButtonSize.compact,
                          fullWidth: true,
                          icon: LucideIcons.trash2,
                          isLoading: deleting,
                          onPressed: canArchive
                              ? () async {
                                  setPanel(() => deleting = true);
                                  try {
                                    await ref
                                        .read(superAdminRepositoryProvider)
                                        .softDeleteCollege(col.id);
                                    if (ctx.mounted) {
                                      Navigator.of(ctx).pop();
                                    }
                                    _refresh();
                                    if (mounted) {
                                      CatalystToast.show(
                                        context,
                                        '${col.name} archived safely.',
                                        tone: CatalystToastTone.warning,
                                      );
                                    }
                                  } catch (e) {
                                    setPanel(() => deleting = false);
                                    if (mounted) {
                                      CatalystToast.show(context, e.toString(),
                                          tone: CatalystToastTone.danger);
                                    }
                                  }
                                }
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
      },
      footerBuilder: (panelCtx, setPanel) {
        final c = panelCtx.clean;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              value: saveConfirmed,
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                'Confirm saving changes to ${col.name} profile & subscription.',
                style: TextStyle(fontSize: 12.5, color: c.textPrimary),
              ),
              onChanged: (v) => setPanel(() => saveConfirmed = v ?? false),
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
                  label: 'Confirm & Save',
                  size: CleanButtonSize.compact,
                  isLoading: saving,
                  onPressed: saveConfirmed
                      ? () async {
                          setPanel(() => saving = true);
                          try {
                            final repo =
                                ref.read(superAdminRepositoryProvider);
                            await repo.updateCollege(
                              collegeId: col.id,
                              name: nameCtrl.text,
                              address: addressCtrl.text,
                              contactEmail: emailCtrl.text,
                              contactPhone: phoneCtrl.text,
                              pinLength:
                                  int.tryParse(pinLenCtrl.text) ??
                                      col.pinLength,
                              attendanceThresholdPct:
                                  double.tryParse(threshCtrl.text) ??
                                      col.attendanceThresholdPct,
                            );
                            final extDays = int.tryParse(subDaysCtrl.text);
                            if (extDays != null && extDays > 0) {
                              await repo.updateCollegePlanDates(
                                collegeId: col.id,
                                subscriptionEndsAt: DateTime.now()
                                    .add(Duration(days: extDays)),
                              );
                            }
                            if (panelCtx.mounted) {
                              Navigator.of(panelCtx).pop();
                            }
                            _refresh();
                            if (mounted) {
                              CatalystToast.show(
                                  context, 'College profile updated.',
                                  tone: CatalystToastTone.success);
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
        );
      },
    );

    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
    pinLenCtrl.dispose();
    threshCtrl.dispose();
    subDaysCtrl.dispose();
    confirmCodeCtrl.dispose();
    confirmDeleteWordCtrl.dispose();
  }

  Future<void> _openManageAdminsPanel(CollegeModel college) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final adminsFuture =
        ref.read(superAdminRepositoryProvider).fetchCollegeAdmins(college.id);
    var saving = false;
    var provisionConfirmed = false;
    String? pendingResetAdminId;
    String? lastResetNotice;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'College Admins',
      subtitle: '${college.name} (${college.code.toUpperCase()})',
      width: 480,
      builder: (ctx, setPanel) {
        final c = ctx.clean;
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: adminsFuture,
            builder: (_, snap) {
              final admins = snap.data ?? [];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'ASSIGNED ADMINS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.7,
                      color: c.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (snap.connectionState == ConnectionState.waiting)
                    const ShadSkeleton(height: 68)
                  else if (admins.isEmpty)
                    Text(
                      'No college admins assigned yet.',
                      style: TextStyle(fontSize: 13, color: c.textMuted),
                    )
                  else
                    for (final a in admins)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: c.canvasBackground,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(color: c.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a['full_name']?.toString() ?? '',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          color: c.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        a['email']?.toString() ?? '',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: c.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                CleanButton(
                                  label: 'Reset Pass',
                                  size: CleanButtonSize.compact,
                                  variant: CleanButtonVariant.outline,
                                  onPressed: () => setPanel(() {
                                    pendingResetAdminId = a['id'].toString();
                                  }),
                                ),
                              ],
                            ),
                            if (pendingResetAdminId == a['id'].toString()) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: c.warningBg,
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusSm),
                                  border: Border.all(color: c.warningBorder),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Confirm generating a new temporary password for ${a['email']}?',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        CleanButton(
                                          label: 'Cancel',
                                          size: CleanButtonSize.compact,
                                          variant: CleanButtonVariant.outline,
                                          onPressed: () => setPanel(
                                              () => pendingResetAdminId = null),
                                        ),
                                        const SizedBox(width: 8),
                                        CleanButton(
                                          label: 'Confirm Reset',
                                          size: CleanButtonSize.compact,
                                          onPressed: () async {
                                            final temp =
                                                'CatReset!${DateTime.now().millisecond + 100}';
                                            await ref
                                                .read(
                                                    superAdminRepositoryProvider)
                                                .resetUserPassword(
                                                  targetUserId:
                                                      a['id'].toString(),
                                                  temporaryPassword: temp,
                                                );
                                            await Clipboard.setData(
                                                ClipboardData(text: temp));
                                            setPanel(() {
                                              pendingResetAdminId = null;
                                              lastResetNotice =
                                                  'Temporary password for ${a['email']}: $temp (copied)';
                                            });
                                            if (mounted) {
                                              CatalystToast.show(
                                                context,
                                                'Temporary password set & copied.',
                                                tone: CatalystToastTone.success,
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  if (lastResetNotice != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.successBg,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: Border.all(color: c.successBorder),
                      ),
                      child: SelectableText(
                        lastResetNotice!,
                        style: TextStyle(fontSize: 12, color: c.success),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  const ShadDivider(),
                  const SizedBox(height: 16),
                  Text(
                    'Assign Additional / Replacement Admin',
                    style: Theme.of(ctx).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                  CatalystTextField(label: 'Full Name', controller: nameCtrl),
                  const SizedBox(height: 12),
                  CatalystTextField(label: 'Email', controller: emailCtrl),
                  const SizedBox(height: 12),
                  CatalystTextField(
                    label: 'Temporary Password (8+ chars)',
                    controller: passCtrl,
                    obscureText: true,
                  ),
                ],
              );
            },
          );
      },
      footerBuilder: (panelCtx, setPanel) {
        final c = panelCtx.clean;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              value: provisionConfirmed,
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                'Confirm provisioning a new College Admin account for ${college.name}.',
                style: TextStyle(fontSize: 12.5, color: c.textPrimary),
              ),
              onChanged: (v) =>
                  setPanel(() => provisionConfirmed = v ?? false),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CleanButton(
                  label: 'Close',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  onPressed:
                      saving ? null : () => Navigator.of(panelCtx).pop(),
                ),
                const SizedBox(width: 8),
                CleanButton(
                  label: 'Confirm & Provision',
                  size: CleanButtonSize.compact,
                  isLoading: saving,
                  onPressed: provisionConfirmed
                      ? () async {
                          if (nameCtrl.text.trim().isEmpty ||
                              !emailCtrl.text.contains('@') ||
                              passCtrl.text.length < 8) {
                            if (mounted) {
                              CatalystToast.show(
                                context,
                                'Enter name, valid email, and 8+ char temporary password.',
                                tone: CatalystToastTone.warning,
                              );
                            }
                            return;
                          }
                          setPanel(() => saving = true);
                          try {
                            await ref
                                .read(superAdminRepositoryProvider)
                                .provisionCollegeAdmin(
                                  collegeId: college.id,
                                  fullName: nameCtrl.text,
                                  email: emailCtrl.text,
                                  temporaryPassword: passCtrl.text,
                                );
                            if (panelCtx.mounted) {
                              Navigator.of(panelCtx).pop();
                            }
                            if (mounted) {
                              CatalystToast.show(
                                  context, 'Admin provisioned.',
                                  tone: CatalystToastTone.success);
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
        );
      },
    );
    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
  }

  Future<void> _openRestorePanel(CollegeModel col) async {
    var confirmed = false;
    var restoring = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Restore College',
      subtitle: '${col.name} (${col.code.toUpperCase()})',
      width: 440,
      builder: (ctx, setPanel) {
        final c = ctx.clean;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.successBg,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: c.successBorder),
              ),
              child: Text(
                'Restoring this college re-activates the campus record and allows users to sign in again according to its status.',
                style: TextStyle(fontSize: 12.5, color: c.textPrimary),
              ),
            ),
          ],
        );
      },
      footerBuilder: (panelCtx, setPanel) {
        final c = panelCtx.clean;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              value: confirmed,
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                'Confirm restoring ${col.name} (${col.code.toUpperCase()}).',
                style: TextStyle(fontSize: 13, color: c.textPrimary),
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
                      restoring ? null : () => Navigator.of(panelCtx).pop(),
                ),
                const SizedBox(width: 8),
                CleanButton(
                  label: 'Confirm & Restore',
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.rotateCcw,
                  isLoading: restoring,
                  onPressed: confirmed
                      ? () async {
                          setPanel(() => restoring = true);
                          try {
                            await ref
                                .read(superAdminRepositoryProvider)
                                .restoreCollege(col.id);
                            if (panelCtx.mounted) {
                              Navigator.of(panelCtx).pop();
                            }
                            _refresh();
                            if (mounted) {
                              CatalystToast.show(
                                context,
                                '${col.name} restored.',
                                tone: CatalystToastTone.success,
                              );
                            }
                          } catch (e) {
                            setPanel(() => restoring = false);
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final collegesAsync = ref.watch(collegesListProvider(_showDeleted));

    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (ctx, constraints) {
                    final isCompact = constraints.maxWidth < 680;
                    final searchField = CleanSearchInput(
                      height: 36,
                      controller: _searchCtrl,
                      hint: 'Search colleges by name or code...',
                      onChanged: (v) =>
                          setState(() => _query = v.trim().toLowerCase()),
                    );
                    final actionsRow = Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CleanButton(
                          label: _showDeleted
                              ? 'Showing deleted'
                              : 'Include deleted',
                          icon: _showDeleted
                              ? LucideIcons.eye
                              : LucideIcons.eyeOff,
                          variant: _showDeleted
                              ? CleanButtonVariant.secondary
                              : CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () =>
                              setState(() => _showDeleted = !_showDeleted),
                        ),
                        CleanButton(
                          label: 'Refresh',
                          icon: LucideIcons.refreshCw,
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: _refresh,
                        ),
                        CleanButton(
                          label: 'New College',
                          icon: LucideIcons.plus,
                          size: CleanButtonSize.compact,
                          onPressed: _openCreateCollegePanel,
                        ),
                      ],
                    );

                    if (isCompact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          searchField,
                          const SizedBox(height: 10),
                          actionsRow,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        SizedBox(width: 280, child: searchField),
                        const Spacer(),
                        const SizedBox(width: 12),
                        actionsRow,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                collegesAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: ShadSkeleton(height: 220),
                  ),
                  error: (e, _) => CatalystErrorState(
                    message: e.toString(),
                    onRetry: _refresh,
                  ),
                  data: (list) {
                    final filtered = list.where((col) {
                      if (_query.isEmpty) return true;
                      return col.name.toLowerCase().contains(_query) ||
                          col.code.toLowerCase().contains(_query);
                    }).toList();

                    return CatalystDataTable<CollegeModel>(
                      items: filtered,
                      embedded: true,
                      pageSize: 8,
                      emptyTitle: 'No colleges found',
                      emptyMessage:
                          'Adjust your search filter or create a new institution.',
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
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn(
                          label: 'Plan',
                          sortValue: (col) => col.settings?.plan ?? 'trial',
                          cellBuilder: (_, col) => CleanStatusBadge(
                            label: _cap(col.settings?.plan ?? 'trial'),
                            tone: CleanStatusTone.neutral,
                          ),
                        ),
                        CatalystColumn(
                          label: 'Status',
                          sortValue: (col) => col.settings?.status ?? 'active',
                          cellBuilder: (_, col) {
                            if (col.deletedAt != null) {
                              return const CleanStatusBadge(
                                label: 'Deleted',
                                tone: CleanStatusTone.danger,
                              );
                            }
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
                          label: 'Flags',
                          cellBuilder: (_, col) {
                            final s = col.settings;
                            final flags = [
                              if (s?.omrEnabled == true) 'OMR',
                              if (s?.aiEnabled == true) 'AI',
                              if (s?.quizzesEnabled == true) 'Quiz',
                              if (s?.feesEnabled == true) 'Fees',
                              if (s?.certificatesEnabled == true) 'Certs',
                            ];
                            return Text(
                              flags.isEmpty ? 'Core only' : flags.join(' • '),
                              style: TextStyle(
                                fontSize: 12.5,
                                color: c.textSecondary,
                              ),
                            );
                          },
                        ),
                        CatalystColumn(
                          label: 'Actions',
                          numeric: true,
                          cellBuilder: (_, col) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ActionIconButton(
                                tooltip: 'Edit profile, expiry & archive',
                                icon: LucideIcons.pencil,
                                onPressed: () => _openEditCollegePanel(col),
                              ),
                              const SizedBox(width: 6),
                              _ActionIconButton(
                                tooltip: 'Flags & limits',
                                icon: LucideIcons.slidersHorizontal,
                                onPressed: () =>
                                    _openFlagsAndQuotasPanel(col),
                              ),
                              const SizedBox(width: 6),
                              _ActionIconButton(
                                tooltip: 'Assign / reset admin',
                                icon: LucideIcons.userCog,
                                onPressed: () => _openManageAdminsPanel(col),
                              ),
                              const SizedBox(width: 6),
                              _ActionIconButton(
                                tooltip: 'View as College Admin (Read-only)',
                                icon: LucideIcons.eye,
                                onPressed: () => _openImpersonatePanel(col),
                              ),
                              if (col.deletedAt != null) ...[
                                const SizedBox(width: 6),
                                _ActionIconButton(
                                  tooltip: 'Restore college',
                                  icon: LucideIcons.rotateCcw,
                                  color: c.success,
                                  onPressed: () => _openRestorePanel(col),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, col) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  col.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              CleanStatusBadge(
                                label: _cap(col.deletedAt != null
                                    ? 'deleted'
                                    : (col.settings?.status ?? 'active')),
                                tone: col.deletedAt != null
                                    ? CleanStatusTone.danger
                                    : (col.settings?.status == 'active'
                                        ? CleanStatusTone.success
                                        : CleanStatusTone.warning),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Code: ${col.code.toUpperCase()} • Plan: ${_cap(col.settings?.plan ?? 'trial')}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              CleanButton(
                                label: 'Edit',
                                size: CleanButtonSize.compact,
                                variant: CleanButtonVariant.outline,
                                onPressed: () => _openEditCollegePanel(col),
                              ),
                              CleanButton(
                                label: 'Limits',
                                size: CleanButtonSize.compact,
                                variant: CleanButtonVariant.outline,
                                onPressed: () =>
                                    _openFlagsAndQuotasPanel(col),
                              ),
                              CleanButton(
                                label: 'Inspect',
                                size: CleanButtonSize.compact,
                                variant: CleanButtonVariant.secondary,
                                onPressed: () => _openImpersonatePanel(col),
                              ),
                            ],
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

  String _cap(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

class _FlagToggleRow extends StatelessWidget {
  const _FlagToggleRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          CleanSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.color,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              border: Border.all(color: c.borderLight),
            ),
            child: Icon(
              icon,
              size: 14,
              color: color ?? c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
