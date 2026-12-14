import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/domain/auth_models.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/shared_repository.dart';

class LeaveManagementScreen extends ConsumerStatefulWidget {
  const LeaveManagementScreen({this.canApprove = false, super.key});

  final bool canApprove;

  @override
  ConsumerState<LeaveManagementScreen> createState() =>
      _LeaveManagementScreenState();
}

class _LeaveManagementScreenState extends ConsumerState<LeaveManagementScreen> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _myLeaves = [];
  List<Map<String, dynamic>> _approvalQueue = [];
  bool _loading = true;
  String? _error;
  int _activeTab = 0;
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
    final boot = ref.read(bootControllerProvider).value;
    final schoolId = ref.read(schoolIdProvider);
    if (boot == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(sharedRepositoryProvider);
      final mine = await repo.fetchMyLeaves();
      final queue = (widget.canApprove && schoolId != null)
          ? await repo.fetchSchoolLeaveQueue(schoolId)
          : <Map<String, dynamic>>[];
      if (mounted) {
        setState(() {
          _myLeaves = mine;
          _approvalQueue = queue;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _openApplyPanel() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    final reasonCtrl = TextEditingController();
    var leaveType = 'sick';
    var startDate = DateTime.now();
    var endDate = DateTime.now();
    var confirmed = false;
    var saving = false;

    String fmt(DateTime d) => d.toIso8601String().split('T').first;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Apply for Leave',
      subtitle: 'Submit a leave request for faculty or admin approval',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Leave Type',
            value: leaveType,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'sick', label: 'Sick Leave'),
              CleanDropdownOption(value: 'casual', label: 'Casual Leave'),
              CleanDropdownOption(value: 'duty', label: 'On Duty (OD)'),
              CleanDropdownOption(value: 'emergency', label: 'Emergency'),
            ],
            onChanged: (v) => setD(() => leaveType = v),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Start Date',
                      style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                            color: ctx.clean.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 6),
                    CleanButton(
                      label: fmt(startDate),
                      icon: LucideIcons.calendar,
                      variant: CleanButtonVariant.outline,
                      fullWidth: true,
                      onPressed: () async {
                        final picked = await showCleanDateTimePanel(
                          context: ctx,
                          initialDateTime: startDate,
                          title: 'Select Start Date',
                          subtitle: 'Choose the first day of your leave',
                          includeTime: false,
                          allowPastDates: true,
                          applyLabel: 'Set Start Date',
                        );
                        if (picked != null) {
                          setD(() {
                            startDate = picked;
                            if (endDate.isBefore(picked)) endDate = picked;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'End Date',
                      style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                            color: ctx.clean.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 6),
                    CleanButton(
                      label: fmt(endDate),
                      icon: LucideIcons.calendar,
                      variant: CleanButtonVariant.outline,
                      fullWidth: true,
                      onPressed: () async {
                        final picked = await showCleanDateTimePanel(
                          context: ctx,
                          initialDateTime: endDate.isBefore(startDate)
                              ? startDate
                              : endDate,
                          title: 'Select End Date',
                          subtitle: 'Choose the final day of your leave',
                          includeTime: false,
                          allowPastDates: true,
                          applyLabel: 'Set End Date',
                        );
                        if (picked != null) {
                          setD(() {
                            endDate =
                                picked.isBefore(startDate) ? startDate : picked;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            label: 'Reason',
            controller: reasonCtrl,
            minLines: 3,
            maxLines: 5,
            hint: 'Provide clear context or medical/academic details...',
            onChanged: (_) => setD(() {}),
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
                'Confirm leave dates and submit this application for approval.',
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
        final valid = reasonCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Confirm & Submit',
              icon: LucideIcons.send,
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        final role = ref
                                    .read(bootControllerProvider)
                                    .value
                                    ?.parsedRole ==
                                UserRole.student
                            ? 'student'
                            : 'faculty';
                        await ref.read(sharedRepositoryProvider).submitLeave(
                              schoolId: schoolId,
                              applicantRole: role,
                              leaveType: leaveType,
                              startDate: startDate,
                              endDate: endDate,
                              reason: reasonCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        _load();
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Leave request submitted.',
                            tone: CatalystToastTone.success,
                          );
                        }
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
    reasonCtrl.dispose();
  }

  Future<void> _openDecisionPanel(
    Map<String, dynamic> item,
    String decision,
  ) async {
    final isApprove = decision == 'approved';
    final prof = item['profiles'] as Map<String, dynamic>?;
    final name = prof?['full_name']?.toString() ?? 'Applicant';
    final role = item['applicant_role']?.toString() ?? '';
    final type = item['leave_type']?.toString().toUpperCase() ?? 'LEAVE';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: isApprove ? 'Approve Leave Request' : 'Reject Leave Request',
      subtitle: '$name ($role)',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CleanStatusBadge(
                      label: type,
                      tone: CleanStatusTone.blue,
                    ),
                    Text(
                      '${item['start_date']} → ${item['end_date']}',
                      style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Reason',
                  style: Theme.of(ctx).textTheme.labelSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  item['reason']?.toString() ?? '—',
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: isApprove
                  ? ctx.clean.successBg
                  : ctx.clean.destructiveBg,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: isApprove
                    ? ctx.clean.successBorder
                    : ctx.clean.destructiveBorder,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor:
                  isApprove ? ctx.clean.success : ctx.clean.destructive,
              title: Text(
                isApprove
                    ? 'Confirm approving this leave application and marking dates excused.'
                    : 'Confirm rejecting this leave application for $name.',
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
            label: isApprove ? 'Confirm Approval' : 'Confirm Rejection',
            variant: isApprove
                ? CleanButtonVariant.success
                : CleanButtonVariant.destructive,
            icon: isApprove ? LucideIcons.check : LucideIcons.x,
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref.read(sharedRepositoryProvider).decideLeave(
                            requestId: item['id'].toString(),
                            decision: decision,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      _load();
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Leave $decision.',
                          tone: CatalystToastTone.success,
                        );
                      }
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

  CleanStatusTone _statusTone(String st) => switch (st.toLowerCase()) {
        'approved' => CleanStatusTone.success,
        'rejected' => CleanStatusTone.danger,
        _ => CleanStatusTone.warning,
      };

  List<Map<String, dynamic>> _filterList(List<Map<String, dynamic>> raw) {
    final q = _searchCtrl.text.trim().toLowerCase();
    return raw.where((item) {
      final st = (item['status'] ?? 'pending').toString().toLowerCase();
      if (_statusFilter != 'all' && st != _statusFilter) return false;
      if (q.isEmpty) return true;
      final prof = item['profiles'] as Map<String, dynamic>?;
      final name = (prof?['full_name'] ?? '').toString().toLowerCase();
      final type = (item['leave_type'] ?? '').toString().toLowerCase();
      final reason = (item['reason'] ?? '').toString().toLowerCase();
      return name.contains(q) || type.contains(q) || reason.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    final isAdmin = boot?.parsedRole == UserRole.schoolAdmin ||
        boot?.parsedRole == UserRole.superAdmin;

    final pendingCount =
        _approvalQueue.where((e) => e['status'] == 'pending').length;
    final showApprovalQueue = widget.canApprove && _activeTab == 0;
    final sourceList = showApprovalQueue
        ? _approvalQueue
        : (isAdmin ? _approvalQueue : _myLeaves);
    final filtered = _filterList(sourceList);

    final showFilterStrip = sourceList.isNotEmpty ||
        _searchCtrl.text.isNotEmpty ||
        _statusFilter != 'all';

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: showApprovalQueue ? 'Leave Approvals' : 'Leave History',
            subtitle: widget.canApprove
                ? 'Review student & faculty leave requests and track campus approvals'
                : 'Submit leave applications and monitor approval decisions',
            trailing: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (widget.canApprove) ...[
                  _TabPill(
                    label: 'Approval Queue ($pendingCount)',
                    active: _activeTab == 0,
                    onTap: () => setState(() => _activeTab = 0),
                  ),
                  _TabPill(
                    label: isAdmin
                        ? 'All History (${_approvalQueue.length})'
                        : 'My Requests (${_myLeaves.length})',
                    active: _activeTab == 1,
                    onTap: () => setState(() => _activeTab = 1),
                  ),
                ],
                if (!isAdmin)
                  CleanButton(
                    label: 'Apply Leave',
                    icon: LucideIcons.plus,
                    size: CleanButtonSize.compact,
                    onPressed: _openApplyPanel,
                  ),
              ],
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 180),
                  )
                : _error != null
                    ? CatalystErrorState(message: _error!, onRetry: _load)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showFilterStrip) ...[
                            LayoutBuilder(
                              builder: (_, box) {
                                final compact = box.maxWidth < 600;
                                final search = CleanSearchInput(
                                  height: 36,
                                  controller: _searchCtrl,
                                  hint: showApprovalQueue
                                      ? 'Search applicant, leave type, or reason...'
                                      : 'Search leave type or reason...',
                                  onChanged: (_) => setState(() {}),
                                );
                                final filter = CleanDropdown<String>(
                                  value: _statusFilter,
                                  height: 36,
                                  expandTrigger: compact,
                                  options: const [
                                    CleanDropdownOption(
                                        value: 'all', label: 'All Statuses'),
                                    CleanDropdownOption(
                                        value: 'pending', label: 'Pending'),
                                    CleanDropdownOption(
                                        value: 'approved', label: 'Approved'),
                                    CleanDropdownOption(
                                        value: 'rejected', label: 'Rejected'),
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
                                    SizedBox(width: 155, child: filter),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (showApprovalQueue)
                            _buildQueueTable(filtered, c)
                          else
                            _buildPersonalTable(filtered, c),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildQueueTable(List<Map<String, dynamic>> list, AppColors c) {
    return CatalystDataTable<Map<String, dynamic>>(
      items: list,
      embedded: true,
      emptyTitle: 'No Leave Applications',
      emptyMessage:
          'Student and faculty leave requests matching your filter appear here.',
      columns: [
        CatalystColumn<Map<String, dynamic>>(
          label: 'Applicant',
          sortValue: (r) =>
              ((r['profiles'] as Map<String, dynamic>?)?['full_name'] ?? '')
                  .toString(),
          cellBuilder: (_, r) {
            final prof = r['profiles'] as Map<String, dynamic>?;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  prof?['full_name']?.toString() ?? 'Applicant',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  (r['applicant_role'] ?? '').toString().toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
        CatalystColumn<Map<String, dynamic>>(
          label: 'Type & Dates',
          sortValue: (r) => (r['start_date'] ?? '').toString(),
          cellBuilder: (_, r) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                r['leave_type'].toString().toUpperCase(),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                '${r['start_date']} → ${r['end_date']}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ],
          ),
        ),
        CatalystColumn<Map<String, dynamic>>(
          label: 'Reason',
          cellBuilder: (_, r) => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Text(
              r['reason']?.toString() ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: c.textSecondary),
            ),
          ),
        ),
        CatalystColumn<Map<String, dynamic>>(
          label: 'Status',
          sortValue: (r) => (r['status'] ?? 'pending').toString(),
          cellBuilder: (_, r) {
            final st = r['status']?.toString() ?? 'pending';
            return CleanStatusBadge(
              label: st.toUpperCase(),
              tone: _statusTone(st),
            );
          },
        ),
        CatalystColumn<Map<String, dynamic>>(
          label: 'Actions',
          cellBuilder: (_, r) {
            final st = r['status']?.toString() ?? 'pending';
            if (st != 'pending') {
              return Text('Processed',
                  style: Theme.of(context).textTheme.bodySmall);
            }
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CleanButton(
                  label: 'Approve',
                  variant: CleanButtonVariant.successOutline,
                  icon: LucideIcons.check,
                  size: CleanButtonSize.compact,
                  onPressed: () => _openDecisionPanel(r, 'approved'),
                ),
                const SizedBox(width: 8),
                CleanButton(
                  label: 'Reject',
                  size: CleanButtonSize.compact,
                  variant: CleanButtonVariant.destructiveOutline,
                  icon: LucideIcons.x,
                  onPressed: () => _openDecisionPanel(r, 'rejected'),
                ),
              ],
            );
          },
        ),
      ],
      mobileCardBuilder: (_, r) {
        final st = r['status']?.toString() ?? 'pending';
        final prof = r['profiles'] as Map<String, dynamic>?;
        return Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${prof?['full_name'] ?? 'Applicant'} (${r['applicant_role']})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  CleanStatusBadge(
                    label: st.toUpperCase(),
                    tone: _statusTone(st),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${r['leave_type'].toString().toUpperCase()}  •  ${r['start_date']} → ${r['end_date']}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
              const SizedBox(height: 6),
              Text(r['reason']?.toString() ?? ''),
              if (st == 'pending') ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CleanButton(
                      label: 'Reject',
                      size: CleanButtonSize.compact,
                      variant: CleanButtonVariant.destructiveOutline,
                      icon: LucideIcons.x,
                      onPressed: () => _openDecisionPanel(r, 'rejected'),
                    ),
                    const SizedBox(width: 8),
                    CleanButton(
                      label: 'Approve',
                      size: CleanButtonSize.compact,
                      variant: CleanButtonVariant.successOutline,
                      icon: LucideIcons.check,
                      onPressed: () => _openDecisionPanel(r, 'approved'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildPersonalTable(List<Map<String, dynamic>> list, AppColors c) {
    return CatalystDataTable<Map<String, dynamic>>(
      items: list,
      embedded: true,
      emptyTitle: 'No Leave Requests',
      emptyMessage: 'Submitted leave applications will appear here.',
      columns: [
        CatalystColumn<Map<String, dynamic>>(
          label: 'Type',
          sortValue: (r) => (r['leave_type'] ?? '').toString(),
          cellBuilder: (_, r) => CleanStatusBadge(
            label: r['leave_type'].toString().toUpperCase(),
            tone: CleanStatusTone.blue,
          ),
        ),
        CatalystColumn<Map<String, dynamic>>(
          label: 'Duration',
          sortValue: (r) => (r['start_date'] ?? '').toString(),
          cellBuilder: (_, r) => Text(
            '${r['start_date']} → ${r['end_date']}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ),
        CatalystColumn<Map<String, dynamic>>(
          label: 'Reason',
          cellBuilder: (_, r) => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              r['reason']?.toString() ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: c.textSecondary),
            ),
          ),
        ),
        CatalystColumn<Map<String, dynamic>>(
          label: 'Status',
          sortValue: (r) => (r['status'] ?? 'pending').toString(),
          cellBuilder: (_, r) {
            final st = r['status']?.toString() ?? 'pending';
            return CleanStatusBadge(
              label: st.toUpperCase(),
              tone: _statusTone(st),
            );
          },
        ),
      ],
      mobileCardBuilder: (_, r) {
        final st = r['status']?.toString() ?? 'pending';
        return Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CleanStatusBadge(
                    label: r['leave_type'].toString().toUpperCase(),
                    tone: CleanStatusTone.blue,
                  ),
                  CleanStatusBadge(
                    label: st.toUpperCase(),
                    tone: _statusTone(st),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${r['start_date']} → ${r['end_date']}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
              const SizedBox(height: 4),
              Text(r['reason']?.toString() ?? ''),
            ],
          ),
        );
      },
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Material(
      color: active ? c.primary : c.surfaceWhite,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: active ? c.primary : c.borderLight,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: active ? Colors.white : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
