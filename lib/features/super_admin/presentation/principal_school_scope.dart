import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import 'super_admin_controller.dart';

/// Wraps any school-scoped module rendered directly inside the Principal /
/// Super Admin portal with:
/// 1) A compact, responsive Active School Switcher strip, and
/// 2) A `KeyedSubtree(key: ValueKey(schoolId))` boundary so switching schools
///    cleanly re-initializes stateful screens with fresh school data.
class PrincipalSchoolScope extends ConsumerWidget {
  const PrincipalSchoolScope({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    if (boot?.isSuperAdmin != true) {
      return child;
    }

    final schoolsAsync = ref.watch(activeSchoolsProvider);
    final selectedId = ref.watch(schoolIdProvider);

    return schoolsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            ShadSkeleton(height: 54),
            SizedBox(height: 16),
            ShadSkeleton(height: 220),
          ],
        ),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.all(24),
        child: CatalystErrorState(
          message: err.toString(),
          onRetry: () => ref.invalidate(activeSchoolsProvider),
        ),
      ),
      data: (schools) {
        if (schools.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: CleanCard(
              accentColor: c.accentBlue,
              padding: const EdgeInsets.all(28),
              child: CatalystEmptyState(
                icon: LucideIcons.building2,
                title: 'No Active Schools Created Yet',
                message:
                    'Create at least one school under Institution -> Schools & Admins to manage departments, students, faculty, timetables, exams, and campus services.',
                actionLabel: 'Open Schools & Admins',
                onAction: () => context.go('/super-admin/schools'),
              ),
            ),
          );
        }

        final activeSchool = schools.firstWhere(
          (s) => s['id']?.toString() == selectedId,
          orElse: () => schools.first,
        );
        final activeId = activeSchool['id'].toString();
        final activeCode =
            (activeSchool['code'] ?? '').toString().toUpperCase();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: c.surfaceWhite,
                border: Border(
                  bottom: BorderSide(color: c.infoBorder.withValues(alpha: 0.7)),
                ),
              ),
              child: LayoutBuilder(
                builder: (_, constraints) {
                  final compact = constraints.maxWidth < 680;
                  final selector = SizedBox(
                    width: compact ? constraints.maxWidth : 340,
                    child: CleanDropdown<String>(
                      value: activeId,
                      height: 34,
                      expandTrigger: true,
                      options: [
                        for (final s in schools)
                          CleanDropdownOption<String>(
                            value: s['id'].toString(),
                            label:
                                '${(s['code'] ?? '').toString().toUpperCase()} — ${s['name'] ?? 'School'}',
                          ),
                      ],
                      onChanged: (nextId) {
                        ref
                            .read(selectedPrincipalSchoolIdProvider.notifier)
                            .selectSchool(nextId);
                      },
                    ),
                  );

                  if (compact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CleanStatusBadge(
                              label: activeCode.isNotEmpty
                                  ? 'SCHOOL · $activeCode'
                                  : 'SCHOOL WORKSPACE',
                              tone: CleanStatusTone.blue,
                            ),
                            const Spacer(),
                            CleanButton(
                              label: 'All Schools',
                              variant: CleanButtonVariant.ghost,
                              size: CleanButtonSize.compact,
                              icon: LucideIcons.arrowLeftRight,
                              onPressed: () =>
                                  context.go('/super-admin/schools'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        selector,
                      ],
                    );
                  }

                  return Row(
                    children: [
                      CleanStatusBadge(
                        label: activeCode.isNotEmpty
                            ? 'SCHOOL · $activeCode'
                            : 'SCHOOL WORKSPACE',
                        tone: CleanStatusTone.blue,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Operating In:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      selector,
                      const Spacer(),
                      CleanButton(
                        label: '${schools.length} Schools',
                        variant: CleanButtonVariant.secondary,
                        size: CleanButtonSize.compact,
                        icon: LucideIcons.building2,
                        onPressed: () => context.go('/super-admin/schools'),
                      ),
                      const SizedBox(width: 8),
                      CleanButton(
                        label: 'Institution Home',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        icon: LucideIcons.landmark,
                        onPressed: () => context.go('/super-admin'),
                      ),
                    ],
                  );
                },
              ),
            ),
            Expanded(
              child: KeyedSubtree(
                key: ValueKey(activeId),
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}
