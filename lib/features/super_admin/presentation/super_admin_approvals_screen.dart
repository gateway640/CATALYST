import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import 'super_admin_controller.dart';

final _crossRequestsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, status) {
  return ref
      .watch(superAdminRepositoryProvider)
      .fetchCrossSchoolRequests(status: status == 'all' ? null : status);
});

final _pendingExamsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(superAdminRepositoryProvider).fetchPendingExamApprovals();
});

class SuperAdminApprovalsScreen extends ConsumerStatefulWidget {
  const SuperAdminApprovalsScreen({super.key});

  @override
  ConsumerState<SuperAdminApprovalsScreen> createState() =>
      _SuperAdminApprovalsScreenState();
}

class _SuperAdminApprovalsScreenState
    extends ConsumerState<SuperAdminApprovalsScreen> {
  String _statusFilter = 'pending';

  void _refresh() {
    ref.invalidate(_crossRequestsProvider(_statusFilter));
    ref.invalidate(_pendingExamsProvider);
    ref.invalidate(platformAnalyticsProvider);
  }

  Future<void> _decideCrossSchool(
      Map<String, dynamic> req, String decision) async {
    final noteCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    final typeLabel = _formatReqType(req['request_type']?.toString() ?? '');
    final src = (req['source_school'] as Map?)?['name'] ?? 'Source';
    final tgt = (req['target_school'] as Map?)?['name'] ?? 'Target';

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: '${decision == 'approve' ? 'Approve' : 'Reject'} $typeLabel',
      subtitle: '$src → $tgt',
      width: 460,
      builder: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ctx.clean.canvasBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            child: Text(
              req['reason']?.toString() ?? '-',
              style: TextStyle(fontSize: 13.5, color: ctx.clean.textPrimary),
            ),
          ),
          const SizedBox(height: 14),
          CatalystTextField(
            label: 'Chairperson decision note (optional)',
            controller: noteCtrl,
            minLines: 3,
            maxLines: 4,
          ),
        ],
      ),
      footerBuilder: (ctx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              decision == 'approve'
                  ? 'Confirm executing this cross-school action immediately.'
                  : 'Confirm rejecting this cross-school request.',
              style: TextStyle(fontSize: 12.5, color: ctx.clean.textPrimary),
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
                onPressed: saving ? null : () => Navigator.of(ctx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: decision == 'approve' ? 'Confirm Approve' : 'Confirm Reject',
                variant: decision == 'approve'
                    ? CleanButtonVariant.success
                    : CleanButtonVariant.destructive,
                icon: decision == 'approve'
                    ? LucideIcons.check
                    : LucideIcons.x,
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .decideCrossSchoolRequest(
                                requestId: req['id'] as String,
                                decision: decision,
                                note: noteCtrl.text,
                              );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          _refresh();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Cross-school request updated.',
                              tone: CatalystToastTone.success,
                            );
                          }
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
    noteCtrl.dispose();
  }

  Future<void> _confirmPublishExam(Map<String, dynamic> exam) async {
    var confirmed = false;
    var publishing = false;
    final schoolName = (exam['schools'] as Map?)?['name'] ?? 'School';

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Final Result Sign-Off',
      subtitle: '${exam['name']} • $schoolName',
      width: 440,
      builder: (ctx, _) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ctx.clean.infoBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: ctx.clean.infoBorder),
        ),
        child: Text(
          'Granting final Chairperson sign-off locks exam marks, computes SGPA/CGPA and class ranks, and notifies students.',
          style: TextStyle(fontSize: 13.5, color: ctx.clean.textPrimary),
        ),
      ),
      footerBuilder: (ctx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm publishing official results for ${exam['name']}.',
              style: TextStyle(fontSize: 12.5, color: ctx.clean.textPrimary),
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
                onPressed: publishing ? null : () => Navigator.of(ctx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Approve & Publish Results',
                variant: CleanButtonVariant.success,
                icon: LucideIcons.circleCheckBig,
                size: CleanButtonSize.compact,
                isLoading: publishing,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => publishing = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .approveAndPublishExam(exam['id'] as String);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          _refresh();
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Exam results published successfully.',
                              tone: CatalystToastTone.success,
                            );
                          }
                        } catch (e) {
                          setPanel(() => publishing = false);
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
  }

  String _formatReqType(String t) => switch (t) {
        'student_transfer' => 'Student Transfer',
        'visiting_faculty' => 'Visiting Faculty',
        'open_elective' => 'Open Elective',
        _ => t,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final reqAsync = ref.watch(_crossRequestsProvider(_statusFilter));
    final examsAsync = ref.watch(_pendingExamsProvider);

    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Cross-School Coordination Requests',
            subtitle:
                'Student school transfers, visiting inter-school faculty & open electives',
            trailing: Wrap(
              spacing: 8,
              children: [
                CleanDropdown<String>(
                  value: _statusFilter,
                  minMenuWidth: 160,
                  options: const [
                    CleanDropdownOption(value: 'pending', label: 'Pending'),
                    CleanDropdownOption(
                        value: 'source_approved', label: 'Source Approved'),
                    CleanDropdownOption(
                        value: 'target_approved', label: 'Target Approved'),
                    CleanDropdownOption(value: 'approved', label: 'Approved'),
                    CleanDropdownOption(value: 'rejected', label: 'Rejected'),
                    CleanDropdownOption(value: 'all', label: 'All Statuses'),
                  ],
                  onChanged: (v) => setState(() => _statusFilter = v),
                ),
                CleanButton(
                  label: 'Refresh',
                  icon: LucideIcons.refreshCw,
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  onPressed: _refresh,
                ),
              ],
            ),
            child: reqAsync.when(
              loading: () => const ShadSkeleton(height: 160),
              error: (e, _) =>
                  CatalystErrorState(message: e.toString(), onRetry: _refresh),
              data: (rows) => CatalystDataTable<Map<String, dynamic>>(
                items: rows,
                embedded: true,
                pageSize: 8,
                emptyTitle: 'No cross-school requests',
                emptyMessage:
                    'Inter-school transfers, visiting faculty & elective requests appear here.',
                columns: [
                  CatalystColumn(
                    label: 'Type',
                    cellBuilder: (_, r) => CleanStatusBadge(
                      label: _formatReqType(r['request_type']?.toString() ?? ''),
                      tone: CleanStatusTone.blue,
                    ),
                  ),
                  CatalystColumn(
                    label: 'Route',
                    cellBuilder: (_, r) {
                      final sCode =
                          (r['source_school'] as Map?)?['code']?.toString() ?? '';
                      final tCode =
                          (r['target_school'] as Map?)?['code']?.toString() ?? '';
                      return Text(
                        '${sCode.toUpperCase()} → ${tCode.toUpperCase()}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Subject / Person',
                    cellBuilder: (_, r) {
                      final stu = r['students'] as Map?;
                      final fac = r['faculty'] as Map?;
                      final subj = r['subjects'] as Map?;
                      final desc = <String>[
                        if (stu != null)
                          'Student ${(stu['profiles'] as Map?)?['full_name'] ?? stu['pin_number']}',
                        if (fac != null)
                          'Faculty ${(fac['profiles'] as Map?)?['full_name'] ?? fac['employee_id']}',
                        if (subj != null) '${subj['code']} - ${subj['name']}',
                      ].join(' • ');
                      return Text(
                        desc.isEmpty ? (r['reason']?.toString() ?? '-') : desc,
                        style: TextStyle(fontSize: 13, color: c.textSecondary),
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Status',
                    cellBuilder: (_, r) {
                      final st = r['status']?.toString() ?? 'pending';
                      return CleanStatusBadge(
                        label: st,
                        tone: st == 'approved'
                            ? CleanStatusTone.success
                            : (st == 'rejected' || st == 'cancelled'
                                ? CleanStatusTone.danger
                                : CleanStatusTone.warning),
                      );
                    },
                  ),
                  CatalystColumn(
                    label: 'Actions',
                    numeric: true,
                    cellBuilder: (_, r) {
                      final st = r['status']?.toString() ?? '';
                      if (st == 'approved' ||
                          st == 'rejected' ||
                          st == 'cancelled') {
                        return const SizedBox.shrink();
                      }
                      return Wrap(
                        spacing: 6,
                        children: [
                          CleanButton(
                            label: 'Approve',
                            variant: CleanButtonVariant.successOutline,
                            icon: LucideIcons.check,
                            size: CleanButtonSize.compact,
                            onPressed: () => _decideCrossSchool(r, 'approve'),
                          ),
                          CleanButton(
                            label: 'Reject',
                            variant: CleanButtonVariant.destructiveOutline,
                            icon: LucideIcons.x,
                            size: CleanButtonSize.compact,
                            onPressed: () => _decideCrossSchool(r, 'reject'),
                          ),
                        ],
                      );
                    },
                  ),
                ],
                mobileCardBuilder: (_, r) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatReqType(r['request_type']?.toString() ?? ''),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      r['reason']?.toString() ?? '',
                      style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Pending Exam Result Sign-Offs',
            subtitle:
                'Exams awaiting final Chairperson approval before publishing student marks',
            child: examsAsync.when(
              loading: () => const ShadSkeleton(height: 140),
              error: (e, _) =>
                  CatalystErrorState(message: e.toString(), onRetry: _refresh),
              data: (exams) => CatalystDataTable<Map<String, dynamic>>(
                items: exams,
                embedded: true,
                pageSize: 8,
                emptyTitle: 'No exams awaiting sign-off',
                emptyMessage:
                    'When Super Admin result approval is turned on, submitted exams appear here.',
                columns: [
                  CatalystColumn(
                    label: 'Exam',
                    cellBuilder: (_, ex) => Text(
                      ex['name']?.toString() ?? 'Exam',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  CatalystColumn(
                    label: 'School',
                    cellBuilder: (_, ex) => Text(
                      (ex['schools'] as Map?)?['name']?.toString() ?? '-',
                      style: TextStyle(color: c.textSecondary),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Term',
                    cellBuilder: (_, ex) => Text(
                      (ex['terms'] as Map?)?['name']?.toString() ?? '-',
                      style: TextStyle(color: c.textSecondary),
                    ),
                  ),
                  CatalystColumn(
                    label: 'Action',
                    numeric: true,
                    cellBuilder: (_, ex) => CleanButton(
                      label: 'Approve & Publish',
                      variant: CleanButtonVariant.successOutline,
                      icon: LucideIcons.circleCheckBig,
                      size: CleanButtonSize.compact,
                      onPressed: () => _confirmPublishExam(ex),
                    ),
                  ),
                ],
                mobileCardBuilder: (_, ex) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(ex['name']?.toString() ?? 'Exam'),
                  subtitle: Text(
                      (ex['schools'] as Map?)?['name']?.toString() ?? '-'),
                  trailing: CleanButton(
                    label: 'Publish',
                    variant: CleanButtonVariant.successOutline,
                    icon: LucideIcons.circleCheckBig,
                    size: CleanButtonSize.compact,
                    onPressed: () => _confirmPublishExam(ex),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
