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
    required this.schoolId,
    super.key,
  });

  final Map<String, dynamic> omrExam;
  final String schoolId;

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
            schoolId: widget.schoolId,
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

    await showCleanSidePanel<void>(
      context: context,
      width: 660,
      title: 'Sheet Inspection — PIN ${scan['detected_pin'] ?? '?'}',
      subtitle: 'Detected Set: ${scan['detected_set'] ?? 'Not marked'} • Score: ${scan['score'] ?? 0}',
      builder: (panelCtx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (signedUrl != null)
            CleanCard(
              padding: const EdgeInsets.all(8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: Image.network(
                    signedUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Text('Unable to preview sheet image.'),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Per-Question Detection (${qEntries.length} Questions)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: context.clean.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: qEntries.map((e) {
              final val = e.value is Map
                  ? Map<String, dynamic>.from(e.value as Map)
                  : <String, dynamic>{};
              final marked = (val['marked'] as List? ?? []).join(',');
              final verdict =
                  (val['status'] ?? val['result'] ?? 'blank').toString();
              final keyOpt = val['correct_option']?.toString();
              final tone = verdict == 'right'
                  ? CleanStatusTone.success
                  : (verdict == 'multi' || verdict == 'ambiguous')
                      ? CleanStatusTone.warning
                      : verdict == 'wrong'
                          ? CleanStatusTone.danger
                          : CleanStatusTone.neutral;
              return CleanStatusBadge(
                label: keyOpt != null && keyOpt.isNotEmpty
                    ? 'Q${e.key}: ${marked.isEmpty ? '-' : marked} ($verdict, Key $keyOpt)'
                    : 'Q${e.key}: ${marked.isEmpty ? '-' : marked} ($verdict)',
                tone: tone,
              );
            }).toList(),
          ),
        ],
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

  Future<void> _reassignStudent(Map<String, dynamic> scan) async {
    final students = ref.read(studentsListProvider).value ?? [];
    if (students.isEmpty) {
      CatalystToast.show(context, 'Student directory is empty.',
          tone: CatalystToastTone.warning);
      return;
    }

    final c = context.clean;
    final searchCtrl = TextEditingController(
      text: scan['detected_pin']?.toString().replaceAll('?', '') ?? '',
    );
    String? selectedStudentId;
    var confirmed = false;

    final ok = await showCleanStatefulSidePanel<bool>(
      context: context,
      width: 500,
      title: 'Edit PIN & Assign Student',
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
                groupValue: selectedStudentId,
                onChanged: (v) => setPanel(() => selectedStudentId = v),
                child: ListView(
                  children: matches
                      .map((s) => Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            decoration: BoxDecoration(
                              color: selectedStudentId == s.id
                                  ? c.surfaceMuted
                                  : c.surfaceWhite,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMd),
                              border: Border.all(
                                color: selectedStudentId == s.id
                                    ? c.primary
                                    : c.borderLight,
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
                          ))
                      .toList(),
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
                  'Confirm assigning this evaluated OMR sheet and calculated score to the selected student.',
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
            label: 'Confirm & Assign Student',
            onPressed: (selectedStudentId != null && confirmed)
                ? () => Navigator.pop(ctx, true)
                : null,
          ),
        ],
      ),
    );

    if (ok == true && selectedStudentId != null) {
      try {
        await ref.read(examRepositoryProvider).reassignOmrScan(
              scanId: scan['id'].toString(),
              studentId: selectedStudentId!,
            );
        _loadScans();
      } catch (e) {
        if (mounted) {
          CatalystToast.show(context, 'Failed to assign: $e',
              tone: CatalystToastTone.danger);
        }
      }
    }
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
    final c = context.clean;
    final es = widget.omrExam['exam_subjects'] as Map<String, dynamic>?;
    final tpl = widget.omrExam['omr_templates'] as Map<String, dynamic>?;

    final matchedCount = _scans
        .where((s) => s['status'] == 'matched' || s['status'] == 'approved')
        .length;
    final redCount = _scans
        .where((s) => s['status'] == 'not_found' || s['status'] == 'error')
        .length;
    final amberCount = _scans
        .where((s) => s['status'] == 'flagged' || s['status'] == 'duplicate')
        .length;

    final canSave = matchedCount > 0 && (redCount == 0 || _allowSaveMatchedOnly);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: c.surfaceWhite,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OMR Batch Review — ${es?['subjects']?['code'] ?? ''} ${es?['subjects']?['name'] ?? ''}',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Template: ${tpl?['name'] ?? 'Catalyst Sheet'} (${tpl?['question_count'] ?? 50}Q)',
                      style: TextStyle(fontSize: 12.5, color: c.textMuted),
                    ),
                  ],
                ),
              ),
              Material(
                color: c.surfaceWhite,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: c.borderLight),
                    ),
                    child: Icon(
                      LucideIcons.x,
                      size: 16,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: c.borderLight),
        Container(
          color: c.canvasBackground,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CleanButton(
                label: 'Camera Scan',
                icon: LucideIcons.camera,
                size: CleanButtonSize.compact,
                isLoading: _uploading,
                onPressed: _uploading ? null : _captureFromCamera,
              ),
              CleanButton(
                label: 'Upload Sheet Images',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                icon: LucideIcons.upload,
                isLoading: _uploading,
                onPressed: _uploading ? null : _pickBatchImages,
              ),
              if (_scans.isNotEmpty)
                CleanButton(
                  label: 'Copy CSV',
                  variant: CleanButtonVariant.ghost,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.download,
                  onPressed: () async {
                    final buf = StringBuffer(
                        'detected_pin,student_name,set,score,status,flags\n');
                    for (final s in _scans) {
                      final stu = s['students'] as Map<String, dynamic>?;
                      buf.writeln(
                          '"${stu?['pin_number'] ?? s['detected_pin'] ?? ''}","${stu?['profiles']?['full_name'] ?? ''}","${s['detected_set'] ?? ''}","${s['score'] ?? 0}","${s['status'] ?? ''}","${(s['flags_json'] as List? ?? []).join(';')}"');
                    }
                    await Clipboard.setData(ClipboardData(text: buf.toString()));
                    if (context.mounted) {
                      CatalystToast.show(context, 'Batch CSV copied.',
                          tone: CatalystToastTone.success);
                    }
                  },
                ),
              CleanStatusBadge(
                label: 'Matched: $matchedCount',
                tone: CleanStatusTone.success,
              ),
              CleanStatusBadge(
                label: 'Student Not Found: $redCount',
                tone:
                    redCount > 0 ? CleanStatusTone.danger : CleanStatusTone.neutral,
              ),
              CleanStatusBadge(
                label: 'Flagged/Dup: $amberCount',
                tone: amberCount > 0
                    ? CleanStatusTone.warning
                    : CleanStatusTone.neutral,
              ),
            ],
          ),
        ),
        if (_lastError != null)
          Container(
            color: c.canvasBackground,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: CleanCard(
              accentBorderColor: c.destructive,
              padding: const EdgeInsets.all(12),
              child: Text(
                _lastError!,
                style: TextStyle(color: c.destructive, fontSize: 12.5),
              ),
            ),
          ),
        Divider(height: 1, color: c.borderLight),
        Expanded(
          child: Container(
            color: c.canvasBackground,
            child: _loading
                ? ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: 4,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, _) => const ShadSkeleton(height: 76),
                  )
                : _scans.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CatalystEmptyState(
                            icon: LucideIcons.scanLine,
                            title: 'No sheets scanned yet',
                            message:
                                'Capture via mobile camera or upload scanned sheets to evaluate via OpenCV.',
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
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

                          final accentCol = isRed
                              ? c.destructive
                              : isAmber
                                  ? c.warning
                                  : c.success;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: CleanCard(
                              accentBorderColor: accentCol,
                              padding: const EdgeInsets.all(14),
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 10,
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
                                          : '  •  Right: $rCount • Wrong: $wCount • Blank: $bCount';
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
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: c.destructive,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Detected PIN: ${scan['detected_pin'] ?? 'UNREADABLE'}  •  Set: $setLabel  •  Score: ${scan['score'] ?? 0}$breakdownText',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: c.textSecondary,
                                              ),
                                            ),
                                          ] else ...[
                                            Text(
                                              '${stu?['profiles']?['full_name'] ?? 'Matched Student'} (${stu?['pin_number'] ?? scan['detected_pin'] ?? '-'})',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: c.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Set: $setLabel  •  Score: ${scan['score'] ?? 0}$breakdownText  •  Min Confidence: ${scan['confidence_score'] ?? '-'}',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: c.textSecondary,
                                              ),
                                            ),
                                          ],
                                          if (flags.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              'Flags: $flags',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: isRed
                                                    ? c.destructive
                                                    : c.warning,
                                              ),
                                            ),
                                          ],
                                        ],
                                      );
                                    },
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      CleanStatusBadge(
                                        label: status.toUpperCase(),
                                        tone: isRed
                                            ? CleanStatusTone.danger
                                            : isAmber
                                                ? CleanStatusTone.warning
                                                : CleanStatusTone.success,
                                      ),
                                      CleanButton(
                                        label: 'Inspect Sheet',
                                        variant: CleanButtonVariant.ghost,
                                        size: CleanButtonSize.compact,
                                        onPressed: () => _inspectScan(scan),
                                      ),
                                      if (isRed || isAmber)
                                        CleanButton(
                                          label: isRed
                                              ? 'Edit PIN / Assign'
                                              : 'Reassign PIN',
                                          variant: CleanButtonVariant.outline,
                                          size: CleanButtonSize.compact,
                                          onPressed: () =>
                                              _reassignStudent(scan),
                                        ),
                                      if (isRed || isAmber)
                                        CleanButton(
                                          label: 'Rescan',
                                          variant: CleanButtonVariant.outline,
                                          size: CleanButtonSize.compact,
                                          onPressed: _uploading
                                              ? null
                                              : () => _rescanReplace(scan),
                                        ),
                                      if (isRed || isAmber)
                                        CleanButton(
                                          label: 'Discard',
                                          variant:
                                              CleanButtonVariant.destructive,
                                          size: CleanButtonSize.compact,
                                          onPressed: () async {
                                            var confirmed = false;
                                            final ok =
                                                await showCleanStatefulSidePanel<
                                                    bool>(
                                              context: context,
                                              title: 'Discard OMR Scan',
                                              subtitle:
                                                  'Detected PIN: ${scan['detected_pin'] ?? 'UNREADABLE'}',
                                              builder: (ctx, setPanel) => Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Discarding removes this scanned sheet from the batch and cannot be undone.',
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
                                                          BorderRadius.circular(
                                                              AppTheme
                                                                  .radiusMd),
                                                      border: Border.all(
                                                          color: c.borderLight),
                                                    ),
                                                    child: CheckboxListTile(
                                                      value: confirmed,
                                                      onChanged: (v) =>
                                                          setPanel(() =>
                                                              confirmed =
                                                                  v ?? false),
                                                      controlAffinity:
                                                          ListTileControlAffinity
                                                              .leading,
                                                      dense: true,
                                                      title: Text(
                                                        'Confirm discarding this scan from batch review.',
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
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  CleanButton(
                                                    label: 'Cancel',
                                                    variant: CleanButtonVariant
                                                        .outline,
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                            ctx, false),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  CleanButton(
                                                    label: 'Confirm & Discard',
                                                    variant: CleanButtonVariant
                                                        .destructive,
                                                    onPressed: confirmed
                                                        ? () => Navigator.pop(
                                                            ctx, true)
                                                        : null,
                                                  ),
                                                ],
                                              ),
                                            );
                                            if (ok == true) {
                                              await ref
                                                  .read(examRepositoryProvider)
                                                  .discardOmrScan(
                                                      scan['id'].toString());
                                              _loadScans();
                                            }
                                          },
                                        ),
                                    ],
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
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (redCount > 0)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CleanSwitch(
                      value: _allowSaveMatchedOnly,
                      onChanged: (v) =>
                          setState(() => _allowSaveMatchedOnly = v),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Override unresolved red cards (save matched only)',
                      style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                    ),
                  ],
                )
              else
                const SizedBox.shrink(),
              CleanButton(
                label: 'Save Matched to Exam Marks',
                variant: CleanButtonVariant.success,
                icon: LucideIcons.checkCheck,
                isLoading: _savingMarks,
                onPressed: canSave
                    ? () async {
                        var confirmed = false;
                        final ok = await showCleanStatefulSidePanel<bool>(
                          context: context,
                          title: 'Save Matched OMR Scores',
                          subtitle: '$matchedCount matched sheet(s) ready',
                          builder: (ctx, setPanel) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'This will push all matched OMR sheet scores into Exam Marks (draft status) for this exam subject.',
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
                                    'Confirm pushing $matchedCount matched score(s) to Exam Marks.',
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
                                label: 'Confirm & Save Marks',
                                variant: CleanButtonVariant.success,
                                icon: LucideIcons.checkCheck,
                                onPressed: confirmed
                                    ? () => Navigator.pop(ctx, true)
                                    : null,
                              ),
                            ],
                          ),
                        );
                        if (ok == true) {
                          await _saveMatchedToMarks();
                        }
                      }
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
