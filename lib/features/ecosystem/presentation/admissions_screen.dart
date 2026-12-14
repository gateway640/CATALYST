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

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _prevInstCtrl = TextEditingController();
  final _pctCtrl = TextEditingController();
  final _guardianCtrl = TextEditingController();
  final _guardianPhoneCtrl = TextEditingController();

  bool _loadingPrograms = true;
  bool _submitting = false;
  String? _institutionName;
  String? _institutionCode;
  List<Map<String, dynamic>> _schools = [];
  List<Map<String, dynamic>> _allPrograms = [];
  String? _selectedSchoolId;
  String? _selectedProgramId;
  String? _submittedAppNo;

  final _trackAppCtrl = TextEditingController();
  final _trackEmailCtrl = TextEditingController();
  Map<String, dynamic>? _trackResult;
  bool _tracking = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadSchoolsAndPrograms();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _prevInstCtrl.dispose();
    _pctCtrl.dispose();
    _guardianCtrl.dispose();
    _guardianPhoneCtrl.dispose();
    _trackAppCtrl.dispose();
    _trackEmailCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredPrograms {
    if (_selectedSchoolId == null) return _allPrograms;
    return _allPrograms
        .where((p) => p['school_id']?.toString() == _selectedSchoolId)
        .toList();
  }

  Future<void> _loadSchoolsAndPrograms() async {
    setState(() => _loadingPrograms = true);
    try {
      final res = await ref
          .read(ecosystemRepositoryProvider)
          .listPublicPrograms();
      if (!mounted) return;
      if (res['ok'] != true) {
        CatalystToast.show(
          context,
          res['error']?.toString() ?? 'Admissions portal unavailable',
          tone: CatalystToastTone.warning,
        );
        return;
      }
      final inst = res['institution'] as Map<String, dynamic>? ?? {};
      final schools = (res['schools'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final progs = (res['programs'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final initialSchoolId = schools.firstOrNull?['id']?.toString() ??
          progs.firstOrNull?['school_id']?.toString();
      final initialProg = progs
          .where((p) => p['school_id']?.toString() == initialSchoolId)
          .firstOrNull;
      setState(() {
        _institutionName = inst['name']?.toString();
        _institutionCode = inst['short_code']?.toString();
        _schools = schools;
        _allPrograms = progs;
        _selectedSchoolId = initialSchoolId;
        _selectedProgramId =
            initialProg?['id']?.toString() ?? progs.firstOrNull?['id']?.toString();
      });
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Failed to load open programs: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _loadingPrograms = false);
    }
  }

  Future<void> _submitApplication() async {
    if (_selectedSchoolId == null ||
        _selectedProgramId == null ||
        _nameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty) {
      CatalystToast.show(context, 'Select a school & program and enter name, email & phone.',
          tone: CatalystToastTone.warning);
      return;
    }
    setState(() => _submitting = true);
    try {
      final res = await ref.read(ecosystemRepositoryProvider).submitPublicAdmission(
            schoolId: _selectedSchoolId!,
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
    if (_trackAppCtrl.text.trim().isEmpty ||
        _trackEmailCtrl.text.trim().isEmpty) {
      CatalystToast.show(context, 'Enter your Application Number and Email.',
          tone: CatalystToastTone.warning);
      return;
    }
    setState(() => _tracking = true);
    try {
      final res = await ref
          .read(ecosystemRepositoryProvider)
          .checkPublicAdmissionStatus(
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
    final c = context.clean;

    return Scaffold(
      backgroundColor: c.canvasBackground,
      appBar: AppBar(
        backgroundColor: c.surfaceWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Catalyst Admissions Portal'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/login/student'),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(49),
          child: Column(
            children: [
              const ShadDivider(),
              TabBar(
                controller: _tabCtrl,
                labelColor: c.textPrimary,
                unselectedLabelColor: c.textMuted,
                indicatorColor: c.primary,
                tabs: const [
                  Tab(text: 'Apply Online'),
                  Tab(text: 'Track Application'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  if (_submittedAppNo != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: CleanCard(
                        padding: const EdgeInsets.all(20),
                        accentBorderColor: c.successBorder,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CleanStatusBadge(
                              label: 'APPLICATION SUBMITTED',
                              tone: CleanStatusTone.success,
                            ),
                            const SizedBox(height: 10),
                            SelectableText(
                              'Application No: $_submittedAppNo',
                              style: catalystMonoStyle(context, fontSize: 18),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Save this number and your email to track counselling and seat allotment status.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  CleanCard(
                    padding: const EdgeInsets.all(20),
                    title: '1. Choose School & Program',
                    subtitle: _institutionName != null
                        ? '$_institutionName${_institutionCode != null ? ' ($_institutionCode)' : ''} — Select a school and degree program'
                        : 'Select a school and degree program open for admissions',
                    trailing: CleanButton(
                      label: 'Refresh',
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      isLoading: _loadingPrograms,
                      onPressed: _loadSchoolsAndPrograms,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_institutionName != null) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              CleanStatusBadge(
                                label: _institutionName!,
                                tone: CleanStatusTone.blue,
                              ),
                              if (_institutionCode != null &&
                                  _institutionCode!.isNotEmpty)
                                CleanStatusBadge(
                                  label: _institutionCode!.toUpperCase(),
                                  tone: CleanStatusTone.neutral,
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (_loadingPrograms && _schools.isEmpty)
                          const ShadSkeleton(height: 84)
                        else if (_schools.isEmpty)
                          Text(
                            'No schools currently open for online admissions.',
                            style: Theme.of(context).textTheme.bodySmall,
                          )
                        else ...[
                          CleanDropdown<String>(
                            label: 'School',
                            value: _selectedSchoolId ??
                                _schools.first['id'].toString(),
                            expandTrigger: true,
                            options: _schools
                                .map((s) => CleanDropdownOption<String>(
                                      value: s['id'].toString(),
                                      label:
                                          '${s['code'].toString().toUpperCase()} — ${s['name']}',
                                    ))
                                .toList(),
                            onChanged: (v) {
                              setState(() {
                                _selectedSchoolId = v;
                                _selectedProgramId =
                                    _filteredPrograms.firstOrNull?['id']
                                        ?.toString();
                              });
                            },
                          ),
                          const SizedBox(height: 12),
                          if (_filteredPrograms.isEmpty)
                            Text(
                              'No open programs returned for this school.',
                              style: Theme.of(context).textTheme.bodySmall,
                            )
                          else
                            CleanDropdown<String>(
                              label: 'Preferred Program',
                              value: _selectedProgramId ??
                                  _filteredPrograms.first['id'].toString(),
                              expandTrigger: true,
                              options: _filteredPrograms
                                  .map((p) => CleanDropdownOption<String>(
                                        value: p['id'].toString(),
                                        label: '${p['code']} — ${p['name']}',
                                      ))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedProgramId = v),
                            ),
                        ],
                        const SizedBox(height: 20),
                        const ShadDivider(),
                        const SizedBox(height: 20),
                        Text('2. Applicant Details',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 12),
                        CatalystTextField(
                            controller: _nameCtrl, label: 'Full Name *'),
                        const SizedBox(height: 12),
                        CatalystTextField(
                            controller: _emailCtrl, label: 'Email Address *'),
                        const SizedBox(height: 12),
                        CatalystTextField(
                            controller: _phoneCtrl, label: 'Mobile Number *'),
                        const SizedBox(height: 12),
                        CatalystTextField(
                            controller: _prevInstCtrl,
                            label: 'Previous School / Junior College'),
                        const SizedBox(height: 12),
                        CatalystTextField(
                          controller: _pctCtrl,
                          label: 'Qualifying Percentage / Marks %',
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        CatalystTextField(
                            controller: _guardianCtrl,
                            label: 'Parent / Guardian Name'),
                        const SizedBox(height: 12),
                        CatalystTextField(
                            controller: _guardianPhoneCtrl,
                            label: 'Parent Phone'),
                        const SizedBox(height: 20),
                        CleanButton(
                          label: 'Submit Admission Application',
                          icon: LucideIcons.send,
                          fullWidth: true,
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
                padding: const EdgeInsets.all(24),
                children: [
                  CleanCard(
                    padding: const EdgeInsets.all(20),
                    title: 'Track Application Status',
                    subtitle: 'Look up counselling stage and seat allotment',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CatalystTextField(
                            controller: _trackAppCtrl,
                            label: 'Application Number (ADM-...)'),
                        const SizedBox(height: 12),
                        CatalystTextField(
                            controller: _trackEmailCtrl,
                            label: 'Registered Email'),
                        const SizedBox(height: 16),
                        CleanButton(
                          label: 'Check Status',
                          icon: LucideIcons.search,
                          fullWidth: true,
                          isLoading: _tracking,
                          onPressed: _checkStatus,
                        ),
                      ],
                    ),
                  ),
                  if (_trackResult != null) ...[
                    const SizedBox(height: 16),
                    CleanCard(
                      padding: const EdgeInsets.all(20),
                      child: _trackResult!['found'] != true
                          ? const Text(
                              'No matching application found. Verify application number and email.')
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CleanStatusBadge(
                                  label: _trackResult!['status']
                                      .toString()
                                      .toUpperCase(),
                                  tone: _trackResult!['status'] == 'admitted'
                                      ? CleanStatusTone.success
                                      : CleanStatusTone.blue,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${_trackResult!['applicant_name']} (${_trackResult!['application_no']})',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_trackResult!['school_name'] ?? '-'} — ${_trackResult!['program_name'] ?? '-'}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (_trackResult!['remarks'] != null) ...[
                                  const SizedBox(height: 8),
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
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _apps = [];
  bool _loading = true;
  String? _error;
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list =
          await ref.read(ecosystemRepositoryProvider).fetchAdmissions(schoolId);
      if (mounted) setState(() => _apps = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _decidePanel(Map<String, dynamic> app) async {
    final sections = ref.read(sectionsProvider).value ?? [];
    final classMap = {
      for (final c in (ref.read(classesProvider).value ?? [])) c.id: c.name
    };
    var status = app['status']?.toString() ?? 'shortlisted';
    const allowedStatuses = {
      'submitted',
      'shortlisted',
      'waitlisted',
      'allotted',
      'admitted',
      'rejected',
    };
    if (!allowedStatuses.contains(status)) status = 'shortlisted';

    final sectionIds = sections.map((s) => s.id).toSet();
    final rawSectionId = app['allotted_section_id']?.toString() ?? '';
    var sectionVal = sectionIds.contains(rawSectionId) ? rawSectionId : '';
    final remarkCtrl =
        TextEditingController(text: app['remarks']?.toString() ?? '');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Counselling Decision',
      subtitle: '${app['applicant_name']} (${app['application_no']})',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Application Status',
            value: status,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'submitted', label: 'Submitted'),
              CleanDropdownOption(value: 'shortlisted', label: 'Shortlisted'),
              CleanDropdownOption(value: 'waitlisted', label: 'Waitlisted'),
              CleanDropdownOption(value: 'allotted', label: 'Seat Allotted'),
              CleanDropdownOption(value: 'admitted', label: 'Admitted'),
              CleanDropdownOption(value: 'rejected', label: 'Rejected'),
            ],
            onChanged: (v) => setD(() => status = v),
          ),
          if (sections.isNotEmpty) ...[
            const SizedBox(height: 16),
            CleanDropdown<String>(
              label: 'Allot Section (optional)',
              value: sectionVal,
              expandTrigger: true,
              options: [
                const CleanDropdownOption(
                    value: '', label: 'No section allotted'),
                ...sections.map(
                  (s) => CleanDropdownOption(
                    value: s.id,
                    label: '${classMap[s.classId] ?? ''} - ${s.name}',
                  ),
                ),
              ],
              onChanged: (v) => setD(() => sectionVal = v),
            ),
          ],
          const SizedBox(height: 16),
          CatalystTextField(
            controller: remarkCtrl,
            label: 'Counselling Remarks',
            minLines: 2,
            maxLines: 4,
            hint: 'Seat round, scholarship note, or verification remark...',
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: status == 'rejected'
                  ? ctx.clean.destructiveBg
                  : ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: status == 'rejected'
                    ? ctx.clean.destructiveBorder
                    : ctx.clean.borderLight,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: status == 'rejected'
                  ? ctx.clean.destructive
                  : ctx.clean.primary,
              title: Text(
                'Confirm saving this counselling status and section allotment.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Cancel',
            variant: CleanButtonVariant.outline,
            onPressed: saving ? null : () => Navigator.of(ctx).pop(),
          ),
          const SizedBox(width: 10),
          CleanButton(
            label: 'Confirm & Save',
            variant: status == 'rejected'
                ? CleanButtonVariant.destructive
                : (status == 'admitted' || status == 'shortlisted')
                    ? CleanButtonVariant.success
                    : CleanButtonVariant.primary,
            icon: status == 'rejected'
                ? LucideIcons.x
                : LucideIcons.check,
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .decideAdmission(
                            applicationId: app['id'].toString(),
                            status: status,
                            remarks: remarkCtrl.text.trim(),
                            sectionId: sectionVal.isEmpty ? null : sectionVal,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Application updated.',
                          tone: CatalystToastTone.success,
                        );
                      }
                      _load();
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          e.toString(),
                          tone: CatalystToastTone.danger,
                        );
                      }
                    }
                  },
          ),
        ],
      ),
    );
    remarkCtrl.dispose();
  }

  Future<void> _enrollAsStudentPanel(Map<String, dynamic> app) async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    final years = ref.read(academicYearsProvider).value ?? [];
    final sections = ref.read(sectionsProvider).value ?? [];
    final classMap = {
      for (final c in (ref.read(classesProvider).value ?? [])) c.id: c.name
    };
    final pinCtrl = TextEditingController();
    final passCtrl = TextEditingController(text: 'Catalyst@123');
    final sectionIds = sections.map((s) => s.id).toSet();
    final rawSec = app['allotted_section_id']?.toString() ?? '';
    var secVal = sectionIds.contains(rawSec)
        ? rawSec
        : (sections.firstOrNull?.id ?? '');
    final yearId = years.where((y) => y.isCurrent).firstOrNull?.id ??
        years.firstOrNull?.id;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Enroll Applicant as Student',
      subtitle: '${app['applicant_name']} (${app['application_no']})',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: pinCtrl,
            label: 'Assign Student PIN Number *',
            hint: 'e.g. 26CS001',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: passCtrl,
            label: 'Temporary Password *',
            onChanged: (_) => setD(() {}),
          ),
          if (sections.isNotEmpty) ...[
            const SizedBox(height: 16),
            CleanDropdown<String>(
              label: 'Assign Section',
              value: secVal,
              expandTrigger: true,
              options: sections
                  .map((s) => CleanDropdownOption<String>(
                        value: s.id,
                        label: '${classMap[s.classId] ?? ''} - ${s.name}',
                      ))
                  .toList(),
              onChanged: (v) => setD(() => secVal = v),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm creating an active student account with this PIN and marking applicant admitted.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = pinCtrl.text.trim().isNotEmpty &&
            passCtrl.text.trim().isNotEmpty &&
            confirmed &&
            !saving;
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CleanButton(
              label: 'Cancel',
              variant: CleanButtonVariant.outline,
              onPressed: saving ? null : () => Navigator.of(ctx).pop(),
            ),
            const SizedBox(width: 10),
            CleanButton(
              label: 'Create Student Account',
              icon: LucideIcons.userPlus,
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      final cleanPin = pinCtrl.text.trim();
                      final sectionArg = secVal.isEmpty ? null : secVal;
                      try {
                        await ref
                            .read(academicRepositoryProvider)
                            .provisionSingleUser(
                              role: 'student',
                              schoolId: schoolId,
                              fullName: app['applicant_name'].toString(),
                              temporaryPassword: passCtrl.text.trim(),
                              pin: cleanPin,
                              phone: app['phone']?.toString(),
                              parentName: app['guardian_name']?.toString(),
                              parentPhone: app['guardian_phone']?.toString(),
                              sectionId: sectionArg,
                              academicYearId: yearId,
                            );
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .decideAdmission(
                              applicationId: app['id'].toString(),
                              status: 'admitted',
                              remarks: 'Enrolled as PIN $cleanPin',
                              sectionId: sectionArg,
                            );
                        ref.invalidate(studentsListProvider);
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Student provisioned & admitted cleanly.',
                            tone: CatalystToastTone.success,
                          );
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Provisioning failed: $e',
                            tone: CatalystToastTone.danger,
                          );
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    pinCtrl.dispose();
    passCtrl.dispose();
  }

  CleanStatusTone _statusTone(String st) => switch (st.toLowerCase()) {
        'admitted' => CleanStatusTone.success,
        'rejected' => CleanStatusTone.danger,
        'allotted' || 'shortlisted' => CleanStatusTone.blue,
        _ => CleanStatusTone.warning,
      };

  List<Map<String, dynamic>> get _filteredApps {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _apps.where((a) {
      final st = (a['status'] ?? 'submitted').toString();
      if (_filterStatus != 'all' && st != _filterStatus) return false;
      if (q.isEmpty) return true;
      final name = (a['applicant_name'] ?? '').toString().toLowerCase();
      final appNo = (a['application_no'] ?? '').toString().toLowerCase();
      final email = (a['email'] ?? '').toString().toLowerCase();
      final phone = (a['phone'] ?? '').toString().toLowerCase();
      return name.contains(q) ||
          appNo.contains(q) ||
          email.contains(q) ||
          phone.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.admissionsEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: CleanCard(
          padding: EdgeInsets.all(24),
          child: CatalystEmptyState(
            icon: LucideIcons.ban,
            title: 'Admissions Module Disabled',
            message: 'Enable Admissions for this school under Super Admin -> Schools.',
          ),
        ),
      );
    }

    final visible = _filteredApps;

    final showFilters = _apps.isNotEmpty ||
        _searchCtrl.text.isNotEmpty ||
        _filterStatus != 'all';

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Online Admissions & Seat Allotment',
            subtitle:
                'Review external applicants, allot class sections, and enroll admitted students',
            trailing: CleanStatusBadge(
              label: '${_apps.length} applications',
              tone: CleanStatusTone.neutral,
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 180),
                  )
                : _error != null
                    ? CatalystErrorState(message: _error!, onRetry: _load)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showFilters) ...[
                            LayoutBuilder(
                              builder: (_, box) {
                                final compact = box.maxWidth < 680;
                                final search = CleanSearchInput(
                                  height: 36,
                                  controller: _searchCtrl,
                                  hint:
                                      'Search applicant, ADM number, email, or phone...',
                                  onChanged: (_) => setState(() {}),
                                );
                                final filter = CleanDropdown<String>(
                                  value: _filterStatus,
                                  height: 36,
                                  expandTrigger: compact,
                                  options: const [
                                    CleanDropdownOption(
                                        value: 'all',
                                        label: 'All Applications'),
                                    CleanDropdownOption(
                                        value: 'submitted', label: 'Submitted'),
                                    CleanDropdownOption(
                                        value: 'shortlisted',
                                        label: 'Shortlisted'),
                                    CleanDropdownOption(
                                        value: 'waitlisted',
                                        label: 'Waitlisted'),
                                    CleanDropdownOption(
                                        value: 'allotted',
                                        label: 'Seat Allotted'),
                                    CleanDropdownOption(
                                        value: 'admitted', label: 'Admitted'),
                                    CleanDropdownOption(
                                        value: 'rejected', label: 'Rejected'),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _filterStatus = v),
                                );
                                if (compact) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      search,
                                      const SizedBox(height: 10),
                                      filter,
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    SizedBox(width: 280, child: search),
                                    const SizedBox(width: 10),
                                    SizedBox(width: 185, child: filter),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          CatalystDataTable<Map<String, dynamic>>(
                      items: visible,
                      embedded: true,
                      emptyTitle: 'No Admission Applications',
                      emptyMessage:
                          'External applicants apply directly on the /admissions portal.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Applicant',
                          sortValue: (a) =>
                              (a['applicant_name'] ?? '').toString(),
                          cellBuilder: (_, a) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                a['applicant_name']?.toString() ?? '',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                a['application_no']?.toString() ?? '',
                                style: catalystMonoStyle(context, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Program & Contact',
                          cellBuilder: (_, a) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${a['programs']?['code'] ?? '—'}  •  ${a['phone'] ?? '—'}',
                                style: TextStyle(color: c.textPrimary),
                              ),
                              Text(
                                a['email']?.toString() ?? '',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Score',
                          numeric: true,
                          sortValue: (a) =>
                              num.tryParse('${a['qualifying_exam_pct'] ?? 0}') ??
                              0,
                          cellBuilder: (_, a) => Text(
                            '${a['qualifying_exam_pct'] ?? '-'}%',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Status',
                          sortValue: (a) =>
                              (a['status'] ?? 'submitted').toString(),
                          cellBuilder: (_, a) {
                            final st = a['status']?.toString() ?? 'submitted';
                            return CleanStatusBadge(
                              label: st.toUpperCase(),
                              tone: _statusTone(st),
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, a) {
                            final st = a['status']?.toString() ?? 'submitted';
                            return Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                CleanButton(
                                  label: 'Decide',
                                  variant: CleanButtonVariant.outline,
                                  size: CleanButtonSize.compact,
                                  onPressed: () => _decidePanel(a),
                                ),
                                if (st != 'admitted' && st != 'rejected')
                                  CleanButton(
                                    label: 'Enroll Student',
                                    variant: CleanButtonVariant.successOutline,
                                    icon: LucideIcons.userPlus,
                                    size: CleanButtonSize.compact,
                                    onPressed: () => _enrollAsStudentPanel(a),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, a) {
                        final st = a['status']?.toString() ?? 'submitted';
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${a['applicant_name']} (${a['application_no']})',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  CleanStatusBadge(
                                    label: st.toUpperCase(),
                                    tone: _statusTone(st),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${a['programs']?['code'] ?? '—'} • ${a['email']} • ${a['phone']} • Score: ${a['qualifying_exam_pct'] ?? '-'}%',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  CleanButton(
                                    label: 'Decide',
                                    variant: CleanButtonVariant.outline,
                                    size: CleanButtonSize.compact,
                                    onPressed: () => _decidePanel(a),
                                  ),
                                  if (st != 'admitted' && st != 'rejected')
                                    CleanButton(
                                      label: 'Enroll Student',
                                      variant:
                                          CleanButtonVariant.successOutline,
                                      icon: LucideIcons.userPlus,
                                      size: CleanButtonSize.compact,
                                      onPressed: () => _enrollAsStudentPanel(a),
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
