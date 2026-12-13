import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../data/shared_repository.dart';

/// Opens Notifications as a FinScope right-side drawer sheet instead of navigating away.
Future<void> openNotificationsSidePanel(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onOpenFullInbox,
}) {
  return showCleanSidePanel<void>(
    context: context,
    title: 'Notifications',
    subtitle: 'Live alerts, announcements & status updates',
    width: 440,
    builder: (panelCtx) => Consumer(
      builder: (ctx, panelRef, _) {
        final c = ctx.clean;
        final notifsAsync = panelRef.watch(notificationsProvider);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    CleanButton(
                      label: 'Mark all read',
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      icon: LucideIcons.checkCheck,
                      onPressed: () async {
                        await panelRef
                            .read(sharedRepositoryProvider)
                            .markAllNotificationsRead();
                        panelRef.invalidate(notificationsProvider);
                      },
                    ),
                    CleanButton(
                      label: 'Refresh',
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      icon: LucideIcons.refreshCw,
                      onPressed: () =>
                          panelRef.invalidate(notificationsProvider),
                    ),
                  ],
                ),
                if (onOpenFullInbox != null)
                  CleanButton(
                    label: 'Full View',
                    variant: CleanButtonVariant.ghost,
                    size: CleanButtonSize.compact,
                    onPressed: () {
                      Navigator.of(panelCtx).pop();
                      onOpenFullInbox();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Divider(height: 1, color: c.borderSubtle),
            const SizedBox(height: 8),
            notifsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: ShadSkeleton(height: 200),
              ),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => panelRef.invalidate(notificationsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: CatalystEmptyState(
                      icon: LucideIcons.bellOff,
                      title: 'All caught up',
                      message:
                          'New alerts and platform notifications appear here live.',
                    ),
                  );
                }
                return Column(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) Divider(height: 1, color: c.borderSubtle),
                      Builder(
                        builder: (_) {
                          final n = items[i];
                          final isRead = n['is_read'] == true;
                          final cat = n['category']?.toString() ?? 'general';
                          return InkWell(
                            onTap: isRead
                                ? null
                                : () async {
                                    await panelRef
                                        .read(sharedRepositoryProvider)
                                        .markNotificationRead(
                                            n['id'].toString());
                                    panelRef.invalidate(notificationsProvider);
                                  },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 12,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    margin: const EdgeInsets.only(
                                        top: 6, right: 10),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isRead
                                          ? Colors.transparent
                                          : c.accentBlue,
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                n['title']?.toString() ??
                                                    'Notification',
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: isRead
                                                      ? FontWeight.w500
                                                      : FontWeight.w600,
                                                  color: c.textPrimary,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            CleanStatusBadge(
                                              label: cat.toUpperCase(),
                                              tone: isRead
                                                  ? CleanStatusTone.neutral
                                                  : CleanStatusTone.blue,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          n['body']?.toString() ?? '',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: c.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          (n['created_at']?.toString() ?? '')
                                              .split('.')
                                              .first
                                              .replaceFirst('T', ' '),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: c.textMuted,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        );
      },
    ),
  );
}

class NotificationsInboxScreen extends ConsumerWidget {
  const NotificationsInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifsAsync = ref.watch(notificationsProvider);
    final c = context.clean;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notifications',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Attendance alerts, published results, leave decisions, and certificates.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  CleanButton(
                    label: 'Mark all read',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: LucideIcons.checkCheck,
                    onPressed: () async {
                      await ref
                          .read(sharedRepositoryProvider)
                          .markAllNotificationsRead();
                      ref.invalidate(notificationsProvider);
                    },
                  ),
                  CleanButton(
                    label: 'Refresh',
                    variant: CleanButtonVariant.ghost,
                    size: CleanButtonSize.compact,
                    icon: LucideIcons.refreshCw,
                    onPressed: () => ref.invalidate(notificationsProvider),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: notifsAsync.when(
              loading: () => const ShadSkeleton(height: 220),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(notificationsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const CatalystEmptyState(
                    icon: LucideIcons.bellOff,
                    title: 'All caught up',
                    message:
                        'Important academic notifications will appear here in real time.',
                  );
                }
                return CleanCard(
                  padding: EdgeInsets.zero,
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: c.borderSubtle),
                    itemBuilder: (ctx, i) {
                      final n = items[i];
                      final isRead = n['is_read'] == true;
                      final cat = n['category']?.toString() ?? 'general';
                      return InkWell(
                        onTap: isRead
                            ? null
                            : () async {
                                await ref
                                    .read(sharedRepositoryProvider)
                                    .markNotificationRead(n['id'].toString());
                                ref.invalidate(notificationsProvider);
                              },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                margin:
                                    const EdgeInsets.only(top: 6, right: 12),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isRead
                                      ? Colors.transparent
                                      : c.accentBlue,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            n['title']?.toString() ??
                                                'Notification',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: isRead
                                                  ? FontWeight.w500
                                                  : FontWeight.w600,
                                              color: c.textPrimary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        CleanStatusBadge(
                                          label: cat.toUpperCase(),
                                          tone: isRead
                                              ? CleanStatusTone.neutral
                                              : CleanStatusTone.blue,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      n['body']?.toString() ?? '',
                                      style:
                                          Theme.of(context).textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      (n['created_at']?.toString() ?? '')
                                          .split('.')
                                          .first
                                          .replaceFirst('T', ' '),
                                      style: catalystMonoStyle(
                                        context,
                                        fontSize: 11.5,
                                        color: c.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
