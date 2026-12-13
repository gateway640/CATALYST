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
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;
  String _scopeFilter = 'all_scopes';
  String _priorityFilter = 'all';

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

  Future<void> _openCreatePanel() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null || collegeId.isEmpty) return;
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    var priority = 'normal';
    var scope = 'all';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Publish Announcement',
      subtitle: 'Broadcast an official circular or campus notice',
      width: 480,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            label: 'Notice Title',
            controller: titleCtrl,
            hint: 'e.g., Mid-Semester Exam Timetable Released',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CleanDropdown<String>(
                  label: 'Target Audience',
                  value: scope,
                  expandTrigger: true,
                  options: const [
                    CleanDropdownOption(value: 'all', label: 'Entire College'),
                    CleanDropdownOption(value: 'students', label: 'Students Only'),
                    CleanDropdownOption(value: 'faculty', label: 'Faculty Only'),
                  ],
                  onChanged: (v) => setD(() => scope = v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CleanDropdown<String>(
                  label: 'Priority Level',
                  value: priority,
                  expandTrigger: true,
                  options: const [
                    CleanDropdownOption(value: 'normal', label: 'Normal'),
                    CleanDropdownOption(value: 'urgent', label: 'Urgent'),
                    CleanDropdownOption(value: 'low', label: 'Low'),
                  ],
                  onChanged: (v) => setD(() => priority = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            label: 'Circular Message',
            controller: bodyCtrl,
            minLines: 4,
            maxLines: 7,
            hint: 'Write clear instructions, dates, or action items...',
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
              onChanged: saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm broadcasting this notice to the selected campus audience.',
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
        final valid = titleCtrl.text.trim().isNotEmpty &&
            bodyCtrl.text.trim().isNotEmpty &&
            confirmed &&
            !saving;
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
              label: 'Confirm & Publish',
              icon: LucideIcons.megaphone,
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(sharedRepositoryProvider)
                            .postAnnouncement(
                              collegeId: collegeId,
                              title: titleCtrl.text.trim(),
                              body: bodyCtrl.text.trim(),
                              targetScope: scope,
                              priority: priority,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        _load();
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Announcement published.',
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
    titleCtrl.dispose();
    bodyCtrl.dispose();
  }

  Future<void> _openDetailPanel(Map<String, dynamic> item) async {
    final priority = item['priority']?.toString() ?? 'normal';
    final scope = item['target_scope']?.toString() ?? 'all';
    final author =
        (item['profiles'] as Map<String, dynamic>?)?['full_name']?.toString() ??
            'Administration';
    final created = item['created_at']?.toString() ?? '';
    final dateStr = created.contains('T') ? created.split('T').first : created;

    await showCleanSidePanel<void>(
      context: context,
      title: item['title']?.toString() ?? 'Announcement',
      subtitle: 'Published by $author',
      width: 460,
      footerBuilder: (panelCtx) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Close',
            variant: CleanButtonVariant.outline,
            onPressed: () => Navigator.of(panelCtx).pop(),
          ),
        ],
      ),
      builder: (panelCtx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              CleanStatusBadge(
                label: priority.toUpperCase(),
                tone: _priorityTone(priority),
              ),
              CleanStatusBadge(
                label: _scopeLabel(scope),
                tone: _scopeTone(scope),
              ),
              if (dateStr.isNotEmpty)
                CleanStatusBadge(
                  label: dateStr,
                  tone: CleanStatusTone.neutral,
                ),
            ],
          ),
          const SizedBox(height: 16),
          const ShadDivider(),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              item['body']?.toString() ?? '',
              style: Theme.of(panelCtx).textTheme.bodyMedium?.copyWith(
                    height: 1.55,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  CleanStatusTone _priorityTone(String p) => switch (p.toLowerCase()) {
        'urgent' => CleanStatusTone.danger,
        'normal' => CleanStatusTone.blue,
        _ => CleanStatusTone.neutral,
      };

  CleanStatusTone _scopeTone(String s) => switch (s.toLowerCase()) {
        'students' => CleanStatusTone.blue,
        'faculty' => CleanStatusTone.success,
        _ => CleanStatusTone.neutral,
      };

  String _scopeLabel(String s) => switch (s.toLowerCase()) {
        'all' => 'Entire College',
        'students' => 'Students',
        'faculty' => 'Faculty',
        _ => s,
      };

  List<Map<String, dynamic>> get _filteredItems {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _items.where((item) {
      final scope = (item['target_scope'] ?? 'all').toString();
      final prio = (item['priority'] ?? 'normal').toString();
      if (_scopeFilter != 'all_scopes' && scope != _scopeFilter) return false;
      if (_priorityFilter != 'all' && prio != _priorityFilter) return false;
      if (q.isEmpty) return true;
      final title = (item['title'] ?? '').toString().toLowerCase();
      final body = (item['body'] ?? '').toString().toLowerCase();
      final author = ((item['profiles'] as Map<String, dynamic>?)?['full_name'] ?? '')
          .toString()
          .toLowerCase();
      return title.contains(q) || body.contains(q) || author.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final role = ref.watch(bootControllerProvider).value?.parsedRole;
    final canPost =
        role == UserRole.collegeAdmin || role == UserRole.faculty;
    final filtered = _filteredItems;

    final showFilters = _items.isNotEmpty ||
        _searchCtrl.text.isNotEmpty ||
        _scopeFilter != 'all_scopes' ||
        _priorityFilter != 'all';

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Announcements & Notices',
            subtitle:
                'Official institutional broadcasts, academic circulars, and priority notices',
            trailing: canPost
                ? CleanButton(
                    label: 'New Notice',
                    icon: LucideIcons.megaphone,
                    size: CleanButtonSize.compact,
                    onPressed: _openCreatePanel,
                  )
                : null,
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
                          if (showFilters) ...[
                            LayoutBuilder(
                              builder: (_, box) {
                                final compact = box.maxWidth < 720;
                                final search = CleanSearchInput(
                                  height: 36,
                                  controller: _searchCtrl,
                                  hint:
                                      'Search circulars by title, message, or author...',
                                  onChanged: (_) => setState(() {}),
                                );
                                final scopeDrop = CleanDropdown<String>(
                                  value: _scopeFilter,
                                  height: 36,
                                  expandTrigger: compact,
                                  options: const [
                                    CleanDropdownOption(
                                        value: 'all_scopes',
                                        label: 'All Audiences'),
                                    CleanDropdownOption(
                                        value: 'all', label: 'Entire College'),
                                    CleanDropdownOption(
                                        value: 'students', label: 'Students'),
                                    CleanDropdownOption(
                                        value: 'faculty', label: 'Faculty'),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _scopeFilter = v),
                                );
                                final priorityDrop = CleanDropdown<String>(
                                  value: _priorityFilter,
                                  height: 36,
                                  expandTrigger: compact,
                                  options: const [
                                    CleanDropdownOption(
                                        value: 'all', label: 'All Priorities'),
                                    CleanDropdownOption(
                                        value: 'urgent', label: 'Urgent'),
                                    CleanDropdownOption(
                                        value: 'normal', label: 'Normal'),
                                    CleanDropdownOption(
                                        value: 'low', label: 'Low'),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _priorityFilter = v),
                                );
                                if (compact) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      search,
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(child: scopeDrop),
                                          const SizedBox(width: 8),
                                          Expanded(child: priorityDrop),
                                        ],
                                      ),
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    SizedBox(width: 280, child: search),
                                    const SizedBox(width: 10),
                                    SizedBox(width: 155, child: scopeDrop),
                                    const SizedBox(width: 10),
                                    SizedBox(width: 150, child: priorityDrop),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          CatalystDataTable<Map<String, dynamic>>(
                      items: filtered,
                      embedded: true,
                      emptyTitle: 'No Announcements Found',
                      emptyMessage: _items.isEmpty
                          ? 'There are no active institutional notices at this time.'
                          : 'No notices match your current search or filter.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Notice',
                          sortValue: (r) => (r['title'] ?? '').toString(),
                          cellBuilder: (_, r) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                r['title']?.toString() ?? '',
                                style: Theme.of(context).textTheme.titleSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                r['body']?.toString() ?? '',
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Audience',
                          sortValue: (r) => (r['target_scope'] ?? '').toString(),
                          cellBuilder: (_, r) {
                            final scope =
                                r['target_scope']?.toString() ?? 'all';
                            return CleanStatusBadge(
                              label: _scopeLabel(scope),
                              tone: _scopeTone(scope),
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Priority',
                          sortValue: (r) => (r['priority'] ?? '').toString(),
                          cellBuilder: (_, r) {
                            final p = r['priority']?.toString() ?? 'normal';
                            return CleanStatusBadge(
                              label: p.toUpperCase(),
                              tone: _priorityTone(p),
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Author',
                          cellBuilder: (_, r) {
                            final author = (r['profiles']
                                    as Map<String, dynamic>?)?['full_name'] ??
                                'Administration';
                            return Text(
                              author.toString(),
                              style: TextStyle(color: c.textSecondary),
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, r) => CleanButton(
                            label: 'View',
                            icon: LucideIcons.eye,
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () => _openDetailPanel(r),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, r) {
                        final p = r['priority']?.toString() ?? 'normal';
                        final scope = r['target_scope']?.toString() ?? 'all';
                        final author = (r['profiles']
                                as Map<String, dynamic>?)?['full_name'] ??
                            'Administration';
                        return InkWell(
                          onTap: () => _openDetailPanel(r),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        r['title']?.toString() ?? '',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    CleanStatusBadge(
                                      label: p.toUpperCase(),
                                      tone: _priorityTone(p),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  r['body']?.toString() ?? '',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    CleanStatusBadge(
                                      label: _scopeLabel(scope),
                                      tone: _scopeTone(scope),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'By $author',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Icon(LucideIcons.chevronRight,
                                        size: 16, color: c.textMuted),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
          ),
        ],
      ),
    );
  }
}
