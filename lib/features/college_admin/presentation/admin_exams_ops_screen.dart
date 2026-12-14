import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/services/pdf_generator_service.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../exams/data/exam_repository.dart';
import '../../exams/domain/exam_models.dart';
import '../../operations/data/operations_repository.dart';
import '../../operations/domain/operations_models.dart';

class AdminExamsOpsScreen extends ConsumerStatefulWidget {
  const AdminExamsOpsScreen({
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final int initialTab;
  final bool standaloneSection;

  @override
  ConsumerState<AdminExamsOpsScreen> createState() =>
      _AdminExamsOpsScreenState();
}

class _AdminExamsOpsScreenState extends ConsumerState<AdminExamsOpsScreen>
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
    final feesEnabled = boot?.feesEnabled ?? true;
    final certsEnabled = boot?.certificatesEnabled ?? true;
    final pages = [
      const _AdminExamsValidationTab(),
      const _AdminResultsCardsTab(),
      feesEnabled
          ? const _AdminFeesTab()
          : const CatalystEmptyState(
              icon: LucideIcons.ban,
              title: 'Fees Module Disabled',
              message:
                  'This module is disabled on your institution subscription plan.',
            ),
      certsEnabled
          ? const _AdminCertificatesTab()
          : const CatalystEmptyState(
              icon: LucideIcons.ban,
              title: 'Certificates Module Disabled',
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
            Tab(text: 'Exams & Validation'),
            Tab(text: 'Results, Analytics & Reval'),
            Tab(text: 'Fees & Receipts'),
            Tab(text: 'Certificates'),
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

Future<bool> _confirmExamOpsAction(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String summary,
  required String checkboxText,
  required String buttonLabel,
  bool destructive = false,
}) async {
  var checked = false;
  final ok = await showCleanStatefulSidePanel<bool>(
    context: context,
    title: title,
    subtitle: subtitle,
    width: 440,
    builder: (ctx, _) {
      final c = ctx.clean;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: destructive ? c.destructiveBg : c.canvasBackground,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(
            color: destructive ? c.destructiveBorder : c.borderLight,
          ),
        ),
        child: Text(
          summary,
          style: TextStyle(fontSize: 13, color: c.textPrimary),
        ),
      );
    },
    footerBuilder: (panelCtx, setPanel) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          value: checked,
          dense: true,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            checkboxText,
            style: TextStyle(
                fontSize: 12.5, color: panelCtx.clean.textPrimary),
          ),
          onChanged: (v) => setPanel(() => checked = v ?? false),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CleanButton(
              label: 'Cancel',
              variant: CleanButtonVariant.outline,
              size: CleanButtonSize.compact,
              onPressed: () => Navigator.of(panelCtx).pop(false),
            ),
            const SizedBox(width: 8),
            CleanButton(
              label: buttonLabel,
              variant: destructive
                  ? CleanButtonVariant.destructive
                  : CleanButtonVariant.primary,
              size: CleanButtonSize.compact,
              onPressed:
                  checked ? () => Navigator.of(panelCtx).pop(true) : null,
            ),
          ],
        ),
      ],
    ),
  );
  return ok == true;
}

class _AdminExamsValidationTab extends ConsumerStatefulWidget {
  const _AdminExamsValidationTab();

  @override
  ConsumerState<_AdminExamsValidationTab> createState() =>
      _AdminExamsValidationTabState();
}

class _AdminExamsValidationTabState
    extends ConsumerState<_AdminExamsValidationTab> {
  List<ExamItem> _exams = [];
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
      final exams = await repo.fetchExams(schoolId);
      final subs = await repo.fetchSchoolExamSubjects(schoolId);
      if (mounted) {
        setState(() {
          _exams = exams;
          _examSubjects = subs;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openGradingSchemes(String schoolId) async {
    final schemes =
        await ref.read(examRepositoryProvider).fetchGradingSchemes(schoolId);
    if (!mounted) return;
    final nameCtrl = TextEditingController(
      text: schemes.isNotEmpty
          ? schemes.first['name'].toString()
          : '10-Point CBCS Standard',
    );
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Grading Scheme Policy',
      subtitle: 'Grade bands and SGPA / CGPA conversion thresholds',
      width: 440,
      builder: (ctx, _) {
        final c = ctx.clean;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CatalystTextField(controller: nameCtrl, label: 'Scheme Name'),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.canvasBackground,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: c.borderLight),
              ),
              child: Text(
                'Grade Bands:\n'
                'O (10.0): >= 90%  |  A+ (9.0): >= 80%\n'
                'A (8.0): >= 70%   |  B+ (7.0): >= 60%\n'
                'B (6.0): >= 50%   |  C (5.0): >= 40%  |  F: < 40%',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.5,
                  color: c.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        );
      },
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm applying grading scheme across institution results.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Save',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .upsertGradingScheme(
                            schoolId: schoolId,
                            id: schemes.isNotEmpty
                                ? schemes.first['id'].toString()
                                : null,
                            name: nameCtrl.text,
                            rulesJson: const {
                              'bands': [
                                {'min': 90, 'grade': 'O', 'gp': 10},
                                {'min': 80, 'grade': 'A+', 'gp': 9},
                                {'min': 70, 'grade': 'A', 'gp': 8},
                                {'min': 60, 'grade': 'B+', 'gp': 7},
                                {'min': 50, 'grade': 'B', 'gp': 6},
                                {'min': 40, 'grade': 'C', 'gp': 5},
                                {'min': 0, 'grade': 'F', 'gp': 0},
                              ],
                            },
                          );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(context, 'Grading scheme saved.',
                                tone: CatalystToastTone.success);
                          }
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(
                                context, 'Failed to save scheme: $e',
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    nameCtrl.dispose();
  }

  Future<void> _createExam(String schoolId) async {
    final years = ref.read(academicYearsProvider).value ?? [];
    final terms = ref.read(termsProvider).value ?? [];
    if (years.isEmpty || terms.isEmpty) {
      CatalystToast.show(context, 'Create Academic Year and Term first.',
          tone: CatalystToastTone.warning);
      return;
    }
    final nameCtrl = TextEditingController();
    var ayId = years.first.id;
    var termId = terms.first.id;
    var examType = 'internal';
    var startDate = DateTime.now();
    var endDate = DateTime.now().add(const Duration(days: 14));
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Schedule Examination',
      subtitle: 'Create an exam cycle for subject scheduling & marks entry',
      width: 460,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
              controller: nameCtrl, label: 'Exam Title (e.g. Mid-Term 1)'),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Exam Type',
            height: 40,
            expandTrigger: true,
            value: examType,
            options: const [
              CleanDropdownOption(value: 'internal', label: 'Internal'),
              CleanDropdownOption(value: 'midterm', label: 'Midterm'),
              CleanDropdownOption(value: 'final', label: 'Final Semester'),
              CleanDropdownOption(value: 'practical', label: 'Practical'),
            ],
            onChanged: (v) => setPanel(() => examType = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Academic Year',
            height: 40,
            expandTrigger: true,
            value: ayId,
            options: [
              for (final y in years)
                CleanDropdownOption(value: y.id, label: y.name),
            ],
            onChanged: (v) => setPanel(() => ayId = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Term',
            height: 40,
            expandTrigger: true,
            value: termId,
            options: [
              for (final t in terms)
                CleanDropdownOption(value: t.id, label: t.name),
            ],
            onChanged: (v) => setPanel(() => termId = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CleanButton(
                  label:
                      'Start: ${startDate.toIso8601String().split('T').first}',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.calendar,
                  onPressed: () async {
                    final d = await showCleanDateTimePanel(
                      context: ctx,
                      initialDateTime: startDate,
                      includeTime: false,
                      allowPastDates: true,
                      title: 'Exam Start Date',
                      subtitle: 'Select start date',
                    );
                    if (d != null) setPanel(() => startDate = d);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CleanButton(
                  label: 'End: ${endDate.toIso8601String().split('T').first}',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.calendar,
                  onPressed: () async {
                    final d = await showCleanDateTimePanel(
                      context: ctx,
                      initialDateTime: endDate,
                      includeTime: false,
                      allowPastDates: true,
                      title: 'Exam End Date',
                      subtitle: 'Select end date',
                    );
                    if (d != null) setPanel(() => endDate = d);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm scheduling this examination cycle.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Create',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        setPanel(() => saving = true);
                        try {
                          await ref.read(examRepositoryProvider).createExam(
                                schoolId: schoolId,
                                academicYearId: ayId,
                                termId: termId,
                                name: nameCtrl.text,
                                examType: examType,
                                startDate: startDate,
                                endDate: endDate,
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          _load();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, e.toString(),
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    nameCtrl.dispose();
  }

  Future<void> _addSubjectToExam(String schoolId, ExamItem exam) async {
    final subjects = ref.read(subjectsProvider).value ?? [];
    final sections = ref.read(sectionsProvider).value ?? [];
    if (subjects.isEmpty || sections.isEmpty) return;

    var subId = subjects.first.id;
    var secId = sections.first.id;
    final maxCtrl = TextEditingController(text: '100');
    final passCtrl = TextEditingController(text: '35');
    var examDate = exam.startDate;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Add Subject Schedule',
      subtitle: exam.name,
      width: 460,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Subject',
            height: 40,
            expandTrigger: true,
            value: subId,
            options: [
              for (final s in subjects)
                CleanDropdownOption(
                    value: s.id, label: '${s.code} — ${s.name}'),
            ],
            onChanged: (v) => setPanel(() => subId = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Section',
            height: 40,
            expandTrigger: true,
            value: secId,
            options: [
              for (final s in sections)
                CleanDropdownOption(value: s.id, label: 'Section ${s.name}'),
            ],
            onChanged: (v) => setPanel(() => secId = v),
          ),
          const SizedBox(height: 12),
          CleanButton(
            label: 'Exam Date: ${examDate.toIso8601String().split('T').first}',
            variant: CleanButtonVariant.outline,
            size: CleanButtonSize.compact,
            icon: LucideIcons.calendar,
            onPressed: () async {
              final picked = await showCleanDateTimePanel(
                context: ctx,
                initialDateTime: examDate,
                includeTime: false,
                allowPastDates: true,
                title: 'Subject Exam Date',
                subtitle: 'Select examination date',
              );
              if (picked != null) setPanel(() => examDate = picked);
            },
          ),
          const SizedBox(height: 12),
          CleanResponsiveRow(
            breakpoint: 460,
            spacing: 10,
            children: [
              CatalystTextField(
                controller: maxCtrl,
                label: 'Max Marks',
                keyboardType: TextInputType.number,
              ),
              CatalystTextField(
                controller: passCtrl,
                label: 'Pass Marks',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ],
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm scheduling this subject exam paper.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Schedule',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(examRepositoryProvider)
                              .createExamSubject(
                                examId: exam.id,
                                schoolId: schoolId,
                                subjectId: subId,
                                sectionId: secId,
                                examDate: examDate,
                                maxMarks: double.tryParse(maxCtrl.text) ?? 100,
                                passMarks: double.tryParse(passCtrl.text) ?? 35,
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          _load();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, e.toString(),
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    maxCtrl.dispose();
    passCtrl.dispose();
  }

  Future<void> _reviewMarksPanel(Map<String, dynamic> es) async {
    final marks = await ref
        .read(examRepositoryProvider)
        .fetchMarksForSubject(es['id'].toString());
    if (!mounted) return;
    final commentCtrl = TextEditingController();
    final sub = es['subjects'] as Map<String, dynamic>?;
    final sec = es['sections'] as Map<String, dynamic>?;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Marks Validation — ${sub?['code'] ?? ''}',
      subtitle: 'Section ${sec?['name'] ?? ''} • Max ${es['max_marks']}',
      width: 500,
      builder: (ctx, _) {
        final c = ctx.clean;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (marks.isEmpty)
              Text(
                'Faculty has not entered marks for this paper yet.',
                style: TextStyle(fontSize: 13, color: c.textMuted),
              )
            else
              for (final m in marks)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: c.canvasBackground,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(color: c.borderLight),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${m['students']?['pin_number'] ?? '-'}  ${m['students']?['profiles']?['full_name'] ?? ''}',
                          style: TextStyle(
                            fontSize: 13,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        m['is_absent'] == true
                            ? 'AB'
                            : '${m['marks_obtained'] ?? '-'} / ${es['max_marks']}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 8),
                      CleanStatusBadge(
                        label: (m['status'] ?? 'draft').toString(),
                        tone: (m['status'] == 'validated' ||
                                m['status'] == 'published')
                            ? CleanStatusTone.success
                            : m['status'] == 'submitted'
                                ? CleanStatusTone.blue
                                : CleanStatusTone.neutral,
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 14),
            CatalystTextField(
              controller: commentCtrl,
              label: 'Validation Comment (required when returning)',
              minLines: 2,
              maxLines: 3,
            ),
          ],
        );
      },
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (marks.isNotEmpty) ...[
            CheckboxListTile(
              value: confirmed,
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                'Confirm verifying mark entries before returning or approving.',
                style: TextStyle(
                    fontSize: 12.5, color: panelCtx.clean.textPrimary),
              ),
              onChanged: (v) => setPanel(() => confirmed = v ?? false),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Close',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              if (marks.isNotEmpty) ...[
                const SizedBox(width: 8),
                CleanButton(
                  label: 'Return',
                  variant: CleanButtonVariant.destructiveOutline,
                  icon: LucideIcons.rotateCcw,
                  size: CleanButtonSize.compact,
                  onPressed: (confirmed && !saving)
                      ? () async {
                          setPanel(() => saving = true);
                          try {
                            await ref
                                .read(examRepositoryProvider)
                                .validateMarks(
                                  examSubjectId: es['id'].toString(),
                                  action: 'return',
                                  comment: commentCtrl.text.isEmpty
                                      ? 'Please verify entries'
                                      : commentCtrl.text,
                                );
                            if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                            if (mounted) {
                              CatalystToast.show(context, 'Marks returned.',
                                  tone: CatalystToastTone.warning);
                            }
                            _load();
                          } catch (e) {
                            setPanel(() => saving = false);
                          }
                        }
                      : null,
                ),
                const SizedBox(width: 8),
                CleanButton(
                  label: 'Approve & Validate',
                  variant: CleanButtonVariant.success,
                  icon: LucideIcons.check,
                  size: CleanButtonSize.compact,
                  isLoading: saving,
                  onPressed: confirmed
                      ? () async {
                          setPanel(() => saving = true);
                          try {
                            await ref
                                .read(examRepositoryProvider)
                                .validateMarks(
                                  examSubjectId: es['id'].toString(),
                                  action: 'approve',
                                  comment: commentCtrl.text,
                                );
                            if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                            if (mounted) {
                              CatalystToast.show(context,
                                  'Marks validated & ready to publish.',
                                  tone: CatalystToastTone.success);
                            }
                            _load();
                          } catch (e) {
                            setPanel(() => saving = false);
                          }
                        }
                      : null,
                ),
              ],
            ],
          ),
        ],
      ),
    );
    commentCtrl.dispose();
  }

  Future<void> _confirmPublishExam(ExamItem exam) async {
    final ok = await _confirmExamOpsAction(
      context,
      title: 'Publish Examination Results',
      subtitle: '${exam.name} (${exam.examType})',
      summary:
          'Publishing locks all validated marks, computes totals, SGPA, grades & class ranks, and notifies every enrolled student (or routes for Super Admin final sign-off if configured).',
      checkboxText:
          'Confirm publishing official results for ${exam.name}.',
      buttonLabel: 'Confirm & Publish',
    );
    if (!ok) return;
    try {
      final res =
          await ref.read(examRepositoryProvider).publishExamWithStatus(exam.id);
      if (mounted) {
        if (res['awaiting_super_admin'] == true) {
          CatalystToast.show(
            context,
            'Submitted to Chairperson / Super Admin for final result sign-off.',
            tone: CatalystToastTone.info,
          );
        } else {
          final count = (res['published_results'] as num?)?.toInt() ?? 0;
          CatalystToast.show(
            context,
            'Exam published ($count student results computed).',
            tone: CatalystToastTone.success,
          );
        }
      }
      _load();
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Publish error: $e',
            tone: CatalystToastTone.danger);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Examinations',
            subtitle: 'Exam cycles, grading policy, and result publishing',
            trailing: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CleanButton(
                  label: 'Grading Scheme',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.slidersHorizontal,
                  onPressed: () => _openGradingSchemes(schoolId),
                ),
                CleanButton(
                  label: 'New Exam',
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.plus,
                  onPressed: () => _createExam(schoolId),
                ),
              ],
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 150),
                  )
                : CatalystDataTable<ExamItem>(
                    items: _exams,
                    embedded: true,
                    pageSize: 6,
                    emptyTitle: 'No exams created',
                    emptyMessage:
                        'Create an exam schedule to start marks & OMR tracking.',
                    columns: [
                      CatalystColumn(
                        label: 'Exam',
                        sortValue: (e) => e.name,
                        cellBuilder: (_, exam) => Text(
                          '${exam.name} (${exam.examType})',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Window',
                        cellBuilder: (_, exam) => Text(
                          '${exam.startDate.toIso8601String().split('T').first} to ${exam.endDate.toIso8601String().split('T').first}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Status',
                        cellBuilder: (_, exam) {
                          final pendingSa = exam.status == 'pending_super_admin';
                          return CleanStatusBadge(
                            label: exam.isPublished
                                ? 'Published'
                                : pendingSa
                                    ? 'Pending Chairperson'
                                    : 'Draft',
                            tone: exam.isPublished
                                ? CleanStatusTone.success
                                : pendingSa
                                    ? CleanStatusTone.blue
                                    : CleanStatusTone.warning,
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Actions',
                        numeric: true,
                        cellBuilder: (_, exam) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CleanButton(
                              label: 'Add Subject',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              onPressed: () =>
                                  _addSubjectToExam(schoolId, exam),
                            ),
                            if (!exam.isPublished &&
                                exam.status != 'pending_super_admin') ...[
                              const SizedBox(width: 6),
                              CleanButton(
                                label: 'Publish Results',
                                variant: CleanButtonVariant.successOutline,
                                icon: LucideIcons.circleCheckBig,
                                size: CleanButtonSize.compact,
                                onPressed: () => _confirmPublishExam(exam),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, exam) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${exam.name} (${exam.examType})',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary),
                              ),
                            ),
                            CleanStatusBadge(
                              label: exam.isPublished
                                  ? 'Published'
                                  : exam.status == 'pending_super_admin'
                                      ? 'Pending Chairperson'
                                      : 'Draft',
                              tone: exam.isPublished
                                  ? CleanStatusTone.success
                                  : exam.status == 'pending_super_admin'
                                      ? CleanStatusTone.blue
                                      : CleanStatusTone.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            CleanButton(
                              label: 'Add Subject',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              onPressed: () =>
                                  _addSubjectToExam(schoolId, exam),
                            ),
                            if (!exam.isPublished &&
                                exam.status != 'pending_super_admin')
                              CleanButton(
                                label: 'Publish Results',
                                variant: CleanButtonVariant.successOutline,
                                icon: LucideIcons.circleCheckBig,
                                size: CleanButtonSize.compact,
                                onPressed: () => _confirmPublishExam(exam),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Scheduled Exam Subjects (${_examSubjects.length})',
            subtitle: 'Subject marksheets awaiting validation or approval',
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 150),
                  )
                : CatalystDataTable<Map<String, dynamic>>(
                    items: _examSubjects,
                    embedded: true,
                    pageSize: 8,
                    emptyTitle: 'No scheduled subjects',
                    emptyMessage:
                        'Add subject papers to an examination above.',
                    columns: [
                      CatalystColumn(
                        label: 'Exam & Subject',
                        cellBuilder: (_, es) {
                          final ex = es['exams'] as Map<String, dynamic>?;
                          final sub = es['subjects'] as Map<String, dynamic>?;
                          return Text(
                            '${ex?['name'] ?? 'Exam'} — ${sub?['code'] ?? ''} ${sub?['name'] ?? ''}',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: c.textPrimary,
                            ),
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Section & Marks',
                        cellBuilder: (_, es) {
                          final sec = es['sections'] as Map<String, dynamic>?;
                          return Text(
                            'Sec ${sec?['name'] ?? ''} • Max ${es['max_marks']} (Pass ${es['pass_marks']})',
                            style: TextStyle(
                                fontSize: 12.5, color: c.textSecondary),
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Date',
                        cellBuilder: (_, es) => Text(
                          '${es['exam_date'] ?? '-'}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Actions',
                        numeric: true,
                        cellBuilder: (_, es) => CleanButton(
                          label: 'Validate Marks',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () => _reviewMarksPanel(es),
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, es) {
                      final sub = es['subjects'] as Map<String, dynamic>?;
                      final sec = es['sections'] as Map<String, dynamic>?;
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${sub?['code'] ?? ''} ${sub?['name'] ?? ''}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary),
                                ),
                                Text(
                                  'Sec ${sec?['name'] ?? ''} • ${es['exam_date']}',
                                  style: TextStyle(
                                      fontSize: 12, color: c.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          CleanButton(
                            label: 'Validate',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () => _reviewMarksPanel(es),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _AdminResultsCardsTab extends ConsumerStatefulWidget {
  const _AdminResultsCardsTab();

  @override
  ConsumerState<_AdminResultsCardsTab> createState() =>
      _AdminResultsCardsTabState();
}

class _AdminResultsCardsTabState extends ConsumerState<_AdminResultsCardsTab> {
  String? _selectedStudentId;
  String? _selectedExamId;
  List<Map<String, dynamic>> _results = [];
  List<Map<String, dynamic>> _leaderboard = [];
  List<ExamItem> _exams = [];
  List<Map<String, dynamic>> _revals = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    final examRepo = ref.read(examRepositoryProvider);
    final exams = await examRepo.fetchExams(schoolId);
    final revals = await examRepo.fetchSchoolRevaluations(schoolId);
    if (mounted) {
      setState(() {
        _exams = exams.where((e) => e.isPublished).toList();
        _revals = revals;
      });
    }
  }

  Future<void> _loadExamAnalytics(String examId) async {
    setState(() => _selectedExamId = examId);
    final rows = await ref
        .read(examRepositoryProvider)
        .fetchExamResultsLeaderboard(examId);
    if (mounted) setState(() => _leaderboard = rows);
  }

  Future<void> _loadStudentResults(String studentId) async {
    setState(() {
      _selectedStudentId = studentId;
      _loading = true;
    });
    try {
      final rows = await ref
          .read(examRepositoryProvider)
          .fetchStudentResults(studentId);
      if (mounted) setState(() => _results = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openRevaluationDecisionPanel(Map<String, dynamic> rv) async {
    final newMarksCtrl =
        TextEditingController(text: (rv['old_marks'] ?? '').toString());
    final commentCtrl = TextEditingController();
    var action = 'approved';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Decide Re-evaluation',
      subtitle:
          '${rv['students']?['pin_number'] ?? ''} — ${rv['exam_subjects']?['subjects']?['code'] ?? ''}',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Decision',
            height: 40,
            expandTrigger: true,
            value: action,
            options: const [
              CleanDropdownOption(
                  value: 'approved', label: 'Approve & Update Marks'),
              CleanDropdownOption(
                  value: 'rejected', label: 'Reject (No Change)'),
            ],
            onChanged: (v) => setPanel(() => action = v),
          ),
          const SizedBox(height: 12),
          if (action == 'approved') ...[
            CatalystTextField(
              controller: newMarksCtrl,
              label: 'Revised Marks',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
          ],
          CatalystTextField(
            controller: commentCtrl,
            label: 'Remarks',
            minLines: 2,
            maxLines: 3,
          ),
        ],
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm finalizing re-evaluation decision and writing audit entry.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm Decision',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(examRepositoryProvider)
                              .decideRevaluation(
                                requestId: rv['id'].toString(),
                                decision: action,
                                newMarks: action == 'approved'
                                    ? double.tryParse(newMarksCtrl.text)
                                    : null,
                                comment: commentCtrl.text,
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          _loadMeta();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, e.toString(),
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    newMarksCtrl.dispose();
    commentCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final students = ref.watch(studentsListProvider).value ?? [];
    final schoolName =
        ref.watch(schoolProfileProvider).value?['name']?.toString() ??
            'Catalyst Institution';
    final selectedStudent =
        students.where((s) => s.id == _selectedStudentId).firstOrNull;

    final passedCount =
        _leaderboard.where((r) => r['verdict'] == 'pass').length;
    final passPct = _leaderboard.isEmpty
        ? 0.0
        : (passedCount * 100.0 / _leaderboard.length);

    return RefreshIndicator(
      onRefresh: _loadMeta,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_exams.isNotEmpty) ...[
            CleanCard(
              padding: const EdgeInsets.all(16),
              title: 'Exam Result Analytics & Toppers',
              subtitle:
                  'Published pass percentages, grades, and top student ranks',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 300,
                    child: CleanDropdown<String?>(
                      label: 'Select Published Exam',
                      height: 40,
                      expandTrigger: true,
                      value: _selectedExamId,
                      options: [
                        const CleanDropdownOption<String?>(
                            value: null, label: 'Choose published exam...'),
                        for (final e in _exams)
                          CleanDropdownOption<String?>(
                              value: e.id, label: e.name),
                      ],
                      onChanged: (v) {
                        if (v != null) _loadExamAnalytics(v);
                      },
                    ),
                  ),
                  if (_leaderboard.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        CleanStatusBadge(
                          label: 'Candidates: ${_leaderboard.length}',
                          tone: CleanStatusTone.neutral,
                        ),
                        const SizedBox(width: 8),
                        CleanStatusBadge(
                          label:
                              'Passed: $passedCount (${passPct.toStringAsFixed(1)}%)',
                          tone: CleanStatusTone.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final r in _leaderboard.take(5))
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: c.canvasBackground,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(color: c.borderLight),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '#${r['rank_in_class'] ?? '-'}  ${r['students']?['pin_number'] ?? ''} ${r['students']?['profiles']?['full_name'] ?? ''}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                            CleanStatusBadge(
                              label:
                                  '${r['percentage']}% (${r['grade'] ?? '-'})',
                              tone: r['verdict'] == 'pass'
                                  ? CleanStatusTone.success
                                  : CleanStatusTone.danger,
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_revals.isNotEmpty) ...[
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Re-evaluation Requests (${_revals.length})',
              subtitle: 'Marks re-checking requests submitted by students',
              child: CatalystDataTable<Map<String, dynamic>>(
                items: _revals,
                embedded: true,
                pageSize: 6,
                emptyTitle: 'No re-evaluation requests',
                emptyMessage: 'Submitted requests appear here.',
                columns: [
                  CatalystColumn(
                    label: 'Student & Subject',
                    cellBuilder: (_, rv) => Text(
                      '${rv['students']?['pin_number'] ?? ''} ${rv['students']?['profiles']?['full_name'] ?? ''} — ${rv['exam_subjects']?['subjects']?['code'] ?? ''}',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Marks',
                    cellBuilder: (_, rv) => Text(
                      'Old: ${rv['old_marks']} | New: ${rv['new_marks'] ?? '-'}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: c.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Status',
                    cellBuilder: (_, rv) {
                      final st = (rv['status'] ?? 'pending').toString();
                      return CleanStatusBadge(
                        label: st.toUpperCase(),
                        tone: st == 'approved'
                            ? CleanStatusTone.success
                            : st == 'rejected'
                                ? CleanStatusTone.danger
                                : CleanStatusTone.warning,
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Actions',
                    numeric: true,
                    cellBuilder: (_, rv) =>
                        (rv['status'] ?? 'pending') == 'pending'
                            ? CleanButton(
                                label: 'Decide',
                                size: CleanButtonSize.compact,
                                onPressed: () =>
                                    _openRevaluationDecisionPanel(rv),
                              )
                            : const SizedBox.shrink(),
                  ),
                ],
                mobileCardBuilder: (_, rv) => Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${rv['students']?['pin_number'] ?? ''} — ${rv['exam_subjects']?['subjects']?['code'] ?? ''}',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary),
                          ),
                          Text(
                            'Old ${rv['old_marks']} • New ${rv['new_marks'] ?? '-'}',
                            style: TextStyle(
                                fontSize: 12, color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if ((rv['status'] ?? 'pending') == 'pending')
                      CleanButton(
                        label: 'Decide',
                        size: CleanButtonSize.compact,
                        onPressed: () => _openRevaluationDecisionPanel(rv),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Report Cards & Hall Tickets',
            subtitle: 'Generate official examination PDFs for any student',
            child: students.isEmpty
                ? const CatalystEmptyState(
                    icon: LucideIcons.graduationCap,
                    title: 'No students found',
                    message:
                        'Enroll students to generate report cards & hall tickets.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        children: [
                          SizedBox(
                            width: 300,
                            child: CleanDropdown<String?>(
                              label: 'Select Student',
                              height: 40,
                              expandTrigger: true,
                              value: _selectedStudentId,
                              options: [
                                const CleanDropdownOption<String?>(
                                    value: null, label: 'Choose a student...'),
                                for (final s in students)
                                  CleanDropdownOption<String?>(
                                    value: s.id,
                                    label:
                                        '${s.pinNumber} — ${s.profiles?['full_name'] ?? 'Student'}',
                                  ),
                              ],
                              onChanged: (v) {
                                if (v != null) _loadStudentResults(v);
                              },
                            ),
                          ),
                          if (selectedStudent != null)
                            CleanButton(
                              label: 'Generate Hall Ticket PDF',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              icon: LucideIcons.ticket,
                              onPressed: () async {
                                final examSubs = await ref
                                    .read(examRepositoryProvider)
                                    .fetchSchoolExamSubjects(
                                        selectedStudent.schoolId);
                                final schedule = examSubs
                                    .map((e) => {
                                          'subject':
                                              '${e['subjects']?['code'] ?? ''} ${e['subjects']?['name'] ?? ''}',
                                          'date': e['exam_date']?.toString() ??
                                              '-',
                                          'max_marks': e['max_marks'] ?? 100,
                                        })
                                    .toList();
                                final bytes =
                                    await CatalystPdfService.buildHallTicketPdf(
                                  collegeName: schoolName,
                                  examName: 'Current Term Examinations',
                                  studentName: selectedStudent
                                          .profiles?['full_name']
                                          ?.toString() ??
                                      'Student',
                                  pinNumber: selectedStudent.pinNumber,
                                  ticketNo: 'HT-${selectedStudent.pinNumber}',
                                  schedule: schedule,
                                );
                                await CatalystPdfService.shareOrPrintPdf(
                                  bytes: bytes,
                                  filename:
                                      'HallTicket_${selectedStudent.pinNumber}.pdf',
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (_loading)
                        const ShadSkeleton(height: 120)
                      else if (_selectedStudentId != null)
                        CatalystDataTable<Map<String, dynamic>>(
                          items: _results,
                          embedded: true,
                          pageSize: 6,
                          emptyTitle: 'No published results yet',
                          emptyMessage:
                              'Results appear once an exam has been published.',
                          columns: [
                            CatalystColumn(
                              label: 'Exam',
                              cellBuilder: (_, r) => Text(
                                '${r['exams']?['name'] ?? 'Exam'} (${r['terms']?['name'] ?? ''})',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                            CatalystColumn(
                              label: 'Score & SGPA',
                              cellBuilder: (_, r) => Text(
                                '${r['total_marks']}/${r['max_total']} • ${r['percentage']}% • Grade ${r['grade'] ?? '-'} • SGPA ${r['sgpa'] ?? '-'}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: c.textSecondary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            CatalystColumn(
                              label: 'Verdict',
                              cellBuilder: (_, r) {
                                final verdict =
                                    (r['verdict'] ?? 'pass').toString();
                                return CleanStatusBadge(
                                  label: verdict.toUpperCase(),
                                  tone: verdict == 'pass'
                                      ? CleanStatusTone.success
                                      : CleanStatusTone.danger,
                                );
                              },
                            ),
                            CatalystColumn(
                              label: 'Export',
                              numeric: true,
                              cellBuilder: (_, r) => CleanButton(
                                label: 'Report Card PDF',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                icon: LucideIcons.fileText,
                                onPressed: selectedStudent == null
                                    ? null
                                    : () async {
                                        final verdict =
                                            (r['verdict'] ?? 'pass').toString();
                                        final subs = await ref
                                            .read(examRepositoryProvider)
                                            .fetchResultSubjects(
                                                r['id'].toString());
                                        final bytes = await CatalystPdfService
                                            .buildReportCardPdf(
                                          collegeName: schoolName,
                                          examName:
                                              r['exams']?['name']?.toString() ??
                                                  'Exam',
                                          studentName: selectedStudent
                                                  .profiles?['full_name']
                                                  ?.toString() ??
                                              'Student',
                                          pinNumber: selectedStudent.pinNumber,
                                          totalMarks:
                                              (r['total_marks'] as num)
                                                  .toDouble(),
                                          maxTotal:
                                              (r['max_total'] as num).toDouble(),
                                          percentage:
                                              (r['percentage'] as num)
                                                  .toDouble(),
                                          grade: r['grade']?.toString() ?? '-',
                                          sgpa:
                                              (r['sgpa'] as num?)?.toDouble(),
                                          verdict: verdict,
                                          subjects: subs,
                                        );
                                        await CatalystPdfService
                                            .shareOrPrintPdf(
                                          bytes: bytes,
                                          filename:
                                              'ReportCard_${selectedStudent.pinNumber}.pdf',
                                        );
                                      },
                              ),
                            ),
                          ],
                          mobileCardBuilder: (_, r) => Text(
                            '${r['exams']?['name'] ?? 'Exam'} — ${r['percentage']}%',
                            style: TextStyle(color: c.textPrimary),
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

class _AdminFeesTab extends ConsumerStatefulWidget {
  const _AdminFeesTab();

  @override
  ConsumerState<_AdminFeesTab> createState() => _AdminFeesTabState();
}

class _AdminFeesTabState extends ConsumerState<_AdminFeesTab> {
  List<FeeStructureItem> _structures = [];
  List<FeeAllocationItem> _allocations = [];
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
      final repo = ref.read(operationsRepositoryProvider);
      final s = await repo.fetchFeeStructures(schoolId);
      final a = await repo.fetchSchoolFeeAllocations(schoolId);
      if (mounted) {
        setState(() {
          _structures = s;
          _allocations = a;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createFeeStructure(String schoolId) async {
    final years = ref.read(academicYearsProvider).value ?? [];
    final progs = ref.read(programsProvider).value ?? [];
    if (years.isEmpty || progs.isEmpty) {
      CatalystToast.show(context, 'Create Academic Year & Program first.',
          tone: CatalystToastTone.warning);
      return;
    }
    final nameCtrl = TextEditingController(text: 'Tuition Fee 2026-27');
    final amtCtrl = TextEditingController(text: '45000');
    var ayId = years.first.id;
    var progId = progs.first.id;
    var dueDate = DateTime.now().add(const Duration(days: 30));
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Fee Structure',
      subtitle: 'Program & academic-year fee item definition',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(controller: nameCtrl, label: 'Fee Name'),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: amtCtrl,
            label: 'Amount',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Program',
            height: 40,
            expandTrigger: true,
            value: progId,
            options: [
              for (final p in progs)
                CleanDropdownOption(value: p.id, label: p.name),
            ],
            onChanged: (v) => setPanel(() => progId = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Academic Year',
            height: 40,
            expandTrigger: true,
            value: ayId,
            options: [
              for (final y in years)
                CleanDropdownOption(value: y.id, label: y.name),
            ],
            onChanged: (v) => setPanel(() => ayId = v),
          ),
          const SizedBox(height: 12),
          CleanButton(
            label: 'Due Date: ${dueDate.toIso8601String().split('T').first}',
            variant: CleanButtonVariant.outline,
            size: CleanButtonSize.compact,
            icon: LucideIcons.calendar,
            onPressed: () async {
              final d = await showCleanDateTimePanel(
                context: ctx,
                initialDateTime: dueDate,
                includeTime: false,
                allowPastDates: true,
                title: 'Fee Due Date',
                subtitle: 'Select payment deadline',
              );
              if (d != null) setPanel(() => dueDate = d);
            },
          ),
        ],
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm creating fee structure.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Create',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(operationsRepositoryProvider)
                              .createFeeStructure(
                                schoolId: schoolId,
                                academicYearId: ayId,
                                programId: progId,
                                name: nameCtrl.text,
                                totalAmount: double.tryParse(amtCtrl.text) ?? 0,
                                dueDate: dueDate,
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          _load();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, e.toString(),
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    amtCtrl.dispose();
  }

  Future<void> _recordPaymentPanel(FeeAllocationItem a) async {
    final balance = (a.assignedAmount - a.discountAmount - a.paidAmount)
        .clamp(0.0, double.infinity);
    final amtCtrl = TextEditingController(text: balance.toStringAsFixed(0));
    final refCtrl = TextEditingController();
    var mode = 'cash';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Record Fee Payment',
      subtitle:
          '${a.students?['pin_number'] ?? ''} • Balance INR ${balance.toStringAsFixed(0)}',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: amtCtrl,
            label: 'Amount Paid (INR)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Payment Mode',
            height: 40,
            expandTrigger: true,
            value: mode,
            options: const [
              CleanDropdownOption(value: 'cash', label: 'Cash'),
              CleanDropdownOption(value: 'upi', label: 'UPI'),
              CleanDropdownOption(value: 'bank', label: 'Bank Transfer'),
              CleanDropdownOption(value: 'cheque', label: 'Cheque'),
            ],
            onChanged: (v) => setPanel(() => mode = v),
          ),
          const SizedBox(height: 12),
          CatalystTextField(
              controller: refCtrl, label: 'Transaction Reference (optional)'),
        ],
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm recording this fee payment and issuing receipt number.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm Payment',
                variant: CleanButtonVariant.success,
                icon: LucideIcons.circleCheckBig,
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          final res = await ref
                              .read(operationsRepositoryProvider)
                              .recordFeePayment(
                                allocationId: a.id,
                                amountPaid: double.tryParse(amtCtrl.text) ?? 0,
                                paymentMode: mode,
                                transactionRef: refCtrl.text,
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Payment recorded. Receipt: ${res['receipt_number']}',
                              tone: CatalystToastTone.success,
                            );
                          }
                          _load();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, e.toString(),
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    amtCtrl.dispose();
    refCtrl.dispose();
  }

  Future<void> _openConcessionPanel(FeeAllocationItem a) async {
    final discCtrl =
        TextEditingController(text: a.discountAmount.toStringAsFixed(0));
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Fee Concession / Scholarship',
      subtitle: '${a.students?['pin_number'] ?? ''} — ${a.feeStructures?['name'] ?? 'Fee'}',
      width: 420,
      builder: (ctx, _) => CatalystTextField(
        controller: discCtrl,
        label: 'Discount / Concession Amount (INR)',
        keyboardType: TextInputType.number,
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm applying concession to student fee balance.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm Concession',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(operationsRepositoryProvider)
                              .updateFeeDiscount(
                                allocationId: a.id,
                                discountAmount:
                                    double.tryParse(discCtrl.text) ?? 0,
                                assignedAmount: a.assignedAmount,
                                paidAmount: a.paidAmount,
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          _load();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, e.toString(),
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    discCtrl.dispose();
  }

  Future<void> _viewReceiptsPanel(FeeAllocationItem a) async {
    final payments = await ref
        .read(operationsRepositoryProvider)
        .fetchPaymentsForAllocation(a.id);
    final schoolName =
        ref.read(schoolProfileProvider).value?['name']?.toString() ??
            'Catalyst College';
    if (!mounted) return;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Fee Receipts — ${a.students?['pin_number'] ?? ''}',
      subtitle: a.feeStructures?['name']?.toString() ?? 'Fee payments',
      width: 460,
      builder: (ctx, _) {
        final c = ctx.clean;
        if (payments.isEmpty) {
          return Text(
            'No payments recorded yet.',
            style: TextStyle(fontSize: 13, color: c.textMuted),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final p in payments)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.canvasBackground,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: c.borderLight),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.receiptNumber,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            'INR ${p.amountPaid.toStringAsFixed(0)} (${p.paymentMode}) • ${p.paymentDate.toIso8601String().split('T').first}',
                            style: TextStyle(
                              fontSize: 12,
                              color: c.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    CleanButton(
                      label: 'Receipt PDF',
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      onPressed: () async {
                        final bytes =
                            await CatalystPdfService.buildFeeReceiptPdf(
                          collegeName: schoolName,
                          receiptNumber: p.receiptNumber,
                          paymentDate: p.paymentDate
                              .toIso8601String()
                              .split('T')
                              .first,
                          studentName: a.students?['profiles']?['full_name']
                                  ?.toString() ??
                              'Student',
                          pinNumber:
                              a.students?['pin_number']?.toString() ?? '-',
                          feeName:
                              a.feeStructures?['name']?.toString() ?? 'Term Fee',
                          assignedAmount: a.assignedAmount,
                          discountAmount: a.discountAmount,
                          amountPaid: p.amountPaid,
                          totalPaid: a.paidAmount,
                          paymentMode: p.paymentMode,
                          transactionRef: p.transactionRef,
                        );
                        await CatalystPdfService.shareOrPrintPdf(
                          bytes: bytes,
                          filename: '${p.receiptNumber}.pdf',
                        );
                      },
                    ),
                  ],
                ),
              ),
          ],
        );
      },
      footerBuilder: (panelCtx, _) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Close',
            variant: CleanButtonVariant.outline,
            size: CleanButtonSize.compact,
            onPressed: () => Navigator.of(panelCtx).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final students = ref.watch(studentsListProvider).value ?? [];
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Fee Structures',
            subtitle: 'Configured fee templates ready for student allocation',
            trailing: CleanButton(
              label: 'New Fee Structure',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _createFeeStructure(schoolId),
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 120),
                  )
                : CatalystDataTable<FeeStructureItem>(
                    items: _structures,
                    embedded: true,
                    pageSize: 6,
                    emptyTitle: 'No fee structures yet',
                    emptyMessage: 'Create a fee structure above to assign dues.',
                    columns: [
                      CatalystColumn(
                        label: 'Fee Structure',
                        cellBuilder: (_, fs) => Text(
                          fs.name,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Amount',
                        cellBuilder: (_, fs) => Text(
                          'INR ${fs.totalAmount.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Due Date',
                        cellBuilder: (_, fs) => Text(
                          fs.dueDate.toIso8601String().split('T').first,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Actions',
                        numeric: true,
                        cellBuilder: (_, fs) => CleanButton(
                          label: 'Allocate (${students.length})',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: students.isEmpty
                              ? null
                              : () async {
                                  final ok = await _confirmExamOpsAction(
                                    context,
                                    title: 'Allocate Fee Structure',
                                    subtitle: fs.name,
                                    summary:
                                        'Assign ${fs.name} (INR ${fs.totalAmount.toStringAsFixed(0)}) to all ${students.length} enrolled students?',
                                    checkboxText:
                                        'Confirm generating dues for ${students.length} students.',
                                    buttonLabel: 'Confirm Allocation',
                                  );
                                  if (!ok) return;
                                  final count = await ref
                                      .read(operationsRepositoryProvider)
                                      .allocateFeeToSchoolStudents(
                                        schoolId: schoolId,
                                        feeStructureId: fs.id,
                                        amount: fs.totalAmount,
                                        studentIds:
                                            students.map((s) => s.id).toList(),
                                      );
                                  if (context.mounted) {
                                    CatalystToast.show(context,
                                        'Allocated to $count students.',
                                        tone: CatalystToastTone.success);
                                  }
                                  _load();
                                },
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, fs) => Text(
                      '${fs.name} — INR ${fs.totalAmount.toStringAsFixed(0)}',
                      style: TextStyle(color: c.textPrimary),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Student Fee Ledger (${_allocations.length})',
            subtitle: 'Balances, concessions, payment recording & receipts',
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 160),
                  )
                : CatalystDataTable<FeeAllocationItem>(
                    items: _allocations,
                    embedded: true,
                    pageSize: 10,
                    emptyTitle: 'No student allocations',
                    emptyMessage: 'Allocate a fee structure above.',
                    columns: [
                      CatalystColumn(
                        label: 'Student',
                        cellBuilder: (_, a) => Text(
                          '${a.students?['pin_number'] ?? '-'} — ${a.students?['profiles']?['full_name'] ?? 'Student'}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Fee & Paid',
                        cellBuilder: (_, a) => Text(
                          '${a.feeStructures?['name'] ?? 'Fee'} • Paid ${a.paidAmount.toStringAsFixed(0)} / ${(a.assignedAmount - a.discountAmount).toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Status',
                        cellBuilder: (_, a) => CleanStatusBadge(
                          label: a.status.toUpperCase(),
                          tone: a.status == 'paid'
                              ? CleanStatusTone.success
                              : CleanStatusTone.warning,
                        ),
                      ),
                      CatalystColumn(
                        label: 'Actions',
                        numeric: true,
                        cellBuilder: (_, a) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CleanButton(
                              label: 'Concession',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              onPressed: () => _openConcessionPanel(a),
                            ),
                            if (a.paidAmount > 0) ...[
                              const SizedBox(width: 6),
                              CleanButton(
                                label: 'Receipts',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                onPressed: () => _viewReceiptsPanel(a),
                              ),
                            ],
                            if (a.status != 'paid') ...[
                              const SizedBox(width: 6),
                              CleanButton(
                                label: 'Pay',
                                size: CleanButtonSize.compact,
                                onPressed: () => _recordPaymentPanel(a),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, a) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${a.students?['pin_number'] ?? '-'} — ${a.students?['profiles']?['full_name'] ?? 'Student'}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary),
                              ),
                            ),
                            CleanStatusBadge(
                              label: a.status.toUpperCase(),
                              tone: a.status == 'paid'
                                  ? CleanStatusTone.success
                                  : CleanStatusTone.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [
                            CleanButton(
                              label: 'Concession',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              onPressed: () => _openConcessionPanel(a),
                            ),
                            if (a.status != 'paid')
                              CleanButton(
                                label: 'Record Payment',
                                size: CleanButtonSize.compact,
                                onPressed: () => _recordPaymentPanel(a),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AdminCertificatesTab extends ConsumerStatefulWidget {
  const _AdminCertificatesTab();

  @override
  ConsumerState<_AdminCertificatesTab> createState() =>
      _AdminCertificatesTabState();
}

class _AdminCertificatesTabState extends ConsumerState<_AdminCertificatesTab> {
  List<Map<String, dynamic>> _templates = [];
  List<Map<String, dynamic>> _issued = [];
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
      final repo = ref.read(operationsRepositoryProvider);
      final t = await repo.fetchCertificateTemplates(schoolId);
      final c = await repo.fetchSchoolCertificates(schoolId);
      if (mounted) {
        setState(() {
          _templates = t;
          _issued = c;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAddTemplatePanel(String schoolId) async {
    final nameCtrl = TextEditingController(text: 'Bonafide Certificate');
    var type = 'bonafide';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'New Certificate Template',
      subtitle: 'Reusable campus template for PDF & QR issuance',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(controller: nameCtrl, label: 'Template Name'),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Certificate Type',
            height: 40,
            expandTrigger: true,
            value: type,
            options: const [
              CleanDropdownOption(value: 'bonafide', label: 'Bonafide'),
              CleanDropdownOption(value: 'transfer', label: 'Transfer'),
              CleanDropdownOption(value: 'conduct', label: 'Conduct'),
              CleanDropdownOption(value: 'merit', label: 'Merit'),
            ],
            onChanged: (v) => setPanel(() => type = v),
          ),
        ],
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm saving certificate template.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Save',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(operationsRepositoryProvider)
                              .createCertificateTemplate(
                                schoolId: schoolId,
                                name: nameCtrl.text,
                                templateType: type,
                                templateHtml:
                                    '<h1>{{college}}</h1><p>{{student}} ({{pin}})</p>',
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          _load();
                        } catch (e) {
                          setPanel(() => saving = false);
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    nameCtrl.dispose();
  }

  Future<void> _openIssueCertificatePanel(List<dynamic> students) async {
    var tplId = _templates.first['id'].toString();
    var stuId = students.first.id.toString();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Issue Institutional Certificate',
      subtitle: 'Allocates sequential serial number & QR verification token',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Template',
            height: 40,
            expandTrigger: true,
            value: tplId,
            options: [
              for (final t in _templates)
                CleanDropdownOption(
                    value: t['id'].toString(), label: t['name'].toString()),
            ],
            onChanged: (v) => setPanel(() => tplId = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Student',
            height: 40,
            expandTrigger: true,
            value: stuId,
            options: [
              for (final s in students)
                CleanDropdownOption(
                  value: s.id.toString(),
                  label:
                      '${s.pinNumber} — ${s.profiles?['full_name'] ?? 'Student'}',
                ),
            ],
            onChanged: (v) => setPanel(() => stuId = v),
          ),
        ],
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm issuing signed certificate and copying QR verification token.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Issue',
                variant: CleanButtonVariant.success,
                icon: LucideIcons.award,
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          final issued = await ref
                              .read(operationsRepositoryProvider)
                              .issueCertificate(
                                  templateId: tplId, studentId: stuId);
                          await Clipboard.setData(ClipboardData(
                              text: issued['verification_token'].toString()));
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Certificate ${issued['certificate_number']} issued. Token copied.',
                              tone: CatalystToastTone.success,
                            );
                          }
                          _load();
                        } catch (e) {
                          setPanel(() => saving = false);
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final schoolName =
        ref.watch(schoolProfileProvider).value?['name']?.toString() ??
            'Catalyst College';
    final students = ref.watch(studentsListProvider).value ?? [];
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Certificates & QR Verification',
            subtitle: 'Templates, signed digital issuances & public revocation',
            trailing: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CleanButton(
                  label: 'Add Template',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.plus,
                  onPressed: () => _openAddTemplatePanel(schoolId),
                ),
                CleanButton(
                  label: 'Issue Certificate',
                  variant: CleanButtonVariant.success,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.award,
                  onPressed: (_templates.isEmpty || students.isEmpty)
                      ? null
                      : () => _openIssueCertificatePanel(students),
                ),
              ],
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 160),
                  )
                : CatalystDataTable<Map<String, dynamic>>(
                    items: _issued,
                    embedded: true,
                    pageSize: 10,
                    emptyTitle: 'No issued certificates',
                    emptyMessage: _templates.isEmpty
                        ? 'Create a template first, then issue QR-verified certificates.'
                        : 'Use Issue Certificate above to generate signed records.',
                    columns: [
                      CatalystColumn(
                        label: 'Certificate & Student',
                        cellBuilder: (_, cert) {
                          final stuName = cert['students']?['profiles']
                                      ?['full_name']
                                  ?.toString() ??
                              'Student';
                          final pin =
                              cert['students']?['pin_number']?.toString() ?? '-';
                          final tplName = cert['certificate_templates']?['name']
                                  ?.toString() ??
                              'Certificate';
                          return Text(
                            '$tplName — $stuName ($pin)',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: c.textPrimary,
                            ),
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Serial & Date',
                        cellBuilder: (_, cert) => Text(
                          '${cert['certificate_number']} • ${cert['issue_date']}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Status',
                        cellBuilder: (_, cert) {
                          final revoked = cert['is_revoked'] == true;
                          return CleanStatusBadge(
                            label: revoked ? 'Revoked' : 'Valid',
                            tone: revoked
                                ? CleanStatusTone.danger
                                : CleanStatusTone.success,
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Actions',
                        numeric: true,
                        cellBuilder: (_, cert) {
                          final revoked = cert['is_revoked'] == true;
                          final stuName = cert['students']?['profiles']
                                      ?['full_name']
                                  ?.toString() ??
                              'Student';
                          final pin =
                              cert['students']?['pin_number']?.toString() ?? '-';
                          final tplName = cert['certificate_templates']?['name']
                                  ?.toString() ??
                              'Certificate';
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CleanButton(
                                label: 'PDF',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                onPressed: () async {
                                  final bytes = await CatalystPdfService
                                      .buildCertificatePdf(
                                    collegeName: schoolName,
                                    certificateTitle: tplName,
                                    studentName: stuName,
                                    pinNumber: pin,
                                    serialNumber: cert['certificate_number']
                                            ?.toString() ??
                                        '',
                                    verificationToken:
                                        cert['verification_token']?.toString() ??
                                            '',
                                    issueDate:
                                        cert['issue_date']?.toString() ?? '',
                                  );
                                  await CatalystPdfService.shareOrPrintPdf(
                                    bytes: bytes,
                                    filename:
                                        '${cert['certificate_number']}.pdf',
                                  );
                                },
                              ),
                              if (!revoked) ...[
                                const SizedBox(width: 6),
                                CleanButton(
                                  label: 'Revoke',
                                  variant:
                                      CleanButtonVariant.destructiveOutline,
                                  icon: LucideIcons.ban,
                                  size: CleanButtonSize.compact,
                                  onPressed: () async {
                                    final ok = await _confirmExamOpsAction(
                                      context,
                                      title: 'Revoke Certificate',
                                      subtitle:
                                          '${cert['certificate_number']} • $stuName',
                                      summary:
                                          'Revoking marks this certificate as invalid on public QR verification.',
                                      checkboxText:
                                          'Confirm revoking certificate ${cert['certificate_number']}.',
                                      buttonLabel: 'Confirm Revoke',
                                      destructive: true,
                                    );
                                    if (!ok) return;
                                    await ref
                                        .read(operationsRepositoryProvider)
                                        .revokeCertificate(
                                            cert['id'].toString());
                                    _load();
                                  },
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                    mobileCardBuilder: (_, cert) => Text(
                      '${cert['certificate_number']} — ${cert['students']?['pin_number'] ?? ''}',
                      style: TextStyle(color: c.textPrimary),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
