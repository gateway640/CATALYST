import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/services/pdf_generator_service.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/exam_repository.dart';

/// 3-Step Instant OMR Result Workflow for Faculty:
/// Step 1: Exam Name, Subject, Section, Date & Timings
/// Step 2: Question Count + Visual 4-Option MCQ Answer Key Grid + Print Sheet
/// Step 3: Live Camera / Batch Image Scan -> Green/Red/Amber Instant Results
class InstantOmrScanScreen extends ConsumerStatefulWidget {
  const InstantOmrScanScreen({super.key});

  @override
  ConsumerState<InstantOmrScanScreen> createState() =>
      _InstantOmrScanScreenState();
}

class _InstantOmrScanScreenState extends ConsumerState<InstantOmrScanScreen> {
  int _step = 0; // 0 = Details, 1 = Answer Key, 2 = Scan & Instant Results

  // Step 1 fields
  final _examNameCtrl = TextEditingController();
  String? _selectedSubjectId;
  String? _selectedSectionId;
  DateTime _examDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 30);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 30);

  // Step 2 fields
  int _questionCount = 20;
  int _optionCount = 4;
  final _customCountCtrl = TextEditingController(text: '20');
  final _marksPerQCtrl = TextEditingController(text: '1');
  final _negMarksCtrl = TextEditingController(text: '0');
  final _quickKeyCtrl = TextEditingController();
  final Map<int, String> _answers = {};

  // Persisted Exam + OMR config + Scan results
  bool _creating = false;
  bool _scanning = false;
  bool _pushingMarks = false;
  List<Map<String, dynamic>> _templates = [];
  Map<String, dynamic>? _activeOmrExam;
  List<Map<String, dynamic>> _scans = [];
  String? _scanError;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    for (var i = 1; i <= _questionCount; i++) {
      _answers[i] = 'A';
    }
    _loadTemplates();
  }

  @override
  void dispose() {
    _examNameCtrl.dispose();
    _customCountCtrl.dispose();
    _marksPerQCtrl.dispose();
    _negMarksCtrl.dispose();
    _quickKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    try {
      final tpls =
          await ref.read(examRepositoryProvider).fetchOmrTemplates(schoolId);
      if (mounted) setState(() => _templates = tpls);
    } catch (_) {}
  }

  void _setQuestionCount(int count) {
    final clamped = count.clamp(1, 100);
    setState(() {
      _questionCount = clamped;
      _customCountCtrl.text = '$clamped';
      for (var i = 1; i <= clamped; i++) {
        _answers.putIfAbsent(i, () => 'A');
      }
      _answers.removeWhere((k, _) => k > clamped);
    });
  }

  void _applyQuickKeyString(String raw) {
    final allowed = _optionCount == 5 ? r'[^A-E]' : r'[^A-D]';
    final clean = raw.toUpperCase().replaceAll(RegExp(allowed), '');
    if (clean.isEmpty) return;
    setState(() {
      for (var i = 0; i < _questionCount && i < clean.length; i++) {
        _answers[i + 1] = clean[i];
      }
    });
    CatalystToast.show(
      context,
      'Filled ${clean.length.clamp(0, _questionCount)} answer(s) from pattern.',
      tone: CatalystToastTone.success,
    );
  }

  Map<String, dynamic>? _matchingTemplate() {
    if (_templates.isEmpty) return null;
    final sorted = [..._templates]..sort((a, b) =>
        ((a['question_count'] as num?)?.toInt() ?? 50)
            .compareTo((b['question_count'] as num?)?.toInt() ?? 50));
    for (final t in sorted) {
      final qc = (t['question_count'] as num?)?.toInt() ?? 50;
      if (qc >= _questionCount) return t;
    }
    return sorted.last;
  }

  String _formatTod(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _createAndProceedToScan() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;

    final years = ref.read(academicYearsProvider).value ?? [];
    final terms = ref.read(termsProvider).value ?? [];
    final subjects = ref.read(subjectsProvider).value ?? [];
    final sections = ref.read(sectionsProvider).value ?? [];

    final subId =
        _selectedSubjectId ?? (subjects.isNotEmpty ? subjects.first.id : null);
    final secId =
        _selectedSectionId ?? (sections.isNotEmpty ? sections.first.id : null);

    if (years.isEmpty || terms.isEmpty || subId == null || secId == null) {
      CatalystToast.show(
        context,
        'Ensure Academic Year, Term, Subject, and Section exist in Academics first.',
        tone: CatalystToastTone.warning,
      );
      return;
    }

    final tpl = _matchingTemplate();
    if (tpl == null) {
      CatalystToast.show(
        context,
        'No OMR sheet templates found in the database.',
        tone: CatalystToastTone.warning,
      );
      return;
    }

    final posMarks = double.tryParse(_marksPerQCtrl.text.trim()) ?? 1.0;
    final negMarks = double.tryParse(_negMarksCtrl.text.trim())?.abs() ?? 0.0;
    final totalMaxMarks = (_questionCount * posMarks).clamp(1.0, 999.0);
    final passMarks = (totalMaxMarks * 0.35).roundToDouble();
    final timingStr = '${_formatTod(_startTime)}-${_formatTod(_endTime)}';

    setState(() => _creating = true);
    try {
      final repo = ref.read(examRepositoryProvider);
      final exam = await repo.createExam(
        schoolId: schoolId,
        academicYearId: years.firstWhere((y) => y.isCurrent, orElse: () => years.first).id,
        termId: terms.firstWhere((t) => t.isCurrent, orElse: () => terms.first).id,
        name: '${_examNameCtrl.text.trim()} ($timingStr)',
        startDate: _examDate,
        endDate: _examDate,
        examType: 'omr',
      );
      final es = await repo.createExamSubject(
        examId: exam.id,
        schoolId: schoolId,
        subjectId: subId,
        sectionId: secId,
        examDate: _examDate,
        maxMarks: totalMaxMarks,
        passMarks: passMarks,
      );

      final answerKeyA = {
        for (var i = 1; i <= _questionCount; i++) '$i': _answers[i] ?? 'A',
      };
      final omr = await repo.createOmrExam(
        schoolId: schoolId,
        examSubjectId: es.id,
        templateId: tpl['id'].toString(),
        answerKeys: {'A': answerKeyA},
        markingScheme: {
          'correct': posMarks,
          'wrong': -negMarks,
          'unmarked': 0.0,
          'multi': -negMarks,
          'active_question_count': _questionCount,
          'timing': timingStr,
        },
      );
      final hydrated = await repo.fetchOmrExams(schoolId);
      final fullOmr = hydrated.firstWhere(
        (e) => e['id'].toString() == omr['id'].toString(),
        orElse: () => omr,
      );

      if (mounted) {
        setState(() {
          _activeOmrExam = fullOmr;
          _step = 2;
        });
        CatalystToast.show(
          context,
          'OMR Exam created for $_questionCount Qs! Ready to scan sheets.',
          tone: CatalystToastTone.success,
        );
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(
          context,
          'Failed to initialize OMR exam: $e',
          tone: CatalystToastTone.danger,
        );
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _refreshScans() async {
    final omrId = _activeOmrExam?['id']?.toString();
    if (omrId == null) return;
    try {
      final rows = await ref.read(examRepositoryProvider).fetchOmrScans(omrId);
      if (mounted) setState(() => _scans = rows);
    } catch (_) {}
  }

  Future<void> _scanWithCamera() async {
    final photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 92,
    );
    if (photo == null) return;
    final bytes = await photo.readAsBytes();
    await _uploadScanBytes(bytes, photo.name);
  }

  Future<void> _uploadBatchImages() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    for (final f in files) {
      final bytes = await f.readAsBytes();
      await _uploadScanBytes(bytes, f.name);
    }
  }

  Future<void> _uploadScanBytes(Uint8List bytes, String fileName) async {
    final schoolId = ref.read(schoolIdProvider);
    final omrId = _activeOmrExam?['id']?.toString();
    if (schoolId == null || omrId == null) return;

    setState(() {
      _scanning = true;
      _scanError = null;
    });
    try {
      await ref.read(examRepositoryProvider).uploadAndProcessOmrScan(
            schoolId: schoolId,
            omrExamId: omrId,
            imageBytes: bytes,
            fileName: fileName,
          );
      await _refreshScans();
    } catch (e) {
      if (mounted) {
        setState(() => _scanError = '$e');
        CatalystToast.show(context, 'Scan error: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _pushMatchedMarks() async {
    final omrId = _activeOmrExam?['id']?.toString();
    if (omrId == null) return;
    setState(() => _pushingMarks = true);
    try {
      final pushed = await ref
          .read(examRepositoryProvider)
          .acceptOmrScans(omrExamId: omrId);
      if (mounted) {
        CatalystToast.show(
          context,
          'Saved $pushed student score(s) to Marks Entry (draft)!',
          tone: CatalystToastTone.success,
        );
      }
      await _refreshScans();
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Save failed: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _pushingMarks = false);
    }
  }

  Future<void> _assignPinManually(Map<String, dynamic> scan) async {
    final students = ref.read(studentsListProvider).value ?? [];
    if (students.isEmpty) {
      CatalystToast.show(context, 'No students in school directory.',
          tone: CatalystToastTone.warning);
      return;
    }
    final c = context.clean;
    final searchCtrl = TextEditingController(
      text: scan['detected_pin']?.toString().replaceAll('?', '') ?? '',
    );
    String? chosenId;
    var confirmed = false;

    final ok = await showCleanStatefulSidePanel<bool>(
      context: context,
      width: 500,
      title: 'Assign Sheet to Student PIN',
      subtitle: 'Detected PIN: ${scan['detected_pin'] ?? 'UNREADABLE'}',
      builder: (ctx, setPanel) {
        final q = searchCtrl.text.trim().toLowerCase();
        final matches = students
            .where((s) =>
                q.isEmpty ||
                s.pinNumber.toLowerCase().contains(q) ||
                (s.profiles?['full_name']?.toString() ?? '')
                    .toLowerCase()
                    .contains(q))
            .take(15)
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleanSearchInput(
              controller: searchCtrl,
              hint: 'Search PIN or student name...',
              onChanged: (_) => setPanel(() {}),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 250,
              child: RadioGroup<String>(
                groupValue: chosenId,
                onChanged: (v) => setPanel(() => chosenId = v),
                child: ListView(
                  children: [
                    for (final s in matches)
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: chosenId == s.id
                              ? c.surfaceMuted
                              : c.surfaceWhite,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          border: Border.all(
                            color: chosenId == s.id ? c.primary : c.borderLight,
                          ),
                        ),
                        child: RadioListTile<String>(
                          dense: true,
                          value: s.id,
                          title: Text(
                            '${s.pinNumber} — ${s.profiles?['full_name'] ?? 'Student'}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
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
                  'Confirm assigning this scan and its calculated marks to the selected student.',
                  style: TextStyle(fontSize: 12.5, color: c.textPrimary),
                ),
              ),
            ),
          ],
        );
      },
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
            label: 'Confirm & Assign',
            onPressed: (chosenId != null && confirmed)
                ? () => Navigator.pop(ctx, true)
                : null,
          ),
        ],
      ),
    );

    if (ok == true && chosenId != null) {
      try {
        await ref.read(examRepositoryProvider).reassignOmrScan(
              scanId: scan['id'].toString(),
              studentId: chosenId!,
            );
        if (mounted) {
          CatalystToast.show(
            context,
            'Student PIN assigned — calculated marks preserved!',
            tone: CatalystToastTone.success,
          );
        }
        _refreshScans();
      } catch (e) {
        if (mounted) {
          CatalystToast.show(
            context,
            'Failed to assign PIN: $e',
            tone: CatalystToastTone.danger,
          );
        }
      }
    }
  }

  Future<void> _printSheetPdf() async {
    final collegeName =
        ref.read(schoolProfileProvider).value?['name']?.toString() ??
            'Catalyst College';
    final subjects = ref.read(subjectsProvider).value ?? [];
    final subId =
        _selectedSubjectId ?? (subjects.isNotEmpty ? subjects.first.id : null);
    final subName = subjects
            .where((s) => s.id == subId)
            .map((s) => '${s.code} ${s.name}')
            .firstOrNull ??
        'Assessment';
    final tpl = _matchingTemplate();
    final sheetQ = (tpl?['question_count'] as num?)?.toInt() ??
        (_questionCount <= 20 ? 20 : (_questionCount <= 50 ? 50 : 100));

    final bytes = await CatalystPdfService.buildOmrSheetPdf(
      collegeName: collegeName,
      examTitle: _examNameCtrl.text.trim().isEmpty
          ? 'Instant OMR Exam'
          : _examNameCtrl.text.trim(),
      subjectName: subName,
      questionCount: sheetQ,
      optionCount: _optionCount,
      pinDigits: (tpl?['pin_digits'] as num?)?.toInt() ?? 10,
    );
    await CatalystPdfService.shareOrPrintPdf(
      bytes: bytes,
      filename: 'Catalyst_OMR_${_questionCount}Q.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    final subjects = ref.watch(subjectsProvider).value ?? [];
    final sections = ref.watch(sectionsProvider).value ?? [];
    final classMap = {
      for (final cl in (ref.watch(classesProvider).value ?? [])) cl.id: cl.name
    };
    final effectiveSubId =
        _selectedSubjectId ?? (subjects.isNotEmpty ? subjects.first.id : null);
    final effectiveSecId =
        _selectedSectionId ?? (sections.isNotEmpty ? sections.first.id : null);

    final c = context.clean;

    return RefreshIndicator(
      onRefresh: _step == 2 ? _refreshScans : _loadTemplates,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CleanStatusBadge(
                      label: '1. Exam Details & Timings',
                      tone: _step == 0
                          ? CleanStatusTone.blue
                          : CleanStatusTone.success,
                    ),
                    CleanStatusBadge(
                      label: '2. Questions & Answer Keys',
                      tone: _step == 1
                          ? CleanStatusTone.blue
                          : _step > 1
                              ? CleanStatusTone.success
                              : CleanStatusTone.neutral,
                    ),
                    CleanStatusBadge(
                      label: '3. Scan & Instant Results',
                      tone: _step == 2
                          ? CleanStatusTone.blue
                          : CleanStatusTone.neutral,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'All OMR Exams',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                icon: Iconsax.scan_barcode_copy,
                onPressed: () {
                  final prefix = GoRouterState.of(context)
                          .uri
                          .path
                          .startsWith('/super-admin')
                      ? '/super-admin/school'
                      : '/faculty';
                  context.go('$prefix/omr');
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!(boot?.omrEnabled ?? true)) ...[
            CleanCard(
              accentBorderColor: c.warning,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Iconsax.info_circle_copy, size: 18, color: c.warning),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Note: Your institution currently has omr_enabled = OFF in school flags. You can set up exam & answer keys here, and ask Super Admin to enable OMR Processing to scan sheets.',
                      style: TextStyle(fontSize: 13, color: c.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (_step == 0)
            CleanCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Step 1: Exam Name, Date & Timings',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose subject, section, exam schedule date, and timings.',
                    style: TextStyle(fontSize: 12.5, color: c.textMuted),
                  ),
                  const SizedBox(height: 16),
                  CatalystTextField(
                    controller: _examNameCtrl,
                    label: 'Exam Name *',
                    hint: 'e.g., Unit Test 2 / Mid-Term Quiz',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      if (subjects.isNotEmpty)
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 260,
                            maxWidth: 340,
                          ),
                          child: CleanDropdown<String>(
                            label: 'Subject *',
                            expandTrigger: true,
                            value: effectiveSubId ?? subjects.first.id,
                            options: [
                              for (final s in subjects)
                                CleanDropdownOption<String>(
                                  value: s.id,
                                  label: '${s.code} - ${s.name}',
                                ),
                            ],
                            onChanged: (v) =>
                                setState(() => _selectedSubjectId = v),
                          ),
                        ),
                      if (sections.isNotEmpty)
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 260,
                            maxWidth: 340,
                          ),
                          child: CleanDropdown<String>(
                            label: 'Class / Section *',
                            expandTrigger: true,
                            value: effectiveSecId ?? sections.first.id,
                            options: [
                              for (final s in sections)
                                CleanDropdownOption<String>(
                                  value: s.id,
                                  label:
                                      '${classMap[s.classId] ?? ''} - Sec ${s.name}',
                                ),
                            ],
                            onChanged: (v) =>
                                setState(() => _selectedSectionId = v),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      CleanButton(
                        label:
                            'Exam Date: ${_examDate.toIso8601String().split('T').first}',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        icon: Iconsax.calendar_2_copy,
                        onPressed: () async {
                          final picked = await showCleanDateTimePanel(
                            context: context,
                            initialDateTime: _examDate,
                            includeTime: false,
                            allowPastDates: true,
                            title: 'Exam Date',
                            subtitle: 'Select exam date for this OMR session',
                            applyLabel: 'Set Exam Date',
                          );
                          if (picked != null) {
                            setState(() => _examDate = picked);
                          }
                        },
                      ),
                      CleanButton(
                        label: 'Start Time: ${_formatTod(_startTime)}',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        icon: Iconsax.clock_copy,
                        onPressed: () async {
                          final picked = await showCleanDateTimePanel(
                            context: context,
                            initialDateTime: DateTime(
                              _examDate.year,
                              _examDate.month,
                              _examDate.day,
                              _startTime.hour,
                              _startTime.minute,
                            ),
                            includeTime: true,
                            allowPastDates: true,
                            title: 'Exam Start Time',
                            subtitle: 'Select the OMR exam start date & time',
                            applyLabel: 'Set Start Time',
                          );
                          if (picked != null) {
                            setState(() {
                              _examDate = DateTime(
                                  picked.year, picked.month, picked.day);
                              _startTime = TimeOfDay(
                                  hour: picked.hour, minute: picked.minute);
                            });
                          }
                        },
                      ),
                      CleanButton(
                        label: 'End Time: ${_formatTod(_endTime)}',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        icon: Iconsax.clock_copy,
                        onPressed: () async {
                          final picked = await showCleanDateTimePanel(
                            context: context,
                            initialDateTime: DateTime(
                              _examDate.year,
                              _examDate.month,
                              _examDate.day,
                              _endTime.hour,
                              _endTime.minute,
                            ),
                            includeTime: true,
                            allowPastDates: true,
                            title: 'Exam End Time',
                            subtitle: 'Select the OMR exam closing time',
                            applyLabel: 'Set End Time',
                          );
                          if (picked != null) {
                            setState(() {
                              _endTime = TimeOfDay(
                                  hour: picked.hour, minute: picked.minute);
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: CleanButton(
                      label: 'Next: Set Question Count & Answer Key',
                      icon: LucideIcons.arrowRight,
                      onPressed: () {
                        if (_examNameCtrl.text.trim().isEmpty) {
                          CatalystToast.show(context, 'Enter an exam name first.',
                              tone: CatalystToastTone.warning);
                          return;
                        }
                        setState(() => _step = 1);
                      },
                    ),
                  ),
                ],
              ),
            )
          else if (_step == 1)
            CleanCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Step 2: How Many Questions & MCQ Answer Key',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Exam: ${_examNameCtrl.text.trim()} • ${_examDate.toIso8601String().split('T').first} • ${_formatTod(_startTime)}-${_formatTod(_endTime)}',
                            style:
                                TextStyle(fontSize: 12.5, color: c.textMuted),
                          ),
                        ],
                      ),
                      CleanButton(
                        label: 'Back to Details',
                        variant: CleanButtonVariant.ghost,
                        size: CleanButtonSize.compact,
                        onPressed: () => setState(() => _step = 0),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'How many questions are in this exam?',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final preset in const [10, 20, 25, 30, 50, 100])
                        Material(
                          color: _questionCount == preset
                              ? c.primary
                              : c.surfaceWhite,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMd),
                            onTap: () => _setQuestionCount(preset),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                                border: Border.all(
                                  color: _questionCount == preset
                                      ? c.primary
                                      : c.borderLight,
                                ),
                              ),
                              child: Text(
                                '$preset Q',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _questionCount == preset
                                      ? c.primaryForeground
                                      : c.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      SizedBox(
                        width: 140,
                        child: CatalystTextField(
                          controller: _customCountCtrl,
                          label: 'Custom (1-100)',
                          keyboardType: TextInputType.number,
                          onChanged: (v) {
                            final n = int.tryParse(v.trim());
                            if (n != null && n >= 1 && n <= 100) {
                              _setQuestionCount(n);
                            }
                          },
                        ),
                      ),
                      SizedBox(
                        width: 130,
                        child: CatalystTextField(
                          controller: _marksPerQCtrl,
                          label: 'Marks / Q (+)',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      SizedBox(
                        width: 130,
                        child: CatalystTextField(
                          controller: _negMarksCtrl,
                          label: 'Negative (-)',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      SizedBox(
                        width: 185,
                        child: CleanDropdown<int>(
                          label: 'Choices / Question',
                          expandTrigger: true,
                          value: _optionCount,
                          options: const [
                            CleanDropdownOption(
                              value: 4,
                              label: '4 Options (A-D)',
                            ),
                            CleanDropdownOption(
                              value: 5,
                              label: '5 Options (A-E)',
                            ),
                          ],
                          onChanged: (v) => setState(() => _optionCount = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (_, box) {
                      final field = CatalystTextField(
                        controller: _quickKeyCtrl,
                        label:
                            'Optional Quick Fill Pattern (e.g. ABCDABCD...)',
                        hint: 'Paste answer string to fill multiple questions',
                      );
                      final btn = CleanButton(
                        label: 'Apply String',
                        variant: CleanButtonVariant.outline,
                        onPressed: () =>
                            _applyQuickKeyString(_quickKeyCtrl.text),
                      );
                      if (box.maxWidth < 460) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            field,
                            const SizedBox(height: 8),
                            Align(alignment: Alignment.centerRight, child: btn),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: field),
                          const SizedBox(width: 10),
                          Padding(
                            padding: const EdgeInsets.only(top: 18),
                            child: btn,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tap Correct Option for Questions 1 to $_questionCount:',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var q = 1; q <= _questionCount; q++)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: c.canvasBackground,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMd),
                            border: Border.all(color: c.borderLight),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 34,
                                child: Text(
                                  'Q$q',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              for (final opt in (_optionCount == 5
                                  ? const ['A', 'B', 'C', 'D', 'E']
                                  : const ['A', 'B', 'C', 'D']))
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () =>
                                        setState(() => _answers[q] = opt),
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _answers[q] == opt
                                            ? c.primary
                                            : c.surfaceWhite,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: _answers[q] == opt
                                              ? c.primary
                                              : c.borderLight,
                                        ),
                                      ),
                                      child: Text(
                                        opt,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: _answers[q] == opt
                                              ? c.primaryForeground
                                              : c.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      CleanButton(
                        label: 'Download OMR Sheet PDF',
                        variant: CleanButtonVariant.outline,
                        icon: LucideIcons.printer,
                        onPressed: _printSheetPdf,
                      ),
                      CleanButton(
                        label: 'Save Key & Start OMR Scan',
                        icon: Iconsax.scan_barcode_copy,
                        isLoading: _creating,
                        onPressed: _creating
                            ? null
                            : () async {
                                var confirmed = false;
                                final ok = await showCleanStatefulSidePanel<
                                    bool>(
                                  context: context,
                                  title: 'Confirm Instant OMR Setup',
                                  subtitle: _examNameCtrl.text.trim(),
                                  builder: (ctx, setPanel) => Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Questions: $_questionCount • Options: $_optionCount • Marks: +${_marksPerQCtrl.text.trim()} / -${_negMarksCtrl.text.trim()}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: c.textPrimary,
                                        ),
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
                                            'Confirm exam details and ${_answers.length} entered MCQ answers before launching scanner.',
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
                                        label: 'Confirm & Start Scan',
                                        variant: CleanButtonVariant.success,
                                        icon: LucideIcons.scanLine,
                                        onPressed: confirmed
                                            ? () => Navigator.pop(ctx, true)
                                            : null,
                                      ),
                                    ],
                                  ),
                                );
                                if (ok == true) {
                                  await _createAndProceedToScan();
                                }
                              },
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CleanCard(
                  padding: const EdgeInsets.all(18),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_examNameCtrl.text.trim()} — Live OMR Scan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$_questionCount MCQs ($_optionCount options) • ${_examDate.toIso8601String().split('T').first} • ${_formatTod(_startTime)}-${_formatTod(_endTime)}',
                            style:
                                TextStyle(fontSize: 12.5, color: c.textMuted),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          CleanButton(
                            label: 'Print OMR Sheet PDF',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            icon: LucideIcons.printer,
                            onPressed: _printSheetPdf,
                          ),
                          CleanButton(
                            label: 'Camera Scan',
                            size: CleanButtonSize.compact,
                            icon: LucideIcons.camera,
                            isLoading: _scanning,
                            onPressed: _scanning ? null : _scanWithCamera,
                          ),
                          CleanButton(
                            label: 'Upload OMR Images',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            icon: Iconsax.import_2_copy,
                            isLoading: _scanning,
                            onPressed: _scanning ? null : _uploadBatchImages,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_scanError != null) ...[
                  const SizedBox(height: 12),
                  CatalystErrorState(
                    message: _scanError!,
                    onRetry: _refreshScans,
                  ),
                ],
                const SizedBox(height: 16),
                CleanCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Builder(
                        builder: (context) {
                          final markingScheme =
                              (_activeOmrExam?['marking_scheme_json']
                                      as Map<String, dynamic>?) ??
                                  const <String, dynamic>{};
                          final matchedCount = _scans
                              .where((s) =>
                                  s['status'] == 'matched' ||
                                  s['status'] == 'approved')
                              .length;
                          final unmatchedCalcCount = _scans.where((s) {
                            final st =
                                (s['status'] ?? 'not_found').toString();
                            final resMap = s['responses_json'] as Map?;
                            return (st == 'not_found' || st == 'error') &&
                                (resMap?.isNotEmpty ?? false);
                          }).length;
                          final scores = _scans
                              .map((s) =>
                                  (s['score'] as num?)?.toDouble() ?? 0.0)
                              .toList();
                          final avgScore = scores.isEmpty
                              ? 0.0
                              : scores.reduce((a, b) => a + b) / scores.length;
                          final highScore = scores.isEmpty
                              ? 0.0
                              : scores.reduce((a, b) => a > b ? a : b);

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'Instant OMR Results (${_scans.length} scanned)',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      if (_scans.isNotEmpty)
                                        CleanButton(
                                          label: 'Copy CSV',
                                          variant: CleanButtonVariant.ghost,
                                          size: CleanButtonSize.compact,
                                          onPressed: () async {
                                            final buf = StringBuffer(
                                              'pin,student,set,score,max_score,percent,correct,wrong,blank,status,flags\n',
                                            );
                                            for (final s in _scans) {
                                              final st = s['students']
                                                  as Map<String, dynamic>?;
                                              final b = _OmrScoreBreakdown
                                                  .fromScan(
                                                s,
                                                fallbackQuestionCount:
                                                    _questionCount,
                                                markingScheme: markingScheme,
                                              );
                                              buf.writeln(
                                                '"${st?['pin_number'] ?? s['detected_pin'] ?? 'UNREADABLE'}","${st?['profiles']?['full_name'] ?? 'Student Not Found'}","${s['detected_set'] ?? ''}","${b.scoreLabel}","${b.maxScoreLabel}","${b.percentLabel}","${b.correct}","${b.wrong}","${b.blank}","${s['status'] ?? ''}","${(s['flags_json'] as List? ?? []).join(';')}"',
                                              );
                                            }
                                            await Clipboard.setData(
                                              ClipboardData(
                                                  text: buf.toString()),
                                            );
                                            if (context.mounted) {
                                              CatalystToast.show(
                                                context,
                                                'Instant OMR CSV copied!',
                                                tone: CatalystToastTone.success,
                                              );
                                            }
                                          },
                                        ),
                                      CleanButton(
                                        label: 'Save Matched to Exam Marks',
                                        size: CleanButtonSize.compact,
                                        icon: Iconsax.tick_circle_copy,
                                        isLoading: _pushingMarks,
                                        onPressed: (_scans.isEmpty ||
                                                _pushingMarks)
                                            ? null
                                            : () async {
                                                var confirmed = false;
                                                final ok =
                                                    await showCleanStatefulSidePanel<
                                                        bool>(
                                                  context: context,
                                                  title:
                                                      'Push OMR Scores to Marks',
                                                  subtitle:
                                                      '$matchedCount matched student(s)',
                                                  builder: (ctx, setPanel) =>
                                                      Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'All matched student scores will be written into Exam Marks (draft status) ready for validation.',
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          color: c
                                                              .textSecondary,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 14),
                                                      Container(
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              c.surfaceMuted,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      AppTheme
                                                                          .radiusMd),
                                                          border: Border.all(
                                                              color: c
                                                                  .borderLight),
                                                        ),
                                                        child: CheckboxListTile(
                                                          value: confirmed,
                                                          onChanged: (v) =>
                                                              setPanel(() =>
                                                                  confirmed =
                                                                      v ??
                                                                          false),
                                                          controlAffinity:
                                                              ListTileControlAffinity
                                                                  .leading,
                                                          dense: true,
                                                          title: Text(
                                                            'Confirm saving matched OMR results to Exam Marks.',
                                                            style: TextStyle(
                                                              fontSize: 12.5,
                                                              color: c
                                                                  .textPrimary,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  footerBuilder: (ctx, _) =>
                                                      Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      CleanButton(
                                                        label: 'Cancel',
                                                        variant:
                                                            CleanButtonVariant
                                                                .outline,
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                ctx, false),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      CleanButton(
                                                        label:
                                                            'Confirm & Save Marks',
                                                        onPressed: confirmed
                                                            ? () =>
                                                                Navigator.pop(
                                                                    ctx, true)
                                                            : null,
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                if (ok == true) {
                                                  await _pushMatchedMarks();
                                                }
                                              },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (_scans.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    CleanStatusBadge(
                                      label: 'Matched: $matchedCount',
                                      tone: CleanStatusTone.success,
                                    ),
                                    if (unmatchedCalcCount > 0)
                                      CleanStatusBadge(
                                        label:
                                            'Unmatched (Score Calculated): $unmatchedCalcCount',
                                        tone: CleanStatusTone.warning,
                                      ),
                                    CleanStatusBadge(
                                      label:
                                          'Avg Score: ${avgScore.toStringAsFixed(avgScore == avgScore.roundToDouble() ? 0 : 1)}',
                                      tone: CleanStatusTone.blue,
                                    ),
                                    CleanStatusBadge(
                                      label:
                                          'Highest: ${highScore.toStringAsFixed(highScore == highScore.roundToDouble() ? 0 : 1)}',
                                      tone: CleanStatusTone.neutral,
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      if (_scans.isEmpty)
                        const CatalystEmptyState(
                          icon: Iconsax.scan_barcode_copy,
                          title: 'Ready for first OMR sheet',
                          message:
                              'Tap "Camera Scan" on mobile or "Upload OMR Images" on web/desktop to grade sheets instantly against your answer key.',
                        )
                      else
                        for (final scan in _scans) ...[
                          _InstantScanResultCard(
                            scan: scan,
                            fallbackQuestionCount: _questionCount,
                            markingScheme:
                                (_activeOmrExam?['marking_scheme_json']
                                        as Map<String, dynamic>?) ??
                                    const <String, dynamic>{},
                            onAssignPin: () => _assignPinManually(scan),
                            onDiscard: () async {
                              var confirmed = false;
                              final ok =
                                  await showCleanStatefulSidePanel<bool>(
                                context: context,
                                title: 'Discard Scan Result',
                                subtitle:
                                    'Detected PIN: ${scan['detected_pin'] ?? 'UNREADABLE'}',
                                builder: (ctx, setPanel) => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Discarding removes this OMR scan from instant results permanently.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: c.textSecondary,
                                      ),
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
                                          'Confirm discarding this OMR scan.',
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
                                      label: 'Confirm & Discard',
                                      variant: CleanButtonVariant.destructive,
                                      onPressed: confirmed
                                          ? () => Navigator.pop(ctx, true)
                                          : null,
                                    ),
                                  ],
                                ),
                              );
                              if (ok == true) {
                                await ref
                                    .read(examRepositoryProvider)
                                    .discardOmrScan(scan['id'].toString());
                                _refreshScans();
                              }
                            },
                          ),
                        ],
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _OmrScoreBreakdown {
  const _OmrScoreBreakdown({
    required this.score,
    required this.maxScore,
    required this.correct,
    required this.wrong,
    required this.blank,
    required this.multi,
    required this.totalKeyed,
    required this.entries,
  });

  final double score;
  final double maxScore;
  final int correct;
  final int wrong;
  final int blank;
  final int multi;
  final int totalKeyed;
  final List<MapEntry<String, Map<String, dynamic>>> entries;

  String get scoreLabel =>
      score == score.roundToDouble() ? '${score.toInt()}' : score.toStringAsFixed(1);

  String get maxScoreLabel => maxScore == maxScore.roundToDouble()
      ? '${maxScore.toInt()}'
      : maxScore.toStringAsFixed(1);

  String get percentLabel => maxScore > 0
      ? '${((score / maxScore) * 100.0).toStringAsFixed(1)}%'
      : '0%';

  factory _OmrScoreBreakdown.fromScan(
    Map<String, dynamic> scan, {
    required int fallbackQuestionCount,
    required Map<String, dynamic> markingScheme,
  }) {
    final raw = scan['responses_json'];
    final map = raw is Map
        ? Map<String, dynamic>.from(raw)
        : <String, dynamic>{};
    final entries = <MapEntry<String, Map<String, dynamic>>>[];
    var correct = 0;
    var wrong = 0;
    var blank = 0;
    var multi = 0;
    var keyed = 0;

    final sortedKeys = map.keys.toList()
      ..sort((a, b) => (int.tryParse(a) ?? 0).compareTo(int.tryParse(b) ?? 0));

    for (final k in sortedKeys) {
      final v = map[k];
      final detail = v is Map
          ? Map<String, dynamic>.from(v)
          : <String, dynamic>{};
      final st = (detail['status'] ?? detail['result'] ?? 'blank').toString();
      if (st == 'unkeyed') continue;
      entries.add(MapEntry(k, detail));
      keyed++;
      switch (st) {
        case 'right':
          correct++;
        case 'wrong':
          wrong++;
        case 'multi':
        case 'ambiguous':
          multi++;
        default:
          blank++;
      }
    }

    final score = (scan['score'] as num?)?.toDouble() ?? 0.0;
    final perQ = (markingScheme['correct'] as num?)?.toDouble() ?? 1.0;
    final total = keyed > 0 ? keyed : fallbackQuestionCount;
    final maxScore = total * perQ;

    return _OmrScoreBreakdown(
      score: score,
      maxScore: maxScore,
      correct: correct,
      wrong: wrong,
      blank: blank,
      multi: multi,
      totalKeyed: total,
      entries: entries,
    );
  }
}

class _InstantScanResultCard extends StatefulWidget {
  const _InstantScanResultCard({
    required this.scan,
    required this.fallbackQuestionCount,
    required this.markingScheme,
    required this.onAssignPin,
    required this.onDiscard,
  });

  final Map<String, dynamic> scan;
  final int fallbackQuestionCount;
  final Map<String, dynamic> markingScheme;
  final VoidCallback onAssignPin;
  final VoidCallback onDiscard;

  @override
  State<_InstantScanResultCard> createState() => _InstantScanResultCardState();
}

class _InstantScanResultCardState extends State<_InstantScanResultCard> {
  bool _showBreakdown = false;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final scan = widget.scan;
    final status = (scan['status'] ?? 'not_found').toString();
    final isRed = status == 'not_found' || status == 'error';
    final isAmber = status == 'flagged' || status == 'duplicate';
    final stu = scan['students'] as Map<String, dynamic>?;
    final flags = (scan['flags_json'] as List? ?? []).map((e) => '$e').toList();
    final b = _OmrScoreBreakdown.fromScan(
      scan,
      fallbackQuestionCount: widget.fallbackQuestionCount,
      markingScheme: widget.markingScheme,
    );
    final detectedSet = scan['detected_set']?.toString();

    final accentColor = isRed
        ? c.destructive
        : isAmber
            ? c.warning
            : c.success;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CleanCard(
        accentBorderColor: accentColor,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isRed
                          ? 'STUDENT NOT FOUND — PIN: ${scan['detected_pin'] ?? 'UNREADABLE'}'
                          : '${stu?['profiles']?['full_name'] ?? 'Student'} (${stu?['pin_number'] ?? scan['detected_pin'] ?? '-'})',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isRed ? c.destructive : c.textPrimary,
                      ),
                    ),
                    if (isRed) ...[
                      const SizedBox(height: 2),
                      Text(
                        b.entries.isNotEmpty
                            ? 'Score & question breakdown calculated below — assign student PIN anytime to save to Marks.'
                            : 'Could not detect OMR sheet grid (${flags.isEmpty ? status : flags.join(', ')}). Check image alignment or rescan.',
                        style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                      ),
                    ],
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (b.entries.isNotEmpty)
                      CleanButton(
                        label: _showBreakdown
                            ? 'Hide Answers'
                            : 'View Answers (${b.entries.length} Qs)',
                        variant: CleanButtonVariant.ghost,
                        size: CleanButtonSize.compact,
                        onPressed: () =>
                            setState(() => _showBreakdown = !_showBreakdown),
                      ),
                    if (isRed || isAmber)
                      CleanButton(
                        label: 'Assign PIN',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        onPressed: widget.onAssignPin,
                      ),
                    CleanButton(
                      label: 'Discard',
                      variant: CleanButtonVariant.destructive,
                      size: CleanButtonSize.compact,
                      onPressed: widget.onDiscard,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CleanStatusBadge(
                  label:
                      'Score: ${b.scoreLabel} / ${b.maxScoreLabel} (${b.percentLabel})',
                  tone: CleanStatusTone.blue,
                ),
                CleanStatusBadge(
                  label: 'Correct: ${b.correct}',
                  tone: CleanStatusTone.success,
                ),
                CleanStatusBadge(
                  label: 'Wrong: ${b.wrong}',
                  tone: b.wrong > 0
                      ? CleanStatusTone.danger
                      : CleanStatusTone.neutral,
                ),
                CleanStatusBadge(
                  label: 'Blank: ${b.blank}',
                  tone: CleanStatusTone.neutral,
                ),
                if (b.multi > 0)
                  CleanStatusBadge(
                    label: 'Multi/Ambig: ${b.multi}',
                    tone: CleanStatusTone.warning,
                  ),
                CleanStatusBadge(
                  label: 'Set: ${detectedSet ?? 'Not marked'}',
                  tone: CleanStatusTone.neutral,
                ),
                CleanStatusBadge(
                  label: status.toUpperCase(),
                  tone: isRed
                      ? CleanStatusTone.danger
                      : isAmber
                          ? CleanStatusTone.warning
                          : CleanStatusTone.success,
                ),
              ],
            ),
            if (flags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Flags: ${flags.join(', ')}',
                style: TextStyle(
                  fontSize: 12,
                  color: isRed ? c.destructive : c.warning,
                ),
              ),
            ],
            if (_showBreakdown && b.entries.isNotEmpty) ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: c.borderSubtle),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: b.entries.map((e) {
                  final detail = e.value;
                  final st =
                      (detail['status'] ?? detail['result'] ?? 'blank')
                          .toString();
                  final marked = (detail['marked'] as List? ?? []).join(',');
                  final keyOpt = detail['correct_option']?.toString();
                  final tone = st == 'right'
                      ? CleanStatusTone.success
                      : st == 'wrong'
                          ? CleanStatusTone.danger
                          : (st == 'multi' || st == 'ambiguous')
                              ? CleanStatusTone.warning
                              : CleanStatusTone.neutral;
                  final markText = marked.isEmpty ? '—' : marked;
                  final label = st == 'right'
                      ? 'Q${e.key}: $markText ✓'
                      : (keyOpt != null && keyOpt.isNotEmpty)
                          ? 'Q${e.key}: $markText (Key $keyOpt)'
                          : 'Q${e.key}: $markText ($st)';
                  return CleanStatusBadge(label: label, tone: tone);
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
