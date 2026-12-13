import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/pdf_generator_service.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../exams/data/exam_repository.dart';

/// Student Attendance Subject Breakdown, What-If Calculator & Weekly Timetable.
class StudentAttendanceTimetableScreen extends ConsumerStatefulWidget {
  const StudentAttendanceTimetableScreen({
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final int initialTab;
  final bool standaloneSection;

  @override
  ConsumerState<StudentAttendanceTimetableScreen> createState() =>
      _StudentAttendanceTimetableScreenState();
}

class _StudentAttendanceTimetableScreenState
    extends ConsumerState<StudentAttendanceTimetableScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  List<Map<String, dynamic>> _summaries = [];
  List<Map<String, dynamic>> _recent = [];
  List<Map<String, dynamic>> _timetable = [];
  RealtimeChannel? _attChannel;
  double _whatIfTarget = 75.0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
    _load();
  }

  @override
  void didUpdateWidget(
      covariant StudentAttendanceTimetableScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tabCtrl.index = widget.initialTab.clamp(0, 1);
    }
  }

  @override
  void dispose() {
    _attChannel?.unsubscribe();
    _tabCtrl.dispose();
    super.dispose();
  }

  void _subscribeRealtime(String studentId) {
    _attChannel?.unsubscribe();
    _attChannel = Supabase.instance.client
        .channel('public:attendance_summary:$studentId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'attendance_summary',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'student_id',
            value: studentId,
          ),
          callback: (_) async {
            final attRepo = ref.read(attendanceRepositoryProvider);
            final s = await attRepo.fetchStudentAttendanceSummary(studentId);
            final r = await attRepo.fetchStudentRecentAttendanceRecords(studentId);
            if (mounted) {
              setState(() {
                _summaries = s;
                _recent = r;
              });
            }
          },
        )
        .subscribe();
  }

  Future<void> _load() async {
    final collegeId = ref.read(collegeIdProvider);
    setState(() => _loading = true);
    try {
      final attRepo = ref.read(attendanceRepositoryProvider);
      final stuId = await attRepo.fetchStudentIdForCurrentUser();
      if (stuId != null) {
        _subscribeRealtime(stuId);
        final s = await attRepo.fetchStudentAttendanceSummary(stuId);
        final r = await attRepo.fetchStudentRecentAttendanceRecords(stuId);
        final tt = collegeId != null
            ? await attRepo.fetchTimetables(collegeId)
            : <Map<String, dynamic>>[];
        if (mounted) {
          setState(() {
            _summaries = s;
            _recent = r;
            _timetable = tt;
          });
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _whatIfMessage(int attended, int total, double targetPct) {
    if (total <= 0) return 'No attendance sessions recorded yet.';
    final t = targetPct / 100.0;
    final current = attended / total;
    if (current < t) {
      final needed = (((t * total) - attended) / (1.0 - t)).ceil();
      return 'Attend $needed consecutive class(es) to reach ${targetPct.toStringAsFixed(0)}%.';
    } else {
      final spare = ((attended - (t * total)) / t).floor();
      return spare <= 0
          ? 'Right on target; missing the next class drops you below ${targetPct.toStringAsFixed(0)}%.'
          : 'Safe margin: you may miss up to $spare class(es) and stay above ${targetPct.toStringAsFixed(0)}%.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const days = {1: 'Mon', 2: 'Tue', 3: 'Wed', 4: 'Thu', 5: 'Fri', 6: 'Sat'};

    var totalAttended = 0;
    var totalSessions = 0;
    for (final s in _summaries) {
      totalSessions += (s['total_sessions'] as num?)?.toInt() ?? 0;
      totalAttended += ((s['present_count'] as num?)?.toInt() ?? 0) +
          ((s['excused_count'] as num?)?.toInt() ?? 0) +
          ((s['late_count'] as num?)?.toInt() ?? 0);
    }
    final overallPct =
        totalSessions == 0 ? 100.0 : (totalAttended * 100.0 / totalSessions);

    final pages = [
      ListView(
        padding: const EdgeInsets.all(CatalystSpacing.s24),
        children: [
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Attendance What-If Calculator',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: CatalystSpacing.s8),
                Text(
                  'Overall: ${overallPct.toStringAsFixed(1)}% ($totalAttended / $totalSessions classes)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: _whatIfTarget,
                  min: 60,
                  max: 95,
                  divisions: 7,
                  label: '${_whatIfTarget.toStringAsFixed(0)}%',
                  onChanged: (v) => setState(() => _whatIfTarget = v),
                ),
                Text(
                  _whatIfMessage(totalAttended, totalSessions, _whatIfTarget),
                  style: TextStyle(
                    color: overallPct < _whatIfTarget ? c.warning : c.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: CatalystSpacing.s20),
          Text('Subject-Wise Attendance',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: CatalystSpacing.s8),
          if (_summaries.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.calendarCheck,
              title: 'No attendance marked yet',
              message: 'Subject percentages appear once faculty record sessions.',
            )
          else
            ..._summaries.map((s) {
              final pct = (s['percentage'] as num?)?.toDouble() ?? 100.0;
              final sub = s['subjects'] as Map<String, dynamic>?;
              final att = ((s['present_count'] as num?)?.toInt() ?? 0) +
                  ((s['excused_count'] as num?)?.toInt() ?? 0) +
                  ((s['late_count'] as num?)?.toInt() ?? 0);
              final tot = (s['total_sessions'] as num?)?.toInt() ?? 0;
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
                            '${sub?['code'] ?? ''} — ${sub?['name'] ?? 'Subject'}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            _whatIfMessage(att, tot, _whatIfTarget),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      CatalystBadge(
                        label: '${pct.toStringAsFixed(1)}% ($att/$tot)',
                        tone: pct < _whatIfTarget
                            ? CatalystBadgeTone.danger
                            : CatalystBadgeTone.success,
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: CatalystSpacing.s20),
          Text('Recent Attendance Log',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: CatalystSpacing.s8),
          ..._recent.map((r) {
            final sess = r['attendance_sessions'] as Map<String, dynamic>?;
            final status = (r['status'] ?? 'present').toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s4),
              child: CatalystCard(
                padding: const EdgeInsets.all(CatalystSpacing.s12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${sess?['session_date'] ?? ''} | ${sess?['subjects']?['code'] ?? ''} ${sess?['topic_covered'] ?? ''}',
                      ),
                    ),
                    CatalystBadge(
                      label: status.toUpperCase(),
                      tone: status == 'present' || status == 'excused'
                          ? CatalystBadgeTone.success
                          : CatalystBadgeTone.danger,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
      ListView(
        padding: const EdgeInsets.all(CatalystSpacing.s24),
        children: [
          if (_timetable.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.calendar,
              title: 'No timetable published',
              message:
                  'Your class timetable will appear once published by the admin.',
            )
          else
            ..._timetable.map((row) {
              final slot = row['timetable_slots'] as Map<String, dynamic>?;
              final sub = row['subjects'] as Map<String, dynamic>?;
              return Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Wrap(
                    spacing: CatalystSpacing.s12,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(
                        '${days[row['day_of_week']] ?? 'Day'} | ${slot?['name'] ?? ''} (${slot?['start_time'] ?? ''}-${slot?['end_time'] ?? ''})',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        '${sub?['code'] ?? ''} ${sub?['name'] ?? ''} | Room ${row['rooms']?['name'] ?? '-'}',
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    ];

    if (widget.standaloneSection) {
      return _loading
          ? const CatalystLoadingState(message: 'Loading attendance records...')
          : pages[widget.initialTab.clamp(0, pages.length - 1)];
    }

    return Column(
      children: [
        TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Attendance & What-If'),
            Tab(text: 'Weekly Timetable'),
          ],
        ),
        const Divider(height: 1),
        Expanded(
          child: _loading
              ? const CatalystLoadingState(
                  message: 'Loading attendance records...')
              : TabBarView(
                  controller: _tabCtrl,
                  children: pages,
                ),
        ),
      ],
    );
  }
}

/// Student Exams, Results (SGPA/CGPA + Report Card PDF), Model Papers & Timed Quizzes.
class StudentExamsQuizzesScreen extends ConsumerStatefulWidget {
  const StudentExamsQuizzesScreen({
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final int initialTab;
  final bool standaloneSection;

  @override
  ConsumerState<StudentExamsQuizzesScreen> createState() =>
      _StudentExamsQuizzesScreenState();
}

class _StudentExamsQuizzesScreenState
    extends ConsumerState<StudentExamsQuizzesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  String? _studentId;
  String _pinNumber = '';
  List<Map<String, dynamic>> _results = [];
  List<Map<String, dynamic>> _examSchedule = [];
  List<Map<String, dynamic>> _modelPapers = [];
  List<Map<String, dynamic>> _quizzes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 4, vsync: this, initialIndex: widget.initialTab);
    _load();
  }

  @override
  void didUpdateWidget(covariant StudentExamsQuizzesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tabCtrl.index = widget.initialTab.clamp(0, 3);
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final collegeId = ref.read(collegeIdProvider);
    setState(() => _loading = true);
    try {
      final attRepo = ref.read(attendanceRepositoryProvider);
      final examRepo = ref.read(examRepositoryProvider);
      final stuId = await attRepo.fetchStudentIdForCurrentUser();
      _studentId = stuId;

      if (stuId != null) {
        _results = await examRepo.fetchStudentResults(stuId);
      }
      if (collegeId != null) {
        final stuList = ref.read(studentsListProvider).value ?? [];
        _pinNumber =
            stuList.where((s) => s.id == stuId).firstOrNull?.pinNumber ?? '';
        _examSchedule = await examRepo.fetchCollegeExamSubjects(collegeId);
        _modelPapers = await examRepo.fetchModelPapers(collegeId);
        _quizzes = await examRepo.fetchQuizzes(collegeId);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _attemptQuiz(Map<String, dynamic> quiz) async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null || _studentId == null) return;
    final repo = ref.read(examRepositoryProvider);
    final questions = await repo.fetchQuizQuestions(quiz['id'].toString());
    if (questions.isEmpty) {
      if (mounted) {
        CatalystToast.show(context, 'This quiz has no questions yet.',
            tone: CatalystToastTone.warning);
      }
      return;
    }
    final attempt = await repo.startQuizAttempt(
      collegeId: collegeId,
      quizId: quiz['id'].toString(),
      studentId: _studentId!,
    );
    if (!mounted) return;

    final answers = <String, String>{};
    var remainingSecs =
        ((quiz['duration_minutes'] as num?)?.toInt() ?? 15) * 60;
    Map<String, dynamic>? submittedResult;
    var submittedAnswers = <Map<String, dynamic>>[];
    var submitting = false;

    await showDialog<void>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          return Dialog(
            child: _QuizRunnerBody(
              quizTitle: quiz['title'].toString(),
              initialSeconds: remainingSecs,
              questions: questions,
              answers: answers,
              submitting: submitting,
              submittedResult: submittedResult,
              submittedAnswers: submittedAnswers,
              onSelect: (qId, opt) => setD(() => answers[qId] = opt),
              onSubmit: () async {
                setD(() => submitting = true);
                try {
                  final res = await repo.submitQuizAttempt(
                    attemptId: attempt['id'].toString(),
                    answers: answers.entries
                        .map((e) => {
                              'quiz_question_id': e.key,
                              'selected_answer': e.value,
                            })
                        .toList(),
                  );
                  final review = await repo
                      .fetchQuizAttemptAnswers(attempt['id'].toString());
                  setD(() {
                    submittedResult = res;
                    submittedAnswers = review;
                    submitting = false;
                  });
                } catch (e) {
                  setD(() => submitting = false);
                  if (ctx.mounted) {
                    CatalystToast.show(ctx, 'Submission failed: $e',
                        tone: CatalystToastTone.danger);
                  }
                }
              },
              onClose: () => Navigator.pop(ctx),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openResultBreakdown(Map<String, dynamic> result) async {
    final repo = ref.read(examRepositoryProvider);
    final subs = await repo.fetchResultSubjects(result['id'].toString());
    if (!mounted) return;

    await showCatalystDialog<void>(
      context: context,
      maxWidth: 640,
      title: '${result['exams']?['name'] ?? 'Exam'} — Subject Breakdown',
      content: subs.isEmpty
          ? const Text('No subject-level breakdown recorded.')
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: subs.map((rs) {
                  final sub = rs['subjects'] as Map<String, dynamic>? ?? {};
                  final examSubId = rs['exam_subject_id']?.toString();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                    child: CatalystCard(
                      padding: const EdgeInsets.all(CatalystSpacing.s12),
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
                                '${sub['code'] ?? ''} ${sub['name'] ?? 'Subject'}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                'Marks: ${rs['marks_obtained'] ?? '-'} / ${rs['max_marks']}  |  Grade: ${rs['grade'] ?? '-'}  |  GP: ${rs['grade_points'] ?? '-'}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          if (examSubId != null && examSubId.isNotEmpty)
                            CatalystButton(
                              label: 'Request Revaluation',
                              variant: CatalystButtonVariant.secondary,
                              size: CatalystButtonSize.compact,
                              onPressed: () async {
                                final reasonCtrl = TextEditingController();
                                final confirm = await showCatalystDialog<bool>(
                                  context: context,
                                  title:
                                      'Revaluation — ${sub['code'] ?? 'Subject'}',
                                  content: CatalystTextField(
                                    controller: reasonCtrl,
                                    label: 'Justification / Remark',
                                    hint:
                                        'e.g. Request re-totaling of Part B Q3',
                                    maxLines: 3,
                                  ),
                                  actions: [
                                    CatalystButton(
                                      label: 'Cancel',
                                      variant: CatalystButtonVariant.ghost,
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                    ),
                                    CatalystButton(
                                      label: 'Submit Request',
                                      onPressed: () {
                                        if (reasonCtrl.text.trim().isEmpty) {
                                          return;
                                        }
                                        Navigator.pop(context, true);
                                      },
                                    ),
                                  ],
                                );
                                if (confirm != true) return;
                                try {
                                  await repo.submitRevaluationRequest(
                                    examSubjectId: examSubId,
                                    reason: reasonCtrl.text.trim(),
                                  );
                                  if (mounted) {
                                    CatalystToast.show(
                                      context,
                                      'Revaluation request submitted cleanly.',
                                      tone: CatalystToastTone.success,
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    CatalystToast.show(context, 'Failed: $e',
                                        tone: CatalystToastTone.danger);
                                  }
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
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
    final boot = ref.watch(bootControllerProvider).value;
    final collegeName =
        ref.watch(collegeProfileProvider).value?['name']?.toString() ??
            'Catalyst College';

    Widget buildBody() => TabBarView(
          controller: _tabCtrl,
          children: const [],
        );
    // Keep reference helper below unused-free: render selected tab or full TabBar.
    final _ = buildBody;

    return Column(
      children: [
        if (!widget.standaloneSection) ...[
          TabBar(
            controller: _tabCtrl,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: const [
              Tab(text: 'Results & Report Cards'),
              Tab(text: 'Exam Schedule & Hall Ticket'),
              Tab(text: 'Model Papers'),
              Tab(text: 'Quizzes'),
            ],
          ),
          const Divider(height: 1),
        ],
        Expanded(
          child: _loading
              ? const CatalystLoadingState(
                  message: 'Loading exams and academic resources...')
              : TabBarView(
                  controller: _tabCtrl,
                  physics: widget.standaloneSection
                      ? const NeverScrollableScrollPhysics()
                      : null,
                  children: [
                    ListView(
                      padding: const EdgeInsets.all(CatalystSpacing.s24),
                      children: [
                        if (_results.isEmpty)
                          const CatalystEmptyState(
                            icon: LucideIcons.award,
                            title: 'No published exam results',
                            message:
                                'Exam scores appear automatically once published by College Admin.',
                          )
                        else
                          ..._results.map((r) => Padding(
                                padding: const EdgeInsets.only(
                                    bottom: CatalystSpacing.s12),
                                child: CatalystCard(
                                  child: Wrap(
                                    spacing: CatalystSpacing.s12,
                                    runSpacing: CatalystSpacing.s8,
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${r['exams']?['name'] ?? 'Exam'} (${r['terms']?['name'] ?? ''})',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          Text(
                                            'Score: ${r['total_marks']}/${r['max_total']}  |  ${r['percentage']}%  |  Grade ${r['grade']}  |  SGPA ${r['sgpa'] ?? '-'}',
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
                                            label: (r['verdict'] ?? 'pass')
                                                .toString()
                                                .toUpperCase(),
                                            tone: r['verdict'] == 'pass'
                                                ? CatalystBadgeTone.success
                                                : CatalystBadgeTone.danger,
                                          ),
                                          CatalystButton(
                                            label: 'Subjects & Revaluation',
                                            variant:
                                                CatalystButtonVariant.ghost,
                                            size: CatalystButtonSize.compact,
                                            onPressed: () =>
                                                _openResultBreakdown(r),
                                          ),
                                          CatalystButton(
                                            label: 'Report Card PDF',
                                            variant:
                                                CatalystButtonVariant.secondary,
                                            size: CatalystButtonSize.compact,
                                            icon: LucideIcons.fileText,
                                            onPressed: () async {
                                              final subs = await ref
                                                  .read(examRepositoryProvider)
                                                  .fetchResultSubjects(
                                                      r['id'].toString());
                                              final bytes =
                                                  await CatalystPdfService
                                                      .buildReportCardPdf(
                                                collegeName: collegeName,
                                                examName: r['exams']?['name']
                                                        ?.toString() ??
                                                    'Exam',
                                                studentName: boot?.fullName ??
                                                    'Student',
                                                pinNumber: _pinNumber.isEmpty
                                                    ? 'STUDENT'
                                                    : _pinNumber,
                                                totalMarks:
                                                    (r['total_marks'] as num)
                                                        .toDouble(),
                                                maxTotal:
                                                    (r['max_total'] as num)
                                                        .toDouble(),
                                                percentage:
                                                    (r['percentage'] as num)
                                                        .toDouble(),
                                                grade: r['grade']?.toString() ??
                                                    '-',
                                                sgpa: (r['sgpa'] as num?)
                                                    ?.toDouble(),
                                                verdict: r['verdict']
                                                        ?.toString() ??
                                                    'pass',
                                                subjects: subs,
                                              );
                                              await CatalystPdfService
                                                  .shareOrPrintPdf(
                                                bytes: bytes,
                                                filename:
                                                    'ReportCard_${r['exams']?['name'] ?? 'Exam'}.pdf',
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                      ],
                    ),
                    ListView(
                      padding: const EdgeInsets.all(CatalystSpacing.s24),
                      children: [
                        Wrap(
                          spacing: CatalystSpacing.s12,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Text('Upcoming Examination Schedule',
                                style:
                                    Theme.of(context).textTheme.headlineSmall),
                            if (_examSchedule.isNotEmpty)
                              CatalystButton(
                                label: 'Download Hall Ticket PDF',
                                icon: LucideIcons.ticket,
                                onPressed: () async {
                                  final bytes = await CatalystPdfService
                                      .buildHallTicketPdf(
                                    collegeName: collegeName,
                                    examName: 'Current Term Examinations',
                                    studentName: boot?.fullName ?? 'Student',
                                    pinNumber: _pinNumber.isEmpty
                                        ? 'STUDENT'
                                        : _pinNumber,
                                    ticketNo: 'HT-${_pinNumber.isEmpty ? 'CATALYST' : _pinNumber}',
                                    schedule: _examSchedule
                                        .map((e) => {
                                              'subject':
                                                  '${e['subjects']?['code'] ?? ''} ${e['subjects']?['name'] ?? ''}',
                                              'date': e['exam_date']?.toString() ??
                                                  '-',
                                              'max_marks': e['max_marks'] ?? 100,
                                            })
                                        .toList(),
                                  );
                                  await CatalystPdfService.shareOrPrintPdf(
                                    bytes: bytes,
                                    filename: 'Catalyst_HallTicket.pdf',
                                  );
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: CatalystSpacing.s16),
                        if (_examSchedule.isEmpty)
                          const CatalystEmptyState(
                            icon: LucideIcons.calendar,
                            title: 'No upcoming exams',
                            message: 'Scheduled subject papers appear here.',
                          )
                        else
                          ..._examSchedule.map((es) => Padding(
                                padding: const EdgeInsets.only(
                                    bottom: CatalystSpacing.s8),
                                child: CatalystCard(
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${es['exams']?['name'] ?? 'Exam'} — ${es['subjects']?['code'] ?? ''} ${es['subjects']?['name'] ?? ''}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                        ),
                                      ),
                                      CatalystBadge(
                                          label:
                                              '${es['exam_date']} (${es['max_marks']}m)'),
                                    ],
                                  ),
                                ),
                              )),
                      ],
                    ),
                    ListView(
                      padding: const EdgeInsets.all(CatalystSpacing.s24),
                      children: [
                        if (_modelPapers.isEmpty)
                          const CatalystEmptyState(
                            icon: LucideIcons.fileText,
                            title: 'No model papers available',
                            message:
                                'Uploaded question & model papers appear here.',
                          )
                        else
                          ..._modelPapers.map((p) => Padding(
                                padding: const EdgeInsets.only(
                                    bottom: CatalystSpacing.s8),
                                child: CatalystCard(
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(p['title'].toString(),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall),
                                            Text(
                                              '${p['subjects']?['code'] ?? ''} | Year ${p['academic_year']}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      CatalystButton(
                                        label: 'Open PDF',
                                        variant:
                                            CatalystButtonVariant.secondary,
                                        size: CatalystButtonSize.compact,
                                        onPressed: () async {
                                          final url = await ref
                                              .read(examRepositoryProvider)
                                              .getModelPaperSignedUrl(
                                                  p['file_path'].toString());
                                          await launchUrl(Uri.parse(url));
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                      ],
                    ),
                    if (!(boot?.quizzesEnabled ?? true))
                      const Padding(
                        padding: EdgeInsets.all(CatalystSpacing.s24),
                        child: CatalystEmptyState(
                          icon: LucideIcons.ban,
                          title: 'Quizzes Module Disabled',
                          message:
                              'Your institution has disabled online quizzes on its current plan.',
                        ),
                      )
                    else
                      ListView(
                        padding: const EdgeInsets.all(CatalystSpacing.s24),
                        children: [
                          if (_quizzes.isEmpty)
                            const CatalystEmptyState(
                              icon: LucideIcons.circleCheckBig,
                              title: 'No quizzes open',
                              message:
                                  'Online auto-graded quizzes appear here when published.',
                            )
                          else
                            ..._quizzes.map((q) => Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: CatalystSpacing.s8),
                                  child: CatalystCard(
                                    child: Wrap(
                                      spacing: CatalystSpacing.s12,
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(q['title'].toString(),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium),
                                            Text(
                                              '${q['subjects']?['code'] ?? ''} | Duration: ${q['duration_minutes']} minutes',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                        CatalystButton(
                                          label: 'Attempt Quiz',
                                          size: CatalystButtonSize.compact,
                                          onPressed: () => _attemptQuiz(q),
                                        ),
                                      ],
                                    ),
                                  ),
                                )),
                        ],
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _QuizRunnerBody extends StatefulWidget {
  const _QuizRunnerBody({
    required this.quizTitle,
    required this.initialSeconds,
    required this.questions,
    required this.answers,
    required this.submitting,
    required this.submittedResult,
    required this.submittedAnswers,
    required this.onSelect,
    required this.onSubmit,
    required this.onClose,
  });

  final String quizTitle;
  final int initialSeconds;
  final List<Map<String, dynamic>> questions;
  final Map<String, String> answers;
  final bool submitting;
  final Map<String, dynamic>? submittedResult;
  final List<Map<String, dynamic>> submittedAnswers;
  final void Function(String qId, String opt) onSelect;
  final VoidCallback onSubmit;
  final VoidCallback onClose;

  @override
  State<_QuizRunnerBody> createState() => _QuizRunnerBodyState();
}

class _QuizRunnerBodyState extends State<_QuizRunnerBody> {
  late int _secondsLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.initialSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (widget.submittedResult != null) {
        _timer?.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        _timer?.cancel();
        widget.onSubmit();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680, maxHeight: 620),
      child: Padding(
        padding: const EdgeInsets.all(CatalystSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(widget.quizTitle,
                      style: Theme.of(context).textTheme.headlineSmall),
                ),
                if (widget.submittedResult == null)
                  CatalystBadge(
                    label: '$mins:$secs',
                    tone: CatalystBadgeTone.warning,
                  ),
              ],
            ),
            const SizedBox(height: CatalystSpacing.s12),
            if (widget.submittedResult != null) ...[
              CatalystCard(
                child: Column(
                  children: [
                    Text('Quiz Auto-Graded!',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: CatalystSpacing.s8),
                    Text(
                      'Score: ${widget.submittedResult!['score']} / ${widget.submittedResult!['max_score']}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CatalystSpacing.s12),
              if (widget.submittedAnswers.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.submittedAnswers.length,
                    itemBuilder: (_, idx) {
                      final ans = widget.submittedAnswers[idx];
                      final qq = ans['quiz_questions'] as Map<String, dynamic>? ?? {};
                      final snap = qq['question_snapshot_json']
                              as Map<String, dynamic>? ??
                          {};
                      final ok = ans['is_correct'] == true;
                      return Padding(
                        padding:
                            const EdgeInsets.only(bottom: CatalystSpacing.s8),
                        child: CatalystCard(
                          padding: const EdgeInsets.all(CatalystSpacing.s12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Q${idx + 1}. ${snap['question'] ?? ''}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                  CatalystBadge(
                                    label: ok
                                        ? '+${ans['marks_awarded'] ?? qq['marks'] ?? 1}'
                                        : '${ans['marks_awarded'] ?? 0}',
                                    tone: ok
                                        ? CatalystBadgeTone.success
                                        : CatalystBadgeTone.danger,
                                  ),
                                ],
                              ),
                              const SizedBox(height: CatalystSpacing.s4),
                              Text(
                                'Your answer: ${ans['selected_answer_json'] ?? 'Unanswered'}  |  Correct: ${snap['correct_answer'] ?? '-'}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              else
                const Spacer(),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystButton(label: 'Close', onPressed: widget.onClose),
            ] else ...[
              Expanded(
                child: ListView.builder(
                  itemCount: widget.questions.length,
                  itemBuilder: (_, idx) {
                    final q = widget.questions[idx];
                    final qId = q['id'].toString();
                    final snap =
                        q['question_snapshot_json'] as Map<String, dynamic>? ??
                            {};
                    final opts = (snap['options'] as List? ?? [])
                        .map((e) => e.toString())
                        .toList();
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: CatalystSpacing.s12),
                      child: CatalystCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Q${idx + 1}. ${snap['question'] ?? ''}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            RadioGroup<String>(
                              groupValue: widget.answers[qId],
                              onChanged: (v) {
                                if (v != null) widget.onSelect(qId, v);
                              },
                              child: Column(
                                children: opts
                                    .map((opt) => RadioListTile<String>(
                                          value: opt,
                                          title: Text(opt),
                                        ))
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: CatalystSpacing.s12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CatalystButton(
                    label: 'Exit',
                    variant: CatalystButtonVariant.ghost,
                    onPressed: widget.onClose,
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  CatalystButton(
                    label: 'Submit Quiz',
                    isLoading: widget.submitting,
                    onPressed: widget.onSubmit,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
