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
  List<Map<String, dynamic>> _myLeaves = [];
  List<Map<String, dynamic>> _approvalQueue = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final boot = ref.read(bootControllerProvider).value;
    final collegeId = ref.read(collegeIdProvider);
    if (boot == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(sharedRepositoryProvider);
      final mine = await repo.fetchMyLeaves();
      final queue = (widget.canApprove && collegeId != null)
          ? await repo.fetchCollegeLeaveQueue(collegeId)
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

  Future<void> _openApplyDialog() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    final reasonCtrl = TextEditingController();
    var leaveType = 'sick';
    var startDate = DateTime.now();
    var endDate = DateTime.now();
    var saving = false;

    await showCatalystDialog<void>(
      context: context,
      title: 'Apply for Leave',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: leaveType,
              decoration: const InputDecoration(labelText: 'Leave Type'),
              items: const [
                DropdownMenuItem(value: 'sick', child: Text('Sick Leave')),
                DropdownMenuItem(value: 'casual', child: Text('Casual Leave')),
                DropdownMenuItem(value: 'duty', child: Text('On Duty')),
                DropdownMenuItem(value: 'emergency', child: Text('Emergency')),
              ],
              onChanged: (v) => setD(() => leaveType = v ?? 'sick'),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: CatalystButton(
                    label: 'From: ${startDate.toIso8601String().split('T').first}',
                    variant: CatalystButtonVariant.secondary,
                    size: CatalystButtonSize.compact,
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: startDate,
                        firstDate: DateTime.now().subtract(const Duration(days: 7)),
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                      );
                      if (picked != null) {
                        setD(() {
                          startDate = picked;
                          if (endDate.isBefore(picked)) endDate = picked;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s8),
                Expanded(
                  child: CatalystButton(
                    label: 'To: ${endDate.toIso8601String().split('T').first}',
                    variant: CatalystButtonVariant.secondary,
                    size: CatalystButtonSize.compact,
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: endDate,
                        firstDate: startDate,
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                      );
                      if (picked != null) setD(() => endDate = picked);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: CatalystSpacing.s12),
            CatalystTextField(
              label: 'Reason',
              controller: reasonCtrl,
              maxLines: 3,
              hint: 'Provide reason for leave...',
            ),
            const SizedBox(height: CatalystSpacing.s16),
            CatalystButton(
              label: 'Submit Request',
              isLoading: saving,
              onPressed: () async {
                if (reasonCtrl.text.trim().isEmpty) return;
                setD(() => saving = true);
                try {
                  final role =
                      ref.read(bootControllerProvider).value?.parsedRole ==
                              UserRole.student
                          ? 'student'
                          : 'faculty';
                  await ref.read(sharedRepositoryProvider).submitLeave(
                        collegeId: collegeId,
                        applicantRole: role,
                        leaveType: leaveType,
                        startDate: startDate,
                        endDate: endDate,
                        reason: reasonCtrl.text,
                      );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  _load();
                  if (mounted) {
                    CatalystToast.show(context, 'Leave request submitted.',
                        tone: CatalystToastTone.success);
                  }
                } catch (e) {
                  setD(() => saving = false);
                  if (mounted) {
                    CatalystToast.show(context, e.toString(),
                        tone: CatalystToastTone.danger);
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
    reasonCtrl.dispose();
  }

  Future<void> _decide(String id, String decision) async {
    try {
      await ref.read(sharedRepositoryProvider).decideLeave(
            requestId: id,
            decision: decision,
          );
      _load();
      if (mounted) {
        CatalystToast.show(context, 'Leave $decision.',
            tone: CatalystToastTone.success);
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, e.toString(),
            tone: CatalystToastTone.danger);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    final isAdmin = boot?.parsedRole == UserRole.collegeAdmin;

    return DefaultTabController(
      length: widget.canApprove ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(CatalystSpacing.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: CatalystSpacing.s12,
              runSpacing: CatalystSpacing.s12,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Leave Management',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: CatalystSpacing.s4),
                    Text(
                      widget.canApprove
                          ? 'Review leave applications and manage your own requests.'
                          : 'Apply for leave and track approval status.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CatalystButton(
                      label: 'Refresh',
                      variant: CatalystButtonVariant.secondary,
                      icon: LucideIcons.refreshCw,
                      onPressed: _load,
                    ),
                    if (!isAdmin) ...[
                      const SizedBox(width: CatalystSpacing.s8),
                      CatalystButton(
                        label: 'Apply Leave',
                        icon: LucideIcons.plus,
                        onPressed: _openApplyDialog,
                      ),
                    ],
                  ],
                ),
              ],
            ),
            if (widget.canApprove) ...[
              const SizedBox(height: CatalystSpacing.s12),
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: 'Approval Queue (${_approvalQueue.where((e) => e['status'] == 'pending').length})'),
                  if (!isAdmin) Tab(text: 'My Requests (${_myLeaves.length})') else const Tab(text: 'History'),
                ],
              ),
            ],
            const SizedBox(height: CatalystSpacing.s16),
            Expanded(
              child: _loading
                  ? const CatalystSkeletonLoader(height: 220)
                  : _error != null
                      ? CatalystErrorState(message: _error!, onRetry: _load)
                      : widget.canApprove
                          ? TabBarView(
                          children: [
                            _buildQueueList(_approvalQueue),
                            _buildMyList(isAdmin ? _approvalQueue : _myLeaves),
                          ],
                        )
                      : _buildMyList(_myLeaves),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyList(List<Map<String, dynamic>> list) {
    if (list.isEmpty) {
      return const CatalystEmptyState(
        icon: LucideIcons.calendarOff,
        title: 'No Leave Requests',
        message: 'Submitted leave applications will appear here.',
      );
    }
    return ListView.separated(
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: CatalystSpacing.s8),
      itemBuilder: (_, i) {
        final item = list[i];
        final st = item['status']?.toString() ?? 'pending';
        return CatalystCard(
          child: ListTile(
            title: Text('${item['leave_type'].toString().toUpperCase()}  •  ${item['start_date']} to ${item['end_date']}'),
            subtitle: Text(item['reason']?.toString() ?? ''),
            trailing: CatalystBadge(
              label: st.toUpperCase(),
              tone: st == 'approved'
                  ? CatalystBadgeTone.success
                  : (st == 'rejected' ? CatalystBadgeTone.danger : CatalystBadgeTone.warning),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQueueList(List<Map<String, dynamic>> list) {
    if (list.isEmpty) {
      return const CatalystEmptyState(
        icon: LucideIcons.inbox,
        title: 'No Leave Applications',
        message: 'Student and faculty leave requests will appear here for review.',
      );
    }
    return ListView.separated(
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: CatalystSpacing.s8),
      itemBuilder: (_, i) {
        final item = list[i];
        final st = item['status']?.toString() ?? 'pending';
        final prof = item['profiles'] as Map<String, dynamic>?;
        return CatalystCard(
          child: ListTile(
            title: Text('${prof?['full_name'] ?? 'Applicant'} (${item['applicant_role']})'),
            subtitle: Text('${item['leave_type'].toString().toUpperCase()} • ${item['start_date']} → ${item['end_date']}\n${item['reason']}'),
            isThreeLine: true,
            trailing: st == 'pending'
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CatalystButton(
                        label: 'Approve',
                        size: CatalystButtonSize.compact,
                        onPressed: () => _decide(item['id'].toString(), 'approved'),
                      ),
                      const SizedBox(width: CatalystSpacing.s8),
                      CatalystButton(
                        label: 'Reject',
                        size: CatalystButtonSize.compact,
                        variant: CatalystButtonVariant.destructive,
                        onPressed: () => _decide(item['id'].toString(), 'rejected'),
                      ),
                    ],
                  )
                : CatalystBadge(
                    label: st.toUpperCase(),
                    tone: st == 'approved' ? CatalystBadgeTone.success : CatalystBadgeTone.danger,
                  ),
          ),
        );
      },
    );
  }
}
