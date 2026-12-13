import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';
import '../data/ecosystem_repository.dart';

/// Unified Academic LMS Hub:
/// Assignments & Grading, Study Materials, Syllabus Progress, Course Registration, Mentor-Mentee Hub.
class AcademicLmsHubScreen extends StatefulWidget {
  const AcademicLmsHubScreen({
    required this.isStaff,
    this.isAdmin = false,
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final bool isStaff;
  final bool isAdmin;
  final int initialTab;
  final bool standaloneSection;

  @override
  State<AcademicLmsHubScreen> createState() => _AcademicLmsHubScreenState();
}

class _AcademicLmsHubScreenState extends State<AcademicLmsHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 5, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _AssignmentsTab(isStaff: widget.isStaff),
      _StudyMaterialsTab(isStaff: widget.isStaff),
      _SyllabusProgressTab(isStaff: widget.isStaff),
      _CourseRegistrationTab(isStaff: widget.isStaff),
      _MentorMenteeTab(isStaff: widget.isStaff, isAdmin: widget.isAdmin),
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
            Tab(text: 'Assignments'),
            Tab(text: 'Study Materials'),
            Tab(text: 'Syllabus Progress'),
            Tab(text: 'Course Registration'),
            Tab(text: 'Mentor–Mentee'),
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

class _AssignmentsTab extends ConsumerStatefulWidget {
  const _AssignmentsTab({required this.isStaff});

  final bool isStaff;

  @override
  ConsumerState<_AssignmentsTab> createState() => _AssignmentsTabState();
}

class _AssignmentsTabState extends ConsumerState<_AssignmentsTab> {
  List<Map<String, dynamic>> _assignments = [];
  Map<String, Map<String, dynamic>> _mySubmissions = {};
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
      final repo = ref.read(ecosystemRepositoryProvider);
      final list = await repo.fetchAssignments(collegeId);
      final mySubs = <String, Map<String, dynamic>>{};
      if (!widget.isStaff) {
        final stuId =
            await ref.read(attendanceRepositoryProvider).fetchStudentIdForCurrentUser();
        if (stuId != null) {
          final rows = await repo.fetchMyAssignmentSubmissions(stuId);
          for (final r in rows) {
            mySubs[r['assignment_id'].toString()] = r;
          }
        }
      }
      if (mounted) {
        setState(() {
          _assignments = list;
          _mySubmissions = mySubs;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createAssignment(String collegeId) async {
    final subjects = ref.read(subjectsProvider).value ?? [];
    final sections = ref.read(sectionsProvider).value ?? [];
    final classMap = {
      for (final c in (ref.read(classesProvider).value ?? [])) c.id: c.name
    };
    if (subjects.isEmpty || sections.isEmpty) {
      CatalystToast.show(context, 'Configure subjects and sections first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var subId = subjects.first.id;
    var secId = sections.first.id;
    final titleCtrl = TextEditingController();
    final instCtrl = TextEditingController();
    final marksCtrl = TextEditingController(text: '20');
    final daysCtrl = TextEditingController(text: '7');

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Publish New Assignment',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: subId,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: subjects
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.code} - ${s.name}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => subId = v ?? subId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: secId,
              decoration: const InputDecoration(labelText: 'Section'),
              items: sections
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${classMap[s.classId] ?? ''} - ${s.name}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => secId = v ?? secId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: titleCtrl, label: 'Title *'),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: instCtrl, label: 'Instructions', maxLines: 3),
            const SizedBox(height: CatalystSpacing.s8),
            Row(
              children: [
                Expanded(
                  child: CatalystTextField(
                    controller: marksCtrl,
                    label: 'Max Marks',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s8),
                Expanded(
                  child: CatalystTextField(
                    controller: daysCtrl,
                    label: 'Due In (Days)',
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
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Publish',
          onPressed: () {
            if (titleCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    try {
      final facId = await ref
          .read(attendanceRepositoryProvider)
          .fetchFacultyIdForCurrentUser();
      await ref.read(ecosystemRepositoryProvider).createAssignment(
            collegeId: collegeId,
            subjectId: subId,
            sectionId: secId,
            facultyId: facId,
            title: titleCtrl.text,
            instructions: instCtrl.text,
            dueAt: DateTime.now()
                .add(Duration(days: int.tryParse(daysCtrl.text) ?? 7)),
            maxMarks: double.tryParse(marksCtrl.text) ?? 20,
          );
      if (mounted) {
        CatalystToast.show(context, 'Assignment published!',
            tone: CatalystToastTone.success);
        await _load();
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Failed to publish assignment: $e',
            tone: CatalystToastTone.danger);
      }
    }
  }

  Future<void> _studentSubmit(String collegeId, Map<String, dynamic> a) async {
    final textCtrl = TextEditingController();
    PlatformFile? picked;
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Submit — ${a['title']}',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CatalystTextField(
              controller: textCtrl,
              label: 'Submission Answer / Notes',
              maxLines: 4,
            ),
            const SizedBox(height: CatalystSpacing.s12),
            CatalystButton(
              label: picked == null ? 'Attach PDF / Image (optional)' : picked!.name,
              variant: CatalystButtonVariant.secondary,
              icon: LucideIcons.paperclip,
              onPressed: () async {
                final f = await FilePicker.pickFile(
                  type: FileType.custom,
                  allowedExtensions: ['pdf', 'png', 'jpg', 'docx', 'zip'],
                );
                if (f != null) setD(() => picked = f);
              },
            ),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Submit Assignment',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    final bytes = picked != null ? await picked!.readAsBytes() : null;
    await ref.read(ecosystemRepositoryProvider).submitAssignment(
          collegeId: collegeId,
          assignmentId: a['id'].toString(),
          submissionText: textCtrl.text,
          fileBytes: bytes,
          fileName: picked?.name,
        );
    if (mounted) {
      CatalystToast.show(context, 'Assignment submitted cleanly.',
          tone: CatalystToastTone.success);
    }
    _load();
  }

  Future<void> _gradeModal(Map<String, dynamic> a) async {
    final repo = ref.read(ecosystemRepositoryProvider);
    final subs = await repo.fetchAssignmentSubmissions(a['id'].toString());
    if (!mounted) return;
    await showCatalystDialog<void>(
      context: context,
      maxWidth: 680,
      title: 'Submissions — ${a['title']} (Max ${a['max_marks']})',
      content: subs.isEmpty
          ? const Text('No student submissions yet.')
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: subs.map((s) {
                  final stu = s['students'] as Map<String, dynamic>? ?? {};
                  final prof = stu['profiles'] as Map<String, dynamic>? ?? {};
                  final marksCtrl = TextEditingController(
                      text: s['marks_awarded']?.toString() ?? '');
                  final fbCtrl =
                      TextEditingController(text: s['feedback']?.toString() ?? '');
                  return Padding(
                    padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
                    child: CatalystCard(
                      padding: const EdgeInsets.all(CatalystSpacing.s12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${stu['pin_number'] ?? ''} ${prof['full_name'] ?? 'Student'}  (${s['status']})',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          if (s['submission_text'] != null &&
                              s['submission_text'].toString().isNotEmpty)
                            Text(s['submission_text'].toString()),
                          if (s['attachment_path'] != null)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                icon: const Icon(LucideIcons.download, size: 14),
                                label: const Text('Open Attachment'),
                                onPressed: () async {
                                  final u = await repo.getAssignmentSignedUrl(
                                      s['attachment_path'].toString());
                                  await launchUrl(Uri.parse(u));
                                },
                              ),
                            ),
                          const SizedBox(height: CatalystSpacing.s8),
                          Row(
                            children: [
                              SizedBox(
                                width: 110,
                                child: CatalystTextField(
                                  controller: marksCtrl,
                                  label: 'Marks',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: CatalystSpacing.s8),
                              Expanded(
                                child: CatalystTextField(
                                  controller: fbCtrl,
                                  label: 'Feedback',
                                ),
                              ),
                              const SizedBox(width: CatalystSpacing.s8),
                              CatalystButton(
                                label: 'Save',
                                size: CatalystButtonSize.compact,
                                onPressed: () async {
                                  final m = double.tryParse(marksCtrl.text);
                                  if (m == null) return;
                                  await repo.gradeAssignmentSubmission(
                                    submissionId: s['id'].toString(),
                                    marks: m,
                                    feedback: fbCtrl.text,
                                  );
                                  if (mounted) {
                                    CatalystToast.show(context, 'Graded!',
                                        tone: CatalystToastTone.success);
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
      actions: [
        CatalystButton(label: 'Close', onPressed: () => Navigator.pop(context)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Assignments & Lab Tasks',
                style: Theme.of(context).textTheme.headlineSmall),
            if (widget.isStaff)
              CatalystButton(
                label: 'New Assignment',
                icon: LucideIcons.plus,
                onPressed: () => _createAssignment(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading assignments...')
        else if (_assignments.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.fileCheck,
            title: 'No assignments posted',
            message: 'Assignments published by faculty appear here with due dates.',
          )
        else
          ..._assignments.map((a) {
            final sub = _mySubmissions[a['id'].toString()];
            final due = a['due_at']?.toString().split('T').first ?? '';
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
                        Text(a['title'].toString(),
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          '${a['subjects']?['code'] ?? ''} | Sec ${a['sections']?['name'] ?? ''} | Due $due | Max ${a['max_marks']}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      children: [
                        if (sub != null)
                          CatalystBadge(
                            label: sub['marks_awarded'] != null
                                ? 'GRADED ${sub['marks_awarded']}/${a['max_marks']}'
                                : sub['status'].toString().toUpperCase(),
                            tone: sub['marks_awarded'] != null
                                ? CatalystBadgeTone.success
                                : CatalystBadgeTone.accent,
                          ),
                        if (widget.isStaff)
                          CatalystButton(
                            label: 'Review & Grade',
                            size: CatalystButtonSize.compact,
                            onPressed: () => _gradeModal(a),
                          )
                        else
                          CatalystButton(
                            label: sub == null ? 'Submit Work' : 'Resubmit',
                            size: CatalystButtonSize.compact,
                            onPressed: () => _studentSubmit(collegeId, a),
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

class _StudyMaterialsTab extends ConsumerStatefulWidget {
  const _StudyMaterialsTab({required this.isStaff});

  final bool isStaff;

  @override
  ConsumerState<_StudyMaterialsTab> createState() => _StudyMaterialsTabState();
}

class _StudyMaterialsTabState extends ConsumerState<_StudyMaterialsTab> {
  List<Map<String, dynamic>> _items = [];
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
      final list =
          await ref.read(ecosystemRepositoryProvider).fetchStudyMaterials(collegeId);
      if (mounted) setState(() => _items = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _uploadMaterial(String collegeId) async {
    final subjects = ref.read(subjectsProvider).value ?? [];
    if (subjects.isEmpty) return;
    var subId = subjects.first.id;
    var type = 'notes';
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: '1');
    PlatformFile? picked;

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Upload Study Material / Notes',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: subId,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: subjects
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.code} - ${s.name}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => subId = v ?? subId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'Resource Type'),
              items: const [
                DropdownMenuItem(value: 'notes', child: Text('Lecture Notes')),
                DropdownMenuItem(value: 'slides', child: Text('PPT Slides')),
                DropdownMenuItem(
                    value: 'lab_manual', child: Text('Lab Manual')),
                DropdownMenuItem(
                    value: 'video_link', child: Text('Video Lecture Link')),
              ],
              onChanged: (v) => setD(() => type = v ?? 'notes'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: titleCtrl, label: 'Title *'),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: unitCtrl,
                label: 'Unit No',
                keyboardType: TextInputType.number),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: urlCtrl, label: 'External URL (optional)'),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystButton(
              label: picked == null ? 'Pick PDF / File (optional)' : picked!.name,
              variant: CatalystButtonVariant.secondary,
              onPressed: () async {
                final f = await FilePicker.pickFile(
                  type: FileType.custom,
                  allowedExtensions: ['pdf', 'ppt', 'pptx', 'png', 'jpg'],
                );
                if (f != null) setD(() => picked = f);
              },
            ),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Publish Resource',
          onPressed: () {
            if (titleCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    final bytes = picked != null ? await picked!.readAsBytes() : null;
    await ref.read(ecosystemRepositoryProvider).createStudyMaterial(
          collegeId: collegeId,
          subjectId: subId,
          title: titleCtrl.text,
          materialType: type,
          externalUrl: urlCtrl.text.trim().isEmpty ? null : urlCtrl.text,
          unitNo: int.tryParse(unitCtrl.text),
          fileBytes: bytes,
          fileName: picked?.name,
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Notes, Slides & Digital Resources',
                style: Theme.of(context).textTheme.headlineSmall),
            if (widget.isStaff)
              CatalystButton(
                label: 'Upload Resource',
                icon: LucideIcons.upload,
                onPressed: () => _uploadMaterial(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading study materials...')
        else if (_items.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.bookOpen,
            title: 'No study materials uploaded',
            message: 'Faculty lecture notes, PPTs, and lab manuals appear here.',
          )
        else
          ..._items.map((m) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m['title'].toString(),
                                style: Theme.of(context).textTheme.titleSmall),
                            Text(
                              '${m['subjects']?['code'] ?? ''} | ${m['material_type']} | Unit ${m['unit_no'] ?? '-'}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      CatalystButton(
                        label: 'Open',
                        size: CatalystButtonSize.compact,
                        onPressed: () async {
                          if (m['storage_path'] != null) {
                            final url = await ref
                                .read(ecosystemRepositoryProvider)
                                .getStudyMaterialSignedUrl(
                                    m['storage_path'].toString());
                            await launchUrl(Uri.parse(url));
                          } else if (m['external_url'] != null) {
                            await launchUrl(
                                Uri.parse(m['external_url'].toString()));
                          }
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

class _SyllabusProgressTab extends ConsumerStatefulWidget {
  const _SyllabusProgressTab({required this.isStaff});

  final bool isStaff;

  @override
  ConsumerState<_SyllabusProgressTab> createState() =>
      _SyllabusProgressTabState();
}

class _SyllabusProgressTabState extends ConsumerState<_SyllabusProgressTab> {
  List<Map<String, dynamic>> _rows = [];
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
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchSyllabusProgress(collegeId);
      if (mounted) setState(() => _rows = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateDialog(String collegeId) async {
    final assigns = ref.read(teachingAssignmentsProvider).value ?? [];
    if (assigns.isEmpty) {
      CatalystToast.show(context, 'Create a teaching assignment first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var assign = assigns.first;
    var units = await ref
        .read(academicRepositoryProvider)
        .fetchSyllabusUnits(assign['subject_id'].toString());
    if (!mounted) return;
    var unitId = units.firstOrNull?['id']?.toString();
    var status = 'in_progress';
    final hrsCtrl = TextEditingController(text: '4');
    final topicCtrl = TextEditingController();

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Update Lesson / Syllabus Coverage',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: assign['id'].toString(),
              decoration:
                  const InputDecoration(labelText: 'Teaching Assignment'),
              items: assigns
                  .map((a) => DropdownMenuItem(
                        value: a['id'].toString(),
                        child: Text(
                            '${a['subjects']?['code'] ?? ''} - Sec ${a['sections']?['name'] ?? ''}'),
                      ))
                  .toList(),
              onChanged: (v) async {
                final found =
                    assigns.where((a) => a['id'].toString() == v).firstOrNull;
                if (found != null) {
                  assign = found;
                  units = await ref
                      .read(academicRepositoryProvider)
                      .fetchSyllabusUnits(found['subject_id'].toString());
                  setD(() => unitId = units.firstOrNull?['id']?.toString());
                }
              },
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: unitId,
              decoration: const InputDecoration(labelText: 'Syllabus Unit'),
              items: units
                  .map((u) => DropdownMenuItem(
                        value: u['id'].toString(),
                        child: Text('Unit ${u['unit_number']}: ${u['title']}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => unitId = v),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem(
                    value: 'not_started', child: Text('Not Started')),
                DropdownMenuItem(
                    value: 'in_progress', child: Text('In Progress')),
                DropdownMenuItem(value: 'completed', child: Text('Completed')),
              ],
              onChanged: (v) => setD(() => status = v ?? 'in_progress'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: hrsCtrl,
                label: 'Completed Hours',
                keyboardType: TextInputType.number),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: topicCtrl, label: 'Last Covered Topic'),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Save Progress',
          onPressed: () {
            if (unitId == null) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true || unitId == null) return;
    await ref.read(ecosystemRepositoryProvider).upsertSyllabusProgress(
          collegeId: collegeId,
          teachingAssignmentId: assign['id'].toString(),
          syllabusUnitId: unitId!,
          status: status,
          completedHours: double.tryParse(hrsCtrl.text) ?? 0,
          lastTopic: topicCtrl.text,
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Lesson Plan & Syllabus Coverage',
                style: Theme.of(context).textTheme.headlineSmall),
            if (widget.isStaff)
              CatalystButton(
                label: 'Update Coverage',
                icon: LucideIcons.listChecks,
                onPressed: () => _updateDialog(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading syllabus progress...')
        else if (_rows.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.bookMarked,
            title: 'No syllabus units tracked yet',
            message: 'Faculty can update unit-by-unit teaching progress here.',
          )
        else
          ..._rows.map((r) {
            final unit = r['syllabus_units'] as Map<String, dynamic>? ?? {};
            final ta = r['teaching_assignments'] as Map<String, dynamic>? ?? {};
            final st = r['status']?.toString() ?? 'not_started';
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
              child: CatalystCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${ta['subjects']?['code'] ?? unit['subjects']?['code'] ?? ''} — Unit ${unit['unit_number'] ?? ''}: ${unit['title'] ?? ''}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            'Section: ${ta['sections']?['name'] ?? '-'}  |  Hours: ${r['completed_hours']}  |  Topic: ${r['last_covered_topic'] ?? '-'}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    CatalystBadge(
                      label: st.replaceAll('_', ' ').toUpperCase(),
                      tone: st == 'completed'
                          ? CatalystBadgeTone.success
                          : st == 'in_progress'
                              ? CatalystBadgeTone.warning
                              : CatalystBadgeTone.neutral,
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

class _CourseRegistrationTab extends ConsumerStatefulWidget {
  const _CourseRegistrationTab({required this.isStaff});

  final bool isStaff;

  @override
  ConsumerState<_CourseRegistrationTab> createState() =>
      _CourseRegistrationTabState();
}

class _CourseRegistrationTabState
    extends ConsumerState<_CourseRegistrationTab> {
  List<Map<String, dynamic>> _regs = [];
  String? _studentId;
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
      String? stuId;
      if (!widget.isStaff) {
        stuId = await ref
            .read(attendanceRepositoryProvider)
            .fetchStudentIdForCurrentUser();
      }
      _studentId = stuId;
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchCourseRegistrations(collegeId, studentId: stuId);
      if (mounted) setState(() => _regs = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _registerDialog(String collegeId) async {
    if (_studentId == null) return;
    final terms = ref.read(termsProvider).value ?? [];
    final subjects = ref.read(subjectsProvider).value ?? [];
    if (terms.isEmpty || subjects.isEmpty) return;
    var termId =
        terms.where((t) => t.isCurrent).firstOrNull?.id ?? terms.first.id;
    var subId = subjects.first.id;
    var regType = 'elective';

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Semester Course / Elective Registration',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: termId,
              decoration: const InputDecoration(labelText: 'Term'),
              items: terms
                  .map((t) => DropdownMenuItem(value: t.id, child: Text(t.name)))
                  .toList(),
              onChanged: (v) => setD(() => termId = v ?? termId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: subId,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: subjects
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.code} - ${s.name} (${s.credits} cr)'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => subId = v ?? subId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: regType,
              decoration: const InputDecoration(labelText: 'Registration Type'),
              items: const [
                DropdownMenuItem(value: 'core', child: Text('Core Subject')),
                DropdownMenuItem(
                    value: 'elective', child: Text('Professional Elective')),
                DropdownMenuItem(
                    value: 'open_elective', child: Text('Open Elective')),
                DropdownMenuItem(value: 'audit', child: Text('Audit Course')),
              ],
              onChanged: (v) => setD(() => regType = v ?? 'elective'),
            ),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Register Course',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).registerStudentCourse(
          collegeId: collegeId,
          studentId: _studentId!,
          termId: termId,
          subjectId: subId,
          registrationType: regType,
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Course & Elective Registration',
                style: Theme.of(context).textTheme.headlineSmall),
            if (!widget.isStaff)
              CatalystButton(
                label: 'Register Course',
                icon: LucideIcons.plus,
                onPressed: () => _registerDialog(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading registrations...')
        else if (_regs.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.bookCheck,
            title: 'No course registrations yet',
            message: 'Select electives or core courses for the active semester.',
          )
        else
          ..._regs.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${r['subjects']?['code'] ?? ''} — ${r['subjects']?['name'] ?? ''}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              '${r['students']?['pin_number'] ?? ''} ${r['students']?['profiles']?['full_name'] ?? ''} | ${r['terms']?['name'] ?? ''} | ${r['registration_type']}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Wrap(
                        spacing: CatalystSpacing.s8,
                        children: [
                          CatalystBadge(
                            label: r['status'].toString().toUpperCase(),
                            tone: r['status'] == 'approved'
                                ? CatalystBadgeTone.success
                                : CatalystBadgeTone.accent,
                          ),
                          if (widget.isStaff && r['status'] == 'registered')
                            CatalystButton(
                              label: 'Approve',
                              size: CatalystButtonSize.compact,
                              onPressed: () async {
                                await ref
                                    .read(ecosystemRepositoryProvider)
                                    .approveCourseRegistration(
                                        r['id'].toString(), 'approved');
                                _load();
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }
}

class _MentorMenteeTab extends ConsumerStatefulWidget {
  const _MentorMenteeTab({required this.isStaff, required this.isAdmin});

  final bool isStaff;
  final bool isAdmin;

  @override
  ConsumerState<_MentorMenteeTab> createState() => _MentorMenteeTabState();
}

class _MentorMenteeTabState extends ConsumerState<_MentorMenteeTab> {
  List<Map<String, dynamic>> _groups = [];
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
      final list =
          await ref.read(ecosystemRepositoryProvider).fetchMentorGroups(collegeId);
      if (mounted) setState(() => _groups = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _assignMentorDialog(String collegeId) async {
    final faculty = ref.read(facultyListProvider).value ?? [];
    final students = ref.read(studentsListProvider).value ?? [];
    if (faculty.isEmpty || students.isEmpty) return;
    var facId = faculty.first.id;
    var stuId = students.first.id;

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Assign Faculty Mentor',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: facId,
              decoration: const InputDecoration(labelText: 'Faculty Mentor'),
              items: faculty
                  .map((f) => DropdownMenuItem(
                        value: f.id,
                        child: Text(
                            '${f.employeeId} — ${f.profiles?['full_name'] ?? 'Faculty'}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => facId = v ?? facId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: stuId,
              decoration: const InputDecoration(labelText: 'Mentee Student'),
              items: students
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(
                            '${s.pinNumber} — ${s.profiles?['full_name'] ?? 'Student'}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => stuId = v ?? stuId),
            ),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Assign',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).assignMentor(
          collegeId: collegeId,
          facultyId: facId,
          studentId: stuId,
        );
    _load();
  }

  Future<void> _logMeeting(String collegeId, Map<String, dynamic> grp) async {
    final summaryCtrl = TextEditingController();
    final actionCtrl = TextEditingController();
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Log Counselling Meeting',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CatalystTextField(
              controller: summaryCtrl, label: 'Discussion Summary *', maxLines: 3),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: actionCtrl, label: 'Action Items'),
        ],
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Save Log',
          onPressed: () {
            if (summaryCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).logMentorMeeting(
          collegeId: collegeId,
          mentorGroupId: grp['id'].toString(),
          summary: summaryCtrl.text,
          actionItems: actionCtrl.text,
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Academic Mentor–Mentee System',
                style: Theme.of(context).textTheme.headlineSmall),
            if (widget.isAdmin)
              CatalystButton(
                label: 'Assign Mentor',
                icon: LucideIcons.userCheck,
                onPressed: () => _assignMentorDialog(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading mentor details...')
        else if (_groups.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.heartHandshake,
            title: 'No mentor mappings yet',
            message: 'College Admin assigns faculty mentors to student batches.',
          )
        else
          ..._groups.map((g) {
            final meetings = (g['mentor_meetings'] as List? ?? []);
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
              child: CatalystCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Mentor: ${g['faculty']?['profiles']?['full_name'] ?? '-'}  ->  Mentee: ${g['students']?['pin_number'] ?? ''} ${g['students']?['profiles']?['full_name'] ?? ''}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        if (widget.isStaff)
                          CatalystButton(
                            label: 'Log Meeting',
                            size: CatalystButtonSize.compact,
                            onPressed: () => _logMeeting(collegeId, g),
                          ),
                      ],
                    ),
                    if (meetings.isNotEmpty) ...[
                      const Divider(height: CatalystSpacing.s16),
                      ...meetings.take(3).map((m) => Text(
                            '• ${m['meeting_date']}: ${m['summary']} (Action: ${m['action_items'] ?? '-'})',
                            style: Theme.of(context).textTheme.bodySmall,
                          )),
                    ],
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
