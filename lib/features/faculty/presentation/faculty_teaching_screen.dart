import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/pdf_generator_service.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../exams/data/exam_repository.dart';

class FacultyTeachingScreen extends ConsumerStatefulWidget {
  const FacultyTeachingScreen({
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final int initialTab;
  final bool standaloneSection;

  @override
  ConsumerState<FacultyTeachingScreen> createState() =>
      _FacultyTeachingScreenState();
}

class _FacultyTeachingScreenState extends ConsumerState<FacultyTeachingScreen>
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
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    final quizzesEnabled = boot?.quizzesEnabled ?? true;
    final pages = [
      const _FacultyTimetableSectionsTab(),
      const _QuestionBankPapersTab(),
      const _ModelPapersTab(),
      quizzesEnabled
          ? const _FacultyQuizzesTab()
          : const Padding(
              padding: EdgeInsets.all(20),
              child: CleanCard(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
                title: 'Timed Quizzes & Analytics',
                subtitle: 'Online MCQ assessments and analytics',
                child: CatalystEmptyState(
                  icon: LucideIcons.ban,
                  title: 'Quizzes Module Disabled',
                  message:
                      'This module is disabled on your institution subscription plan.',
                ),
              ),
            ),
    ];
    if (widget.standaloneSection) {
      return pages[widget.initialTab.clamp(0, pages.length - 1)];
    }

    return Column(
      children: [
        Container(
          color: c.surfaceWhite,
          width: double.infinity,
          child: TabBar(
            controller: _tabCtrl,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: c.textPrimary,
            unselectedLabelColor: c.textMuted,
            indicatorColor: c.primary,
            tabs: const [
              Tab(text: 'Timetable & Sections'),
              Tab(text: 'Question Bank & Papers'),
              Tab(text: 'Model Papers'),
              Tab(text: 'Quizzes'),
            ],
          ),
        ),
        const ShadDivider(),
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

class _FacultyTimetableSectionsTab extends ConsumerStatefulWidget {
  const _FacultyTimetableSectionsTab();

  @override
  ConsumerState<_FacultyTimetableSectionsTab> createState() =>
      _FacultyTimetableSectionsTabState();
}

class _FacultyTimetableSectionsTabState
    extends ConsumerState<_FacultyTimetableSectionsTab> {
  static const _days = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
  };

  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _entries = [];
  bool _loading = true;
  String? _error;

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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final facId = await repo.fetchFacultyIdForCurrentUser();
      final all = await repo.fetchTimetables(collegeId);
      final filtered = facId == null
          ? all
          : all.where((e) => e['faculty_id'] == facId).toList();
      if (mounted) setState(() => _entries = filtered);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openTransferPanel() async {
    final sections = ref.read(sectionsProvider).value ?? [];
    final students = ref.read(studentsListProvider).value ?? [];
    if (sections.isEmpty || students.isEmpty) return;

    var stuId = students.first.id;
    var secId = sections.first.id;
    final reasonCtrl = TextEditingController(text: 'Batch rebalance');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Transfer Student Section',
      subtitle: 'Reassign an enrolled student to a different class section',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Student',
            value: stuId,
            expandTrigger: true,
            options: students
                .map((s) => CleanDropdownOption<String>(
                      value: s.id,
                      label:
                          '${s.pinNumber} — ${s.profiles?['full_name'] ?? 'Student'}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => stuId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Target Section',
            value: secId,
            expandTrigger: true,
            options: sections
                .map((s) => CleanDropdownOption<String>(
                      value: s.id,
                      label: 'Section ${s.name}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => secId = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: reasonCtrl,
            label: 'Transfer Reason',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          _TeachingConfirmBox(
            value: confirmed,
            enabled: !saving,
            text:
                'Confirm closing the student\'s current section enrollment and activating the target section.',
            onChanged: (v) => setD(() => confirmed = v),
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
            label: 'Confirm Transfer',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref.read(academicRepositoryProvider).transferStudent(
                            studentId: stuId,
                            targetSectionId: secId,
                            reason: reasonCtrl.text.trim(),
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Section updated.',
                            tone: CatalystToastTone.success);
                      }
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(context, 'Transfer blocked: $e',
                            tone: CatalystToastTone.danger);
                      }
                    }
                  },
          ),
        ],
      ),
    );
    reasonCtrl.dispose();
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _entries;
    return _entries.where((row) {
      final dLabel =
          (_days[row['day_of_week']] ?? 'Day ${row['day_of_week']}').toLowerCase();
      final sub = (row['subjects']?['name'] ?? '').toString().toLowerCase();
      final code = (row['subjects']?['code'] ?? '').toString().toLowerCase();
      final sec = (row['sections']?['name'] ?? '').toString().toLowerCase();
      return dLabel.contains(q) ||
          sub.contains(q) ||
          code.contains(q) ||
          sec.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final sections = ref.watch(sectionsProvider).value ?? [];
    final students = ref.watch(studentsListProvider).value ?? [];
    final showFilters =
        _entries.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Weekly Timetable & Sections',
            subtitle:
                'Assigned teaching schedule and quick student section transfer desk',
            trailing: (sections.isNotEmpty && students.isNotEmpty)
                ? CleanButton(
                    label: 'Move Student Section',
                    icon: LucideIcons.arrowRightLeft,
                    size: CleanButtonSize.compact,
                    onPressed: _openTransferPanel,
                  )
                : CleanStatusBadge(
                    label: '${_entries.length} slots',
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
                            Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: 300,
                                child: CleanSearchInput(
                                  height: 36,
                                  controller: _searchCtrl,
                                  hint:
                                      'Filter timetable by day, subject, or section...',
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          CatalystDataTable<Map<String, dynamic>>(
                      items: _filtered,
                      embedded: true,
                      emptyTitle: 'No Assigned Timetable Slots',
                      emptyMessage:
                          'Contact your College Admin to publish your timetable.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Day & Slot',
                          cellBuilder: (_, row) {
                            final dLabel = _days[row['day_of_week']] ??
                                'Day ${row['day_of_week']}';
                            final slot =
                                row['timetable_slots'] as Map<String, dynamic>?;
                            return Text(
                              '$dLabel  •  ${slot?['name'] ?? ''} (${slot?['start_time'] ?? ''}-${slot?['end_time'] ?? ''})',
                              style: Theme.of(context).textTheme.titleSmall,
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject',
                          cellBuilder: (_, row) {
                            final sub =
                                row['subjects'] as Map<String, dynamic>?;
                            return Text(
                              '${sub?['code'] ?? ''} ${sub?['name'] ?? ''}'
                                  .trim(),
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Section',
                          cellBuilder: (_, row) {
                            final sec =
                                row['sections'] as Map<String, dynamic>?;
                            return CleanStatusBadge(
                              label: 'Sec ${sec?['name'] ?? '-'}',
                              tone: CleanStatusTone.blue,
                            );
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, row) {
                        final dLabel = _days[row['day_of_week']] ??
                            'Day ${row['day_of_week']}';
                        final slot =
                            row['timetable_slots'] as Map<String, dynamic>?;
                        final sub = row['subjects'] as Map<String, dynamic>?;
                        final sec = row['sections'] as Map<String, dynamic>?;
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '$dLabel | ${slot?['name'] ?? ''} (${slot?['start_time'] ?? ''}-${slot?['end_time'] ?? ''}) — ${sub?['code'] ?? ''} ${sub?['name'] ?? ''}',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                              CleanStatusBadge(
                                label: 'Sec ${sec?['name'] ?? '-'}',
                                tone: CleanStatusTone.blue,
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

class _QuestionBankPapersTab extends ConsumerStatefulWidget {
  const _QuestionBankPapersTab();

  @override
  ConsumerState<_QuestionBankPapersTab> createState() =>
      _QuestionBankPapersTabState();
}

class _QuestionBankPapersTabState
    extends ConsumerState<_QuestionBankPapersTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _banks = [];
  List<Map<String, dynamic>> _papers = [];
  bool _loading = true;
  String? _error;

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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(examRepositoryProvider);
      final b = await repo.fetchQuestionBanks(collegeId);
      final p = await repo.fetchQuestionPapers(collegeId);
      if (mounted) {
        setState(() {
          _banks = b;
          _papers = p;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openBankQuestionsPanel(Map<String, dynamic> bank) async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    final repo = ref.read(examRepositoryProvider);
    var questions = await repo.fetchQuestions(bank['id'].toString());
    if (!mounted) return;

    final qCtrl = TextEditingController();
    final marksCtrl = TextEditingController(text: '2');
    final topicCtrl = TextEditingController();
    final optACtrl = TextEditingController();
    final optBCtrl = TextEditingController();
    final optCCtrl = TextEditingController();
    final optDCtrl = TextEditingController();
    var correctIdx = 0;
    var qType = 'short';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Question Bank',
      subtitle: '${bank['title']} (${questions.length} questions)',
      width: 560,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (questions.isEmpty)
            const CleanCard(
              padding: EdgeInsets.all(14),
              child: Text('No questions in this bank yet.'),
            )
          else
            ...questions.map((q) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CleanCard(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      '[${q['question_type']} • ${q['marks']}m • ${q['topic'] ?? 'General'}] ${q['question_text']}',
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ),
                )),
          const SizedBox(height: 16),
          const ShadDivider(),
          const SizedBox(height: 16),
          Text('Add Question to Bank',
              style: Theme.of(ctx).textTheme.titleSmall),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: qCtrl,
            label: 'Question Text *',
            minLines: 2,
            maxLines: 3,
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CleanDropdown<String>(
                  label: 'Question Type',
                  value: qType,
                  expandTrigger: true,
                  options: const [
                    CleanDropdownOption(value: 'mcq', label: 'MCQ'),
                    CleanDropdownOption(value: 'short', label: 'Short Answer'),
                    CleanDropdownOption(value: 'long', label: 'Essay'),
                  ],
                  onChanged: (v) => setD(() => qType = v),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 110,
                child: CatalystTextField(
                  controller: marksCtrl,
                  label: 'Marks',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          if (qType == 'mcq') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: CatalystTextField(
                        controller: optACtrl, label: 'Option A')),
                const SizedBox(width: 8),
                Expanded(
                    child: CatalystTextField(
                        controller: optBCtrl, label: 'Option B')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                    child: CatalystTextField(
                        controller: optCCtrl, label: 'Option C')),
                const SizedBox(width: 8),
                Expanded(
                    child: CatalystTextField(
                        controller: optDCtrl, label: 'Option D')),
              ],
            ),
            const SizedBox(height: 12),
            CleanDropdown<int>(
              label: 'Correct Option',
              value: correctIdx,
              expandTrigger: true,
              options: const [
                CleanDropdownOption(value: 0, label: 'Option A'),
                CleanDropdownOption(value: 1, label: 'Option B'),
                CleanDropdownOption(value: 2, label: 'Option C'),
                CleanDropdownOption(value: 3, label: 'Option D'),
              ],
              onChanged: (v) => setD(() => correctIdx = v),
            ),
          ],
          const SizedBox(height: 12),
          CatalystTextField(controller: topicCtrl, label: 'Topic'),
          const SizedBox(height: 16),
          _TeachingConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm saving this question into ${bank['title']}.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = qCtrl.text.trim().isNotEmpty && confirmed && !saving;
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CleanButton(
              label: 'Close',
              variant: CleanButtonVariant.outline,
              onPressed: saving ? null : () => Navigator.of(ctx).pop(),
            ),
            const SizedBox(width: 10),
            CleanButton(
              label: 'Add Question',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      final opts = qType == 'mcq'
                          ? [
                              optACtrl.text.trim(),
                              optBCtrl.text.trim(),
                              optCCtrl.text.trim(),
                              optDCtrl.text.trim(),
                            ].where((o) => o.isNotEmpty).toList()
                          : <String>[];
                      try {
                        await repo.createQuestion(
                          collegeId: collegeId,
                          bankId: bank['id'].toString(),
                          questionText: qCtrl.text.trim(),
                          questionType: qType,
                          marks: double.tryParse(marksCtrl.text) ?? 2,
                          difficulty: 'medium',
                          topic: topicCtrl.text.trim(),
                          options: opts,
                          correctAnswer:
                              (qType == 'mcq' && opts.length > correctIdx)
                                  ? opts[correctIdx]
                                  : null,
                        );
                        questions =
                            await repo.fetchQuestions(bank['id'].toString());
                        qCtrl.clear();
                        topicCtrl.clear();
                        optACtrl.clear();
                        optBCtrl.clear();
                        optCCtrl.clear();
                        optDCtrl.clear();
                        setD(() {
                          confirmed = false;
                          saving = false;
                        });
                        if (mounted) {
                          CatalystToast.show(context, 'Question added to bank.',
                              tone: CatalystToastTone.success);
                        }
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(
                              context, 'Failed to add question: $e',
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );

    qCtrl.dispose();
    marksCtrl.dispose();
    topicCtrl.dispose();
    optACtrl.dispose();
    optBCtrl.dispose();
    optCCtrl.dispose();
    optDCtrl.dispose();
  }

  Future<void> _createBankPanel(String collegeId) async {
    final subjects = ref.read(subjectsProvider).value ?? [];
    if (subjects.isEmpty) return;
    var subId = subjects.first.id;
    final tCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Question Bank',
      subtitle: 'Organize subject questions for exams and online quizzes',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Subject',
            value: subId,
            expandTrigger: true,
            options: subjects
                .map((s) =>
                    CleanDropdownOption<String>(value: s.id, label: s.name))
                .toList(),
            onChanged: (v) => setD(() => subId = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: tCtrl,
            label: 'Bank Title *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          _TeachingConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm creating this question bank.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = tCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Create Bank',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(examRepositoryProvider)
                            .createQuestionBank(
                              collegeId: collegeId,
                              subjectId: subId,
                              title: tCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Question bank created.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, '$e',
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    tCtrl.dispose();
  }

  Future<void> _createNormalPaperPanel(String collegeId) async {
    final subjects = ref.read(subjectsProvider).value ?? [];
    if (subjects.isEmpty) {
      CatalystToast.show(context, 'Configure subjects first.',
          tone: CatalystToastTone.warning);
      return;
    }
    final repo = ref.read(examRepositoryProvider);
    var subId = subjects.first.id;
    String? selectedBankId =
        _banks.isNotEmpty ? _banks.first['id'].toString() : null;
    List<Map<String, dynamic>> bankQuestions = selectedBankId != null
        ? await repo.fetchQuestions(selectedBankId)
        : [];
    final pickedFromBank = <Map<String, dynamic>>[];

    if (!mounted) return;
    final titleCtrl = TextEditingController(text: 'Mid-Term Examination Paper');
    final durCtrl = TextEditingController(text: '90');
    final marksCtrl = TextEditingController(text: '50');
    final instrCtrl =
        TextEditingController(text: 'Answer all questions clearly.');
    final secAText = TextEditingController(
      text: 'Define time complexity and asymptotic notations.',
    );
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Build Normal Question Paper',
      subtitle: 'Assemble exam paper sections and export print-ready PDF',
      width: 560,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Subject',
            value: subId,
            expandTrigger: true,
            options: subjects
                .map((s) => CleanDropdownOption<String>(
                    value: s.id, label: '${s.code} — ${s.name}'))
                .toList(),
            onChanged: (v) => setD(() => subId = v),
          ),
          const SizedBox(height: 14),
          CatalystTextField(controller: titleCtrl, label: 'Paper Title'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CatalystTextField(
                  controller: durCtrl,
                  label: 'Duration (min)',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CatalystTextField(
                  controller: marksCtrl,
                  label: 'Total Marks',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          CatalystTextField(controller: instrCtrl, label: 'Instructions'),
          if (_banks.isNotEmpty) ...[
            const SizedBox(height: 16),
            const ShadDivider(),
            const SizedBox(height: 14),
            Text(
              'Pick Questions from Bank (${pickedFromBank.length} selected)',
              style: Theme.of(ctx).textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            CleanDropdown<String>(
              label: 'Source Question Bank',
              value: selectedBankId ?? _banks.first['id'].toString(),
              expandTrigger: true,
              options: _banks
                  .map((b) => CleanDropdownOption<String>(
                        value: b['id'].toString(),
                        label: b['title'].toString(),
                      ))
                  .toList(),
              onChanged: (v) async {
                final qs = await repo.fetchQuestions(v);
                setD(() {
                  selectedBankId = v;
                  bankQuestions = qs;
                });
              },
            ),
            const SizedBox(height: 8),
            for (final q in bankQuestions.take(8))
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: ctx.clean.primary,
                value: pickedFromBank.any((p) => p['id'] == q['id']),
                title: Text('[${q['marks']}m] ${q['question_text']}'),
                onChanged: (add) => setD(() {
                  if (add == true) {
                    pickedFromBank.add(q);
                  } else {
                    pickedFromBank.removeWhere((p) => p['id'] == q['id']);
                  }
                }),
              ),
          ],
          const SizedBox(height: 14),
          const ShadDivider(),
          const SizedBox(height: 14),
          CatalystTextField(
            controller: secAText,
            label: 'Additional Custom Questions (one per line)',
            minLines: 3,
            maxLines: 5,
          ),
          const SizedBox(height: 16),
          _TeachingConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm saving this normal question paper.',
            onChanged: (v) => setD(() => confirmed = v),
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
            label: 'Save Paper',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      final manualLines = secAText.text
                          .split('\n')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toList();
                      final total = double.tryParse(marksCtrl.text) ?? 50;
                      final sectionsJson = <Map<String, dynamic>>[];

                      if (pickedFromBank.isNotEmpty) {
                        sectionsJson.add({
                          'title': 'Section A — From Question Bank',
                          'questions': pickedFromBank
                              .map((q) => {
                                    'question_id': q['id'],
                                    'text': q['question_text'],
                                    'marks': q['marks'] ?? 2,
                                  })
                              .toList(),
                        });
                      }
                      if (manualLines.isNotEmpty) {
                        sectionsJson.add({
                          'title': pickedFromBank.isEmpty
                              ? 'Section A — Answer all questions'
                              : 'Section B — Long / Custom Questions',
                          'questions': manualLines
                              .map((line) => {
                                    'text': line,
                                    'marks': (total / manualLines.length)
                                        .toStringAsFixed(0),
                                  })
                              .toList(),
                        });
                      }

                      await repo.createQuestionPaper(
                        collegeId: collegeId,
                        subjectId: subId,
                        title: titleCtrl.text.trim(),
                        kind: 'normal',
                        durationMinutes: int.tryParse(durCtrl.text) ?? 90,
                        totalMarks: total,
                        instructions: instrCtrl.text.trim(),
                        sectionsJson: sectionsJson,
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Question paper saved.',
                            tone: CatalystToastTone.success);
                      }
                      _load();
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(context, '$e',
                            tone: CatalystToastTone.danger);
                      }
                    }
                  },
          ),
        ],
      ),
    );

    titleCtrl.dispose();
    durCtrl.dispose();
    marksCtrl.dispose();
    instrCtrl.dispose();
    secAText.dispose();
  }

  Future<void> _exportPaperPdf(
      Map<String, dynamic> p, String collegeName) async {
    try {
      final secs = (p['sections_json'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final bytes = await CatalystPdfService.buildQuestionPaperPdf(
        collegeName: collegeName,
        title: p['title'].toString(),
        subjectName:
            '${p['subjects']?['code'] ?? ''} ${p['subjects']?['name'] ?? ''}',
        durationMinutes: (p['duration_minutes'] as num?)?.toInt() ?? 90,
        totalMarks: (p['total_marks'] as num?)?.toDouble() ?? 50,
        instructions: p['instructions']?.toString(),
        sections: secs,
      );
      await CatalystPdfService.shareOrPrintPdf(
        bytes: bytes,
        filename: '${p['title']}.pdf',
      );
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'PDF export failed: $e',
            tone: CatalystToastTone.danger);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    final subjects = ref.watch(subjectsProvider).value ?? [];
    final collegeName =
        ref.watch(collegeProfileProvider).value?['name']?.toString() ??
            'Catalyst College';
    if (collegeId == null) return const SizedBox.shrink();

    final q = _searchCtrl.text.trim().toLowerCase();
    final filteredPapers = q.isEmpty
        ? _papers
        : _papers.where((p) {
            final t = (p['title'] ?? '').toString().toLowerCase();
            final s = (p['subjects']?['code'] ?? '').toString().toLowerCase();
            return t.contains(q) || s.contains(q);
          }).toList();

    final showPaperSearch =
        _papers.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Question Banks (${_banks.length})',
            subtitle:
                'Curate subject question banks for MCQs and descriptive papers',
            trailing: CleanButton(
              label: 'New Question Bank',
              variant: CleanButtonVariant.outline,
              size: CleanButtonSize.compact,
              icon: LucideIcons.plus,
              onPressed:
                  subjects.isEmpty ? null : () => _createBankPanel(collegeId),
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 180),
                  )
                : _error != null
                    ? CatalystErrorState(message: _error!, onRetry: _load)
                    : CatalystDataTable<Map<String, dynamic>>(
                      items: _banks,
                      embedded: true,
                      emptyTitle: 'No Question Banks Yet',
                      emptyMessage:
                          'Create a subject question bank to start storing MCQs and essay items.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Bank Title',
                          cellBuilder: (_, b) => Text(
                            b['title']?.toString() ?? '',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject',
                          cellBuilder: (_, b) => CleanStatusBadge(
                            label: b['subjects']?['code']?.toString() ?? '—',
                            tone: CleanStatusTone.blue,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, b) => CleanButton(
                            label: 'Open Bank',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () => _openBankQuestionsPanel(b),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, b) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${b['title']} (${b['subjects']?['code'] ?? ''})',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            CleanButton(
                              label: 'Open Bank',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              onPressed: () => _openBankQuestionsPanel(b),
                            ),
                          ],
                        ),
                      ),
                    ),
          ),
          if (!_loading && _error == null) ...[
            const SizedBox(height: 16),
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Question Papers (${_papers.length})',
              subtitle: 'Assemble and export printable normal paper PDFs',
              trailing: CleanButton(
                label: 'Build Question Paper',
                size: CleanButtonSize.compact,
                icon: LucideIcons.filePlus,
                onPressed: () => _createNormalPaperPanel(collegeId),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showPaperSearch) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: 280,
                        child: CleanSearchInput(
                          height: 36,
                          controller: _searchCtrl,
                          hint: 'Search papers by title or subject...',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  CatalystDataTable<Map<String, dynamic>>(
                      items: filteredPapers,
                      embedded: true,
                      emptyTitle: 'No Question Papers Created',
                      emptyMessage:
                          'Build a question paper to export print-ready PDFs.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Paper Title',
                          cellBuilder: (_, p) => Text(
                            p['title'].toString(),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject',
                          cellBuilder: (_, p) => Text(
                            p['subjects']?['code']?.toString() ?? '—',
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Marks & Time',
                          cellBuilder: (_, p) => Text(
                            '${p['total_marks']} Marks  •  ${p['duration_minutes']} min',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Export',
                          cellBuilder: (_, p) => CleanButton(
                            label: 'Export PDF',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            icon: LucideIcons.printer,
                            onPressed: () => _exportPaperPdf(p, collegeName),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, p) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p['title'].toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  Text(
                                    '${p['subjects']?['code'] ?? ''} • ${p['total_marks']} Marks • ${p['duration_minutes']} min',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            CleanButton(
                              label: 'Export PDF',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              icon: LucideIcons.printer,
                              onPressed: () => _exportPaperPdf(p, collegeName),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModelPapersTab extends ConsumerStatefulWidget {
  const _ModelPapersTab();

  @override
  ConsumerState<_ModelPapersTab> createState() => _ModelPapersTabState();
}

class _ModelPapersTabState extends ConsumerState<_ModelPapersTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _papers = [];
  bool _loading = true;
  String? _error;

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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows =
          await ref.read(examRepositoryProvider).fetchModelPapers(collegeId);
      if (mounted) setState(() => _papers = rows);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _uploadPdfPanel(String collegeId) async {
    final classes = ref.read(classesProvider).value ?? [];
    final subjects = ref.read(subjectsProvider).value ?? [];
    if (classes.isEmpty || subjects.isEmpty) {
      CatalystToast.show(context, 'Need Classes and Subjects first.',
          tone: CatalystToastTone.warning);
      return;
    }

    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();

    var classId = classes.first.id;
    var subId = subjects.first.id;
    final titleCtrl = TextEditingController(text: file.name);
    final ayCtrl = TextEditingController(text: '2025-26');
    var confirmed = false;
    var saving = false;

    if (!mounted) return;
    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Publish Model Paper PDF',
      subtitle: 'Selected file: ${file.name}',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: titleCtrl,
            label: 'Paper Title *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Target Class',
            value: classId,
            expandTrigger: true,
            options: classes
                .map((c) =>
                    CleanDropdownOption<String>(value: c.id, label: c.name))
                .toList(),
            onChanged: (v) => setD(() => classId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Subject',
            value: subId,
            expandTrigger: true,
            options: subjects
                .map((s) =>
                    CleanDropdownOption<String>(value: s.id, label: s.name))
                .toList(),
            onChanged: (v) => setD(() => subId = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(controller: ayCtrl, label: 'Exam Year'),
          const SizedBox(height: 16),
          _TeachingConfirmBox(
            value: confirmed,
            enabled: !saving,
            text:
                'Confirm uploading and publishing this model question paper to students.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = titleCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Upload PDF',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref.read(examRepositoryProvider).uploadModelPaper(
                              collegeId: collegeId,
                              classId: classId,
                              subjectId: subId,
                              title: titleCtrl.text.trim(),
                              academicYear: ayCtrl.text.trim(),
                              fileBytes: bytes,
                              fileName: file.name,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Model paper published.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, '$e',
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    titleCtrl.dispose();
    ayCtrl.dispose();
  }

  Future<void> _downloadModelPaper(Map<String, dynamic> p) async {
    try {
      final url = await ref
          .read(examRepositoryProvider)
          .getModelPaperSignedUrl(p['file_path'].toString());
      await launchUrl(Uri.parse(url));
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, '$e', tone: CatalystToastTone.danger);
      }
    }
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _papers;
    return _papers.where((p) {
      final t = (p['title'] ?? '').toString().toLowerCase();
      final sub = (p['subjects']?['code'] ?? '').toString().toLowerCase();
      final cls = (p['classes']?['name'] ?? '').toString().toLowerCase();
      return t.contains(q) || sub.contains(q) || cls.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    if (collegeId == null) return const SizedBox.shrink();
    final showFilters =
        _papers.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Previous & Model Question Papers',
            subtitle:
                'Share past exam sets and sample question papers by class and subject',
            trailing: CleanButton(
              label: 'Upload PDF Paper',
              icon: LucideIcons.upload,
              size: CleanButtonSize.compact,
              onPressed: () => _uploadPdfPanel(collegeId),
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
                            Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: 300,
                                child: CleanSearchInput(
                                  height: 36,
                                  controller: _searchCtrl,
                                  hint:
                                      'Search paper title, subject code, or class...',
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          CatalystDataTable<Map<String, dynamic>>(
                      items: _filtered,
                      embedded: true,
                      emptyTitle: 'No Model Papers Uploaded',
                      emptyMessage:
                          'Upload PDF papers for students in their class.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Paper Title',
                          cellBuilder: (_, p) => Text(
                            p['title'].toString(),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject & Class',
                          cellBuilder: (_, p) => Text(
                            '${p['subjects']?['code'] ?? ''}  •  ${p['classes']?['name'] ?? ''}',
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Year',
                          cellBuilder: (_, p) => CleanStatusBadge(
                            label: p['academic_year']?.toString() ?? '—',
                            tone: CleanStatusTone.neutral,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, p) => CleanButton(
                            label: 'Download',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            icon: LucideIcons.download,
                            onPressed: () => _downloadModelPaper(p),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, p) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p['title'].toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  Text(
                                    '${p['subjects']?['code'] ?? ''} • ${p['classes']?['name'] ?? ''} • Year ${p['academic_year']}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            CleanButton(
                              label: 'Download',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              onPressed: () => _downloadModelPaper(p),
                            ),
                          ],
                        ),
                      ),
                    ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _FacultyQuizzesTab extends ConsumerStatefulWidget {
  const _FacultyQuizzesTab();

  @override
  ConsumerState<_FacultyQuizzesTab> createState() => _FacultyQuizzesTabState();
}

class _FacultyQuizzesTabState extends ConsumerState<_FacultyQuizzesTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _quizzes = [];
  bool _loading = true;
  String? _error;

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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows =
          await ref.read(examRepositoryProvider).fetchQuizzes(collegeId);
      if (mounted) setState(() => _quizzes = rows);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createQuizPanel(String collegeId) async {
    final subjects = ref.read(subjectsProvider).value ?? [];
    final sections = ref.read(sectionsProvider).value ?? [];
    if (subjects.isEmpty) {
      CatalystToast.show(context, 'Configure subjects first.',
          tone: CatalystToastTone.warning);
      return;
    }

    final repo = ref.read(examRepositoryProvider);
    final banks = await repo.fetchQuestionBanks(collegeId);

    if (!mounted) return;
    var subId = subjects.first.id;
    var secVal = sections.isNotEmpty ? sections.first.id : '';
    final titleCtrl = TextEditingController(text: 'Quick Concept Check');
    final durCtrl = TextEditingController(text: '15');
    final stemCtrl = TextEditingController();
    final optACtrl = TextEditingController();
    final optBCtrl = TextEditingController();
    final optCCtrl = TextEditingController();
    final optDCtrl = TextEditingController();
    var correctIdx = 0;
    final draftQuestions = <Map<String, dynamic>>[];
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Online Timed Quiz',
      subtitle: 'Auto-graded MCQ test imported from question bank or authored inline',
      width: 560,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(controller: titleCtrl, label: 'Quiz Title'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CleanDropdown<String>(
                  label: 'Subject',
                  value: subId,
                  expandTrigger: true,
                  options: subjects
                      .map((s) => CleanDropdownOption<String>(
                          value: s.id, label: s.name))
                      .toList(),
                  onChanged: (v) => setD(() => subId = v),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 110,
                child: CatalystTextField(
                  controller: durCtrl,
                  label: 'Minutes',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          if (sections.isNotEmpty) ...[
            const SizedBox(height: 14),
            CleanDropdown<String>(
              label: 'Target Section',
              value: secVal,
              expandTrigger: true,
              options: [
                const CleanDropdownOption(value: '', label: 'All Sections'),
                ...sections.map((s) => CleanDropdownOption<String>(
                    value: s.id, label: 'Section ${s.name}')),
              ],
              onChanged: (v) => setD(() => secVal = v),
            ),
          ],
          if (banks.isNotEmpty) ...[
            const SizedBox(height: 14),
            CleanButton(
              label: 'Import MCQs from Question Bank',
              variant: CleanButtonVariant.outline,
              size: CleanButtonSize.compact,
              icon: LucideIcons.database,
              onPressed: () async {
                final qs =
                    await repo.fetchQuestions(banks.first['id'].toString());
                var added = 0;
                for (final q in qs) {
                  final opts = (q['options_json'] as List? ?? [])
                      .map((e) => e.toString())
                      .toList();
                  if (opts.isNotEmpty) {
                    draftQuestions.add({
                      'question': q['question_text'],
                      'options': opts,
                      'correct_answer':
                          q['correct_answer_json']?.toString() ?? opts.first,
                      'marks': q['marks'] ?? 1.0,
                    });
                    added++;
                  }
                }
                setD(() {});
                if (ctx.mounted) {
                  CatalystToast.show(ctx, 'Imported $added MCQ(s) from bank.',
                      tone: CatalystToastTone.info);
                }
              },
            ),
          ],
          const SizedBox(height: 16),
          const ShadDivider(),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Questions Added', style: Theme.of(ctx).textTheme.titleSmall),
              CleanStatusBadge(
                label: '${draftQuestions.length} MCQs',
                tone: draftQuestions.isEmpty
                    ? CleanStatusTone.neutral
                    : CleanStatusTone.blue,
              ),
            ],
          ),
          const SizedBox(height: 12),
          CatalystTextField(controller: stemCtrl, label: 'Question Stem'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: CatalystTextField(
                      controller: optACtrl, label: 'Option A')),
              const SizedBox(width: 8),
              Expanded(
                  child: CatalystTextField(
                      controller: optBCtrl, label: 'Option B')),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                  child: CatalystTextField(
                      controller: optCCtrl, label: 'Option C')),
              const SizedBox(width: 8),
              Expanded(
                  child: CatalystTextField(
                      controller: optDCtrl, label: 'Option D')),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: CleanDropdown<int>(
                  label: 'Correct Option',
                  value: correctIdx,
                  expandTrigger: true,
                  options: const [
                    CleanDropdownOption(value: 0, label: 'Option A'),
                    CleanDropdownOption(value: 1, label: 'Option B'),
                    CleanDropdownOption(value: 2, label: 'Option C'),
                    CleanDropdownOption(value: 3, label: 'Option D'),
                  ],
                  onChanged: (v) => setD(() => correctIdx = v),
                ),
              ),
              const SizedBox(width: 10),
              CleanButton(
                label: 'Add Question',
                variant: CleanButtonVariant.outline,
                onPressed: () {
                  final opts = [
                    optACtrl.text.trim(),
                    optBCtrl.text.trim(),
                    optCCtrl.text.trim(),
                    optDCtrl.text.trim(),
                  ];
                  if (stemCtrl.text.trim().isEmpty ||
                      opts.any((o) => o.isEmpty)) {
                    return;
                  }
                  setD(() {
                    draftQuestions.add({
                      'question': stemCtrl.text.trim(),
                      'options': opts,
                      'correct_answer': opts[correctIdx],
                      'marks': 1.0,
                    });
                    stemCtrl.clear();
                    optACtrl.clear();
                    optBCtrl.clear();
                    optCCtrl.clear();
                    optDCtrl.clear();
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          _TeachingConfirmBox(
            value: confirmed,
            enabled: !saving,
            text:
                'Confirm publishing this live quiz (${draftQuestions.length} questions).',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = draftQuestions.isNotEmpty && confirmed && !saving;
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
              label: 'Publish Quiz (${draftQuestions.length}Q)',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await repo.createQuiz(
                          collegeId: collegeId,
                          subjectId: subId,
                          sectionId: secVal.isEmpty ? null : secVal,
                          title: titleCtrl.text.trim(),
                          durationMinutes: int.tryParse(durCtrl.text) ?? 15,
                          questions: draftQuestions,
                          publishNow: true,
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Quiz published!',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(
                              context, 'Failed to publish quiz: $e',
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );

    titleCtrl.dispose();
    durCtrl.dispose();
    stemCtrl.dispose();
    optACtrl.dispose();
    optBCtrl.dispose();
    optCCtrl.dispose();
    optDCtrl.dispose();
  }

  Future<void> _viewAttemptsPanel(Map<String, dynamic> quiz) async {
    final repo = ref.read(examRepositoryProvider);
    final attempts = await repo.fetchQuizAttempts(quiz['id'].toString());
    if (!mounted) return;
    final avgPct = attempts.isEmpty
        ? 0.0
        : attempts
                .map((a) {
                  final maxS = (a['max_score'] as num?)?.toDouble() ?? 1;
                  final sc = (a['score'] as num?)?.toDouble() ?? 0;
                  return maxS == 0 ? 0.0 : (sc * 100.0 / maxS);
                })
                .reduce((a, b) => a + b) /
            attempts.length;

    await showCleanSidePanel<void>(
      context: context,
      title: 'Quiz Submissions',
      subtitle: '${quiz['title']}',
      width: 480,
      footerBuilder: (panelCtx) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Close',
            variant: CleanButtonVariant.outline,
            onPressed: () => Navigator.of(panelCtx).pop(),
          ),
        ],
      ),
      builder: (panelCtx) => attempts.isEmpty
          ? const CatalystEmptyState(
              icon: LucideIcons.inbox,
              title: 'No Submissions Yet',
              message: 'Student attempts and scores will appear here.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CleanStatusBadge(
                  label:
                      '${attempts.length} Submissions  •  Avg Score: ${avgPct.toStringAsFixed(1)}%',
                  tone: CleanStatusTone.blue,
                ),
                const SizedBox(height: 16),
                ...attempts.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: CleanCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${a['students']?['pin_number'] ?? '-'}  ${a['students']?['profiles']?['full_name'] ?? ''}',
                                style: Theme.of(panelCtx).textTheme.titleSmall,
                              ),
                            ),
                            CleanStatusBadge(
                              label:
                                  '${a['score'] ?? 0} / ${a['max_score'] ?? 0}',
                              tone: CleanStatusTone.success,
                            ),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
    );
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _quizzes;
    return _quizzes.where((quiz) {
      final t = (quiz['title'] ?? '').toString().toLowerCase();
      final sub = (quiz['subjects']?['code'] ?? '').toString().toLowerCase();
      return t.contains(q) || sub.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    if (collegeId == null) return const SizedBox.shrink();
    final showFilters =
        _quizzes.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Timed Quizzes & Analytics',
            subtitle:
                'Publish auto-graded MCQ quizzes and inspect submission percentiles',
            trailing: CleanButton(
              label: 'New Quiz',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _createQuizPanel(collegeId),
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
                            Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: 300,
                                child: CleanSearchInput(
                                  height: 36,
                                  controller: _searchCtrl,
                                  hint: 'Search quiz title or subject code...',
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          CatalystDataTable<Map<String, dynamic>>(
                      items: _filtered,
                      embedded: true,
                      emptyTitle: 'No Quizzes Published',
                      emptyMessage:
                          'Create an auto-graded MCQ quiz for your students.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Quiz Title',
                          cellBuilder: (_, q) => Text(
                            q['title'].toString(),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject & Section',
                          cellBuilder: (_, q) => Text(
                            '${q['subjects']?['code'] ?? ''}  •  Sec ${q['sections']?['name'] ?? 'All'}',
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Duration',
                          numeric: true,
                          cellBuilder: (_, q) => CleanStatusBadge(
                            label: '${q['duration_minutes']} min',
                            tone: CleanStatusTone.neutral,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Results',
                          cellBuilder: (_, q) => CleanButton(
                            label: 'View Submissions',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () => _viewAttemptsPanel(q),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, q) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    q['title'].toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  Text(
                                    '${q['subjects']?['code'] ?? ''} • Sec ${q['sections']?['name'] ?? 'All'} • ${q['duration_minutes']} min',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            CleanButton(
                              label: 'Submissions',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              onPressed: () => _viewAttemptsPanel(q),
                            ),
                          ],
                        ),
                      ),
                    ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _TeachingConfirmBox extends StatelessWidget {
  const _TeachingConfirmBox({
    required this.value,
    required this.enabled,
    required this.text,
    required this.onChanged,
  });

  final bool value;
  final bool enabled;
  final String text;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: c.borderLight),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: CheckboxListTile(
        value: value,
        onChanged: enabled ? (v) => onChanged(v ?? false) : null,
        controlAffinity: ListTileControlAffinity.leading,
        dense: true,
        contentPadding: EdgeInsets.zero,
        activeColor: c.primary,
        title: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w500,
              ),
        ),
      ),
    );
  }
}
