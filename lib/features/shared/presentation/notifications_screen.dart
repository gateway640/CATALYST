import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../data/shared_repository.dart';

class NotificationsInboxScreen extends ConsumerWidget {
  const NotificationsInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifsAsync = ref.watch(notificationsProvider);
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: CatalystSpacing.s12,
            runSpacing: CatalystSpacing.s12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Notifications', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Attendance alerts, published results, leave decisions, and certificates.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CatalystButton(
                    label: 'Mark all read',
                    variant: CatalystButtonVariant.secondary,
                    size: CatalystButtonSize.compact,
                    icon: LucideIcons.checkCheck,
                    onPressed: () async {
                      await ref.read(sharedRepositoryProvider).markAllNotificationsRead();
                      ref.invalidate(notificationsProvider);
                    },
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  CatalystButton(
                    label: 'Refresh',
                    variant: CatalystButtonVariant.ghost,
                    size: CatalystButtonSize.compact,
                    icon: LucideIcons.refreshCw,
                    onPressed: () => ref.invalidate(notificationsProvider),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          Expanded(
            child: notifsAsync.when(
              loading: () => const CatalystSkeletonLoader(height: 220),
              error: (e, _) => CatalystErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(notificationsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const CatalystEmptyState(
                    icon: LucideIcons.bellOff,
                    title: 'All caught up',
                    message: 'Important academic notifications will appear here in real time.',
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: CatalystSpacing.s8),
                  itemBuilder: (ctx, i) {
                    final n = items[i];
                    final isRead = n['is_read'] == true;
                    final cat = n['category']?.toString() ?? 'general';
                    return CatalystCard(
                      onTap: isRead
                          ? null
                          : () async {
                              await ref.read(sharedRepositoryProvider).markNotificationRead(n['id'].toString());
                              ref.invalidate(notificationsProvider);
                            },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 6, right: 12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isRead ? Colors.transparent : c.accent,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        n['title']?.toString() ?? 'Notification',
                                        style: TextStyle(
                                          fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ),
                                    CatalystBadge(label: cat.toUpperCase()),
                                  ],
                                ),
                                const SizedBox(height: CatalystSpacing.s4),
                                Text(
                                  n['body']?.toString() ?? '',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: CatalystSpacing.s4),
                                Text(
                                  (n['created_at']?.toString() ?? '').split('.').first.replaceFirst('T', ' '),
                                  style: catalystMonoStyle(context, fontSize: 11, color: c.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
