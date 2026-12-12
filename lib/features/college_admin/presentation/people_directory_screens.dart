import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/ui/catalyst_tokens.dart';
import '../../../core/ui/widgets/catalyst_badge.dart';
import '../../../core/ui/widgets/catalyst_button.dart';
import '../../../core/ui/widgets/catalyst_card.dart';
import '../../../core/ui/widgets/catalyst_data_table.dart';
import '../../../core/ui/widgets/catalyst_overlays.dart';
import '../../../core/ui/widgets/catalyst_states.dart';
import '../../../core/ui/widgets/catalyst_text_field.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/domain/academic_models.dart';
import '../../academic/presentation/academic_providers.dart';

class FacultyDirectoryScreen extends ConsumerStatefulWidget {
  const FacultyDirectoryScreen({super.key});

  @override
  ConsumerState<FacultyDirectoryScreen> createState() =>
      _FacultyDirectoryScreenState();
}

class _FacultyDirectoryScreenState
    extends ConsumerState<FacultyDirectoryScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final facultyAsync = ref.watch(facultyListProvider);
    final collegeId = ref.watch(collegeIdProvider);

    return Padding(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Faculty Directory',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Manage teaching staff, designations, and bulk imports',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              if (collegeId != null)
                CatalystButton(
                  label: 'Bulk Import',
                  icon: LucideIcons.upload,
                  onPressed: () =>
                      _showBulkImportDialog(context, ref, collegeId, 'faculty'),
                ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s16),
          CatalystSearchInput(
            controller: _searchCtrl,
            hint: 'Search faculty by name or employee ID...',
            onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
          ),
          const SizedBox(height: CatalystSpacing.s16),
          Expanded(
            child: facultyAsync.when(
              loading: () => const CatalystSkeletonLoader(height: 250),
              error: (err, _) => CatalystErrorState(
                message: err.toString(),
                onRetry: () => ref.invalidate(facultyListProvider),
              ),
              data: (list) {
                final filtered = list.where((f) {
                  final name =
                      (f.profiles?['full_name'] as String? ?? '').toLowerCase();
                  return name.contains(_searchQuery) ||
                      f.employeeId.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return const CatalystEmptyState(
                    icon: LucideIcons.users,
                    title: 'No Faculty Found',
                    message:
                        'Use Bulk Import to add faculty members via CSV.',
                  );
                }

                return CatalystDataTable<FacultyMember>(
                  items: filtered,
                  mobileCardBuilder: (ctx, f) => CatalystCard(
                    child: ListTile(
                      title: Text(f.profiles?['full_name'] as String? ?? f.employeeId),
                      subtitle: Text('${f.designation} • ${f.departments?['code'] ?? '—'}'),
                      trailing: CatalystBadge(
                        label: f.isActive ? 'Active' : 'Inactive',
                        tone: f.isActive
                            ? CatalystBadgeTone.success
                            : CatalystBadgeTone.neutral,
                      ),
                    ),
                  ),
                  columns: [
                    CatalystColumn(
                      label: 'Employee ID',
                      cellBuilder: (_, f) => Text(f.employeeId),
                      sortValue: (f) => f.employeeId,
                    ),
                    CatalystColumn(
                      label: 'Full Name',
                      cellBuilder: (_, f) =>
                          Text(f.profiles?['full_name'] as String? ?? 'Unknown'),
                      sortValue: (f) =>
                          f.profiles?['full_name'] as String? ?? '',
                    ),
                    CatalystColumn(
                      label: 'Department',
                      cellBuilder: (_, f) =>
                          Text(f.departments?['code'] as String? ?? '—'),
                    ),
                    CatalystColumn(
                      label: 'Designation',
                      cellBuilder: (_, f) => Text(f.designation),
                    ),
                    CatalystColumn(
                      label: 'Status',
                      cellBuilder: (_, f) => CatalystBadge(
                        label: f.isActive ? 'Active' : 'Inactive',
                        tone: f.isActive
                            ? CatalystBadgeTone.success
                            : CatalystBadgeTone.neutral,
                      ),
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

class StudentDirectoryScreen extends ConsumerStatefulWidget {
  const StudentDirectoryScreen({super.key});

  @override
  ConsumerState<StudentDirectoryScreen> createState() =>
      _StudentDirectoryScreenState();
}

class _StudentDirectoryScreenState
    extends ConsumerState<StudentDirectoryScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsListProvider);
    final collegeId = ref.watch(collegeIdProvider);

    return Padding(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Student Directory',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Search students by PIN, manage enrollments, and bulk import',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              if (collegeId != null)
                CatalystButton(
                  label: 'Bulk Import',
                  icon: LucideIcons.upload,
                  onPressed: () =>
                      _showBulkImportDialog(context, ref, collegeId, 'students'),
                ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s16),
          CatalystSearchInput(
            controller: _searchCtrl,
            hint: 'Search students by PIN or name...',
            onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
          ),
          const SizedBox(height: CatalystSpacing.s16),
          Expanded(
            child: studentsAsync.when(
              loading: () => const CatalystSkeletonLoader(height: 250),
              error: (err, _) => CatalystErrorState(
                message: err.toString(),
                onRetry: () => ref.invalidate(studentsListProvider),
              ),
              data: (list) {
                final filtered = list.where((s) {
                  final name =
                      (s.profiles?['full_name'] as String? ?? '').toLowerCase();
                  return name.contains(_searchQuery) ||
                      s.pinNumber.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return const CatalystEmptyState(
                    icon: LucideIcons.graduationCap,
                    title: 'No Students Found',
                    message:
                        'Use Bulk Import to enroll students with PIN numbers.',
                  );
                }

                return CatalystDataTable<StudentRecord>(
                  items: filtered,
                  mobileCardBuilder: (ctx, s) => CatalystCard(
                    child: ListTile(
                      title: Text(s.profiles?['full_name'] as String? ?? s.pinNumber),
                      subtitle: Text('PIN: ${s.pinNumber} • Parent: ${s.parentPhone ?? '—'}'),
                      trailing: CatalystBadge(
                        label: s.isActive ? 'Active' : 'Inactive',
                        tone: s.isActive
                            ? CatalystBadgeTone.success
                            : CatalystBadgeTone.neutral,
                      ),
                    ),
                  ),
                  columns: [
                    CatalystColumn(
                      label: 'PIN Number',
                      cellBuilder: (_, s) => Text(s.pinNumber),
                      sortValue: (s) => s.pinNumber,
                    ),
                    CatalystColumn(
                      label: 'Full Name',
                      cellBuilder: (_, s) =>
                          Text(s.profiles?['full_name'] as String? ?? 'Unknown'),
                      sortValue: (s) =>
                          s.profiles?['full_name'] as String? ?? '',
                    ),
                    CatalystColumn(
                      label: 'Parent Contact',
                      cellBuilder: (_, s) => Text(s.parentPhone ?? '—'),
                    ),
                    CatalystColumn(
                      label: 'Status',
                      cellBuilder: (_, s) => CatalystBadge(
                        label: s.isActive ? 'Active' : 'Inactive',
                        tone: s.isActive
                            ? CatalystBadgeTone.success
                            : CatalystBadgeTone.neutral,
                      ),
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

Future<void> _showBulkImportDialog(
  BuildContext context,
  WidgetRef ref,
  String collegeId,
  String targetType,
) async {
  final csvCtrl = TextEditingController(
    text: targetType == 'students'
        ? '21031A0501,Alice Johnson,9876543210\n21031A0502,Bob Smith,9876543211'
        : 'EMP001,Dr. Alan Turing,alan@college.edu,CSE',
  );

  await showCatalystDialog(
    context: context,
    title: 'Bulk Import ${targetType == 'students' ? 'Students' : 'Faculty'}',
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          targetType == 'students'
              ? 'Paste CSV rows: PIN, Full Name, Parent Phone (one per line)'
              : 'Paste CSV rows: Emp ID, Full Name, Email, Dept Code (one per line)',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: CatalystSpacing.s12),
        CatalystTextField(
          controller: csvCtrl,
          label: 'CSV Data',
          maxLines: 6,
        ),
      ],
    ),
    actions: [
      CatalystButton(
        label: 'Import Now',
        onPressed: () async {
          final lines = csvCtrl.text
              .split('\n')
              .map((l) => l.trim())
              .where((l) => l.isNotEmpty)
              .toList();

          if (lines.isEmpty) return;

          final rows = lines.map((line) {
            final parts = line.split(',').map((p) => p.trim()).toList();
            if (targetType == 'students') {
              return {
                'pin_number': parts.isNotEmpty ? parts[0] : '',
                'full_name': parts.length > 1 ? parts[1] : '',
                'parent_phone': parts.length > 2 ? parts[2] : null,
              };
            } else {
              return {
                'employee_id': parts.isNotEmpty ? parts[0] : '',
                'full_name': parts.length > 1 ? parts[1] : '',
                'email': parts.length > 2 ? parts[2] : '',
                'department_code': parts.length > 3 ? parts[3] : null,
              };
            }
          }).toList();

          try {
            final result =
                await ref.read(academicRepositoryProvider).bulkImportUsers(
                      collegeId: collegeId,
                      targetType: targetType,
                      rows: rows,
                    );

            if (context.mounted) {
              Navigator.of(context).pop();
              CatalystToast.show(
                context,
                'Imported ${result.success}/${result.total} (${result.errors} errors)',
                tone: result.errors == 0
                    ? CatalystToastTone.success
                    : CatalystToastTone.warning,
              );
            }

            if (targetType == 'students') {
              ref.invalidate(studentsListProvider);
            } else {
              ref.invalidate(facultyListProvider);
            }
          } catch (e) {
            if (context.mounted) {
              CatalystToast.show(
                context,
                'Import error: $e',
                tone: CatalystToastTone.danger,
              );
            }
          }
        },
      ),
    ],
  );
}
