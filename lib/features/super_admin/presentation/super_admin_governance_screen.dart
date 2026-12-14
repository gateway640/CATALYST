import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../shared/data/shared_repository.dart';
import '../domain/super_admin_models.dart';
import 'super_admin_controller.dart';

final _collegeYearsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(superAdminRepositoryProvider).fetchCollegeAcademicYears();
});

final _collegeTermsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(superAdminRepositoryProvider).fetchCollegeTerms();
});

final _collegeHolidaysProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(superAdminRepositoryProvider).fetchCollegeHolidays();
});

final _collegeGradingProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(superAdminRepositoryProvider).fetchCollegeGradingSchemes();
});

final _collegeCertTemplatesProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref
      .watch(superAdminRepositoryProvider)
      .fetchCollegeCertificateTemplates();
});

final _collegeOmrTemplatesProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(superAdminRepositoryProvider).fetchGlobalOmrTemplates();
});

final _saAllAnnouncementsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref
      .watch(sharedRepositoryProvider)
      .fetchAnnouncements('', allForSuperAdmin: true);
});

class SuperAdminGovernanceScreen extends ConsumerStatefulWidget {
  const SuperAdminGovernanceScreen({super.key});

  @override
  ConsumerState<SuperAdminGovernanceScreen> createState() =>
      _SuperAdminGovernanceScreenState();
}

class _SuperAdminGovernanceScreenState
    extends ConsumerState<SuperAdminGovernanceScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schools = ref.watch(schoolsListProvider(false)).value ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CleanCard(
          title: 'College-Wide Governance & Calendar',
          subtitle:
              'Broadcasts, shared academic years, declared holidays, grading, certificate & OMR templates',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _GovTabChip(
                    icon: LucideIcons.megaphone,
                    label: 'Broadcasts',
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _GovTabChip(
                    icon: LucideIcons.calendarRange,
                    label: 'Years & Terms',
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                  _GovTabChip(
                    icon: LucideIcons.calendarHeart,
                    label: 'Holidays',
                    selected: _tab == 2,
                    onTap: () => setState(() => _tab = 2),
                  ),
                  _GovTabChip(
                    icon: LucideIcons.award,
                    label: 'Grading & Templates',
                    selected: _tab == 3,
                    onTap: () => setState(() => _tab = 3),
                  ),
                ],
              ),
              Divider(color: c.borderLight, height: 24),
              switch (_tab) {
                0 => _BroadcastsSection(schools: schools),
                1 => const _YearsAndTermsSection(),
                2 => const _HolidaysSection(),
                _ => const _StandardsAndTemplatesSection(),
              },
            ],
          ),
        ),
      ],
    );
  }
}

class _BroadcastsSection extends ConsumerWidget {
  const _BroadcastsSection({required this.schools});

  final List<SchoolModel> schools;

  Future<void> _openComposer(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    String targetSchoolId = '';
    var targetScope = 'all';
    var priority = 'normal';
    var ack = false;
    var busy = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Publish College Broadcast',
      subtitle: 'Deliver an official announcement across Catalyst portals',
      width: 460,
      builder: (panelCtx, setPanel) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CatalystTextField(
              controller: titleCtrl,
              label: 'Headline *',
              hint: 'e.g. End Semester Exam Schedule Released',
            ),
            const SizedBox(height: 12),
            CatalystTextField(
              controller: bodyCtrl,
              label: 'Message *',
              hint: 'Write official details, dates and instructions...',
              maxLines: 4,
              minLines: 3,
            ),
            const SizedBox(height: 12),
            CleanDropdown<String>(
              label: 'Target School',
              value: targetSchoolId,
              expandTrigger: true,
              options: [
                const CleanDropdownOption(
                  value: '',
                  label: 'Entire College (All Schools)',
                ),
                for (final s in schools)
                  CleanDropdownOption(
                    value: s.id,
                    label: '${s.code.toUpperCase()} — ${s.name}',
                  ),
              ],
              onChanged: (v) => setPanel(() => targetSchoolId = v),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (_, box) {
                final stacked = box.maxWidth < 400;
                final scopeDd = CleanDropdown<String>(
                  label: 'Audience',
                  value: targetScope,
                  expandTrigger: true,
                  options: const [
                    CleanDropdownOption(value: 'all', label: 'Everyone'),
                    CleanDropdownOption(
                      value: 'school_admins',
                      label: 'School Admins Only',
                    ),
                    CleanDropdownOption(value: 'faculty', label: 'Faculty'),
                    CleanDropdownOption(value: 'students', label: 'Students'),
                  ],
                  onChanged: (v) => setPanel(() => targetScope = v),
                );
                final prioDd = CleanDropdown<String>(
                  label: 'Priority',
                  value: priority,
                  expandTrigger: true,
                  options: const [
                    CleanDropdownOption(value: 'normal', label: 'Normal'),
                    CleanDropdownOption(value: 'urgent', label: 'Urgent'),
                    CleanDropdownOption(value: 'low', label: 'Low / Info'),
                  ],
                  onChanged: (v) => setPanel(() => priority = v),
                );
                if (stacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [scopeDd, const SizedBox(height: 12), prioDd],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: scopeDd),
                    const SizedBox(width: 12),
                    Expanded(child: prioDd),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: ack,
              onChanged: (v) => setPanel(() => ack = v ?? false),
              title: const Text(
                'Confirm publishing official notice immediately',
                style: TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.end,
              children: [
                CleanButton(
                  label: 'Cancel',
                  variant: CleanButtonVariant.outline,
                  onPressed: busy ? null : () => Navigator.of(panelCtx).pop(),
                ),
                CleanButton(
                  label: 'Publish Notice',
                  variant: CleanButtonVariant.success,
                  icon: LucideIcons.send,
                  isLoading: busy,
                  onPressed: (!ack || busy)
                      ? null
                      : () async {
                          if (titleCtrl.text.trim().isEmpty ||
                              bodyCtrl.text.trim().isEmpty) {
                            CatalystToast.show(
                              context,
                              'Headline and message are required.',
                              tone: CatalystToastTone.warning,
                            );
                            return;
                          }
                          setPanel(() => busy = true);
                          try {
                            await ref
                                .read(sharedRepositoryProvider)
                                .postAnnouncement(
                                  schoolId: targetSchoolId.isEmpty
                                      ? null
                                      : targetSchoolId,
                                  title: titleCtrl.text,
                                  body: bodyCtrl.text,
                                  targetScope: targetScope,
                                  priority: priority,
                                );
                            ref.invalidate(_saAllAnnouncementsProvider);
                            if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                            if (context.mounted) {
                              CatalystToast.show(
                                context,
                                'Announcement published.',
                                tone: CatalystToastTone.success,
                              );
                            }
                          } catch (e) {
                            setPanel(() => busy = false);
                            if (context.mounted) {
                              CatalystToast.show(
                                context,
                                'Failed: $e',
                                tone: CatalystToastTone.danger,
                              );
                            }
                          }
                        },
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> notice,
  ) async {
    var ack = false;
    var busy = false;
    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Delete Announcement',
      subtitle: notice['title']?.toString(),
      width: 400,
      builder: (panelCtx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'This will permanently remove the announcement from all user feeds.',
            style: TextStyle(fontSize: 13.5),
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: ack,
            onChanged: (v) => setPanel(() => ack = v ?? false),
            title: const Text(
              'Confirm removing this announcement',
              style: TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            alignment: WrapAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                onPressed: busy ? null : () => Navigator.of(panelCtx).pop(),
              ),
              CleanButton(
                label: 'Delete Notice',
                variant: CleanButtonVariant.destructive,
                isLoading: busy,
                onPressed: (!ack || busy)
                    ? null
                    : () async {
                        setPanel(() => busy = true);
                        try {
                          await ref
                              .read(sharedRepositoryProvider)
                              .deleteAnnouncement(notice['id'].toString());
                          ref.invalidate(_saAllAnnouncementsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => busy = false);
                          if (context.mounted) {
                            CatalystToast.show(
                              context,
                              'Delete failed: $e',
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
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    final noticesAsync = ref.watch(_saAllAnnouncementsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'College Broadcasts & School Notices',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            CleanButton(
              label: 'New Broadcast',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openComposer(context, ref),
            ),
          ],
        ),
        const SizedBox(height: 12),
        noticesAsync.when(
          loading: () => const CatalystLoadingState(),
          error: (e, _) => CatalystErrorState(
            message: e.toString(),
            onRetry: () => ref.invalidate(_saAllAnnouncementsProvider),
          ),
          data: (list) {
            if (list.isEmpty) {
              return const CatalystEmptyState(
                icon: LucideIcons.megaphone,
                title: 'No announcements posted',
                message: 'Publish a college-wide or school-targeted notice above.',
              );
            }
            return Column(
              children: list.map((n) {
                final sch = n['schools'];
                final schCode = sch is Map
                    ? sch['code']?.toString().toUpperCase()
                    : null;
                final prof = n['profiles'];
                final author =
                    prof is Map ? prof['full_name']?.toString() : null;
                final priority = (n['priority'] ?? 'normal').toString();

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.canvasBackground,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(color: c.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LayoutBuilder(
                        builder: (_, b) => Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  CleanStatusBadge(
                                    label: schCode ?? 'COLLEGE-WIDE',
                                    tone: schCode == null
                                        ? CleanStatusTone.blue
                                        : CleanStatusTone.neutral,
                                  ),
                                  CleanStatusBadge(
                                    label: (n['target_scope'] ?? 'all')
                                        .toString()
                                        .toUpperCase(),
                                    tone: CleanStatusTone.neutral,
                                  ),
                                  if (priority == 'urgent')
                                    const CleanStatusBadge(
                                      label: 'URGENT',
                                      tone: CleanStatusTone.danger,
                                    ),
                                  Text(
                                    n['title']?.toString() ?? '',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete notice',
                              icon: Icon(
                                LucideIcons.trash2,
                                size: 16,
                                color: c.destructive,
                              ),
                              onPressed: () => _confirmDelete(context, ref, n),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        n['body']?.toString() ?? '',
                        style: TextStyle(fontSize: 13, color: c.textSecondary),
                      ),
                      if (author != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Published by $author',
                          style: TextStyle(fontSize: 11.5, color: c.textMuted),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _YearsAndTermsSection extends ConsumerWidget {
  const _YearsAndTermsSection();

  Future<void> _openCreateYear(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController(text: '2026-27');
    var start = DateTime(DateTime.now().year, 7, 1);
    var end = DateTime(DateTime.now().year + 1, 5, 31);
    var isCurrent = true;
    var busy = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Add College Academic Year',
      subtitle: 'Shared across all schools in the institution',
      width: 420,
      builder: (panelCtx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: nameCtrl,
            label: 'Academic Year Name *',
            hint: 'e.g. 2026-27',
          ),
          const SizedBox(height: 12),
          CleanButton(
            label:
                'Start Date: ${start.toIso8601String().split('T').first}',
            variant: CleanButtonVariant.outline,
            icon: LucideIcons.calendar,
            fullWidth: true,
            onPressed: () async {
              final d = await showCleanDateTimePanel(
                context: context,
                initialDateTime: start,
                title: 'Start Date',
                subtitle: 'Choose academic year start date',
                includeTime: false,
                allowPastDates: true,
                applyLabel: 'Select Date',
              );
              if (d != null) setPanel(() => start = d);
            },
          ),
          const SizedBox(height: 10),
          CleanButton(
            label: 'End Date: ${end.toIso8601String().split('T').first}',
            variant: CleanButtonVariant.outline,
            icon: LucideIcons.calendar,
            fullWidth: true,
            onPressed: () async {
              final d = await showCleanDateTimePanel(
                context: context,
                initialDateTime: end,
                title: 'End Date',
                subtitle: 'Choose academic year end date',
                includeTime: false,
                allowPastDates: true,
                applyLabel: 'Select Date',
              );
              if (d != null) setPanel(() => end = d);
            },
          ),
          const SizedBox(height: 10),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Set as current active academic year',
              style: TextStyle(fontSize: 13.5),
            ),
            trailing: CleanSwitch(
              value: isCurrent,
              onChanged: (v) => setPanel(() => isCurrent = v),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            alignment: WrapAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                onPressed: busy ? null : () => Navigator.of(panelCtx).pop(),
              ),
              CleanButton(
                label: 'Save Year',
                isLoading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        setPanel(() => busy = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .createCollegeAcademicYear(
                                name: nameCtrl.text,
                                startDate: start,
                                endDate: end,
                                isCurrent: isCurrent,
                              );
                          ref.invalidate(_collegeYearsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => busy = false);
                          if (context.mounted) {
                            CatalystToast.show(
                              context,
                              'Failed: $e',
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
    );
  }

  Future<void> _openCreateTerm(
    BuildContext context,
    WidgetRef ref,
    List<Map<String, dynamic>> years,
  ) async {
    if (years.isEmpty) {
      CatalystToast.show(
        context,
        'Create an Academic Year first.',
        tone: CatalystToastTone.warning,
      );
      return;
    }
    var selectedYearId = years.first['id'].toString();
    final nameCtrl = TextEditingController(text: 'Odd Semester');
    final numCtrl = TextEditingController(text: '1');
    var start = DateTime.now();
    var end = DateTime.now().add(const Duration(days: 150));
    var isCurrent = true;
    var busy = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Add Shared Semester / Term',
      subtitle: 'Applies across all schools unless overridden',
      width: 420,
      builder: (panelCtx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Academic Year',
            value: selectedYearId,
            expandTrigger: true,
            options: [
              for (final y in years)
                CleanDropdownOption(
                  value: y['id'].toString(),
                  label: y['name']?.toString() ?? '',
                ),
            ],
            onChanged: (v) => setPanel(() => selectedYearId = v),
          ),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: nameCtrl,
            label: 'Term Name *',
            hint: 'e.g. Semester 1 / Fall 2026',
          ),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: numCtrl,
            label: 'Term Sequence Number *',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          CleanButton(
            label:
                'Start: ${start.toIso8601String().split('T').first}',
            variant: CleanButtonVariant.outline,
            icon: LucideIcons.calendar,
            fullWidth: true,
            onPressed: () async {
              final d = await showCleanDateTimePanel(
                context: context,
                initialDateTime: start,
                title: 'Term Start Date',
                includeTime: false,
                allowPastDates: true,
              );
              if (d != null) setPanel(() => start = d);
            },
          ),
          const SizedBox(height: 10),
          CleanButton(
            label: 'End: ${end.toIso8601String().split('T').first}',
            variant: CleanButtonVariant.outline,
            icon: LucideIcons.calendar,
            fullWidth: true,
            onPressed: () async {
              final d = await showCleanDateTimePanel(
                context: context,
                initialDateTime: end,
                title: 'Term End Date',
                includeTime: false,
                allowPastDates: true,
              );
              if (d != null) setPanel(() => end = d);
            },
          ),
          const SizedBox(height: 10),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Mark as active term',
              style: TextStyle(fontSize: 13.5),
            ),
            trailing: CleanSwitch(
              value: isCurrent,
              onChanged: (v) => setPanel(() => isCurrent = v),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            alignment: WrapAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                onPressed: busy ? null : () => Navigator.of(panelCtx).pop(),
              ),
              CleanButton(
                label: 'Create Term',
                isLoading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        setPanel(() => busy = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .createCollegeTerm(
                                academicYearId: selectedYearId,
                                name: nameCtrl.text,
                                termNumber: int.tryParse(numCtrl.text) ?? 1,
                                startDate: start,
                                endDate: end,
                                isCurrent: isCurrent,
                              );
                          ref.invalidate(_collegeTermsProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => busy = false);
                          if (context.mounted) {
                            CatalystToast.show(
                              context,
                              'Failed: $e',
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
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    final yearsAsync = ref.watch(_collegeYearsProvider);
    final termsAsync = ref.watch(_collegeTermsProvider);

    return yearsAsync.when(
      loading: () => const CatalystLoadingState(),
      error: (e, _) => CatalystErrorState(
        message: e.toString(),
        onRetry: () => ref.invalidate(_collegeYearsProvider),
      ),
      data: (years) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'College Academic Years',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              CleanButton(
                label: 'Add Year',
                icon: LucideIcons.plus,
                size: CleanButtonSize.compact,
                onPressed: () => _openCreateYear(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (years.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.calendarRange,
              title: 'No college academic years yet',
              message: 'Add an academic year for all schools.',
            )
          else
            ...years.map((y) {
              final cur = y['is_current'] == true;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.canvasBackground,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: c.borderLight),
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              y['name']?.toString() ?? '',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (cur)
                              const CleanStatusBadge(
                                label: 'CURRENT',
                                tone: CleanStatusTone.success,
                              ),
                          ],
                        ),
                        Text(
                          '${y['start_date']} to ${y['end_date']}',
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        ),
                      ],
                    ),
                    if (!cur)
                      CleanButton(
                        label: 'Set Current',
                        variant: CleanButtonVariant.successOutline,
                        icon: LucideIcons.check,
                        size: CleanButtonSize.compact,
                        onPressed: () async {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .setCurrentCollegeAcademicYear(
                                y['id'].toString(),
                              );
                          ref.invalidate(_collegeYearsProvider);
                        },
                      ),
                  ],
                ),
              );
            }),
          Divider(color: c.borderLight, height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Shared Semesters & Terms',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              CleanButton(
                label: 'Add Term',
                icon: LucideIcons.plus,
                size: CleanButtonSize.compact,
                onPressed: () => _openCreateTerm(context, ref, years),
              ),
            ],
          ),
          const SizedBox(height: 10),
          termsAsync.when(
            loading: () => const CatalystLoadingState(),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(_collegeTermsProvider),
            ),
            data: (terms) {
              if (terms.isEmpty) {
                return const CatalystEmptyState(
                  icon: LucideIcons.calendar,
                  title: 'No shared terms yet',
                  message: 'Add Semester 1 / Semester 2 under an Academic Year.',
                );
              }
              return Column(
                children: terms.map((t) {
                  final cur = t['is_current'] == true;
                  final yr = t['academic_years'] is Map
                      ? (t['academic_years'] as Map)['name']?.toString()
                      : null;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.canvasBackground,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: c.borderLight),
                    ),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  t['name']?.toString() ?? '',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                                if (yr != null)
                                  CleanStatusBadge(
                                    label: yr,
                                    tone: CleanStatusTone.neutral,
                                  ),
                                if (cur)
                                  const CleanStatusBadge(
                                    label: 'ACTIVE TERM',
                                    tone: CleanStatusTone.success,
                                  ),
                              ],
                            ),
                            Text(
                              '${t['start_date']} to ${t['end_date']}',
                              style:
                                  TextStyle(fontSize: 12, color: c.textMuted),
                            ),
                          ],
                        ),
                        if (!cur)
                          CleanButton(
                            label: 'Activate',
                            variant: CleanButtonVariant.successOutline,
                            icon: LucideIcons.check,
                            size: CleanButtonSize.compact,
                            onPressed: () async {
                              await ref
                                  .read(superAdminRepositoryProvider)
                                  .setCurrentCollegeTerm(t['id'].toString());
                              ref.invalidate(_collegeTermsProvider);
                            },
                          ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HolidaysSection extends ConsumerWidget {
  const _HolidaysSection();

  Future<void> _openAddHoliday(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    var date = DateTime.now().add(const Duration(days: 7));
    var type = 'public';
    var busy = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Declare College Holiday',
      subtitle: 'Applies to all schools & academic calendars',
      width: 400,
      builder: (panelCtx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: titleCtrl,
            label: 'Holiday Title *',
            hint: 'e.g. Republic Day / Sankranti',
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Type',
            value: type,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'public', label: 'Public Holiday'),
              CleanDropdownOption(
                value: 'college',
                label: 'College / Festival Break',
              ),
              CleanDropdownOption(
                value: 'exam_prep',
                label: 'Exam Preparation Holiday',
              ),
            ],
            onChanged: (v) => setPanel(() => type = v),
          ),
          const SizedBox(height: 12),
          CleanButton(
            label: 'Date: ${date.toIso8601String().split('T').first}',
            variant: CleanButtonVariant.outline,
            icon: LucideIcons.calendar,
            fullWidth: true,
            onPressed: () async {
              final d = await showCleanDateTimePanel(
                context: context,
                initialDateTime: date,
                title: 'Holiday Date',
                includeTime: false,
                allowPastDates: true,
              );
              if (d != null) setPanel(() => date = d);
            },
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            alignment: WrapAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                onPressed: busy ? null : () => Navigator.of(panelCtx).pop(),
              ),
              CleanButton(
                label: 'Save Holiday',
                isLoading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        if (titleCtrl.text.trim().isEmpty) return;
                        setPanel(() => busy = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .addCollegeHoliday(
                                holidayDate: date,
                                title: titleCtrl.text,
                                holidayType: type,
                              );
                          ref.invalidate(_collegeHolidaysProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => busy = false);
                          if (context.mounted) {
                            CatalystToast.show(
                              context,
                              'Failed: $e',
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
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    final holidaysAsync = ref.watch(_collegeHolidaysProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Official College Holiday Calendar',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            CleanButton(
              label: 'Add Holiday',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openAddHoliday(context, ref),
            ),
          ],
        ),
        const SizedBox(height: 12),
        holidaysAsync.when(
          loading: () => const CatalystLoadingState(),
          error: (e, _) => CatalystErrorState(
            message: e.toString(),
            onRetry: () => ref.invalidate(_collegeHolidaysProvider),
          ),
          data: (list) {
            if (list.isEmpty) {
              return const CatalystEmptyState(
                icon: LucideIcons.calendarHeart,
                title: 'No holidays added',
                message: 'Declare public holidays & semester breaks here.',
              );
            }
            return Column(
              children: list.map((h) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: c.canvasBackground,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(color: c.borderLight),
                  ),
                  child: Row(
                    children: [
                      CleanStatusBadge(
                        label: h['holiday_date']?.toString() ?? '',
                        tone: CleanStatusTone.blue,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h['title']?.toString() ?? '',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              (h['holiday_type'] ?? 'public')
                                  .toString()
                                  .toUpperCase(),
                              style:
                                  TextStyle(fontSize: 11, color: c.textMuted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove holiday',
                        icon: Icon(
                          LucideIcons.trash2,
                          size: 16,
                          color: c.destructive,
                        ),
                        onPressed: () async {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .deleteCollegeHoliday(h['id'].toString());
                          ref.invalidate(_collegeHolidaysProvider);
                        },
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _StandardsAndTemplatesSection extends ConsumerWidget {
  const _StandardsAndTemplatesSection();

  Future<void> _createDefaultGrading(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final nameCtrl =
        TextEditingController(text: 'GGU 10-Point Relative Grading');
    var busy = false;
    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create College Grading Scheme',
      subtitle: 'Standard 10-point CGPA/SGPA scale shared by all schools',
      width: 420,
      builder: (panelCtx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(controller: nameCtrl, label: 'Scheme Name *'),
          const SizedBox(height: 12),
          const Text(
            'Grade bands: O (90-100, 10pt), A+ (80-89, 9pt), A (70-79, 8pt), B+ (60-69, 7pt), B (50-59, 6pt), C (40-49, 5pt), F (<40, 0pt).',
            style: TextStyle(fontSize: 12.5),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            alignment: WrapAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                onPressed: busy ? null : () => Navigator.of(panelCtx).pop(),
              ),
              CleanButton(
                label: 'Save Default Scheme',
                isLoading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        setPanel(() => busy = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .createCollegeGradingScheme(
                                name: nameCtrl.text,
                                rulesJson: const [
                                  {'grade': 'O', 'min': 90, 'max': 100, 'points': 10},
                                  {'grade': 'A+', 'min': 80, 'max': 89, 'points': 9},
                                  {'grade': 'A', 'min': 70, 'max': 79, 'points': 8},
                                  {'grade': 'B+', 'min': 60, 'max': 69, 'points': 7},
                                  {'grade': 'B', 'min': 50, 'max': 59, 'points': 6},
                                  {'grade': 'C', 'min': 40, 'max': 49, 'points': 5},
                                  {'grade': 'F', 'min': 0, 'max': 39, 'points': 0},
                                ],
                              );
                          ref.invalidate(_collegeGradingProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => busy = false);
                          if (context.mounted) {
                            CatalystToast.show(
                              context,
                              'Failed: $e',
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
    );
  }

  Future<void> _createCertTemplate(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    var type = 'bonafide';
    final htmlCtrl = TextEditingController(
      text:
          '<h1>{{institution_name}}</h1><p>This is to certify that {{student_name}} (PIN: {{pin_no}}) is a bonafide student of {{school_name}}.</p>',
    );
    var busy = false;
    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'New Certificate Template',
      subtitle: 'Reusable PDF/QR certificate format across all schools',
      width: 440,
      builder: (panelCtx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: nameCtrl,
            label: 'Template Name *',
            hint: 'e.g. Official Bonafide Certificate',
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Certificate Type',
            value: type,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'bonafide', label: 'Bonafide'),
              CleanDropdownOption(value: 'transfer', label: 'Transfer (TC)'),
              CleanDropdownOption(value: 'merit', label: 'Merit Award'),
              CleanDropdownOption(value: 'completion', label: 'Completion'),
            ],
            onChanged: (v) => setPanel(() => type = v),
          ),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: htmlCtrl,
            label: 'Template HTML / Placeholders',
            maxLines: 5,
            minLines: 4,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            alignment: WrapAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                onPressed: busy ? null : () => Navigator.of(panelCtx).pop(),
              ),
              CleanButton(
                label: 'Save Template',
                isLoading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        setPanel(() => busy = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .createCollegeCertificateTemplate(
                                name: nameCtrl.text,
                                templateType: type,
                                templateHtml: htmlCtrl.text,
                              );
                          ref.invalidate(_collegeCertTemplatesProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => busy = false);
                          if (context.mounted) {
                            CatalystToast.show(
                              context,
                              'Failed: $e',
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
    );
  }

  Future<void> _createOmrTemplate(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    var questions = 50;
    var options = 4;
    var busy = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'New Canonical OMR Template',
      subtitle: 'Global printable OMR sheet + detector spec',
      width: 420,
      builder: (panelCtx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: nameCtrl,
            label: 'Template Name *',
            hint: 'e.g. GGU Standard 50Q (Set A-D)',
          ),
          const SizedBox(height: 12),
          CleanDropdown<int>(
            label: 'Questions Count',
            value: questions,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 20, label: '20 Questions (Quiz)'),
              CleanDropdownOption(value: 50, label: '50 Questions (Midterm)'),
              CleanDropdownOption(value: 100, label: '100 Questions (Full Exam)'),
            ],
            onChanged: (v) => setPanel(() => questions = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<int>(
            label: 'Bubble Options per Question',
            value: options,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 4, label: '4 Options (A / B / C / D)'),
              CleanDropdownOption(
                value: 5,
                label: '5 Options (A / B / C / D / E)',
              ),
            ],
            onChanged: (v) => setPanel(() => options = v),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            alignment: WrapAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                onPressed: busy ? null : () => Navigator.of(panelCtx).pop(),
              ),
              CleanButton(
                label: 'Create OMR Template',
                isLoading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        setPanel(() => busy = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .createGlobalOmrTemplate(
                                name: nameCtrl.text,
                                questionCount: questions,
                                optionCount: options,
                                pinDigits: 10,
                                setOptions: const ['A', 'B', 'C', 'D'],
                              );
                          ref.invalidate(_collegeOmrTemplatesProvider);
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                        } catch (e) {
                          setPanel(() => busy = false);
                          if (context.mounted) {
                            CatalystToast.show(
                              context,
                              'Failed: $e',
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
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.clean;
    final gradingAsync = ref.watch(_collegeGradingProvider);
    final certsAsync = ref.watch(_collegeCertTemplatesProvider);
    final omrAsync = ref.watch(_collegeOmrTemplatesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Grading Schemes',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            CleanButton(
              label: 'New Grading Scheme',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _createDefaultGrading(context, ref),
            ),
          ],
        ),
        const SizedBox(height: 8),
        gradingAsync.when(
          loading: () => const CatalystLoadingState(),
          error: (e, _) => CatalystErrorState(message: e.toString()),
          data: (list) => list.isEmpty
              ? const Text('No college grading schemes configured yet.')
              : Column(
                  children: list
                      .map(
                        (g) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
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
                                  g['name']?.toString() ?? '',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              if (g['is_default'] == true)
                                const CleanStatusBadge(
                                  label: 'DEFAULT',
                                  tone: CleanStatusTone.success,
                                ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        Divider(color: c.borderLight, height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Certificate Templates',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            CleanButton(
              label: 'New Certificate Template',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _createCertTemplate(context, ref),
            ),
          ],
        ),
        const SizedBox(height: 8),
        certsAsync.when(
          loading: () => const CatalystLoadingState(),
          error: (e, _) => CatalystErrorState(message: e.toString()),
          data: (list) => list.isEmpty
              ? const Text('No shared certificate templates configured.')
              : Column(
                  children: list
                      .map(
                        (t) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: c.canvasBackground,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusSm),
                            border: Border.all(color: c.borderLight),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      t['name']?.toString() ?? '',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    CleanStatusBadge(
                                      label: (t['template_type'] ?? 'bonafide')
                                          .toString()
                                          .toUpperCase(),
                                      tone: CleanStatusTone.blue,
                                    ),
                                  ],
                                ),
                              ),
                              CleanSwitch(
                                value: t['is_active'] == true,
                                activeColor: c.success,
                                onChanged: (val) async {
                                  await ref
                                      .read(superAdminRepositoryProvider)
                                      .toggleCollegeCertificateTemplate(
                                        t['id'].toString(),
                                        val,
                                      );
                                  ref.invalidate(_collegeCertTemplatesProvider);
                                },
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        Divider(color: c.borderLight, height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Canonical OMR Sheet Templates',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            CleanButton(
              label: 'New OMR Template',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _createOmrTemplate(context, ref),
            ),
          ],
        ),
        const SizedBox(height: 8),
        omrAsync.when(
          loading: () => const CatalystLoadingState(),
          error: (e, _) => CatalystErrorState(message: e.toString()),
          data: (list) => list.isEmpty
              ? const Text('No OMR templates configured.')
              : Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: list
                      .map(
                        (o) => Container(
                          width: 240,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: c.canvasBackground,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusSm),
                            border: Border.all(color: c.borderLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                o['name']?.toString() ?? '',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${o['question_count']} Q • ${o['option_count']} opts • ${o['pin_digits']}-digit PIN',
                                style:
                                    TextStyle(fontSize: 12, color: c.textMuted),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}

class _GovTabChip extends StatelessWidget {
  const _GovTabChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Material(
      color: selected ? c.primary : c.surfaceWhite,
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(color: selected ? c.primary : c.borderLight),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? c.primaryForeground : c.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? c.primaryForeground : c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
