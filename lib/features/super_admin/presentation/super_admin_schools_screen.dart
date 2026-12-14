import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../domain/super_admin_models.dart';
import 'super_admin_controller.dart';

class SuperAdminSchoolsScreen extends ConsumerStatefulWidget {
  const SuperAdminSchoolsScreen({super.key});

  @override
  ConsumerState<SuperAdminSchoolsScreen> createState() =>
      _SuperAdminSchoolsScreenState();
}

class _SuperAdminSchoolsScreenState
    extends ConsumerState<SuperAdminSchoolsScreen> {
  final _searchCtrl = TextEditingController();
  bool _showDeleted = false;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(schoolsListProvider(_showDeleted));
    ref.invalidate(platformMetricsProvider);
    ref.invalidate(platformAnalyticsProvider);
  }

  Future<void> _openCreateSchoolPanel() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final adminNameCtrl = TextEditingController();
    final adminEmailCtrl = TextEditingController();
    final adminPassCtrl = TextEditingController();
    var saving = false;
    var confirmed = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create School & Assign School Admin',
      subtitle:
          'Provision a new academic school inside the college and its Dean/HOD administrator login',
      width: 480,
      builder: (ctx, setPanel) => Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CatalystTextField(
              label: 'School name',
              controller: nameCtrl,
              hint: 'e.g. School of Electrical Engineering',
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            CatalystTextField(
              label: 'School code (lowercase alphanumeric)',
              controller: codeCtrl,
              hint: 'e.g. seee',
              validator: (v) =>
                  !RegExp(r'^[a-z0-9]{2,16}$').hasMatch((v ?? '').trim())
                      ? 'Use 2–16 lowercase letters or digits'
                      : null,
            ),
            const SizedBox(height: 12),
            CatalystTextField(
              label: 'Description (optional)',
              controller: descCtrl,
              minLines: 2,
              maxLines: 3,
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
              'Assigned School Admin (Dean / HOD)',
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
              validator: (v) =>
                  (v == null || !v.contains('@')) ? 'Valid email required' : null,
            ),
            const SizedBox(height: 12),
            CatalystTextField(
              label: 'Temporary password (min 8 chars)',
              controller: adminPassCtrl,
              validator: (v) => (v == null || v.length < 8)
                  ? 'Minimum 8 characters required'
                  : null,
            ),
          ],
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
            title: Text(
              'Confirm school code (immutable once created) and School Admin credentials.',
              style: TextStyle(fontSize: 12.5, color: ctx.clean.textPrimary),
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
                onPressed: saving ? null : () => Navigator.of(ctx).pop(),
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
                              .createSchoolWithAdmin(
                                name: nameCtrl.text,
                                code: codeCtrl.text,
                                description: descCtrl.text,
                                contactEmail: emailCtrl.text,
                                adminName: adminNameCtrl.text,
                                adminEmail: adminEmailCtrl.text,
                                adminTempPassword: adminPassCtrl.text,
                              );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          _refresh();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'School and School Admin provisioned.',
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
    descCtrl.dispose();
    emailCtrl.dispose();
    adminNameCtrl.dispose();
    adminEmailCtrl.dispose();
    adminPassCtrl.dispose();
  }

  Future<void> _openEditSchoolPanel(SchoolModel school) async {
    final nameCtrl = TextEditingController(text: school.name);
    final descCtrl = TextEditingController(text: school.description ?? '');
    final emailCtrl = TextEditingController(text: school.contactEmail ?? '');
    final phoneCtrl = TextEditingController(text: school.contactPhone ?? '');
    final attCtrl =
        TextEditingController(text: school.attendanceThresholdPct.toString());
    final maxStuCtrl =
        TextEditingController(text: school.maxStudents?.toString() ?? '');
    final maxFacCtrl =
        TextEditingController(text: school.maxFaculty?.toString() ?? '');

    var status = school.status;
    var omrEnabled = school.omrEnabled;
    var aiEnabled = school.aiEnabled;
    var quizzesEnabled = school.quizzesEnabled;
    var feesEnabled = school.feesEnabled;
    var certsEnabled = school.certificatesEnabled;
    var admissionsEnabled = school.admissionsEnabled;
    var hostelEnabled = school.hostelEnabled;
    var transportEnabled = school.transportEnabled;
    var libraryEnabled = school.libraryEnabled;
    var placementsEnabled = school.placementsEnabled;
    var allowPolicyOverrides = school.allowPolicyOverrides;

    var saving = false;
    var confirmed = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Edit School — ${school.code.toUpperCase()}',
      subtitle: school.name,
      width: 520,
      builder: (ctx, setPanel) {
        final c = ctx.clean;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CatalystTextField(label: 'School name', controller: nameCtrl),
            const SizedBox(height: 10),
            CatalystTextField(
              label: 'Description',
              controller: descCtrl,
              minLines: 2,
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            CleanResponsiveRow(
              breakpoint: 460,
              spacing: 10,
              children: [
                CatalystTextField(
                  label: 'Contact email',
                  controller: emailCtrl,
                ),
                CatalystTextField(
                  label: 'Contact phone',
                  controller: phoneCtrl,
                ),
              ],
            ),
            const SizedBox(height: 10),
            CleanResponsiveRow(
              breakpoint: 500,
              spacing: 10,
              children: [
                CatalystTextField(
                  label: 'Min Attendance %',
                  controller: attCtrl,
                  keyboardType: TextInputType.number,
                ),
                CatalystTextField(
                  label: 'Max Students (optional)',
                  controller: maxStuCtrl,
                  hint: 'Unlimited',
                  keyboardType: TextInputType.number,
                ),
                CatalystTextField(
                  label: 'Max Faculty (optional)',
                  controller: maxFacCtrl,
                  hint: 'Unlimited',
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const ShadDivider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'School Status',
                    style: Theme.of(ctx).textTheme.titleSmall,
                  ),
                ),
                CleanDropdown<String>(
                  value: status,
                  minMenuWidth: 140,
                  options: const [
                    CleanDropdownOption(value: 'active', label: 'Active'),
                    CleanDropdownOption(value: 'suspended', label: 'Suspended'),
                  ],
                  onChanged: (v) => setPanel(() => status = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'FEATURE SWITCHES FOR THIS SCHOOL',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
                color: c.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            _flagRow('OMR Scanning & Checker', omrEnabled,
                (v) => setPanel(() => omrEnabled = v)),
            _flagRow('AI Exam Preparation', aiEnabled,
                (v) => setPanel(() => aiEnabled = v)),
            _flagRow('Online Quizzes', quizzesEnabled,
                (v) => setPanel(() => quizzesEnabled = v)),
            _flagRow('Fee Structures & Receipts', feesEnabled,
                (v) => setPanel(() => feesEnabled = v)),
            _flagRow('Certificates & Verification', certsEnabled,
                (v) => setPanel(() => certsEnabled = v)),
            _flagRow('Online Admissions', admissionsEnabled,
                (v) => setPanel(() => admissionsEnabled = v)),
            _flagRow('Hostel & Mess', hostelEnabled,
                (v) => setPanel(() => hostelEnabled = v)),
            _flagRow('Campus Transport', transportEnabled,
                (v) => setPanel(() => transportEnabled = v)),
            _flagRow('Library & Books', libraryEnabled,
                (v) => setPanel(() => libraryEnabled = v)),
            _flagRow('Placements', placementsEnabled,
                (v) => setPanel(() => placementsEnabled = v)),
            const ShadDivider(),
            _flagRow(
              'Allow overriding college-wide shared policies (years, grading, templates)',
              allowPolicyOverrides,
              (v) => setPanel(() => allowPolicyOverrides = v),
            ),
          ],
        );
      },
      footerBuilder: (ctx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm applying profile, status, quotas & module changes for ${school.name}.',
              style: TextStyle(fontSize: 12.5, color: ctx.clean.textPrimary),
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
                onPressed: saving ? null : () => Navigator.of(ctx).pop(),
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
                          final updated = school.copyWith(
                            name: nameCtrl.text.trim().isEmpty
                                ? school.name
                                : nameCtrl.text.trim(),
                            description: descCtrl.text.trim(),
                            contactEmail: emailCtrl.text.trim(),
                            contactPhone: phoneCtrl.text.trim(),
                            attendanceThresholdPct:
                                double.tryParse(attCtrl.text.trim()) ??
                                    school.attendanceThresholdPct,
                            maxStudents: maxStuCtrl.text.trim().isEmpty
                                ? null
                                : int.tryParse(maxStuCtrl.text.trim()),
                            maxFaculty: maxFacCtrl.text.trim().isEmpty
                                ? null
                                : int.tryParse(maxFacCtrl.text.trim()),
                            status: status,
                            omrEnabled: omrEnabled,
                            aiEnabled: aiEnabled,
                            quizzesEnabled: quizzesEnabled,
                            feesEnabled: feesEnabled,
                            certificatesEnabled: certsEnabled,
                            admissionsEnabled: admissionsEnabled,
                            hostelEnabled: hostelEnabled,
                            transportEnabled: transportEnabled,
                            libraryEnabled: libraryEnabled,
                            placementsEnabled: placementsEnabled,
                            allowPolicyOverrides: allowPolicyOverrides,
                          );
                          await ref
                              .read(superAdminRepositoryProvider)
                              .updateSchoolGovernance(updated);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          _refresh();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              '${school.name} settings saved.',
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

    nameCtrl.dispose();
    descCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    attCtrl.dispose();
    maxStuCtrl.dispose();
    maxFacCtrl.dispose();
  }

  Widget _flagRow(String label, bool val, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          CleanSwitch(value: val, onChanged: onChanged),
        ],
      ),
    );
  }

  Future<void> _openAdminsPanel(SchoolModel school) async {
    final fullNameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    var replaceExisting = false;
    var saving = false;
    var confirmed = false;

    final admins = await ref
        .read(superAdminRepositoryProvider)
        .fetchSchoolAdmins(school.id);

    if (!mounted) return;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'School Admins — ${school.code.toUpperCase()}',
      subtitle: school.name,
      width: 500,
      builder: (ctx, setPanel) {
        final c = ctx.clean;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'CURRENT SCHOOL ADMINS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
                color: c.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            if (admins.isEmpty)
              Text(
                'No active School Admin assigned yet.',
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              )
            else
              for (final a in admins)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.canvasBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.borderLight),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a['full_name']?.toString() ?? 'Admin',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              a['email']?.toString() ?? '-',
                              style: TextStyle(
                                fontSize: 12,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CleanStatusBadge(
                        label: a['status']?.toString() ?? 'active',
                        tone: a['status'] == 'suspended'
                            ? CleanStatusTone.danger
                            : CleanStatusTone.success,
                      ),
                      const SizedBox(width: 8),
                      CleanButton(
                        label:
                            a['status'] == 'suspended' ? 'Restore' : 'Suspend',
                        variant: a['status'] == 'suspended'
                            ? CleanButtonVariant.successOutline
                            : CleanButtonVariant.destructiveOutline,
                        size: CleanButtonSize.compact,
                        onPressed: () async {
                          final next =
                              a['status'] == 'suspended' ? 'active' : 'suspended';
                          await ref
                              .read(superAdminRepositoryProvider)
                              .suspendOrActivateProfile(a['id'] as String, next);
                          a['status'] = next;
                          setPanel(() {});
                        },
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 16),
            const ShadDivider(),
            const SizedBox(height: 14),
            Text(
              'Assign / Provision New School Admin',
              style: Theme.of(ctx).textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            CatalystTextField(label: 'Full name', controller: fullNameCtrl),
            const SizedBox(height: 10),
            CatalystTextField(
              label: 'Email address',
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10),
            CatalystTextField(
              label: 'Temporary password (min 8 chars)',
              controller: passCtrl,
            ),
            const SizedBox(height: 10),
            _flagRow(
              'Replace existing primary School Admin designation',
              replaceExisting,
              (v) => setPanel(() => replaceExisting = v),
            ),
          ],
        );
      },
      footerBuilder: (ctx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm assigning this School Admin to ${school.name}.',
              style: TextStyle(fontSize: 12.5, color: ctx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Close',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed: saving ? null : () => Navigator.of(ctx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Provision School Admin',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        if (fullNameCtrl.text.trim().isEmpty ||
                            !emailCtrl.text.contains('@') ||
                            passCtrl.text.length < 8) {
                          CatalystToast.show(
                            context,
                            'Enter valid name, email, and 8+ char password.',
                            tone: CatalystToastTone.warning,
                          );
                          return;
                        }
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .provisionSchoolAdmin(
                                schoolId: school.id,
                                fullName: fullNameCtrl.text,
                                email: emailCtrl.text,
                                temporaryPassword: passCtrl.text,
                                replaceExisting: replaceExisting,
                              );
                          await Clipboard.setData(
                              ClipboardData(text: passCtrl.text));
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'School Admin assigned. Temporary password copied.',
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

    fullNameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
  }

  Future<void> _confirmArchiveOrRestore(SchoolModel school) async {
    final isArchived = school.deletedAt != null;
    final codeConfirmCtrl = TextEditingController();
    var confirmedCheck = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: isArchived ? 'Restore Archived School' : 'Archive School',
      subtitle: '${school.name} (${school.code.toUpperCase()})',
      width: 440,
      builder: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isArchived ? ctx.clean.successBg : ctx.clean.destructiveBg,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              border: Border.all(
                color: isArchived
                    ? ctx.clean.successBorder
                    : ctx.clean.destructiveBorder,
              ),
            ),
            child: Text(
              isArchived
                  ? 'Restoring this school will bring its students, faculty, and departments back online.'
                  : 'Archiving hides the school and blocks all members from accessing it. Data is preserved for safe restoration.',
              style: TextStyle(fontSize: 13, color: ctx.clean.textPrimary),
            ),
          ),
          if (!isArchived) ...[
            const SizedBox(height: 16),
            CatalystTextField(
              controller: codeConfirmCtrl,
              label: 'Type school code (${school.code.toUpperCase()}) to confirm',
              hint: school.code.toUpperCase(),
            ),
          ],
        ],
      ),
      footerBuilder: (ctx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmedCheck,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              isArchived
                  ? 'Confirm restoring ${school.name}.'
                  : 'I understand archiving blocks all logins inside ${school.name}.',
              style: TextStyle(fontSize: 12.5, color: ctx.clean.textPrimary),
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
                onPressed: saving ? null : () => Navigator.of(ctx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: isArchived ? 'Restore School' : 'Archive School',
                variant: isArchived
                    ? CleanButtonVariant.primary
                    : CleanButtonVariant.destructive,
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmedCheck
                    ? () async {
                        if (!isArchived &&
                            codeConfirmCtrl.text.trim().toLowerCase() !=
                                school.code.toLowerCase()) {
                          CatalystToast.show(
                            context,
                            'School code does not match.',
                            tone: CatalystToastTone.warning,
                          );
                          return;
                        }
                        setPanel(() => saving = true);
                        try {
                          final repo = ref.read(superAdminRepositoryProvider);
                          if (isArchived) {
                            await repo.restoreSchool(school.id);
                          } else {
                            await repo.softDeleteSchool(school.id);
                          }
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          _refresh();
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
    codeConfirmCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolsAsync = ref.watch(schoolsListProvider(_showDeleted));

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
                    final isCompact = constraints.maxWidth < 720;
                    final search = CleanSearchInput(
                      height: 36,
                      controller: _searchCtrl,
                      hint: 'Search schools by name or code...',
                      onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                    );
                    final actions = Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Archived',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: c.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            CleanSwitch(
                              value: _showDeleted,
                              onChanged: (v) => setState(() => _showDeleted = v),
                            ),
                          ],
                        ),
                        CleanButton(
                          label: 'Refresh',
                          icon: LucideIcons.refreshCw,
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: _refresh,
                        ),
                        CleanButton(
                          label: 'New School',
                          icon: LucideIcons.plus,
                          size: CleanButtonSize.compact,
                          onPressed: _openCreateSchoolPanel,
                        ),
                      ],
                    );

                    if (isCompact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          search,
                          const SizedBox(height: 10),
                          actions,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        SizedBox(width: 280, child: search),
                        const Spacer(),
                        actions,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                schoolsAsync.when(
                  loading: () => const ShadSkeleton(height: 220),
                  error: (e, _) =>
                      CatalystErrorState(message: e.toString(), onRetry: _refresh),
                  data: (schools) {
                    final filtered = schools.where((s) {
                      if (_query.isEmpty) return true;
                      return s.name.toLowerCase().contains(_query) ||
                          s.code.toLowerCase().contains(_query);
                    }).toList();

                    return CatalystDataTable<SchoolModel>(
                      items: filtered,
                      embedded: true,
                      pageSize: 10,
                      emptyTitle: 'No schools matched',
                      emptyMessage: 'Create a school to organize departments.',
                      columns: [
                        CatalystColumn(
                          label: 'School',
                          sortValue: (s) => s.name.toLowerCase(),
                          cellBuilder: (_, s) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  s.name,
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
                                  s.code.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn(
                          label: 'Status',
                          sortValue: (s) => s.status,
                          cellBuilder: (_, s) => CleanStatusBadge(
                            label: s.deletedAt != null
                                ? 'Archived'
                                : (s.status == 'active'
                                    ? 'Active'
                                    : 'Suspended'),
                            tone: s.deletedAt != null || s.status != 'active'
                                ? CleanStatusTone.danger
                                : CleanStatusTone.success,
                          ),
                        ),
                        CatalystColumn(
                          label: 'Quotas',
                          cellBuilder: (_, s) => Text(
                            'Stu: ${s.maxStudents ?? '∞'} • Fac: ${s.maxFaculty ?? '∞'}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.textSecondary,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn(
                          label: 'Modules',
                          cellBuilder: (_, s) {
                            final tags = <String>[
                              if (s.omrEnabled) 'OMR',
                              if (s.aiEnabled) 'AI',
                              if (s.quizzesEnabled) 'Quiz',
                              if (s.feesEnabled) 'Fees',
                              if (s.certificatesEnabled) 'Certs',
                              if (s.allowPolicyOverrides) 'Overrides',
                            ];
                            return Text(
                              tags.join(' • '),
                              style: TextStyle(
                                fontSize: 12,
                                color: c.textSecondary,
                              ),
                            );
                          },
                        ),
                        CatalystColumn(
                          label: 'Actions',
                          numeric: true,
                          cellBuilder: (_, s) => Wrap(
                            spacing: 6,
                            children: [
                              _actionBtn(
                                icon: LucideIcons.layoutDashboard,
                                tooltip: 'Open School Workspace (Full Access)',
                                onTap: () {
                                  ref
                                      .read(selectedPrincipalSchoolIdProvider
                                          .notifier)
                                      .selectSchool(s.id);
                                  context.go('/super-admin/school/overview');
                                },
                              ),
                              _actionBtn(
                                icon: LucideIcons.slidersHorizontal,
                                tooltip: 'Edit profile, switches & quotas',
                                onTap: () => _openEditSchoolPanel(s),
                              ),
                              _actionBtn(
                                icon: LucideIcons.userCog,
                                tooltip: 'Manage School Admins',
                                onTap: () => _openAdminsPanel(s),
                              ),
                              _actionBtn(
                                icon: LucideIcons.eye,
                                tooltip: 'View as School Admin (Read-only)',
                                onTap: () async {
                                  await ref
                                      .read(impersonationProvider.notifier)
                                      .start(s.id, reason: 'Chairperson inspection');
                                  if (context.mounted) context.go('/school-admin');
                                },
                              ),
                              _actionBtn(
                                icon: s.deletedAt != null
                                    ? LucideIcons.rotateCcw
                                    : LucideIcons.archive,
                                tooltip: s.deletedAt != null
                                    ? 'Restore school'
                                    : 'Archive school',
                                danger: s.deletedAt == null,
                                onTap: () => _confirmArchiveOrRestore(s),
                              ),
                            ],
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, s) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${s.name} (${s.code.toUpperCase()})',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              CleanStatusBadge(
                                label: s.status == 'active'
                                    ? 'Active'
                                    : 'Suspended',
                                tone: s.status == 'active'
                                    ? CleanStatusTone.success
                                    : CleanStatusTone.danger,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              CleanButton(
                                label: 'Open Workspace',
                                variant: CleanButtonVariant.secondary,
                                size: CleanButtonSize.compact,
                                icon: LucideIcons.layoutDashboard,
                                onPressed: () {
                                  ref
                                      .read(selectedPrincipalSchoolIdProvider
                                          .notifier)
                                      .selectSchool(s.id);
                                  context.go('/super-admin/school/overview');
                                },
                              ),
                              CleanButton(
                                label: 'Configure',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                onPressed: () => _openEditSchoolPanel(s),
                              ),
                              CleanButton(
                                label: 'Admins',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                onPressed: () => _openAdminsPanel(s),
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

  Widget _actionBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    final c = context.clean;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.surfaceWhite,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: danger ? c.destructiveBorder : c.borderLight,
              ),
            ),
            child: Icon(
              icon,
              size: 14,
              color: danger ? c.destructive : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
