import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../domain/super_admin_models.dart';
import 'super_admin_controller.dart';

class SuperAdminAuditScreen extends ConsumerStatefulWidget {
  const SuperAdminAuditScreen({super.key});

  @override
  ConsumerState<SuperAdminAuditScreen> createState() =>
      _SuperAdminAuditScreenState();
}

class _SuperAdminAuditScreenState extends ConsumerState<SuperAdminAuditScreen> {
  final _searchCtrl = TextEditingController();
  String _entityFilter = '';
  String _actionFilter = '';
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(
      _auditFilterProvider((entity: _entityFilter, action: _actionFilter)),
    );
  }

  void _inspectLog(AuditLogModel log) {
    final pretty = const JsonEncoder.withIndent('  ').convert({
      'id': log.id,
      'timestamp': log.createdAt.toLocal().toString(),
      'actor_id': log.actorId,
      'actor_role': log.actorRole,
      'school_id': log.schoolId,
      'before': log.beforeJson,
      'after': log.afterJson,
    });
    showCleanSidePanel<void>(
      context: context,
      title: '${log.action} • ${log.entity}',
      subtitle: log.createdAt.toLocal().toString().substring(0, 19),
      width: 500,
      builder: (panelCtx) {
        final c = panelCtx.clean;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CleanStatusBadge(
                  label: log.action,
                  tone: _actionTone(log.action),
                ),
                CleanStatusBadge(
                  label: log.actorRole ?? 'system',
                  tone: CleanStatusTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.canvasBackground,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: c.borderLight),
              ),
              child: SelectableText(
                pretty,
                style: catalystMonoStyle(panelCtx, fontSize: 12),
              ),
            ),
          ],
        );
      },
      footerBuilder: (panelCtx) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Copy JSON',
            variant: CleanButtonVariant.outline,
            size: CleanButtonSize.compact,
            icon: LucideIcons.copy,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: pretty));
              if (mounted) {
                CatalystToast.show(
                  context,
                  'Audit payload copied.',
                  tone: CatalystToastTone.info,
                );
              }
            },
          ),
          const SizedBox(width: 8),
          CleanButton(
            label: 'Done',
            size: CleanButtonSize.compact,
            onPressed: () => Navigator.of(panelCtx).pop(),
          ),
        ],
      ),
    );
  }

  CleanStatusTone _actionTone(String action) {
    final lower = action.toLowerCase();
    if (lower.contains('delete') ||
        lower.contains('suspend') ||
        lower.contains('revoke')) {
      return CleanStatusTone.danger;
    }
    if (lower.contains('insert') ||
        lower.contains('create') ||
        lower.contains('provision')) {
      return CleanStatusTone.success;
    }
    if (lower.contains('update') || lower.contains('maintenance')) {
      return CleanStatusTone.warning;
    }
    if (lower.contains('impersonate')) {
      return CleanStatusTone.blue;
    }
    return CleanStatusTone.neutral;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final logsAsync = ref.watch(
      _auditFilterProvider((entity: _entityFilter, action: _actionFilter)),
    );

    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (ctx, constraints) {
                    final isCompact = constraints.maxWidth < 820;
                    final searchField = CleanSearchInput(
                      height: 36,
                      controller: _searchCtrl,
                      hint: 'Filter by entity, action, actor or ID...',
                      onChanged: (v) =>
                          setState(() => _query = v.trim().toLowerCase()),
                    );
                    final controlsRow = Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CleanDropdown<String>(
                          value: _entityFilter,
                          minMenuWidth: 185,
                          options: const [
                            CleanDropdownOption(
                                value: '', label: 'All entities'),
                            CleanDropdownOption(
                                value: 'schools', label: 'schools'),
                            CleanDropdownOption(
                                value: 'institution', label: 'institution'),
                            CleanDropdownOption(
                                value: 'institution_settings',
                                label: 'institution_settings'),
                            CleanDropdownOption(
                                value: 'cross_school_requests',
                                label: 'cross_school_requests'),
                            CleanDropdownOption(
                                value: 'profiles', label: 'profiles'),
                          ],
                          onChanged: (v) => setState(() => _entityFilter = v),
                        ),
                        CleanDropdown<String>(
                          value: _actionFilter,
                          minMenuWidth: 185,
                          options: const [
                            CleanDropdownOption(
                                value: '', label: 'All actions'),
                            CleanDropdownOption(
                                value: 'INSERT', label: 'INSERT'),
                            CleanDropdownOption(
                                value: 'UPDATE', label: 'UPDATE'),
                            CleanDropdownOption(
                                value: 'PROVISION_USER',
                                label: 'PROVISION_USER'),
                            CleanDropdownOption(
                                value: 'IMPERSONATE_START',
                                label: 'IMPERSONATE_START'),
                          ],
                          onChanged: (v) => setState(() => _actionFilter = v),
                        ),
                        CleanButton(
                          label: 'Refresh',
                          icon: LucideIcons.refreshCw,
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: _refresh,
                        ),
                        CleanButton(
                          label: 'Copy CSV',
                          icon: LucideIcons.download,
                          size: CleanButtonSize.compact,
                          onPressed: logsAsync.hasValue
                              ? () async {
                                  final buffer = StringBuffer(
                                    'created_at,action,entity,entity_id,actor_role,school_id\n',
                                  );
                                  for (final log in logsAsync.value!) {
                                    buffer.writeln(
                                      '"${log.createdAt.toIso8601String()}","${log.action}","${log.entity}","${log.entityId ?? ''}","${log.actorRole ?? ''}","${log.schoolId ?? ''}"',
                                    );
                                  }
                                  await Clipboard.setData(
                                    ClipboardData(text: buffer.toString()),
                                  );
                                  if (context.mounted) {
                                    CatalystToast.show(
                                      context,
                                      'Audit CSV copied to clipboard.',
                                      tone: CatalystToastTone.success,
                                    );
                                  }
                                }
                              : null,
                        ),
                      ],
                    );

                    if (isCompact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          searchField,
                          const SizedBox(height: 10),
                          controlsRow,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        SizedBox(width: 260, child: searchField),
                        const Spacer(),
                        const SizedBox(width: 12),
                        controlsRow,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                logsAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: ShadSkeleton(height: 220),
                  ),
                  error: (e, _) => CatalystErrorState(
                    message: e.toString(),
                    onRetry: _refresh,
                  ),
                  data: (logs) {
                    final filtered = logs.where((a) {
                      if (_query.isEmpty) return true;
                      return a.action.toLowerCase().contains(_query) ||
                          a.entity.toLowerCase().contains(_query) ||
                          (a.actorRole ?? '').toLowerCase().contains(_query) ||
                          (a.entityId ?? '').toLowerCase().contains(_query);
                    }).toList();

                    return CatalystDataTable<AuditLogModel>(
                      items: filtered,
                      embedded: true,
                      pageSize: 10,
                      emptyTitle: 'No audit records match filter',
                      emptyMessage:
                          'Try clearing search or filter dropdowns to inspect all records.',
                      onRowTap: _inspectLog,
                      columns: [
                        CatalystColumn(
                          label: 'Timestamp',
                          sortValue: (a) => a.createdAt,
                          cellBuilder: (_, a) => Text(
                            a.createdAt.toLocal().toString().substring(0, 19),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        CatalystColumn(
                          label: 'Action',
                          sortValue: (a) => a.action,
                          cellBuilder: (_, a) => CleanStatusBadge(
                            label: a.action,
                            tone: _actionTone(a.action),
                          ),
                        ),
                        CatalystColumn(
                          label: 'Entity',
                          sortValue: (a) => a.entity,
                          cellBuilder: (_, a) => Text(
                            a.entity,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        CatalystColumn(
                          label: 'Actor Role',
                          sortValue: (a) => a.actorRole ?? '',
                          cellBuilder: (_, a) => Text(
                            a.actorRole ?? 'system',
                            style: TextStyle(
                              fontSize: 13,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                        CatalystColumn(
                          label: 'Details',
                          numeric: true,
                          cellBuilder: (_, a) => Tooltip(
                            message: 'Inspect JSON payload',
                            child: Material(
                              color: c.surfaceWhite,
                              borderRadius: BorderRadius.circular(6),
                              child: InkWell(
                                onTap: () => _inspectLog(a),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: c.borderLight),
                                  ),
                                  child: Icon(
                                    LucideIcons.eye,
                                    size: 14,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, a) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CleanStatusBadge(
                                label: a.action,
                                tone: _actionTone(a.action),
                              ),
                              Text(
                                a.createdAt
                                    .toLocal()
                                    .toString()
                                    .substring(0, 16),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.textMuted,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${a.entity} • ${a.actorRole ?? 'system'}',
                            style: TextStyle(
                              fontSize: 13,
                              color: c.textPrimary,
                            ),
                          ),
                        ],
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

final _auditFilterProvider = FutureProvider.family<
    List<AuditLogModel>, ({String entity, String action})>((ref, filter) {
  return ref.watch(superAdminRepositoryProvider).fetchAuditLogs(
        entity: filter.entity.isEmpty ? null : filter.entity,
        action: filter.action.isEmpty ? null : filter.action,
      );
});
