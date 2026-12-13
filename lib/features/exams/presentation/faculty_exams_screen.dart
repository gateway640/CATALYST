import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/services/pdf_generator_service.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/exam_repository.dart';
import '../domain/exam_models.dart';
import 'omr_scanner_dialog.dart';

class FacultyExamsScreen extends ConsumerStatefulWidget {
  const FacultyExamsScreen({
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final int initialTab;
  final bool standaloneSection;

  @override
  ConsumerState<FacultyExamsScreen> createState() => _FacultyExamsScreenState();
}

class _FacultyExamsScreenState extends ConsumerState<FacultyExamsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    final omrEnabled = boot?.omrEnabled ?? true;
    final pages = [
      const _MarksEntryTab(),
      omrEnabled
          ? const _OmrExamsTab()
          : const Padding(
              padding: EdgeInsets.all(CatalystSpacing.s24),
              child: CatalystEmptyState(
                icon: LucideIcons.ban,
                title: 'OMR Module Disabled on Plan',
                message:
                    'Your institution plan currently has omr_enabled set to OFF. Ask your Super Admin to switch OMR Scanning ON under Super Admin -> Colleges -> Manage Plan & Flags.',
              ),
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
            Tab(text: 'Marks Entry & Submission'),
            Tab(text: 'OMR Exams & Scanning'),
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

class _MarksEntryTab extends ConsumerStatefulWidget {
  const _MarksEntryTab();

  @override
  ConsumerState<_MarksEntryTab> createState() => _MarksEntryTabState();
}

class _MarksEntryTabState extends ConsumerState<_MarksEntryTab> {
  List<Map<String, dynamic>> _examSubjects = [];
  Map<String, dynamic>? _selectedEs;
  List<_MarkRowState> _rows = [];
  String _currentStatus = 'draft';
  String? _returnComment;
  String? _error;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadSubjects() async {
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
      final list = await ref
          .read(examRepositoryProvider)
          .fetchCollegeExamSubjects(collegeId);
      if (mounted) {
        setState(() {
          _examSubjects = list;
          _loading = false;
        });
        if (list.isNotEmpty && _selectedEs == null) {
          await _selectExamSubject(list.first);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  Future<void> _selectExamSubject(Map<String, dynamic> es) async {
    setState(() {
      _selectedEs = es;
      _loading = true;
    });
    for (final r in _rows) {
      r.controller.dispose();
    }
    _rows = [];

    try {
      final roster = await ref
          .read(attendanceRepositoryProvider)
          .fetchStudentsForSection(es['section_id'].toString());
      final existingMarks = await ref
          .read(examRepositoryProvider)
          .fetchMarksForSubject(es['id'].toString());

      final markByStudent = {
        for (final m in existingMarks) m['student_id'].toString(): m,
      };

      var status = 'draft';
      String? retComment;
      final newRows = <_MarkRowState>[];

      for (final stu in roster) {
        final existing = markByStudent[stu.studentId];
        if (existing != null) {
          status = (existing['status'] ?? 'draft').toString();
          retComment ??= existing['return_comment']?.toString();
        }
        newRows.add(_MarkRowState(
          studentId: stu.studentId,
          pinNumber: stu.pinNumber,
          fullName: stu.fullName,
          isAbsent: existing?['is_absent'] == true,
          controller: TextEditingController(
            text: existing?['marks_obtained']?.toString() ?? '',
          ),
        ));
      }

      if (mounted) {
        setState(() {
          _rows = newRows;
          _currentStatus = status;
          _returnComment = retComment;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        CatalystToast.show(context, 'Failed to load marks sheet: $e',
            tone: CatalystToastTone.danger);
      }
    }
  }

  Future<void> _saveDraft({bool andSubmit = false}) async {
    final collegeId = ref.read(collegeIdProvider);
    final uid = ref.read(bootControllerProvider).value?.userId;
    if (collegeId == null || uid == null || _selectedEs == null) return;

    final maxMarks = (_selectedEs!['max_marks'] as num?)?.toDouble() ?? 100;
    final entries = <ExamMarkEntry>[];
    for (final r in _rows) {
      final parsed = double.tryParse(r.controller.text.trim());
      if (!r.isAbsent && parsed != null && (parsed < 0 || parsed > maxMarks)) {
        CatalystToast.show(
          context,
          'Invalid mark for ${r.pinNumber}: must be between 0 and $maxMarks.',
          tone: CatalystToastTone.warning,
        );
        return;
      }
      entries.add(ExamMarkEntry(
        studentId: r.studentId,
        pinNumber: r.pinNumber,
        fullName: r.fullName,
        isAbsent: r.isAbsent,
        marksObtained: r.isAbsent ? 0 : parsed,
      ));
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(examRepositoryProvider);
      await repo.saveExamMarks(
        examSubjectId: _selectedEs!['id'].toString(),
        collegeId: collegeId,
        enteredBy: uid,
        entries: entries,
      );
      if (andSubmit) {
        await repo.submitMarks(_selectedEs!['id'].toString());
      }
      if (mounted) {
        CatalystToast.show(
          context,
          andSubmit
              ? 'Marks submitted for admin/HOD validation.'
              : 'Draft marks saved.',
          tone: CatalystToastTone.success,
        );
      }
      await _selectExamSubject(_selectedEs!);
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Save failed: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isLocked =
        _currentStatus == 'validated' || _currentStatus == 'published';

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Text('Marks Entry & Submission Grid',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: CatalystSpacing.s12),
        if (_examSubjects.isEmpty && !_loading)
          const CatalystEmptyState(
            icon: LucideIcons.clipboardList,
            title: 'No exam subjects scheduled',
            message:
                'Ask College Admin to schedule exam papers under Exams & Validation.',
          )
        else ...[
          DropdownButtonFormField<String>(
            initialValue: _selectedEs?['id']?.toString(),
            decoration:
                const InputDecoration(labelText: 'Select Exam Paper / Section'),
            items: _examSubjects
                .map((es) => DropdownMenuItem(
                      value: es['id'].toString(),
                      child: Text(
                        '${es['exams']?['name'] ?? 'Exam'} — ${es['subjects']?['code'] ?? ''} ${es['subjects']?['name'] ?? ''} (Sec ${es['sections']?['name'] ?? ''})',
                      ),
                    ))
                .toList(),
            onChanged: (v) {
              final found = _examSubjects
                  .where((e) => e['id'].toString() == v)
                  .firstOrNull;
              if (found != null) _selectExamSubject(found);
            },
          ),
          const SizedBox(height: CatalystSpacing.s16),
          if (_selectedEs != null) ...[
            Wrap(
              spacing: CatalystSpacing.s12,
              runSpacing: CatalystSpacing.s8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: CatalystSpacing.s8,
                  children: [
                    CatalystBadge(
                      label: 'Status: ${_currentStatus.toUpperCase()}',
                      tone: isLocked
                          ? CatalystBadgeTone.success
                          : _currentStatus == 'submitted'
                              ? CatalystBadgeTone.accent
                              : CatalystBadgeTone.neutral,
                    ),
                    CatalystBadge(label: 'Max: ${_selectedEs!['max_marks']}'),
                  ],
                ),
                if (!isLocked && _rows.isNotEmpty)
                  Wrap(
                    spacing: CatalystSpacing.s8,
                    children: [
                      CatalystButton(
                        label: 'Save Draft',
                        variant: CatalystButtonVariant.secondary,
                        isLoading: _saving,
                        onPressed: () => _saveDraft(andSubmit: false),
                      ),
                      CatalystButton(
                        label: 'Submit for Validation',
                        icon: LucideIcons.send,
                        isLoading: _saving,
                        onPressed: () => _saveDraft(andSubmit: true),
                      ),
                    ],
                  ),
              ],
            ),
            if (_returnComment != null && _returnComment!.isNotEmpty) ...[
              const SizedBox(height: CatalystSpacing.s8),
              CatalystCard(
                child: Text(
                  'Returned by Validator: $_returnComment',
                  style: TextStyle(color: c.warning),
                ),
              ),
            ],
            const SizedBox(height: CatalystSpacing.s12),
            if (_error != null)
              CatalystErrorState(message: _error!, onRetry: _loadSubjects)
            else if (_loading)
              const CatalystLoadingState(message: 'Loading roster...')
            else if (_rows.isEmpty)
              CatalystEmptyState(
                icon: LucideIcons.users,
                title: 'No students enrolled in this section yet',
                message:
                    'Add or enroll students into Sec ${_selectedEs?['sections']?['name'] ?? ''} under People -> Students Directory, then tap Reload.',
                actionLabel: 'Reload Roster',
                onAction: () => _selectExamSubject(_selectedEs!),
              )
            else
              ..._rows.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                    child: CatalystCard(
                      padding: const EdgeInsets.all(CatalystSpacing.s12),
                      child: Wrap(
                        spacing: CatalystSpacing.s12,
                        runSpacing: CatalystSpacing.s8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: 240,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.fullName,
                                    style:
                                        Theme.of(context).textTheme.titleSmall),
                                Text('PIN: ${r.pinNumber}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 110,
                                child: CatalystTextField(
                                  controller: r.controller,
                                  label: 'Marks',
                                  enabled: !isLocked && !r.isAbsent,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                ),
                              ),
                              const SizedBox(width: CatalystSpacing.s12),
                              Column(
                                children: [
                                  const Text('AB', style: TextStyle(fontSize: 11)),
                                  Checkbox(
                                    value: r.isAbsent,
                                    onChanged: isLocked
                                        ? null
                                        : (v) => setState(
                                            () => r.isAbsent = v ?? false),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
          ],
        ],
      ],
    );
  }
}

class _MarkRowState {
  _MarkRowState({
    required this.studentId,
    required this.pinNumber,
    required this.fullName,
    required this.isAbsent,
    required this.controller,
  });

  final String studentId;
  final String pinNumber;
  final String fullName;
  bool isAbsent;
  final TextEditingController controller;
}

class _OmrExamsTab extends ConsumerStatefulWidget {
  const _OmrExamsTab();

  @override
  ConsumerState<_OmrExamsTab> createState() => _OmrExamsTabState();
}

class _OmrExamsTabState extends ConsumerState<_OmrExamsTab> {
  List<Map<String, dynamic>> _omrExams = [];
  List<Map<String, dynamic>> _templates = [];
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
      final omrs = await repo.fetchOmrExams(collegeId);
      final tpls = await repo.fetchOmrTemplates(collegeId);
      final es = await repo.fetchCollegeExamSubjects(collegeId);
      if (mounted) {
        setState(() {
          _omrExams = omrs;
          _templates = tpls;
          _examSubjects = es;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<String, String> _parseKey(String raw) {
    final clean = raw.trim().toUpperCase();
    final out = <String, String>{};
    if (clean.contains(':')) {
      for (final part in clean.split(',')) {
        final kv = part.split(':');
        if (kv.length == 2) {
          out[kv[0].trim()] = kv[1].trim();
        }
      }
    } else {
      final letters = clean.replaceAll(RegExp(r'[^A-E]'), '');
      for (var i = 0; i < letters.length; i++) {
        out['${i + 1}'] = letters[i];
      }
    }
    return out;
  }

  String _formatKey(Map<String, dynamic>? keyMap) {
    if (keyMap == null || keyMap.isEmpty) return '';
    final entries = keyMap.entries.toList()
      ..sort((a, b) =>
          (int.tryParse(a.key) ?? 0).compareTo(int.tryParse(b.key) ?? 0));
    return entries.map((e) => '${e.key}:${e.value}').join(', ');
  }

  Future<void> _editKeysModal(Map<String, dynamic> omr) async {
    final keysMap = omr['answer_keys_json'] as Map<String, dynamic>? ?? {};
    final scheme = omr['marking_scheme_json'] as Map<String, dynamic>? ?? {};
    final keyACtrl = TextEditingController(
        text: _formatKey(keysMap['A'] as Map<String, dynamic>?));
    final keyBCtrl = TextEditingController(
        text: _formatKey(keysMap['B'] as Map<String, dynamic>?));
    final posCtrl =
        TextEditingController(text: (scheme['correct'] ?? 1.0).toString());
    final negCtrl = TextEditingController(
        text: ((scheme['wrong'] as num?)?.abs() ?? 0.25).toString());

    final ok = await showCatalystDialog<bool>(
      context: context,
      maxWidth: 600,
      title: 'Edit OMR Key & Recompute Scores',
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(
                controller: keyACtrl, label: 'Set A Answer Key', maxLines: 2),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: keyBCtrl,
                label: 'Set B Answer Key (optional)',
                maxLines: 2),
            const SizedBox(height: CatalystSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: CatalystTextField(
                    controller: posCtrl,
                    label: 'Correct (+)',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s12),
                Expanded(
                  child: CatalystTextField(
                    controller: negCtrl,
                    label: 'Negative (-)',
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
            label: 'Update Key & Recompute',
            onPressed: () => Navigator.pop(context, true)),
      ],
    );

    if (ok == true) {
      try {
        final repo = ref.read(examRepositoryProvider);
        final keys = <String, dynamic>{'A': _parseKey(keyACtrl.text)};
        if (keyBCtrl.text.trim().isNotEmpty) {
          keys['B'] = _parseKey(keyBCtrl.text);
        }
        await repo.updateOmrAnswerKeys(
          omrExamId: omr['id'].toString(),
          answerKeys: keys,
          markingScheme: {
            'correct': double.tryParse(posCtrl.text) ?? 1.0,
            'wrong': -(double.tryParse(negCtrl.text)?.abs() ?? 0.25),
            'unmarked': 0.0,
            'multi': -(double.tryParse(negCtrl.text)?.abs() ?? 0.25),
          },
        );
        final updated = await repo.recomputeOmrScores(omr['id'].toString());
        if (mounted) {
          CatalystToast.show(
            context,
            'Answer key saved & recomputed $updated existing scan(s).',
            tone: CatalystToastTone.success,
          );
        }
        _load();
      } catch (e) {
        if (mounted) {
          CatalystToast.show(context, 'Update failed: $e',
              tone: CatalystToastTone.danger);
        }
      }
    }
  }

  Future<void> _createOmrExam(String collegeId) async {
    if (_templates.isEmpty || _examSubjects.isEmpty) {
      CatalystToast.show(
        context,
        'Ensure at least one OMR Template and Scheduled Exam Subject exist.',
        tone: CatalystToastTone.warning,
      );
      return;
    }

    var esId = _examSubjects.first['id'].toString();
    var tplId = _templates.first['id'].toString();
    final keyACtrl = TextEditingController(text: 'ABCDABCDABCDABCDABCD');
    final keyBCtrl = TextEditingController(text: '');
    final posCtrl = TextEditingController(text: '1.0');
    final negCtrl = TextEditingController(text: '0.25');

    final ok = await showCatalystDialog<bool>(
      context: context,
      maxWidth: 600,
      title: 'Configure OMR Exam & Answer Key',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: esId,
                decoration: const InputDecoration(labelText: 'Exam Paper'),
                items: _examSubjects
                    .map((es) => DropdownMenuItem(
                          value: es['id'].toString(),
                          child: Text(
                            '${es['exams']?['name'] ?? 'Exam'} — ${es['subjects']?['code'] ?? ''} (Sec ${es['sections']?['name'] ?? ''})',
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setD(() => esId = v ?? esId),
              ),
              const SizedBox(height: CatalystSpacing.s12),
              DropdownButtonFormField<String>(
                initialValue: tplId,
                decoration:
                    const InputDecoration(labelText: 'Catalyst Sheet Template'),
                items: _templates
                    .map((t) => DropdownMenuItem(
                          value: t['id'].toString(),
                          child: Text(
                              '${t['name']} (${t['question_count']}Q, ${t['option_count']} opt)'),
                        ))
                    .toList(),
                onChanged: (v) => setD(() => tplId = v ?? tplId),
              ),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(
                controller: keyACtrl,
                label: 'Set A Answer Key (e.g. ABCDABCD... or 1:A,2:C)',
                maxLines: 2,
              ),
              const SizedBox(height: CatalystSpacing.s8),
              CatalystTextField(
                controller: keyBCtrl,
                label: 'Set B Answer Key (Optional)',
              ),
              const SizedBox(height: CatalystSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: CatalystTextField(
                      controller: posCtrl,
                      label: 'Correct Marks (+)',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: CatalystSpacing.s12),
                  Expanded(
                    child: CatalystTextField(
                      controller: negCtrl,
                      label: 'Negative Marking (-)',
                      keyboardType: TextInputType.number,
                    ),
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
            onPressed: () => Navigator.pop(context, false)),
        CatalystButton(
            label: 'Save OMR Config',
            onPressed: () => Navigator.pop(context, true)),
      ],
    );

    if (ok == true) {
      try {
        final keys = <String, dynamic>{'A': _parseKey(keyACtrl.text)};
        if (keyBCtrl.text.trim().isNotEmpty) {
          keys['B'] = _parseKey(keyBCtrl.text);
        }

        await ref.read(examRepositoryProvider).createOmrExam(
              collegeId: collegeId,
              examSubjectId: esId,
              templateId: tplId,
              answerKeys: keys,
              markingScheme: {
                'correct': double.tryParse(posCtrl.text) ?? 1.0,
                'wrong': -(double.tryParse(negCtrl.text)?.abs() ?? 0.25),
                'unmarked': 0.0,
                'multi': -(double.tryParse(negCtrl.text)?.abs() ?? 0.25),
              },
            );
        if (mounted) {
          CatalystToast.show(
            context,
            'OMR exam configured. Tap "Open Scanner & Review" to scan sheets.',
            tone: CatalystToastTone.success,
          );
        }
        _load();
      } catch (e) {
        if (mounted) {
          CatalystToast.show(context, 'Failed to save OMR config: $e',
              tone: CatalystToastTone.danger);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('OMR Exam Setup & Scanning',
                    style: Theme.of(context).textTheme.headlineSmall),
                Text(
                  'Configure answer key -> Print Sheet PDF -> Open Scanner & Review (Camera or Batch Image Upload) -> Push Marks.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            Wrap(
              spacing: CatalystSpacing.s8,
              runSpacing: CatalystSpacing.s8,
              children: [
                CatalystButton(
                  label: 'Instant Result via OMR Scan',
                  icon: Iconsax.flash_1_copy,
                  onPressed: () => context.go('/faculty/omr/instant'),
                ),
                CatalystButton(
                  label: 'New OMR Exam',
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.plus,
                  onPressed: () => _createOmrExam(collegeId),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading OMR configurations...')
        else if (_omrExams.isEmpty)
          CatalystEmptyState(
            icon: LucideIcons.scanLine,
            title: 'No OMR exams configured',
            message:
                'Use Instant Result via OMR Scan to enter exam details, tap MCQ answers, and scan sheets immediately — or configure an existing exam.',
            actionLabel: 'Instant Result via OMR Scan',
            onAction: () => context.go('/faculty/omr/instant'),
          )
        else
          ..._omrExams.map((omr) {
            final es = omr['exam_subjects'] as Map<String, dynamic>?;
            final tpl = omr['omr_templates'] as Map<String, dynamic>?;
            final qCount = (tpl?['question_count'] as num?)?.toInt() ?? 50;
            final optCount = (tpl?['option_count'] as num?)?.toInt() ?? 4;
            final pinDigits = (tpl?['pin_digits'] as num?)?.toInt() ?? 10;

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
                          '${es?['exams']?['name'] ?? 'Exam'} — ${es?['subjects']?['code'] ?? ''} ${es?['subjects']?['name'] ?? ''}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'Template: ${tpl?['name'] ?? ''} ($qCount Q, $optCount opts, $pinDigits PIN digits)  |  Sec ${es?['sections']?['name'] ?? ''}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      children: [
                        CatalystButton(
                          label: 'Edit Key / Recompute',
                          variant: CatalystButtonVariant.ghost,
                          size: CatalystButtonSize.compact,
                          onPressed: () => _editKeysModal(omr),
                        ),
                        CatalystButton(
                          label: 'Print Sheet PDF',
                          variant: CatalystButtonVariant.secondary,
                          size: CatalystButtonSize.compact,
                          icon: LucideIcons.printer,
                          onPressed: () async {
                            final bytes =
                                await CatalystPdfService.buildOmrSheetPdf(
                              collegeName: collegeName,
                              examTitle:
                                  es?['exams']?['name']?.toString() ?? 'OMR Exam',
                              subjectName:
                                  '${es?['subjects']?['code'] ?? ''} ${es?['subjects']?['name'] ?? ''}',
                              questionCount: qCount,
                              optionCount: optCount,
                              pinDigits: pinDigits,
                            );
                            await CatalystPdfService.shareOrPrintPdf(
                              bytes: bytes,
                              filename: 'Catalyst_OMR_${qCount}Q.pdf',
                            );
                          },
                        ),
                        CatalystButton(
                          label: 'Open Scanner & Review',
                          size: CatalystButtonSize.compact,
                          icon: LucideIcons.scanLine,
                          onPressed: () => showDialog<void>(
                            context: context,
                            useRootNavigator: false,
                            builder: (_) => OmrScannerDialog(
                              omrExam: omr,
                              collegeId: collegeId,
                            ),
                          ),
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
