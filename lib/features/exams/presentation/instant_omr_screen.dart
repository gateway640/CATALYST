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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    try {
      final tpls =
          await ref.read(examRepositoryProvider).fetchOmrTemplates(collegeId);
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;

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
        collegeId: collegeId,
        academicYearId: years.firstWhere((y) => y.isCurrent, orElse: () => years.first).id,
        termId: terms.firstWhere((t) => t.isCurrent, orElse: () => terms.first).id,
        name: '${_examNameCtrl.text.trim()} ($timingStr)',
        startDate: _examDate,
        endDate: _examDate,
        examType: 'omr',
      );
      final es = await repo.createExamSubject(
        examId: exam.id,
        collegeId: collegeId,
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
        collegeId: collegeId,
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
      final hydrated = await repo.fetchOmrExams(collegeId);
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
    final collegeId = ref.read(collegeIdProvider);
    final omrId = _activeOmrExam?['id']?.toString();
    if (collegeId == null || omrId == null) return;

    setState(() {
      _scanning = true;
      _scanError = null;
    });
    try {
      await ref.read(examRepositoryProvider).uploadAndProcessOmrScan(
            collegeId: collegeId,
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
      CatalystToast.show(context, 'No students in college directory.',
          tone: CatalystToastTone.warning);
      return;
    }
    final searchCtrl = TextEditingController(
      text: scan['detected_pin']?.toString().replaceAll('?', '') ?? '',
    );
    String? chosenId;

    await showCatalystDialog<void>(
      context: context,
      title: 'Assign Sheet to Student PIN',
      content: StatefulBuilder(
        builder: (ctx, setD) {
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
            mainAxisSize: MainAxisSize.min,
            children: [
              CatalystTextField(
                controller: searchCtrl,
                label: 'Search PIN or Name',
                onChanged: (_) => setD(() {}),
              ),
              const SizedBox(height: CatalystSpacing.s8),
              SizedBox(
                height: 220,
                child: RadioGroup<String>(
                  groupValue: chosenId,
                  onChanged: (v) => setD(() => chosenId = v),
                  child: ListView(
                    children: [
                      for (final s in matches)
                        RadioListTile<String>(
                          value: s.id,
                          title: Text(
                              '${s.pinNumber} — ${s.profiles?['full_name'] ?? 'Student'}'),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
        ),
          CatalystButton(
            label: 'Assign',
            onPressed: () async {
              if (chosenId == null) return;
              try {
                await ref.read(examRepositoryProvider).reassignOmrScan(
                      scanId: scan['id'].toString(),
                      studentId: chosenId!,
                    );
                if (mounted && Navigator.of(context).canPop()) {
                  Navigator.pop(context);
                }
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
            },
          ),
      ],
    );
  }

  Future<void> _printSheetPdf() async {
    final collegeName =
        ref.read(collegeProfileProvider).value?['name']?.toString() ??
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
                Text(
                  'Instant Result via OMR Scan',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  'Set exam details & timings -> enter question count & MCQ answer keys -> scan sheets for instant scores.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            CatalystButton(
              label: 'All OMR Exams',
              variant: CatalystButtonVariant.secondary,
              icon: Iconsax.scan_barcode_copy,
              onPressed: () => context.go('/faculty/omr'),
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (!(boot?.omrEnabled ?? true)) ...[
          const CatalystCard(
            accentStripColor: ShadcnColors.amber,
            child: Row(
              children: [
                Icon(Iconsax.info_circle_copy, color: ShadcnColors.amber),
                SizedBox(width: CatalystSpacing.s12),
                Expanded(
                  child: Text(
                    'Note: Your institution currently has omr_enabled = OFF in college_settings. You can set up exam & answer keys here, and ask Super Admin to enable OMR Processing to scan sheets.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: CatalystSpacing.s16),
        ],
        Wrap(
          spacing: CatalystSpacing.s8,
          runSpacing: CatalystSpacing.s8,
          children: [
            CatalystBadge(
              label: '1. Exam Details & Timings',
              tone: _step == 0
                  ? CatalystBadgeTone.accent
                  : CatalystBadgeTone.success,
            ),
            CatalystBadge(
              label: '2. Questions & Answer Keys',
              tone: _step == 1
                  ? CatalystBadgeTone.accent
                  : _step > 1
                      ? CatalystBadgeTone.success
                      : CatalystBadgeTone.neutral,
            ),
            CatalystBadge(
              label: '3. Scan & Instant Results',
              tone: _step == 2
                  ? CatalystBadgeTone.accent
                  : CatalystBadgeTone.neutral,
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s20),
        if (_step == 0)
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Step 1: Exam Name, Date & Timings',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: CatalystSpacing.s16),
                CatalystTextField(
                  controller: _examNameCtrl,
                  label: 'Exam Name *',
                  hint: 'e.g., Unit Test 2 / Mid-Term Quiz',
                ),
                const SizedBox(height: CatalystSpacing.s12),
                Wrap(
                  spacing: CatalystSpacing.s12,
                  runSpacing: CatalystSpacing.s12,
                  children: [
                    SizedBox(
                      width: 280,
                      child: DropdownButtonFormField<String>(
                        initialValue: effectiveSubId,
                        decoration:
                            const InputDecoration(labelText: 'Subject *'),
                        items: [
                          for (final s in subjects)
                            DropdownMenuItem(
                              value: s.id,
                              child: Text('${s.code} - ${s.name}'),
                            ),
                        ],
                        onChanged: (v) =>
                            setState(() => _selectedSubjectId = v),
                      ),
                    ),
                    SizedBox(
                      width: 280,
                      child: DropdownButtonFormField<String>(
                        initialValue: effectiveSecId,
                        decoration:
                            const InputDecoration(labelText: 'Class / Section *'),
                        items: [
                          for (final s in sections)
                            DropdownMenuItem(
                              value: s.id,
                              child: Text(
                                  '${classMap[s.classId] ?? ''} - Sec ${s.name}'),
                            ),
                        ],
                        onChanged: (v) =>
                            setState(() => _selectedSectionId = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s12),
                Wrap(
                  spacing: CatalystSpacing.s12,
                  runSpacing: CatalystSpacing.s12,
                  children: [
                    CatalystButton(
                      label:
                          'Exam Date: ${_examDate.toIso8601String().split('T').first}',
                      variant: CatalystButtonVariant.secondary,
                      icon: Iconsax.calendar_2_copy,
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _examDate,
                          firstDate:
                              DateTime.now().subtract(const Duration(days: 30)),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) setState(() => _examDate = picked);
                      },
                    ),
                    CatalystButton(
                      label: 'Start Time: ${_formatTod(_startTime)}',
                      variant: CatalystButtonVariant.secondary,
                      icon: Iconsax.clock_copy,
                      onPressed: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: _startTime,
                        );
                        if (t != null) setState(() => _startTime = t);
                      },
                    ),
                    CatalystButton(
                      label: 'End Time: ${_formatTod(_endTime)}',
                      variant: CatalystButtonVariant.secondary,
                      icon: Iconsax.clock_copy,
                      onPressed: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: _endTime,
                        );
                        if (t != null) setState(() => _endTime = t);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s24),
                Align(
                  alignment: Alignment.centerRight,
                  child: CatalystButton(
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
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                        Text(
                          'Step 2: How Many Questions & MCQ Answer Key',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        Text(
                          'Exam: ${_examNameCtrl.text.trim()} • ${_examDate.toIso8601String().split('T').first} • ${_formatTod(_startTime)}-${_formatTod(_endTime)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    CatalystButton(
                      label: 'Back to Details',
                      variant: CatalystButtonVariant.ghost,
                      onPressed: () => setState(() => _step = 0),
                    ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s16),
                Text(
                  'How many questions are in this exam?',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: CatalystSpacing.s8),
                Wrap(
                  spacing: CatalystSpacing.s8,
                  runSpacing: CatalystSpacing.s8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final preset in const [10, 20, 25, 30, 50, 100])
                      ChoiceChip(
                        label: Text('$preset Q'),
                        selected: _questionCount == preset,
                        onSelected: (_) => _setQuestionCount(preset),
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
                    DropdownButton<int>(
                      value: _optionCount,
                      items: const [
                        DropdownMenuItem(value: 4, child: Text('4 Options (A-D)')),
                        DropdownMenuItem(value: 5, child: Text('5 Options (A-E)')),
                      ],
                      onChanged: (v) =>
                          setState(() => _optionCount = v ?? 4),
                    ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s16),
                Row(
                  children: [
                    Expanded(
                      child: CatalystTextField(
                        controller: _quickKeyCtrl,
                        label:
                            'Optional Quick Fill Pattern (e.g. ABCDABCD...)',
                        hint: 'Paste answer string to fill multiple questions',
                      ),
                    ),
                    const SizedBox(width: CatalystSpacing.s8),
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: CatalystButton(
                        label: 'Apply String',
                        variant: CatalystButtonVariant.secondary,
                        onPressed: () =>
                            _applyQuickKeyString(_quickKeyCtrl.text),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s16),
                Text(
                  'Tap Correct Option for Questions 1 to $_questionCount:',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: CatalystSpacing.s8),
                Wrap(
                  spacing: CatalystSpacing.s8,
                  runSpacing: CatalystSpacing.s8,
                  children: [
                    for (var q = 1; q <= _questionCount; q++)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.surfaceCanvas,
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: context.colors.borderHairline),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 34,
                              child: Text(
                                'Q$q',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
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
                                          ? context.clean.primary
                                          : context.clean.surfaceWhite,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _answers[q] == opt
                                            ? context.clean.primary
                                            : context.clean.borderLight,
                                      ),
                                    ),
                                    child: Text(
                                      opt,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _answers[q] == opt
                                            ? context.clean.primaryForeground
                                            : context.clean.textPrimary,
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
                const SizedBox(height: CatalystSpacing.s24),
                Wrap(
                  spacing: CatalystSpacing.s12,
                  runSpacing: CatalystSpacing.s8,
                  alignment: WrapAlignment.end,
                  children: [
                    CatalystButton(
                      label: 'Download OMR Sheet PDF',
                      variant: CatalystButtonVariant.secondary,
                      icon: LucideIcons.printer,
                      onPressed: _printSheetPdf,
                    ),
                    CatalystButton(
                      label: 'Save Key & Start OMR Scan',
                      icon: Iconsax.scan_barcode_copy,
                      isLoading: _creating,
                      onPressed: _creating ? null : _createAndProceedToScan,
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
              CatalystCard(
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
                          '${_examNameCtrl.text.trim()} — Live OMR Scan',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '$_questionCount MCQs ($_optionCount options) • ${_examDate.toIso8601String().split('T').first} • ${_formatTod(_startTime)}-${_formatTod(_endTime)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      runSpacing: CatalystSpacing.s8,
                      children: [
                        CatalystButton(
                          label: 'Print OMR Sheet PDF',
                          variant: CatalystButtonVariant.secondary,
                          icon: LucideIcons.printer,
                          onPressed: _printSheetPdf,
                        ),
                        CatalystButton(
                          label: 'Camera Scan',
                          icon: LucideIcons.camera,
                          isLoading: _scanning,
                          onPressed: _scanning ? null : _scanWithCamera,
                        ),
                        CatalystButton(
                          label: 'Upload OMR Images',
                          variant: CatalystButtonVariant.secondary,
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
                const SizedBox(height: CatalystSpacing.s12),
                CatalystErrorState(
                  message: _scanError!,
                  onRetry: _refreshScans,
                ),
              ],
              const SizedBox(height: CatalystSpacing.s16),
              CatalystCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Builder(
                      builder: (context) {
                        final markingScheme = (_activeOmrExam?['marking_scheme_json']
                                as Map<String, dynamic>?) ??
                            const <String, dynamic>{};
                        final matchedCount = _scans
                            .where((s) =>
                                s['status'] == 'matched' ||
                                s['status'] == 'approved')
                            .length;
                        final unmatchedCalcCount = _scans.where((s) {
                          final st = (s['status'] ?? 'not_found').toString();
                          final resMap = s['responses_json'] as Map?;
                          return (st == 'not_found' || st == 'error') &&
                              (resMap?.isNotEmpty ?? false);
                        }).length;
                        final scores = _scans
                            .map((s) => (s['score'] as num?)?.toDouble() ?? 0.0)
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
                              spacing: CatalystSpacing.s12,
                              runSpacing: CatalystSpacing.s8,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'Instant OMR Results (${_scans.length} scanned)',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Wrap(
                                  spacing: CatalystSpacing.s8,
                                  children: [
                                    if (_scans.isNotEmpty)
                                      CatalystButton(
                                        label: 'Copy CSV',
                                        variant: CatalystButtonVariant.ghost,
                                        size: CatalystButtonSize.compact,
                                        onPressed: () async {
                                          final buf = StringBuffer(
                                            'pin,student,set,score,max_score,percent,correct,wrong,blank,status,flags\n',
                                          );
                                          for (final s in _scans) {
                                            final st = s['students']
                                                as Map<String, dynamic>?;
                                            final b = _OmrScoreBreakdown.fromScan(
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
                                            ClipboardData(text: buf.toString()),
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
                                    CatalystButton(
                                      label: 'Save Matched to Exam Marks',
                                      icon: Iconsax.tick_circle_copy,
                                      isLoading: _pushingMarks,
                                      onPressed: (_scans.isEmpty || _pushingMarks)
                                          ? null
                                          : _pushMatchedMarks,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (_scans.isNotEmpty) ...[
                              const SizedBox(height: CatalystSpacing.s12),
                              Wrap(
                                spacing: CatalystSpacing.s8,
                                runSpacing: CatalystSpacing.s8,
                                children: [
                                  CatalystBadge(
                                    label: 'Matched: $matchedCount',
                                    tone: CatalystBadgeTone.success,
                                  ),
                                  if (unmatchedCalcCount > 0)
                                    CatalystBadge(
                                      label:
                                          'Unmatched (Score Calculated): $unmatchedCalcCount',
                                      tone: CatalystBadgeTone.warning,
                                    ),
                                  CatalystBadge(
                                    label:
                                        'Avg Score: ${avgScore.toStringAsFixed(avgScore == avgScore.roundToDouble() ? 0 : 1)}',
                                    tone: CatalystBadgeTone.accent,
                                  ),
                                  CatalystBadge(
                                    label:
                                        'Highest: ${highScore.toStringAsFixed(highScore == highScore.roundToDouble() ? 0 : 1)}',
                                    tone: CatalystBadgeTone.neutral,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: CatalystSpacing.s12),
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
                            await ref
                                .read(examRepositoryProvider)
                                .discardOmrScan(scan['id'].toString());
                            _refreshScans();
                          },
                        ),
                      ],
                  ],
                ),
              ),
            ],
          ),
      ],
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
    final c = context.colors;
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

    final color = isRed
        ? c.danger
        : isAmber
            ? c.warning
            : c.success;

    return Container(
      margin: const EdgeInsets.only(bottom: CatalystSpacing.s12),
      padding: const EdgeInsets.all(CatalystSpacing.s12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(CatalystRadius.card),
        border: Border.all(color: color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  Text(
                    isRed
                        ? 'STUDENT NOT FOUND — PIN: ${scan['detected_pin'] ?? 'UNREADABLE'}'
                        : '${stu?['profiles']?['full_name'] ?? 'Student'} (${stu?['pin_number'] ?? scan['detected_pin'] ?? '-'})',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: isRed ? c.danger : c.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (isRed)
                    Text(
                      b.entries.isNotEmpty
                          ? 'Score & question breakdown calculated below — assign student PIN anytime to save to Marks.'
                          : 'Could not detect OMR sheet grid (${flags.isEmpty ? status : flags.join(', ')}). Check image alignment or rescan.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
              Wrap(
                spacing: CatalystSpacing.s8,
                runSpacing: CatalystSpacing.s8,
                children: [
                  if (b.entries.isNotEmpty)
                    CatalystButton(
                      label: _showBreakdown
                          ? 'Hide Answers'
                          : 'View Answers (${b.entries.length} Qs)',
                      variant: CatalystButtonVariant.ghost,
                      size: CatalystButtonSize.compact,
                      onPressed: () =>
                          setState(() => _showBreakdown = !_showBreakdown),
                    ),
                  if (isRed || isAmber)
                    CatalystButton(
                      label: 'Assign PIN',
                      variant: CatalystButtonVariant.secondary,
                      size: CatalystButtonSize.compact,
                      onPressed: widget.onAssignPin,
                    ),
                  CatalystButton(
                    label: 'Discard',
                    variant: CatalystButtonVariant.destructive,
                    size: CatalystButtonSize.compact,
                    onPressed: widget.onDiscard,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s8),
          Wrap(
            spacing: CatalystSpacing.s8,
            runSpacing: CatalystSpacing.s8,
            children: [
              CatalystBadge(
                label:
                    'Score: ${b.scoreLabel} / ${b.maxScoreLabel} (${b.percentLabel})',
                tone: CatalystBadgeTone.accent,
              ),
              CatalystBadge(
                label: 'Correct: ${b.correct}',
                tone: CatalystBadgeTone.success,
              ),
              CatalystBadge(
                label: 'Wrong: ${b.wrong}',
                tone: b.wrong > 0
                    ? CatalystBadgeTone.danger
                    : CatalystBadgeTone.neutral,
              ),
              CatalystBadge(
                label: 'Blank: ${b.blank}',
                tone: CatalystBadgeTone.neutral,
              ),
              if (b.multi > 0)
                CatalystBadge(
                  label: 'Multi/Ambig: ${b.multi}',
                  tone: CatalystBadgeTone.warning,
                ),
              CatalystBadge(
                label: 'Set: ${detectedSet ?? 'Not marked'}',
                tone: CatalystBadgeTone.neutral,
              ),
              CatalystBadge(
                label: status.toUpperCase(),
                tone: isRed
                    ? CatalystBadgeTone.danger
                    : isAmber
                        ? CatalystBadgeTone.warning
                        : CatalystBadgeTone.success,
              ),
            ],
          ),
          if (flags.isNotEmpty) ...[
            const SizedBox(height: CatalystSpacing.s8),
            Text(
              'Flags: ${flags.join(', ')}',
              style: TextStyle(
                fontSize: 12,
                color: isRed ? c.danger : c.warning,
              ),
            ),
          ],
          if (_showBreakdown && b.entries.isNotEmpty) ...[
            const SizedBox(height: CatalystSpacing.s12),
            const Divider(height: 1),
            const SizedBox(height: CatalystSpacing.s8),
            Wrap(
              spacing: CatalystSpacing.s8,
              runSpacing: CatalystSpacing.s8,
              children: b.entries.map((e) {
                final detail = e.value;
                final st =
                    (detail['status'] ?? detail['result'] ?? 'blank').toString();
                final marked = (detail['marked'] as List? ?? []).join(',');
                final keyOpt = detail['correct_option']?.toString();
                final tone = st == 'right'
                    ? CatalystBadgeTone.success
                    : st == 'wrong'
                        ? CatalystBadgeTone.danger
                        : (st == 'multi' || st == 'ambiguous')
                            ? CatalystBadgeTone.warning
                            : CatalystBadgeTone.neutral;
                final markText = marked.isEmpty ? '—' : marked;
                final label = st == 'right'
                    ? 'Q${e.key}: $markText ✓'
                    : (keyOpt != null && keyOpt.isNotEmpty)
                        ? 'Q${e.key}: $markText (Key $keyOpt)'
                        : 'Q${e.key}: $markText ($st)';
                return CatalystBadge(label: label, tone: tone);
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
