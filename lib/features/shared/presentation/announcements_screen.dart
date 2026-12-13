import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/domain/auth_models.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/shared_repository.dart';

class SharedAnnouncementsScreen extends ConsumerStatefulWidget {
  const SharedAnnouncementsScreen({super.key});

  @override
  ConsumerState<SharedAnnouncementsScreen> createState() =>
      _SharedAnnouncementsScreenState();
}

class _SharedAnnouncementsScreenState
    extends ConsumerState<SharedAnnouncementsScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null || collegeId.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref
          .read(sharedRepositoryProvider)
          .fetchAnnouncements(collegeId);
      if (mounted) setState(() => _items = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _openCreateDialog() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null || collegeId.isEmpty) return;
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    var priority = 'normal';
    var scope = 'all';
    var saving = false;

    await showCatalystDialog<void>(
      context: context,
      title: 'Post Announcement',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CatalystTextField(label: 'Title', controller: titleCtrl),
            const SizedBox(height: CatalystSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: scope,
                    decoration: const InputDecoration(labelText: 'Audience'),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('Entire College')),
                      DropdownMenuItem(value: 'students', child: Text('Students')),
                      DropdownMenuItem(value: 'faculty', child: Text('Faculty')),
                    ],
                    onChanged: (v) => setD(() => scope = v ?? 'all'),
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: const [
                      DropdownMenuItem(value: 'normal', child: Text('Normal')),
                      DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
                      DropdownMenuItem(value: 'low', child: Text('Low')),
                    ],
                    onChanged: (v) => setD(() => priority = v ?? 'normal'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: CatalystSpacing.s12),
            CatalystTextField(
              label: 'Message',
              controller: bodyCtrl,
              maxLines: 4,
            ),
            const SizedBox(height: CatalystSpacing.s16),
            CatalystButton(
              label: 'Publish Notice',
              isLoading: saving,
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || bodyCtrl.text.trim().isEmpty) {
                  return;
                }
                setD(() => saving = true);
                try {
                  await ref.read(sharedRepositoryProvider).postAnnouncement(
                        collegeId: collegeId,
                        title: titleCtrl.text,
                        body: bodyCtrl.text,
                        targetScope: scope,
                        priority: priority,
                      );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  _load();
                  if (mounted) {
                    CatalystToast.show(context, 'Announcement published.',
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
    titleCtrl.dispose();
    bodyCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(bootControllerProvider).value?.parsedRole;
    final canPost =
        role == UserRole.collegeAdmin || role == UserRole.faculty;

    return Padding(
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
                  Text('Announcements & Notices',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text('Official institutional broadcasts and circulars.',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CatalystButton(
                    label: 'Refresh',
                    icon: LucideIcons.refreshCw,
                    variant: CatalystButtonVariant.secondary,
                    onPressed: _load,
                  ),
                  if (canPost) ...[
                    const SizedBox(width: CatalystSpacing.s8),
                    CatalystButton(
                      label: 'New Notice',
                      icon: LucideIcons.megaphone,
                      onPressed: _openCreateDialog,
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          Expanded(
            child: _loading
                ? const CatalystSkeletonLoader(height: 220)
                : _error != null
                    ? CatalystErrorState(message: _error!, onRetry: _load)
                    : _items.isEmpty
                    ? const CatalystEmptyState(
                        icon: LucideIcons.bell,
                        title: 'No Announcements',
                        message: 'There are no active notices at this time.',
                      )
                    : ListView.separated(
                        itemCount: _items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: CatalystSpacing.s12),
                        itemBuilder: (_, i) {
                          final item = _items[i];
                          final priority =
                              item['priority']?.toString() ?? 'normal';
                          final author = (item['profiles']
                                  as Map<String, dynamic>?)?['full_name'] ??
                              'Administration';
                          return CatalystCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item['title']?.toString() ?? '',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                    CatalystBadge(
                                      label: priority.toUpperCase(),
                                      tone: priority == 'urgent'
                                          ? CatalystBadgeTone.danger
                                          : CatalystBadgeTone.neutral,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: CatalystSpacing.s8),
                                Text(item['body']?.toString() ?? ''),
                                const SizedBox(height: CatalystSpacing.s8),
                                Text(
                                  'By $author  •  Scope: ${item['target_scope']}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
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
