import 'dart:math' as math;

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
                    'Your institution plan currently has omr_enabled set to OFF. Ask your Super Admin to switch OMR Scanning ON under Super Admin -> Schools -> Manage Flags.',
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
      final list = await ref
          .read(examRepositoryProvider)
          .fetchSchoolExamSubjects(schoolId);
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
    final schoolId = ref.read(schoolIdProvider);
    final uid = ref.read(bootControllerProvider).value?.userId;
    if (schoolId == null || uid == null || _selectedEs == null) return;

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
        schoolId: schoolId,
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
    final c = context.clean;
    final isLocked =
        _currentStatus == 'validated' || _currentStatus == 'published';

    return RefreshIndicator(
      onRefresh: _loadSubjects,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            title: 'Marks Entry & Submission Grid',
            subtitle:
                'Select a scheduled exam paper, enter scores or mark absentees, and submit for validation',
            trailing: (_selectedEs != null && !isLocked && _rows.isNotEmpty)
                ? Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      CleanButton(
                        label: 'Save Draft',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        isLoading: _saving,
                        onPressed: () => _saveDraft(andSubmit: false),
                      ),
                      CleanButton(
                        label: 'Submit for Validation',
                        variant: CleanButtonVariant.success,
                        icon: LucideIcons.send,
                        size: CleanButtonSize.compact,
                        isLoading: _saving,
                        onPressed: () async {
                          var confirmed = false;
                          final ok = await showCleanStatefulSidePanel<bool>(
                            context: context,
                            title: 'Submit Marks for Validation',
                            subtitle:
                                '${_selectedEs?['exams']?['name'] ?? 'Exam'} — ${_selectedEs?['subjects']?['code'] ?? ''} ${_selectedEs?['subjects']?['name'] ?? ''}',
                            builder: (ctx, setPanel) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CleanCard(
                                  accentBorderColor: c.warning,
                                  padding: const EdgeInsets.all(14),
                                  child: Text(
                                    'Once submitted, marks move to School Admin / Exam Cell validation and cannot be freely modified without approval.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Roster Summary',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${_rows.length} student(s) • ${_rows.where((r) => r.isAbsent).length} marked absent • Max Marks: ${_selectedEs?['max_marks'] ?? 100}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  decoration: BoxDecoration(
                                    color: c.surfaceMuted,
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMd),
                                    border: Border.all(color: c.borderLight),
                                  ),
                                  child: CheckboxListTile(
                                    value: confirmed,
                                    onChanged: (v) => setPanel(
                                        () => confirmed = v ?? false),
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    dense: true,
                                    title: Text(
                                      'I verify that all entered marks and absentees are accurate and ready for validation.',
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
                                  variant: CleanButtonVariant.success,
                                  icon: LucideIcons.send,
                                  onPressed: confirmed
                                      ? () => Navigator.pop(ctx, true)
                                      : null,
                                ),
                              ],
                            ),
                          );
                          if (ok == true) {
                            await _saveDraft(andSubmit: true);
                          }
                        },
                      ),
                    ],
                  )
                : null,
            child: (_examSubjects.isEmpty && _loading)
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 140),
                  )
                : _examSubjects.isEmpty
                    ? const CatalystEmptyState(
                        icon: LucideIcons.clipboardList,
                        title: 'No exam subjects scheduled',
                        message:
                            'Ask School Admin to schedule exam papers under Exams & Validation.',
                      )
                    : Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: 260,
                              maxWidth: 520,
                            ),
                            child: CleanDropdown<String>(
                              label: 'Select Exam Paper / Section',
                              expandTrigger: true,
                              value: _selectedEs?['id']?.toString() ??
                                  _examSubjects.first['id'].toString(),
                              options: _examSubjects
                                  .map((es) => CleanDropdownOption<String>(
                                        value: es['id'].toString(),
                                        label:
                                            '${es['exams']?['name'] ?? 'Exam'} — ${es['subjects']?['code'] ?? ''} ${es['subjects']?['name'] ?? ''} (Sec ${es['sections']?['name'] ?? ''})',
                                      ))
                                  .toList(),
                              onChanged: (v) {
                                final found = _examSubjects
                                    .where((e) => e['id'].toString() == v)
                                    .firstOrNull;
                                if (found != null) _selectExamSubject(found);
                              },
                            ),
                          ),
                          if (_selectedEs != null)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                CleanStatusBadge(
                                  label:
                                      'Status: ${_currentStatus.toUpperCase()}',
                                  tone: isLocked
                                      ? CleanStatusTone.success
                                      : _currentStatus == 'submitted'
                                          ? CleanStatusTone.blue
                                          : CleanStatusTone.neutral,
                                ),
                                CleanStatusBadge(
                                  label:
                                      'Max Marks: ${_selectedEs!['max_marks']}',
                                  tone: CleanStatusTone.neutral,
                                ),
                              ],
                            ),
                        ],
                      ),
          ),
          if (_examSubjects.isNotEmpty && _selectedEs != null) ...[
            if (_returnComment != null && _returnComment!.isNotEmpty) ...[
              const SizedBox(height: 12),
              CleanCard(
                accentBorderColor: c.warning,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(LucideIcons.triangleAlert, size: 16, color: c.warning),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Returned by Validator: $_returnComment',
                        style: TextStyle(fontSize: 13, color: c.warning),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (_error != null)
              CatalystErrorState(message: _error!, onRetry: _loadSubjects)
            else if (_loading)
              CleanCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (var i = 0; i < 6; i++) ...[
                      const ShadSkeleton(height: 44),
                      if (i < 5) const SizedBox(height: 10),
                    ],
                  ],
                ),
              )
            else if (_rows.isEmpty)
              CleanCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                title: 'Section Marks Roster',
                subtitle: 'Student list for entered assessment marks',
                child: CatalystEmptyState(
                  icon: LucideIcons.users,
                  title: 'No students enrolled in this section yet',
                  message:
                      'Add or enroll students into Sec ${_selectedEs?['sections']?['name'] ?? ''} under People -> Students Directory, then tap Reload.',
                  actionLabel: 'Reload Roster',
                  onAction: () => _selectExamSubject(_selectedEs!),
                ),
              )
            else
              _MarksRosterCard(
                rows: _rows,
                isLocked: isLocked,
                maxMarks:
                    (_selectedEs?['max_marks'] as num?)?.toDouble() ?? 100,
                onToggleAbsent: (row) {
                  setState(() => row.isAbsent = !row.isAbsent);
                },
              ),
          ],
        ],
      ),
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
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(examRepositoryProvider);
      final omrs = await repo.fetchOmrExams(schoolId);
      final tpls = await repo.fetchOmrTemplates(schoolId);
      final es = await repo.fetchSchoolExamSubjects(schoolId);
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
    final c = context.clean;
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
    var confirmed = false;

    final ok = await showCleanStatefulSidePanel<bool>(
      context: context,
      width: 520,
      title: 'Edit OMR Key & Recompute Scores',
      subtitle: 'Updates the answer key and recalculates all existing scans',
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: keyACtrl,
            label: 'Set A Answer Key',
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: keyBCtrl,
            label: 'Set B Answer Key (optional)',
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          CleanResponsiveRow(
            breakpoint: 440,
            children: [
              CatalystTextField(
                controller: posCtrl,
                label: 'Correct (+)',
                keyboardType: TextInputType.number,
              ),
              CatalystTextField(
                controller: negCtrl,
                label: 'Negative (-)',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: c.borderLight),
            ),
            child: CheckboxListTile(
              value: confirmed,
              onChanged: (v) => setPanel(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              title: Text(
                'Confirm overwriting answer keys and recomputing existing OMR scan scores.',
                style: TextStyle(fontSize: 12.5, color: c.textPrimary),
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
            label: 'Update Key & Recompute',
            onPressed: confirmed ? () => Navigator.pop(ctx, true) : null,
          ),
        ],
      ),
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

  Future<void> _createOmrExam(String schoolId) async {
    if (_templates.isEmpty || _examSubjects.isEmpty) {
      CatalystToast.show(
        context,
        'Ensure at least one OMR Template and Scheduled Exam Subject exist.',
        tone: CatalystToastTone.warning,
      );
      return;
    }

    final c = context.clean;
    var esId = _examSubjects.first['id'].toString();
    var tplId = _templates.first['id'].toString();
    final keyACtrl = TextEditingController(text: 'ABCDABCDABCDABCDABCD');
    final keyBCtrl = TextEditingController(text: '');
    final posCtrl = TextEditingController(text: '1.0');
    final negCtrl = TextEditingController(text: '0.25');
    var confirmed = false;

    final ok = await showCleanStatefulSidePanel<bool>(
      context: context,
      width: 520,
      title: 'Configure OMR Exam & Answer Key',
      subtitle: 'Link a scheduled exam paper with a Catalyst OMR template',
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Exam Paper',
            expandTrigger: true,
            value: esId,
            options: _examSubjects
                .map((es) => CleanDropdownOption<String>(
                      value: es['id'].toString(),
                      label:
                          '${es['exams']?['name'] ?? 'Exam'} — ${es['subjects']?['code'] ?? ''} (Sec ${es['sections']?['name'] ?? ''})',
                    ))
                .toList(),
            onChanged: (v) => setPanel(() => esId = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Catalyst Sheet Template',
            expandTrigger: true,
            value: tplId,
            options: _templates
                .map((t) => CleanDropdownOption<String>(
                      value: t['id'].toString(),
                      label:
                          '${t['name']} (${t['question_count']}Q, ${t['option_count']} opt)',
                    ))
                .toList(),
            onChanged: (v) => setPanel(() => tplId = v),
          ),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: keyACtrl,
            label: 'Set A Answer Key (e.g. ABCDABCD... or 1:A,2:C)',
            maxLines: 3,
          ),
          const SizedBox(height: 10),
          CatalystTextField(
            controller: keyBCtrl,
            label: 'Set B Answer Key (Optional)',
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          CleanResponsiveRow(
            breakpoint: 440,
            children: [
              CatalystTextField(
                controller: posCtrl,
                label: 'Correct Marks (+)',
                keyboardType: TextInputType.number,
              ),
              CatalystTextField(
                controller: negCtrl,
                label: 'Negative Marking (-)',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: c.borderLight),
            ),
            child: CheckboxListTile(
              value: confirmed,
              onChanged: (v) => setPanel(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              title: Text(
                'Confirm saving OMR exam template and answer keys.',
                style: TextStyle(fontSize: 12.5, color: c.textPrimary),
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
            label: 'Save OMR Config',
            onPressed: confirmed ? () => Navigator.pop(ctx, true) : null,
          ),
        ],
      ),
    );

    if (ok == true) {
      try {
        final keys = <String, dynamic>{'A': _parseKey(keyACtrl.text)};
        if (keyBCtrl.text.trim().isNotEmpty) {
          keys['B'] = _parseKey(keyBCtrl.text);
        }

        await ref.read(examRepositoryProvider).createOmrExam(
              schoolId: schoolId,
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

  void _openOmrScannerDrawer(Map<String, dynamic> omr, String schoolId) {
    final c = context.clean;
    showGeneralDialog<void>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: true,
      barrierLabel: 'OMR Scanner Review',
      barrierColor: Colors.black.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogCtx, _, _) {
        final screenW = MediaQuery.of(dialogCtx).size.width;
        final panelW = math.min(920.0, screenW * 0.96);
        return Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            width: panelW,
            height: double.infinity,
            child: Material(
              color: c.surfaceWhite,
              elevation: 0,
              shape: Border(left: BorderSide(color: c.borderLight)),
              child: SafeArea(
                child: OmrScannerDialog(
                  omrExam: omr,
                  schoolId: schoolId,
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

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final collegeName =
        ref.watch(schoolProfileProvider).value?['name']?.toString() ??
            'Catalyst College';
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            title: 'OMR Exam Setup & Scanning',
            subtitle:
                'Configure answer key -> Print Sheet PDF -> Open Scanner & Review -> Push Marks',
            trailing: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CleanButton(
                  label: 'Instant Result via OMR Scan',
                  variant: CleanButtonVariant.secondary,
                  icon: Iconsax.flash_1_copy,
                  size: CleanButtonSize.compact,
                  onPressed: () {
                    final prefix = GoRouterState.of(context)
                            .uri
                            .path
                            .startsWith('/super-admin')
                        ? '/super-admin/school'
                        : '/faculty';
                    context.go('$prefix/omr/instant');
                  },
                ),
                CleanButton(
                  label: 'New OMR Exam',
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.plus,
                  onPressed: () => _createOmrExam(schoolId),
                ),
              ],
            ),
            child: _loading
                ? Column(
                    children: [
                      for (var i = 0; i < 4; i++) ...[
                        const ShadSkeleton(height: 68),
                        if (i < 3) const SizedBox(height: 10),
                      ],
                    ],
                  )
                : _omrExams.isEmpty
                    ? CatalystEmptyState(
                        icon: LucideIcons.scanLine,
                        title: 'No OMR exams configured',
                        message:
                            'Use Instant Result via OMR Scan to enter exam details, tap MCQ answers, and scan sheets immediately — or configure an existing exam.',
                        actionLabel: 'Instant Result via OMR Scan',
                        onAction: () {
                          final prefix = GoRouterState.of(context)
                                  .uri
                                  .path
                                  .startsWith('/super-admin')
                              ? '/super-admin/school'
                              : '/faculty';
                          context.go('$prefix/omr/instant');
                        },
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var idx = 0; idx < _omrExams.length; idx++) ...[
                            Builder(
                              builder: (_) {
                                final omr = _omrExams[idx];
                                final es = omr['exam_subjects']
                                    as Map<String, dynamic>?;
                                final tpl = omr['omr_templates']
                                    as Map<String, dynamic>?;
                                final qCount =
                                    (tpl?['question_count'] as num?)?.toInt() ??
                                        50;
                                final optCount =
                                    (tpl?['option_count'] as num?)?.toInt() ??
                                        4;
                                final pinDigits =
                                    (tpl?['pin_digits'] as num?)?.toInt() ?? 10;

                                return Container(
                                  margin: EdgeInsets.only(
                                      bottom:
                                          idx < _omrExams.length - 1 ? 10 : 0),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: c.canvasBackground,
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMd),
                                    border: Border.all(color: c.borderLight),
                                  ),
                                  child: Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${es?['exams']?['name'] ?? 'Exam'} — ${es?['subjects']?['code'] ?? ''} ${es?['subjects']?['name'] ?? ''}',
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w600,
                                              color: c.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            children: [
                                              CleanStatusBadge(
                                                label: tpl?['name']
                                                        ?.toString() ??
                                                    'OMR Sheet',
                                                tone: CleanStatusTone.blue,
                                              ),
                                              CleanStatusBadge(
                                                label:
                                                    '$qCount Q • $optCount opts • $pinDigits PIN',
                                                tone: CleanStatusTone.neutral,
                                              ),
                                              CleanStatusBadge(
                                                label:
                                                    'Sec ${es?['sections']?['name'] ?? '-'}',
                                                tone: CleanStatusTone.neutral,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          CleanButton(
                                            label: 'Edit Key / Recompute',
                                            variant: CleanButtonVariant.ghost,
                                            size: CleanButtonSize.compact,
                                            onPressed: () =>
                                                _editKeysModal(omr),
                                          ),
                                          CleanButton(
                                            label: 'Print Sheet PDF',
                                            variant: CleanButtonVariant.outline,
                                            size: CleanButtonSize.compact,
                                            icon: LucideIcons.printer,
                                            onPressed: () async {
                                              final bytes =
                                                  await CatalystPdfService
                                                      .buildOmrSheetPdf(
                                                collegeName: collegeName,
                                                examTitle: es?['exams']?['name']
                                                        ?.toString() ??
                                                    'OMR Exam',
                                                subjectName:
                                                    '${es?['subjects']?['code'] ?? ''} ${es?['subjects']?['name'] ?? ''}',
                                                questionCount: qCount,
                                                optionCount: optCount,
                                                pinDigits: pinDigits,
                                              );
                                              await CatalystPdfService
                                                  .shareOrPrintPdf(
                                                bytes: bytes,
                                                filename:
                                                    'Catalyst_OMR_${qCount}Q.pdf',
                                              );
                                            },
                                          ),
                                          CleanButton(
                                            label: 'Open Scanner & Review',
                                            size: CleanButtonSize.compact,
                                            icon: LucideIcons.scanLine,
                                            onPressed: () =>
                                                _openOmrScannerDrawer(
                                                    omr, schoolId),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _MarksRosterCard extends StatefulWidget {
  const _MarksRosterCard({
    required this.rows,
    required this.isLocked,
    required this.maxMarks,
    required this.onToggleAbsent,
  });

  final List<_MarkRowState> rows;
  final bool isLocked;
  final double maxMarks;
  final ValueChanged<_MarkRowState> onToggleAbsent;

  @override
  State<_MarksRosterCard> createState() => _MarksRosterCardState();
}

class _MarksRosterCardState extends State<_MarksRosterCard> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = widget.rows
        .where((r) =>
            q.isEmpty ||
            r.fullName.toLowerCase().contains(q) ||
            r.pinNumber.toLowerCase().contains(q))
        .toList();

    return CleanCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
                  child: CleanSearchInput(
                    controller: _searchCtrl,
                    hint: 'Filter student by PIN or name...',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Text(
                  '${filtered.length} of ${widget.rows.length} student(s) • Max ${widget.maxMarks.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 12.5, color: c.textMuted),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.borderSubtle),
          CatalystDataTable<_MarkRowState>(
            embedded: true,
            pageSize: 20,
            items: filtered,
            emptyTitle: 'No matching students',
            emptyMessage: 'Adjust your search query to view enrolled students.',
            columns: [
              CatalystColumn(
                label: 'PIN',
                sortValue: (r) => r.pinNumber,
                cellBuilder: (_, r) => Text(
                  r.pinNumber,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              CatalystColumn(
                label: 'STUDENT',
                sortValue: (r) => r.fullName,
                cellBuilder: (_, r) => Text(
                  r.fullName,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
              ),
              CatalystColumn(
                label: 'MARKS OBTAINED',
                width: 150,
                cellBuilder: (_, r) => SizedBox(
                  width: 126,
                  child: CatalystTextField(
                    controller: r.controller,
                    label: '',
                    hint: '0 - ${widget.maxMarks.toStringAsFixed(0)}',
                    minHeight: 34,
                    enabled: !widget.isLocked && !r.isAbsent,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ),
              CatalystColumn(
                label: 'STATUS',
                width: 130,
                cellBuilder: (_, r) => InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  onTap: widget.isLocked
                      ? null
                      : () => widget.onToggleAbsent(r),
                  child: CleanStatusBadge(
                    label: r.isAbsent ? 'ABSENT (AB)' : 'PRESENT',
                    tone: r.isAbsent
                        ? CleanStatusTone.danger
                        : CleanStatusTone.success,
                  ),
                ),
              ),
            ],
            mobileCardBuilder: (_, r) => Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.fullName,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'PIN: ${r.pinNumber}',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 92,
                  child: CatalystTextField(
                    controller: r.controller,
                    label: 'Marks',
                    minHeight: 36,
                    enabled: !widget.isLocked && !r.isAbsent,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  onTap: widget.isLocked
                      ? null
                      : () => widget.onToggleAbsent(r),
                  child: CleanStatusBadge(
                    label: r.isAbsent ? 'AB' : 'P',
                    tone: r.isAbsent
                        ? CleanStatusTone.danger
                        : CleanStatusTone.success,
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
