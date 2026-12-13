import 'dart:async';
import 'dart:math' as math;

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
    final c = context.clean;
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
      RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              title: 'Attendance What-If Calculator',
              subtitle:
                  'Simulate target thresholds across your live cumulative attendance',
              trailing: CleanStatusBadge(
                label:
                    '${overallPct.toStringAsFixed(1)}% ($totalAttended/$totalSessions)',
                tone: overallPct < _whatIfTarget
                    ? CleanStatusTone.danger
                    : CleanStatusTone.success,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Target: ${_whatIfTarget.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: _whatIfTarget,
                          min: 60,
                          max: 95,
                          divisions: 7,
                          label: '${_whatIfTarget.toStringAsFixed(0)}%',
                          onChanged: (v) => setState(() => _whatIfTarget = v),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: overallPct < _whatIfTarget
                          ? c.warningBg
                          : c.successBg,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      border: Border.all(
                        color: overallPct < _whatIfTarget
                            ? c.warningBorder
                            : c.successBorder,
                      ),
                    ),
                    child: Text(
                      _whatIfMessage(
                          totalAttended, totalSessions, _whatIfTarget),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: overallPct < _whatIfTarget
                            ? c.warning
                            : c.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Subject-Wise Attendance',
              subtitle:
                  'Attendance count, shortage standing, and recovery targets per subject',
              trailing: CleanStatusBadge(
                label: '${_summaries.length} subjects',
                tone: CleanStatusTone.neutral,
              ),
              child: CatalystDataTable<Map<String, dynamic>>(
                embedded: true,
                pageSize: 12,
                items: _summaries,
                emptyTitle: 'No attendance marked yet',
                emptyMessage:
                    'Subject percentages appear once faculty record sessions.',
                columns: [
                    CatalystColumn(
                      label: 'SUBJECT',
                      sortValue: (s) =>
                          s['subjects']?['name']?.toString() ?? '',
                      cellBuilder: (_, s) {
                        final sub = s['subjects'] as Map<String, dynamic>?;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${sub?['code'] ?? ''} — ${sub?['name'] ?? 'Subject'}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    CatalystColumn(
                      label: 'PROJECTION',
                      cellBuilder: (_, s) {
                        final att =
                            ((s['present_count'] as num?)?.toInt() ?? 0) +
                                ((s['excused_count'] as num?)?.toInt() ?? 0) +
                                ((s['late_count'] as num?)?.toInt() ?? 0);
                        final tot = (s['total_sessions'] as num?)?.toInt() ?? 0;
                        return Text(
                          _whatIfMessage(att, tot, _whatIfTarget),
                          style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                        );
                      },
                    ),
                    CatalystColumn(
                      label: 'STATUS',
                      width: 150,
                      cellBuilder: (_, s) {
                        final pct =
                            (s['percentage'] as num?)?.toDouble() ?? 100.0;
                        final att =
                            ((s['present_count'] as num?)?.toInt() ?? 0) +
                                ((s['excused_count'] as num?)?.toInt() ?? 0) +
                                ((s['late_count'] as num?)?.toInt() ?? 0);
                        final tot = (s['total_sessions'] as num?)?.toInt() ?? 0;
                        return CleanStatusBadge(
                          label: '${pct.toStringAsFixed(1)}% ($att/$tot)',
                          tone: pct < _whatIfTarget
                              ? CleanStatusTone.danger
                              : CleanStatusTone.success,
                        );
                      },
                    ),
                  ],
                  mobileCardBuilder: (_, s) {
                    final pct = (s['percentage'] as num?)?.toDouble() ?? 100.0;
                    final sub = s['subjects'] as Map<String, dynamic>?;
                    final att = ((s['present_count'] as num?)?.toInt() ?? 0) +
                        ((s['excused_count'] as num?)?.toInt() ?? 0) +
                        ((s['late_count'] as num?)?.toInt() ?? 0);
                    final tot = (s['total_sessions'] as num?)?.toInt() ?? 0;
                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${sub?['code'] ?? ''} — ${sub?['name'] ?? 'Subject'}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _whatIfMessage(att, tot, _whatIfTarget),
                                style: TextStyle(
                                    fontSize: 12, color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        CleanStatusBadge(
                          label: '${pct.toStringAsFixed(1)}% ($att/$tot)',
                          tone: pct < _whatIfTarget
                              ? CleanStatusTone.danger
                              : CleanStatusTone.success,
                        ),
                      ],
                    );
                  },
                ),
            ),
            const SizedBox(height: 16),
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Recent Attendance Log',
              subtitle: 'Session-by-session marked attendance history',
              trailing: CleanStatusBadge(
                label: '${_recent.length} entries',
                tone: CleanStatusTone.neutral,
              ),
              child: CatalystDataTable<Map<String, dynamic>>(
                embedded: true,
                pageSize: 10,
                items: _recent,
                emptyTitle: 'No recent records',
                emptyMessage:
                    'No individual attendance session entries recorded yet.',
                columns: [
                    CatalystColumn(
                      label: 'DATE',
                      width: 120,
                      cellBuilder: (_, r) {
                        final sess =
                            r['attendance_sessions'] as Map<String, dynamic>?;
                        return Text(
                          sess?['session_date']?.toString() ?? '-',
                          style: TextStyle(
                            fontSize: 13,
                            color: c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        );
                      },
                    ),
                    CatalystColumn(
                      label: 'SUBJECT & TOPIC',
                      cellBuilder: (_, r) {
                        final sess =
                            r['attendance_sessions'] as Map<String, dynamic>?;
                        return Text(
                          '${sess?['subjects']?['code'] ?? ''} ${sess?['topic_covered'] ?? ''}'
                              .trim(),
                          style: TextStyle(fontSize: 13.5, color: c.textPrimary),
                        );
                      },
                    ),
                    CatalystColumn(
                      label: 'STATUS',
                      width: 120,
                      cellBuilder: (_, r) {
                        final status = (r['status'] ?? 'present').toString();
                        return CleanStatusBadge(
                          label: status.toUpperCase(),
                          tone: status == 'present' || status == 'excused'
                              ? CleanStatusTone.success
                              : CleanStatusTone.danger,
                        );
                      },
                    ),
                  ],
                  mobileCardBuilder: (_, r) {
                    final sess =
                        r['attendance_sessions'] as Map<String, dynamic>?;
                    final status = (r['status'] ?? 'present').toString();
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${sess?['session_date'] ?? ''} • ${sess?['subjects']?['code'] ?? ''} ${sess?['topic_covered'] ?? ''}',
                            style: TextStyle(fontSize: 13, color: c.textPrimary),
                          ),
                        ),
                        CleanStatusBadge(
                          label: status.toUpperCase(),
                          tone: status == 'present' || status == 'excused'
                              ? CleanStatusTone.success
                              : CleanStatusTone.danger,
                        ),
                      ],
                    );
                  },
                ),
            ),
          ],
        ),
      ),
      RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Weekly Class Timetable',
              subtitle: 'Published schedule slots across Monday to Saturday',
              trailing: CleanStatusBadge(
                label: '${_timetable.length} periods',
                tone: CleanStatusTone.neutral,
              ),
              child: CatalystDataTable<Map<String, dynamic>>(
                embedded: true,
                pageSize: 18,
                items: _timetable,
                emptyTitle: 'No timetable published',
                emptyMessage:
                    'Your class timetable will appear once published by the admin.',
                columns: [
                    CatalystColumn(
                      label: 'DAY & PERIOD',
                      cellBuilder: (_, row) {
                        final slot =
                            row['timetable_slots'] as Map<String, dynamic>?;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${days[row['day_of_week']] ?? 'Day'} • ${slot?['name'] ?? ''}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              '${slot?['start_time'] ?? ''} - ${slot?['end_time'] ?? ''}',
                              style: TextStyle(
                                fontSize: 12,
                                color: c.textMuted,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    CatalystColumn(
                      label: 'SUBJECT',
                      cellBuilder: (_, row) {
                        final sub = row['subjects'] as Map<String, dynamic>?;
                        return Text(
                          '${sub?['code'] ?? ''} ${sub?['name'] ?? ''}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        );
                      },
                    ),
                    CatalystColumn(
                      label: 'ROOM',
                      width: 120,
                      cellBuilder: (_, row) => CleanStatusBadge(
                        label: 'Room ${row['rooms']?['name'] ?? '-'}',
                        tone: CleanStatusTone.neutral,
                      ),
                    ),
                  ],
                  mobileCardBuilder: (_, row) {
                    final slot =
                        row['timetable_slots'] as Map<String, dynamic>?;
                    final sub = row['subjects'] as Map<String, dynamic>?;
                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${sub?['code'] ?? ''} ${sub?['name'] ?? ''}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${days[row['day_of_week']] ?? 'Day'} • ${slot?['name'] ?? ''} (${slot?['start_time'] ?? ''}-${slot?['end_time'] ?? ''})',
                                style: TextStyle(
                                    fontSize: 12, color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        CleanStatusBadge(
                          label: 'Room ${row['rooms']?['name'] ?? '-'}',
                          tone: CleanStatusTone.neutral,
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    ];

    Widget loadingView() => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const ShadSkeleton(height: 120),
              const SizedBox(height: 16),
              for (var i = 0; i < 4; i++) ...[
                const ShadSkeleton(height: 54),
                if (i < 3) const SizedBox(height: 10),
              ],
            ],
          ),
        );

    if (widget.standaloneSection) {
      return _loading
          ? loadingView()
          : pages[widget.initialTab.clamp(0, pages.length - 1)];
    }

    return Column(
      children: [
        Container(
          color: c.surfaceWhite,
          child: TabBar(
            controller: _tabCtrl,
            tabs: const [
              Tab(text: 'Attendance & What-If'),
              Tab(text: 'Weekly Timetable'),
            ],
          ),
        ),
        Divider(height: 1, color: c.borderLight),
        Expanded(
          child: _loading
              ? loadingView()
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

    await showGeneralDialog<void>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      barrierLabel: 'Quiz Attempt',
      barrierColor: Colors.black.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, _, _) {
        final screenW = MediaQuery.of(ctx).size.width;
        final panelW = math.min(760.0, screenW * 0.96);
        final c = ctx.clean;
        return StatefulBuilder(
          builder: (ctx, setD) => Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: panelW,
              height: double.infinity,
              child: Material(
                color: c.surfaceWhite,
                elevation: 0,
                shape: Border(left: BorderSide(color: c.borderLight)),
                child: SafeArea(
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
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );
  }

  Future<void> _openResultBreakdown(Map<String, dynamic> result) async {
    final repo = ref.read(examRepositoryProvider);
    final subs = await repo.fetchResultSubjects(result['id'].toString());
    if (!mounted) return;
    final c = context.clean;

    await showCleanSidePanel<void>(
      context: context,
      width: 620,
      title: '${result['exams']?['name'] ?? 'Exam'} — Subject Breakdown',
      subtitle: 'Score ${result['total_marks']}/${result['max_total']} • Grade ${result['grade'] ?? '-'}',
      builder: (panelCtx) => subs.isEmpty
          ? Text(
              'No subject-level breakdown recorded.',
              style: TextStyle(fontSize: 13, color: c.textMuted),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: subs.map((rs) {
                final sub = rs['subjects'] as Map<String, dynamic>? ?? {};
                final examSubId = rs['exam_subject_id']?.toString();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CleanCard(
                    padding: const EdgeInsets.all(14),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${sub['code'] ?? ''} ${sub['name'] ?? 'Subject'}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Marks: ${rs['marks_obtained'] ?? '-'} / ${rs['max_marks']}  •  Grade: ${rs['grade'] ?? '-'}  •  GP: ${rs['grade_points'] ?? '-'}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: c.textSecondary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (examSubId != null && examSubId.isNotEmpty)
                          CleanButton(
                            label: 'Request Revaluation',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () async {
                              final reasonCtrl = TextEditingController();
                              var confirmed = false;
                              final confirm =
                                  await showCleanStatefulSidePanel<bool>(
                                context: panelCtx,
                                width: 460,
                                title:
                                    'Revaluation — ${sub['code'] ?? 'Subject'}',
                                subtitle:
                                    'Submit a formal score re-totaling request',
                                builder: (ctx, setPanel) => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CatalystTextField(
                                      controller: reasonCtrl,
                                      label: 'Justification / Remark',
                                      hint:
                                          'e.g. Request re-totaling of Part B Q3',
                                      maxLines: 3,
                                    ),
                                    const SizedBox(height: 14),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: c.surfaceMuted,
                                        borderRadius: BorderRadius.circular(
                                            AppTheme.radiusMd),
                                        border:
                                            Border.all(color: c.borderLight),
                                      ),
                                      child: CheckboxListTile(
                                        value: confirmed,
                                        onChanged: (v) => setPanel(
                                            () => confirmed = v ?? false),
                                        controlAffinity:
                                            ListTileControlAffinity.leading,
                                        dense: true,
                                        title: Text(
                                          'Confirm submitting this revaluation request to the Exam Cell.',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: c.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                footerBuilder: (ctx, _) => Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    CleanButton(
                                      label: 'Cancel',
                                      variant: CleanButtonVariant.outline,
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                    ),
                                    const SizedBox(width: 8),
                                    CleanButton(
                                      label: 'Confirm & Submit',
                                      onPressed: confirmed
                                          ? () {
                                              if (reasonCtrl.text
                                                  .trim()
                                                  .isEmpty) {
                                                return;
                                              }
                                              Navigator.pop(ctx, true);
                                            }
                                          : null,
                                    ),
                                  ],
                                ),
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
      footerBuilder: (panelCtx) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Close',
            variant: CleanButtonVariant.outline,
            onPressed: () => Navigator.pop(panelCtx),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    final collegeName =
        ref.watch(collegeProfileProvider).value?['name']?.toString() ??
            'Catalyst College';

    Widget loadingSkeleton() => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              for (var i = 0; i < 4; i++) ...[
                const ShadSkeleton(height: 72),
                if (i < 3) const SizedBox(height: 12),
              ],
            ],
          ),
        );

    return Column(
      children: [
        if (!widget.standaloneSection) ...[
          Container(
            color: c.surfaceWhite,
            child: TabBar(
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
          ),
          Divider(height: 1, color: c.borderLight),
        ],
        Expanded(
          child: _loading
              ? loadingSkeleton()
              : TabBarView(
                  controller: _tabCtrl,
                  physics: widget.standaloneSection
                      ? const NeverScrollableScrollPhysics()
                      : null,
                  children: [
                    RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          CleanCard(
                            padding:
                                const EdgeInsets.fromLTRB(16, 16, 16, 12),
                            title: 'Published Exam Results & Report Cards',
                            subtitle:
                                'View cumulative term scores, request subject revaluation, or download official report cards',
                            trailing: CleanStatusBadge(
                              label: '${_results.length} published',
                              tone: CleanStatusTone.neutral,
                            ),
                            child: _results.isEmpty
                                ? const CatalystEmptyState(
                                    icon: LucideIcons.award,
                                    title: 'No published exam results',
                                    message:
                                        'Exam scores appear automatically once published by College Admin.',
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (var i = 0; i < _results.length; i++)
                                        Container(
                                          margin: EdgeInsets.only(
                                              bottom:
                                                  i < _results.length - 1
                                                      ? 10
                                                      : 0),
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: c.canvasBackground,
                                            borderRadius: BorderRadius.circular(
                                                AppTheme.radiusMd),
                                            border: Border.all(
                                                color: c.borderLight),
                                          ),
                                          child: Wrap(
                                            spacing: 12,
                                            runSpacing: 10,
                                            alignment:
                                                WrapAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '${_results[i]['exams']?['name'] ?? 'Exam'} (${_results[i]['terms']?['name'] ?? ''})',
                                                    style: TextStyle(
                                                      fontSize: 14.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: c.textPrimary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    'Score: ${_results[i]['total_marks']}/${_results[i]['max_total']}  •  ${_results[i]['percentage']}%  •  Grade ${_results[i]['grade']}  •  SGPA ${_results[i]['sgpa'] ?? '-'}',
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color: c.textSecondary,
                                                      fontFeatures: const [
                                                        FontFeature
                                                            .tabularFigures()
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: [
                                                  CleanStatusBadge(
                                                    label: (_results[i]
                                                                ['verdict'] ??
                                                            'pass')
                                                        .toString()
                                                        .toUpperCase(),
                                                    tone: _results[i]
                                                                ['verdict'] ==
                                                            'pass'
                                                        ? CleanStatusTone
                                                            .success
                                                        : CleanStatusTone
                                                            .danger,
                                                  ),
                                                  CleanButton(
                                                    label:
                                                        'Subjects & Revaluation',
                                                    variant:
                                                        CleanButtonVariant
                                                            .ghost,
                                                    size: CleanButtonSize
                                                        .compact,
                                                    onPressed: () =>
                                                        _openResultBreakdown(
                                                            _results[i]),
                                                  ),
                                                  CleanButton(
                                                    label: 'Report Card PDF',
                                                    variant:
                                                        CleanButtonVariant
                                                            .outline,
                                                    size: CleanButtonSize
                                                        .compact,
                                                    icon: LucideIcons.fileText,
                                                    onPressed: () async {
                                                      final r = _results[i];
                                                      final subs = await ref
                                                          .read(
                                                              examRepositoryProvider)
                                                          .fetchResultSubjects(
                                                              r['id']
                                                                  .toString());
                                                      final bytes =
                                                          await CatalystPdfService
                                                              .buildReportCardPdf(
                                                        collegeName:
                                                            collegeName,
                                                        examName: r['exams']
                                                                    ?['name']
                                                                ?.toString() ??
                                                            'Exam',
                                                        studentName:
                                                            boot?.fullName ??
                                                                'Student',
                                                        pinNumber:
                                                            _pinNumber.isEmpty
                                                                ? 'STUDENT'
                                                                : _pinNumber,
                                                        totalMarks: (r[
                                                                    'total_marks']
                                                                as num)
                                                            .toDouble(),
                                                        maxTotal:
                                                            (r['max_total']
                                                                    as num)
                                                                .toDouble(),
                                                        percentage:
                                                            (r['percentage']
                                                                    as num)
                                                                .toDouble(),
                                                        grade: r['grade']
                                                                ?.toString() ??
                                                            '-',
                                                        sgpa: (r['sgpa']
                                                                as num?)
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
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                    RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          CleanCard(
                            padding:
                                const EdgeInsets.fromLTRB(16, 16, 16, 10),
                            title: 'Upcoming Examination Schedule',
                            subtitle:
                                'Official paper dates and hall ticket generation',
                            trailing: _examSchedule.isNotEmpty
                                ? CleanButton(
                                    label: 'Download Hall Ticket PDF',
                                    size: CleanButtonSize.compact,
                                    icon: LucideIcons.ticket,
                                    onPressed: () async {
                                      final bytes = await CatalystPdfService
                                          .buildHallTicketPdf(
                                        collegeName: collegeName,
                                        examName: 'Current Term Examinations',
                                        studentName:
                                            boot?.fullName ?? 'Student',
                                        pinNumber: _pinNumber.isEmpty
                                            ? 'STUDENT'
                                            : _pinNumber,
                                        ticketNo:
                                            'HT-${_pinNumber.isEmpty ? 'CATALYST' : _pinNumber}',
                                        schedule: _examSchedule
                                            .map((e) => {
                                                  'subject':
                                                      '${e['subjects']?['code'] ?? ''} ${e['subjects']?['name'] ?? ''}',
                                                  'date': e['exam_date']
                                                          ?.toString() ??
                                                      '-',
                                                  'max_marks':
                                                      e['max_marks'] ?? 100,
                                                })
                                            .toList(),
                                      );
                                      await CatalystPdfService.shareOrPrintPdf(
                                        bytes: bytes,
                                        filename: 'Catalyst_HallTicket.pdf',
                                      );
                                    },
                                  )
                                : const CleanStatusBadge(
                                    label: '0 scheduled',
                                    tone: CleanStatusTone.neutral,
                                  ),
                            child: CatalystDataTable<Map<String, dynamic>>(
                              embedded: true,
                              pageSize: 12,
                              items: _examSchedule,
                              emptyTitle: 'No upcoming exams',
                              emptyMessage:
                                  'Scheduled subject papers appear here.',
                              columns: [
                                  CatalystColumn(
                                    label: 'EXAM & SUBJECT',
                                    cellBuilder: (_, es) => Text(
                                      '${es['exams']?['name'] ?? 'Exam'} — ${es['subjects']?['code'] ?? ''} ${es['subjects']?['name'] ?? ''}',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  ),
                                  CatalystColumn(
                                    label: 'DATE',
                                    width: 140,
                                    cellBuilder: (_, es) => Text(
                                      es['exam_date']?.toString() ?? '-',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: c.textSecondary,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures()
                                        ],
                                      ),
                                    ),
                                  ),
                                  CatalystColumn(
                                    label: 'MAX MARKS',
                                    width: 120,
                                    cellBuilder: (_, es) => CleanStatusBadge(
                                      label: '${es['max_marks'] ?? 100} marks',
                                      tone: CleanStatusTone.neutral,
                                    ),
                                  ),
                                ],
                                mobileCardBuilder: (_, es) => Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${es['exams']?['name'] ?? 'Exam'} — ${es['subjects']?['code'] ?? ''} ${es['subjects']?['name'] ?? ''}',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ),
                                    CleanStatusBadge(
                                      label:
                                          '${es['exam_date']} (${es['max_marks']}m)',
                                      tone: CleanStatusTone.neutral,
                                    ),
                                  ],
                                ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          CleanCard(
                            padding:
                                const EdgeInsets.fromLTRB(16, 16, 16, 12),
                            title: 'Model Question Papers',
                            subtitle:
                                'Faculty-uploaded sample papers and previous question archives',
                            trailing: CleanStatusBadge(
                              label: '${_modelPapers.length} papers',
                              tone: CleanStatusTone.neutral,
                            ),
                            child: _modelPapers.isEmpty
                                ? const CatalystEmptyState(
                                    icon: LucideIcons.fileText,
                                    title: 'No model papers available',
                                    message:
                                        'Uploaded question & model papers appear here.',
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (var i = 0;
                                          i < _modelPapers.length;
                                          i++)
                                        Container(
                                          margin: EdgeInsets.only(
                                              bottom:
                                                  i < _modelPapers.length - 1
                                                      ? 10
                                                      : 0),
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: c.canvasBackground,
                                            borderRadius: BorderRadius.circular(
                                                AppTheme.radiusMd),
                                            border: Border.all(
                                                color: c.borderLight),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      _modelPapers[i]['title']
                                                          .toString(),
                                                      style: TextStyle(
                                                        fontSize: 14.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: c.textPrimary,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      '${_modelPapers[i]['subjects']?['code'] ?? ''} • Year ${_modelPapers[i]['academic_year']}',
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        color: c.textSecondary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              CleanButton(
                                                label: 'Open PDF',
                                                variant:
                                                    CleanButtonVariant.outline,
                                                size: CleanButtonSize.compact,
                                                onPressed: () async {
                                                  final url = await ref
                                                      .read(
                                                          examRepositoryProvider)
                                                      .getModelPaperSignedUrl(
                                                          _modelPapers[i]
                                                                  ['file_path']
                                                              .toString());
                                                  await launchUrl(
                                                      Uri.parse(url));
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                    if (!(boot?.quizzesEnabled ?? true))
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: CleanCard(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          title: 'Interactive Course Quizzes',
                          subtitle: 'Online auto-graded course assessments',
                          child: const CatalystEmptyState(
                            icon: LucideIcons.ban,
                            title: 'Quizzes Module Disabled',
                            message:
                                'Your institution has disabled online quizzes on its current plan.',
                          ),
                        ),
                      )
                    else
                      RefreshIndicator(
                        onRefresh: _load,
                        child: ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            CleanCard(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 16, 16, 12),
                              title: 'Interactive Course Quizzes',
                              subtitle:
                                  'Timed practice assessments with instant auto-grading and review',
                              trailing: CleanStatusBadge(
                                label: '${_quizzes.length} available',
                                tone: CleanStatusTone.neutral,
                              ),
                              child: _quizzes.isEmpty
                                  ? const CatalystEmptyState(
                                      icon: LucideIcons.circleCheckBig,
                                      title: 'No quizzes open',
                                      message:
                                          'Online auto-graded quizzes appear here when published.',
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (var i = 0;
                                            i < _quizzes.length;
                                            i++)
                                          Container(
                                            margin: EdgeInsets.only(
                                                bottom:
                                                    i < _quizzes.length - 1
                                                        ? 10
                                                        : 0),
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              color: c.canvasBackground,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AppTheme.radiusMd),
                                              border: Border.all(
                                                  color: c.borderLight),
                                            ),
                                            child: Wrap(
                                              spacing: 12,
                                              runSpacing: 8,
                                              alignment:
                                                  WrapAlignment.spaceBetween,
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.center,
                                              children: [
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      _quizzes[i]['title']
                                                          .toString(),
                                                      style: TextStyle(
                                                        fontSize: 14.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: c.textPrimary,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      '${_quizzes[i]['subjects']?['code'] ?? ''} • Duration: ${_quizzes[i]['duration_minutes']} minutes',
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        color: c.textSecondary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                CleanButton(
                                                  label: 'Attempt Quiz',
                                                  size: CleanButtonSize.compact,
                                                  onPressed: () =>
                                                      _attemptQuiz(_quizzes[i]),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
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
    final c = context.clean;
    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: c.surfaceWhite,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.quizTitle,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.submittedResult == null
                          ? '${widget.questions.length} questions • Select one option per question'
                          : 'Submitted • Auto-Graded Review',
                      style: TextStyle(fontSize: 12.5, color: c.textMuted),
                    ),
                  ],
                ),
              ),
              if (widget.submittedResult == null)
                CleanStatusBadge(
                  label: '$mins:$secs',
                  tone: CleanStatusTone.warning,
                  icon: LucideIcons.clock,
                ),
            ],
          ),
        ),
        Divider(height: 1, color: c.borderLight),
        Expanded(
          child: Container(
            color: c.canvasBackground,
            padding: const EdgeInsets.all(20),
            child: widget.submittedResult != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CleanCard(
                        accentBorderColor: c.success,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Text(
                              'Quiz Auto-Graded!',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Score: ${widget.submittedResult!['score']} / ${widget.submittedResult!['max_score']}',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: c.success,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (widget.submittedAnswers.isNotEmpty)
                        Expanded(
                          child: ListView.builder(
                            itemCount: widget.submittedAnswers.length,
                            itemBuilder: (_, idx) {
                              final ans = widget.submittedAnswers[idx];
                              final qq = ans['quiz_questions']
                                      as Map<String, dynamic>? ??
                                  {};
                              final snap = qq['question_snapshot_json']
                                      as Map<String, dynamic>? ??
                                  {};
                              final ok = ans['is_correct'] == true;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: CleanCard(
                                  accentBorderColor:
                                      ok ? c.success : c.destructive,
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Q${idx + 1}. ${snap['question'] ?? ''}',
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                                color: c.textPrimary,
                                              ),
                                            ),
                                          ),
                                          CleanStatusBadge(
                                            label: ok
                                                ? '+${ans['marks_awarded'] ?? qq['marks'] ?? 1}'
                                                : '${ans['marks_awarded'] ?? 0}',
                                            tone: ok
                                                ? CleanStatusTone.success
                                                : CleanStatusTone.danger,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Your answer: ${ans['selected_answer_json'] ?? 'Unanswered'}  •  Correct: ${snap['correct_answer'] ?? '-'}',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: c.textSecondary,
                                        ),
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
                    ],
                  )
                : ListView.builder(
                    itemCount: widget.questions.length,
                    itemBuilder: (_, idx) {
                      final q = widget.questions[idx];
                      final qId = q['id'].toString();
                      final snap = q['question_snapshot_json']
                              as Map<String, dynamic>? ??
                          {};
                      final opts = (snap['options'] as List? ?? [])
                          .map((e) => e.toString())
                          .toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CleanCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Q${idx + 1}. ${snap['question'] ?? ''}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              RadioGroup<String>(
                                groupValue: widget.answers[qId],
                                onChanged: (v) {
                                  if (v != null) widget.onSelect(qId, v);
                                },
                                child: Column(
                                  children: opts
                                      .map((opt) => Container(
                                            margin:
                                                const EdgeInsets.only(bottom: 6),
                                            decoration: BoxDecoration(
                                              color: widget.answers[qId] == opt
                                                  ? c.surfaceMuted
                                                  : c.surfaceWhite,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AppTheme.radiusMd),
                                              border: Border.all(
                                                color:
                                                    widget.answers[qId] == opt
                                                        ? c.primary
                                                        : c.borderLight,
                                              ),
                                            ),
                                            child: RadioListTile<String>(
                                              dense: true,
                                              value: opt,
                                              title: Text(
                                                opt,
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  color: c.textPrimary,
                                                ),
                                              ),
                                            ),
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
        ),
        Divider(height: 1, color: c.borderLight),
        Container(
          color: c.surfaceWhite,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          child: widget.submittedResult != null
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CleanButton(label: 'Close', onPressed: widget.onClose),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CleanButton(
                      label: 'Exit',
                      variant: CleanButtonVariant.outline,
                      onPressed: widget.onClose,
                    ),
                    const SizedBox(width: 8),
                    CleanButton(
                      label: 'Submit Quiz',
                      isLoading: widget.submitting,
                      onPressed: () async {
                        var confirmed = false;
                        final ok = await showCleanStatefulSidePanel<bool>(
                          context: context,
                          title: 'Submit Quiz Attempt',
                          subtitle:
                              '${widget.answers.length} of ${widget.questions.length} answered',
                          builder: (ctx, setPanel) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Once submitted, your attempt will be auto-graded immediately and cannot be edited.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: c.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Container(
                                decoration: BoxDecoration(
                                  color: c.surfaceMuted,
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusMd),
                                  border: Border.all(color: c.borderLight),
                                ),
                                child: CheckboxListTile(
                                  value: confirmed,
                                  onChanged: (v) =>
                                      setPanel(() => confirmed = v ?? false),
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  dense: true,
                                  title: Text(
                                    'Confirm finishing and submitting this quiz.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          footerBuilder: (ctx, _) => Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              CleanButton(
                                label: 'Cancel',
                                variant: CleanButtonVariant.outline,
                                onPressed: () => Navigator.pop(ctx, false),
                              ),
                              const SizedBox(width: 8),
                              CleanButton(
                                label: 'Confirm & Submit',
                                onPressed: confirmed
                                    ? () => Navigator.pop(ctx, true)
                                    : null,
                              ),
                            ],
                          ),
                        );
                        if (ok == true) {
                          widget.onSubmit();
                        }
                      },
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
