import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/ecosystem_repository.dart';

/// Public / Applicant Online Admission Application & Status Tracker (`/admissions`).
class PublicAdmissionScreen extends ConsumerStatefulWidget {
  const PublicAdmissionScreen({super.key});

  @override
  ConsumerState<PublicAdmissionScreen> createState() =>
      _PublicAdmissionScreenState();
}

class _PublicAdmissionScreenState extends ConsumerState<PublicAdmissionScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  final _codeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _prevInstCtrl = TextEditingController();
  final _pctCtrl = TextEditingController();
  final _guardianCtrl = TextEditingController();
  final _guardianPhoneCtrl = TextEditingController();

  bool _loadingPrograms = false;
  bool _submitting = false;
  String? _collegeName;
  List<Map<String, dynamic>> _programs = [];
  String? _selectedProgramId;
  String? _submittedAppNo;

  final _trackCodeCtrl = TextEditingController();
  final _trackAppCtrl = TextEditingController();
  final _trackEmailCtrl = TextEditingController();
  Map<String, dynamic>? _trackResult;
  bool _tracking = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _prevInstCtrl.dispose();
    _pctCtrl.dispose();
    _guardianCtrl.dispose();
    _guardianPhoneCtrl.dispose();
    _trackCodeCtrl.dispose();
    _trackAppCtrl.dispose();
    _trackEmailCtrl.dispose();
    super.dispose();
  }

  Future<void> _lookupCollege() async {
    if (_codeCtrl.text.trim().isEmpty) return;
    setState(() {
      _loadingPrograms = true;
      _collegeName = null;
      _programs = [];
      _selectedProgramId = null;
    });
    try {
      final res = await ref
          .read(ecosystemRepositoryProvider)
          .listPublicPrograms(_codeCtrl.text);
      if (!mounted) return;
      if (res['ok'] != true) {
        CatalystToast.show(context, res['error']?.toString() ?? 'Not found',
            tone: CatalystToastTone.warning);
        return;
      }
      final col = res['college'] as Map<String, dynamic>? ?? {};
      final progs = (res['programs'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      setState(() {
        _collegeName = col['name']?.toString();
        _programs = progs;
        _selectedProgramId = progs.firstOrNull?['id']?.toString();
      });
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Lookup failed: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _loadingPrograms = false);
    }
  }

  Future<void> _submitApplication() async {
    if (_selectedProgramId == null ||
        _nameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty) {
      CatalystToast.show(context, 'Fill college code, program, name, email & phone.',
          tone: CatalystToastTone.warning);
      return;
    }
    setState(() => _submitting = true);
    try {
      final res = await ref.read(ecosystemRepositoryProvider).submitPublicAdmission(
            collegeCode: _codeCtrl.text,
            programId: _selectedProgramId!,
            applicantName: _nameCtrl.text,
            email: _emailCtrl.text,
            phone: _phoneCtrl.text,
            guardianName: _guardianCtrl.text,
            guardianPhone: _guardianPhoneCtrl.text,
            previousInstitution: _prevInstCtrl.text,
            qualifyingExamPct: double.tryParse(_pctCtrl.text),
          );
      if (mounted) {
        setState(() => _submittedAppNo = res['application_no']?.toString());
        CatalystToast.show(
          context,
          'Submitted! Reference: ${res['application_no']}',
          tone: CatalystToastTone.success,
        );
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Submission failed: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _checkStatus() async {
    if (_trackCodeCtrl.text.trim().isEmpty ||
        _trackAppCtrl.text.trim().isEmpty ||
        _trackEmailCtrl.text.trim().isEmpty) {
      return;
    }
    setState(() => _tracking = true);
    try {
      final res = await ref
          .read(ecosystemRepositoryProvider)
          .checkPublicAdmissionStatus(
            collegeCode: _trackCodeCtrl.text,
            applicationNo: _trackAppCtrl.text,
            email: _trackEmailCtrl.text,
          );
      if (mounted) setState(() => _trackResult = res);
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Tracking error: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _tracking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalyst Admissions Portal'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/login/student'),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Apply Online'),
            Tab(text: 'Track Application'),
          ],
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              ListView(
                padding: const EdgeInsets.all(CatalystSpacing.s24),
                children: [
                  if (_submittedAppNo != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: CatalystSpacing.s16),
                      child: CatalystCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CatalystBadge(
                              label: 'APPLICATION SUBMITTED',
                              tone: CatalystBadgeTone.success,
                            ),
                            const SizedBox(height: CatalystSpacing.s8),
                            SelectableText(
                              'Application No: $_submittedAppNo',
                              style: catalystMonoStyle(context, fontSize: 18),
                            ),
                            const SizedBox(height: CatalystSpacing.s4),
                            const Text(
                              'Save this number and your email to track counselling and seat allotment status.',
                            ),
                          ],
                        ),
                      ),
                    ),
                  CatalystCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('1. Choose Institution & Program',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: CatalystSpacing.s12),
                        Row(
                          children: [
                            Expanded(
                              child: CatalystTextField(
                                controller: _codeCtrl,
                                label: 'College Code',
                                hint: 'e.g. ggurpu',
                              ),
                            ),
                            const SizedBox(width: CatalystSpacing.s8),
                            CatalystButton(
                              label: 'Load Programs',
                              isLoading: _loadingPrograms,
                              onPressed: _lookupCollege,
                            ),
                          ],
                        ),
                        if (_collegeName != null) ...[
                          const SizedBox(height: CatalystSpacing.s12),
                          Text(
                            _collegeName!,
                            style: TextStyle(
                                color: c.accent, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: CatalystSpacing.s8),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedProgramId,
                            decoration: const InputDecoration(
                                labelText: 'Preferred Program'),
                            items: _programs
                                .map((p) => DropdownMenuItem(
                                      value: p['id'].toString(),
                                      child: Text('${p['code']} — ${p['name']}'),
                                    ))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedProgramId = v),
                          ),
                        ],
                        const Divider(height: CatalystSpacing.s24),
                        Text('2. Applicant Details',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: CatalystSpacing.s12),
                        CatalystTextField(
                            controller: _nameCtrl, label: 'Full Name *'),
                        const SizedBox(height: CatalystSpacing.s8),
                        CatalystTextField(
                            controller: _emailCtrl, label: 'Email Address *'),
                        const SizedBox(height: CatalystSpacing.s8),
                        CatalystTextField(
                            controller: _phoneCtrl, label: 'Mobile Number *'),
                        const SizedBox(height: CatalystSpacing.s8),
                        CatalystTextField(
                            controller: _prevInstCtrl,
                            label: 'Previous School / Junior College'),
                        const SizedBox(height: CatalystSpacing.s8),
                        CatalystTextField(
                          controller: _pctCtrl,
                          label: 'Qualifying Percentage / Marks %',
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: CatalystSpacing.s8),
                        CatalystTextField(
                            controller: _guardianCtrl,
                            label: 'Parent / Guardian Name'),
                        const SizedBox(height: CatalystSpacing.s8),
                        CatalystTextField(
                            controller: _guardianPhoneCtrl,
                            label: 'Parent Phone'),
                        const SizedBox(height: CatalystSpacing.s16),
                        CatalystButton(
                          label: 'Submit Admission Application',
                          icon: LucideIcons.send,
                          isLoading: _submitting,
                          onPressed: _selectedProgramId == null
                              ? null
                              : _submitApplication,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              ListView(
                padding: const EdgeInsets.all(CatalystSpacing.s24),
                children: [
                  CatalystCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CatalystTextField(
                            controller: _trackCodeCtrl,
                            label: 'College Code'),
                        const SizedBox(height: CatalystSpacing.s8),
                        CatalystTextField(
                            controller: _trackAppCtrl,
                            label: 'Application Number (ADM-...)'),
                        const SizedBox(height: CatalystSpacing.s8),
                        CatalystTextField(
                            controller: _trackEmailCtrl,
                            label: 'Registered Email'),
                        const SizedBox(height: CatalystSpacing.s16),
                        CatalystButton(
                          label: 'Check Status',
                          icon: LucideIcons.search,
                          isLoading: _tracking,
                          onPressed: _checkStatus,
                        ),
                      ],
                    ),
                  ),
                  if (_trackResult != null) ...[
                    const SizedBox(height: CatalystSpacing.s16),
                    CatalystCard(
                      child: _trackResult!['found'] != true
                          ? const Text(
                              'No matching application found. Verify code, number, and email.')
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CatalystBadge(
                                  label: _trackResult!['status']
                                      .toString()
                                      .toUpperCase(),
                                  tone: _trackResult!['status'] == 'admitted'
                                      ? CatalystBadgeTone.success
                                      : CatalystBadgeTone.accent,
                                ),
                                const SizedBox(height: CatalystSpacing.s8),
                                Text(
                                  '${_trackResult!['applicant_name']} (${_trackResult!['application_no']})',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                    '${_trackResult!['college_name']} — ${_trackResult!['program_name'] ?? '-'}'),
                                if (_trackResult!['remarks'] != null) ...[
                                  const SizedBox(height: CatalystSpacing.s4),
                                  Text('Remarks: ${_trackResult!['remarks']}'),
                                ],
                              ],
                            ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// College Admin Admissions Counselling, Seat Allotment & Direct Student Conversion.
class AdminAdmissionsTab extends ConsumerStatefulWidget {
  const AdminAdmissionsTab({super.key});

  @override
  ConsumerState<AdminAdmissionsTab> createState() => _AdminAdmissionsTabState();
}

class _AdminAdmissionsTabState extends ConsumerState<AdminAdmissionsTab> {
  List<Map<String, dynamic>> _apps = [];
  bool _loading = true;
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    setState(() => _loading = true);
    try {
      final list =
          await ref.read(ecosystemRepositoryProvider).fetchAdmissions(collegeId);
      if (mounted) setState(() => _apps = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _decideDialog(Map<String, dynamic> app) async {
    final sections = ref.read(sectionsProvider).value ?? [];
    final classMap = {
      for (final c in (ref.read(classesProvider).value ?? [])) c.id: c.name
    };
    var status = app['status']?.toString() ?? 'shortlisted';
    String? sectionId = app['allotted_section_id']?.toString();
    final remarkCtrl =
        TextEditingController(text: app['remarks']?.toString() ?? '');

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Counselling Decision — ${app['applicant_name']}',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(labelText: 'Application Status'),
              items: const [
                DropdownMenuItem(value: 'submitted', child: Text('Submitted')),
                DropdownMenuItem(
                    value: 'shortlisted', child: Text('Shortlisted')),
                DropdownMenuItem(value: 'waitlisted', child: Text('Waitlisted')),
                DropdownMenuItem(value: 'allotted', child: Text('Seat Allotted')),
                DropdownMenuItem(value: 'admitted', child: Text('Admitted')),
                DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
              ],
              onChanged: (v) => setD(() => status = v ?? 'shortlisted'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            if (sections.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: sectionId,
                decoration:
                    const InputDecoration(labelText: 'Allot Section (optional)'),
                items: sections
                    .map((s) => DropdownMenuItem(
                          value: s.id,
                          child: Text('${classMap[s.classId] ?? ''} - ${s.name}'),
                        ))
                    .toList(),
                onChanged: (v) => setD(() => sectionId = v),
              ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: remarkCtrl, label: 'Counselling Remarks'),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Save Decision',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).decideAdmission(
          applicationId: app['id'].toString(),
          status: status,
          remarks: remarkCtrl.text,
          sectionId: sectionId,
        );
    if (mounted) {
      CatalystToast.show(context, 'Application updated.',
          tone: CatalystToastTone.success);
    }
    _load();
  }

  Future<void> _enrollAsStudent(Map<String, dynamic> app) async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    final years = ref.read(academicYearsProvider).value ?? [];
    final sections = ref.read(sectionsProvider).value ?? [];
    final classMap = {
      for (final c in (ref.read(classesProvider).value ?? [])) c.id: c.name
    };
    final pinCtrl = TextEditingController();
    final passCtrl = TextEditingController(text: 'Catalyst@123');
    String? secId =
        app['allotted_section_id']?.toString() ?? sections.firstOrNull?.id;
    String? yearId =
        years.where((y) => y.isCurrent).firstOrNull?.id ?? years.firstOrNull?.id;

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Enroll ${app['applicant_name']} as Student',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(
                controller: pinCtrl,
                label: 'Assign Student PIN Number *',
                hint: 'e.g. 26CS001'),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: passCtrl, label: 'Temporary Password *'),
            const SizedBox(height: CatalystSpacing.s8),
            if (sections.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: secId,
                decoration: const InputDecoration(labelText: 'Section'),
                items: sections
                    .map((s) => DropdownMenuItem(
                          value: s.id,
                          child: Text('${classMap[s.classId] ?? ''} - ${s.name}'),
                        ))
                    .toList(),
                onChanged: (v) => setD(() => secId = v),
              ),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Create Student Account',
          onPressed: () {
            if (pinCtrl.text.trim().isEmpty || passCtrl.text.trim().isEmpty) {
              return;
            }
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    try {
      await ref.read(academicRepositoryProvider).provisionSingleUser(
            role: 'student',
            collegeId: collegeId,
            fullName: app['applicant_name'].toString(),
            temporaryPassword: passCtrl.text.trim(),
            pin: pinCtrl.text.trim(),
            phone: app['phone']?.toString(),
            parentName: app['guardian_name']?.toString(),
            parentPhone: app['guardian_phone']?.toString(),
            sectionId: secId,
            academicYearId: yearId,
          );
      await ref.read(ecosystemRepositoryProvider).decideAdmission(
            applicationId: app['id'].toString(),
            status: 'admitted',
            remarks: 'Enrolled as PIN ${pinCtrl.text.trim()}',
            sectionId: secId,
          );
      ref.invalidate(studentsListProvider);
      if (mounted) {
        CatalystToast.show(context, 'Student provisioned & admitted cleanly.',
            tone: CatalystToastTone.success);
      }
      _load();
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Provisioning failed: $e',
            tone: CatalystToastTone.danger);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.admissionsEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(CatalystSpacing.s24),
        child: CatalystEmptyState(
          icon: LucideIcons.ban,
          title: 'Admissions Module Disabled',
          message: 'Enable Admissions on your college subscription plan.',
        ),
      );
    }

    final visible = _filterStatus == 'all'
        ? _apps
        : _apps.where((a) => a['status'] == _filterStatus).toList();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          runSpacing: CatalystSpacing.s8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Admissions & Seat Allotment',
                    style: Theme.of(context).textTheme.headlineSmall),
                Text(
                  'Review applicants, allot sections, and convert admitted applicants into active students.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            Wrap(
              spacing: CatalystSpacing.s8,
              children: [
                for (final f in [
                  'all',
                  'submitted',
                  'shortlisted',
                  'allotted',
                  'admitted'
                ])
                  ChoiceChip(
                    label: Text(f.toUpperCase()),
                    selected: _filterStatus == f,
                    onSelected: (_) => setState(() => _filterStatus = f),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading applications...')
        else if (visible.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.userPlus,
            title: 'No admission applications',
            message:
                'External applicants apply via /admissions using your college code.',
          )
        else
          ...visible.map((app) {
            final st = app['status']?.toString() ?? 'submitted';
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
              child: CatalystCard(
                child: Wrap(
                  spacing: CatalystSpacing.s12,
                  runSpacing: CatalystSpacing.s8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${app['applicant_name']}  (${app['application_no']})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${app['programs']?['code'] ?? ''} | ${app['email']} | ${app['phone']} | Score: ${app['qualifying_exam_pct'] ?? '-'}%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      children: [
                        CatalystBadge(
                          label: st.toUpperCase(),
                          tone: st == 'admitted'
                              ? CatalystBadgeTone.success
                              : st == 'rejected'
                                  ? CatalystBadgeTone.danger
                                  : CatalystBadgeTone.accent,
                        ),
                        CatalystButton(
                          label: 'Decide',
                          variant: CatalystButtonVariant.secondary,
                          size: CatalystButtonSize.compact,
                          onPressed: () => _decideDialog(app),
                        ),
                        if (st != 'admitted' && st != 'rejected')
                          CatalystButton(
                            label: 'Enroll Student',
                            size: CatalystButtonSize.compact,
                            onPressed: () => _enrollAsStudent(app),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
