import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/ui/catalyst_tokens.dart';
import '../../../core/ui/widgets/catalyst_badge.dart';
import '../../../core/ui/widgets/catalyst_button.dart';
import '../../../core/ui/widgets/catalyst_card.dart';
import '../../../core/ui/widgets/catalyst_overlays.dart';
import '../../../core/ui/widgets/catalyst_states.dart';
import '../../../core/ui/widgets/catalyst_text_field.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';

class AcademicsConfigScreen extends ConsumerStatefulWidget {
  const AcademicsConfigScreen({super.key});

  @override
  ConsumerState<AcademicsConfigScreen> createState() =>
      _AcademicsConfigScreenState();
}

class _AcademicsConfigScreenState extends ConsumerState<AcademicsConfigScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            CatalystSpacing.s24,
            CatalystSpacing.s24,
            CatalystSpacing.s24,
            0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Academic Structure',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Configure academic years, departments, programs, and subjects',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: CatalystSpacing.s16),
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Academic Years'),
            Tab(text: 'Departments'),
            Tab(text: 'Programs & Classes'),
            Tab(text: 'Subjects'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: const [
              _AcademicYearsTab(),
              _DepartmentsTab(),
              _ProgramsClassesTab(),
              _SubjectsTab(),
            ],
          ),
        ),
      ],
    );
  }
}

class _AcademicYearsTab extends ConsumerWidget {
  const _AcademicYearsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yearsAsync = ref.watch(academicYearsProvider);
    final collegeId = ref.watch(collegeIdProvider);

    return yearsAsync.when(
      loading: () => const Center(child: CatalystSkeletonLoader(height: 200)),
      error: (err, _) => CatalystErrorState(
        message: err.toString(),
        onRetry: () => ref.invalidate(academicYearsProvider),
      ),
      data: (years) {
        return Padding(
          padding: const EdgeInsets.all(CatalystSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${years.length} Academic Years',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  CatalystButton(
                    label: 'Add Year',
                    icon: LucideIcons.plus,
                    onPressed: collegeId == null
                        ? null
                        : () => _showAddYearDialog(context, ref, collegeId),
                  ),
                ],
              ),
              const SizedBox(height: CatalystSpacing.s16),
              if (years.isEmpty)
                const Expanded(
                  child: CatalystEmptyState(
                    icon: LucideIcons.calendar,
                    title: 'No Academic Years',
                    message:
                        'Create your first academic year (e.g., 2025-2026) to begin.',
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: years.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: CatalystSpacing.s12),
                    itemBuilder: (context, index) {
                      final year = years[index];
                      return CatalystCard(
                        child: ListTile(
                          leading: const Icon(LucideIcons.calendar),
                          title: Text(year.name),
                          subtitle: Text(
                            '${year.startDate.toLocal().toString().split(' ').first} to ${year.endDate.toLocal().toString().split(' ').first}',
                          ),
                          trailing: year.isCurrent
                              ? const CatalystBadge(
                                  label: 'Current',
                                  tone: CatalystBadgeTone.success,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddYearDialog(
      BuildContext context, WidgetRef ref, String collegeId) async {
    final nameCtrl = TextEditingController(text: '2025-2026');
    await showCatalystDialog(
      context: context,
      title: 'New Academic Year',
      content: CatalystTextField(
        controller: nameCtrl,
        label: 'Year Name (e.g. 2025-2026)',
      ),
      actions: [
        CatalystButton(
          label: 'Create',
          onPressed: () async {
            if (nameCtrl.text.trim().isEmpty) return;
            final now = DateTime.now();
            await ref.read(academicRepositoryProvider).createAcademicYear(
                  collegeId: collegeId,
                  name: nameCtrl.text.trim(),
                  startDate: DateTime(now.year, 6, 1),
                  endDate: DateTime(now.year + 1, 5, 31),
                  isCurrent: true,
                );
            ref.invalidate(academicYearsProvider);
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

class _DepartmentsTab extends ConsumerWidget {
  const _DepartmentsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deptsAsync = ref.watch(departmentsProvider);
    final collegeId = ref.watch(collegeIdProvider);

    return deptsAsync.when(
      loading: () => const Center(child: CatalystSkeletonLoader(height: 200)),
      error: (err, _) => CatalystErrorState(
        message: err.toString(),
        onRetry: () => ref.invalidate(departmentsProvider),
      ),
      data: (depts) {
        return Padding(
          padding: const EdgeInsets.all(CatalystSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${depts.length} Departments',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  CatalystButton(
                    label: 'Add Department',
                    icon: LucideIcons.plus,
                    onPressed: collegeId == null
                        ? null
                        : () => _showAddDeptDialog(context, ref, collegeId),
                  ),
                ],
              ),
              const SizedBox(height: CatalystSpacing.s16),
              if (depts.isEmpty)
                const Expanded(
                  child: CatalystEmptyState(
                    icon: LucideIcons.building2,
                    title: 'No Departments',
                    message: 'Add departments like CSE, ECE, or Mechanical.',
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: depts.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: CatalystSpacing.s12),
                    itemBuilder: (context, index) {
                      final dept = depts[index];
                      return CatalystCard(
                        child: ListTile(
                          leading: const Icon(LucideIcons.building2),
                          title: Text(dept.name),
                          subtitle: Text('Code: ${dept.code}'),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddDeptDialog(
      BuildContext context, WidgetRef ref, String collegeId) async {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    await showCatalystDialog(
      context: context,
      title: 'New Department',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CatalystTextField(
            controller: nameCtrl,
            label: 'Department Name',
            hint: 'Computer Science & Engineering',
          ),
          const SizedBox(height: CatalystSpacing.s12),
          CatalystTextField(
            controller: codeCtrl,
            label: 'Department Code',
            hint: 'CSE',
          ),
        ],
      ),
      actions: [
        CatalystButton(
          label: 'Create',
          onPressed: () async {
            if (nameCtrl.text.trim().isEmpty || codeCtrl.text.trim().isEmpty) {
              return;
            }
            await ref.read(academicRepositoryProvider).createDepartment(
                  collegeId: collegeId,
                  name: nameCtrl.text.trim(),
                  code: codeCtrl.text.trim(),
                );
            ref.invalidate(departmentsProvider);
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

class _ProgramsClassesTab extends ConsumerWidget {
  const _ProgramsClassesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programsAsync = ref.watch(programsProvider);
    final classesAsync = ref.watch(classesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Programs (${programsAsync.value?.length ?? 0})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: CatalystSpacing.s12),
          if (programsAsync.isLoading)
            const CatalystSkeletonLoader(height: 100)
          else if (programsAsync.value?.isEmpty ?? true)
            const CatalystEmptyState(
              icon: LucideIcons.bookOpen,
              title: 'No Programs',
              message:
                  'Create departments first, then configure degree programs.',
            )
          else
            ...programsAsync.value!.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: ListTile(
                    title: Text('${p.name} (${p.code})'),
                    subtitle: Text(
                        '${p.durationYears} Years • ${p.totalSemesters} Semesters'),
                  ),
                ),
              ),
            ),
          const SizedBox(height: CatalystSpacing.s24),
          Text(
            'Classes (${classesAsync.value?.length ?? 0})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: CatalystSpacing.s12),
          if (classesAsync.isLoading)
            const CatalystSkeletonLoader(height: 100)
          else if (classesAsync.value?.isEmpty ?? true)
            const CatalystEmptyState(
              icon: LucideIcons.layers,
              title: 'No Classes',
              message:
                  'Classes represent student cohorts per program & year.',
            )
          else
            ...classesAsync.value!.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: ListTile(
                    title: Text(c.name),
                    subtitle: Text('Year ${c.yearNumber}'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SubjectsTab extends ConsumerWidget {
  const _SubjectsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(subjectsProvider);
    final deptsAsync = ref.watch(departmentsProvider);
    final collegeId = ref.watch(collegeIdProvider);

    return subjectsAsync.when(
      loading: () => const Center(child: CatalystSkeletonLoader(height: 200)),
      error: (err, _) => CatalystErrorState(
        message: err.toString(),
        onRetry: () => ref.invalidate(subjectsProvider),
      ),
      data: (subjects) {
        return Padding(
          padding: const EdgeInsets.all(CatalystSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${subjects.length} Subjects',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  CatalystButton(
                    label: 'Add Subject',
                    icon: LucideIcons.plus,
                    onPressed: (collegeId == null ||
                            (deptsAsync.value?.isEmpty ?? true))
                        ? null
                        : () => _showAddSubjectDialog(
                              context,
                              ref,
                              collegeId,
                              deptsAsync.value!.first.id,
                            ),
                  ),
                ],
              ),
              const SizedBox(height: CatalystSpacing.s16),
              if (subjects.isEmpty)
                const Expanded(
                  child: CatalystEmptyState(
                    icon: LucideIcons.book,
                    title: 'No Subjects',
                    message: 'Add subjects to your departments.',
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: subjects.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: CatalystSpacing.s12),
                    itemBuilder: (context, index) {
                      final sub = subjects[index];
                      return CatalystCard(
                        child: ListTile(
                          leading: const Icon(LucideIcons.book),
                          title: Text('${sub.code} - ${sub.name}'),
                          subtitle: Text(
                              'Type: ${sub.type.toUpperCase()} • ${sub.credits} Credits'),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddSubjectDialog(BuildContext context, WidgetRef ref,
      String collegeId, String defaultDeptId) async {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    await showCatalystDialog(
      context: context,
      title: 'New Subject',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CatalystTextField(
            controller: nameCtrl,
            label: 'Subject Name',
            hint: 'Database Management Systems',
          ),
          const SizedBox(height: CatalystSpacing.s12),
          CatalystTextField(
            controller: codeCtrl,
            label: 'Subject Code',
            hint: 'CS301',
          ),
        ],
      ),
      actions: [
        CatalystButton(
          label: 'Create',
          onPressed: () async {
            if (nameCtrl.text.trim().isEmpty || codeCtrl.text.trim().isEmpty) {
              return;
            }
            await ref.read(academicRepositoryProvider).createSubject(
                  collegeId: collegeId,
                  departmentId: defaultDeptId,
                  name: nameCtrl.text.trim(),
                  code: codeCtrl.text.trim(),
                );
            ref.invalidate(subjectsProvider);
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
