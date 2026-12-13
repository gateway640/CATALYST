import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/super_admin_models.dart';
import 'super_admin_controller.dart';

class SuperAdminDashboardScreen extends ConsumerStatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  ConsumerState<SuperAdminDashboardScreen> createState() =>
      _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState
    extends ConsumerState<SuperAdminDashboardScreen> {
  bool _runningWorker = false;

  Future<void> _openBroadcastDialog() async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Broadcast Announcement to College Admins',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CatalystTextField(label: 'Title', controller: titleCtrl),
          const SizedBox(height: CatalystSpacing.s12),
          CatalystTextField(
            label: 'Message',
            controller: bodyCtrl,
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Broadcast',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
      final recipients = await ref
          .read(superAdminRepositoryProvider)
          .broadcastAnnouncement(
            title: titleCtrl.text,
            body: bodyCtrl.text,
          );
      if (mounted) {
        CatalystToast.show(
          context,
          'Broadcast sent to $recipients college admin(s).',
          tone: CatalystToastTone.success,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final metricsAsync = ref.watch(platformMetricsProvider);
    final auditAsync = ref.watch(_recentAuditsProvider);
    final eventsAsync = ref.watch(_domainEventsProvider);
    final boot = ref.watch(bootControllerProvider).value;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(platformMetricsProvider);
        ref.invalidate(_recentAuditsProvider);
        ref.invalidate(_domainEventsProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(CatalystSpacing.s24),
        children: [
          Wrap(
            spacing: CatalystSpacing.s12,
            runSpacing: CatalystSpacing.s8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Platform Control Center',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Wrap(
                spacing: CatalystSpacing.s8,
                children: [
                  CatalystButton(
                    label: 'Broadcast to Admins',
                    variant: CatalystButtonVariant.secondary,
                    icon: Iconsax.sms_notification_copy,
                    onPressed: _openBroadcastDialog,
                  ),
                  CatalystButton(
                    label: 'Run Outbox Worker',
                    icon: Iconsax.flash_1_copy,
                    isLoading: _runningWorker,
                    onPressed: () async {
                      setState(() => _runningWorker = true);
                      try {
                        final res = await ref
                            .read(superAdminRepositoryProvider)
                            .runOutboxWorkerNow();
                        ref.invalidate(_domainEventsProvider);
                        if (context.mounted) {
                          CatalystToast.show(
                            context,
                            'Worker ran: processed ${res['processed'] ?? 0}, failed ${res['failed'] ?? 0}.',
                            tone: CatalystToastTone.success,
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          CatalystToast.show(context, '$e',
                              tone: CatalystToastTone.danger);
                        }
                      } finally {
                        if (mounted) setState(() => _runningWorker = false);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s16),
          if (boot?.globalMaintenance == true) ...[
            CatalystCard(
              padding: const EdgeInsets.all(CatalystSpacing.s16),
              child: Row(
                children: [
                  Icon(
                    Iconsax.info_circle_copy,
                    size: 18,
                    color: context.colors.warning,
                  ),
                  const SizedBox(width: CatalystSpacing.s12),
                  const Expanded(
                    child: Text(
                      'Global maintenance mode is active. Non-super-admin users are blocked.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CatalystSpacing.s20),
          ],
          metricsAsync.when(
            loading: () => const _MetricsSkeleton(),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(platformMetricsProvider),
            ),
            data: (m) => LayoutBuilder(
              builder: (ctx, constraints) {
                final cols = constraints.maxWidth >= 1000
                    ? 4
                    : (constraints.maxWidth >= 600 ? 2 : 1);
                final cardWidth = (constraints.maxWidth -
                        CatalystSpacing.s16 * (cols - 1)) /
                    cols;
                return Wrap(
                  spacing: CatalystSpacing.s16,
                  runSpacing: CatalystSpacing.s16,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: CatalystGradientTrackerCard(
                        title: 'Total Colleges',
                        value: '${m.totalColleges}',
                        subtitle: '${m.activeColleges} active live tenants',
                        chipLabel: 'Tenants',
                        gradient: ShadcnColors.purpleGradient,
                        icon: Iconsax.buildings_2_copy,
                        progress: m.totalColleges == 0
                            ? 0.2
                            : m.activeColleges / m.totalColleges,
                        onTap: () => context.go('/super-admin/colleges'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: CatalystGradientTrackerCard(
                        title: 'Platform Users',
                        value: '${m.totalUsers}',
                        subtitle:
                            '${m.collegeAdmins} admins • ${m.facultyCount} faculty',
                        chipLabel: 'Identities',
                        gradient: ShadcnColors.blueGradient,
                        icon: Iconsax.people_copy,
                        progress: 0.82,
                        onTap: () => context.go('/super-admin/users'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: CatalystGradientTrackerCard(
                        title: 'Enrolled Students',
                        value: '${m.studentCount}',
                        subtitle: 'Across all active campuses',
                        chipLabel: 'Students',
                        gradient: ShadcnColors.amberGradient,
                        icon: Iconsax.teacher_copy,
                        progress: 0.74,
                        onTap: () => context.go('/super-admin/colleges'),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: CatalystGradientTrackerCard(
                        title: 'Suspended / Expired',
                        value: '${m.suspendedOrExpiredColleges}',
                        subtitle: 'Tenant access restricted',
                        chipLabel: 'Status',
                        gradient: ShadcnColors.pinkGradient,
                        icon: Iconsax.shield_tick_copy,
                        progress: m.totalColleges == 0
                            ? 0.1
                            : m.suspendedOrExpiredColleges / m.totalColleges,
                        onTap: () => context.go('/super-admin/maintenance'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: CatalystSpacing.s32),
          Text(
            'Recent platform audit events',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: CatalystSpacing.s12),
          auditAsync.when(
            loading: () => const CatalystSkeletonLoader(height: 180),
            error: (e, _) => CatalystErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(_recentAuditsProvider),
            ),
            data: (logs) => CatalystDataTable<AuditLogModel>(
              items: logs,
              pageSize: 8,
              emptyTitle: 'No audit events yet',
              emptyMessage: 'Sensitive actions will appear here automatically.',
              columns: [
                CatalystColumn(
                  label: 'Action',
                  sortValue: (a) => a.action,
                  cellBuilder: (_, a) => CatalystBadge(label: a.action),
                ),
                CatalystColumn(
                  label: 'Entity',
                  sortValue: (a) => a.entity,
                  cellBuilder: (_, a) => Text(a.entity),
                ),
                CatalystColumn(
                  label: 'Actor role',
                  sortValue: (a) => a.actorRole ?? '',
                  cellBuilder: (_, a) => Text(a.actorRole ?? 'system'),
                ),
                CatalystColumn(
                  label: 'Timestamp',
                  sortValue: (a) => a.createdAt,
                  cellBuilder: (ctx, a) => Text(
                    a.createdAt.toLocal().toString().substring(0, 19),
                    style: catalystMonoStyle(ctx, fontSize: 12),
                  ),
                ),
              ],
              mobileCardBuilder: (ctx, a) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CatalystBadge(label: a.action),
                      Text(
                        a.createdAt.toLocal().toString().substring(0, 16),
                        style: catalystMonoStyle(ctx, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s8),
                  Text('${a.entity} • ${a.actorRole ?? 'system'}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: CatalystSpacing.s32),
          Text(
            'Domain Event Outbox & Dead-Letter Queue',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: CatalystSpacing.s12),
          eventsAsync.when(
            loading: () => const CatalystSkeletonLoader(height: 120),
            error: (e, _) => CatalystErrorState(message: e.toString()),
            data: (events) => events.isEmpty
                ? const CatalystEmptyState(
                    icon: Iconsax.tick_circle_copy,
                    title: 'Outbox queue healthy',
                    message: 'No pending or dead-lettered domain events.',
                  )
                : Column(
                    children: events.take(15).map((ev) {
                      final st = (ev['status'] ?? 'pending').toString();
                      return Padding(
                        padding:
                            const EdgeInsets.only(bottom: CatalystSpacing.s8),
                        child: CatalystCard(
                          padding: const EdgeInsets.all(CatalystSpacing.s12),
                          child: Wrap(
                            spacing: CatalystSpacing.s12,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${ev['event_type']} (attempts: ${ev['attempts'] ?? 0})',
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  if (ev['last_error'] != null)
                                    Text(
                                      ev['last_error'].toString(),
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: context.colors.danger),
                                    ),
                                ],
                              ),
                              Wrap(
                                spacing: CatalystSpacing.s8,
                                children: [
                                  CatalystBadge(
                                    label: st.toUpperCase(),
                                    tone: st == 'processed'
                                        ? CatalystBadgeTone.success
                                        : st == 'dead_letter'
                                            ? CatalystBadgeTone.danger
                                            : CatalystBadgeTone.warning,
                                  ),
                                  if (st == 'dead_letter' || st == 'retry')
                                    CatalystButton(
                                      label: 'Retry',
                                      size: CatalystButtonSize.compact,
                                      variant: CatalystButtonVariant.secondary,
                                      onPressed: () async {
                                        await ref
                                            .read(superAdminRepositoryProvider)
                                            .retryDomainEvent(
                                                ev['id'].toString());
                                        ref.invalidate(_domainEventsProvider);
                                      },
                                    ),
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
      ),
    );
  }
}

final _domainEventsProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchDomainEvents(),
);

final _recentAuditsProvider = FutureProvider<List<AuditLogModel>>(
  (ref) => ref.watch(superAdminRepositoryProvider).fetchAuditLogs(limit: 20),
);

class _MetricsSkeleton extends StatelessWidget {
  const _MetricsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: CatalystSkeletonLoader(height: 112)),
        SizedBox(width: CatalystSpacing.s16),
        Expanded(child: CatalystSkeletonLoader(height: 112)),
      ],
    );
  }
}
