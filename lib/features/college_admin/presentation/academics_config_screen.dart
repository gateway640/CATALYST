import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/domain/academic_models.dart';
import '../../academic/presentation/academic_providers.dart';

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

class _YearsTermsTab extends ConsumerWidget {
  const _YearsTermsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collegeId = ref.watch(collegeIdProvider);
    final yearsAsync = ref.watch(academicYearsProvider);
    final termsAsync = ref.watch(termsProvider);
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          runSpacing: CatalystSpacing.s8,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Academic Years & Terms',
                style: Theme.of(context).textTheme.headlineSmall),
            Wrap(
              spacing: CatalystSpacing.s8,
              children: [
                CatalystButton(
                  label: 'Add Year',
                  icon: LucideIcons.plus,
                  onPressed: () async {
                    final ctrl = TextEditingController(text: '2026-27');
                    final ok = await showCatalystDialog<bool>(
                      context: context,
                      title: 'Create Academic Year',
                      content: CatalystTextField(
                          controller: ctrl, label: 'Academic Year Name'),
                      actions: [
                        CatalystButton(
                          label: 'Cancel',
                          variant: CatalystButtonVariant.ghost,
                          onPressed: () => Navigator.pop(context, false),
                        ),
                        CatalystButton(
                          label: 'Create',
                          onPressed: () => Navigator.pop(context, true),
                        ),
                      ],
                    );
                    if (ok == true && ctrl.text.trim().isNotEmpty) {
                      await ref
                          .read(academicRepositoryProvider)
                          .createAcademicYear(
                            collegeId: collegeId,
                            name: ctrl.text,
                            startDate: DateTime(DateTime.now().year, 7, 1),
                            endDate: DateTime(DateTime.now().year + 1, 5, 31),
                          );
                      ref.invalidate(academicYearsProvider);
                    }
                  },
                ),
                CatalystButton(
                  label: 'Add Term',
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.plus,
                  onPressed: () async {
                    final years = yearsAsync.value ?? [];
                    if (years.isEmpty) {
                      CatalystToast.show(context, 'Create an academic year first.',
                          tone: CatalystToastTone.warning);
                      return;
                    }
                    var selectedAy = years.first.id;
                    final nameCtrl = TextEditingController(text: 'Semester 1');
                    final numCtrl = TextEditingController(text: '1');
                    final ok = await showCatalystDialog<bool>(
                      context: context,
                      title: 'Create Term / Semester',
                      content: StatefulBuilder(
                        builder: (ctx, setD) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue: selectedAy,
                              decoration: const InputDecoration(
                                  labelText: 'Academic Year'),
                              items: years
                                  .map((y) => DropdownMenuItem(
                                      value: y.id, child: Text(y.name)))
                                  .toList(),
                              onChanged: (v) =>
                                  setD(() => selectedAy = v ?? selectedAy),
                            ),
                            const SizedBox(height: CatalystSpacing.s12),
                            CatalystTextField(
                                controller: nameCtrl, label: 'Term Name'),
                            const SizedBox(height: CatalystSpacing.s12),
                            CatalystTextField(
                              controller: numCtrl,
                              label: 'Term Number',
                              keyboardType: TextInputType.number,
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
                          label: 'Create',
                          onPressed: () => Navigator.pop(context, true),
                        ),
                      ],
                    );
                    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
                      await ref.read(academicRepositoryProvider).createTerm(
                            collegeId: collegeId,
                            academicYearId: selectedAy,
                            name: nameCtrl.text,
                            termNumber: int.tryParse(numCtrl.text) ?? 1,
                            startDate: DateTime.now(),
                            endDate: DateTime.now().add(const Duration(days: 150)),
                          );
                      ref.invalidate(termsProvider);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        yearsAsync.when(
          loading: () => const CatalystLoadingState(message: 'Loading years...'),
          error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(academicYearsProvider)),
          data: (years) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Academic Years',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: CatalystSpacing.s8),
              if (years.isEmpty)
                const CatalystEmptyState(
                    icon: LucideIcons.calendar,
                    title: 'No academic years',
                    message: 'Add an academic year to unlock terms and classes.')
              else
                ...years.map((y) => Padding(
                      padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                      child: CatalystCard(
                        child: Wrap(
                          spacing: CatalystSpacing.s12,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(y.name,
                                style: Theme.of(context).textTheme.titleMedium),
                            Wrap(
                              spacing: CatalystSpacing.s8,
                              children: [
                                CatalystBadge(
                                  label: y.isCurrent ? 'CURRENT' : 'ARCHIVED',
                                  tone: y.isCurrent
                                      ? CatalystBadgeTone.success
                                      : CatalystBadgeTone.neutral,
                                ),
                                if (!y.isCurrent)
                                  CatalystButton(
                                    label: 'Set Current',
                                    variant: CatalystButtonVariant.secondary,
                                    size: CatalystButtonSize.compact,
                                    onPressed: () async {
                                      await ref
                                          .read(academicRepositoryProvider)
                                          .setCurrentAcademicYear(
                                              collegeId, y.id);
                                      ref.invalidate(academicYearsProvider);
                                    },
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )),
            ],
          ),
        ),
        const SizedBox(height: CatalystSpacing.s20),
        termsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (e, _) => Text('Terms error: $e'),
          data: (terms) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Terms / Semesters',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: CatalystSpacing.s8),
              ...terms.map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                    child: CatalystCard(
                      child: Wrap(
                        spacing: CatalystSpacing.s12,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('${t.name} (Term #${t.termNumber})',
                              style: Theme.of(context).textTheme.titleMedium),
                          Wrap(
                            spacing: CatalystSpacing.s8,
                            children: [
                              CatalystBadge(
                                label: t.isCurrent ? 'ACTIVE' : 'INACTIVE',
                                tone: t.isCurrent
                                    ? CatalystBadgeTone.accent
                                    : CatalystBadgeTone.neutral,
                              ),
                              if (!t.isCurrent)
                                CatalystButton(
                                  label: 'Set Active',
                                  variant: CatalystButtonVariant.secondary,
                                  size: CatalystButtonSize.compact,
                                  onPressed: () async {
                                    await ref
                                        .read(academicRepositoryProvider)
                                        .setCurrentTerm(collegeId, t.id);
                                    ref.invalidate(termsProvider);
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeptsProgramsTab extends ConsumerWidget {
  const _DeptsProgramsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collegeId = ref.watch(collegeIdProvider);
    final deptsAsync = ref.watch(departmentsProvider);
    final progsAsync = ref.watch(programsProvider);
    final faculty = ref.watch(facultyListProvider).value ?? [];
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          runSpacing: CatalystSpacing.s8,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Departments & Programs',
                style: Theme.of(context).textTheme.headlineSmall),
            Wrap(
              spacing: CatalystSpacing.s8,
              children: [
                CatalystButton(
                  label: 'Add Dept',
                  icon: LucideIcons.plus,
                  onPressed: () async {
                    final nameCtrl = TextEditingController();
                    final codeCtrl = TextEditingController();
                    final ok = await showCatalystDialog<bool>(
                      context: context,
                      title: 'Create Department',
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CatalystTextField(
                              controller: nameCtrl, label: 'Department Name'),
                          const SizedBox(height: CatalystSpacing.s12),
                          CatalystTextField(
                              controller: codeCtrl,
                              label: 'Code (e.g. CSE, ECE)'),
                        ],
                      ),
                      actions: [
                        CatalystButton(
                          label: 'Cancel',
                          variant: CatalystButtonVariant.ghost,
                          onPressed: () => Navigator.pop(context, false),
                        ),
                        CatalystButton(
                          label: 'Create',
                          onPressed: () => Navigator.pop(context, true),
                        ),
                      ],
                    );
                    if (ok == true &&
                        nameCtrl.text.trim().isNotEmpty &&
                        codeCtrl.text.trim().isNotEmpty) {
                      await ref
                          .read(academicRepositoryProvider)
                          .createDepartment(
                            collegeId: collegeId,
                            name: nameCtrl.text,
                            code: codeCtrl.text,
                          );
                      ref.invalidate(departmentsProvider);
                    }
                  },
                ),
                CatalystButton(
                  label: 'Add Program',
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.plus,
                  onPressed: () async {
                    final depts = deptsAsync.value ?? [];
                    if (depts.isEmpty) {
                      CatalystToast.show(context, 'Create a department first.',
                          tone: CatalystToastTone.warning);
                      return;
                    }
                    var deptId = depts.first.id;
                    final nameCtrl = TextEditingController();
                    final codeCtrl = TextEditingController();
                    final ok = await showCatalystDialog<bool>(
                      context: context,
                      title: 'Create Program / Degree',
                      content: StatefulBuilder(
                        builder: (ctx, setD) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue: deptId,
                              decoration: const InputDecoration(
                                  labelText: 'Department'),
                              items: depts
                                  .map((d) => DropdownMenuItem(
                                      value: d.id,
                                      child: Text('${d.name} (${d.code})')))
                                  .toList(),
                              onChanged: (v) =>
                                  setD(() => deptId = v ?? deptId),
                            ),
                            const SizedBox(height: CatalystSpacing.s12),
                            CatalystTextField(
                                controller: nameCtrl,
                                label: 'Program Name (e.g. B.Tech CSE)'),
                            const SizedBox(height: CatalystSpacing.s12),
                            CatalystTextField(
                                controller: codeCtrl,
                                label: 'Code (e.g. BTECH-CSE)'),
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
                          label: 'Create',
                          onPressed: () => Navigator.pop(context, true),
                        ),
                      ],
                    );
                    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
                      await ref.read(academicRepositoryProvider).createProgram(
                            collegeId: collegeId,
                            departmentId: deptId,
                            name: nameCtrl.text,
                            code: codeCtrl.text,
                          );
                      ref.invalidate(programsProvider);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        deptsAsync.when(
          loading: () =>
              const CatalystLoadingState(message: 'Loading departments...'),
          error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(departmentsProvider)),
          data: (depts) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Departments (${depts.length})',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: CatalystSpacing.s8),
              ...depts.map((d) {
                final hod = faculty
                    .where((f) => f.id == d.hodFacultyId)
                    .firstOrNull;
                return Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                  child: CatalystCard(
                    child: Wrap(
                      spacing: CatalystSpacing.s12,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.name,
                                style: Theme.of(context).textTheme.titleMedium),
                            Text(
                              'HOD: ${hod?.profiles?['full_name'] ?? 'Not assigned'}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: CatalystSpacing.s8,
                          children: [
                            CatalystBadge(label: d.code),
                            if (faculty.isNotEmpty)
                              CatalystButton(
                                label: 'Assign HOD',
                                variant: CatalystButtonVariant.secondary,
                                size: CatalystButtonSize.compact,
                                onPressed: () async {
                                  var selHod = d.hodFacultyId;
                                  final ok = await showCatalystDialog<bool>(
                                    context: context,
                                    title: 'Assign Department HOD — ${d.code}',
                                    content: StatefulBuilder(
                                      builder: (ctx, setD) =>
                                          DropdownButtonFormField<String?>(
                                        initialValue: selHod,
                                        decoration: const InputDecoration(
                                            labelText: 'Head of Department'),
                                        items: [
                                          const DropdownMenuItem<String?>(
                                              value: null,
                                              child: Text('None')),
                                          ...faculty.map((f) =>
                                              DropdownMenuItem<String?>(
                                                value: f.id,
                                                child: Text(
                                                    '${f.profiles?['full_name'] ?? f.employeeId}'),
                                              )),
                                        ],
                                        onChanged: (v) =>
                                            setD(() => selHod = v),
                                      ),
                                    ),
                                    actions: [
                                      CatalystButton(
                                          label: 'Cancel',
                                          variant: CatalystButtonVariant.ghost,
                                          onPressed: () =>
                                              Navigator.pop(context, false)),
                                      CatalystButton(
                                          label: 'Save',
                                          onPressed: () =>
                                              Navigator.pop(context, true)),
                                    ],
                                  );
                                  if (ok == true) {
                                    await ref
                                        .read(academicRepositoryProvider)
                                        .updateDepartmentHod(
                                          departmentId: d.id,
                                          hodFacultyId: selHod,
                                        );
                                    ref.invalidate(departmentsProvider);
                                  }
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: CatalystSpacing.s20),
        progsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (e, _) => Text('Error: $e'),
          data: (progs) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Programs (${progs.length})',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: CatalystSpacing.s8),
              ...progs.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                    child: CatalystCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              '${p.name} (${p.durationYears} yrs / ${p.totalSemesters} sem)',
                              style: Theme.of(context).textTheme.titleMedium),
                          CatalystBadge(label: p.code),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}

class _ClassesRoomsTab extends ConsumerWidget {
  const _ClassesRoomsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collegeId = ref.watch(collegeIdProvider);
    final years = ref.watch(academicYearsProvider).value ?? [];
    final progs = ref.watch(programsProvider).value ?? [];
    final classesAsync = ref.watch(classesProvider);
    final sectionsAsync = ref.watch(sectionsProvider);
    final roomsAsync = ref.watch(roomsProvider);
    final faculty = ref.watch(facultyListProvider).value ?? [];
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s8,
          runSpacing: CatalystSpacing.s8,
          children: [
            CatalystButton(
              label: 'Add Class',
              icon: LucideIcons.plus,
              onPressed: () async {
                if (progs.isEmpty || years.isEmpty) {
                  CatalystToast.show(
                      context, 'Need at least one Program & Academic Year.',
                      tone: CatalystToastTone.warning);
                  return;
                }
                var progId = progs.first.id;
                var ayId = years.first.id;
                final nameCtrl = TextEditingController();
                final yrCtrl = TextEditingController(text: '1');
                final ok = await showCatalystDialog<bool>(
                  context: context,
                  title: 'Create Class',
                  content: StatefulBuilder(
                    builder: (ctx, setD) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: progId,
                          decoration:
                              const InputDecoration(labelText: 'Program'),
                          items: progs
                              .map((p) => DropdownMenuItem(
                                  value: p.id, child: Text(p.name)))
                              .toList(),
                          onChanged: (v) => setD(() => progId = v ?? progId),
                        ),
                        const SizedBox(height: CatalystSpacing.s12),
                        DropdownButtonFormField<String>(
                          initialValue: ayId,
                          decoration:
                              const InputDecoration(labelText: 'Academic Year'),
                          items: years
                              .map((y) => DropdownMenuItem(
                                  value: y.id, child: Text(y.name)))
                              .toList(),
                          onChanged: (v) => setD(() => ayId = v ?? ayId),
                        ),
                        const SizedBox(height: CatalystSpacing.s12),
                        CatalystTextField(
                            controller: nameCtrl,
                            label: 'Class Name (e.g. 2nd Year CSE)'),
                        const SizedBox(height: CatalystSpacing.s12),
                        CatalystTextField(
                            controller: yrCtrl,
                            label: 'Year Number',
                            keyboardType: TextInputType.number),
                      ],
                    ),
                  ),
                  actions: [
                    CatalystButton(
                        label: 'Cancel',
                        variant: CatalystButtonVariant.ghost,
                        onPressed: () => Navigator.pop(context, false)),
                    CatalystButton(
                        label: 'Create',
                        onPressed: () => Navigator.pop(context, true)),
                  ],
                );
                if (ok == true && nameCtrl.text.trim().isNotEmpty) {
                  await ref.read(academicRepositoryProvider).createClass(
                        collegeId: collegeId,
                        programId: progId,
                        academicYearId: ayId,
                        name: nameCtrl.text,
                        yearNumber: int.tryParse(yrCtrl.text) ?? 1,
                      );
                  ref.invalidate(classesProvider);
                }
              },
            ),
            CatalystButton(
              label: 'Add Section',
              variant: CatalystButtonVariant.secondary,
              icon: LucideIcons.plus,
              onPressed: () async {
                final classes = classesAsync.value ?? [];
                if (classes.isEmpty) {
                  CatalystToast.show(context, 'Create a class first.',
                      tone: CatalystToastTone.warning);
                  return;
                }
                var classId = classes.first.id;
                final nameCtrl = TextEditingController(text: 'A');
                final capCtrl = TextEditingController(text: '60');
                final ok = await showCatalystDialog<bool>(
                  context: context,
                  title: 'Create Section',
                  content: StatefulBuilder(
                    builder: (ctx, setD) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: classId,
                          decoration: const InputDecoration(labelText: 'Class'),
                          items: classes
                              .map((c) => DropdownMenuItem(
                                  value: c.id, child: Text(c.name)))
                              .toList(),
                          onChanged: (v) => setD(() => classId = v ?? classId),
                        ),
                        const SizedBox(height: CatalystSpacing.s12),
                        CatalystTextField(
                            controller: nameCtrl, label: 'Section Name (e.g. A)'),
                        const SizedBox(height: CatalystSpacing.s12),
                        CatalystTextField(
                            controller: capCtrl,
                            label: 'Capacity',
                            keyboardType: TextInputType.number),
                      ],
                    ),
                  ),
                  actions: [
                    CatalystButton(
                        label: 'Cancel',
                        variant: CatalystButtonVariant.ghost,
                        onPressed: () => Navigator.pop(context, false)),
                    CatalystButton(
                        label: 'Create',
                        onPressed: () => Navigator.pop(context, true)),
                  ],
                );
                if (ok == true && nameCtrl.text.trim().isNotEmpty) {
                  await ref.read(academicRepositoryProvider).createSection(
                        collegeId: collegeId,
                        classId: classId,
                        name: nameCtrl.text,
                        capacity: int.tryParse(capCtrl.text) ?? 60,
                      );
                  ref.invalidate(sectionsProvider);
                }
              },
            ),
            CatalystButton(
              label: 'Add Room',
              variant: CatalystButtonVariant.secondary,
              icon: LucideIcons.plus,
              onPressed: () async {
                final nameCtrl = TextEditingController();
                final bldgCtrl = TextEditingController();
                final ok = await showCatalystDialog<bool>(
                  context: context,
                  title: 'Add Classroom / Lab',
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CatalystTextField(
                          controller: nameCtrl, label: 'Room Name (e.g. LH-101)'),
                      const SizedBox(height: CatalystSpacing.s12),
                      CatalystTextField(
                          controller: bldgCtrl, label: 'Building / Block'),
                    ],
                  ),
                  actions: [
                    CatalystButton(
                        label: 'Cancel',
                        variant: CatalystButtonVariant.ghost,
                        onPressed: () => Navigator.pop(context, false)),
                    CatalystButton(
                        label: 'Add',
                        onPressed: () => Navigator.pop(context, true)),
                  ],
                );
                if (ok == true && nameCtrl.text.trim().isNotEmpty) {
                  await ref.read(academicRepositoryProvider).createRoom(
                        collegeId: collegeId,
                        name: nameCtrl.text,
                        building: bldgCtrl.text,
                      );
                  ref.invalidate(roomsProvider);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        Text('Classes (${classesAsync.value?.length ?? 0})',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: CatalystSpacing.s8),
        ...?(classesAsync.value?.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
              child: CatalystCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(c.name, style: Theme.of(context).textTheme.titleMedium),
                    CatalystBadge(label: 'Year ${c.yearNumber}'),
                  ],
                ),
              ),
            ))),
        const SizedBox(height: CatalystSpacing.s16),
        Text('Sections (${sectionsAsync.value?.length ?? 0})',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: CatalystSpacing.s8),
        for (final s in sectionsAsync.value ?? <Section>[])
          Padding(
            padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
            child: CatalystCard(
              child: Wrap(
                spacing: CatalystSpacing.s12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Section ${s.name} (Capacity ${s.capacity})',
                          style: Theme.of(context).textTheme.titleSmall),
                      Text(
                        'Class Teacher: ${faculty.where((f) => f.id == s.classTeacherFacultyId).firstOrNull?.profiles?['full_name'] ?? 'Unassigned'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  if (faculty.isNotEmpty)
                    CatalystButton(
                      label: 'Class Teacher',
                      variant: CatalystButtonVariant.secondary,
                      size: CatalystButtonSize.compact,
                      onPressed: () async {
                        var ct = s.classTeacherFacultyId;
                        final ok = await showCatalystDialog<bool>(
                          context: context,
                          title: 'Assign Class Teacher — Section ${s.name}',
                          content: StatefulBuilder(
                            builder: (ctx, setD) =>
                                DropdownButtonFormField<String?>(
                              initialValue: ct,
                              decoration: const InputDecoration(
                                  labelText: 'Class Teacher'),
                              items: [
                                const DropdownMenuItem<String?>(
                                    value: null, child: Text('Unassigned')),
                                ...faculty.map((f) => DropdownMenuItem<String?>(
                                      value: f.id,
                                      child: Text(
                                          '${f.profiles?['full_name'] ?? f.employeeId}'),
                                    )),
                              ],
                              onChanged: (v) => setD(() => ct = v),
                            ),
                          ),
                          actions: [
                            CatalystButton(
                                label: 'Cancel',
                                variant: CatalystButtonVariant.ghost,
                                onPressed: () => Navigator.pop(context, false)),
                            CatalystButton(
                                label: 'Save',
                                onPressed: () => Navigator.pop(context, true)),
                          ],
                        );
                        if (ok == true) {
                          await ref
                              .read(academicRepositoryProvider)
                              .updateSectionClassTeacher(
                                sectionId: s.id,
                                classTeacherFacultyId: ct,
                              );
                          ref.invalidate(sectionsProvider);
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: CatalystSpacing.s16),
        Text('Rooms (${roomsAsync.value?.length ?? 0})',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: CatalystSpacing.s8),
        Wrap(
          spacing: CatalystSpacing.s8,
          runSpacing: CatalystSpacing.s8,
          children: [
            for (final r in roomsAsync.value ?? <Map<String, dynamic>>[])
              CatalystBadge(
                label: '${r['name']} (${r['building'] ?? 'Main'})',
              ),
          ],
        ),
      ],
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    setState(() => _loading = true);
    try {
      final rows = await ref
          .read(academicRepositoryProvider)
          .fetchProgramSubjects(collegeId);
      if (mounted) setState(() => _items = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    final progs = ref.watch(programsProvider).value ?? [];
    final subs = ref.watch(subjectsProvider).value ?? [];
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Program Curriculum Mapping',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'Attach Subject to Program',
              icon: LucideIcons.plus,
              onPressed: (progs.isEmpty || subs.isEmpty)
                  ? null
                  : () async {
                      var progId = progs.first.id;
                      var subId = subs.first.id;
                      final yrCtrl = TextEditingController(text: '1');
                      final termCtrl = TextEditingController(text: '1');
                      var isElective = false;
                      final ok = await showCatalystDialog<bool>(
                        context: context,
                        title: 'Map Subject to Curriculum',
                        content: StatefulBuilder(
                          builder: (ctx, setD) => Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DropdownButtonFormField<String>(
                                initialValue: progId,
                                decoration:
                                    const InputDecoration(labelText: 'Program'),
                                items: progs
                                    .map((p) => DropdownMenuItem(
                                        value: p.id, child: Text(p.name)))
                                    .toList(),
                                onChanged: (v) =>
                                    setD(() => progId = v ?? progId),
                              ),
                              const SizedBox(height: CatalystSpacing.s8),
                              DropdownButtonFormField<String>(
                                initialValue: subId,
                                decoration:
                                    const InputDecoration(labelText: 'Subject'),
                                items: subs
                                    .map((s) => DropdownMenuItem(
                                        value: s.id,
                                        child: Text('${s.code} - ${s.name}')))
                                    .toList(),
                                onChanged: (v) =>
                                    setD(() => subId = v ?? subId),
                              ),
                              const SizedBox(height: CatalystSpacing.s8),
                              Row(
                                children: [
                                  Expanded(
                                    child: CatalystTextField(
                                      controller: yrCtrl,
                                      label: 'Study Year',
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                  const SizedBox(width: CatalystSpacing.s8),
                                  Expanded(
                                    child: CatalystTextField(
                                      controller: termCtrl,
                                      label: 'Term/Sem No.',
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                ],
                              ),
                              CheckboxListTile(
                                value: isElective,
                                title: const Text('Elective Course'),
                                onChanged: (v) =>
                                    setD(() => isElective = v ?? false),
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
                              label: 'Save',
                              onPressed: () => Navigator.pop(context, true)),
                        ],
                      );
                      if (ok == true) {
                        await ref
                            .read(academicRepositoryProvider)
                            .createProgramSubject(
                              collegeId: collegeId,
                              programId: progId,
                              subjectId: subId,
                              studyYear: int.tryParse(yrCtrl.text) ?? 1,
                              termNumber: int.tryParse(termCtrl.text) ?? 1,
                              isElective: isElective,
                            );
                        _load();
                      }
                    },
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading program curriculum...')
        else if (_items.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.layers,
            title: 'No curriculum mappings yet',
            message: 'Attach subjects to each program year & semester.',
          )
        else
          ..._items.map((row) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${row['programs']?['code'] ?? ''} Yr ${row['study_year']} Sem ${row['term_number']}  ->  ${row['subjects']?['code'] ?? ''} ${row['subjects']?['name'] ?? ''}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      Row(
                        children: [
                          if (row['is_elective'] == true)
                            const Padding(
                              padding: EdgeInsets.only(right: CatalystSpacing.s8),
                              child: CatalystBadge(label: 'ELECTIVE'),
                            ),
                          IconButton(
                            icon: const Icon(LucideIcons.trash2, size: 16),
                            onPressed: () async {
                              await ref
                                  .read(academicRepositoryProvider)
                                  .deleteProgramSubject(row['id'].toString());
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

class _SubjectsSyllabusTab extends ConsumerWidget {
  const _SubjectsSyllabusTab();

  Future<void> _openSyllabusModal(
      BuildContext context, WidgetRef ref, Subject subject) async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    final repo = ref.read(academicRepositoryProvider);
    final units = await repo.fetchSyllabusUnits(subject.id);
    if (!context.mounted) return;
    final unitNoCtrl = TextEditingController(text: '${units.length + 1}');
    final titleCtrl = TextEditingController();
    final topicsCtrl = TextEditingController();

    await showCatalystDialog<void>(
      context: context,
      maxWidth: 620,
      title: 'Syllabus Units — ${subject.code}: ${subject.name}',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (units.isEmpty)
                const Text(
                    'No syllabus units defined yet. Units power the student AI Exam Prep assistant.')
              else
                ...units.map((u) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: CatalystSpacing.s8),
                      child: CatalystCard(
                        padding: const EdgeInsets.all(CatalystSpacing.s12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Unit ${u['unit_number']}: ${u['title']}',
                                style: Theme.of(ctx).textTheme.titleSmall),
                            const SizedBox(height: CatalystSpacing.s4),
                            Text(
                              'Topics: ${(u['topics_json'] as List? ?? []).join(', ')}',
                              style: Theme.of(ctx).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    )),
              const Divider(height: CatalystSpacing.s24),
              Text('Add / Update Unit',
                  style: Theme.of(ctx).textTheme.titleSmall),
              const SizedBox(height: CatalystSpacing.s8),
              Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: CatalystTextField(
                      controller: unitNoCtrl,
                      label: 'Unit #',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  Expanded(
                    child: CatalystTextField(
                      controller: titleCtrl,
                      label: 'Unit Title',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: CatalystSpacing.s8),
              CatalystTextField(
                controller: topicsCtrl,
                label: 'Topics (comma-separated)',
                hint: 'Trees, Graphs, Shortest Path, MST',
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Close',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
        ),
        CatalystButton(
          label: 'Save Unit',
          onPressed: () async {
            if (titleCtrl.text.trim().isEmpty) return;
            try {
              await repo.createSyllabusUnit(
                collegeId: collegeId,
                subjectId: subject.id,
                unitNumber: int.tryParse(unitNoCtrl.text) ?? 1,
                title: titleCtrl.text,
                topics: topicsCtrl.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList(),
              );
              if (context.mounted && Navigator.of(context).canPop()) {
                Navigator.pop(context);
              }
            } catch (e) {
              if (context.mounted) {
                CatalystToast.show(context, 'Failed to save unit: $e',
                    tone: CatalystToastTone.danger);
              }
            }
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collegeId = ref.watch(collegeIdProvider);
    final depts = ref.watch(departmentsProvider).value ?? [];
    final subjectsAsync = ref.watch(subjectsProvider);
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Subjects & Syllabus',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'Add Subject',
              icon: LucideIcons.plus,
              onPressed: () async {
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
                final ok = await showCatalystDialog<bool>(
                  context: context,
                  title: 'Create Subject',
                  content: StatefulBuilder(
                    builder: (ctx, setD) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: deptId,
                          decoration:
                              const InputDecoration(labelText: 'Department'),
                          items: depts
                              .map((d) => DropdownMenuItem(
                                  value: d.id, child: Text(d.name)))
                              .toList(),
                          onChanged: (v) => setD(() => deptId = v ?? deptId),
                        ),
                        const SizedBox(height: CatalystSpacing.s12),
                        CatalystTextField(
                            controller: nameCtrl, label: 'Subject Name'),
                        const SizedBox(height: CatalystSpacing.s12),
                        Row(
                          children: [
                            Expanded(
                              child: CatalystTextField(
                                  controller: codeCtrl, label: 'Subject Code'),
                            ),
                            const SizedBox(width: CatalystSpacing.s12),
                            Expanded(
                              child: CatalystTextField(
                                controller: credCtrl,
                                label: 'Credits',
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: CatalystSpacing.s12),
                        DropdownButtonFormField<String>(
                          initialValue: type,
                          decoration: const InputDecoration(labelText: 'Type'),
                          items: const [
                            DropdownMenuItem(
                                value: 'theory', child: Text('Theory')),
                            DropdownMenuItem(value: 'lab', child: Text('Lab')),
                            DropdownMenuItem(
                                value: 'elective', child: Text('Elective')),
                            DropdownMenuItem(
                                value: 'project', child: Text('Project')),
                          ],
                          onChanged: (v) => setD(() => type = v ?? 'theory'),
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
                        label: 'Create',
                        onPressed: () => Navigator.pop(context, true)),
                  ],
                );
                if (ok == true && nameCtrl.text.trim().isNotEmpty) {
                  await ref.read(academicRepositoryProvider).createSubject(
                        collegeId: collegeId,
                        departmentId: deptId,
                        name: nameCtrl.text,
                        code: codeCtrl.text,
                        type: type,
                        credits: double.tryParse(credCtrl.text) ?? 3.0,
                      );
                  ref.invalidate(subjectsProvider);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        subjectsAsync.when(
          loading: () =>
              const CatalystLoadingState(message: 'Loading subjects...'),
          error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(subjectsProvider)),
          data: (subs) => subs.isEmpty
              ? const CatalystEmptyState(
                  icon: LucideIcons.bookOpen,
                  title: 'No subjects yet',
                  message: 'Create subjects and map their syllabus units.',
                )
              : Column(
                  children: subs
                      .map((s) => Padding(
                            padding: const EdgeInsets.only(
                                bottom: CatalystSpacing.s8),
                            child: CatalystCard(
                              child: Wrap(
                                spacing: CatalystSpacing.s12,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('${s.code} — ${s.name}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium),
                                      Text(
                                        'Type: ${s.type}  |  Credits: ${s.credits}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                  CatalystButton(
                                    label: 'Syllabus Units',
                                    variant: CatalystButtonVariant.secondary,
                                    size: CatalystButtonSize.compact,
                                    onPressed: () =>
                                        _openSyllabusModal(context, ref, s),
                                  ),
                                ],
                              ),
                            ),
                          ))
                      .toList(),
                ),
        ),
      ],
    );
  }
}

class _TeachingAssignmentsTab extends ConsumerWidget {
  const _TeachingAssignmentsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collegeId = ref.watch(collegeIdProvider);
    final faculty = ref.watch(facultyListProvider).value ?? [];
    final subjects = ref.watch(subjectsProvider).value ?? [];
    final sections = ref.watch(sectionsProvider).value ?? [];
    final terms = ref.watch(termsProvider).value ?? [];
    final assignmentsAsync = ref.watch(teachingAssignmentsProvider);
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Teaching Assignments',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'Assign Faculty',
              icon: LucideIcons.plus,
              onPressed: () async {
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
                final ok = await showCatalystDialog<bool>(
                  context: context,
                  title: 'Map Faculty to Subject & Section',
                  content: StatefulBuilder(
                    builder: (ctx, setD) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: facId,
                          decoration:
                              const InputDecoration(labelText: 'Faculty'),
                          items: faculty
                              .map((f) => DropdownMenuItem(
                                  value: f.id,
                                  child: Text(
                                      '${f.profiles?['full_name'] ?? f.employeeId} (${f.employeeId})')))
                              .toList(),
                          onChanged: (v) => setD(() => facId = v ?? facId),
                        ),
                        const SizedBox(height: CatalystSpacing.s12),
                        DropdownButtonFormField<String>(
                          initialValue: subId,
                          decoration:
                              const InputDecoration(labelText: 'Subject'),
                          items: subjects
                              .map((s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text('${s.code} — ${s.name}')))
                              .toList(),
                          onChanged: (v) => setD(() => subId = v ?? subId),
                        ),
                        const SizedBox(height: CatalystSpacing.s12),
                        DropdownButtonFormField<String>(
                          initialValue: secId,
                          decoration:
                              const InputDecoration(labelText: 'Section'),
                          items: sections
                              .map((s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text('Section ${s.name}')))
                              .toList(),
                          onChanged: (v) => setD(() => secId = v ?? secId),
                        ),
                        const SizedBox(height: CatalystSpacing.s12),
                        DropdownButtonFormField<String>(
                          initialValue: termId,
                          decoration: const InputDecoration(labelText: 'Term'),
                          items: terms
                              .map((t) => DropdownMenuItem(
                                  value: t.id, child: Text(t.name)))
                              .toList(),
                          onChanged: (v) => setD(() => termId = v ?? termId),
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
                        label: 'Assign',
                        onPressed: () => Navigator.pop(context, true)),
                  ],
                );
                if (ok == true) {
                  await ref
                      .read(academicRepositoryProvider)
                      .createTeachingAssignment(
                        collegeId: collegeId,
                        facultyId: facId,
                        subjectId: subId,
                        sectionId: secId,
                        termId: termId,
                      );
                  ref.invalidate(teachingAssignmentsProvider);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        assignmentsAsync.when(
          loading: () =>
              const CatalystLoadingState(message: 'Loading assignments...'),
          error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(teachingAssignmentsProvider)),
          data: (list) => list.isEmpty
              ? const CatalystEmptyState(
                  icon: LucideIcons.link,
                  title: 'No teaching assignments',
                  message: 'Map faculty members to subjects and sections.',
                )
              : Column(
                  children: list.map((row) {
                    final facName = (row['faculty']?['profiles']?['full_name'] ??
                            row['faculty']?['employee_id'] ??
                            'Faculty')
                        .toString();
                    final sub = row['subjects'] as Map<String, dynamic>?;
                    final sec = row['sections'] as Map<String, dynamic>?;
                    final term = row['terms'] as Map<String, dynamic>?;
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: CatalystSpacing.s8),
                      child: CatalystCard(
                        child: Wrap(
                          spacing: CatalystSpacing.s12,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Text(
                              '${sub?['code'] ?? ''} ${sub?['name'] ?? ''}  ->  ${sec?['classes']?['name'] ?? ''} (${sec?['name'] ?? ''})',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Wrap(
                              spacing: CatalystSpacing.s8,
                              children: [
                                CatalystBadge(
                                    label: facName,
                                    tone: CatalystBadgeTone.accent),
                                if (term != null)
                                  CatalystBadge(label: term['name'].toString()),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(academicRepositoryProvider);
      final h = await repo.fetchHolidays(collegeId);
      final ev = await repo.fetchCalendarEvents(collegeId);
      if (mounted) {
        setState(() {
          _holidays = h;
          _events = ev;
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    final terms = ref.watch(termsProvider).value ?? [];
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Academic Calendar & Holidays',
                style: Theme.of(context).textTheme.headlineSmall),
            Wrap(
              spacing: CatalystSpacing.s8,
              children: [
                CatalystButton(
                  label: 'Add Holiday',
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.plus,
                  onPressed: () async {
                    final titleCtrl = TextEditingController();
                    var picked = DateTime.now().add(const Duration(days: 7));
                    final ok = await showCatalystDialog<bool>(
                      context: context,
                      title: 'Add Institutional Holiday',
                      content: StatefulBuilder(
                        builder: (ctx, setD) => Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CatalystTextField(
                                controller: titleCtrl, label: 'Holiday Name'),
                            const SizedBox(height: CatalystSpacing.s12),
                            CatalystButton(
                              label:
                                  'Date: ${picked.toIso8601String().split('T').first}',
                              variant: CatalystButtonVariant.secondary,
                              onPressed: () async {
                                final d = await showDatePicker(
                                  context: ctx,
                                  firstDate: DateTime(2024),
                                  lastDate: DateTime(2030),
                                  initialDate: picked,
                                );
                                if (d != null) setD(() => picked = d);
                              },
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
                            label: 'Save',
                            onPressed: () => Navigator.pop(context, true)),
                      ],
                    );
                    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
                      await ref.read(academicRepositoryProvider).createHoliday(
                            collegeId: collegeId,
                            date: picked,
                            title: titleCtrl.text,
                          );
                      _load();
                    }
                  },
                ),
                CatalystButton(
                  label: 'Add Calendar Event',
                  icon: LucideIcons.calendarPlus,
                  onPressed: () async {
                    final titleCtrl = TextEditingController();
                    final descCtrl = TextEditingController();
                    var evType = 'event';
                    var start = DateTime.now().add(const Duration(days: 3));
                    final ok = await showCatalystDialog<bool>(
                      context: context,
                      title: 'New Academic Calendar Event',
                      content: StatefulBuilder(
                        builder: (ctx, setD) => Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CatalystTextField(
                                controller: titleCtrl, label: 'Event Title'),
                            const SizedBox(height: CatalystSpacing.s8),
                            DropdownButtonFormField<String>(
                              initialValue: evType,
                              decoration: const InputDecoration(
                                  labelText: 'Event Type'),
                              items: const [
                                DropdownMenuItem(
                                    value: 'event', child: Text('Campus Event')),
                                DropdownMenuItem(
                                    value: 'exam_period',
                                    child: Text('Exam Window')),
                                DropdownMenuItem(
                                    value: 'deadline',
                                    child: Text('Submission Deadline')),
                              ],
                              onChanged: (v) =>
                                  setD(() => evType = v ?? 'event'),
                            ),
                            const SizedBox(height: CatalystSpacing.s8),
                            CatalystButton(
                              label:
                                  'Date: ${start.toIso8601String().split('T').first}',
                              variant: CatalystButtonVariant.secondary,
                              onPressed: () async {
                                final d = await showDatePicker(
                                  context: ctx,
                                  firstDate: DateTime(2024),
                                  lastDate: DateTime(2030),
                                  initialDate: start,
                                );
                                if (d != null) setD(() => start = d);
                              },
                            ),
                            const SizedBox(height: CatalystSpacing.s8),
                            CatalystTextField(
                                controller: descCtrl,
                                label: 'Description (optional)',
                                maxLines: 2),
                          ],
                        ),
                      ),
                      actions: [
                        CatalystButton(
                            label: 'Cancel',
                            variant: CatalystButtonVariant.ghost,
                            onPressed: () => Navigator.pop(context, false)),
                        CatalystButton(
                            label: 'Save Event',
                            onPressed: () => Navigator.pop(context, true)),
                      ],
                    );
                    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
                      await ref
                          .read(academicRepositoryProvider)
                          .createCalendarEvent(
                            collegeId: collegeId,
                            termId: terms.isNotEmpty ? terms.first.id : null,
                            title: titleCtrl.text,
                            description: descCtrl.text,
                            startAt: start,
                            endAt: start.add(const Duration(hours: 4)),
                            eventType: evType,
                          );
                      _load();
                    }
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading calendar...')
        else ...[
          Text('Calendar Events (${_events.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          if (_events.isEmpty)
            const Text('No academic calendar events scheduled.')
          else
            ..._events.map((ev) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                  child: CatalystCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ev['title'].toString(),
                                  style:
                                      Theme.of(context).textTheme.titleSmall),
                              Text(
                                '${(ev['start_at'] ?? '').toString().split('T').first} | ${ev['event_type']}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(LucideIcons.trash2, size: 16),
                          onPressed: () async {
                            await ref
                                .read(academicRepositoryProvider)
                                .deleteCalendarEvent(ev['id'].toString());
                            _load();
                          },
                        ),
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: CatalystSpacing.s20),
          Text('Holidays (${_holidays.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          if (_holidays.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.calendarOff,
              title: 'No holidays scheduled',
              message: 'Add public or college holidays here.',
            )
          else
            ..._holidays.map((h) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                  child: CatalystCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(h['title'].toString(),
                            style: Theme.of(context).textTheme.titleMedium),
                        CatalystBadge(label: h['holiday_date'].toString()),
                      ],
                    ),
                  ),
                )),
        ],
      ],
    );
  }
}
