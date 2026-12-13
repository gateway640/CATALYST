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

class _PeopleManagementScreenState
    extends ConsumerState<PeopleManagementScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 5, vsync: this, initialIndex: widget.initialTab);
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

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateStudent(String collegeId) async {
    final sections = ref.read(sectionsProvider).value ?? [];
    final years = ref.read(academicYearsProvider).value ?? [];
    final nameCtrl = TextEditingController();
    final pinCtrl = TextEditingController();
    final parentCtrl = TextEditingController();
    final parentPhoneCtrl = TextEditingController();
    final pwdCtrl = TextEditingController(text: _randomTempPassword());
    var secId = sections.isNotEmpty ? sections.first.id : null;
    final ayId = years.isNotEmpty ? years.first.id : null;
    var saving = false;

    await showCatalystDialog<void>(
      context: context,
      title: 'Enroll Student',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CatalystTextField(controller: nameCtrl, label: 'Full Name'),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(
                  controller: pinCtrl, label: 'PIN Number (unique per college)'),
              const SizedBox(height: CatalystSpacing.s12),
              if (sections.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  initialValue: secId,
                  decoration: const InputDecoration(labelText: 'Initial Section'),
                  items: sections
                      .map((s) => DropdownMenuItem(
                          value: s.id, child: Text('Section ${s.name}')))
                      .toList(),
                  onChanged: (v) => setD(() => secId = v),
                ),
                const SizedBox(height: CatalystSpacing.s12),
              ],
              Row(
                children: [
                  Expanded(
                    child: CatalystTextField(
                        controller: parentCtrl, label: 'Guardian Name'),
                  ),
                  const SizedBox(width: CatalystSpacing.s12),
                  Expanded(
                    child: CatalystTextField(
                        controller: parentPhoneCtrl, label: 'Guardian Phone'),
                  ),
                ],
              ),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(
                  controller: pwdCtrl, label: 'Temporary Password'),
              const SizedBox(height: CatalystSpacing.s16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CatalystButton(
                    label: 'Cancel',
                    variant: CatalystButtonVariant.ghost,
                    onPressed: () => Navigator.pop(ctx),
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  CatalystButton(
                    label: 'Create Student',
                    isLoading: saving,
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty ||
                          pinCtrl.text.trim().isEmpty) {
                        return;
                      }
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(academicRepositoryProvider)
                            .provisionSingleUser(
                              role: 'student',
                              collegeId: collegeId,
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
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Student created & temporary password copied.',
                            tone: CatalystToastTone.success,
                          );
                        }
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, 'Error: $e',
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
      ),
    );
  }

  Future<void> _openStudentDetail(StudentRecord s) async {
    final sections = ref.read(sectionsProvider).value ?? [];
    final collegeName =
        ref.read(collegeProfileProvider).value?['name']?.toString() ??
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

    await showCatalystDialog<void>(
      context: context,
      maxWidth: 660,
      title: '${s.profiles?['full_name'] ?? 'Student'} — ${s.pinNumber}',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile & Guardian Details',
                  style: Theme.of(ctx).textTheme.titleSmall),
              const SizedBox(height: CatalystSpacing.s8),
              CatalystTextField(controller: editNameCtrl, label: 'Full Name'),
              const SizedBox(height: CatalystSpacing.s8),
              Row(
                children: [
                  Expanded(
                    child: CatalystTextField(
                        controller: editParentCtrl, label: 'Guardian Name'),
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  Expanded(
                    child: CatalystTextField(
                        controller: editParentPhoneCtrl,
                        label: 'Guardian Phone'),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Student Active Account'),
                value: activeState,
                onChanged: (v) => setD(() => activeState = v),
              ),
              CatalystButton(
                label: 'Save Profile Changes',
                size: CatalystButtonSize.compact,
                onPressed: () async {
                  await repo.updateStudentProfile(
                    studentId: s.id,
                    profileId: s.profileId,
                    fullName: editNameCtrl.text,
                    parentName: editParentCtrl.text,
                    parentPhone: editParentPhoneCtrl.text,
                    isActive: activeState,
                  );
                  ref.invalidate(studentsListProvider);
                  if (ctx.mounted) {
                    CatalystToast.show(ctx, 'Student updated.',
                        tone: CatalystToastTone.success);
                  }
                },
              ),
              const Divider(height: CatalystSpacing.s24),
              Text('Enrollment History & Transfer',
                  style: Theme.of(ctx).textTheme.titleSmall),
              const SizedBox(height: CatalystSpacing.s4),
              if (enrollments.isEmpty)
                const Text('No active class enrollment recorded yet.')
              else
                ...enrollments.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: CatalystSpacing.s4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${e['sections']?['classes']?['name'] ?? 'Class'} — Sec ${e['sections']?['name'] ?? ''} (${e['academic_years']?['name'] ?? ''})',
                          ),
                          CatalystBadge(
                            label: e['status'].toString(),
                            tone: e['status'] == 'active'
                                ? CatalystBadgeTone.success
                                : CatalystBadgeTone.neutral,
                          ),
                        ],
                      ),
                    )),
              if (sections.isNotEmpty) ...[
                const SizedBox(height: CatalystSpacing.s8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: targetSec,
                        decoration:
                            const InputDecoration(labelText: 'Transfer Section'),
                        items: sections
                            .map((sec) => DropdownMenuItem(
                                value: sec.id,
                                child: Text('Section ${sec.name}')))
                            .toList(),
                        onChanged: (v) => setD(() => targetSec = v),
                      ),
                    ),
                    const SizedBox(width: CatalystSpacing.s8),
                    CatalystButton(
                      label: 'Transfer',
                      size: CatalystButtonSize.compact,
                      onPressed: () async {
                        if (targetSec == null) return;
                        await repo.transferStudent(
                          studentId: s.id,
                          targetSectionId: targetSec!,
                          reason: reasonCtrl.text,
                        );
                        if (ctx.mounted) {
                          CatalystToast.show(ctx, 'Student transferred.',
                              tone: CatalystToastTone.success);
                        }
                      },
                    ),
                  ],
                ),
              ],
              const Divider(height: CatalystSpacing.s24),
              Wrap(
                spacing: CatalystSpacing.s8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Student Documents (${docs.length})',
                      style: Theme.of(ctx).textTheme.titleSmall),
                  CatalystButton(
                    label: 'Upload Document',
                    size: CatalystButtonSize.compact,
                    variant: CatalystButtonVariant.secondary,
                    icon: LucideIcons.upload,
                    onPressed: () async {
                      final f = await FilePicker.pickFile();
                      if (f == null) return;
                      final bytes = await f.readAsBytes();
                      await repo.uploadStudentDocument(
                        collegeId: s.collegeId,
                        studentId: s.id,
                        title: f.name,
                        documentType: 'academic_record',
                        bytes: bytes,
                        fileName: f.name,
                      );
                      docs = await repo.fetchStudentDocuments(s.id);
                      setD(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: CatalystSpacing.s8),
              ...docs.map((d) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(d['title']?.toString() ?? 'Document'),
                    subtitle: Text(d['verified'] == true
                        ? 'Verified'
                        : 'Pending verification'),
                    trailing: Wrap(
                      spacing: CatalystSpacing.s4,
                      children: [
                        CatalystButton(
                          label: d['verified'] == true ? 'Verified' : 'Verify',
                          size: CatalystButtonSize.compact,
                          variant: CatalystButtonVariant.ghost,
                          onPressed: () async {
                            await repo.verifyStudentDocument(
                                d['id'].toString(), !(d['verified'] == true));
                            docs = await repo.fetchStudentDocuments(s.id);
                            setD(() {});
                          },
                        ),
                        IconButton(
                          icon: const Icon(LucideIcons.externalLink, size: 16),
                          onPressed: () async {
                            final url = await repo.getStudentDocumentSignedUrl(
                                d['storage_path'].toString());
                            await launchUrl(Uri.parse(url));
                          },
                        ),
                      ],
                    ),
                  )),
              const Divider(height: CatalystSpacing.s20),
              Wrap(
                spacing: CatalystSpacing.s8,
                runSpacing: CatalystSpacing.s8,
                children: [
                  CatalystButton(
                    label: 'Download ID Card PDF',
                    variant: CatalystButtonVariant.secondary,
                    size: CatalystButtonSize.compact,
                    icon: LucideIcons.idCard,
                    onPressed: () async {
                      final bytes =
                          await CatalystPdfService.buildStudentIdCardPdf(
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
                  CatalystButton(
                    label: 'Reset Password',
                    variant: CatalystButtonVariant.ghost,
                    size: CatalystButtonSize.compact,
                    onPressed: () async {
                      final temp = _randomTempPassword();
                      await repo.resetUserPassword(
                        targetProfileId: s.profileId,
                        temporaryPassword: temp,
                      );
                      await Clipboard.setData(ClipboardData(text: temp));
                      if (ctx.mounted) {
                        CatalystToast.show(
                          ctx,
                          'Temporary password copied: $temp',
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
      ),
      actions: [
        CatalystButton(
          label: 'Close',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    final studentsAsync = ref.watch(studentsListProvider);
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          runSpacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 320,
              child: CatalystTextField(
                controller: _searchCtrl,
                label: 'Filter students',
                hint: 'Name or PIN...',
                prefixIcon: LucideIcons.search,
                onChanged: (_) => setState(() {}),
              ),
            ),
            Wrap(
              spacing: CatalystSpacing.s8,
              children: [
                if (studentsAsync.hasValue && studentsAsync.value!.isNotEmpty)
                  CatalystButton(
                    label: 'Copy CSV',
                    variant: CatalystButtonVariant.secondary,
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
                CatalystButton(
                  label: 'Add Student',
                  icon: LucideIcons.userPlus,
                  onPressed: () => _openCreateStudent(collegeId),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        studentsAsync.when(
          loading: () =>
              const CatalystLoadingState(message: 'Loading student directory...'),
          error: (e, _) => CatalystErrorState(
            message: e.toString(),
            onRetry: () => ref.invalidate(studentsListProvider),
          ),
          data: (list) {
            final q = _searchCtrl.text.trim().toLowerCase();
            final filtered = q.isEmpty
                ? list
                : list
                    .where((s) =>
                        s.pinNumber.toLowerCase().contains(q) ||
                        (s.profiles?['full_name']?.toString() ?? '')
                            .toLowerCase()
                            .contains(q))
                    .toList();

            if (filtered.isEmpty) {
              return const CatalystEmptyState(
                icon: LucideIcons.graduationCap,
                title: 'No matching students',
                message: 'Enroll students individually or via Bulk CSV Import.',
              );
            }

            return Column(
              children: filtered
                  .map((s) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: CatalystSpacing.s8),
                        child: CatalystCard(
                          onTap: () => _openStudentDetail(s),
                          child: Wrap(
                            spacing: CatalystSpacing.s12,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.profiles?['full_name']?.toString() ??
                                        'Student',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    'PIN: ${s.pinNumber}  |  Guardian: ${s.parentName ?? '-'}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: CatalystSpacing.s8,
                                children: [
                                  CatalystBadge(
                                    label: s.isActive ? 'active' : 'inactive',
                                    tone: s.isActive
                                        ? CatalystBadgeTone.success
                                        : CatalystBadgeTone.neutral,
                                  ),
                                  const Icon(LucideIcons.chevronRight, size: 16),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _FacultyPermissionsTab extends ConsumerWidget {
  const _FacultyPermissionsTab();

  Future<void> _openCreateFaculty(
      BuildContext context, WidgetRef ref, String collegeId) async {
    final depts = ref.read(departmentsProvider).value ?? [];
    if (depts.isEmpty) {
      CatalystToast.show(context, 'Create a department first.',
          tone: CatalystToastTone.warning);
      return;
    }
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final empCtrl = TextEditingController();
    final desigCtrl = TextEditingController(text: 'Assistant Professor');
    final pwdCtrl = TextEditingController(text: _randomTempPassword());
    var deptId = depts.first.id;
    var saving = false;

    await showCatalystDialog<void>(
      context: context,
      title: 'Add Faculty Member',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CatalystTextField(controller: nameCtrl, label: 'Full Name'),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(controller: emailCtrl, label: 'Work Email'),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(controller: empCtrl, label: 'Employee ID'),
              const SizedBox(height: CatalystSpacing.s12),
              DropdownButtonFormField<String>(
                initialValue: deptId,
                decoration: const InputDecoration(labelText: 'Department'),
                items: depts
                    .map((d) => DropdownMenuItem(value: d.id, child: Text(d.name)))
                    .toList(),
                onChanged: (v) => setD(() => deptId = v ?? deptId),
              ),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(controller: desigCtrl, label: 'Designation'),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(
                  controller: pwdCtrl, label: 'Temporary Password'),
              const SizedBox(height: CatalystSpacing.s16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CatalystButton(
                      label: 'Cancel',
                      variant: CatalystButtonVariant.ghost,
                      onPressed: () => Navigator.pop(ctx)),
                  const SizedBox(width: CatalystSpacing.s8),
                  CatalystButton(
                    label: 'Create Faculty',
                    isLoading: saving,
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty ||
                          emailCtrl.text.trim().isEmpty ||
                          empCtrl.text.trim().isEmpty) {
                        return;
                      }
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(academicRepositoryProvider)
                            .provisionSingleUser(
                              role: 'faculty',
                              collegeId: collegeId,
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
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          CatalystToast.show(
                            context,
                            'Faculty added & temporary password copied.',
                            tone: CatalystToastTone.success,
                          );
                        }
                      } catch (e) {
                        setD(() => saving = false);
                        if (context.mounted) {
                          CatalystToast.show(context, 'Failed: $e',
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
      ),
    );
  }

  Future<void> _editPermissions(BuildContext context, WidgetRef ref,
      FacultyMember f, String collegeId) async {
    final existing = await ref
        .read(academicRepositoryProvider)
        .fetchFacultyPermissions(f.id);
    if (!context.mounted) return;
    var tt = existing['can_manage_timetables'] == true;
    var att = existing['can_manage_attendance_exceptions'] == true;
    var ex = existing['can_manage_exams'] == true;
    var pub = existing['can_publish_results'] == true;
    var lv = existing['can_approve_leave'] == true;

    final ok = await showCatalystDialog<bool>(
      context: context,
      title:
          'Delegated Permissions — ${f.profiles?['full_name'] ?? f.employeeId}',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('HOD / Timetable Management'),
              value: tt,
              onChanged: (v) => setD(() => tt = v),
            ),
            SwitchListTile(
              title: const Text('Attendance Corrections Override'),
              value: att,
              onChanged: (v) => setD(() => att = v),
            ),
            SwitchListTile(
              title: const Text('Exam Controller (Validate Marks)'),
              value: ex,
              onChanged: (v) => setD(() => ex = v),
            ),
            SwitchListTile(
              title: const Text('Publish Exam Results'),
              value: pub,
              onChanged: (v) => setD(() => pub = v),
            ),
            SwitchListTile(
              title: const Text('Approve Student Leave'),
              value: lv,
              onChanged: (v) => setD(() => lv = v),
            ),
          ],
        ),
      ),
      actions: [
        CatalystButton(
            label: 'Cancel',
            variant: CatalystButtonVariant.ghost,
            onPressed: () => Navigator.pop(context, false)),
        CatalystButton(
            label: 'Save Permissions',
            onPressed: () => Navigator.pop(context, true)),
      ],
    );
    if (ok == true) {
      await ref.read(academicRepositoryProvider).updateFacultyPermissions(
            collegeId: collegeId,
            facultyId: f.id,
            canManageTimetables: tt,
            canManageAttendanceExceptions: att,
            canManageExams: ex,
            canPublishResults: pub,
            canApproveLeave: lv,
          );
      if (context.mounted) {
        CatalystToast.show(context, 'Faculty permissions updated.',
            tone: CatalystToastTone.success);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collegeId = ref.watch(collegeIdProvider);
    final facultyAsync = ref.watch(facultyListProvider);
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Faculty & Delegated Roles',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'Add Faculty',
              icon: LucideIcons.userPlus,
              onPressed: () => _openCreateFaculty(context, ref, collegeId),
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        facultyAsync.when(
          loading: () =>
              const CatalystLoadingState(message: 'Loading faculty...'),
          error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(facultyListProvider)),
          data: (list) => list.isEmpty
              ? const CatalystEmptyState(
                  icon: LucideIcons.users,
                  title: 'No faculty members',
                  message: 'Create faculty accounts or bulk import via CSV.',
                )
              : Column(
                  children: list
                      .map((f) => Padding(
                            padding: const EdgeInsets.only(
                                bottom: CatalystSpacing.s8),
                            child: CatalystCard(
                              child: Wrap(
                                spacing: CatalystSpacing.s12,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        f.profiles?['full_name']?.toString() ??
                                            f.employeeId,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      Text(
                                        '${f.employeeId}  |  ${f.designation}  |  ${f.departments?['code'] ?? ''}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                  Wrap(
                                    spacing: CatalystSpacing.s8,
                                    children: [
                                      CatalystBadge(
                                        label: f.isActive ? 'active' : 'suspended',
                                        tone: f.isActive
                                            ? CatalystBadgeTone.success
                                            : CatalystBadgeTone.danger,
                                      ),
                                      CatalystButton(
                                        label: 'Permissions',
                                        variant: CatalystButtonVariant.secondary,
                                        size: CatalystButtonSize.compact,
                                        onPressed: () => _editPermissions(
                                            context, ref, f, collegeId),
                                      ),
                                      CatalystButton(
                                        label: f.isActive
                                            ? 'Deactivate'
                                            : 'Reactivate',
                                        variant: CatalystButtonVariant.ghost,
                                        size: CatalystButtonSize.compact,
                                        onPressed: () async {
                                          await ref
                                              .read(academicRepositoryProvider)
                                              .setFacultyActiveStatus(
                                                facultyId: f.id,
                                                profileId: f.profileId,
                                                isActive: !f.isActive,
                                              );
                                          ref.invalidate(facultyListProvider);
                                        },
                                      ),
                                      CatalystButton(
                                        label: 'Reset PWD',
                                        variant: CatalystButtonVariant.ghost,
                                        size: CatalystButtonSize.compact,
                                        onPressed: () async {
                                          final temp = _randomTempPassword();
                                          await ref
                                              .read(academicRepositoryProvider)
                                              .resetUserPassword(
                                                targetProfileId: f.profileId,
                                                temporaryPassword: temp,
                                              );
                                          await Clipboard.setData(
                                              ClipboardData(text: temp));
                                          if (context.mounted) {
                                            CatalystToast.show(
                                              context,
                                              'Password copied: $temp',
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
                          ))
                      .toList(),
                ),
        ),
      ],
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
      _csvCtrl.text =
          'full_name,pin_number,parent_name,parent_phone\n'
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    final rows = _parseCsv();
    if (rows.isEmpty) {
      CatalystToast.show(context, 'Provide CSV header + at least 1 row.',
          tone: CatalystToastTone.warning);
      return;
    }
    final years = ref.read(academicYearsProvider).value ?? [];
    setState(() => _running = true);
    try {
      final result = await ref
          .read(academicRepositoryProvider)
          .bulkImportPreviewOrCommit(
            collegeId: collegeId,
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
    final sections = ref.watch(sectionsProvider).value ?? [];
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Text('Bulk CSV Import (Validate-Then-Commit)',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: CatalystSpacing.s12),
        Wrap(
          spacing: CatalystSpacing.s12,
          runSpacing: CatalystSpacing.s12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<String>(
                initialValue: _targetType,
                decoration: const InputDecoration(labelText: 'Import Target'),
                items: const [
                  DropdownMenuItem(value: 'students', child: Text('Students')),
                  DropdownMenuItem(value: 'faculty', child: Text('Faculty')),
                ],
                onChanged: (v) =>
                    setState(() => _targetType = v ?? 'students'),
              ),
            ),
            if (_targetType == 'students' && sections.isNotEmpty)
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<String?>(
                  initialValue: _sectionId,
                  decoration: const InputDecoration(
                      labelText: 'Auto-Enroll Section (optional)'),
                  items: [
                    const DropdownMenuItem<String?>(
                        value: null, child: Text('None')),
                    ...sections.map((s) => DropdownMenuItem<String?>(
                        value: s.id, child: Text('Section ${s.name}'))),
                  ],
                  onChanged: (v) => setState(() => _sectionId = v),
                ),
              ),
            CatalystButton(
              label: 'Pick CSV File',
              variant: CatalystButtonVariant.secondary,
              icon: LucideIcons.upload,
              onPressed: _pickFile,
            ),
            CatalystButton(
              label: 'Load Sample Template',
              variant: CatalystButtonVariant.ghost,
              icon: LucideIcons.fileSpreadsheet,
              onPressed: _loadSampleTemplate,
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s12),
        CatalystTextField(
          controller: _csvCtrl,
          label: _targetType == 'students'
              ? 'CSV (headers: full_name,pin_number,parent_name,parent_phone)'
              : 'CSV (headers: full_name,email,employee_id,department_id,designation)',
          maxLines: 7,
        ),
        const SizedBox(height: CatalystSpacing.s12),
        Wrap(
          spacing: CatalystSpacing.s12,
          children: [
            CatalystButton(
              label: 'Validate Preview (Dry Run)',
              variant: CatalystButtonVariant.secondary,
              isLoading: _running,
              onPressed: () => _runImport(dryRun: true),
            ),
            CatalystButton(
              label: 'Commit Valid Rows',
              isLoading: _running,
              onPressed: () => _runImport(dryRun: false),
            ),
          ],
        ),
        if (_lastResult != null) ...[
          const SizedBox(height: CatalystSpacing.s20),
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: CatalystSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(
                      'Result: ${_lastResult!['status'] ?? 'done'} | Total: ${_lastResult!['total']} | Success: ${_lastResult!['success']} | Errors: ${_lastResult!['errors']}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if ((_lastResult!['error_details'] as List? ?? [])
                        .isNotEmpty)
                      CatalystButton(
                        label: 'Copy Error Report',
                        variant: CatalystButtonVariant.secondary,
                        size: CatalystButtonSize.compact,
                        onPressed: () async {
                          final errs =
                              (_lastResult!['error_details'] as List? ?? [])
                                  .map((e) => 'Row ${e['row']}: ${e['error']}')
                                  .join('\n');
                          await Clipboard.setData(ClipboardData(text: errs));
                          if (context.mounted) {
                            CatalystToast.show(context, 'Error report copied.',
                                tone: CatalystToastTone.info);
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s8),
                ...(_lastResult!['error_details'] as List? ?? []).map(
                  (err) => Text(
                    'Row ${err['row']}: ${err['error']}',
                    style: TextStyle(color: context.colors.danger),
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    try {
      final rows = await ref
          .read(academicRepositoryProvider)
          .fetchCollegeAuditLogs(collegeId);
      if (mounted) setState(() => _audits = rows);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final classes = ref.watch(classesProvider).value ?? [];
    final sections = ref.watch(sectionsProvider).value ?? [];

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Text('Class Year-End Promotion',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: CatalystSpacing.s12),
        if (classes.isNotEmpty && sections.isNotEmpty) ...[
          Wrap(
            spacing: CatalystSpacing.s12,
            runSpacing: CatalystSpacing.s12,
            children: [
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<String>(
                  initialValue: _sourceClassId ?? classes.first.id,
                  decoration: const InputDecoration(labelText: 'Source Class'),
                  items: classes
                      .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _sourceClassId = v),
                ),
              ),
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<String>(
                  initialValue: _targetSectionId ?? sections.first.id,
                  decoration:
                      const InputDecoration(labelText: 'Target Section'),
                  items: sections
                      .map((s) => DropdownMenuItem(
                          value: s.id, child: Text('Section ${s.name}')))
                      .toList(),
                  onChanged: (v) => setState(() => _targetSectionId = v),
                ),
              ),
              CatalystButton(
                label: 'Preview Promotion',
                variant: CatalystButtonVariant.secondary,
                isLoading: _busy,
                onPressed: () async {
                  setState(() => _busy = true);
                  try {
                    final res = await ref
                        .read(academicRepositoryProvider)
                        .promoteClass(
                          sourceClassId: _sourceClassId ?? classes.first.id,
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
            const SizedBox(height: CatalystSpacing.s12),
            CatalystCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Candidates: ${(_dryRunResult!['candidates'] as List? ?? []).length}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s8),
                  for (final c
                      in (_dryRunResult!['candidates'] as List? ?? []))
                    CheckboxListTile(
                      value: !_holdBack.contains(c['student_id']),
                      title: Text('${c['full_name']} (${c['pin_number']})'),
                      subtitle: const Text('Checked = Promote; Unchecked = Hold back'),
                      onChanged: (promote) {
                        setState(() {
                          if (promote == true) {
                            _holdBack.remove(c['student_id']);
                          } else {
                            _holdBack.add(c['student_id'].toString());
                          }
                        });
                      },
                    ),
                  const SizedBox(height: CatalystSpacing.s8),
                  CatalystButton(
                    label: 'Confirm Promotion',
                    onPressed: () async {
                      final res = await ref
                          .read(academicRepositoryProvider)
                          .promoteClass(
                            sourceClassId: _sourceClassId ?? classes.first.id,
                            targetSectionId:
                                _targetSectionId ?? sections.first.id,
                            dryRun: false,
                            holdBackIds: _holdBack.toList(),
                          );
                      if (context.mounted) {
                        CatalystToast.show(
                          context,
                          'Promoted ${res['promoted_count']} students.',
                          tone: CatalystToastTone.success,
                        );
                        setState(() => _dryRunResult = null);
                        _loadAudits();
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
        const SizedBox(height: CatalystSpacing.s24),
        Text('College Audit Trail',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: CatalystSpacing.s12),
        if (_audits.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.fileText,
            title: 'No recent audit events',
            message: 'Sensitive admin & academic changes are logged here.',
          )
        else
          ..._audits.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  padding: const EdgeInsets.all(CatalystSpacing.s12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${a['action']} on ${a['entity']} (${a['actor_role'] ?? 'system'})',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        (a['created_at'] ?? '').toString().split('T').first,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }
}
