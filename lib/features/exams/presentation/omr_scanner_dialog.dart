import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../data/exam_repository.dart';

/// Full OMR Batch Scanner & Green / Red / Amber Review Workspace.
class OmrScannerDialog extends ConsumerStatefulWidget {
  const OmrScannerDialog({
    required this.omrExam,
    required this.collegeId,
    super.key,
  });

  final Map<String, dynamic> omrExam;
  final String collegeId;

  @override
  ConsumerState<OmrScannerDialog> createState() => _OmrScannerDialogState();
}

class _OmrScannerDialogState extends ConsumerState<OmrScannerDialog> {
  final _picker = ImagePicker();
  RealtimeChannel? _rtChannel;
  List<Map<String, dynamic>> _scans = [];
  bool _loading = true;
  bool _uploading = false;
  bool _savingMarks = false;
  bool _allowSaveMatchedOnly = false;
  String? _lastError;

  String get _omrExamId => widget.omrExam['id'].toString();

  @override
  void initState() {
    super.initState();
    _loadScans();
    _subscribeRealtime();
  }

  @override
  void dispose() {
    _rtChannel?.unsubscribe();
    super.dispose();
  }

  void _subscribeRealtime() {
    _rtChannel = Supabase.instance.client
        .channel('public:omr_scans:$_omrExamId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'omr_scans',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'omr_exam_id',
            value: _omrExamId,
          ),
          callback: (_) => _loadScans(),
        )
        .subscribe();
  }

  Future<void> _loadScans() async {
    setState(() {
      _loading = true;
      _lastError = null;
    });
    try {
      final rows =
          await ref.read(examRepositoryProvider).fetchOmrScans(_omrExamId);
      if (mounted) setState(() => _scans = rows);
    } catch (e) {
      if (mounted) setState(() => _lastError = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _captureFromCamera() async {
    final photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 92,
    );
    if (photo == null) return;
    final bytes = await photo.readAsBytes();
    await _processSingleImage(bytes: bytes, fileName: photo.name);
  }

  Future<void> _pickBatchImages() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;

    for (final file in files) {
      final bytes = await file.readAsBytes();
      await _processSingleImage(bytes: bytes, fileName: file.name);
    }
  }

  Future<void> _rescanReplace(Map<String, dynamic> oldScan) async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    await _processSingleImage(bytes: bytes, fileName: file.name);
    await ref
        .read(examRepositoryProvider)
        .discardOmrScan(oldScan['id'].toString());
    await _loadScans();
  }

  Future<void> _processSingleImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    setState(() {
      _uploading = true;
      _lastError = null;
    });
    try {
      await ref.read(examRepositoryProvider).uploadAndProcessOmrScan(
            collegeId: widget.collegeId,
            omrExamId: _omrExamId,
            imageBytes: bytes,
            fileName: fileName,
          );
      await _loadScans();
    } catch (e) {
      if (mounted) {
        setState(() => _lastError = e.toString());
        CatalystToast.show(context, 'Scan processing error: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _inspectScan(Map<String, dynamic> scan) async {
    final path = scan['storage_path']?.toString();
    String? signedUrl;
    if (path != null && path.isNotEmpty) {
      try {
        signedUrl =
            await ref.read(examRepositoryProvider).getOmrScanSignedUrl(path);
      } catch (_) {}
    }
    if (!mounted) return;

    final responses = scan['responses_json'] as Map<String, dynamic>? ?? {};
    final qEntries = responses.entries.toList()
      ..sort((a, b) =>
          (int.tryParse(a.key) ?? 0).compareTo(int.tryParse(b.key) ?? 0));

    await showCatalystDialog<void>(
      context: context,
      maxWidth: 720,
      title:
          'Sheet Inspection — PIN ${scan['detected_pin'] ?? '?'} (Set ${scan['detected_set'] ?? '?'})',
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (signedUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(CatalystRadius.card),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: Image.network(
                    signedUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Text('Unable to preview sheet image.'),
                  ),
                ),
              ),
            const SizedBox(height: CatalystSpacing.s12),
            Text(
              'Per-Question Detection (${qEntries.length} Questions)  |  Score: ${scan['score'] ?? 0}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: CatalystSpacing.s8),
            Wrap(
              spacing: CatalystSpacing.s8,
              runSpacing: CatalystSpacing.s8,
              children: qEntries.map((e) {
                final val = e.value is Map
                    ? Map<String, dynamic>.from(e.value as Map)
                    : <String, dynamic>{};
                final marked =
                    (val['marked'] as List? ?? []).join(',');
                final verdict =
                    (val['status'] ?? val['result'] ?? 'blank').toString();
                final keyOpt = val['correct_option']?.toString();
                final tone = verdict == 'right'
                    ? CatalystBadgeTone.success
                    : (verdict == 'multi' || verdict == 'ambiguous')
                        ? CatalystBadgeTone.warning
                        : verdict == 'wrong'
                            ? CatalystBadgeTone.danger
                            : CatalystBadgeTone.neutral;
                return CatalystBadge(
                  label: keyOpt != null && keyOpt.isNotEmpty
                      ? 'Q${e.key}: ${marked.isEmpty ? '-' : marked} ($verdict, Key $keyOpt)'
                      : 'Q${e.key}: ${marked.isEmpty ? '-' : marked} ($verdict)',
                  tone: tone,
                );
              }).toList(),
            ),
          ],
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

  Future<void> _reassignStudent(Map<String, dynamic> scan) async {
    final students = ref.read(studentsListProvider).value ?? [];
    if (students.isEmpty) {
      CatalystToast.show(context, 'Student directory is empty.',
          tone: CatalystToastTone.warning);
      return;
    }

    final searchCtrl = TextEditingController(
      text: scan['detected_pin']?.toString().replaceAll('?', '') ?? '',
    );
    String? selectedStudentId;

    await showCatalystDialog<void>(
      context: context,
      title: 'Edit PIN & Assign Student',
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Detected PIN: ${scan['detected_pin'] ?? 'UNREADABLE'}',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(
                controller: searchCtrl,
                label: 'Type Corrected PIN or Student Name',
                prefixIcon: LucideIcons.search,
                onChanged: (_) => setD(() {}),
              ),
              const SizedBox(height: CatalystSpacing.s12),
              SizedBox(
                height: 220,
                child: RadioGroup<String>(
                  groupValue: selectedStudentId,
                  onChanged: (v) => setD(() => selectedStudentId = v),
                  child: ListView(
                    children: matches
                        .map((s) => RadioListTile<String>(
                              value: s.id,
                              title: Text(
                                  '${s.pinNumber} — ${s.profiles?['full_name'] ?? 'Student'}'),
                            ))
                        .toList(),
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
          label: 'Assign Student',
          onPressed: () async {
            if (selectedStudentId == null) return;
            try {
              await ref.read(examRepositoryProvider).reassignOmrScan(
                    scanId: scan['id'].toString(),
                    studentId: selectedStudentId!,
                  );
              if (mounted && Navigator.of(context).canPop()) {
                Navigator.pop(context);
              }
              _loadScans();
            } catch (e) {
              if (mounted) {
                CatalystToast.show(context, 'Failed to assign: $e',
                    tone: CatalystToastTone.danger);
              }
            }
          },
        ),
      ],
    );
  }

  Future<void> _saveMatchedToMarks() async {
    setState(() => _savingMarks = true);
    try {
      final count = await ref.read(examRepositoryProvider).acceptOmrScans(
            omrExamId: _omrExamId,
          );
      if (mounted) {
        CatalystToast.show(
          context,
          'Pushed $count matched OMR score(s) to Exam Marks (draft status).',
          tone: CatalystToastTone.success,
        );
      }
      _loadScans();
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Failed to push marks: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _savingMarks = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final es = widget.omrExam['exam_subjects'] as Map<String, dynamic>?;
    final tpl = widget.omrExam['omr_templates'] as Map<String, dynamic>?;

    final matchedCount =
        _scans.where((s) => s['status'] == 'matched' || s['status'] == 'approved').length;
    final redCount = _scans
        .where((s) => s['status'] == 'not_found' || s['status'] == 'error')
        .length;
    final amberCount = _scans
        .where((s) => s['status'] == 'flagged' || s['status'] == 'duplicate')
        .length;

    final canSave = matchedCount > 0 && (redCount == 0 || _allowSaveMatchedOnly);

    return Dialog(
      insetPadding: const EdgeInsets.all(CatalystSpacing.s20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920, maxHeight: 740),
        child: Padding(
          padding: const EdgeInsets.all(CatalystSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: CatalystSpacing.s12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'OMR Batch Review — ${es?['subjects']?['code'] ?? ''} ${es?['subjects']?['name'] ?? ''}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        'Template: ${tpl?['name'] ?? 'Catalyst Sheet'} (${tpl?['question_count'] ?? 50}Q)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: CatalystSpacing.s12),
              Wrap(
                spacing: CatalystSpacing.s8,
                runSpacing: CatalystSpacing.s8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CatalystButton(
                    label: 'Camera Scan',
                    icon: LucideIcons.camera,
                    isLoading: _uploading,
                    onPressed: _uploading ? null : _captureFromCamera,
                  ),
                  CatalystButton(
                    label: 'Upload Sheet Images',
                    variant: CatalystButtonVariant.secondary,
                    icon: LucideIcons.upload,
                    isLoading: _uploading,
                    onPressed: _uploading ? null : _pickBatchImages,
                  ),
                  if (_scans.isNotEmpty)
                    CatalystButton(
                      label: 'Copy CSV',
                      variant: CatalystButtonVariant.ghost,
                      icon: LucideIcons.download,
                      onPressed: () async {
                        final buf = StringBuffer(
                            'detected_pin,student_name,set,score,status,flags\n');
                        for (final s in _scans) {
                          final stu = s['students'] as Map<String, dynamic>?;
                          buf.writeln(
                              '"${stu?['pin_number'] ?? s['detected_pin'] ?? ''}","${stu?['profiles']?['full_name'] ?? ''}","${s['detected_set'] ?? ''}","${s['score'] ?? 0}","${s['status'] ?? ''}","${(s['flags_json'] as List? ?? []).join(';')}"');
                        }
                        await Clipboard.setData(
                            ClipboardData(text: buf.toString()));
                        if (context.mounted) {
                          CatalystToast.show(context, 'Batch CSV copied.',
                              tone: CatalystToastTone.success);
                        }
                      },
                    ),
                  CatalystBadge(
                    label: 'Matched: $matchedCount',
                    tone: CatalystBadgeTone.success,
                  ),
                  CatalystBadge(
                    label: 'Student Not Found: $redCount',
                    tone: redCount > 0
                        ? CatalystBadgeTone.danger
                        : CatalystBadgeTone.neutral,
                  ),
                  CatalystBadge(
                    label: 'Flagged/Dup: $amberCount',
                    tone: amberCount > 0
                        ? CatalystBadgeTone.warning
                        : CatalystBadgeTone.neutral,
                  ),
                ],
              ),
              if (_lastError != null) ...[
                const SizedBox(height: CatalystSpacing.s8),
                Container(
                  padding: const EdgeInsets.all(CatalystSpacing.s12),
                  decoration: BoxDecoration(
                    color: c.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(CatalystRadius.control),
                    border: Border.all(color: c.danger),
                  ),
                  child: Text(
                    _lastError!,
                    style: TextStyle(color: c.danger, fontSize: 12),
                  ),
                ),
              ],
              const SizedBox(height: CatalystSpacing.s16),
              Expanded(
                child: _loading
                    ? const CatalystLoadingState(
                        message: 'Loading OMR batch results...')
                    : _scans.isEmpty
                        ? const CatalystEmptyState(
                            icon: LucideIcons.scanLine,
                            title: 'No sheets scanned yet',
                            message:
                                'Capture via mobile camera or upload scanned sheets to evaluate via OpenCV.',
                          )
                        : ListView.builder(
                            itemCount: _scans.length,
                            itemBuilder: (_, idx) {
                              final scan = _scans[idx];
                              final status =
                                  (scan['status'] ?? 'not_found').toString();
                              final isRed =
                                  status == 'not_found' || status == 'error';
                              final isAmber =
                                  status == 'flagged' || status == 'duplicate';
                              final flags =
                                  (scan['flags_json'] as List? ?? []).join(', ');
                              final stu =
                                  scan['students'] as Map<String, dynamic>?;

                              final borderCol = isRed
                                  ? c.danger
                                  : isAmber
                                      ? c.warning
                                      : c.success;
                              final bgCol = isRed
                                  ? c.danger.withValues(alpha: 0.10)
                                  : isAmber
                                      ? c.warning.withValues(alpha: 0.08)
                                      : c.success.withValues(alpha: 0.06);

                              return Container(
                                margin: const EdgeInsets.only(
                                    bottom: CatalystSpacing.s8),
                                padding:
                                    const EdgeInsets.all(CatalystSpacing.s12),
                                decoration: BoxDecoration(
                                  color: bgCol,
                                  borderRadius: BorderRadius.circular(
                                      CatalystRadius.card),
                                  border: Border.all(color: borderCol),
                                ),
                                child: Wrap(
                                  spacing: CatalystSpacing.s12,
                                  runSpacing: CatalystSpacing.s8,
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Builder(
                                      builder: (_) {
                                        final respMap = scan['responses_json']
                                                as Map<String, dynamic>? ??
                                            const {};
                                        var rCount = 0;
                                        var wCount = 0;
                                        var bCount = 0;
                                        for (final v in respMap.values) {
                                          if (v is! Map) continue;
                                          final st = (v['status'] ??
                                                  v['result'] ??
                                                  'blank')
                                              .toString();
                                          if (st == 'unkeyed') continue;
                                          if (st == 'right') {
                                            rCount++;
                                          } else if (st == 'wrong') {
                                            wCount++;
                                          } else if (st == 'blank') {
                                            bCount++;
                                          }
                                        }
                                        final breakdownText = respMap.isEmpty
                                            ? ''
                                            : '  |  Right: $rCount • Wrong: $wCount • Blank: $bCount';
                                        final setLabel =
                                            scan['detected_set']?.toString() ??
                                                'Not marked';
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (isRed) ...[
                                              Text(
                                                'STUDENT NOT FOUND (Scores Calculated)',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(color: c.danger),
                                              ),
                                              Text(
                                                'Detected PIN: ${scan['detected_pin'] ?? 'UNREADABLE'}  |  Set: $setLabel  |  Score: ${scan['score'] ?? 0}$breakdownText',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                              ),
                                            ] else ...[
                                              Text(
                                                '${stu?['profiles']?['full_name'] ?? 'Matched Student'} (${stu?['pin_number'] ?? scan['detected_pin'] ?? '-'})',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium,
                                              ),
                                              Text(
                                                'Set: $setLabel  |  Score: ${scan['score'] ?? 0}$breakdownText  |  Min Confidence: ${scan['confidence_score'] ?? '-'}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                              ),
                                            ],
                                            if (flags.isNotEmpty)
                                              Text(
                                                'Flags: $flags',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: isRed
                                                      ? c.danger
                                                      : c.warning,
                                                ),
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                    Wrap(
                                      spacing: CatalystSpacing.s8,
                                      children: [
                                        CatalystBadge(
                                          label: status.toUpperCase(),
                                          tone: isRed
                                              ? CatalystBadgeTone.danger
                                              : isAmber
                                                  ? CatalystBadgeTone.warning
                                                  : CatalystBadgeTone.success,
                                        ),
                                        CatalystButton(
                                          label: 'Inspect Sheet',
                                          variant:
                                              CatalystButtonVariant.ghost,
                                          size: CatalystButtonSize.compact,
                                          onPressed: () => _inspectScan(scan),
                                        ),
                                        if (isRed || isAmber)
                                          CatalystButton(
                                            label: isRed
                                                ? 'Edit PIN / Assign'
                                                : 'Reassign PIN',
                                            variant:
                                                CatalystButtonVariant.secondary,
                                            size: CatalystButtonSize.compact,
                                            onPressed: () =>
                                                _reassignStudent(scan),
                                          ),
                                        if (isRed || isAmber)
                                          CatalystButton(
                                            label: 'Rescan',
                                            variant:
                                                CatalystButtonVariant.secondary,
                                            size: CatalystButtonSize.compact,
                                            onPressed: _uploading
                                                ? null
                                                : () => _rescanReplace(scan),
                                          ),
                                        if (isRed || isAmber)
                                          CatalystButton(
                                            label: 'Discard',
                                            variant: CatalystButtonVariant
                                                .destructive,
                                            size: CatalystButtonSize.compact,
                                            onPressed: () async {
                                              await ref
                                                  .read(examRepositoryProvider)
                                                  .discardOmrScan(
                                                      scan['id'].toString());
                                              _loadScans();
                                            },
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
              const Divider(height: CatalystSpacing.s16),
              Wrap(
                spacing: CatalystSpacing.s12,
                runSpacing: CatalystSpacing.s8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (redCount > 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: _allowSaveMatchedOnly,
                          onChanged: (v) => setState(
                              () => _allowSaveMatchedOnly = v ?? false),
                        ),
                        const Text(
                            'Override unresolved red cards (save matched only)'),
                      ],
                    )
                  else
                    const SizedBox.shrink(),
                  CatalystButton(
                    label: 'Save Matched to Exam Marks',
                    icon: LucideIcons.checkCheck,
                    isLoading: _savingMarks,
                    onPressed: canSave ? _saveMatchedToMarks : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
