import 'dart:convert';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/pdf_generator_service.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/domain/academic_models.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../ecosystem/presentation/admissions_screen.dart';

class PeopleManagementScreen extends ConsumerStatefulWidget {
  const PeopleManagementScreen({
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final int initialTab;
  final bool standaloneSection;

  @override
  ConsumerState<PeopleManagementScreen> createState() =>
      _PeopleManagementScreenState();
}

class _PeopleManagementScreenState extends ConsumerState<PeopleManagementScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 6, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      _StudentsTab(),
      _FacultyPermissionsTab(),
      _BulkImportTab(),
      _PromoteAndAuditTab(),
      AdminAdmissionsTab(),
      _CrossSchoolRequestsTab(),
    ];
    if (widget.standaloneSection) {
      return pages[widget.initialTab.clamp(0, pages.length - 1)];
    }

    return Column(
      children: [
        TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Students'),
            Tab(text: 'Faculty & Permissions'),
            Tab(text: 'Bulk CSV Import'),
            Tab(text: 'Promote & Audit'),
            Tab(text: 'Admissions'),
            Tab(text: 'Cross-School'),
          ],
        ),
        const Divider(height: 1),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: pages,
          ),
        ),
      ],
    );
  }
}

String _randomTempPassword() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789';
  final r = Random.secure();
  return List.generate(10, (_) => chars[r.nextInt(chars.length)]).join();
}

class _StudentsTab extends ConsumerStatefulWidget {
  const _StudentsTab();

  @override
  ConsumerState<_StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends ConsumerState<_StudentsTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateStudent(String schoolId) async {
    final sections = ref.read(sectionsProvider).value ?? [];
    final years = ref.read(academicYearsProvider).value ?? [];
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final pinCtrl = TextEditingController();
    final parentCtrl = TextEditingController();
    final parentPhoneCtrl = TextEditingController();
    final pwdCtrl = TextEditingController(text: _randomTempPassword());
    var secId = sections.isNotEmpty ? sections.first.id : null;
    final ayId = years.isNotEmpty ? years.first.id : null;
    var saving = false;
    var confirmed = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Enroll Student',
      subtitle: 'Create student PIN login credentials and initial class placement',
      width: 460,
      builder: (ctx, setPanel) => Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CatalystTextField(
              controller: nameCtrl,
              label: 'Full Name',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Full name required' : null,
            ),
            const SizedBox(height: 12),
            CatalystTextField(
              controller: pinCtrl,
              label: 'PIN Number (unique college-wide)',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'PIN number required' : null,
            ),
            if (sections.isNotEmpty) ...[
              const SizedBox(height: 12),
              CleanDropdown<String>(
                label: 'Initial Section',
                height: 40,
                expandTrigger: true,
                value: secId ?? sections.first.id,
                options: [
                  for (final s in sections)
                    CleanDropdownOption(value: s.id, label: 'Section ${s.name}'),
                ],
                onChanged: (v) => setPanel(() => secId = v),
              ),
            ],
            const SizedBox(height: 12),
            CleanResponsiveRow(
              breakpoint: 460,
              spacing: 10,
              children: [
                CatalystTextField(
                  controller: parentCtrl,
                  label: 'Guardian Name',
                ),
                CatalystTextField(
                  controller: parentPhoneCtrl,
                  label: 'Guardian Phone',
                ),
              ],
            ),
            const SizedBox(height: 12),
            CatalystTextField(
              controller: pwdCtrl,
              label: 'Temporary Password (8+ chars)',
              validator: (v) =>
                  (v == null || v.trim().length < 8) ? 'Min 8 characters' : null,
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
              'Confirm enrolling this student and copying their temporary password.',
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
                label: 'Confirm & Enroll',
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
                              .read(academicRepositoryProvider)
                              .provisionSingleUser(
                                role: 'student',
                                schoolId: schoolId,
                                fullName: nameCtrl.text,
                                pin: pinCtrl.text,
                                temporaryPassword: pwdCtrl.text.trim(),
                                parentName: parentCtrl.text.trim().isEmpty
                                    ? null
                                    : parentCtrl.text.trim(),
                                parentPhone: parentPhoneCtrl.text.trim().isEmpty
                                    ? null
                                    : parentPhoneCtrl.text.trim(),
                                sectionId: secId,
                                academicYearId: ayId,
                              );
                          await Clipboard.setData(
                              ClipboardData(text: pwdCtrl.text.trim()));
                          ref.invalidate(studentsListProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Student enrolled & temporary password copied.',
                              tone: CatalystToastTone.success,
                            );
                          }
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, 'Error: $e',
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
    pinCtrl.dispose();
    parentCtrl.dispose();
    parentPhoneCtrl.dispose();
    pwdCtrl.dispose();
  }

  Future<void> _openStudentDetail(StudentRecord s) async {
    final sections = ref.read(sectionsProvider).value ?? [];
    final collegeName =
        ref.read(schoolProfileProvider).value?['name']?.toString() ??
            'Catalyst College';
    final repo = ref.read(academicRepositoryProvider);
    final enrollments = await repo.fetchStudentEnrollments(s.id);
    var docs = await repo.fetchStudentDocuments(s.id);
    if (!mounted) return;

    final editNameCtrl =
        TextEditingController(text: s.profiles?['full_name']?.toString() ?? '');
    final editParentCtrl = TextEditingController(text: s.parentName ?? '');
    final editParentPhoneCtrl = TextEditingController(text: s.parentPhone ?? '');
    var activeState = s.isActive;
    var targetSec = sections.isNotEmpty ? sections.first.id : null;
    final reasonCtrl =
        TextEditingController(text: 'Administrative section transfer');
    var savingProfile = false;
    var transferring = false;
    var resettingPwd = false;
    var saveConfirmed = false;
    var pendingResetConfirm = false;
    String? lastResetPwd;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: '${s.profiles?['full_name'] ?? 'Student'} — ${s.pinNumber}',
      subtitle: 'Profile, enrollments, section transfers & verified documents',
      width: 500,
      builder: (ctx, setPanel) {
        final c = ctx.clean;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'PROFILE & GUARDIAN',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
                color: c.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            CatalystTextField(controller: editNameCtrl, label: 'Full Name'),
            const SizedBox(height: 10),
            CleanResponsiveRow(
              breakpoint: 460,
              spacing: 10,
              children: [
                CatalystTextField(
                  controller: editParentCtrl,
                  label: 'Guardian Name',
                ),
                CatalystTextField(
                  controller: editParentPhoneCtrl,
                  label: 'Guardian Phone',
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.canvasBackground,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: c.borderLight),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Student Active Account',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                        Text(
                          activeState
                              ? 'Allowed to sign in and mark attendance'
                              : 'Account suspended from login',
                          style: TextStyle(fontSize: 11.5, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                  CleanSwitch(
                    value: activeState,
                    onChanged: (v) => setPanel(() => activeState = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const ShadDivider(),
            const SizedBox(height: 14),
            Text(
              'ENROLLMENT HISTORY & TRANSFER',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
                color: c.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            if (enrollments.isEmpty)
              Text(
                'No active class enrollment recorded yet.',
                style: TextStyle(fontSize: 12.5, color: c.textMuted),
              )
            else
              for (final e in enrollments)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: c.canvasBackground,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: c.borderLight),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${e['sections']?['classes']?['name'] ?? 'Class'} — Sec ${e['sections']?['name'] ?? ''} (${e['academic_years']?['name'] ?? ''})',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        CleanStatusBadge(
                          label: e['status'].toString(),
                          tone: e['status'] == 'active'
                              ? CleanStatusTone.success
                              : CleanStatusTone.neutral,
                        ),
                      ],
                    ),
                  ),
                ),
            if (sections.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: CleanDropdown<String>(
                      label: 'Transfer Section',
                      height: 40,
                      expandTrigger: true,
                      value: targetSec ?? sections.first.id,
                      options: [
                        for (final sec in sections)
                          CleanDropdownOption(
                            value: sec.id,
                            label: 'Section ${sec.name}',
                          ),
                      ],
                      onChanged: (v) => setPanel(() => targetSec = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CleanButton(
                    label: 'Transfer',
                    size: CleanButtonSize.compact,
                    variant: CleanButtonVariant.outline,
                    isLoading: transferring,
                    onPressed: () async {
                      if (targetSec == null) return;
                      setPanel(() => transferring = true);
                      try {
                        await repo.transferStudent(
                          studentId: s.id,
                          targetSectionId: targetSec!,
                          reason: reasonCtrl.text,
                        );
                        setPanel(() => transferring = false);
                        if (mounted) {
                          CatalystToast.show(context, 'Student transferred.',
                              tone: CatalystToastTone.success);
                        }
                      } catch (e) {
                        setPanel(() => transferring = false);
                        if (mounted) {
                          CatalystToast.show(context, e.toString(),
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            const ShadDivider(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'DOCUMENTS (${docs.length})',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.7,
                      color: c.textMuted,
                    ),
                  ),
                ),
                CleanButton(
                  label: 'Upload Document',
                  size: CleanButtonSize.compact,
                  variant: CleanButtonVariant.outline,
                  icon: LucideIcons.upload,
                  onPressed: () async {
                    final f = await FilePicker.pickFile();
                    if (f == null) return;
                    final bytes = await f.readAsBytes();
                    await repo.uploadStudentDocument(
                      schoolId: s.schoolId,
                      studentId: s.id,
                      title: f.name,
                      documentType: 'academic_record',
                      bytes: bytes,
                      fileName: f.name,
                    );
                    docs = await repo.fetchStudentDocuments(s.id);
                    setPanel(() {});
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (docs.isEmpty)
              Text(
                'No uploaded student documents yet.',
                style: TextStyle(fontSize: 12.5, color: c.textMuted),
              )
            else
              for (final d in docs)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: c.canvasBackground,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(color: c.borderLight),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d['title']?.toString() ?? 'Document',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              d['verified'] == true
                                  ? 'Verified'
                                  : 'Pending verification',
                              style:
                                  TextStyle(fontSize: 11.5, color: c.textMuted),
                            ),
                          ],
                        ),
                      ),
                      CleanButton(
                        label: d['verified'] == true ? 'Verified' : 'Verify',
                        size: CleanButtonSize.compact,
                        variant: CleanButtonVariant.outline,
                        onPressed: () async {
                          await repo.verifyStudentDocument(
                              d['id'].toString(), !(d['verified'] == true));
                          docs = await repo.fetchStudentDocuments(s.id);
                          setPanel(() {});
                        },
                      ),
                      const SizedBox(width: 6),
                      _SmallSquareIconBtn(
                        icon: LucideIcons.externalLink,
                        tooltip: 'Open document',
                        onTap: () async {
                          final url = await repo.getStudentDocumentSignedUrl(
                              d['storage_path'].toString());
                          await launchUrl(Uri.parse(url));
                        },
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CleanButton(
                  label: 'Download ID Card PDF',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.idCard,
                  onPressed: () async {
                    final bytes = await CatalystPdfService.buildStudentIdCardPdf(
                      collegeName: collegeName,
                      studentName:
                          s.profiles?['full_name']?.toString() ?? 'Student',
                      pinNumber: s.pinNumber,
                      guardianPhone: s.parentPhone,
                    );
                    await CatalystPdfService.shareOrPrintPdf(
                      bytes: bytes,
                      filename: 'ID_${s.pinNumber}.pdf',
                    );
                  },
                ),
                CleanButton(
                  label: 'Reset Password',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.keyRound,
                  onPressed: () =>
                      setPanel(() => pendingResetConfirm = !pendingResetConfirm),
                ),
              ],
            ),
            if (pendingResetConfirm) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.warningBg,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: c.warningBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Confirm generating a new temporary password for ${s.pinNumber}?',
                      style: TextStyle(fontSize: 12.5, color: c.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CleanButton(
                          label: 'Cancel',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () =>
                              setPanel(() => pendingResetConfirm = false),
                        ),
                        const SizedBox(width: 8),
                        CleanButton(
                          label: 'Confirm Reset',
                          size: CleanButtonSize.compact,
                          isLoading: resettingPwd,
                          onPressed: () async {
                            setPanel(() => resettingPwd = true);
                            final temp = _randomTempPassword();
                            try {
                              await repo.resetUserPassword(
                                targetProfileId: s.profileId,
                                temporaryPassword: temp,
                              );
                              await Clipboard.setData(ClipboardData(text: temp));
                              setPanel(() {
                                resettingPwd = false;
                                pendingResetConfirm = false;
                                lastResetPwd = temp;
                              });
                              if (mounted) {
                                CatalystToast.show(
                                  context,
                                  'Temporary password copied.',
                                  tone: CatalystToastTone.success,
                                );
                              }
                            } catch (e) {
                              setPanel(() => resettingPwd = false);
                              if (mounted) {
                                CatalystToast.show(context, e.toString(),
                                    tone: CatalystToastTone.danger);
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (lastResetPwd != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.successBg,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: c.successBorder),
                ),
                child: SelectableText(
                  'Temporary password (copied): $lastResetPwd',
                  style: TextStyle(fontSize: 12, color: c.success),
                ),
              ),
            ],
          ],
        );
      },
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: saveConfirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm saving profile & active status updates for ${s.pinNumber}.',
              style: TextStyle(
                fontSize: 12.5,
                color: panelCtx.clean.textPrimary,
              ),
            ),
            onChanged: (v) => setPanel(() => saveConfirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Close',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed: savingProfile
                    ? null
                    : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Save',
                size: CleanButtonSize.compact,
                isLoading: savingProfile,
                onPressed: saveConfirmed
                    ? () async {
                        setPanel(() => savingProfile = true);
                        try {
                          await repo.updateStudentProfile(
                            studentId: s.id,
                            profileId: s.profileId,
                            fullName: editNameCtrl.text,
                            parentName: editParentCtrl.text,
                            parentPhone: editParentPhoneCtrl.text,
                            isActive: activeState,
                          );
                          ref.invalidate(studentsListProvider);
                          if (panelCtx.mounted) {
                            Navigator.of(panelCtx).pop();
                          }
                          if (mounted) {
                            CatalystToast.show(context, 'Student updated.',
                                tone: CatalystToastTone.success);
                          }
                        } catch (e) {
                          setPanel(() => savingProfile = false);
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

    editNameCtrl.dispose();
    editParentCtrl.dispose();
    editParentPhoneCtrl.dispose();
    reasonCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final studentsAsync = ref.watch(studentsListProvider);
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(studentsListProvider),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (_, constraints) {
                    final compact = constraints.maxWidth < 680;
                    final search = CleanSearchInput(
                      height: 36,
                      controller: _searchCtrl,
                      hint: 'Search students by name or PIN...',
                      onChanged: (v) =>
                          setState(() => _query = v.trim().toLowerCase()),
                    );
                    final actions = Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (studentsAsync.hasValue &&
                            studentsAsync.value!.isNotEmpty)
                          CleanButton(
                            label: 'Copy CSV',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            icon: LucideIcons.download,
                            onPressed: () async {
                              final buf = StringBuffer(
                                  'pin_number,full_name,parent_name,parent_phone,is_active\n');
                              for (final s in studentsAsync.value!) {
                                buf.writeln(
                                    '"${s.pinNumber}","${s.profiles?['full_name'] ?? ''}","${s.parentName ?? ''}","${s.parentPhone ?? ''}","${s.isActive}"');
                              }
                              await Clipboard.setData(
                                  ClipboardData(text: buf.toString()));
                              if (context.mounted) {
                                CatalystToast.show(
                                    context, 'Student directory copied as CSV.',
                                    tone: CatalystToastTone.success);
                              }
                            },
                          ),
                        CleanButton(
                          label: 'Add Student',
                          icon: LucideIcons.userPlus,
                          size: CleanButtonSize.compact,
                          onPressed: () => _openCreateStudent(schoolId),
                        ),
                      ],
                    );

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          search,
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: actions,
                          ),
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
                studentsAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: ShadSkeleton(height: 220),
                  ),
                  error: (e, _) => CatalystErrorState(
                    message: e.toString(),
                    onRetry: () => ref.invalidate(studentsListProvider),
                  ),
                  data: (list) {
                    final filtered = _query.isEmpty
                        ? list
                        : list
                            .where((s) =>
                                s.pinNumber.toLowerCase().contains(_query) ||
                                (s.profiles?['full_name']?.toString() ?? '')
                                    .toLowerCase()
                                    .contains(_query))
                            .toList();

                    return CatalystDataTable<StudentRecord>(
                      items: filtered,
                      embedded: true,
                      pageSize: 10,
                      emptyTitle: 'No matching students',
                      emptyMessage:
                          'Enroll students individually or via Bulk CSV Import.',
                      columns: [
                        CatalystColumn(
                          label: 'Student',
                          sortValue: (s) =>
                              s.profiles?['full_name']?.toString() ??
                              s.pinNumber,
                          cellBuilder: (_, s) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CatalystAvatar(
                                name: s.profiles?['full_name']?.toString() ??
                                    'Student',
                                size: 30,
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  s.profiles?['full_name']?.toString() ??
                                      'Student',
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
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  s.pinNumber,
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
                          label: 'Guardian',
                          sortValue: (s) => s.parentName ?? '',
                          cellBuilder: (_, s) => Text(
                            [
                              if ((s.parentName ?? '').isNotEmpty)
                                s.parentName!,
                              if ((s.parentPhone ?? '').isNotEmpty)
                                s.parentPhone!,
                            ].join(' • ').isEmpty
                                ? '—'
                                : [
                                    if ((s.parentName ?? '').isNotEmpty)
                                      s.parentName!,
                                    if ((s.parentPhone ?? '').isNotEmpty)
                                      s.parentPhone!,
                                  ].join(' • '),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                        CatalystColumn(
                          label: 'Status',
                          sortValue: (s) => s.isActive ? 'active' : 'inactive',
                          cellBuilder: (_, s) => CleanStatusBadge(
                            label: s.isActive ? 'Active' : 'Inactive',
                            tone: s.isActive
                                ? CleanStatusTone.success
                                : CleanStatusTone.neutral,
                          ),
                        ),
                        CatalystColumn(
                          label: 'Actions',
                          numeric: true,
                          cellBuilder: (_, s) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _SmallSquareIconBtn(
                                icon: LucideIcons.pencil,
                                tooltip: 'Manage student profile & transfer',
                                onTap: () => _openStudentDetail(s),
                              ),
                            ],
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, s) => InkWell(
                        onTap: () => _openStudentDetail(s),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.profiles?['full_name']?.toString() ??
                                        'Student',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'PIN: ${s.pinNumber} • Guardian: ${s.parentName ?? '-'}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            CleanStatusBadge(
                              label: s.isActive ? 'Active' : 'Inactive',
                              tone: s.isActive
                                  ? CleanStatusTone.success
                                  : CleanStatusTone.neutral,
                            ),
                          ],
                        ),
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

class _FacultyPermissionsTab extends ConsumerStatefulWidget {
  const _FacultyPermissionsTab();

  @override
  ConsumerState<_FacultyPermissionsTab> createState() =>
      _FacultyPermissionsTabState();
}

class _FacultyPermissionsTabState
    extends ConsumerState<_FacultyPermissionsTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateFaculty(String schoolId) async {
    final depts = ref.read(departmentsProvider).value ?? [];
    if (depts.isEmpty) {
      CatalystToast.show(context, 'Create a department first.',
          tone: CatalystToastTone.warning);
      return;
    }
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final empCtrl = TextEditingController();
    final desigCtrl = TextEditingController(text: 'Assistant Professor');
    final pwdCtrl = TextEditingController(text: _randomTempPassword());
    var deptId = depts.first.id;
    var saving = false;
    var confirmed = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Add Faculty Member',
      subtitle: 'Provision faculty login and department assignment',
      width: 460,
      builder: (ctx, setPanel) => Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CatalystTextField(
              controller: nameCtrl,
              label: 'Full Name',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            CatalystTextField(
              controller: emailCtrl,
              label: 'Work Email',
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  (v == null || !v.contains('@')) ? 'Valid email required' : null,
            ),
            const SizedBox(height: 12),
            CatalystTextField(
              controller: empCtrl,
              label: 'Employee ID',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            CleanDropdown<String>(
              label: 'Department',
              height: 40,
              expandTrigger: true,
              value: deptId,
              options: [
                for (final d in depts)
                  CleanDropdownOption(value: d.id, label: d.name),
              ],
              onChanged: (v) => setPanel(() => deptId = v),
            ),
            const SizedBox(height: 12),
            CatalystTextField(controller: desigCtrl, label: 'Designation'),
            const SizedBox(height: 12),
            CatalystTextField(
              controller: pwdCtrl,
              label: 'Temporary Password (8+ chars)',
              validator: (v) =>
                  (v == null || v.trim().length < 8) ? 'Min 8 characters' : null,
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
              'Confirm creating faculty credentials and copying temporary password.',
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
                              .read(academicRepositoryProvider)
                              .provisionSingleUser(
                                role: 'faculty',
                                schoolId: schoolId,
                                fullName: nameCtrl.text,
                                email: emailCtrl.text,
                                employeeId: empCtrl.text,
                                departmentId: deptId,
                                designation: desigCtrl.text,
                                temporaryPassword: pwdCtrl.text.trim(),
                              );
                          await Clipboard.setData(
                              ClipboardData(text: pwdCtrl.text.trim()));
                          ref.invalidate(facultyListProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Faculty added & temporary password copied.',
                              tone: CatalystToastTone.success,
                            );
                          }
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, 'Failed: $e',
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
    emailCtrl.dispose();
    empCtrl.dispose();
    desigCtrl.dispose();
    pwdCtrl.dispose();
  }

  Future<void> _editPermissions(FacultyMember f, String schoolId) async {
    final existing = await ref
        .read(academicRepositoryProvider)
        .fetchFacultyPermissions(f.id);
    if (!mounted) return;
    var tt = existing['can_manage_timetables'] == true;
    var att = existing['can_manage_attendance_exceptions'] == true;
    var ex = existing['can_manage_exams'] == true;
    var pub = existing['can_publish_results'] == true;
    var lv = existing['can_approve_leave'] == true;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Delegated Permissions',
      subtitle: '${f.profiles?['full_name'] ?? f.employeeId} (${f.employeeId})',
      width: 440,
      builder: (ctx, setPanel) {
        final c = ctx.clean;
        Widget toggleRow(
            String title, String sub, bool val, ValueChanged<bool> onChanged) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        sub,
                        style: TextStyle(fontSize: 11.5, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                CleanSwitch(value: val, onChanged: onChanged),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            toggleRow(
              'HOD / Timetable Management',
              'Edit schedules and department timetables',
              tt,
              (v) => setPanel(() => tt = v),
            ),
            Divider(height: 1, color: c.borderSubtle),
            toggleRow(
              'Attendance Corrections Override',
              'Approve late attendance unlock requests',
              att,
              (v) => setPanel(() => att = v),
            ),
            Divider(height: 1, color: c.borderSubtle),
            toggleRow(
              'Exam Controller (Validate Marks)',
              'Review and approve submitted marksheets',
              ex,
              (v) => setPanel(() => ex = v),
            ),
            Divider(height: 1, color: c.borderSubtle),
            toggleRow(
              'Publish Exam Results',
              'Lock and release final result grades',
              pub,
              (v) => setPanel(() => pub = v),
            ),
            Divider(height: 1, color: c.borderSubtle),
            toggleRow(
              'Approve Student Leave',
              'Review assigned class student leave requests',
              lv,
              (v) => setPanel(() => lv = v),
            ),
          ],
        );
      },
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
              'Confirm applying delegated permissions for ${f.profiles?['full_name'] ?? f.employeeId}.',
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
                label: 'Confirm & Save',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .updateFacultyPermissions(
                                schoolId: schoolId,
                                facultyId: f.id,
                                canManageTimetables: tt,
                                canManageAttendanceExceptions: att,
                                canManageExams: ex,
                                canPublishResults: pub,
                                canApproveLeave: lv,
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Faculty permissions updated.',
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
  }

  Future<void> _confirmToggleStatus(FacultyMember f) async {
    final nextVal = !f.isActive;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: nextVal ? 'Reactivate Faculty Account' : 'Suspend Faculty Account',
      subtitle: '${f.profiles?['full_name'] ?? f.employeeId} (${f.employeeId})',
      width: 420,
      builder: (ctx, _) {
        final c = ctx.clean;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: nextVal ? c.successBg : c.warningBg,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border:
                Border.all(color: nextVal ? c.successBorder : c.warningBorder),
          ),
          child: Text(
            nextVal
                ? 'Reactivating restores portal sign-in and teaching access for this faculty member.'
                : 'Suspending immediately prevents this faculty member from signing in without deleting records.',
            style: TextStyle(fontSize: 12.5, color: c.textPrimary),
          ),
        );
      },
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
                  ? 'Confirm reactivating ${f.employeeId}.'
                  : 'Confirm suspending ${f.employeeId}.',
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
                label: nextVal ? 'Confirm Reactivate' : 'Confirm Suspend',
                variant: nextVal
                    ? CleanButtonVariant.primary
                    : CleanButtonVariant.destructive,
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .setFacultyActiveStatus(
                                facultyId: f.id,
                                profileId: f.profileId,
                                isActive: nextVal,
                              );
                          ref.invalidate(facultyListProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              nextVal
                                  ? 'Faculty reactivated.'
                                  : 'Faculty suspended.',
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
  }

  Future<void> _confirmResetPassword(FacultyMember f) async {
    final passCtrl = TextEditingController(text: _randomTempPassword());
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Reset Faculty Password',
      subtitle: '${f.profiles?['full_name'] ?? f.employeeId} (${f.employeeId})',
      width: 420,
      builder: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: passCtrl,
            label: 'New Temporary Password (copied on confirm)',
          ),
        ],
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
              'Confirm forcing password reset for ${f.profiles?['full_name'] ?? f.employeeId}.',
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
                label: 'Confirm & Reset',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        if (passCtrl.text.trim().length < 8) return;
                        setPanel(() => saving = true);
                        final temp = passCtrl.text.trim();
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .resetUserPassword(
                                targetProfileId: f.profileId,
                                temporaryPassword: temp,
                              );
                          await Clipboard.setData(ClipboardData(text: temp));
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Password copied: $temp',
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
    passCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final facultyAsync = ref.watch(facultyListProvider);
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(facultyListProvider),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (_, constraints) {
                    final compact = constraints.maxWidth < 600;
                    final search = CleanSearchInput(
                      height: 36,
                      controller: _searchCtrl,
                      hint: 'Search faculty by name, ID, or department...',
                      onChanged: (v) =>
                          setState(() => _query = v.trim().toLowerCase()),
                    );
                    final addBtn = CleanButton(
                      label: 'Add Faculty',
                      icon: LucideIcons.userPlus,
                      size: CleanButtonSize.compact,
                      onPressed: () => _openCreateFaculty(schoolId),
                    );
                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          search,
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: addBtn,
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        SizedBox(width: 280, child: search),
                        const Spacer(),
                        addBtn,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                facultyAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: ShadSkeleton(height: 200),
                  ),
                  error: (e, _) => CatalystErrorState(
                    message: e.toString(),
                    onRetry: () => ref.invalidate(facultyListProvider),
                  ),
                  data: (list) {
                    final filtered = _query.isEmpty
                        ? list
                        : list.where((f) {
                            final name =
                                (f.profiles?['full_name'] ?? '').toString().toLowerCase();
                            final dept = (f.departments?['code'] ?? '')
                                .toString()
                                .toLowerCase();
                            return name.contains(_query) ||
                                f.employeeId.toLowerCase().contains(_query) ||
                                dept.contains(_query);
                          }).toList();

                    return CatalystDataTable<FacultyMember>(
                      items: filtered,
                      embedded: true,
                      pageSize: 10,
                      emptyTitle: 'No faculty members',
                      emptyMessage:
                          'Create faculty accounts or bulk import via CSV.',
                      columns: [
                        CatalystColumn(
                          label: 'Faculty',
                          sortValue: (f) =>
                              f.profiles?['full_name']?.toString() ??
                              f.employeeId,
                          cellBuilder: (_, f) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CatalystAvatar(
                                name: f.profiles?['full_name']?.toString() ??
                                    f.employeeId,
                                size: 30,
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  f.profiles?['full_name']?.toString() ??
                                      f.employeeId,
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
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  f.employeeId,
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
                          label: 'Role & Dept',
                          sortValue: (f) => f.designation,
                          cellBuilder: (_, f) => Text(
                            '${f.designation}${(f.departments?['code'] ?? '').toString().isNotEmpty ? ' • ${f.departments!['code']}' : ''}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                        CatalystColumn(
                          label: 'Status',
                          sortValue: (f) => f.isActive ? 'active' : 'suspended',
                          cellBuilder: (_, f) => CleanStatusBadge(
                            label: f.isActive ? 'Active' : 'Suspended',
                            tone: f.isActive
                                ? CleanStatusTone.success
                                : CleanStatusTone.danger,
                          ),
                        ),
                        CatalystColumn(
                          label: 'Actions',
                          numeric: true,
                          cellBuilder: (_, f) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _SmallSquareIconBtn(
                                icon: LucideIcons.slidersHorizontal,
                                tooltip: 'Delegated Permissions',
                                onTap: () => _editPermissions(f, schoolId),
                              ),
                              const SizedBox(width: 6),
                              _SmallSquareIconBtn(
                                icon: LucideIcons.keyRound,
                                tooltip: 'Reset Password',
                                onTap: () => _confirmResetPassword(f),
                              ),
                              const SizedBox(width: 6),
                              _SmallSquareIconBtn(
                                icon: f.isActive
                                    ? LucideIcons.ban
                                    : LucideIcons.rotateCcw,
                                tooltip: f.isActive
                                    ? 'Suspend Faculty'
                                    : 'Reactivate Faculty',
                                color: f.isActive ? c.destructive : c.success,
                                onTap: () => _confirmToggleStatus(f),
                              ),
                            ],
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, f) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  f.profiles?['full_name']?.toString() ??
                                      f.employeeId,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              CleanStatusBadge(
                                label: f.isActive ? 'Active' : 'Suspended',
                                tone: f.isActive
                                    ? CleanStatusTone.success
                                    : CleanStatusTone.danger,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${f.employeeId} • ${f.designation}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              CleanButton(
                                label: 'Permissions',
                                size: CleanButtonSize.compact,
                                variant: CleanButtonVariant.outline,
                                onPressed: () =>
                                    _editPermissions(f, schoolId),
                              ),
                              CleanButton(
                                label: 'Reset PWD',
                                size: CleanButtonSize.compact,
                                variant: CleanButtonVariant.outline,
                                onPressed: () => _confirmResetPassword(f),
                              ),
                              CleanButton(
                                label: f.isActive ? 'Suspend' : 'Reactivate',
                                size: CleanButtonSize.compact,
                                variant: f.isActive
                                    ? CleanButtonVariant.destructive
                                    : CleanButtonVariant.outline,
                                onPressed: () => _confirmToggleStatus(f),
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
}

class _BulkImportTab extends ConsumerStatefulWidget {
  const _BulkImportTab();

  @override
  ConsumerState<_BulkImportTab> createState() => _BulkImportTabState();
}

class _BulkImportTabState extends ConsumerState<_BulkImportTab> {
  final _csvCtrl = TextEditingController();
  String _targetType = 'students';
  String? _sectionId;
  bool _running = false;
  Map<String, dynamic>? _lastResult;

  @override
  void dispose() {
    _csvCtrl.dispose();
    super.dispose();
  }

  void _loadSampleTemplate() {
    if (_targetType == 'students') {
      _csvCtrl.text = 'full_name,pin_number,parent_name,parent_phone\n'
          'Aarav Sharma,26CSE001,Rajesh Sharma,+919876543210\n'
          'Diya Reddy,26CSE002,Suresh Reddy,+919876500002';
    } else {
      final depts = ref.read(departmentsProvider).value ?? [];
      final deptId = depts.isNotEmpty ? depts.first.id : '<department_uuid>';
      _csvCtrl.text =
          'full_name,email,employee_id,department_id,designation\n'
          'Dr. Kiran Rao,kiran.rao@college.edu,FAC101,$deptId,Associate Professor';
    }
  }

  List<Map<String, dynamic>> _parseCsv() {
    final lines = const LineSplitter()
        .convert(_csvCtrl.text)
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.length < 2) return [];
    final headers =
        lines.first.split(',').map((h) => h.trim().toLowerCase()).toList();
    final rows = <Map<String, dynamic>>[];
    for (var i = 1; i < lines.length; i++) {
      final cols = lines[i].split(',').map((v) => v.trim()).toList();
      final map = <String, dynamic>{};
      for (var c = 0; c < headers.length && c < cols.length; c++) {
        map[headers[c]] = cols[c];
      }
      rows.add(map);
    }
    return rows;
  }

  Future<void> _pickFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['csv', 'txt'],
    );
    if (file != null) {
      final bytes = await file.readAsBytes();
      _csvCtrl.text = utf8.decode(bytes, allowMalformed: true);
    }
  }

  Future<void> _runImport({required bool dryRun}) async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    final rows = _parseCsv();
    if (rows.isEmpty) {
      CatalystToast.show(context, 'Provide CSV header + at least 1 row.',
          tone: CatalystToastTone.warning);
      return;
    }
    if (!dryRun) {
      var confirmed = false;
      final ok = await showCleanStatefulSidePanel<bool>(
        context: context,
        title: 'Confirm Bulk CSV Import',
        subtitle: 'Creates live user accounts and credentials',
        width: 440,
        builder: (panelCtx, _) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: panelCtx.clean.canvasBackground,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(color: panelCtx.clean.borderLight),
          ),
          child: Text(
            'Ready to provision ${rows.length} $_targetType records from CSV.',
            style: TextStyle(fontSize: 13, color: panelCtx.clean.textPrimary),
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
                'Confirm committing ${rows.length} $_targetType rows to the live directory.',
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
                  onPressed: () => Navigator.of(panelCtx).pop(false),
                ),
                const SizedBox(width: 8),
                CleanButton(
                  label: 'Confirm & Commit',
                  size: CleanButtonSize.compact,
                  onPressed: confirmed
                      ? () => Navigator.of(panelCtx).pop(true)
                      : null,
                ),
              ],
            ),
          ],
        ),
      );
      if (ok != true) return;
    }

    final years = ref.read(academicYearsProvider).value ?? [];
    setState(() => _running = true);
    try {
      final result = await ref
          .read(academicRepositoryProvider)
          .bulkImportPreviewOrCommit(
            schoolId: schoolId,
            targetType: _targetType,
            rows: rows,
            dryRun: dryRun,
            sectionId: _sectionId,
            academicYearId: years.isNotEmpty ? years.first.id : null,
          );
      setState(() => _lastResult = result);
      if (!dryRun) {
        ref.invalidate(studentsListProvider);
        ref.invalidate(facultyListProvider);
        if (mounted) {
          CatalystToast.show(
            context,
            'Imported ${result['success'] ?? 0} rows (${result['errors'] ?? 0} errors).',
            tone: CatalystToastTone.success,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Import failed: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final sections = ref.watch(sectionsProvider).value ?? [];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CleanCard(
          padding: const EdgeInsets.all(16),
          title: 'Bulk CSV Import (Validate-Then-Commit)',
          subtitle:
              'Preview validation warnings before provisioning student or faculty accounts',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  SizedBox(
                    width: 210,
                    child: CleanDropdown<String>(
                      label: 'Import Target',
                      height: 38,
                      expandTrigger: true,
                      value: _targetType,
                      options: const [
                        CleanDropdownOption(
                            value: 'students', label: 'Students'),
                        CleanDropdownOption(value: 'faculty', label: 'Faculty'),
                      ],
                      onChanged: (v) => setState(() => _targetType = v),
                    ),
                  ),
                  if (_targetType == 'students' && sections.isNotEmpty)
                    SizedBox(
                      width: 230,
                      child: CleanDropdown<String?>(
                        label: 'Auto-Enroll Section',
                        height: 38,
                        expandTrigger: true,
                        value: _sectionId,
                        options: [
                          const CleanDropdownOption<String?>(
                              value: null, label: 'None'),
                          for (final s in sections)
                            CleanDropdownOption<String?>(
                                value: s.id, label: 'Section ${s.name}'),
                        ],
                        onChanged: (v) => setState(() => _sectionId = v),
                      ),
                    ),
                  CleanButton(
                    label: 'Pick CSV File',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: LucideIcons.upload,
                    onPressed: _pickFile,
                  ),
                  CleanButton(
                    label: 'Load Sample',
                    variant: CleanButtonVariant.ghost,
                    size: CleanButtonSize.compact,
                    icon: LucideIcons.fileSpreadsheet,
                    onPressed: _loadSampleTemplate,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              CatalystTextField(
                controller: _csvCtrl,
                label: _targetType == 'students'
                    ? 'CSV (headers: full_name,pin_number,parent_name,parent_phone)'
                    : 'CSV (headers: full_name,email,employee_id,department_id,designation)',
                minLines: 6,
                maxLines: 9,
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CleanButton(
                    label: 'Validate Preview',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    isLoading: _running,
                    onPressed: () => _runImport(dryRun: true),
                  ),
                  const SizedBox(width: 8),
                  CleanButton(
                    label: 'Commit Valid Rows',
                    size: CleanButtonSize.compact,
                    isLoading: _running,
                    onPressed: () => _runImport(dryRun: false),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_lastResult != null) ...[
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.all(16),
            title: 'Import Summary',
            subtitle:
                'Status: ${_lastResult!['status'] ?? 'done'} • Total: ${_lastResult!['total']} • Success: ${_lastResult!['success']} • Errors: ${_lastResult!['errors']}',
            trailing: (_lastResult!['error_details'] as List? ?? []).isNotEmpty
                ? CleanButton(
                    label: 'Copy Error Report',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    onPressed: () async {
                      final errs = (_lastResult!['error_details'] as List? ?? [])
                          .map((e) => 'Row ${e['row']}: ${e['error']}')
                          .join('\n');
                      await Clipboard.setData(ClipboardData(text: errs));
                      if (context.mounted) {
                        CatalystToast.show(context, 'Error report copied.',
                            tone: CatalystToastTone.info);
                      }
                    },
                  )
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((_lastResult!['error_details'] as List? ?? []).isEmpty)
                  Text(
                    'All parsed rows passed validation with zero errors.',
                    style: TextStyle(fontSize: 13, color: c.success),
                  )
                else
                  for (final err in (_lastResult!['error_details'] as List? ?? []))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'Row ${err['row']}: ${err['error']}',
                        style: TextStyle(fontSize: 12.5, color: c.destructive),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PromoteAndAuditTab extends ConsumerStatefulWidget {
  const _PromoteAndAuditTab();

  @override
  ConsumerState<_PromoteAndAuditTab> createState() =>
      _PromoteAndAuditTabState();
}

class _PromoteAndAuditTabState extends ConsumerState<_PromoteAndAuditTab> {
  String? _sourceClassId;
  String? _targetSectionId;
  Map<String, dynamic>? _dryRunResult;
  final Set<String> _holdBack = {};
  List<Map<String, dynamic>> _audits = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadAudits();
  }

  Future<void> _loadAudits() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    try {
      final rows = await ref
          .read(academicRepositoryProvider)
          .fetchSchoolAuditLogs(schoolId);
      if (mounted) setState(() => _audits = rows);
    } catch (_) {}
  }

  Future<void> _confirmPromotion(
    String sourceClassId,
    String targetSectionId,
    int promoteCount,
  ) async {
    var confirmed = false;
    var running = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Confirm Year-End Promotion',
      subtitle: 'Moves selected active students into the target section',
      width: 440,
      builder: (panelCtx, _) {
        final c = panelCtx.clean;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.warningBg,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(color: c.warningBorder),
          ),
          child: Text(
            '$promoteCount students will be promoted (${_holdBack.length} held back). This action writes new class enrollment rows and is logged in the audit trail.',
            style: TextStyle(fontSize: 12.5, color: c.textPrimary),
          ),
        );
      },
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
              'Confirm promoting $promoteCount students to target section.',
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
                    running ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm Promotion',
                size: CleanButtonSize.compact,
                isLoading: running,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => running = true);
                        try {
                          final res = await ref
                              .read(academicRepositoryProvider)
                              .promoteClass(
                                sourceClassId: sourceClassId,
                                targetSectionId: targetSectionId,
                                dryRun: false,
                                holdBackIds: _holdBack.toList(),
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Promoted ${res['promoted_count']} students.',
                              tone: CatalystToastTone.success,
                            );
                            setState(() => _dryRunResult = null);
                            _loadAudits();
                          }
                        } catch (e) {
                          setPanel(() => running = false);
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
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final classes = ref.watch(classesProvider).value ?? [];
    final sections = ref.watch(sectionsProvider).value ?? [];
    final candidates = (_dryRunResult?['candidates'] as List? ?? []);
    final promoteCount = candidates
        .where((item) => !_holdBack.contains(item['student_id']))
        .length;

    return RefreshIndicator(
      onRefresh: _loadAudits,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.all(16),
            title: 'Class Year-End Promotion',
            subtitle:
                'Preview eligible students, optionally hold back individuals, and promote cleanly',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (classes.isEmpty || sections.isEmpty)
                  Text(
                    'Create at least one source class and target section first.',
                    style: TextStyle(fontSize: 13, color: c.textMuted),
                  )
                else
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      SizedBox(
                        width: 240,
                        child: CleanDropdown<String>(
                          label: 'Source Class',
                          height: 38,
                          expandTrigger: true,
                          value: _sourceClassId ?? classes.first.id,
                          options: [
                            for (final cl in classes)
                              CleanDropdownOption(value: cl.id, label: cl.name),
                          ],
                          onChanged: (v) => setState(() => _sourceClassId = v),
                        ),
                      ),
                      SizedBox(
                        width: 240,
                        child: CleanDropdown<String>(
                          label: 'Target Section',
                          height: 38,
                          expandTrigger: true,
                          value: _targetSectionId ?? sections.first.id,
                          options: [
                            for (final sec in sections)
                              CleanDropdownOption(
                                  value: sec.id, label: 'Section ${sec.name}'),
                          ],
                          onChanged: (v) =>
                              setState(() => _targetSectionId = v),
                        ),
                      ),
                      CleanButton(
                        label: 'Preview Promotion',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        isLoading: _busy,
                        onPressed: () async {
                          setState(() => _busy = true);
                          try {
                            final res = await ref
                                .read(academicRepositoryProvider)
                                .promoteClass(
                                  sourceClassId:
                                      _sourceClassId ?? classes.first.id,
                                  targetSectionId:
                                      _targetSectionId ?? sections.first.id,
                                  dryRun: true,
                                );
                            setState(() {
                              _dryRunResult = res;
                              _holdBack.clear();
                            });
                          } finally {
                            if (mounted) setState(() => _busy = false);
                          }
                        },
                      ),
                    ],
                  ),
                if (_dryRunResult != null) ...[
                  const SizedBox(height: 14),
                  const ShadDivider(),
                  const SizedBox(height: 12),
                  Text(
                    'Candidates: ${candidates.length} ($promoteCount selected for promotion)',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final item in candidates)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: !_holdBack.contains(item['student_id']),
                      title: Text(
                        '${item['full_name']} (${item['pin_number']})',
                        style: TextStyle(fontSize: 13, color: c.textPrimary),
                      ),
                      subtitle: Text(
                        'Checked = Promote • Unchecked = Hold back',
                        style: TextStyle(fontSize: 11.5, color: c.textMuted),
                      ),
                      onChanged: (promote) {
                        setState(() {
                          if (promote == true) {
                            _holdBack.remove(item['student_id']);
                          } else {
                            _holdBack.add(item['student_id'].toString());
                          }
                        });
                      },
                    ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: CleanButton(
                      label: 'Review & Promote',
                      size: CleanButtonSize.compact,
                      onPressed: () => _confirmPromotion(
                        _sourceClassId ?? classes.first.id,
                        _targetSectionId ?? sections.first.id,
                        promoteCount,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'School Audit Trail',
            subtitle: 'Immutable log of sensitive administrative actions',
            trailing: CleanButton(
              label: 'Refresh',
              variant: CleanButtonVariant.outline,
              size: CleanButtonSize.compact,
              icon: LucideIcons.refreshCw,
              onPressed: _loadAudits,
            ),
            child: CatalystDataTable<Map<String, dynamic>>(
              items: _audits,
              embedded: true,
              pageSize: 8,
              emptyTitle: 'No recent audit events',
              emptyMessage: 'Sensitive admin & academic changes are logged here.',
              columns: [
                CatalystColumn(
                  label: 'Action',
                  sortValue: (a) => (a['action'] ?? '').toString(),
                  cellBuilder: (_, a) => CleanStatusBadge(
                    label: (a['action'] ?? 'EVENT').toString(),
                    tone: CleanStatusTone.neutral,
                  ),
                ),
                CatalystColumn(
                  label: 'Entity',
                  sortValue: (a) => (a['entity'] ?? '').toString(),
                  cellBuilder: (_, a) => Text(
                    '${a['entity'] ?? '-'}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                CatalystColumn(
                  label: 'Role',
                  sortValue: (a) => (a['actor_role'] ?? 'system').toString(),
                  cellBuilder: (_, a) => Text(
                    (a['actor_role'] ?? 'system').toString(),
                    style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                  ),
                ),
                CatalystColumn(
                  label: 'Date',
                  numeric: true,
                  sortValue: (a) => (a['created_at'] ?? '').toString(),
                  cellBuilder: (_, a) => Text(
                    (a['created_at'] ?? '').toString().split('T').first,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: c.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
              mobileCardBuilder: (_, a) => Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${a['action']} on ${a['entity']}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          a['actor_role']?.toString() ?? 'system',
                          style:
                              TextStyle(fontSize: 12, color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    (a['created_at'] ?? '').toString().split('T').first,
                    style: TextStyle(
                      fontSize: 12,
                      color: c.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CrossSchoolRequestsTab extends ConsumerStatefulWidget {
  const _CrossSchoolRequestsTab();

  @override
  ConsumerState<_CrossSchoolRequestsTab> createState() =>
      _CrossSchoolRequestsTabState();
}

class _CrossSchoolRequestsTabState
    extends ConsumerState<_CrossSchoolRequestsTab> {
  Future<void> _openCreateRequestPanel(String schoolId) async {
    final schools = (ref.read(activeSchoolsProvider).value ?? [])
        .where((s) => s['id']?.toString() != schoolId)
        .toList();
    final students = ref.read(studentsListProvider).value ?? [];
    final faculty = ref.read(facultyListProvider).value ?? [];
    final terms = ref.read(termsProvider).value ?? [];
    final subjects = ref.read(subjectsProvider).value ?? [];

    if (schools.isEmpty) {
      CatalystToast.show(
        context,
        'No other active schools exist yet for cross-school workflows.',
        tone: CatalystToastTone.warning,
      );
      return;
    }

    var reqType = 'student_transfer';
    var targetSchoolId = schools.first['id'].toString();
    var studentId = students.isNotEmpty ? students.first.id : null;
    var facultyId = faculty.isNotEmpty ? faculty.first.id : null;
    var subjectId = subjects.isNotEmpty ? subjects.first.id : null;
    var termId = terms.isNotEmpty ? terms.first.id : null;
    final reasonCtrl = TextEditingController();
    var saving = false;
    var confirmed = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'New Cross-School Request',
      subtitle: 'Student transfer, dual-school teaching, or open elective',
      width: 480,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Request Type',
            height: 40,
            expandTrigger: true,
            value: reqType,
            options: const [
              CleanDropdownOption(
                  value: 'student_transfer', label: 'Student School Transfer'),
              CleanDropdownOption(
                  value: 'faculty_dual_teaching',
                  label: 'Faculty Dual-School Teaching'),
              CleanDropdownOption(
                  value: 'open_elective', label: 'Open Elective Sharing'),
            ],
            onChanged: (v) => setPanel(() => reqType = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Target School',
            height: 40,
            expandTrigger: true,
            value: targetSchoolId,
            options: [
              for (final s in schools)
                CleanDropdownOption(
                  value: s['id'].toString(),
                  label: '${s['name']} (${s['code'].toString().toUpperCase()})',
                ),
            ],
            onChanged: (v) => setPanel(() => targetSchoolId = v),
          ),
          if (reqType != 'faculty_dual_teaching' && students.isNotEmpty) ...[
            const SizedBox(height: 12),
            CleanDropdown<String>(
              label: 'Student',
              height: 40,
              expandTrigger: true,
              value: studentId ?? students.first.id,
              options: [
                for (final st in students)
                  CleanDropdownOption(
                    value: st.id,
                    label:
                        '${st.pinNumber} • ${st.profiles?['full_name'] ?? 'Student'}',
                  ),
              ],
              onChanged: (v) => setPanel(() => studentId = v),
            ),
          ],
          if (reqType == 'faculty_dual_teaching' && faculty.isNotEmpty) ...[
            const SizedBox(height: 12),
            CleanDropdown<String>(
              label: 'Faculty Member',
              height: 40,
              expandTrigger: true,
              value: facultyId ?? faculty.first.id,
              options: [
                for (final f in faculty)
                  CleanDropdownOption(
                    value: f.id,
                    label:
                        '${f.employeeId} • ${f.profiles?['full_name'] ?? 'Faculty'}',
                  ),
              ],
              onChanged: (v) => setPanel(() => facultyId = v),
            ),
          ],
          if (reqType != 'student_transfer' && subjects.isNotEmpty) ...[
            const SizedBox(height: 12),
            CleanDropdown<String>(
              label: 'Subject (optional)',
              height: 40,
              expandTrigger: true,
              value: subjectId ?? subjects.first.id,
              options: [
                for (final sub in subjects)
                  CleanDropdownOption(
                    value: sub.id,
                    label: '${sub.code} • ${sub.name}',
                  ),
              ],
              onChanged: (v) => setPanel(() => subjectId = v),
            ),
          ],
          if (terms.isNotEmpty) ...[
            const SizedBox(height: 12),
            CleanDropdown<String>(
              label: 'Term',
              height: 40,
              expandTrigger: true,
              value: termId ?? terms.first.id,
              options: [
                for (final t in terms)
                  CleanDropdownOption(value: t.id, label: t.name),
              ],
              onChanged: (v) => setPanel(() => termId = v),
            ),
          ],
          const SizedBox(height: 12),
          CatalystTextField(
            controller: reasonCtrl,
            label: 'Justification / Academic Reason',
            minLines: 3,
            maxLines: 4,
          ),
        ],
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
              'Confirm submitting this cross-school request for approval.',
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
                onPressed: () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Submit Request',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed && !saving
                    ? () async {
                        if (reasonCtrl.text.trim().isEmpty) {
                          CatalystToast.show(
                            panelCtx,
                            'Please enter an academic reason.',
                            tone: CatalystToastTone.warning,
                          );
                          return;
                        }
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .createCrossSchoolRequest(
                                requestType: reqType,
                                sourceSchoolId: schoolId,
                                targetSchoolId: targetSchoolId,
                                reason: reasonCtrl.text,
                                studentId: reqType != 'faculty_dual_teaching'
                                    ? studentId
                                    : null,
                                facultyId: reqType == 'faculty_dual_teaching'
                                    ? facultyId
                                    : null,
                                targetSubjectId:
                                    reqType != 'student_transfer' ? subjectId : null,
                                termId: termId,
                              );
                          ref.invalidate(crossSchoolRequestsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Cross-school request submitted.',
                              tone: CatalystToastTone.success,
                            );
                          }
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (panelCtx.mounted) {
                            CatalystToast.show(panelCtx, 'Error: $e',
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
    reasonCtrl.dispose();
  }

  Future<void> _decideRequest(
      Map<String, dynamic> req, String decision) async {
    final noteCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: decision == 'approve'
          ? 'Approve Cross-School Request'
          : 'Reject Cross-School Request',
      subtitle: (req['request_type'] ?? '').toString().replaceAll('_', ' '),
      width: 440,
      builder: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            req['reason']?.toString() ?? '',
            style: TextStyle(fontSize: 13, color: ctx.clean.textSecondary),
          ),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: noteCtrl,
            label: 'Decision Note (optional)',
            minLines: 2,
            maxLines: 3,
          ),
        ],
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
              'Confirm ${decision == 'approve' ? 'approving' : 'rejecting'} this cross-school request.',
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
                onPressed: () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: decision == 'approve' ? 'Approve' : 'Reject',
                variant: decision == 'reject'
                    ? CleanButtonVariant.destructive
                    : CleanButtonVariant.primary,
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed && !saving
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .decideCrossSchoolRequest(
                                requestId: req['id'].toString(),
                                decision: decision,
                                note: noteCtrl.text,
                              );
                          ref.invalidate(crossSchoolRequestsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Decision recorded.',
                              tone: CatalystToastTone.success,
                            );
                          }
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (panelCtx.mounted) {
                            CatalystToast.show(panelCtx, 'Error: $e',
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
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final reqsAsync = ref.watch(crossSchoolRequestsProvider);
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(crossSchoolRequestsProvider),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Cross-School Workflows',
            subtitle:
                'Student transfers, dual-school faculty assignments & open electives across college schools',
            trailing: CleanButton(
              label: 'New Request',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openCreateRequestPanel(schoolId),
            ),
            child: reqsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: ShadSkeleton(height: 150),
              ),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(crossSchoolRequestsProvider),
              ),
              data: (items) => CatalystDataTable<Map<String, dynamic>>(
                items: items,
                embedded: true,
                pageSize: 10,
                emptyTitle: 'No cross-school requests',
                emptyMessage:
                    'Submit a transfer, dual-teaching, or open elective request when coordinating across schools.',
                columns: [
                  CatalystColumn(
                    label: 'Type',
                    cellBuilder: (_, r) => Text(
                      (r['request_type'] ?? '')
                          .toString()
                          .replaceAll('_', ' ')
                          .toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Route',
                    cellBuilder: (_, r) {
                      final src = (r['source_school'] as Map?)?['code'] ?? '?';
                      final dst = (r['target_school'] as Map?)?['code'] ?? '?';
                      return Text(
                        '${src.toString().toUpperCase()} -> ${dst.toString().toUpperCase()}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: c.textSecondary,
                        ),
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Subject / Person',
                    cellBuilder: (_, r) {
                      final st = r['students'] as Map?;
                      final fac = r['faculty'] as Map?;
                      final sub = r['subjects'] as Map?;
                      final label = st != null
                          ? '${st['pin_number'] ?? ''} ${(st['profiles'] as Map?)?['full_name'] ?? ''}'
                          : fac != null
                              ? '${fac['employee_id'] ?? ''} ${(fac['profiles'] as Map?)?['full_name'] ?? ''}'
                              : '${sub?['code'] ?? ''} ${sub?['name'] ?? ''}';
                      return Text(
                        label.trim().isEmpty ? (r['reason'] ?? '').toString() : label.trim(),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: c.textPrimary),
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Status',
                    cellBuilder: (_, r) {
                      final st = r['status']?.toString() ?? 'pending';
                      return CleanStatusBadge(
                        label: st.replaceAll('_', ' ').toUpperCase(),
                        tone: st == 'approved'
                            ? CleanStatusTone.success
                            : st == 'rejected'
                                ? CleanStatusTone.danger
                                : CleanStatusTone.warning,
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Actions',
                    numeric: true,
                    cellBuilder: (_, r) {
                      final st = r['status']?.toString() ?? 'pending';
                      if (st == 'approved' || st == 'rejected') {
                        return const SizedBox.shrink();
                      }
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CleanButton(
                            label: 'Approve',
                            variant: CleanButtonVariant.successOutline,
                            icon: LucideIcons.check,
                            size: CleanButtonSize.compact,
                            onPressed: () => _decideRequest(r, 'approve'),
                          ),
                          const SizedBox(width: 6),
                          CleanButton(
                            label: 'Reject',
                            variant: CleanButtonVariant.destructiveOutline,
                            icon: LucideIcons.x,
                            size: CleanButtonSize.compact,
                            onPressed: () => _decideRequest(r, 'reject'),
                          ),
                        ],
                      );
                    },
                  ),
                ],
                mobileCardBuilder: (_, r) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (r['request_type'] ?? '').toString().replaceAll('_', ' '),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      r['reason']?.toString() ?? '',
                      style: TextStyle(fontSize: 12.5, color: c.textSecondary),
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

class _SmallSquareIconBtn extends StatelessWidget {
  const _SmallSquareIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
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
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              border: Border.all(color: c.borderLight),
            ),
            child: Icon(icon, size: 14, color: color ?? c.textSecondary),
          ),
        ),
      ),
    );
  }
}
