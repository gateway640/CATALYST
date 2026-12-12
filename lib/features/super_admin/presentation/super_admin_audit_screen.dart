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
  String _entityFilter = '';
  String _actionFilter = '';

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(
      _auditFilterProvider((entity: _entityFilter, action: _actionFilter)),
    );

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          runSpacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 180,
                  child: DropdownButtonFormField<String>(
                    initialValue: _entityFilter,
                    decoration: const InputDecoration(labelText: 'Entity'),
                    items: const [
                      DropdownMenuItem(value: '', child: Text('All entities')),
                      DropdownMenuItem(value: 'colleges', child: Text('colleges')),
                      DropdownMenuItem(
                        value: 'college_settings',
                        child: Text('college_settings'),
                      ),
                      DropdownMenuItem(
                        value: 'platform_settings',
                        child: Text('platform_settings'),
                      ),
                      DropdownMenuItem(value: 'profiles', child: Text('profiles')),
                    ],
                    onChanged: (v) => setState(() => _entityFilter = v ?? ''),
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s12),
                SizedBox(
                  width: 180,
                  child: DropdownButtonFormField<String>(
                    initialValue: _actionFilter,
                    decoration: const InputDecoration(labelText: 'Action'),
                    items: const [
                      DropdownMenuItem(value: '', child: Text('All actions')),
                      DropdownMenuItem(value: 'INSERT', child: Text('INSERT')),
                      DropdownMenuItem(value: 'UPDATE', child: Text('UPDATE')),
                      DropdownMenuItem(
                        value: 'PROVISION_USER',
                        child: Text('PROVISION_USER'),
                      ),
                      DropdownMenuItem(
                        value: 'IMPERSONATE_START',
                        child: Text('IMPERSONATE_START'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _actionFilter = v ?? ''),
                  ),
                ),
              ],
            ),
            CatalystButton(
              label: 'Copy CSV',
              variant: CatalystButtonVariant.secondary,
              icon: LucideIcons.download,
              onPressed: logsAsync.hasValue
                  ? () async {
                      final buffer = StringBuffer(
                        'created_at,action,entity,entity_id,actor_role,college_id\n',
                      );
                      for (final log in logsAsync.value!) {
                        buffer.writeln(
                          '"${log.createdAt.toIso8601String()}","${log.action}","${log.entity}","${log.entityId ?? ''}","${log.actorRole ?? ''}","${log.collegeId ?? ''}"',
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
        ),
        const SizedBox(height: CatalystSpacing.s20),
        logsAsync.when(
          loading: () => const CatalystSkeletonLoader(height: 240),
          error: (e, _) => CatalystErrorState(message: e.toString()),
          data: (logs) => CatalystDataTable<AuditLogModel>(
            items: logs,
            onRowTap: (log) => showCatalystDialog<void>(
              context: context,
              title: '${log.action} • ${log.entity}',
              content: SelectableText(
                const JsonEncoder.withIndent('  ').convert({
                  'actor_id': log.actorId,
                  'actor_role': log.actorRole,
                  'college_id': log.collegeId,
                  'before': log.beforeJson,
                  'after': log.afterJson,
                }),
                style: catalystMonoStyle(context, fontSize: 12),
              ),
              actions: [
                CatalystButton(
                  label: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            columns: [
              CatalystColumn(
                label: 'Timestamp',
                sortValue: (a) => a.createdAt,
                cellBuilder: (ctx, a) => Text(
                  a.createdAt.toLocal().toString().substring(0, 19),
                  style: catalystMonoStyle(ctx, fontSize: 12),
                ),
              ),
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
      ],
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
