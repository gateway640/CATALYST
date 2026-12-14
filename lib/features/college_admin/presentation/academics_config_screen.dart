import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/domain/academic_models.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';

class AcademicsConfigScreen extends ConsumerStatefulWidget {
  const AcademicsConfigScreen({
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final int initialTab;
  final bool standaloneSection;

  @override
  ConsumerState<AcademicsConfigScreen> createState() =>
      _AcademicsConfigScreenState();
}

class _AcademicsConfigScreenState extends ConsumerState<AcademicsConfigScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 7, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      _YearsTermsTab(),
      _DeptsProgramsTab(),
      _ClassesRoomsTab(),
      _CurriculumTab(),
      _SubjectsSyllabusTab(),
      _TeachingAssignmentsTab(),
      _HolidaysCalendarTab(),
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
            Tab(text: 'Years & Terms'),
            Tab(text: 'Depts & Programs'),
            Tab(text: 'Classes, Sections & Rooms'),
            Tab(text: 'Curriculum'),
            Tab(text: 'Subjects & Syllabus'),
            Tab(text: 'Teaching Assignments'),
            Tab(text: 'Calendar & Holidays'),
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

/// Shared right-side confirmation panel for state-changing academic actions.
Future<bool> _confirmSideAction(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String summary,
  required String confirmCheckboxLabel,
  required String confirmButtonLabel,
  bool destructive = false,
}) async {
  var checked = false;
  final result = await showCleanStatefulSidePanel<bool>(
    context: context,
    title: title,
    subtitle: subtitle,
    width: 420,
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
            confirmCheckboxLabel,
            style:
                TextStyle(fontSize: 12.5, color: panelCtx.clean.textPrimary),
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
              label: confirmButtonLabel,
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
  return result == true;
}

class _YearsTermsTab extends ConsumerWidget {
  const _YearsTermsTab();

  Future<void> _openAddYearPanel(
      BuildContext context, WidgetRef ref, String schoolId) async {
    final ctrl = TextEditingController(text: '2026-27');
    var startDate = DateTime(DateTime.now().year, 7, 1);
    var endDate = DateTime(DateTime.now().year + 1, 5, 31);
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Academic Year',
      subtitle: 'Defines enrollment & examination cycles for the campus',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(controller: ctrl, label: 'Academic Year Name'),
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
                      title: 'Academic Year Start Date',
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
                      title: 'Academic Year End Date',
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
              'Confirm creating academic year.',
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
                        if (ctrl.text.trim().isEmpty) return;
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .createAcademicYear(
                                schoolId: schoolId,
                                name: ctrl.text,
                                startDate: startDate,
                                endDate: endDate,
                              );
                          ref.invalidate(academicYearsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
    ctrl.dispose();
  }

  Future<void> _openAddTermPanel(
    BuildContext context,
    WidgetRef ref,
    String schoolId,
    List<AcademicYear> years,
  ) async {
    if (years.isEmpty) {
      CatalystToast.show(context, 'Create an academic year first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var selectedAy = years.first.id;
    final nameCtrl = TextEditingController(text: 'Semester 1');
    final numCtrl = TextEditingController(text: '1');
    var startDate = DateTime.now();
    var endDate = DateTime.now().add(const Duration(days: 150));
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Term / Semester',
      subtitle: 'Link semester timeline under an academic year',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Academic Year',
            height: 40,
            expandTrigger: true,
            value: selectedAy,
            options: [
              for (final y in years)
                CleanDropdownOption(value: y.id, label: y.name),
            ],
            onChanged: (v) => setPanel(() => selectedAy = v),
          ),
          const SizedBox(height: 12),
          CatalystTextField(controller: nameCtrl, label: 'Term Name'),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: numCtrl,
            label: 'Term Number',
            keyboardType: TextInputType.number,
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
                      title: 'Term Start Date',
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
                      title: 'Term End Date',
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
              'Confirm adding term under selected academic year.',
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
                          await ref.read(academicRepositoryProvider).createTerm(
                                schoolId: schoolId,
                                academicYearId: selectedAy,
                                name: nameCtrl.text,
                                termNumber: int.tryParse(numCtrl.text) ?? 1,
                                startDate: startDate,
                                endDate: endDate,
                              );
                          ref.invalidate(termsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
    numCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final yearsAsync = ref.watch(academicYearsProvider);
    final termsAsync = ref.watch(termsProvider);
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(academicYearsProvider);
        ref.invalidate(termsProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Academic Years',
            subtitle: 'Switch active institutional cycle or provision a new year',
            trailing: CleanButton(
              label: 'Add Year',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openAddYearPanel(context, ref, schoolId),
            ),
            child: yearsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: ShadSkeleton(height: 120),
              ),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(academicYearsProvider),
              ),
              data: (years) => CatalystDataTable<AcademicYear>(
                items: years,
                embedded: true,
                pageSize: 8,
                emptyTitle: 'No academic years',
                emptyMessage: 'Add an academic year to unlock terms and classes.',
                columns: [
                  CatalystColumn(
                    label: 'Academic Year',
                    sortValue: (y) => y.name,
                    cellBuilder: (_, y) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          y.name,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                        if (y.schoolId == null) ...[
                          const SizedBox(width: 8),
                          const CleanStatusBadge(
                            label: 'College-wide',
                            tone: CleanStatusTone.blue,
                          ),
                        ],
                      ],
                    ),
                  ),
                  CatalystColumn(
                    label: 'Status',
                    sortValue: (y) => y.isCurrent ? 'current' : 'archived',
                    cellBuilder: (_, y) => CleanStatusBadge(
                      label: y.isCurrent ? 'Current' : 'Archived',
                      tone: y.isCurrent
                          ? CleanStatusTone.success
                          : CleanStatusTone.neutral,
                    ),
                  ),
                  CatalystColumn(
                    label: 'Actions',
                    numeric: true,
                    cellBuilder: (_, y) => (y.isCurrent || y.schoolId == null)
                        ? const SizedBox.shrink()
                        : CleanButton(
                            label: 'Set Current',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () async {
                              final ok = await _confirmSideAction(
                                context,
                                title: 'Set Current Academic Year',
                                subtitle: y.name,
                                summary:
                                    'Switching current academic year to ${y.name} makes it active for admissions, classes, and default filters.',
                                confirmCheckboxLabel:
                                    'Confirm switching active academic year to ${y.name}.',
                                confirmButtonLabel: 'Confirm Switch',
                              );
                              if (!ok) return;
                              await ref
                                  .read(academicRepositoryProvider)
                                  .setCurrentAcademicYear(schoolId, y.id);
                              ref.invalidate(academicYearsProvider);
                            },
                          ),
                  ),
                ],
                mobileCardBuilder: (_, y) => Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            y.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          if (y.schoolId == null)
                            const CleanStatusBadge(
                              label: 'College-wide',
                              tone: CleanStatusTone.blue,
                            ),
                        ],
                      ),
                    ),
                    CleanStatusBadge(
                      label: y.isCurrent ? 'Current' : 'Archived',
                      tone: y.isCurrent
                          ? CleanStatusTone.success
                          : CleanStatusTone.neutral,
                    ),
                    if (!y.isCurrent && y.schoolId != null) ...[
                      const SizedBox(width: 8),
                      CleanButton(
                        label: 'Activate',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        onPressed: () async {
                          final ok = await _confirmSideAction(
                            context,
                            title: 'Set Current Academic Year',
                            subtitle: y.name,
                            summary: 'Activate ${y.name} as current year?',
                            confirmCheckboxLabel: 'Confirm activation.',
                            confirmButtonLabel: 'Confirm',
                          );
                          if (!ok) return;
                          await ref
                              .read(academicRepositoryProvider)
                              .setCurrentAcademicYear(schoolId, y.id);
                          ref.invalidate(academicYearsProvider);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Terms & Semesters',
            subtitle: 'Active semesters across configured academic years',
            trailing: CleanButton(
              label: 'Add Term',
              variant: CleanButtonVariant.outline,
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openAddTermPanel(
                  context, ref, schoolId, yearsAsync.value ?? []),
            ),
            child: termsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: ShadSkeleton(height: 120),
              ),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(termsProvider),
              ),
              data: (terms) => CatalystDataTable<Term>(
                items: terms,
                embedded: true,
                pageSize: 8,
                emptyTitle: 'No terms configured',
                emptyMessage: 'Add semesters under an academic year.',
                columns: [
                  CatalystColumn(
                    label: 'Term',
                    sortValue: (t) => t.termNumber,
                    cellBuilder: (_, t) => Text(
                      t.name,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Number',
                    sortValue: (t) => t.termNumber,
                    cellBuilder: (_, t) => Text(
                      'Term #${t.termNumber}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: c.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Status',
                    sortValue: (t) => t.isCurrent ? 'active' : 'inactive',
                    cellBuilder: (_, t) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CleanStatusBadge(
                          label: t.isCurrent ? 'Active' : 'Inactive',
                          tone: t.isCurrent
                              ? CleanStatusTone.blue
                              : CleanStatusTone.neutral,
                        ),
                        if (t.schoolId == null) ...[
                          const SizedBox(width: 6),
                          const CleanStatusBadge(
                            label: 'College-wide',
                            tone: CleanStatusTone.blue,
                          ),
                        ],
                      ],
                    ),
                  ),
                  CatalystColumn(
                    label: 'Actions',
                    numeric: true,
                    cellBuilder: (_, t) => (t.isCurrent || t.schoolId == null)
                        ? const SizedBox.shrink()
                        : CleanButton(
                            label: 'Set Active',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () async {
                              final ok = await _confirmSideAction(
                                context,
                                title: 'Set Active Term',
                                subtitle: t.name,
                                summary:
                                    'Set ${t.name} as the current active term for timetables, attendance, and exams?',
                                confirmCheckboxLabel:
                                    'Confirm switching active term to ${t.name}.',
                                confirmButtonLabel: 'Confirm Switch',
                              );
                              if (!ok) return;
                              await ref
                                  .read(academicRepositoryProvider)
                                  .setCurrentTerm(schoolId, t.id);
                              ref.invalidate(termsProvider);
                            },
                          ),
                  ),
                ],
                mobileCardBuilder: (_, t) => Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${t.name} (Term #${t.termNumber})',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    CleanStatusBadge(
                      label: t.isCurrent ? 'Active' : 'Inactive',
                      tone: t.isCurrent
                          ? CleanStatusTone.blue
                          : CleanStatusTone.neutral,
                    ),
                    if (!t.isCurrent && t.schoolId != null) ...[
                      const SizedBox(width: 8),
                      CleanButton(
                        label: 'Activate',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        onPressed: () async {
                          final ok = await _confirmSideAction(
                            context,
                            title: 'Set Active Term',
                            subtitle: t.name,
                            summary: 'Activate ${t.name} as active term?',
                            confirmCheckboxLabel: 'Confirm activation.',
                            confirmButtonLabel: 'Confirm',
                          );
                          if (!ok) return;
                          await ref
                              .read(academicRepositoryProvider)
                              .setCurrentTerm(schoolId, t.id);
                          ref.invalidate(termsProvider);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeptsProgramsTab extends ConsumerWidget {
  const _DeptsProgramsTab();

  Future<void> _openAddDeptPanel(
      BuildContext context, WidgetRef ref, String schoolId) async {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Department',
      subtitle: 'Academic department & faculty home',
      width: 440,
      builder: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(controller: nameCtrl, label: 'Department Name'),
          const SizedBox(height: 12),
          CatalystTextField(
              controller: codeCtrl, label: 'Code (e.g. CSE, ECE)'),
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
              'Confirm creating department.',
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
                        if (nameCtrl.text.trim().isEmpty ||
                            codeCtrl.text.trim().isEmpty) {
                          return;
                        }
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .createDepartment(
                                schoolId: schoolId,
                                name: nameCtrl.text,
                                code: codeCtrl.text,
                              );
                          ref.invalidate(departmentsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
    codeCtrl.dispose();
  }

  Future<void> _openAddProgramPanel(
    BuildContext context,
    WidgetRef ref,
    String schoolId,
    List<Department> depts,
  ) async {
    if (depts.isEmpty) {
      CatalystToast.show(context, 'Create a department first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var deptId = depts.first.id;
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Program / Degree',
      subtitle: 'Degree track belonging to a department',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Department',
            height: 40,
            expandTrigger: true,
            value: deptId,
            options: [
              for (final d in depts)
                CleanDropdownOption(value: d.id, label: '${d.name} (${d.code})'),
            ],
            onChanged: (v) => setPanel(() => deptId = v),
          ),
          const SizedBox(height: 12),
          CatalystTextField(
              controller: nameCtrl, label: 'Program Name (e.g. B.Tech CSE)'),
          const SizedBox(height: 12),
          CatalystTextField(
              controller: codeCtrl, label: 'Code (e.g. BTECH-CSE)'),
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
              'Confirm creating program under selected department.',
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
                          await ref
                              .read(academicRepositoryProvider)
                              .createProgram(
                                schoolId: schoolId,
                                departmentId: deptId,
                                name: nameCtrl.text,
                                code: codeCtrl.text,
                              );
                          ref.invalidate(programsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
    codeCtrl.dispose();
  }

  Future<void> _openAssignHodPanel(
    BuildContext context,
    WidgetRef ref,
    Department dept,
    List<FacultyMember> faculty,
  ) async {
    var selHod = dept.hodFacultyId;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Assign Department HOD',
      subtitle: '${dept.name} (${dept.code})',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String?>(
            label: 'Head of Department',
            height: 40,
            expandTrigger: true,
            value: selHod,
            options: [
              const CleanDropdownOption<String?>(value: null, label: 'None'),
              for (final f in faculty)
                CleanDropdownOption<String?>(
                  value: f.id,
                  label: '${f.profiles?['full_name'] ?? f.employeeId}',
                ),
            ],
            onChanged: (v) => setPanel(() => selHod = v),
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
              'Confirm updating Head of Department for ${dept.code}.',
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
                              .updateDepartmentHod(
                                departmentId: dept.id,
                                hodFacultyId: selHod,
                              );
                          ref.invalidate(departmentsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final deptsAsync = ref.watch(departmentsProvider);
    final progsAsync = ref.watch(programsProvider);
    final faculty = ref.watch(facultyListProvider).value ?? [];
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(departmentsProvider);
        ref.invalidate(programsProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Departments',
            subtitle: 'Institutional departments & assigned HODs',
            trailing: CleanButton(
              label: 'Add Dept',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openAddDeptPanel(context, ref, schoolId),
            ),
            child: deptsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: ShadSkeleton(height: 140),
              ),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(departmentsProvider),
              ),
              data: (depts) => CatalystDataTable<Department>(
                items: depts,
                embedded: true,
                pageSize: 8,
                emptyTitle: 'No departments yet',
                emptyMessage: 'Create a department to organize faculty & programs.',
                columns: [
                  CatalystColumn(
                    label: 'Department',
                    sortValue: (d) => d.name,
                    cellBuilder: (_, d) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          d.name,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        CleanStatusBadge(
                          label: d.code,
                          tone: CleanStatusTone.neutral,
                        ),
                      ],
                    ),
                  ),
                  CatalystColumn(
                    label: 'Head of Department',
                    cellBuilder: (_, d) {
                      final hod = faculty
                          .where((f) => f.id == d.hodFacultyId)
                          .firstOrNull;
                      return Text(
                        hod?.profiles?['full_name']?.toString() ?? 'Not assigned',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: hod != null ? c.textPrimary : c.textMuted,
                        ),
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Actions',
                    numeric: true,
                    cellBuilder: (_, d) => faculty.isEmpty
                        ? const SizedBox.shrink()
                        : CleanButton(
                            label: 'Assign HOD',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () =>
                                _openAssignHodPanel(context, ref, d, faculty),
                          ),
                  ),
                ],
                mobileCardBuilder: (_, d) {
                  final hod = faculty
                      .where((f) => f.id == d.hodFacultyId)
                      .firstOrNull;
                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${d.name} (${d.code})',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              'HOD: ${hod?.profiles?['full_name'] ?? 'Not assigned'}',
                              style: TextStyle(
                                  fontSize: 12, color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      if (faculty.isNotEmpty)
                        CleanButton(
                          label: 'HOD',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () =>
                              _openAssignHodPanel(context, ref, d, faculty),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Programs & Degrees',
            subtitle: 'Undergraduate and graduate programs',
            trailing: CleanButton(
              label: 'Add Program',
              variant: CleanButtonVariant.outline,
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openAddProgramPanel(
                  context, ref, schoolId, deptsAsync.value ?? []),
            ),
            child: progsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: ShadSkeleton(height: 120),
              ),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(programsProvider),
              ),
              data: (progs) => CatalystDataTable<Program>(
                items: progs,
                embedded: true,
                pageSize: 8,
                emptyTitle: 'No programs yet',
                emptyMessage: 'Create a program under a department.',
                columns: [
                  CatalystColumn(
                    label: 'Program',
                    sortValue: (p) => p.name,
                    cellBuilder: (_, p) => Text(
                      p.name,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Code',
                    sortValue: (p) => p.code,
                    cellBuilder: (_, p) => CleanStatusBadge(
                      label: p.code,
                      tone: CleanStatusTone.neutral,
                    ),
                  ),
                  CatalystColumn(
                    label: 'Structure',
                    numeric: true,
                    cellBuilder: (_, p) => Text(
                      '${p.durationYears} yrs / ${p.totalSemesters} sem',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: c.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
                mobileCardBuilder: (_, p) => Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            '${p.durationYears} yrs / ${p.totalSemesters} sem',
                            style: TextStyle(
                                fontSize: 12, color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    CleanStatusBadge(
                      label: p.code,
                      tone: CleanStatusTone.neutral,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassesRoomsTab extends ConsumerWidget {
  const _ClassesRoomsTab();

  Future<void> _openAddClassPanel(
    BuildContext context,
    WidgetRef ref,
    String schoolId,
    List<Program> progs,
    List<AcademicYear> years,
  ) async {
    if (progs.isEmpty || years.isEmpty) {
      CatalystToast.show(context, 'Need at least one Program & Academic Year.',
          tone: CatalystToastTone.warning);
      return;
    }
    var progId = progs.first.id;
    var ayId = years.first.id;
    final nameCtrl = TextEditingController();
    final yrCtrl = TextEditingController(text: '1');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Class',
      subtitle: 'Program cohort linked to an academic year',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          CatalystTextField(
              controller: nameCtrl, label: 'Class Name (e.g. 2nd Year CSE)'),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: yrCtrl,
            label: 'Year Number',
            keyboardType: TextInputType.number,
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
              'Confirm creating class.',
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
                          await ref.read(academicRepositoryProvider).createClass(
                                schoolId: schoolId,
                                programId: progId,
                                academicYearId: ayId,
                                name: nameCtrl.text,
                                yearNumber: int.tryParse(yrCtrl.text) ?? 1,
                              );
                          ref.invalidate(classesProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
    yrCtrl.dispose();
  }

  Future<void> _openAddSectionPanel(
    BuildContext context,
    WidgetRef ref,
    String schoolId,
    List<AcademicClass> classes,
  ) async {
    if (classes.isEmpty) {
      CatalystToast.show(context, 'Create a class first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var classId = classes.first.id;
    final nameCtrl = TextEditingController(text: 'A');
    final capCtrl = TextEditingController(text: '60');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Section',
      subtitle: 'Class subdivision with student seat capacity',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Class',
            height: 40,
            expandTrigger: true,
            value: classId,
            options: [
              for (final cl in classes)
                CleanDropdownOption(value: cl.id, label: cl.name),
            ],
            onChanged: (v) => setPanel(() => classId = v),
          ),
          const SizedBox(height: 12),
          CatalystTextField(
              controller: nameCtrl, label: 'Section Name (e.g. A)'),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: capCtrl,
            label: 'Capacity',
            keyboardType: TextInputType.number,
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
              'Confirm creating section.',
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
                          await ref
                              .read(academicRepositoryProvider)
                              .createSection(
                                schoolId: schoolId,
                                classId: classId,
                                name: nameCtrl.text,
                                capacity: int.tryParse(capCtrl.text) ?? 60,
                              );
                          ref.invalidate(sectionsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
    capCtrl.dispose();
  }

  Future<void> _openAddRoomPanel(
      BuildContext context, WidgetRef ref, String schoolId) async {
    final nameCtrl = TextEditingController();
    final bldgCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Add Classroom / Lab',
      subtitle: 'Physical teaching room for timetable clash detection',
      width: 440,
      builder: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
              controller: nameCtrl, label: 'Room Name (e.g. LH-101)'),
          const SizedBox(height: 12),
          CatalystTextField(controller: bldgCtrl, label: 'Building / Block'),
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
              'Confirm adding room.',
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
                label: 'Confirm & Add',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        setPanel(() => saving = true);
                        try {
                          await ref.read(academicRepositoryProvider).createRoom(
                                schoolId: schoolId,
                                name: nameCtrl.text,
                                building: bldgCtrl.text,
                              );
                          ref.invalidate(roomsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
    bldgCtrl.dispose();
  }

  Future<void> _openAssignClassTeacherPanel(
    BuildContext context,
    WidgetRef ref,
    Section sec,
    List<FacultyMember> faculty,
  ) async {
    var ct = sec.classTeacherFacultyId;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Assign Class Teacher',
      subtitle: 'Section ${sec.name} coordinator',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String?>(
            label: 'Class Teacher',
            height: 40,
            expandTrigger: true,
            value: ct,
            options: [
              const CleanDropdownOption<String?>(
                  value: null, label: 'Unassigned'),
              for (final f in faculty)
                CleanDropdownOption<String?>(
                  value: f.id,
                  label: '${f.profiles?['full_name'] ?? f.employeeId}',
                ),
            ],
            onChanged: (v) => setPanel(() => ct = v),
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
              'Confirm assigning class teacher for Section ${sec.name}.',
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
                              .updateSectionClassTeacher(
                                sectionId: sec.id,
                                classTeacherFacultyId: ct,
                              );
                          ref.invalidate(sectionsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final years = ref.watch(academicYearsProvider).value ?? [];
    final progs = ref.watch(programsProvider).value ?? [];
    final classesAsync = ref.watch(classesProvider);
    final sectionsAsync = ref.watch(sectionsProvider);
    final roomsAsync = ref.watch(roomsProvider);
    final faculty = ref.watch(facultyListProvider).value ?? [];
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(classesProvider);
        ref.invalidate(sectionsProvider);
        ref.invalidate(roomsProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Classes',
            subtitle: 'Program cohorts per study year',
            trailing: CleanButton(
              label: 'Add Class',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () =>
                  _openAddClassPanel(context, ref, schoolId, progs, years),
            ),
            child: CatalystDataTable<AcademicClass>(
              items: classesAsync.value ?? [],
              embedded: true,
              pageSize: 6,
              emptyTitle: 'No classes created',
              emptyMessage: 'Create classes under configured programs.',
              columns: [
                CatalystColumn(
                  label: 'Class',
                  sortValue: (cl) => cl.name,
                  cellBuilder: (_, cl) => Text(
                    cl.name,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                CatalystColumn(
                  label: 'Year',
                  numeric: true,
                  sortValue: (cl) => cl.yearNumber,
                  cellBuilder: (_, cl) => CleanStatusBadge(
                    label: 'Year ${cl.yearNumber}',
                    tone: CleanStatusTone.neutral,
                  ),
                ),
              ],
              mobileCardBuilder: (_, cl) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(cl.name,
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: c.textPrimary)),
                  CleanStatusBadge(
                      label: 'Year ${cl.yearNumber}',
                      tone: CleanStatusTone.neutral),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Sections & Class Teachers',
            subtitle: 'Student groups and assigned faculty mentors',
            trailing: CleanButton(
              label: 'Add Section',
              variant: CleanButtonVariant.outline,
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openAddSectionPanel(
                  context, ref, schoolId, classesAsync.value ?? []),
            ),
            child: CatalystDataTable<Section>(
              items: sectionsAsync.value ?? [],
              embedded: true,
              pageSize: 6,
              emptyTitle: 'No sections created',
              emptyMessage: 'Add sections inside a class.',
              columns: [
                CatalystColumn(
                  label: 'Section',
                  sortValue: (s) => s.name,
                  cellBuilder: (_, s) => Text(
                    'Section ${s.name}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                CatalystColumn(
                  label: 'Capacity',
                  sortValue: (s) => s.capacity,
                  cellBuilder: (_, s) => Text(
                    '${s.capacity} seats',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: c.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                CatalystColumn(
                  label: 'Class Teacher',
                  cellBuilder: (_, s) {
                    final ct = faculty
                        .where((f) => f.id == s.classTeacherFacultyId)
                        .firstOrNull;
                    return Text(
                      ct?.profiles?['full_name']?.toString() ?? 'Unassigned',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: ct != null ? c.textPrimary : c.textMuted,
                      ),
                    );
                  },
                ),
                CatalystColumn(
                  label: 'Actions',
                  numeric: true,
                  cellBuilder: (_, s) => faculty.isEmpty
                      ? const SizedBox.shrink()
                      : CleanButton(
                          label: 'Class Teacher',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () => _openAssignClassTeacherPanel(
                              context, ref, s, faculty),
                        ),
                ),
              ],
              mobileCardBuilder: (_, s) {
                final ct = faculty
                    .where((f) => f.id == s.classTeacherFacultyId)
                    .firstOrNull;
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Section ${s.name} (Cap ${s.capacity})',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary),
                          ),
                          Text(
                            'CT: ${ct?.profiles?['full_name'] ?? 'Unassigned'}',
                            style: TextStyle(
                                fontSize: 12, color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if (faculty.isNotEmpty)
                      CleanButton(
                        label: 'Assign',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        onPressed: () => _openAssignClassTeacherPanel(
                            context, ref, s, faculty),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.all(16),
            title: 'Classrooms & Labs (${roomsAsync.value?.length ?? 0})',
            subtitle: 'Physical teaching locations',
            trailing: CleanButton(
              label: 'Add Room',
              variant: CleanButtonVariant.outline,
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openAddRoomPanel(context, ref, schoolId),
            ),
            child: (roomsAsync.value ?? []).isEmpty
                ? Text(
                    'No rooms registered yet.',
                    style: TextStyle(fontSize: 13, color: c.textMuted),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in roomsAsync.value ?? <Map<String, dynamic>>[])
                        CleanStatusBadge(
                          label: '${r['name']} (${r['building'] ?? 'Main'})',
                          tone: CleanStatusTone.neutral,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _CurriculumTab extends ConsumerStatefulWidget {
  const _CurriculumTab();

  @override
  ConsumerState<_CurriculumTab> createState() => _CurriculumTabState();
}

class _CurriculumTabState extends ConsumerState<_CurriculumTab> {
  List<Map<String, dynamic>> _items = [];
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
      final rows = await ref
          .read(academicRepositoryProvider)
          .fetchProgramSubjects(schoolId);
      if (mounted) setState(() => _items = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAttachPanel(
    String schoolId,
    List<Program> progs,
    List<Subject> subs,
  ) async {
    var progId = progs.first.id;
    var subId = subs.first.id;
    final yrCtrl = TextEditingController(text: '1');
    final termCtrl = TextEditingController(text: '1');
    var isElective = false;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Map Subject to Curriculum',
      subtitle: 'Assign subject to program study year and semester',
      width: 440,
      builder: (ctx, setPanel) {
        final c = ctx.clean;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
              label: 'Subject',
              height: 40,
              expandTrigger: true,
              value: subId,
              options: [
                for (final s in subs)
                  CleanDropdownOption(
                      value: s.id, label: '${s.code} - ${s.name}'),
              ],
              onChanged: (v) => setPanel(() => subId = v),
            ),
            const SizedBox(height: 12),
            CleanResponsiveRow(
              breakpoint: 460,
              spacing: 10,
              children: [
                CatalystTextField(
                  controller: yrCtrl,
                  label: 'Study Year',
                  keyboardType: TextInputType.number,
                ),
                CatalystTextField(
                  controller: termCtrl,
                  label: 'Term / Sem No.',
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.canvasBackground,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: c.borderLight),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Elective Course',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  CleanSwitch(
                    value: isElective,
                    onChanged: (v) => setPanel(() => isElective = v),
                  ),
                ],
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
              'Confirm mapping subject to program curriculum.',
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
                              .createProgramSubject(
                                schoolId: schoolId,
                                programId: progId,
                                subjectId: subId,
                                studyYear: int.tryParse(yrCtrl.text) ?? 1,
                                termNumber: int.tryParse(termCtrl.text) ?? 1,
                                isElective: isElective,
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
    yrCtrl.dispose();
    termCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final progs = ref.watch(programsProvider).value ?? [];
    final subs = ref.watch(subjectsProvider).value ?? [];
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Program Curriculum Mapping',
            subtitle: 'Subjects linked per program study year & term',
            trailing: CleanButton(
              label: 'Attach Subject',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: (progs.isEmpty || subs.isEmpty)
                  ? null
                  : () => _openAttachPanel(schoolId, progs, subs),
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 160),
                  )
                : CatalystDataTable<Map<String, dynamic>>(
                    items: _items,
                    embedded: true,
                    pageSize: 10,
                    emptyTitle: 'No curriculum mappings yet',
                    emptyMessage:
                        'Attach subjects to each program year & semester.',
                    columns: [
                      CatalystColumn(
                        label: 'Program & Year',
                        cellBuilder: (_, row) => Text(
                          '${row['programs']?['code'] ?? ''} • Yr ${row['study_year']} Sem ${row['term_number']}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Subject',
                        cellBuilder: (_, row) => Text(
                          '${row['subjects']?['code'] ?? ''} ${row['subjects']?['name'] ?? ''}',
                          style:
                              TextStyle(fontSize: 13, color: c.textSecondary),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Kind',
                        cellBuilder: (_, row) => CleanStatusBadge(
                          label: row['is_elective'] == true
                              ? 'Elective'
                              : 'Core',
                          tone: row['is_elective'] == true
                              ? CleanStatusTone.warning
                              : CleanStatusTone.neutral,
                        ),
                      ),
                      CatalystColumn(
                        label: 'Actions',
                        numeric: true,
                        cellBuilder: (_, row) => IconButton(
                          tooltip: 'Remove mapping',
                          icon: Icon(LucideIcons.trash2,
                              size: 15, color: c.destructive),
                          onPressed: () async {
                            final ok = await _confirmSideAction(
                              context,
                              title: 'Remove Curriculum Link',
                              subtitle:
                                  '${row['subjects']?['code'] ?? ''} ${row['subjects']?['name'] ?? ''}',
                              summary:
                                  'Remove this subject from ${row['programs']?['code'] ?? ''} Yr ${row['study_year']} Sem ${row['term_number']}?',
                              confirmCheckboxLabel:
                                  'Confirm removing this curriculum mapping.',
                              confirmButtonLabel: 'Remove',
                              destructive: true,
                            );
                            if (!ok) return;
                            await ref
                                .read(academicRepositoryProvider)
                                .deleteProgramSubject(row['id'].toString());
                            _load();
                          },
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, row) => Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${row['subjects']?['code'] ?? ''} ${row['subjects']?['name'] ?? ''}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary),
                              ),
                              Text(
                                '${row['programs']?['code'] ?? ''} Yr ${row['study_year']} Sem ${row['term_number']}',
                                style: TextStyle(
                                    fontSize: 12, color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(LucideIcons.trash2,
                              size: 15, color: c.destructive),
                          onPressed: () async {
                            final ok = await _confirmSideAction(
                              context,
                              title: 'Remove Curriculum Link',
                              subtitle:
                                  '${row['subjects']?['code'] ?? ''}',
                              summary: 'Remove curriculum mapping?',
                              confirmCheckboxLabel: 'Confirm removal.',
                              confirmButtonLabel: 'Remove',
                              destructive: true,
                            );
                            if (!ok) return;
                            await ref
                                .read(academicRepositoryProvider)
                                .deleteProgramSubject(row['id'].toString());
                            _load();
                          },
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

class _SubjectsSyllabusTab extends ConsumerWidget {
  const _SubjectsSyllabusTab();

  Future<void> _openCreateSubjectPanel(
    BuildContext context,
    WidgetRef ref,
    String schoolId,
    List<Department> depts,
  ) async {
    if (depts.isEmpty) {
      CatalystToast.show(context, 'Create a department first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var deptId = depts.first.id;
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final credCtrl = TextEditingController(text: '3.0');
    var type = 'theory';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Subject',
      subtitle: 'Catalog course used in curriculum, timetables & exams',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Department',
            height: 40,
            expandTrigger: true,
            value: deptId,
            options: [
              for (final d in depts)
                CleanDropdownOption(value: d.id, label: d.name),
            ],
            onChanged: (v) => setPanel(() => deptId = v),
          ),
          const SizedBox(height: 12),
          CatalystTextField(controller: nameCtrl, label: 'Subject Name'),
          const SizedBox(height: 12),
          CleanResponsiveRow(
            breakpoint: 460,
            spacing: 10,
            children: [
              CatalystTextField(
                  controller: codeCtrl, label: 'Subject Code'),
              CatalystTextField(
                controller: credCtrl,
                label: 'Credits',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Subject Type',
            height: 40,
            expandTrigger: true,
            value: type,
            options: const [
              CleanDropdownOption(value: 'theory', label: 'Theory'),
              CleanDropdownOption(value: 'lab', label: 'Lab'),
              CleanDropdownOption(value: 'elective', label: 'Elective'),
              CleanDropdownOption(value: 'project', label: 'Project'),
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
              'Confirm adding subject to department catalog.',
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
                          await ref
                              .read(academicRepositoryProvider)
                              .createSubject(
                                schoolId: schoolId,
                                departmentId: deptId,
                                name: nameCtrl.text,
                                code: codeCtrl.text,
                                type: type,
                                credits: double.tryParse(credCtrl.text) ?? 3.0,
                              );
                          ref.invalidate(subjectsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
    codeCtrl.dispose();
    credCtrl.dispose();
  }

  Future<void> _openSyllabusPanel(
      BuildContext context, WidgetRef ref, Subject subject) async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    final repo = ref.read(academicRepositoryProvider);
    final units = await repo.fetchSyllabusUnits(subject.id);
    if (!context.mounted) return;
    final unitNoCtrl = TextEditingController(text: '${units.length + 1}');
    final titleCtrl = TextEditingController();
    final topicsCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Syllabus Units — ${subject.code}',
      subtitle: subject.name,
      width: 480,
      builder: (ctx, _) {
        final c = ctx.clean;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (units.isEmpty)
              Text(
                'No syllabus units defined yet. Units power student AI Exam Prep.',
                style: TextStyle(fontSize: 12.5, color: c.textMuted),
              )
            else
              for (final u in units)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.canvasBackground,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(color: c.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Unit ${u['unit_number']}: ${u['title']}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Topics: ${(u['topics_json'] as List? ?? []).join(', ')}',
                        style:
                            TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 16),
            const ShadDivider(),
            const SizedBox(height: 14),
            Text(
              'Add / Update Unit',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            CleanResponsiveRow(
              breakpoint: 440,
              spacing: 10,
              flexes: const [1, 3],
              children: [
                CatalystTextField(
                  controller: unitNoCtrl,
                  label: 'Unit #',
                  keyboardType: TextInputType.number,
                ),
                CatalystTextField(
                    controller: titleCtrl, label: 'Unit Title'),
              ],
            ),
            const SizedBox(height: 10),
            CatalystTextField(
              controller: topicsCtrl,
              label: 'Topics (comma-separated)',
              hint: 'Trees, Graphs, Shortest Path, MST',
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
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm saving syllabus unit for ${subject.code}.',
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
                label: 'Close',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Save Unit',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        if (titleCtrl.text.trim().isEmpty) return;
                        setPanel(() => saving = true);
                        try {
                          await repo.createSyllabusUnit(
                            schoolId: schoolId,
                            subjectId: subject.id,
                            unitNumber: int.tryParse(unitNoCtrl.text) ?? 1,
                            title: titleCtrl.text,
                            topics: topicsCtrl.text
                                .split(',')
                                .map((e) => e.trim())
                                .where((e) => e.isNotEmpty)
                                .toList(),
                          );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          if (context.mounted) {
                            CatalystToast.show(context, 'Syllabus unit saved.',
                                tone: CatalystToastTone.success);
                          }
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
                            CatalystToast.show(
                                context, 'Failed to save unit: $e',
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
    unitNoCtrl.dispose();
    titleCtrl.dispose();
    topicsCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final depts = ref.watch(departmentsProvider).value ?? [];
    final subjectsAsync = ref.watch(subjectsProvider);
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(subjectsProvider),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Subjects & Syllabus',
            subtitle: 'Course catalog and structured AI-ready syllabus units',
            trailing: CleanButton(
              label: 'Add Subject',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () =>
                  _openCreateSubjectPanel(context, ref, schoolId, depts),
            ),
            child: subjectsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: ShadSkeleton(height: 160),
              ),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(subjectsProvider),
              ),
              data: (subs) => CatalystDataTable<Subject>(
                items: subs,
                embedded: true,
                pageSize: 10,
                emptyTitle: 'No subjects yet',
                emptyMessage: 'Create subjects and map their syllabus units.',
                columns: [
                  CatalystColumn(
                    label: 'Subject',
                    sortValue: (s) => s.code,
                    cellBuilder: (_, s) => Text(
                      '${s.code} — ${s.name}',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Type',
                    sortValue: (s) => s.type,
                    cellBuilder: (_, s) => CleanStatusBadge(
                      label: s.type,
                      tone: CleanStatusTone.neutral,
                    ),
                  ),
                  CatalystColumn(
                    label: 'Credits',
                    sortValue: (s) => s.credits,
                    cellBuilder: (_, s) => Text(
                      '${s.credits}',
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
                    cellBuilder: (_, s) => CleanButton(
                      label: 'Syllabus Units',
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      onPressed: () => _openSyllabusPanel(context, ref, s),
                    ),
                  ),
                ],
                mobileCardBuilder: (_, s) => Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.code} — ${s.name}',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary),
                          ),
                          Text(
                            'Type: ${s.type} • Credits: ${s.credits}',
                            style: TextStyle(
                                fontSize: 12, color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    CleanButton(
                      label: 'Syllabus',
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      onPressed: () => _openSyllabusPanel(context, ref, s),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeachingAssignmentsTab extends ConsumerWidget {
  const _TeachingAssignmentsTab();

  Future<void> _openAssignFacultyPanel(
    BuildContext context,
    WidgetRef ref,
    String schoolId,
    List<FacultyMember> faculty,
    List<Subject> subjects,
    List<Section> sections,
    List<Term> terms,
  ) async {
    if (faculty.isEmpty ||
        subjects.isEmpty ||
        sections.isEmpty ||
        terms.isEmpty) {
      CatalystToast.show(
        context,
        'Need Faculty, Subject, Section, and Term before assigning.',
        tone: CatalystToastTone.warning,
      );
      return;
    }
    var facId = faculty.first.id;
    var subId = subjects.first.id;
    var secId = sections.first.id;
    var termId = terms.first.id;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Map Faculty to Subject & Section',
      subtitle: 'Required before faculty can build timetables or mark attendance',
      width: 460,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Faculty',
            height: 40,
            expandTrigger: true,
            value: facId,
            options: [
              for (final f in faculty)
                CleanDropdownOption(
                  value: f.id,
                  label:
                      '${f.profiles?['full_name'] ?? f.employeeId} (${f.employeeId})',
                ),
            ],
            onChanged: (v) => setPanel(() => facId = v),
          ),
          const SizedBox(height: 12),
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
              'Confirm assigning selected faculty to this class and subject.',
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
                label: 'Confirm & Assign',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .createTeachingAssignment(
                                schoolId: schoolId,
                                facultyId: facId,
                                subjectId: subId,
                                sectionId: secId,
                                termId: termId,
                              );
                          ref.invalidate(teachingAssignmentsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (context.mounted) {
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final faculty = ref.watch(facultyListProvider).value ?? [];
    final subjects = ref.watch(subjectsProvider).value ?? [];
    final sections = ref.watch(sectionsProvider).value ?? [];
    final terms = ref.watch(termsProvider).value ?? [];
    final assignmentsAsync = ref.watch(teachingAssignmentsProvider);
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(teachingAssignmentsProvider),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Teaching Assignments',
            subtitle: 'Faculty-to-subject-to-section mapping for each term',
            trailing: CleanButton(
              label: 'Assign Faculty',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openAssignFacultyPanel(
                  context, ref, schoolId, faculty, subjects, sections, terms),
            ),
            child: assignmentsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: ShadSkeleton(height: 160),
              ),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(teachingAssignmentsProvider),
              ),
              data: (list) => CatalystDataTable<Map<String, dynamic>>(
                items: list,
                embedded: true,
                pageSize: 10,
                emptyTitle: 'No teaching assignments',
                emptyMessage: 'Map faculty members to subjects and sections.',
                columns: [
                  CatalystColumn(
                    label: 'Subject',
                    cellBuilder: (_, row) {
                      final sub = row['subjects'] as Map<String, dynamic>?;
                      return Text(
                        '${sub?['code'] ?? ''} ${sub?['name'] ?? ''}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: c.textPrimary,
                        ),
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Class & Section',
                    cellBuilder: (_, row) {
                      final sec = row['sections'] as Map<String, dynamic>?;
                      return Text(
                        '${sec?['classes']?['name'] ?? ''} (${sec?['name'] ?? ''})',
                        style:
                            TextStyle(fontSize: 12.5, color: c.textSecondary),
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Faculty',
                    cellBuilder: (_, row) {
                      final facName = (row['faculty']?['profiles']?['full_name'] ??
                              row['faculty']?['employee_id'] ??
                              'Faculty')
                          .toString();
                      return CleanStatusBadge(
                        label: facName,
                        tone: CleanStatusTone.blue,
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Term',
                    numeric: true,
                    cellBuilder: (_, row) {
                      final term = row['terms'] as Map<String, dynamic>?;
                      return CleanStatusBadge(
                        label: term?['name']?.toString() ?? '-',
                        tone: CleanStatusTone.neutral,
                      );
                    },
                  ),
                ],
                mobileCardBuilder: (_, row) {
                  final facName = (row['faculty']?['profiles']?['full_name'] ??
                          row['faculty']?['employee_id'] ??
                          'Faculty')
                      .toString();
                  final sub = row['subjects'] as Map<String, dynamic>?;
                  final sec = row['sections'] as Map<String, dynamic>?;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${sub?['code'] ?? ''} ${sub?['name'] ?? ''}',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, color: c.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${sec?['classes']?['name'] ?? ''} (${sec?['name'] ?? ''}) • $facName',
                        style: TextStyle(
                            fontSize: 12.5, color: c.textSecondary),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HolidaysCalendarTab extends ConsumerStatefulWidget {
  const _HolidaysCalendarTab();

  @override
  ConsumerState<_HolidaysCalendarTab> createState() =>
      _HolidaysCalendarTabState();
}

class _HolidaysCalendarTabState extends ConsumerState<_HolidaysCalendarTab> {
  List<Map<String, dynamic>> _holidays = [];
  List<Map<String, dynamic>> _events = [];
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
      final repo = ref.read(academicRepositoryProvider);
      final h = await repo.fetchHolidays(schoolId);
      final ev = await repo.fetchCalendarEvents(schoolId);
      if (mounted) {
        setState(() {
          _holidays = h;
          _events = ev;
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _openAddHolidayPanel(String schoolId) async {
    final titleCtrl = TextEditingController();
    var picked = DateTime.now().add(const Duration(days: 7));
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Add Institutional Holiday',
      subtitle: 'Calendar day excluded from attendance expectations',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(controller: titleCtrl, label: 'Holiday Name'),
          const SizedBox(height: 12),
          CleanButton(
            label: 'Date: ${picked.toIso8601String().split('T').first}',
            variant: CleanButtonVariant.outline,
            size: CleanButtonSize.compact,
            icon: LucideIcons.calendar,
            onPressed: () async {
              final d = await showCleanDateTimePanel(
                context: ctx,
                initialDateTime: picked,
                includeTime: false,
                allowPastDates: true,
                title: 'Holiday Date',
                subtitle: 'Choose institutional holiday date',
              );
              if (d != null) setPanel(() => picked = d);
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
              'Confirm adding holiday to academic calendar.',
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
                        if (titleCtrl.text.trim().isEmpty) return;
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .createHoliday(
                                schoolId: schoolId,
                                date: picked,
                                title: titleCtrl.text,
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
    titleCtrl.dispose();
  }

  Future<void> _openAddEventPanel(String schoolId, List<Term> terms) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var evType = 'event';
    var start = DateTime.now().add(const Duration(days: 3));
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'New Academic Calendar Event',
      subtitle: 'Broadcast key college milestones and deadlines',
      width: 440,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(controller: titleCtrl, label: 'Event Title'),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Event Type',
            height: 40,
            expandTrigger: true,
            value: evType,
            options: const [
              CleanDropdownOption(value: 'event', label: 'Campus Event'),
              CleanDropdownOption(
                  value: 'exam_period', label: 'Exam Window'),
              CleanDropdownOption(
                  value: 'deadline', label: 'Submission Deadline'),
            ],
            onChanged: (v) => setPanel(() => evType = v),
          ),
          const SizedBox(height: 12),
          CleanButton(
            label: 'Date: ${start.toIso8601String().split('T').first}',
            variant: CleanButtonVariant.outline,
            size: CleanButtonSize.compact,
            icon: LucideIcons.calendar,
            onPressed: () async {
              final d = await showCleanDateTimePanel(
                context: ctx,
                initialDateTime: start,
                includeTime: false,
                allowPastDates: true,
                title: 'Calendar Event Date',
                subtitle: 'Choose date for this event',
              );
              if (d != null) setPanel(() => start = d);
            },
          ),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: descCtrl,
            label: 'Description (optional)',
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
              'Confirm publishing event to institutional calendar.',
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
                        if (titleCtrl.text.trim().isEmpty) return;
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(academicRepositoryProvider)
                              .createCalendarEvent(
                                schoolId: schoolId,
                                termId: terms.isNotEmpty ? terms.first.id : null,
                                title: titleCtrl.text,
                                description: descCtrl.text,
                                startAt: start,
                                endAt: start.add(const Duration(hours: 4)),
                                eventType: evType,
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
    titleCtrl.dispose();
    descCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final terms = ref.watch(termsProvider).value ?? [];
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Academic Calendar Events',
            subtitle: 'Exam windows, deadlines & college milestones',
            trailing: CleanButton(
              label: 'Add Event',
              icon: LucideIcons.calendarPlus,
              size: CleanButtonSize.compact,
              onPressed: () => _openAddEventPanel(schoolId, terms),
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 140),
                  )
                : CatalystDataTable<Map<String, dynamic>>(
                    items: _events,
                    embedded: true,
                    pageSize: 6,
                    emptyTitle: 'No academic events',
                    emptyMessage: 'Schedule upcoming deadlines and exam windows.',
                    columns: [
                      CatalystColumn(
                        label: 'Event',
                        cellBuilder: (_, ev) => Text(
                          ev['title'].toString(),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Type',
                        cellBuilder: (_, ev) => CleanStatusBadge(
                          label: ev['event_type'].toString(),
                          tone: CleanStatusTone.blue,
                        ),
                      ),
                      CatalystColumn(
                        label: 'Date',
                        cellBuilder: (_, ev) => Text(
                          (ev['start_at'] ?? '').toString().split('T').first,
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
                        cellBuilder: (_, ev) => IconButton(
                          tooltip: 'Delete event',
                          icon: Icon(LucideIcons.trash2,
                              size: 15, color: c.destructive),
                          onPressed: () async {
                            final ok = await _confirmSideAction(
                              context,
                              title: 'Delete Calendar Event',
                              subtitle: ev['title'].toString(),
                              summary:
                                  'Delete event "${ev['title']}" from the academic calendar?',
                              confirmCheckboxLabel: 'Confirm deletion.',
                              confirmButtonLabel: 'Delete',
                              destructive: true,
                            );
                            if (!ok) return;
                            await ref
                                .read(academicRepositoryProvider)
                                .deleteCalendarEvent(ev['id'].toString());
                            _load();
                          },
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, ev) => Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ev['title'].toString(),
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary),
                              ),
                              Text(
                                '${(ev['start_at'] ?? '').toString().split('T').first} • ${ev['event_type']}',
                                style: TextStyle(
                                    fontSize: 12, color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(LucideIcons.trash2,
                              size: 15, color: c.destructive),
                          onPressed: () async {
                            final ok = await _confirmSideAction(
                              context,
                              title: 'Delete Event',
                              subtitle: ev['title'].toString(),
                              summary: 'Delete calendar event?',
                              confirmCheckboxLabel: 'Confirm delete.',
                              confirmButtonLabel: 'Delete',
                              destructive: true,
                            );
                            if (!ok) return;
                            await ref
                                .read(academicRepositoryProvider)
                                .deleteCalendarEvent(ev['id'].toString());
                            _load();
                          },
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Academic Holidays & Observances',
              subtitle:
                  'College-wide holidays and school non-working days (policy overrides: ${(ref.watch(bootControllerProvider).value?.allowSchoolPolicyOverrides ?? false) ? 'Enabled' : 'Super Admin Only'})',
              trailing: CleanButton(
                label: 'Add Holiday',
                variant: CleanButtonVariant.outline,
                icon: LucideIcons.plus,
                size: CleanButtonSize.compact,
                onPressed: () => _openAddHolidayPanel(schoolId),
              ),
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ShadSkeleton(height: 120),
                    )
                  : CatalystDataTable<Map<String, dynamic>>(
                      items: _holidays,
                      embedded: true,
                      pageSize: 6,
                      emptyTitle: 'No holidays scheduled',
                      emptyMessage: 'Add public, college, or school holidays here.',
                      columns: [
                        CatalystColumn(
                          label: 'Holiday',
                          cellBuilder: (_, h) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                h['title'].toString(),
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: c.textPrimary,
                                ),
                              ),
                              if (h['school_id'] == null) ...[
                                const SizedBox(width: 8),
                                const CleanStatusBadge(
                                  label: 'College-wide',
                                  tone: CleanStatusTone.blue,
                                ),
                              ],
                            ],
                          ),
                        ),
                      CatalystColumn(
                        label: 'Date',
                        numeric: true,
                        cellBuilder: (_, h) => CleanStatusBadge(
                          label: h['holiday_date'].toString(),
                          tone: CleanStatusTone.neutral,
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, h) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          h['title'].toString(),
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary),
                        ),
                        CleanStatusBadge(
                          label: h['holiday_date'].toString(),
                          tone: CleanStatusTone.neutral,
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
