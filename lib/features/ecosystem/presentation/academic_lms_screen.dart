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
    final c = context.clean;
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
              Tab(text: 'Assignments'),
              Tab(text: 'Study Materials'),
              Tab(text: 'Syllabus Progress'),
              Tab(text: 'Course Registration'),
              Tab(text: 'Mentor–Mentee'),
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

class _AssignmentsTab extends ConsumerStatefulWidget {
  const _AssignmentsTab({required this.isStaff});

  final bool isStaff;

  @override
  ConsumerState<_AssignmentsTab> createState() => _AssignmentsTabState();
}

class _AssignmentsTabState extends ConsumerState<_AssignmentsTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _assignments = [];
  Map<String, Map<String, dynamic>> _mySubmissions = {};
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
      final repo = ref.read(ecosystemRepositoryProvider);
      final list = await repo.fetchAssignments(collegeId);
      final mySubs = <String, Map<String, dynamic>>{};
      if (!widget.isStaff) {
        final stuId = await ref
            .read(attendanceRepositoryProvider)
            .fetchStudentIdForCurrentUser();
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
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createAssignmentPanel(String collegeId) async {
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
    var dueAt = DateTime.now().add(const Duration(days: 7));
    final titleCtrl = TextEditingController();
    final instCtrl = TextEditingController();
    final marksCtrl = TextEditingController(text: '20');
    var confirmed = false;
    var saving = false;

    String fmtDue(DateTime d) {
      final iso = d.toIso8601String();
      return '${iso.split('T').first} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    }

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Publish New Assignment',
      subtitle: 'Assign coursework, lab task, or problem set to a section',
      width: 480,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Subject',
            value: subId,
            expandTrigger: true,
            options: subjects
                .map((s) => CleanDropdownOption<String>(
                      value: s.id,
                      label: '${s.code} - ${s.name}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => subId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Target Section',
            value: secId,
            expandTrigger: true,
            options: sections
                .map((s) => CleanDropdownOption<String>(
                      value: s.id,
                      label: '${classMap[s.classId] ?? ''} - ${s.name}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => secId = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: titleCtrl,
            label: 'Assignment Title *',
            hint: 'e.g., Unit 3 Sorting Algorithms Lab',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: instCtrl,
            label: 'Instructions',
            minLines: 3,
            maxLines: 5,
            hint: 'Submission rules, format, and rubric notes...',
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: 130,
                child: CatalystTextField(
                  controller: marksCtrl,
                  label: 'Max Marks',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Submission Deadline',
                      style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                            color: ctx.clean.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 6),
                    CleanButton(
                      label: fmtDue(dueAt),
                      icon: LucideIcons.calendarClock,
                      variant: CleanButtonVariant.outline,
                      fullWidth: true,
                      onPressed: () async {
                        final picked = await showCleanDateTimePanel(
                          context: ctx,
                          initialDateTime: dueAt,
                          title: 'Select Due Date & Time',
                          subtitle: 'Choose the deadline for student submissions',
                          includeTime: true,
                          allowPastDates: false,
                          applyLabel: 'Set Deadline',
                        );
                        if (picked != null) setD(() => dueAt = picked);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm publishing this assignment to students in the chosen section.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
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
              label: 'Confirm & Publish',
              icon: LucideIcons.check,
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        final facId = await ref
                            .read(attendanceRepositoryProvider)
                            .fetchFacultyIdForCurrentUser();
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createAssignment(
                              collegeId: collegeId,
                              subjectId: subId,
                              sectionId: secId,
                              facultyId: facId,
                              title: titleCtrl.text.trim(),
                              instructions: instCtrl.text.trim(),
                              dueAt: dueAt,
                              maxMarks: double.tryParse(marksCtrl.text) ?? 20,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Assignment published!',
                            tone: CatalystToastTone.success,
                          );
                          await _load();
                        }
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Failed to publish assignment: $e',
                            tone: CatalystToastTone.danger,
                          );
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    titleCtrl.dispose();
    instCtrl.dispose();
    marksCtrl.dispose();
  }

  Future<void> _studentSubmitPanel(
      String collegeId, Map<String, dynamic> a) async {
    final textCtrl = TextEditingController();
    PlatformFile? picked;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Submit Assignment',
      subtitle: a['title']?.toString() ?? '',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if ((a['instructions'] ?? '').toString().isNotEmpty) ...[
            CleanCard(
              padding: const EdgeInsets.all(14),
              child: Text(
                a['instructions'].toString(),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 16),
          ],
          CatalystTextField(
            controller: textCtrl,
            label: 'Submission Answer / Notes',
            minLines: 4,
            maxLines: 6,
            hint: 'Enter your solution notes or summary...',
          ),
          const SizedBox(height: 14),
          CleanButton(
            label: picked == null ? 'Attach PDF / Image (optional)' : picked!.name,
            variant: CleanButtonVariant.outline,
            icon: LucideIcons.paperclip,
            fullWidth: true,
            onPressed: saving
                ? null
                : () async {
                    final f = await FilePicker.pickFile(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'png', 'jpg', 'docx', 'zip'],
                    );
                    if (f != null) setD(() => picked = f);
                  },
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm submitting this assignment response for grading.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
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
            label: 'Confirm & Submit',
            icon: LucideIcons.send,
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      final bytes =
                          picked != null ? await picked!.readAsBytes() : null;
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .submitAssignment(
                            collegeId: collegeId,
                            assignmentId: a['id'].toString(),
                            submissionText: textCtrl.text.trim(),
                            fileBytes: bytes,
                            fileName: picked?.name,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Assignment submitted cleanly.',
                          tone: CatalystToastTone.success,
                        );
                      }
                      _load();
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          e.toString(),
                          tone: CatalystToastTone.danger,
                        );
                      }
                    }
                  },
          ),
        ],
      ),
    );
    textCtrl.dispose();
  }

  Future<void> _gradePanel(Map<String, dynamic> a) async {
    final repo = ref.read(ecosystemRepositoryProvider);
    final subs = await repo.fetchAssignmentSubmissions(a['id'].toString());
    if (!mounted) return;

    final marksCtrls = <String, TextEditingController>{};
    final fbCtrls = <String, TextEditingController>{};
    String? savingId;

    for (final s in subs) {
      final id = s['id'].toString();
      marksCtrls[id] =
          TextEditingController(text: s['marks_awarded']?.toString() ?? '');
      fbCtrls[id] = TextEditingController(text: s['feedback']?.toString() ?? '');
    }

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Submissions & Grading',
      subtitle: '${a['title']} (Max ${a['max_marks']} marks)',
      width: 580,
      builder: (ctx, setD) {
        if (subs.isEmpty) {
          return const CatalystEmptyState(
            icon: LucideIcons.inbox,
            title: 'No Submissions Yet',
            message: 'Student submissions for this assignment appear here.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: subs.map((s) {
            final id = s['id'].toString();
            final stu = s['students'] as Map<String, dynamic>? ?? {};
            final prof = stu['profiles'] as Map<String, dynamic>? ?? {};
            final isSavingRow = savingId == id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CleanCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${stu['pin_number'] ?? ''} ${prof['full_name'] ?? 'Student'}',
                            style: Theme.of(ctx).textTheme.titleSmall,
                          ),
                        ),
                        CleanStatusBadge(
                          label: s['status'].toString().toUpperCase(),
                          tone: s['marks_awarded'] != null
                              ? CleanStatusTone.success
                              : CleanStatusTone.blue,
                        ),
                      ],
                    ),
                    if (s['submission_text'] != null &&
                        s['submission_text'].toString().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        s['submission_text'].toString(),
                        style: Theme.of(ctx).textTheme.bodySmall,
                      ),
                    ],
                    if (s['attachment_path'] != null) ...[
                      const SizedBox(height: 8),
                      CleanButton(
                        label: 'Open Attachment',
                        icon: LucideIcons.download,
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        onPressed: () async {
                          try {
                            final u = await repo.getAssignmentSignedUrl(
                                s['attachment_path'].toString());
                            await launchUrl(Uri.parse(u));
                          } catch (e) {
                            if (mounted) {
                              CatalystToast.show(context, '$e',
                                  tone: CatalystToastTone.danger);
                            }
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: 96,
                          child: CatalystTextField(
                            controller: marksCtrls[id],
                            label: 'Marks',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CatalystTextField(
                            controller: fbCtrls[id],
                            label: 'Feedback',
                          ),
                        ),
                        const SizedBox(width: 8),
                        CleanButton(
                          label: 'Save',
                          size: CleanButtonSize.compact,
                          isLoading: isSavingRow,
                          onPressed: savingId != null
                              ? null
                              : () async {
                                  final m =
                                      double.tryParse(marksCtrls[id]!.text);
                                  if (m == null) {
                                    CatalystToast.show(
                                      ctx,
                                      'Enter a numeric mark first.',
                                      tone: CatalystToastTone.warning,
                                    );
                                    return;
                                  }
                                  setD(() => savingId = id);
                                  try {
                                    await repo.gradeAssignmentSubmission(
                                      submissionId: id,
                                      marks: m,
                                      feedback: fbCtrls[id]!.text.trim(),
                                    );
                                    s['marks_awarded'] = m;
                                    s['status'] = 'graded';
                                    setD(() => savingId = null);
                                    if (mounted) {
                                      CatalystToast.show(
                                        context,
                                        'Grade saved.',
                                        tone: CatalystToastTone.success,
                                      );
                                    }
                                  } catch (e) {
                                    setD(() => savingId = null);
                                    if (mounted) {
                                      CatalystToast.show(
                                        context,
                                        e.toString(),
                                        tone: CatalystToastTone.danger,
                                      );
                                    }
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
        );
      },
      footerBuilder: (ctx, _) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Done',
            variant: CleanButtonVariant.outline,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );

    for (final c in marksCtrls.values) {
      c.dispose();
    }
    for (final c in fbCtrls.values) {
      c.dispose();
    }
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _assignments;
    return _assignments.where((a) {
      final title = (a['title'] ?? '').toString().toLowerCase();
      final sub = (a['subjects']?['code'] ?? '').toString().toLowerCase();
      final sec = (a['sections']?['name'] ?? '').toString().toLowerCase();
      return title.contains(q) || sub.contains(q) || sec.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final filtered = _filtered;

    final showFilters =
        _assignments.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Assignments & Lab Tasks',
              subtitle: widget.isStaff
                  ? 'Publish coursework, review student submissions, and record marks'
                  : 'View course assignments, upload solutions, and track scores',
              trailing: widget.isStaff
                  ? CleanButton(
                      label: 'New Assignment',
                      icon: LucideIcons.plus,
                      size: CleanButtonSize.compact,
                      onPressed: () => _createAssignmentPanel(collegeId),
                    )
                  : null,
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ShadSkeleton(height: 160),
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
                                        'Search assignment title, subject code, or section...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: filtered,
                      embedded: true,
                      emptyTitle: 'No Assignments Posted',
                      emptyMessage:
                          'Assignments published by faculty appear here with due dates.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Assignment',
                          sortValue: (a) => (a['title'] ?? '').toString(),
                          cellBuilder: (_, a) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                a['title'].toString(),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                '${a['subjects']?['code'] ?? '—'}  •  Sec ${a['sections']?['name'] ?? '—'}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Due Date',
                          sortValue: (a) => (a['due_at'] ?? '').toString(),
                          cellBuilder: (_, a) => Text(
                            a['due_at']?.toString().split('T').first ?? '—',
                            style: TextStyle(
                              color: c.textSecondary,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Max Marks',
                          numeric: true,
                          sortValue: (a) =>
                              num.tryParse('${a['max_marks'] ?? 0}') ?? 0,
                          cellBuilder: (_, a) => Text(
                            '${a['max_marks'] ?? '-'}',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        if (!widget.isStaff)
                          CatalystColumn<Map<String, dynamic>>(
                            label: 'My Status',
                            cellBuilder: (_, a) {
                              final sub = _mySubmissions[a['id'].toString()];
                              if (sub == null) {
                                return const CleanStatusBadge(
                                  label: 'PENDING',
                                  tone: CleanStatusTone.warning,
                                );
                              }
                              return CleanStatusBadge(
                                label: sub['marks_awarded'] != null
                                    ? 'GRADED ${sub['marks_awarded']}/${a['max_marks']}'
                                    : sub['status'].toString().toUpperCase(),
                                tone: sub['marks_awarded'] != null
                                    ? CleanStatusTone.success
                                    : CleanStatusTone.blue,
                              );
                            },
                          ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, a) {
                            final sub = _mySubmissions[a['id'].toString()];
                            return widget.isStaff
                                ? CleanButton(
                                    label: 'Review & Grade',
                                    variant: CleanButtonVariant.outline,
                                    size: CleanButtonSize.compact,
                                    onPressed: () => _gradePanel(a),
                                  )
                                : CleanButton(
                                    label: sub == null
                                        ? 'Submit Work'
                                        : 'Resubmit',
                                    size: CleanButtonSize.compact,
                                    onPressed: () =>
                                        _studentSubmitPanel(collegeId, a),
                                  );
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, a) {
                        final sub = _mySubmissions[a['id'].toString()];
                        final due =
                            a['due_at']?.toString().split('T').first ?? '—';
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a['title'].toString(),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${a['subjects']?['code'] ?? ''} • Sec ${a['sections']?['name'] ?? ''} • Due $due • Max ${a['max_marks']}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  if (sub != null)
                                    CleanStatusBadge(
                                      label: sub['marks_awarded'] != null
                                          ? 'GRADED ${sub['marks_awarded']}/${a['max_marks']}'
                                          : sub['status']
                                              .toString()
                                              .toUpperCase(),
                                      tone: sub['marks_awarded'] != null
                                          ? CleanStatusTone.success
                                          : CleanStatusTone.blue,
                                    )
                                  else
                                    const SizedBox.shrink(),
                                  widget.isStaff
                                      ? CleanButton(
                                          label: 'Review & Grade',
                                          variant: CleanButtonVariant.outline,
                                          size: CleanButtonSize.compact,
                                          onPressed: () => _gradePanel(a),
                                        )
                                      : CleanButton(
                                          label: sub == null
                                              ? 'Submit Work'
                                              : 'Resubmit',
                                          size: CleanButtonSize.compact,
                                          onPressed: () =>
                                              _studentSubmitPanel(collegeId, a),
                                        ),
                                ],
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
      ),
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
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;
  String _typeFilter = 'all';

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
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchStudyMaterials(collegeId);
      if (mounted) setState(() => _items = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _uploadMaterialPanel(String collegeId) async {
    final subjects = ref.read(subjectsProvider).value ?? [];
    if (subjects.isEmpty) {
      CatalystToast.show(context, 'Configure subjects first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var subId = subjects.first.id;
    var type = 'notes';
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: '1');
    PlatformFile? picked;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Upload Study Material',
      subtitle: 'Publish lecture notes, slides, manuals, or video links',
      width: 480,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Subject',
            value: subId,
            expandTrigger: true,
            options: subjects
                .map((s) => CleanDropdownOption<String>(
                      value: s.id,
                      label: '${s.code} - ${s.name}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => subId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Resource Type',
            value: type,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'notes', label: 'Lecture Notes'),
              CleanDropdownOption(value: 'slides', label: 'PPT Slides'),
              CleanDropdownOption(value: 'lab_manual', label: 'Lab Manual'),
              CleanDropdownOption(
                  value: 'video_link', label: 'Video Lecture Link'),
            ],
            onChanged: (v) => setD(() => type = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: titleCtrl,
            label: 'Resource Title *',
            hint: 'e.g., Dynamic Programming Unit 3 Slides',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 110,
                child: CatalystTextField(
                  controller: unitCtrl,
                  label: 'Unit No',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CatalystTextField(
                  controller: urlCtrl,
                  label: 'External URL (optional)',
                  hint: 'https://...',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          CleanButton(
            label:
                picked == null ? 'Pick PDF / PPT / Image (optional)' : picked!.name,
            variant: CleanButtonVariant.outline,
            icon: LucideIcons.upload,
            fullWidth: true,
            onPressed: saving
                ? null
                : () async {
                    final f = await FilePicker.pickFile(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'ppt', 'pptx', 'png', 'jpg'],
                    );
                    if (f != null) setD(() => picked = f);
                  },
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm publishing this study resource for enrolled students.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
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
              label: 'Publish Resource',
              icon: LucideIcons.check,
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        final bytes =
                            picked != null ? await picked!.readAsBytes() : null;
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createStudyMaterial(
                              collegeId: collegeId,
                              subjectId: subId,
                              title: titleCtrl.text.trim(),
                              materialType: type,
                              externalUrl: urlCtrl.text.trim().isEmpty
                                  ? null
                                  : urlCtrl.text.trim(),
                              unitNo: int.tryParse(unitCtrl.text),
                              fileBytes: bytes,
                              fileName: picked?.name,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Study material published.',
                            tone: CatalystToastTone.success,
                          );
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            e.toString(),
                            tone: CatalystToastTone.danger,
                          );
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    titleCtrl.dispose();
    urlCtrl.dispose();
    unitCtrl.dispose();
  }

  Future<void> _openMaterial(Map<String, dynamic> m) async {
    try {
      if (m['storage_path'] != null) {
        final url = await ref
            .read(ecosystemRepositoryProvider)
            .getStudyMaterialSignedUrl(m['storage_path'].toString());
        await launchUrl(Uri.parse(url));
      } else if (m['external_url'] != null) {
        await launchUrl(Uri.parse(m['external_url'].toString()));
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, '$e', tone: CatalystToastTone.danger);
      }
    }
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _items.where((m) {
      final type = (m['material_type'] ?? '').toString();
      if (_typeFilter != 'all' && type != _typeFilter) return false;
      if (q.isEmpty) return true;
      final title = (m['title'] ?? '').toString().toLowerCase();
      final sub = (m['subjects']?['code'] ?? '').toString().toLowerCase();
      return title.contains(q) || sub.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final filtered = _filtered;

    final showFilters = _items.isNotEmpty ||
        _searchCtrl.text.isNotEmpty ||
        _typeFilter != 'all';

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Notes, Slides & Digital Resources',
              subtitle:
                  'Unit-wise lecture notes, presentation slides, lab manuals, and links',
              trailing: widget.isStaff
                  ? CleanButton(
                      label: 'Upload Resource',
                      icon: LucideIcons.upload,
                      size: CleanButtonSize.compact,
                      onPressed: () => _uploadMaterialPanel(collegeId),
                    )
                  : null,
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ShadSkeleton(height: 160),
                    )
                  : _error != null
                      ? CatalystErrorState(message: _error!, onRetry: _load)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (showFilters) ...[
                              LayoutBuilder(
                                builder: (_, box) {
                                  final compact = box.maxWidth < 600;
                                  final search = CleanSearchInput(
                                    height: 36,
                                    controller: _searchCtrl,
                                    hint:
                                        'Search material title or subject code...',
                                    onChanged: (_) => setState(() {}),
                                  );
                                  final filter = CleanDropdown<String>(
                                    value: _typeFilter,
                                    height: 36,
                                    expandTrigger: compact,
                                    options: const [
                                      CleanDropdownOption(
                                          value: 'all', label: 'All Formats'),
                                      CleanDropdownOption(
                                          value: 'notes',
                                          label: 'Lecture Notes'),
                                      CleanDropdownOption(
                                          value: 'slides', label: 'PPT Slides'),
                                      CleanDropdownOption(
                                          value: 'lab_manual',
                                          label: 'Lab Manual'),
                                      CleanDropdownOption(
                                          value: 'video_link',
                                          label: 'Video Link'),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _typeFilter = v),
                                  );
                                  if (compact) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        search,
                                        const SizedBox(height: 10),
                                        filter,
                                      ],
                                    );
                                  }
                                  return Row(
                                    children: [
                                      SizedBox(width: 280, child: search),
                                      const SizedBox(width: 10),
                                      SizedBox(width: 165, child: filter),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: filtered,
                      embedded: true,
                      emptyTitle: 'No Study Materials Uploaded',
                      emptyMessage:
                          'Faculty lecture notes, PPTs, and lab manuals appear here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Resource Title',
                          sortValue: (m) => (m['title'] ?? '').toString(),
                          cellBuilder: (_, m) => Text(
                            m['title'].toString(),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject',
                          cellBuilder: (_, m) => Text(
                            m['subjects']?['code']?.toString() ?? '—',
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Format',
                          cellBuilder: (_, m) => CleanStatusBadge(
                            label: (m['material_type'] ?? 'notes')
                                .toString()
                                .replaceAll('_', ' ')
                                .toUpperCase(),
                            tone: CleanStatusTone.blue,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Unit',
                          numeric: true,
                          cellBuilder: (_, m) => Text(
                            'Unit ${m['unit_no'] ?? '-'}',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, m) => CleanButton(
                            label: 'Open',
                            icon: LucideIcons.externalLink,
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () => _openMaterial(m),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, m) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m['title'].toString(),
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${m['subjects']?['code'] ?? ''} • ${m['material_type']} • Unit ${m['unit_no'] ?? '-'}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            CleanButton(
                              label: 'Open',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              onPressed: () => _openMaterial(m),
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
      ),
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
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String? _error;
  String _statusFilter = 'all';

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
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchSyllabusProgress(collegeId);
      if (mounted) setState(() => _rows = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updatePanel(String collegeId) async {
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
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Update Syllabus Coverage',
      subtitle: 'Record unit-level lesson plan hours and completed topics',
      width: 480,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Teaching Assignment',
            value: assign['id'].toString(),
            expandTrigger: true,
            options: assigns
                .map((a) => CleanDropdownOption<String>(
                      value: a['id'].toString(),
                      label:
                          '${a['subjects']?['code'] ?? ''} - Sec ${a['sections']?['name'] ?? ''}',
                    ))
                .toList(),
            onChanged: (v) async {
              final found =
                  assigns.where((a) => a['id'].toString() == v).firstOrNull;
              if (found != null) {
                assign = found;
                final fetchedUnits = await ref
                    .read(academicRepositoryProvider)
                    .fetchSyllabusUnits(found['subject_id'].toString());
                setD(() {
                  units = fetchedUnits;
                  unitId = units.firstOrNull?['id']?.toString();
                });
              }
            },
          ),
          const SizedBox(height: 16),
          if (units.isEmpty)
            CleanCard(
              padding: const EdgeInsets.all(14),
              accentBorderColor: ctx.clean.warningBorder,
              child: Text(
                'No syllabus units defined for this subject yet. Add units in Academics Config first.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            )
          else
            CleanDropdown<String>(
              label: 'Syllabus Unit',
              value: unitId ?? units.first['id'].toString(),
              expandTrigger: true,
              options: units
                  .map((u) => CleanDropdownOption<String>(
                        value: u['id'].toString(),
                        label: 'Unit ${u['unit_number']}: ${u['title']}',
                      ))
                  .toList(),
              onChanged: (v) => setD(() => unitId = v),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CleanDropdown<String>(
                  label: 'Coverage Status',
                  value: status,
                  expandTrigger: true,
                  options: const [
                    CleanDropdownOption(
                        value: 'not_started', label: 'Not Started'),
                    CleanDropdownOption(
                        value: 'in_progress', label: 'In Progress'),
                    CleanDropdownOption(value: 'completed', label: 'Completed'),
                  ],
                  onChanged: (v) => setD(() => status = v),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 130,
                child: CatalystTextField(
                  controller: hrsCtrl,
                  label: 'Completed Hrs',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: topicCtrl,
            label: 'Last Covered Topic',
            hint: 'e.g., Dijkstra Shortest Path Algorithm',
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm updating syllabus coverage metrics for this unit.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = unitId != null && confirmed && !saving;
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
              label: 'Save Progress',
              icon: LucideIcons.check,
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .upsertSyllabusProgress(
                              collegeId: collegeId,
                              teachingAssignmentId: assign['id'].toString(),
                              syllabusUnitId: unitId!,
                              status: status,
                              completedHours: double.tryParse(hrsCtrl.text) ?? 0,
                              lastTopic: topicCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Syllabus progress updated.',
                            tone: CatalystToastTone.success,
                          );
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            e.toString(),
                            tone: CatalystToastTone.danger,
                          );
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    hrsCtrl.dispose();
    topicCtrl.dispose();
  }

  CleanStatusTone _statusTone(String st) => switch (st) {
        'completed' => CleanStatusTone.success,
        'in_progress' => CleanStatusTone.warning,
        _ => CleanStatusTone.neutral,
      };

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _rows.where((r) {
      final st = (r['status'] ?? 'not_started').toString();
      if (_statusFilter != 'all' && st != _statusFilter) return false;
      if (q.isEmpty) return true;
      final unit = r['syllabus_units'] as Map<String, dynamic>? ?? {};
      final ta = r['teaching_assignments'] as Map<String, dynamic>? ?? {};
      final code = (ta['subjects']?['code'] ?? unit['subjects']?['code'] ?? '')
          .toString()
          .toLowerCase();
      final title = (unit['title'] ?? '').toString().toLowerCase();
      final topic = (r['last_covered_topic'] ?? '').toString().toLowerCase();
      return code.contains(q) || title.contains(q) || topic.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final filtered = _filtered;

    final showFilters = _rows.isNotEmpty ||
        _searchCtrl.text.isNotEmpty ||
        _statusFilter != 'all';

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Lesson Plan & Syllabus Coverage',
              subtitle:
                  'Track unit completion hours, covered topics, and syllabus pacing',
              trailing: widget.isStaff
                  ? CleanButton(
                      label: 'Update Coverage',
                      icon: LucideIcons.listChecks,
                      size: CleanButtonSize.compact,
                      onPressed: () => _updatePanel(collegeId),
                    )
                  : null,
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ShadSkeleton(height: 160),
                    )
                  : _error != null
                      ? CatalystErrorState(message: _error!, onRetry: _load)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (showFilters) ...[
                              LayoutBuilder(
                                builder: (_, box) {
                                  final compact = box.maxWidth < 600;
                                  final search = CleanSearchInput(
                                    height: 36,
                                    controller: _searchCtrl,
                                    hint:
                                        'Search subject code, unit title, or topic...',
                                    onChanged: (_) => setState(() {}),
                                  );
                                  final filter = CleanDropdown<String>(
                                    value: _statusFilter,
                                    height: 36,
                                    expandTrigger: compact,
                                    options: const [
                                      CleanDropdownOption(
                                          value: 'all', label: 'All Units'),
                                      CleanDropdownOption(
                                          value: 'not_started',
                                          label: 'Not Started'),
                                      CleanDropdownOption(
                                          value: 'in_progress',
                                          label: 'In Progress'),
                                      CleanDropdownOption(
                                          value: 'completed',
                                          label: 'Completed'),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _statusFilter = v),
                                  );
                                  if (compact) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        search,
                                        const SizedBox(height: 10),
                                        filter,
                                      ],
                                    );
                                  }
                                  return Row(
                                    children: [
                                      SizedBox(width: 280, child: search),
                                      const SizedBox(width: 10),
                                      SizedBox(width: 165, child: filter),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: filtered,
                      embedded: true,
                      emptyTitle: 'No Syllabus Units Tracked',
                      emptyMessage:
                          'Faculty can update unit-by-unit teaching progress here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject & Unit',
                          cellBuilder: (_, r) {
                            final unit = r['syllabus_units']
                                    as Map<String, dynamic>? ??
                                {};
                            final ta = r['teaching_assignments']
                                    as Map<String, dynamic>? ??
                                {};
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${ta['subjects']?['code'] ?? unit['subjects']?['code'] ?? '—'} — Unit ${unit['unit_number'] ?? ''}',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                Text(
                                  unit['title']?.toString() ?? '',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Section',
                          cellBuilder: (_, r) {
                            final ta = r['teaching_assignments']
                                    as Map<String, dynamic>? ??
                                {};
                            return Text(
                                'Sec ${ta['sections']?['name'] ?? '-'}');
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Hours',
                          numeric: true,
                          cellBuilder: (_, r) => Text(
                            '${r['completed_hours'] ?? 0}h',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Last Topic',
                          cellBuilder: (_, r) => ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: Text(
                              r['last_covered_topic']?.toString() ?? '—',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Status',
                          cellBuilder: (_, r) {
                            final st =
                                r['status']?.toString() ?? 'not_started';
                            return CleanStatusBadge(
                              label: st.replaceAll('_', ' ').toUpperCase(),
                              tone: _statusTone(st),
                            );
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, r) {
                        final unit =
                            r['syllabus_units'] as Map<String, dynamic>? ?? {};
                        final ta =
                            r['teaching_assignments'] as Map<String, dynamic>? ??
                                {};
                        final st = r['status']?.toString() ?? 'not_started';
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${ta['subjects']?['code'] ?? unit['subjects']?['code'] ?? ''} — Unit ${unit['unit_number'] ?? ''}: ${unit['title'] ?? ''}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  CleanStatusBadge(
                                    label: st.replaceAll('_', ' ').toUpperCase(),
                                    tone: _statusTone(st),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Section ${ta['sections']?['name'] ?? '-'} • ${r['completed_hours']} hrs • Topic: ${r['last_covered_topic'] ?? '-'}',
                                style: Theme.of(context).textTheme.bodySmall,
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
      ),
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
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _regs = [];
  String? _studentId;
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
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _registerPanel(String collegeId) async {
    if (_studentId == null) return;
    final terms = ref.read(termsProvider).value ?? [];
    final subjects = ref.read(subjectsProvider).value ?? [];
    if (terms.isEmpty || subjects.isEmpty) {
      CatalystToast.show(context, 'Configure terms and subjects first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var termId =
        terms.where((t) => t.isCurrent).firstOrNull?.id ?? terms.first.id;
    var subId = subjects.first.id;
    var regType = 'elective';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Semester Course Registration',
      subtitle: 'Register core, professional elective, or audit courses',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Academic Term',
            value: termId,
            expandTrigger: true,
            options: terms
                .map((t) => CleanDropdownOption<String>(
                      value: t.id,
                      label: t.name,
                    ))
                .toList(),
            onChanged: (v) => setD(() => termId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Subject',
            value: subId,
            expandTrigger: true,
            options: subjects
                .map((s) => CleanDropdownOption<String>(
                      value: s.id,
                      label: '${s.code} - ${s.name} (${s.credits} cr)',
                    ))
                .toList(),
            onChanged: (v) => setD(() => subId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Registration Type',
            value: regType,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'core', label: 'Core Subject'),
              CleanDropdownOption(
                  value: 'elective', label: 'Professional Elective'),
              CleanDropdownOption(
                  value: 'open_elective', label: 'Open Elective'),
              CleanDropdownOption(value: 'audit', label: 'Audit Course'),
            ],
            onChanged: (v) => setD(() => regType = v),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm registering for this subject in the selected term.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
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
            label: 'Confirm Registration',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .registerStudentCourse(
                            collegeId: collegeId,
                            studentId: _studentId!,
                            termId: termId,
                            subjectId: subId,
                            registrationType: regType,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Course registered.',
                          tone: CatalystToastTone.success,
                        );
                      }
                      _load();
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          e.toString(),
                          tone: CatalystToastTone.danger,
                        );
                      }
                    }
                  },
          ),
        ],
      ),
    );
  }

  Future<void> _confirmApprovePanel(Map<String, dynamic> r) async {
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Approve Course Registration',
      subtitle:
          '${r['subjects']?['code'] ?? ''} — ${r['subjects']?['name'] ?? ''}',
      width: 420,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${r['students']?['pin_number'] ?? ''} ${r['students']?['profiles']?['full_name'] ?? 'Student'}',
                  style: Theme.of(ctx).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Term: ${r['terms']?['name'] ?? '—'}  •  Type: ${r['registration_type']}',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.successBg,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.successBorder),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.success,
              title: Text(
                'Confirm approving this student course registration.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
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
            label: 'Confirm Approval',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .approveCourseRegistration(
                              r['id'].toString(), 'approved');
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Registration approved.',
                          tone: CatalystToastTone.success,
                        );
                      }
                      _load();
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          e.toString(),
                          tone: CatalystToastTone.danger,
                        );
                      }
                    }
                  },
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _regs;
    return _regs.where((r) {
      final sub = '${r['subjects']?['code'] ?? ''} ${r['subjects']?['name'] ?? ''}'
          .toLowerCase();
      final stu =
          '${r['students']?['pin_number'] ?? ''} ${r['students']?['profiles']?['full_name'] ?? ''}'
              .toLowerCase();
      return sub.contains(q) || stu.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final filtered = _filtered;

    final showFilters = _regs.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Course & Elective Registrations',
              subtitle:
                  'Manage semester core subjects, electives, and advisor approvals',
              trailing: !widget.isStaff
                  ? CleanButton(
                      label: 'Register Course',
                      icon: LucideIcons.plus,
                      size: CleanButtonSize.compact,
                      onPressed: () => _registerPanel(collegeId),
                    )
                  : null,
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ShadSkeleton(height: 160),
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
                                        'Search student PIN, name, or subject code...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: filtered,
                      embedded: true,
                      emptyTitle: 'No Course Registrations Yet',
                      emptyMessage:
                          'Select electives or core courses for the active semester.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject',
                          cellBuilder: (_, r) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${r['subjects']?['code'] ?? '—'} — ${r['subjects']?['name'] ?? ''}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                '${r['terms']?['name'] ?? ''}  •  ${r['registration_type']}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Student',
                          cellBuilder: (_, r) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                r['students']?['profiles']?['full_name']
                                        ?.toString() ??
                                    '—',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                r['students']?['pin_number']?.toString() ?? '',
                                style: catalystMonoStyle(context, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Status',
                          cellBuilder: (_, r) {
                            final st = r['status']?.toString() ?? 'registered';
                            return CleanStatusBadge(
                              label: st.toUpperCase(),
                              tone: st == 'approved'
                                  ? CleanStatusTone.success
                                  : CleanStatusTone.warning,
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, r) {
                            if (widget.isStaff &&
                                r['status'] == 'registered') {
                              return CleanButton(
                                label: 'Approve',
                                size: CleanButtonSize.compact,
                                onPressed: () => _confirmApprovePanel(r),
                              );
                            }
                            return Text('—',
                                style: Theme.of(context).textTheme.bodySmall);
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, r) {
                        final st = r['status']?.toString() ?? 'registered';
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${r['subjects']?['code'] ?? ''} — ${r['subjects']?['name'] ?? ''}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  CleanStatusBadge(
                                    label: st.toUpperCase(),
                                    tone: st == 'approved'
                                        ? CleanStatusTone.success
                                        : CleanStatusTone.warning,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${r['students']?['pin_number'] ?? ''} ${r['students']?['profiles']?['full_name'] ?? ''} | ${r['terms']?['name'] ?? ''} | ${r['registration_type']}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (widget.isStaff && st == 'registered') ...[
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: CleanButton(
                                    label: 'Approve',
                                    size: CleanButtonSize.compact,
                                    onPressed: () => _confirmApprovePanel(r),
                                  ),
                                ),
                              ],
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
      ),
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
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _groups = [];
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
      final list =
          await ref.read(ecosystemRepositoryProvider).fetchMentorGroups(collegeId);
      if (mounted) setState(() => _groups = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _assignMentorPanel(String collegeId) async {
    final faculty = ref.read(facultyListProvider).value ?? [];
    final students = ref.read(studentsListProvider).value ?? [];
    if (faculty.isEmpty || students.isEmpty) {
      CatalystToast.show(
          context, 'Ensure faculty and students exist before mapping mentors.',
          tone: CatalystToastTone.warning);
      return;
    }
    var facId = faculty.first.id;
    var stuId = students.first.id;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Assign Faculty Mentor',
      subtitle: 'Pair an academic advisor with a student mentee',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Faculty Mentor',
            value: facId,
            expandTrigger: true,
            options: faculty
                .map((f) => CleanDropdownOption<String>(
                      value: f.id,
                      label:
                          '${f.employeeId} — ${f.profiles?['full_name'] ?? 'Faculty'}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => facId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Mentee Student',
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
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm linking this faculty mentor to the selected student.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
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
            label: 'Confirm & Assign',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .assignMentor(
                            collegeId: collegeId,
                            facultyId: facId,
                            studentId: stuId,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Mentor assigned.',
                          tone: CatalystToastTone.success,
                        );
                      }
                      _load();
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          e.toString(),
                          tone: CatalystToastTone.danger,
                        );
                      }
                    }
                  },
          ),
        ],
      ),
    );
  }

  Future<void> _logMeetingPanel(
      String collegeId, Map<String, dynamic> grp) async {
    final summaryCtrl = TextEditingController();
    final actionCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Log Counselling Meeting',
      subtitle:
          '${grp['students']?['pin_number'] ?? ''} ${grp['students']?['profiles']?['full_name'] ?? ''}',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: summaryCtrl,
            label: 'Discussion Summary *',
            minLines: 3,
            maxLines: 5,
            hint: 'Academic progress, attendance review, or wellness notes...',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: actionCtrl,
            label: 'Action Items (optional)',
            minLines: 2,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm saving this counselling log under mentorship records.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = summaryCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Save Log',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .logMentorMeeting(
                              collegeId: collegeId,
                              mentorGroupId: grp['id'].toString(),
                              summary: summaryCtrl.text.trim(),
                              actionItems: actionCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Meeting log saved.',
                            tone: CatalystToastTone.success,
                          );
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            e.toString(),
                            tone: CatalystToastTone.danger,
                          );
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    summaryCtrl.dispose();
    actionCtrl.dispose();
  }

  Future<void> _viewMeetingsPanel(Map<String, dynamic> grp) async {
    final meetings = (grp['mentor_meetings'] as List? ?? []);
    await showCleanSidePanel<void>(
      context: context,
      title: 'Counselling History',
      subtitle:
          'Mentor: ${grp['faculty']?['profiles']?['full_name'] ?? '-'}  →  ${grp['students']?['pin_number'] ?? ''} ${grp['students']?['profiles']?['full_name'] ?? ''}',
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
      builder: (panelCtx) => meetings.isEmpty
          ? const CatalystEmptyState(
              icon: LucideIcons.messageSquare,
              title: 'No Sessions Logged',
              message: 'No mentoring check-ins recorded yet.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: meetings
                  .map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CleanCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CleanStatusBadge(
                              label: m['meeting_date']?.toString() ?? 'Session',
                              tone: CleanStatusTone.neutral,
                            ),
                            const SizedBox(height: 8),
                            Text(m['summary']?.toString() ?? ''),
                            if ((m['action_items'] ?? '')
                                .toString()
                                .isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Action: ${m['action_items']}',
                                style: Theme.of(panelCtx).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _groups;
    return _groups.where((g) {
      final fac = (g['faculty']?['profiles']?['full_name'] ?? '')
          .toString()
          .toLowerCase();
      final stu =
          '${g['students']?['pin_number'] ?? ''} ${g['students']?['profiles']?['full_name'] ?? ''}'
              .toLowerCase();
      return fac.contains(q) || stu.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final filtered = _filtered;

    final showFilters = _groups.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Academic Mentor–Mentee Groups',
              subtitle:
                  'Manage faculty mentor assignments and student counselling logs',
              trailing: widget.isAdmin
                  ? CleanButton(
                      label: 'Assign Mentor',
                      icon: LucideIcons.userCheck,
                      size: CleanButtonSize.compact,
                      onPressed: () => _assignMentorPanel(collegeId),
                    )
                  : null,
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ShadSkeleton(height: 160),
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
                                        'Search mentor name, student PIN, or mentee name...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: filtered,
                      embedded: true,
                      emptyTitle: 'No Mentor Mappings Yet',
                      emptyMessage:
                          'College Admin assigns faculty mentors to student batches.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Faculty Mentor',
                          cellBuilder: (_, g) => Text(
                            g['faculty']?['profiles']?['full_name']
                                    ?.toString() ??
                                '—',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Mentee Student',
                          cellBuilder: (_, g) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                g['students']?['profiles']?['full_name']
                                        ?.toString() ??
                                    '—',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                g['students']?['pin_number']?.toString() ?? '',
                                style: catalystMonoStyle(context, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Sessions',
                          cellBuilder: (_, g) {
                            final meetings =
                                (g['mentor_meetings'] as List? ?? []);
                            return CleanStatusBadge(
                              label: '${meetings.length} logged',
                              tone: meetings.isEmpty
                                  ? CleanStatusTone.neutral
                                  : CleanStatusTone.blue,
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, g) => Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              CleanButton(
                                label: 'History',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                onPressed: () => _viewMeetingsPanel(g),
                              ),
                              if (widget.isStaff)
                                CleanButton(
                                  label: 'Log Meeting',
                                  size: CleanButtonSize.compact,
                                  onPressed: () =>
                                      _logMeetingPanel(collegeId, g),
                                ),
                            ],
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, g) {
                        final meetings = (g['mentor_meetings'] as List? ?? []);
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mentor: ${g['faculty']?['profiles']?['full_name'] ?? '-'}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Mentee: ${g['students']?['pin_number'] ?? ''} ${g['students']?['profiles']?['full_name'] ?? ''}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CleanStatusBadge(
                                    label: '${meetings.length} logged',
                                    tone: meetings.isEmpty
                                        ? CleanStatusTone.neutral
                                        : CleanStatusTone.blue,
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      CleanButton(
                                        label: 'History',
                                        variant: CleanButtonVariant.outline,
                                        size: CleanButtonSize.compact,
                                        onPressed: () => _viewMeetingsPanel(g),
                                      ),
                                      if (widget.isStaff)
                                        CleanButton(
                                          label: 'Log Meeting',
                                          size: CleanButtonSize.compact,
                                          onPressed: () =>
                                              _logMeetingPanel(collegeId, g),
                                        ),
                                    ],
                                  ),
                                ],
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
      ),
    );
  }
}
