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
    final boot = ref.watch(bootControllerProvider).value;
    final quizzesEnabled = boot?.quizzesEnabled ?? true;
    final pages = [
      const _FacultyTimetableSectionsTab(),
      const _QuestionBankPapersTab(),
      const _ModelPapersTab(),
      quizzesEnabled
          ? const _FacultyQuizzesTab()
          : const CatalystEmptyState(
              icon: LucideIcons.ban,
              title: 'Quizzes Module Disabled',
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
            Tab(text: 'Timetable & Sections'),
            Tab(text: 'Question Bank & Papers'),
            Tab(text: 'Model Papers'),
            Tab(text: 'Quizzes'),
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

  List<Map<String, dynamic>> _entries = [];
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
      final repo = ref.read(attendanceRepositoryProvider);
      final facId = await repo.fetchFacultyIdForCurrentUser();
      final all = await repo.fetchTimetables(collegeId);
      final filtered = facId == null
          ? all
          : all.where((e) => e['faculty_id'] == facId).toList();
      if (mounted) setState(() => _entries = filtered);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sections = ref.watch(sectionsProvider).value ?? [];
    final students = ref.watch(studentsListProvider).value ?? [];

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Text('My Weekly Timetable',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: CatalystSpacing.s12),
        if (_loading)
          const CatalystLoadingState(message: 'Loading weekly schedule...')
        else if (_entries.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.calendar,
            title: 'No assigned timetable slots',
            message: 'Contact your College Admin to publish your timetable.',
          )
        else
          ..._entries.map((row) {
            final dLabel =
                _days[row['day_of_week']] ?? 'Day ${row['day_of_week']}';
            final slot = row['timetable_slots'] as Map<String, dynamic>?;
            final sub = row['subjects'] as Map<String, dynamic>?;
            final sec = row['sections'] as Map<String, dynamic>?;
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
              child: CatalystCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '$dLabel | ${slot?['name'] ?? ''} (${slot?['start_time'] ?? ''}-${slot?['end_time'] ?? ''})  —  ${sub?['code'] ?? ''} ${sub?['name'] ?? ''}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    CatalystBadge(label: 'Sec ${sec?['name'] ?? '-'}'),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: CatalystSpacing.s24),
        Text('Section Transfer Helper (${students.length} students)',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: CatalystSpacing.s8),
        if (sections.isNotEmpty && students.isNotEmpty)
          CatalystButton(
            label: 'Move Student Between Sections',
            variant: CatalystButtonVariant.secondary,
            icon: LucideIcons.arrowRightLeft,
            onPressed: () async {
              var stuId = students.first.id;
              var secId = sections.first.id;
              final reasonCtrl = TextEditingController(text: 'Batch rebalance');
              final ok = await showCatalystDialog<bool>(
                context: context,
                title: 'Transfer Student Section',
                content: StatefulBuilder(
                  builder: (ctx, setD) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: stuId,
                        decoration: const InputDecoration(labelText: 'Student'),
                        items: students
                            .map((s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(
                                      '${s.pinNumber} — ${s.profiles?['full_name'] ?? 'Student'}'),
                                ))
                            .toList(),
                        onChanged: (v) => setD(() => stuId = v ?? stuId),
                      ),
                      const SizedBox(height: CatalystSpacing.s12),
                      DropdownButtonFormField<String>(
                        initialValue: secId,
                        decoration:
                            const InputDecoration(labelText: 'Target Section'),
                        items: sections
                            .map((s) => DropdownMenuItem(
                                value: s.id,
                                child: Text('Section ${s.name}')))
                            .toList(),
                        onChanged: (v) => setD(() => secId = v ?? secId),
                      ),
                      const SizedBox(height: CatalystSpacing.s12),
                      CatalystTextField(controller: reasonCtrl, label: 'Reason'),
                    ],
                  ),
                ),
                actions: [
                  CatalystButton(
                      label: 'Cancel',
                      variant: CatalystButtonVariant.ghost,
                      onPressed: () => Navigator.pop(context, false)),
                  CatalystButton(
                      label: 'Transfer',
                      onPressed: () => Navigator.pop(context, true)),
                ],
              );
              if (ok == true) {
                try {
                  await ref.read(academicRepositoryProvider).transferStudent(
                        studentId: stuId,
                        targetSectionId: secId,
                        reason: reasonCtrl.text,
                      );
                  if (context.mounted) {
                    CatalystToast.show(context, 'Section updated.',
                        tone: CatalystToastTone.success);
                  }
                } catch (e) {
                  if (context.mounted) {
                    CatalystToast.show(context, 'Transfer blocked: $e',
                        tone: CatalystToastTone.danger);
                  }
                }
              }
            },
          ),
      ],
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
  List<Map<String, dynamic>> _banks = [];
  List<Map<String, dynamic>> _papers = [];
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
      final b = await repo.fetchQuestionBanks(collegeId);
      final p = await repo.fetchQuestionPapers(collegeId);
      if (mounted) {
        setState(() {
          _banks = b;
          _papers = p;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openBankQuestions(Map<String, dynamic> bank) async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    final repo = ref.read(examRepositoryProvider);
    final questions = await repo.fetchQuestions(bank['id'].toString());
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

    await showCatalystDialog<void>(
      context: context,
      maxWidth: 660,
      title: 'Question Bank — ${bank['title']}',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (questions.isEmpty)
                const Text('No questions in this bank yet.')
              else
                ...questions.map((q) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: CatalystSpacing.s8),
                      child: CatalystCard(
                        padding: const EdgeInsets.all(CatalystSpacing.s8),
                        child: Text(
                          '[${q['question_type']} | ${q['marks']}m | ${q['topic'] ?? 'General'}] ${q['question_text']}',
                        ),
                      ),
                    )),
              const Divider(height: CatalystSpacing.s20),
              CatalystTextField(
                controller: qCtrl,
                label: 'Add Question Text',
                maxLines: 2,
              ),
              const SizedBox(height: CatalystSpacing.s8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: qType,
                      decoration: const InputDecoration(labelText: 'Type'),
                      items: const [
                        DropdownMenuItem(value: 'mcq', child: Text('MCQ')),
                        DropdownMenuItem(value: 'short', child: Text('Short')),
                        DropdownMenuItem(value: 'long', child: Text('Essay')),
                      ],
                      onChanged: (v) => setD(() => qType = v ?? 'short'),
                    ),
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  SizedBox(
                    width: 90,
                    child: CatalystTextField(
                      controller: marksCtrl,
                      label: 'Marks',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              if (qType == 'mcq') ...[
                const SizedBox(height: CatalystSpacing.s8),
                Row(
                  children: [
                    Expanded(
                        child: CatalystTextField(
                            controller: optACtrl, label: 'Option A')),
                    const SizedBox(width: CatalystSpacing.s8),
                    Expanded(
                        child: CatalystTextField(
                            controller: optBCtrl, label: 'Option B')),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s8),
                Row(
                  children: [
                    Expanded(
                        child: CatalystTextField(
                            controller: optCCtrl, label: 'Option C')),
                    const SizedBox(width: CatalystSpacing.s8),
                    Expanded(
                        child: CatalystTextField(
                            controller: optDCtrl, label: 'Option D')),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s8),
                DropdownButtonFormField<int>(
                  initialValue: correctIdx,
                  decoration:
                      const InputDecoration(labelText: 'Correct Option'),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Option A')),
                    DropdownMenuItem(value: 1, child: Text('Option B')),
                    DropdownMenuItem(value: 2, child: Text('Option C')),
                    DropdownMenuItem(value: 3, child: Text('Option D')),
                  ],
                  onChanged: (v) => setD(() => correctIdx = v ?? 0),
                ),
              ],
              const SizedBox(height: CatalystSpacing.s8),
              CatalystTextField(controller: topicCtrl, label: 'Topic'),
            ],
          ),
        ),
      ),
      actions: [
        CatalystButton(
            label: 'Close',
            variant: CatalystButtonVariant.ghost,
            onPressed: () => Navigator.pop(context)),
        CatalystButton(
          label: 'Add Question',
          onPressed: () async {
            if (qCtrl.text.trim().isEmpty) return;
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
                questionText: qCtrl.text,
                questionType: qType,
                marks: double.tryParse(marksCtrl.text) ?? 2,
                difficulty: 'medium',
                topic: topicCtrl.text,
                options: opts,
                correctAnswer:
                    (qType == 'mcq' && opts.length > correctIdx)
                        ? opts[correctIdx]
                        : null,
              );
              if (mounted && Navigator.of(context).canPop()) {
                Navigator.pop(context);
              }
            } catch (e) {
              if (mounted) {
                CatalystToast.show(context, 'Failed to add question: $e',
                    tone: CatalystToastTone.danger);
              }
            }
          },
        ),
      ],
    );
  }

  Future<void> _createNormalPaper(String collegeId) async {
    final subjects = ref.read(subjectsProvider).value ?? [];
    if (subjects.isEmpty) return;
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

    final ok = await showCatalystDialog<bool>(
      context: context,
      maxWidth: 660,
      title: 'Build Normal Question Paper & Export PDF',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              const SizedBox(height: CatalystSpacing.s8),
              CatalystTextField(controller: titleCtrl, label: 'Paper Title'),
              const SizedBox(height: CatalystSpacing.s8),
              Row(
                children: [
                  Expanded(
                    child: CatalystTextField(
                      controller: durCtrl,
                      label: 'Duration (min)',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  Expanded(
                    child: CatalystTextField(
                      controller: marksCtrl,
                      label: 'Total Marks',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: CatalystSpacing.s8),
              CatalystTextField(controller: instrCtrl, label: 'Instructions'),
              if (_banks.isNotEmpty) ...[
                const Divider(height: CatalystSpacing.s20),
                Text('Pick Questions from Bank (${pickedFromBank.length} selected)',
                    style: Theme.of(ctx).textTheme.titleSmall),
                const SizedBox(height: CatalystSpacing.s8),
                DropdownButtonFormField<String>(
                  initialValue: selectedBankId,
                  decoration:
                      const InputDecoration(labelText: 'Source Question Bank'),
                  items: _banks
                      .map((b) => DropdownMenuItem(
                          value: b['id'].toString(),
                          child: Text(b['title'].toString())))
                      .toList(),
                  onChanged: (v) async {
                    if (v == null) return;
                    final qs = await repo.fetchQuestions(v);
                    setD(() {
                      selectedBankId = v;
                      bankQuestions = qs;
                    });
                  },
                ),
                const SizedBox(height: CatalystSpacing.s4),
                for (final q in bankQuestions.take(8))
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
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
              const Divider(height: CatalystSpacing.s20),
              CatalystTextField(
                controller: secAText,
                label: 'Additional Custom Questions (one per line)',
                maxLines: 4,
              ),
            ],
          ),
        ),
      ),
      actions: [
        CatalystButton(
            label: 'Cancel',
            variant: CatalystButtonVariant.ghost,
            onPressed: () => Navigator.pop(context, false)),
        CatalystButton(
            label: 'Save Paper',
            onPressed: () => Navigator.pop(context, true)),
      ],
    );

    if (ok == true) {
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
                    'marks': (total / manualLines.length).toStringAsFixed(0),
                  })
              .toList(),
        });
      }

      await repo.createQuestionPaper(
        collegeId: collegeId,
        subjectId: subId,
        title: titleCtrl.text,
        kind: 'normal',
        durationMinutes: int.tryParse(durCtrl.text) ?? 90,
        totalMarks: total,
        instructions: instrCtrl.text,
        sectionsJson: sectionsJson,
      );
      _load();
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

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Question Banks & Normal Papers',
                style: Theme.of(context).textTheme.headlineSmall),
            Wrap(
              spacing: CatalystSpacing.s8,
              children: [
                CatalystButton(
                  label: 'New Question Bank',
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.plus,
                  onPressed: subjects.isEmpty
                      ? null
                      : () async {
                          var subId = subjects.first.id;
                          final tCtrl = TextEditingController();
                          final ok = await showCatalystDialog<bool>(
                            context: context,
                            title: 'Create Question Bank',
                            content: StatefulBuilder(
                              builder: (ctx, setD) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  DropdownButtonFormField<String>(
                                    initialValue: subId,
                                    decoration: const InputDecoration(
                                        labelText: 'Subject'),
                                    items: subjects
                                        .map((s) => DropdownMenuItem(
                                            value: s.id, child: Text(s.name)))
                                        .toList(),
                                    onChanged: (v) =>
                                        setD(() => subId = v ?? subId),
                                  ),
                                  const SizedBox(height: CatalystSpacing.s12),
                                  CatalystTextField(
                                      controller: tCtrl, label: 'Bank Title'),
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
                                  label: 'Create',
                                  onPressed: () =>
                                      Navigator.pop(context, true)),
                            ],
                          );
                          if (ok == true && tCtrl.text.trim().isNotEmpty) {
                            await ref
                                .read(examRepositoryProvider)
                                .createQuestionBank(
                                  collegeId: collegeId,
                                  subjectId: subId,
                                  title: tCtrl.text,
                                );
                            _load();
                          }
                        },
                ),
                CatalystButton(
                  label: 'Build Question Paper',
                  icon: LucideIcons.filePlus,
                  onPressed: () => _createNormalPaper(collegeId),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading question banks...')
        else ...[
          Text('Question Banks (${_banks.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          ..._banks.map((b) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  onTap: () => _openBankQuestions(b),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${b['title']} (${b['subjects']?['code'] ?? ''})',
                          style: Theme.of(context).textTheme.titleSmall),
                      const CatalystBadge(label: 'Open Bank'),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: CatalystSpacing.s20),
          Text('Question Papers (${_papers.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          ..._papers.map((p) => Padding(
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
                          Text(p['title'].toString(),
                              style: Theme.of(context).textTheme.titleSmall),
                          Text(
                            '${p['subjects']?['code'] ?? ''} | ${p['total_marks']} Marks | ${p['duration_minutes']} min',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      CatalystButton(
                        label: 'Export PDF',
                        variant: CatalystButtonVariant.secondary,
                        size: CatalystButtonSize.compact,
                        icon: LucideIcons.printer,
                        onPressed: () async {
                          final secs = (p['sections_json'] as List? ?? [])
                              .map((e) => Map<String, dynamic>.from(e as Map))
                              .toList();
                          final bytes =
                              await CatalystPdfService.buildQuestionPaperPdf(
                            collegeName: collegeName,
                            title: p['title'].toString(),
                            subjectName:
                                '${p['subjects']?['code'] ?? ''} ${p['subjects']?['name'] ?? ''}',
                            durationMinutes:
                                (p['duration_minutes'] as num?)?.toInt() ?? 90,
                            totalMarks:
                                (p['total_marks'] as num?)?.toDouble() ?? 50,
                            instructions: p['instructions']?.toString(),
                            sections: secs,
                          );
                          await CatalystPdfService.shareOrPrintPdf(
                            bytes: bytes,
                            filename: '${p['title']}.pdf',
                          );
                        },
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

class _ModelPapersTab extends ConsumerStatefulWidget {
  const _ModelPapersTab();

  @override
  ConsumerState<_ModelPapersTab> createState() => _ModelPapersTabState();
}

class _ModelPapersTabState extends ConsumerState<_ModelPapersTab> {
  List<Map<String, dynamic>> _papers = [];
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
      final rows =
          await ref.read(examRepositoryProvider).fetchModelPapers(collegeId);
      if (mounted) setState(() => _papers = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _uploadPdf(String collegeId) async {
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
    if (!mounted) return;
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Publish Model Paper PDF',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(controller: titleCtrl, label: 'Paper Title'),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: classId,
              decoration: const InputDecoration(labelText: 'Target Class'),
              items: classes
                  .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                  .toList(),
              onChanged: (v) => setD(() => classId = v ?? classId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: subId,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: subjects
                  .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                  .toList(),
              onChanged: (v) => setD(() => subId = v ?? subId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: ayCtrl, label: 'Exam Year'),
          ],
        ),
      ),
      actions: [
        CatalystButton(
            label: 'Cancel',
            variant: CatalystButtonVariant.ghost,
            onPressed: () => Navigator.pop(context, false)),
        CatalystButton(
            label: 'Upload PDF',
            onPressed: () => Navigator.pop(context, true)),
      ],
    );
    if (ok == true) {
      await ref.read(examRepositoryProvider).uploadModelPaper(
            collegeId: collegeId,
            classId: classId,
            subjectId: subId,
            title: titleCtrl.text,
            academicYear: ayCtrl.text,
            fileBytes: bytes,
            fileName: file.name,
          );
      _load();
    }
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
            Text('Previous & Model Question Papers',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'Upload PDF Paper',
              icon: LucideIcons.upload,
              onPressed: () => _uploadPdf(collegeId),
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading model papers...')
        else if (_papers.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.fileText,
            title: 'No model papers uploaded',
            message: 'Upload PDF papers for students in their class.',
          )
        else
          ..._papers.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p['title'].toString(),
                                style: Theme.of(context).textTheme.titleSmall),
                            Text(
                              '${p['subjects']?['code'] ?? ''} | ${p['classes']?['name'] ?? ''} | Year ${p['academic_year']}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      CatalystButton(
                        label: 'Download',
                        variant: CatalystButtonVariant.secondary,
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
    );
  }
}

class _FacultyQuizzesTab extends ConsumerStatefulWidget {
  const _FacultyQuizzesTab();

  @override
  ConsumerState<_FacultyQuizzesTab> createState() => _FacultyQuizzesTabState();
}

class _FacultyQuizzesTabState extends ConsumerState<_FacultyQuizzesTab> {
  List<Map<String, dynamic>> _quizzes = [];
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
      final rows =
          await ref.read(examRepositoryProvider).fetchQuizzes(collegeId);
      if (mounted) setState(() => _quizzes = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createQuizModal(String collegeId) async {
    final subjects = ref.read(subjectsProvider).value ?? [];
    final sections = ref.read(sectionsProvider).value ?? [];
    if (subjects.isEmpty) return;

    final repo = ref.read(examRepositoryProvider);
    final banks = await repo.fetchQuestionBanks(collegeId);

    if (!mounted) return;
    var subId = subjects.first.id;
    String? secId = sections.isNotEmpty ? sections.first.id : null;
    final titleCtrl = TextEditingController(text: 'Quick Concept Check');
    final durCtrl = TextEditingController(text: '15');
    final stemCtrl = TextEditingController();
    final optACtrl = TextEditingController();
    final optBCtrl = TextEditingController();
    final optCCtrl = TextEditingController();
    final optDCtrl = TextEditingController();
    var correctIdx = 0;
    final draftQuestions = <Map<String, dynamic>>[];

    await showCatalystDialog<void>(
      context: context,
      maxWidth: 660,
      title: 'Create Online Timed Quiz',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CatalystTextField(controller: titleCtrl, label: 'Quiz Title'),
              const SizedBox(height: CatalystSpacing.s8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: subId,
                      decoration: const InputDecoration(labelText: 'Subject'),
                      items: subjects
                          .map((s) =>
                              DropdownMenuItem(value: s.id, child: Text(s.name)))
                          .toList(),
                      onChanged: (v) => setD(() => subId = v ?? subId),
                    ),
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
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
                const SizedBox(height: CatalystSpacing.s8),
                DropdownButtonFormField<String?>(
                  initialValue: secId,
                  decoration: const InputDecoration(labelText: 'Section'),
                  items: sections
                      .map((s) => DropdownMenuItem<String?>(
                          value: s.id, child: Text('Section ${s.name}')))
                      .toList(),
                  onChanged: (v) => setD(() => secId = v),
                ),
              ],
              if (banks.isNotEmpty) ...[
                const SizedBox(height: CatalystSpacing.s8),
                CatalystButton(
                  label: 'Import MCQs from Question Bank',
                  variant: CatalystButtonVariant.secondary,
                  size: CatalystButtonSize.compact,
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
              const Divider(height: CatalystSpacing.s20),
              Text('Questions Added (${draftQuestions.length})',
                  style: Theme.of(ctx).textTheme.titleSmall),
              const SizedBox(height: CatalystSpacing.s8),
              CatalystTextField(controller: stemCtrl, label: 'Question Stem'),
              const SizedBox(height: CatalystSpacing.s8),
              Row(
                children: [
                  Expanded(
                      child: CatalystTextField(
                          controller: optACtrl, label: 'Option A')),
                  const SizedBox(width: CatalystSpacing.s8),
                  Expanded(
                      child: CatalystTextField(
                          controller: optBCtrl, label: 'Option B')),
                ],
              ),
              const SizedBox(height: CatalystSpacing.s8),
              Row(
                children: [
                  Expanded(
                      child: CatalystTextField(
                          controller: optCCtrl, label: 'Option C')),
                  const SizedBox(width: CatalystSpacing.s8),
                  Expanded(
                      child: CatalystTextField(
                          controller: optDCtrl, label: 'Option D')),
                ],
              ),
              const SizedBox(height: CatalystSpacing.s8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: correctIdx,
                      decoration:
                          const InputDecoration(labelText: 'Correct Option'),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Option A')),
                        DropdownMenuItem(value: 1, child: Text('Option B')),
                        DropdownMenuItem(value: 2, child: Text('Option C')),
                        DropdownMenuItem(value: 3, child: Text('Option D')),
                      ],
                      onChanged: (v) => setD(() => correctIdx = v ?? 0),
                    ),
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  CatalystButton(
                    label: 'Add Q',
                    variant: CatalystButtonVariant.secondary,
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
            ],
          ),
        ),
      ),
      actions: [
        CatalystButton(
            label: 'Cancel',
            variant: CatalystButtonVariant.ghost,
            onPressed: () => Navigator.pop(context)),
        CatalystButton(
          label: 'Publish Quiz (${draftQuestions.length}Q)',
          onPressed: () async {
            if (draftQuestions.isEmpty) return;
            try {
              await repo.createQuiz(
                collegeId: collegeId,
                subjectId: subId,
                sectionId: secId,
                title: titleCtrl.text,
                durationMinutes: int.tryParse(durCtrl.text) ?? 15,
                questions: draftQuestions,
                publishNow: true,
              );
              if (mounted && Navigator.of(context).canPop()) {
                Navigator.pop(context);
              }
              _load();
            } catch (e) {
              if (mounted) {
                CatalystToast.show(context, 'Failed to publish quiz: $e',
                    tone: CatalystToastTone.danger);
              }
            }
          },
        ),
      ],
    );
  }

  Future<void> _viewAttempts(Map<String, dynamic> quiz) async {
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

    await showCatalystDialog<void>(
      context: context,
      title: 'Quiz Results — ${quiz['title']}',
      content: attempts.isEmpty
          ? const Text('No student submissions yet.')
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CatalystBadge(
                    label:
                        '${attempts.length} Submissions | Avg Score: ${avgPct.toStringAsFixed(1)}%',
                    tone: CatalystBadgeTone.accent,
                  ),
                  const SizedBox(height: CatalystSpacing.s12),
                  ...attempts.map((a) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: CatalystSpacing.s8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                '${a['students']?['pin_number'] ?? '-'}  ${a['students']?['profiles']?['full_name'] ?? ''}'),
                            CatalystBadge(
                              label:
                                  '${a['score'] ?? 0} / ${a['max_score'] ?? 0}',
                              tone: CatalystBadgeTone.accent,
                            ),
                          ],
                        ),
                      )),
                ],
              ),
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
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Timed Quizzes & Analytics',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'New Quiz',
              icon: LucideIcons.plus,
              onPressed: () => _createQuizModal(collegeId),
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading quizzes...')
        else if (_quizzes.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.circleCheckBig,
            title: 'No quizzes published',
            message: 'Create an auto-graded MCQ quiz for your students.',
          )
        else
          ..._quizzes.map((q) => Padding(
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
                          Text(q['title'].toString(),
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(
                            '${q['subjects']?['code'] ?? ''} | Sec ${q['sections']?['name'] ?? 'All'} | ${q['duration_minutes']} min',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      CatalystButton(
                        label: 'View Submissions',
                        variant: CatalystButtonVariant.secondary,
                        size: CatalystButtonSize.compact,
                        onPressed: () => _viewAttempts(q),
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }
}
