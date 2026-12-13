import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../presentation/super_admin_controller.dart';

class SuperAdminUsersScreen extends ConsumerStatefulWidget {
  const SuperAdminUsersScreen({super.key});

  @override
  ConsumerState<SuperAdminUsersScreen> createState() =>
      _SuperAdminUsersScreenState();
}

class _SuperAdminUsersScreenState extends ConsumerState<SuperAdminUsersScreen> {
  final _searchCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _results = const [];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) {
      setState(() {
        _results = const [];
        _error = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await ref
          .read(superAdminRepositoryProvider)
          .searchUsersAcrossPlatform(q);
      if (mounted) {
        setState(() => _results = rows);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _generateTempPassword() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789';
    final rand = Random.secure();
    return List.generate(12, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  Future<void> _resetPassword(Map<String, dynamic> user) async {
    final pwdCtrl = TextEditingController(text: _generateTempPassword());
    final confirmed = await showCatalystDialog<bool>(
      context: context,
      title: 'Reset password: ${user['full_name']}',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Email / Login ID: ${user['email'] ?? '-'}'),
          const SizedBox(height: CatalystSpacing.s16),
          CatalystTextField(
            controller: pwdCtrl,
            label: 'Temporary password',
            hint: 'Min 8 characters',
          ),
          const SizedBox(height: CatalystSpacing.s8),
          Text(
            'The user will be forced to change this password on their next login.',
            style: Theme.of(context).textTheme.bodySmall,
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
          label: 'Reset password',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (confirmed != true) return;
    final temp = pwdCtrl.text.trim();
    if (temp.length < 8) {
      if (mounted) {
        CatalystToast.show(context, 'Password must be at least 8 characters.',
            tone: CatalystToastTone.warning);
      }
      return;
    }
    try {
      await ref.read(superAdminRepositoryProvider).resetUserPassword(
            targetUserId: user['id'] as String,
            temporaryPassword: temp,
          );
      await Clipboard.setData(ClipboardData(text: temp));
      if (mounted) {
        CatalystToast.show(
          context,
          'Password reset for ${user['full_name']}. Copied temporary password.',
          tone: CatalystToastTone.success,
        );
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Reset failed: $e',
            tone: CatalystToastTone.danger);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Text(
          'Platform User Lookup',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: CatalystSpacing.s4),
        Text(
          'Search across all colleges by name or login identifier',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: CatalystSpacing.s16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: CatalystTextField(
                controller: _searchCtrl,
                label: 'Name, email, or PIN@college.catalyst.app',
                prefixIcon: LucideIcons.search,
                onFieldSubmitted: (_) => _search(),
              ),
            ),
            const SizedBox(width: CatalystSpacing.s12),
            CatalystButton(
              label: 'Search',
              isLoading: _loading,
              onPressed: _search,
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s24),
        if (_error != null)
          CatalystErrorState(message: _error!, onRetry: _search)
        else if (_results.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.users,
            title: 'Search platform accounts',
            message:
                'Enter a name, email, or synthetic PIN email to locate accounts across tenants.',
          )
        else
          ..._results.map((user) {
            final college = user['colleges'] as Map<String, dynamic>?;
            final status = (user['status'] ?? 'active').toString();
            final role = (user['role'] ?? '').toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
              child: CatalystCard(
                child: Wrap(
                  spacing: CatalystSpacing.s12,
                  runSpacing: CatalystSpacing.s8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user['full_name']?.toString() ?? 'Unknown',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: CatalystSpacing.s2),
                        Text(
                          '${user['email'] ?? '-'}  |  ${college?['name'] ?? 'Platform'} (${college?['code'] ?? 'SA'})',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: c.textMuted),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CatalystBadge(label: role),
                        CatalystBadge(
                          label: status,
                          tone: status == 'active'
                              ? CatalystBadgeTone.success
                              : CatalystBadgeTone.warning,
                        ),
                        CatalystButton(
                          label: 'Reset Password',
                          variant: CatalystButtonVariant.secondary,
                          size: CatalystButtonSize.compact,
                          onPressed: () => _resetPassword(user),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
