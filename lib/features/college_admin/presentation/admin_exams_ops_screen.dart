import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/services/pdf_generator_service.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../exams/data/exam_repository.dart';
import '../../exams/domain/exam_models.dart';
import '../../operations/data/operations_repository.dart';
import '../../operations/domain/operations_models.dart';

class AdminExamsOpsScreen extends ConsumerStatefulWidget {
  const AdminExamsOpsScreen({
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final int initialTab;
  final bool standaloneSection;

  @override
  ConsumerState<AdminExamsOpsScreen> createState() =>
      _AdminExamsOpsScreenState();
}

class _AdminExamsOpsScreenState extends ConsumerState<AdminExamsOpsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 4, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    final feesEnabled = boot?.feesEnabled ?? true;
    final certsEnabled = boot?.certificatesEnabled ?? true;
    final pages = [
      const _AdminExamsValidationTab(),
      const _AdminResultsCardsTab(),
      feesEnabled
          ? const _AdminFeesTab()
          : const CatalystEmptyState(
              icon: LucideIcons.ban,
              title: 'Fees Module Disabled',
              message:
                  'This module is disabled on your institution subscription plan.',
            ),
      certsEnabled
          ? const _AdminCertificatesTab()
          : const CatalystEmptyState(
              icon: LucideIcons.ban,
              title: 'Certificates Module Disabled',
              message:
                  'This module is disabled on your institution subscription plan.',
            ),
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
            Tab(text: 'Exams & Validation'),
            Tab(text: 'Results, Analytics & Reval'),
            Tab(text: 'Fees & Receipts'),
            Tab(text: 'Certificates'),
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

class _AdminExamsValidationTab extends ConsumerStatefulWidget {
  const _AdminExamsValidationTab();

  @override
  ConsumerState<_AdminExamsValidationTab> createState() =>
      _AdminExamsValidationTabState();
}

class _AdminExamsValidationTabState
    extends ConsumerState<_AdminExamsValidationTab> {
  List<ExamItem> _exams = [];
  List<Map<String, dynamic>> _examSubjects = [];
  bool _loading = true;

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
      final repo = ref.read(examRepositoryProvider);
      final exams = await repo.fetchExams(collegeId);
      final subs = await repo.fetchCollegeExamSubjects(collegeId);
      if (mounted) {
        setState(() {
          _exams = exams;
          _examSubjects = subs;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openGradingSchemes(String collegeId) async {
    final schemes =
        await ref.read(examRepositoryProvider).fetchGradingSchemes(collegeId);
    if (!mounted) return;
    final nameCtrl = TextEditingController(
      text: schemes.isNotEmpty
          ? schemes.first['name'].toString()
          : '10-Point CBCS Standard',
    );
    await showCatalystDialog<void>(
      context: context,
      title: 'Grading Scheme Policy',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CatalystTextField(controller: nameCtrl, label: 'Scheme Name'),
          const SizedBox(height: CatalystSpacing.s12),
          const Text(
            'Grade Bands:\n'
            'O (10.0): >= 90%  |  A+ (9.0): >= 80%\n'
            'A (8.0): >= 70%   |  B+ (7.0): >= 60%\n'
            'B (6.0): >= 50%   |  C (5.0): >= 40%  |  F: < 40%',
          ),
        ],
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
        ),
        CatalystButton(
          label: 'Save Scheme',
          onPressed: () async {
            try {
              await ref.read(academicRepositoryProvider).upsertGradingScheme(
                collegeId: collegeId,
                id: schemes.isNotEmpty ? schemes.first['id'].toString() : null,
                name: nameCtrl.text,
                rulesJson: const {
                  'bands': [
                    {'min': 90, 'grade': 'O', 'gp': 10},
                    {'min': 80, 'grade': 'A+', 'gp': 9},
                    {'min': 70, 'grade': 'A', 'gp': 8},
                    {'min': 60, 'grade': 'B+', 'gp': 7},
                    {'min': 50, 'grade': 'B', 'gp': 6},
                    {'min': 40, 'grade': 'C', 'gp': 5},
                    {'min': 0, 'grade': 'F', 'gp': 0},
                  ],
                },
              );
              if (mounted && Navigator.of(context).canPop()) {
                Navigator.pop(context);
              }
            } catch (e) {
              if (mounted) {
                CatalystToast.show(context, 'Failed to save scheme: $e',
                    tone: CatalystToastTone.danger);
              }
            }
          },
        ),
      ],
    );
  }

  Future<void> _createExam(String collegeId) async {
    final years = ref.read(academicYearsProvider).value ?? [];
    final terms = ref.read(termsProvider).value ?? [];
    if (years.isEmpty || terms.isEmpty) {
      CatalystToast.show(context, 'Create Academic Year and Term first.',
          tone: CatalystToastTone.warning);
      return;
    }
    final nameCtrl = TextEditingController();
    var ayId = years.first.id;
    var termId = terms.first.id;
    var examType = 'internal';
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Schedule Examination',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(
                controller: nameCtrl, label: 'Exam Title (e.g. Mid-Term 1)'),
            const SizedBox(height: CatalystSpacing.s12),
            DropdownButtonFormField<String>(
              initialValue: examType,
              decoration: const InputDecoration(labelText: 'Exam Type'),
              items: const [
                DropdownMenuItem(value: 'internal', child: Text('Internal')),
                DropdownMenuItem(value: 'midterm', child: Text('Midterm')),
                DropdownMenuItem(value: 'final', child: Text('Final Semester')),
                DropdownMenuItem(value: 'practical', child: Text('Practical')),
              ],
              onChanged: (v) => setD(() => examType = v ?? 'internal'),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            DropdownButtonFormField<String>(
              initialValue: ayId,
              decoration: const InputDecoration(labelText: 'Academic Year'),
              items: years
                  .map((y) => DropdownMenuItem(value: y.id, child: Text(y.name)))
                  .toList(),
              onChanged: (v) => setD(() => ayId = v ?? ayId),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            DropdownButtonFormField<String>(
              initialValue: termId,
              decoration: const InputDecoration(labelText: 'Term'),
              items: terms
                  .map((t) => DropdownMenuItem(value: t.id, child: Text(t.name)))
                  .toList(),
              onChanged: (v) => setD(() => termId = v ?? termId),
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
            label: 'Create Exam',
            onPressed: () => Navigator.pop(context, true)),
      ],
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      await ref.read(examRepositoryProvider).createExam(
            collegeId: collegeId,
            academicYearId: ayId,
            termId: termId,
            name: nameCtrl.text,
            examType: examType,
            startDate: DateTime.now(),
            endDate: DateTime.now().add(const Duration(days: 14)),
          );
      _load();
    }
  }

  Future<void> _addSubjectToExam(String collegeId, ExamItem exam) async {
    final subjects = ref.read(subjectsProvider).value ?? [];
    final sections = ref.read(sectionsProvider).value ?? [];
    if (subjects.isEmpty || sections.isEmpty) return;

    var subId = subjects.first.id;
    var secId = sections.first.id;
    final maxCtrl = TextEditingController(text: '100');
    final passCtrl = TextEditingController(text: '35');
    var examDate = exam.startDate;

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Add Subject Schedule — ${exam.name}',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: subId,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: subjects
                  .map((s) => DropdownMenuItem(
                      value: s.id, child: Text('${s.code} — ${s.name}')))
                  .toList(),
              onChanged: (v) => setD(() => subId = v ?? subId),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            DropdownButtonFormField<String>(
              initialValue: secId,
              decoration: const InputDecoration(labelText: 'Section'),
              items: sections
                  .map((s) => DropdownMenuItem(
                      value: s.id, child: Text('Section ${s.name}')))
                  .toList(),
              onChanged: (v) => setD(() => secId = v ?? secId),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            CatalystButton(
              label:
                  'Exam Date: ${examDate.toIso8601String().split('T').first}',
              variant: CatalystButtonVariant.secondary,
              onPressed: () async {
                final picked = await showDatePicker(
                  context: ctx,
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                  initialDate: examDate,
                );
                if (picked != null) setD(() => examDate = picked);
              },
            ),
            const SizedBox(height: CatalystSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: CatalystTextField(
                    controller: maxCtrl,
                    label: 'Max Marks',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s12),
                Expanded(
                  child: CatalystTextField(
                    controller: passCtrl,
                    label: 'Pass Marks',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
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
            label: 'Schedule Subject',
            onPressed: () => Navigator.pop(context, true)),
      ],
    );
    if (ok == true) {
      await ref.read(examRepositoryProvider).createExamSubject(
            examId: exam.id,
            collegeId: collegeId,
            subjectId: subId,
            sectionId: secId,
            examDate: examDate,
            maxMarks: double.tryParse(maxCtrl.text) ?? 100,
            passMarks: double.tryParse(passCtrl.text) ?? 35,
          );
      _load();
    }
  }

  Future<void> _reviewMarksModal(Map<String, dynamic> es) async {
    final marks = await ref
        .read(examRepositoryProvider)
        .fetchMarksForSubject(es['id'].toString());
    if (!mounted) return;
    final commentCtrl = TextEditingController();
    final sub = es['subjects'] as Map<String, dynamic>?;
    final sec = es['sections'] as Map<String, dynamic>?;

    await showCatalystDialog<void>(
      context: context,
      maxWidth: 640,
      title: 'Marks Validation — ${sub?['code'] ?? ''} (Sec ${sec?['name'] ?? ''})',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (marks.isEmpty)
                const Text('Faculty has not entered marks for this paper yet.')
              else
                ...marks.map((m) {
                  final stu = m['students'] as Map<String, dynamic>?;
                  final status = (m['status'] ?? 'draft').toString();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: CatalystSpacing.s4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                            '${stu?['pin_number'] ?? '-'}  ${stu?['profiles']?['full_name'] ?? ''}'),
                        Row(
                          children: [
                            Text(m['is_absent'] == true
                                ? 'AB'
                                : '${m['marks_obtained'] ?? '-'} / ${es['max_marks']}'),
                            const SizedBox(width: CatalystSpacing.s8),
                            CatalystBadge(
                              label: status,
                              tone: status == 'validated' ||
                                      status == 'published'
                                  ? CatalystBadgeTone.success
                                  : status == 'submitted'
                                      ? CatalystBadgeTone.accent
                                      : CatalystBadgeTone.neutral,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              const Divider(height: CatalystSpacing.s24),
              CatalystTextField(
                controller: commentCtrl,
                label: 'Validation Comment (required when returning)',
              ),
              const SizedBox(height: CatalystSpacing.s12),
              Wrap(
                spacing: CatalystSpacing.s8,
                alignment: WrapAlignment.end,
                children: [
                  CatalystButton(
                    label: 'Return to Faculty',
                    variant: CatalystButtonVariant.secondary,
                    onPressed: marks.isEmpty
                        ? null
                        : () async {
                            await ref
                                .read(examRepositoryProvider)
                                .validateMarks(
                                  examSubjectId: es['id'].toString(),
                                  action: 'return',
                                  comment: commentCtrl.text.isEmpty
                                      ? 'Please verify entries'
                                      : commentCtrl.text,
                                );
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (mounted) {
                              CatalystToast.show(context, 'Marks returned.',
                                  tone: CatalystToastTone.warning);
                            }
                            _load();
                          },
                  ),
                  CatalystButton(
                    label: 'Approve & Validate',
                    onPressed: marks.isEmpty
                        ? null
                        : () async {
                            await ref
                                .read(examRepositoryProvider)
                                .validateMarks(
                                  examSubjectId: es['id'].toString(),
                                  action: 'approve',
                                  comment: commentCtrl.text,
                                );
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (mounted) {
                              CatalystToast.show(
                                  context, 'Marks validated & ready to publish.',
                                  tone: CatalystToastTone.success);
                            }
                            _load();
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

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Examinations & Marks Validation',
                style: Theme.of(context).textTheme.headlineSmall),
            Wrap(
              spacing: CatalystSpacing.s8,
              children: [
                CatalystButton(
                  label: 'Grading Scheme',
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.slidersHorizontal,
                  onPressed: () => _openGradingSchemes(collegeId),
                ),
                CatalystButton(
                  label: 'New Exam',
                  icon: LucideIcons.plus,
                  onPressed: () => _createExam(collegeId),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading exams...')
        else if (_exams.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.clipboardList,
            title: 'No exams created',
            message: 'Create an exam schedule to start marks & OMR tracking.',
          )
        else ...[
          ..._exams.map((exam) => Padding(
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
                          Text('${exam.name} (${exam.examType})',
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(
                            'Window: ${exam.startDate.toIso8601String().split('T').first} to ${exam.endDate.toIso8601String().split('T').first}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: CatalystSpacing.s8,
                        children: [
                          CatalystBadge(
                            label: exam.isPublished ? 'PUBLISHED' : 'DRAFT',
                            tone: exam.isPublished
                                ? CatalystBadgeTone.success
                                : CatalystBadgeTone.warning,
                          ),
                          CatalystButton(
                            label: 'Add Subject',
                            variant: CatalystButtonVariant.secondary,
                            size: CatalystButtonSize.compact,
                            onPressed: () => _addSubjectToExam(collegeId, exam),
                          ),
                          if (!exam.isPublished)
                            CatalystButton(
                              label: 'Publish Results',
                              size: CatalystButtonSize.compact,
                              onPressed: () async {
                                try {
                                  final count = await ref
                                      .read(examRepositoryProvider)
                                      .publishExamResults(exam.id);
                                  if (context.mounted) {
                                    CatalystToast.show(
                                      context,
                                      'Exam published ($count student results computed).',
                                      tone: CatalystToastTone.success,
                                    );
                                  }
                                  _load();
                                } catch (e) {
                                  if (context.mounted) {
                                    CatalystToast.show(
                                        context, 'Publish error: $e',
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
              )),
          const SizedBox(height: CatalystSpacing.s16),
          Text('Scheduled Exam Subjects (${_examSubjects.length})',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: CatalystSpacing.s8),
          ..._examSubjects.map((es) {
            final ex = es['exams'] as Map<String, dynamic>?;
            final sub = es['subjects'] as Map<String, dynamic>?;
            final sec = es['sections'] as Map<String, dynamic>?;
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
              child: CatalystCard(
                child: Wrap(
                  spacing: CatalystSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${ex?['name'] ?? 'Exam'}  —  ${sub?['code'] ?? ''} ${sub?['name'] ?? ''}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          'Section ${sec?['name'] ?? ''}  |  Max ${es['max_marks']} (Pass ${es['pass_marks']})  |  Date ${es['exam_date']}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    CatalystButton(
                      label: 'Validate Marks',
                      variant: CatalystButtonVariant.secondary,
                      size: CatalystButtonSize.compact,
                      onPressed: () => _reviewMarksModal(es),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _AdminResultsCardsTab extends ConsumerStatefulWidget {
  const _AdminResultsCardsTab();

  @override
  ConsumerState<_AdminResultsCardsTab> createState() =>
      _AdminResultsCardsTabState();
}

class _AdminResultsCardsTabState extends ConsumerState<_AdminResultsCardsTab> {
  String? _selectedStudentId;
  String? _selectedExamId;
  List<Map<String, dynamic>> _results = [];
  List<Map<String, dynamic>> _leaderboard = [];
  List<ExamItem> _exams = [];
  List<Map<String, dynamic>> _revals = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    final examRepo = ref.read(examRepositoryProvider);
    final exams = await examRepo.fetchExams(collegeId);
    final revals = await examRepo.fetchCollegeRevaluations(collegeId);
    if (mounted) {
      setState(() {
        _exams = exams.where((e) => e.isPublished).toList();
        _revals = revals;
      });
    }
  }

  Future<void> _loadExamAnalytics(String examId) async {
    setState(() => _selectedExamId = examId);
    final rows = await ref
        .read(examRepositoryProvider)
        .fetchExamResultsLeaderboard(examId);
    if (mounted) setState(() => _leaderboard = rows);
  }

  Future<void> _loadStudentResults(String studentId) async {
    setState(() {
      _selectedStudentId = studentId;
      _loading = true;
    });
    try {
      final rows = await ref
          .read(examRepositoryProvider)
          .fetchStudentResults(studentId);
      if (mounted) setState(() => _results = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final students = ref.watch(studentsListProvider).value ?? [];
    final collegeName =
        ref.watch(collegeProfileProvider).value?['name']?.toString() ??
            'Catalyst Institution';
    final selectedStudent =
        students.where((s) => s.id == _selectedStudentId).firstOrNull;

    final passedCount =
        _leaderboard.where((r) => r['verdict'] == 'pass').length;
    final passPct = _leaderboard.isEmpty
        ? 0.0
        : (passedCount * 100.0 / _leaderboard.length);

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Text('Exam Result Analytics & Toppers',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: CatalystSpacing.s12),
        if (_exams.isNotEmpty) ...[
          DropdownButtonFormField<String>(
            initialValue: _selectedExamId,
            decoration:
                const InputDecoration(labelText: 'Select Published Exam'),
            items: _exams
                .map((e) => DropdownMenuItem(value: e.id, child: Text(e.name)))
                .toList(),
            onChanged: (v) {
              if (v != null) _loadExamAnalytics(v);
            },
          ),
          if (_leaderboard.isNotEmpty) ...[
            const SizedBox(height: CatalystSpacing.s12),
            CatalystCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Candidates: ${_leaderboard.length}  |  Passed: $passedCount  |  Pass Rate: ${passPct.toStringAsFixed(1)}%',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s8),
                  ..._leaderboard.take(5).map((r) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: CatalystSpacing.s4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                '#${r['rank_in_class'] ?? '-'}  ${r['students']?['pin_number'] ?? ''} ${r['students']?['profiles']?['full_name'] ?? ''}'),
                            CatalystBadge(
                              label:
                                  '${r['percentage']}% (${r['grade'] ?? '-'})',
                              tone: r['verdict'] == 'pass'
                                  ? CatalystBadgeTone.success
                                  : CatalystBadgeTone.danger,
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
          const SizedBox(height: CatalystSpacing.s20),
        ],
        if (_revals.isNotEmpty) ...[
          Text('Re-evaluation Requests (${_revals.length})',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: CatalystSpacing.s8),
          ..._revals.map((rv) {
            final st = (rv['status'] ?? 'pending').toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
              child: CatalystCard(
                child: Wrap(
                  spacing: CatalystSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rv['students']?['pin_number'] ?? ''} ${rv['students']?['profiles']?['full_name'] ?? ''} — ${rv['exam_subjects']?['subjects']?['code'] ?? ''}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          'Old Marks: ${rv['old_marks']} | New: ${rv['new_marks'] ?? '-'} | Reason: ${rv['reason']}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      children: [
                        CatalystBadge(label: st.toUpperCase()),
                        if (st == 'pending')
                          CatalystButton(
                            label: 'Decide',
                            size: CatalystButtonSize.compact,
                            onPressed: () async {
                              final newMarksCtrl = TextEditingController(
                                  text: (rv['old_marks'] ?? '').toString());
                              final commentCtrl = TextEditingController();
                              var action = 'approved';
                              final ok = await showCatalystDialog<bool>(
                                context: context,
                                title: 'Decide Re-evaluation',
                                content: StatefulBuilder(
                                  builder: (ctx, setD) => Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      DropdownButtonFormField<String>(
                                        initialValue: action,
                                        decoration: const InputDecoration(
                                            labelText: 'Decision'),
                                        items: const [
                                          DropdownMenuItem(
                                              value: 'approved',
                                              child: Text('Approve & Update')),
                                          DropdownMenuItem(
                                              value: 'rejected',
                                              child: Text('Reject (No Change)')),
                                        ],
                                        onChanged: (v) =>
                                            setD(() => action = v ?? 'approved'),
                                      ),
                                      const SizedBox(
                                          height: CatalystSpacing.s8),
                                      CatalystTextField(
                                        controller: newMarksCtrl,
                                        label: 'Revised Marks',
                                        keyboardType: TextInputType.number,
                                      ),
                                      const SizedBox(
                                          height: CatalystSpacing.s8),
                                      CatalystTextField(
                                          controller: commentCtrl,
                                          label: 'Remarks'),
                                    ],
                                  ),
                                ),
                                actions: [
                                  CatalystButton(
                                      label: 'Cancel',
                                      variant: CatalystButtonVariant.ghost,
                                      onPressed: () =>
                                          Navigator.pop(context, false)),
                                  CatalystButton(
                                      label: 'Confirm',
                                      onPressed: () =>
                                          Navigator.pop(context, true)),
                                ],
                              );
                              if (ok == true) {
                                await ref
                                    .read(examRepositoryProvider)
                                    .decideRevaluation(
                                      requestId: rv['id'].toString(),
                                      decision: action,
                                      newMarks: action == 'approved'
                                          ? double.tryParse(newMarksCtrl.text)
                                          : null,
                                      comment: commentCtrl.text,
                                    );
                                _loadMeta();
                              }
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: CatalystSpacing.s20),
        ],
        Text('Report Cards & Hall Tickets',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: CatalystSpacing.s12),
        if (students.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.graduationCap,
            title: 'No students found',
            message: 'Enroll students to generate report cards & hall tickets.',
          )
        else ...[
          DropdownButtonFormField<String>(
            initialValue: _selectedStudentId,
            decoration: const InputDecoration(labelText: 'Select Student'),
            items: students
                .map((s) => DropdownMenuItem(
                      value: s.id,
                      child: Text(
                          '${s.pinNumber} — ${s.profiles?['full_name'] ?? 'Student'}'),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) _loadStudentResults(v);
            },
          ),
          const SizedBox(height: CatalystSpacing.s16),
          if (selectedStudent != null)
            Wrap(
              spacing: CatalystSpacing.s12,
              children: [
                CatalystButton(
                  label: 'Generate Hall Ticket PDF',
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.ticket,
                  onPressed: () async {
                    final examSubs = await ref
                        .read(examRepositoryProvider)
                        .fetchCollegeExamSubjects(selectedStudent.collegeId);
                    final schedule = examSubs
                        .map((e) => {
                              'subject':
                                  '${e['subjects']?['code'] ?? ''} ${e['subjects']?['name'] ?? ''}',
                              'date': e['exam_date']?.toString() ?? '-',
                              'max_marks': e['max_marks'] ?? 100,
                            })
                        .toList();
                    final bytes = await CatalystPdfService.buildHallTicketPdf(
                      collegeName: collegeName,
                      examName: 'Current Term Examinations',
                      studentName:
                          selectedStudent.profiles?['full_name']?.toString() ??
                              'Student',
                      pinNumber: selectedStudent.pinNumber,
                      ticketNo: 'HT-${selectedStudent.pinNumber}',
                      schedule: schedule,
                    );
                    await CatalystPdfService.shareOrPrintPdf(
                      bytes: bytes,
                      filename: 'HallTicket_${selectedStudent.pinNumber}.pdf',
                    );
                  },
                ),
              ],
            ),
          const SizedBox(height: CatalystSpacing.s16),
          if (_loading)
            const CatalystLoadingState(message: 'Loading published results...')
          else if (_selectedStudentId != null && _results.isEmpty)
            const Text('No published results for this student yet.')
          else
            ..._results.map((r) {
              final verdict = (r['verdict'] ?? 'pass').toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Wrap(
                    spacing: CatalystSpacing.s12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${r['exams']?['name'] ?? 'Exam'}  (${r['terms']?['name'] ?? ''})',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Total: ${r['total_marks']}/${r['max_total']}  |  ${r['percentage']}%  |  Grade ${r['grade'] ?? '-'}  |  SGPA ${r['sgpa'] ?? '-'}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: CatalystSpacing.s8,
                        children: [
                          CatalystBadge(
                            label: verdict.toUpperCase(),
                            tone: verdict == 'pass'
                                ? CatalystBadgeTone.success
                                : CatalystBadgeTone.danger,
                          ),
                          CatalystButton(
                            label: 'Report Card PDF',
                            variant: CatalystButtonVariant.secondary,
                            size: CatalystButtonSize.compact,
                            icon: LucideIcons.fileText,
                            onPressed: selectedStudent == null
                                ? null
                                : () async {
                                    final subs = await ref
                                        .read(examRepositoryProvider)
                                        .fetchResultSubjects(
                                            r['id'].toString());
                                    final bytes = await CatalystPdfService
                                        .buildReportCardPdf(
                                      collegeName: collegeName,
                                      examName:
                                          r['exams']?['name']?.toString() ??
                                              'Exam',
                                      studentName: selectedStudent
                                              .profiles?['full_name']
                                              ?.toString() ??
                                          'Student',
                                      pinNumber: selectedStudent.pinNumber,
                                      totalMarks:
                                          (r['total_marks'] as num).toDouble(),
                                      maxTotal:
                                          (r['max_total'] as num).toDouble(),
                                      percentage:
                                          (r['percentage'] as num).toDouble(),
                                      grade: r['grade']?.toString() ?? '-',
                                      sgpa: (r['sgpa'] as num?)?.toDouble(),
                                      verdict: verdict,
                                      subjects: subs,
                                    );
                                    await CatalystPdfService.shareOrPrintPdf(
                                      bytes: bytes,
                                      filename:
                                          'ReportCard_${selectedStudent.pinNumber}.pdf',
                                    );
                                  },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ],
    );
  }
}

class _AdminFeesTab extends ConsumerStatefulWidget {
  const _AdminFeesTab();

  @override
  ConsumerState<_AdminFeesTab> createState() => _AdminFeesTabState();
}

class _AdminFeesTabState extends ConsumerState<_AdminFeesTab> {
  List<FeeStructureItem> _structures = [];
  List<FeeAllocationItem> _allocations = [];
  bool _loading = true;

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
      final repo = ref.read(operationsRepositoryProvider);
      final s = await repo.fetchFeeStructures(collegeId);
      final a = await repo.fetchCollegeFeeAllocations(collegeId);
      if (mounted) {
        setState(() {
          _structures = s;
          _allocations = a;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createFeeStructure(String collegeId) async {
    final years = ref.read(academicYearsProvider).value ?? [];
    final progs = ref.read(programsProvider).value ?? [];
    if (years.isEmpty || progs.isEmpty) {
      CatalystToast.show(context, 'Create Academic Year & Program first.',
          tone: CatalystToastTone.warning);
      return;
    }
    final nameCtrl = TextEditingController(text: 'Tuition Fee 2026-27');
    final amtCtrl = TextEditingController(text: '45000');
    var ayId = years.first.id;
    var progId = progs.first.id;
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Create Fee Structure',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(controller: nameCtrl, label: 'Fee Name'),
            const SizedBox(height: CatalystSpacing.s12),
            CatalystTextField(
              controller: amtCtrl,
              label: 'Amount',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: CatalystSpacing.s12),
            DropdownButtonFormField<String>(
              initialValue: progId,
              decoration: const InputDecoration(labelText: 'Program'),
              items: progs
                  .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                  .toList(),
              onChanged: (v) => setD(() => progId = v ?? progId),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            DropdownButtonFormField<String>(
              initialValue: ayId,
              decoration: const InputDecoration(labelText: 'Academic Year'),
              items: years
                  .map((y) => DropdownMenuItem(value: y.id, child: Text(y.name)))
                  .toList(),
              onChanged: (v) => setD(() => ayId = v ?? ayId),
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
            label: 'Create',
            onPressed: () => Navigator.pop(context, true)),
      ],
    );
    if (ok == true) {
      await ref.read(operationsRepositoryProvider).createFeeStructure(
            collegeId: collegeId,
            academicYearId: ayId,
            programId: progId,
            name: nameCtrl.text,
            totalAmount: double.tryParse(amtCtrl.text) ?? 0,
            dueDate: DateTime.now().add(const Duration(days: 30)),
          );
      _load();
    }
  }

  Future<void> _recordPaymentModal(FeeAllocationItem a) async {
    final balance = (a.assignedAmount - a.discountAmount - a.paidAmount)
        .clamp(0.0, double.infinity);
    final amtCtrl = TextEditingController(text: balance.toStringAsFixed(0));
    final refCtrl = TextEditingController();
    var mode = 'cash';
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Record Fee Payment — ${a.students?['pin_number'] ?? ''}',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(
              controller: amtCtrl,
              label: 'Amount Paid',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: CatalystSpacing.s12),
            DropdownButtonFormField<String>(
              initialValue: mode,
              decoration: const InputDecoration(labelText: 'Payment Mode'),
              items: const [
                DropdownMenuItem(value: 'cash', child: Text('Cash')),
                DropdownMenuItem(value: 'upi', child: Text('UPI')),
                DropdownMenuItem(value: 'bank', child: Text('Bank Transfer')),
                DropdownMenuItem(value: 'cheque', child: Text('Cheque')),
              ],
              onChanged: (v) => setD(() => mode = v ?? 'cash'),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            CatalystTextField(
                controller: refCtrl, label: 'Transaction Reference (optional)'),
          ],
        ),
      ),
      actions: [
        CatalystButton(
            label: 'Cancel',
            variant: CatalystButtonVariant.ghost,
            onPressed: () => Navigator.pop(context, false)),
        CatalystButton(
            label: 'Save Payment',
            onPressed: () => Navigator.pop(context, true)),
      ],
    );
    if (ok == true) {
      final res = await ref.read(operationsRepositoryProvider).recordFeePayment(
            allocationId: a.id,
            amountPaid: double.tryParse(amtCtrl.text) ?? 0,
            paymentMode: mode,
            transactionRef: refCtrl.text,
          );
      if (mounted) {
        CatalystToast.show(
          context,
          'Payment recorded. Receipt: ${res['receipt_number']}',
          tone: CatalystToastTone.success,
        );
      }
      _load();
    }
  }

  Future<void> _viewReceipts(FeeAllocationItem a) async {
    final payments = await ref
        .read(operationsRepositoryProvider)
        .fetchPaymentsForAllocation(a.id);
    final collegeName =
        ref.read(collegeProfileProvider).value?['name']?.toString() ??
            'Catalyst College';
    if (!mounted) return;

    await showCatalystDialog<void>(
      context: context,
      title: 'Fee Receipts — ${a.students?['pin_number'] ?? ''}',
      content: payments.isEmpty
          ? const Text('No payments recorded yet.')
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: payments
                  .map((p) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: CatalystSpacing.s8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${p.receiptNumber} | INR ${p.amountPaid.toStringAsFixed(0)} (${p.paymentMode})',
                              ),
                            ),
                            CatalystButton(
                              label: 'Receipt PDF',
                              variant: CatalystButtonVariant.secondary,
                              size: CatalystButtonSize.compact,
                              onPressed: () async {
                                final bytes =
                                    await CatalystPdfService.buildFeeReceiptPdf(
                                  collegeName: collegeName,
                                  receiptNumber: p.receiptNumber,
                                  paymentDate: p.paymentDate
                                      .toIso8601String()
                                      .split('T')
                                      .first,
                                  studentName: a.students?['profiles']
                                              ?['full_name']
                                          ?.toString() ??
                                      'Student',
                                  pinNumber:
                                      a.students?['pin_number']?.toString() ??
                                          '-',
                                  feeName:
                                      a.feeStructures?['name']?.toString() ??
                                          'Term Fee',
                                  assignedAmount: a.assignedAmount,
                                  discountAmount: a.discountAmount,
                                  amountPaid: p.amountPaid,
                                  totalPaid: a.paidAmount,
                                  paymentMode: p.paymentMode,
                                  transactionRef: p.transactionRef,
                                );
                                await CatalystPdfService.shareOrPrintPdf(
                                  bytes: bytes,
                                  filename: '${p.receiptNumber}.pdf',
                                );
                              },
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
      actions: [
        CatalystButton(
            label: 'Close',
            variant: CatalystButtonVariant.ghost,
            onPressed: () => Navigator.pop(context)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    final students = ref.watch(studentsListProvider).value ?? [];
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Fee Structures & Collections',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'New Fee Structure',
              icon: LucideIcons.plus,
              onPressed: () => _createFeeStructure(collegeId),
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading fees...')
        else ...[
          for (final fs in _structures)
            Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
              child: CatalystCard(
                child: Wrap(
                  spacing: CatalystSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(fs.name,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                            'Amount: ${fs.totalAmount.toStringAsFixed(0)}  |  Due: ${fs.dueDate.toIso8601String().split('T').first}'),
                      ],
                    ),
                    CatalystButton(
                      label: 'Allocate to All (${students.length})',
                      variant: CatalystButtonVariant.secondary,
                      size: CatalystButtonSize.compact,
                      onPressed: students.isEmpty
                          ? null
                          : () async {
                              final count = await ref
                                  .read(operationsRepositoryProvider)
                                  .allocateFeeToCollegeStudents(
                                    collegeId: collegeId,
                                    feeStructureId: fs.id,
                                    amount: fs.totalAmount,
                                    studentIds:
                                        students.map((s) => s.id).toList(),
                                  );
                              if (context.mounted) {
                                CatalystToast.show(
                                    context, 'Allocated to $count students.',
                                    tone: CatalystToastTone.success);
                              }
                              _load();
                            },
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: CatalystSpacing.s16),
          Text('Student Fee Ledger (${_allocations.length})',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: CatalystSpacing.s8),
          ..._allocations.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Wrap(
                    spacing: CatalystSpacing.s12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${a.students?['pin_number'] ?? '-'} — ${a.students?['profiles']?['full_name'] ?? 'Student'}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            '${a.feeStructures?['name'] ?? 'Fee'} | Paid: ${a.paidAmount.toStringAsFixed(0)} / ${(a.assignedAmount - a.discountAmount).toStringAsFixed(0)} (Concession: ${a.discountAmount.toStringAsFixed(0)})',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: CatalystSpacing.s8,
                        children: [
                          CatalystBadge(
                            label: a.status.toUpperCase(),
                            tone: a.status == 'paid'
                                ? CatalystBadgeTone.success
                                : CatalystBadgeTone.warning,
                          ),
                          CatalystButton(
                            label: 'Concession',
                            variant: CatalystButtonVariant.ghost,
                            size: CatalystButtonSize.compact,
                            onPressed: () async {
                              final discCtrl = TextEditingController(
                                  text: a.discountAmount.toStringAsFixed(0));
                              final ok = await showCatalystDialog<bool>(
                                context: context,
                                title: 'Fee Concession / Scholarship',
                                content: CatalystTextField(
                                  controller: discCtrl,
                                  label: 'Discount Amount',
                                  keyboardType: TextInputType.number,
                                ),
                                actions: [
                                  CatalystButton(
                                      label: 'Cancel',
                                      variant: CatalystButtonVariant.ghost,
                                      onPressed: () =>
                                          Navigator.pop(context, false)),
                                  CatalystButton(
                                      label: 'Apply',
                                      onPressed: () =>
                                          Navigator.pop(context, true)),
                                ],
                              );
                              if (ok == true) {
                                await ref
                                    .read(operationsRepositoryProvider)
                                    .updateFeeDiscount(
                                      allocationId: a.id,
                                      discountAmount:
                                          double.tryParse(discCtrl.text) ?? 0,
                                      assignedAmount: a.assignedAmount,
                                      paidAmount: a.paidAmount,
                                    );
                                _load();
                              }
                            },
                          ),
                          if (a.paidAmount > 0)
                            CatalystButton(
                              label: 'Receipts',
                              variant: CatalystButtonVariant.secondary,
                              size: CatalystButtonSize.compact,
                              onPressed: () => _viewReceipts(a),
                            ),
                          if (a.status != 'paid')
                            CatalystButton(
                              label: 'Record Payment',
                              size: CatalystButtonSize.compact,
                              onPressed: () => _recordPaymentModal(a),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ],
    );
  }
}

class _AdminCertificatesTab extends ConsumerStatefulWidget {
  const _AdminCertificatesTab();

  @override
  ConsumerState<_AdminCertificatesTab> createState() =>
      _AdminCertificatesTabState();
}

class _AdminCertificatesTabState extends ConsumerState<_AdminCertificatesTab> {
  List<Map<String, dynamic>> _templates = [];
  List<Map<String, dynamic>> _issued = [];
  bool _loading = true;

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
      final repo = ref.read(operationsRepositoryProvider);
      final t = await repo.fetchCertificateTemplates(collegeId);
      final c = await repo.fetchCollegeCertificates(collegeId);
      if (mounted) {
        setState(() {
          _templates = t;
          _issued = c;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    final collegeName =
        ref.watch(collegeProfileProvider).value?['name']?.toString() ??
            'Catalyst College';
    final students = ref.watch(studentsListProvider).value ?? [];
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Certificates & QR Verification',
                style: Theme.of(context).textTheme.headlineSmall),
            Wrap(
              spacing: CatalystSpacing.s8,
              children: [
                CatalystButton(
                  label: 'Add Template',
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.plus,
                  onPressed: () async {
                    final nameCtrl =
                        TextEditingController(text: 'Bonafide Certificate');
                    var type = 'bonafide';
                    final ok = await showCatalystDialog<bool>(
                      context: context,
                      title: 'New Certificate Template',
                      content: StatefulBuilder(
                        builder: (ctx, setD) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CatalystTextField(
                                controller: nameCtrl, label: 'Template Name'),
                            const SizedBox(height: CatalystSpacing.s12),
                            DropdownButtonFormField<String>(
                              initialValue: type,
                              decoration:
                                  const InputDecoration(labelText: 'Type'),
                              items: const [
                                DropdownMenuItem(
                                    value: 'bonafide', child: Text('Bonafide')),
                                DropdownMenuItem(
                                    value: 'transfer', child: Text('Transfer')),
                                DropdownMenuItem(
                                    value: 'conduct', child: Text('Conduct')),
                                DropdownMenuItem(
                                    value: 'merit', child: Text('Merit')),
                              ],
                              onChanged: (v) =>
                                  setD(() => type = v ?? 'bonafide'),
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
                            label: 'Save',
                            onPressed: () => Navigator.pop(context, true)),
                      ],
                    );
                    if (ok == true) {
                      await ref
                          .read(operationsRepositoryProvider)
                          .createCertificateTemplate(
                            collegeId: collegeId,
                            name: nameCtrl.text,
                            templateType: type,
                            templateHtml:
                                '<h1>{{college}}</h1><p>{{student}} ({{pin}})</p>',
                          );
                      _load();
                    }
                  },
                ),
                CatalystButton(
                  label: 'Issue Certificate',
                  icon: LucideIcons.award,
                  onPressed: (_templates.isEmpty || students.isEmpty)
                      ? null
                      : () async {
                          var tplId = _templates.first['id'].toString();
                          var stuId = students.first.id;
                          final ok = await showCatalystDialog<bool>(
                            context: context,
                            title: 'Issue Institutional Certificate',
                            content: StatefulBuilder(
                              builder: (ctx, setD) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  DropdownButtonFormField<String>(
                                    initialValue: tplId,
                                    decoration: const InputDecoration(
                                        labelText: 'Template'),
                                    items: _templates
                                        .map((t) => DropdownMenuItem(
                                            value: t['id'].toString(),
                                            child: Text(t['name'].toString())))
                                        .toList(),
                                    onChanged: (v) =>
                                        setD(() => tplId = v ?? tplId),
                                  ),
                                  const SizedBox(height: CatalystSpacing.s12),
                                  DropdownButtonFormField<String>(
                                    initialValue: stuId,
                                    decoration: const InputDecoration(
                                        labelText: 'Student'),
                                    items: students
                                        .map((s) => DropdownMenuItem(
                                            value: s.id,
                                            child: Text(
                                                '${s.pinNumber} — ${s.profiles?['full_name'] ?? 'Student'}')))
                                        .toList(),
                                    onChanged: (v) =>
                                        setD(() => stuId = v ?? stuId),
                                  ),
                                ],
                              ),
                            ),
                            actions: [
                              CatalystButton(
                                  label: 'Cancel',
                                  variant: CatalystButtonVariant.ghost,
                                  onPressed: () =>
                                      Navigator.pop(context, false)),
                              CatalystButton(
                                  label: 'Issue & Sign',
                                  onPressed: () =>
                                      Navigator.pop(context, true)),
                            ],
                          );
                          if (ok == true) {
                            final issued = await ref
                                .read(operationsRepositoryProvider)
                                .issueCertificate(
                                    templateId: tplId, studentId: stuId);
                            await Clipboard.setData(ClipboardData(
                                text:
                                    issued['verification_token'].toString()));
                            if (context.mounted) {
                              CatalystToast.show(
                                context,
                                'Certificate ${issued['certificate_number']} issued. Token copied.',
                                tone: CatalystToastTone.success,
                              );
                            }
                            _load();
                          }
                        },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading certificates...')
        else if (_issued.isEmpty)
          CatalystEmptyState(
            icon: LucideIcons.award,
            title: 'No issued certificates',
            message: _templates.isEmpty
                ? 'Create a template first, then issue QR-verified certificates.'
                : 'Use Issue Certificate above to generate signed records.',
          )
        else
          ..._issued.map((c) {
            final revoked = c['is_revoked'] == true;
            final stuName =
                c['students']?['profiles']?['full_name']?.toString() ??
                    'Student';
            final pin = c['students']?['pin_number']?.toString() ?? '-';
            final tplName =
                c['certificate_templates']?['name']?.toString() ??
                    'Certificate';
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
              child: CatalystCard(
                child: Wrap(
                  spacing: CatalystSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$tplName — $stuName ($pin)',
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          'Serial: ${c['certificate_number']}  |  Issued: ${c['issue_date']}  |  Token: ${c['verification_token']}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      children: [
                        CatalystBadge(
                          label: revoked ? 'REVOKED' : 'VALID',
                          tone: revoked
                              ? CatalystBadgeTone.danger
                              : CatalystBadgeTone.success,
                        ),
                        CatalystButton(
                          label: 'PDF',
                          variant: CatalystButtonVariant.secondary,
                          size: CatalystButtonSize.compact,
                          onPressed: () async {
                            final bytes =
                                await CatalystPdfService.buildCertificatePdf(
                              collegeName: collegeName,
                              certificateTitle: tplName,
                              studentName: stuName,
                              pinNumber: pin,
                              serialNumber:
                                  c['certificate_number']?.toString() ?? '',
                              verificationToken:
                                  c['verification_token']?.toString() ?? '',
                              issueDate: c['issue_date']?.toString() ?? '',
                            );
                            await CatalystPdfService.shareOrPrintPdf(
                              bytes: bytes,
                              filename: '${c['certificate_number']}.pdf',
                            );
                          },
                        ),
                        if (!revoked)
                          CatalystButton(
                            label: 'Revoke',
                            variant: CatalystButtonVariant.destructive,
                            size: CatalystButtonSize.compact,
                            onPressed: () async {
                              await ref
                                  .read(operationsRepositoryProvider)
                                  .revokeCertificate(c['id'].toString());
                              _load();
                            },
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
