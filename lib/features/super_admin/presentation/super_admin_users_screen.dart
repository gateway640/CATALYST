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
  bool _loading = true;
  String? _error;
  String _roleFilter = 'all';
  List<Map<String, dynamic>> _results = const [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    final q = _searchCtrl.text.trim();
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
    var saving = false;
    var confirmed = false;
    final fullName = user['full_name']?.toString() ?? 'Account';
    final email = user['email']?.toString() ?? '-';
    final school = user['schools'] as Map<String, dynamic>?;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Reset Password',
      subtitle: '$fullName • ${school?['name'] ?? 'Institution Office'}',
      builder: (panelCtx, setPanel) {
        final c = panelCtx.clean;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.canvasBackground,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: c.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ACCOUNT IDENTIFIER',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.7,
                      color: c.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            CatalystTextField(
              controller: pwdCtrl,
              label: 'Temporary password',
              hint: 'Min 8 characters',
              minHeight: 44,
              suffixIcon: IconButton(
                tooltip: 'Generate random password',
                icon: const Icon(LucideIcons.refreshCw, size: 15),
                onPressed: () {
                  pwdCtrl.text = _generateTempPassword();
                },
              ),
            ),
          ],
        );
      },
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm resetting password for $fullName and forcing a password change on next sign-in.',
              style: TextStyle(
                fontSize: 12.5,
                color: panelCtx.clean.textPrimary,
              ),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed: saving ? null : () => Navigator.pop(panelCtx),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Reset Password',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        final temp = pwdCtrl.text.trim();
                        if (temp.length < 8) {
                          CatalystToast.show(
                            context,
                            'Password must be at least 8 characters.',
                            tone: CatalystToastTone.warning,
                          );
                          return;
                        }
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(superAdminRepositoryProvider)
                              .resetUserPassword(
                                targetUserId: user['id'] as String,
                                temporaryPassword: temp,
                              );
                          await Clipboard.setData(ClipboardData(text: temp));
                          if (panelCtx.mounted) Navigator.pop(panelCtx);
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Password reset for $fullName. Copied temporary password.',
                              tone: CatalystToastTone.success,
                            );
                          }
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, 'Reset failed: $e',
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    pwdCtrl.dispose();
  }

  String _formatRole(String role) => switch (role) {
        'super_admin' => 'Super Admin',
        'school_admin' => 'School Admin',
        'faculty' => 'Faculty',
        'student' => 'Student',
        _ => role,
      };

  CleanStatusTone _roleTone(String role) => switch (role) {
        'super_admin' => CleanStatusTone.blue,
        'school_admin' => CleanStatusTone.warning,
        'faculty' => CleanStatusTone.success,
        _ => CleanStatusTone.neutral,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final filtered = _results.where((u) {
      if (_roleFilter != 'all' && (u['role']?.toString() ?? '') != _roleFilter) {
        return false;
      }
      final q = _searchCtrl.text.trim().toLowerCase();
      if (q.isEmpty) return true;
      final name = (u['full_name'] ?? '').toString().toLowerCase();
      final email = (u['email'] ?? '').toString().toLowerCase();
      final school = u['schools'] as Map<String, dynamic>?;
      final sCode = (school?['code'] ?? '').toString().toLowerCase();
      return name.contains(q) || email.contains(q) || sCode.contains(q);
    }).toList();

    return RefreshIndicator(
      onRefresh: _loadUsers,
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
                    final isCompact = constraints.maxWidth < 720;
                    final searchField = CleanSearchInput(
                      height: 36,
                      controller: _searchCtrl,
                      hint: 'Search users by name, email or school code...',
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _loadUsers(),
                    );
                    final controlsRow = Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CleanDropdown<String>(
                          value: _roleFilter,
                          minMenuWidth: 165,
                          options: const [
                            CleanDropdownOption(
                                value: 'all', label: 'All roles'),
                            CleanDropdownOption(
                                value: 'student', label: 'Students'),
                            CleanDropdownOption(
                                value: 'faculty', label: 'Faculty'),
                            CleanDropdownOption(
                                value: 'school_admin', label: 'School Admins'),
                            CleanDropdownOption(
                                value: 'super_admin', label: 'Super Admins'),
                          ],
                          onChanged: (v) => setState(() => _roleFilter = v),
                        ),
                        CleanButton(
                          label: 'Refresh',
                          icon: LucideIcons.refreshCw,
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: _loadUsers,
                        ),
                        CleanButton(
                          label: 'Search',
                          icon: LucideIcons.search,
                          size: CleanButtonSize.compact,
                          isLoading: _loading,
                          onPressed: _loadUsers,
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
                        SizedBox(width: 300, child: searchField),
                        const Spacer(),
                        const SizedBox(width: 12),
                        controlsRow,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                if (_loading && _results.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: ShadSkeleton(height: 220),
                  )
                else if (_error != null)
                  CatalystErrorState(message: _error!, onRetry: _loadUsers)
                else
                  CatalystDataTable<Map<String, dynamic>>(
                    items: filtered,
                    embedded: true,
                    pageSize: 10,
                    emptyTitle: 'No matching accounts',
                    emptyMessage:
                        'Try a different name, email, role filter, or click Search.',
                    columns: [
                      CatalystColumn(
                        label: 'User',
                        sortValue: (u) =>
                            (u['full_name'] ?? '').toString().toLowerCase(),
                        cellBuilder: (_, u) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              u['full_name']?.toString() ?? 'Unknown',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              u['email']?.toString() ?? '-',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CatalystColumn(
                        label: 'Role',
                        sortValue: (u) => (u['role'] ?? '').toString(),
                        cellBuilder: (_, u) {
                          final role = (u['role'] ?? '').toString();
                          return CleanStatusBadge(
                            label: _formatRole(role),
                            tone: _roleTone(role),
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'School',
                        sortValue: (u) {
                          final sch = u['schools'] as Map<String, dynamic>?;
                          return (sch?['name'] ?? 'Institution Office')
                              .toString();
                        },
                        cellBuilder: (_, u) {
                          final sch = u['schools'] as Map<String, dynamic>?;
                          final sName =
                              sch?['name']?.toString() ?? 'Institution Office';
                          final sCode =
                              (sch?['code']?.toString() ?? 'SA').toUpperCase();
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  sName,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: c.surfaceMuted,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  sCode,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Status',
                        cellBuilder: (_, u) {
                          final st = u['status']?.toString() ?? 'active';
                          return CleanStatusBadge(
                            label: st,
                            tone: st == 'suspended'
                                ? CleanStatusTone.danger
                                : (st == 'invited'
                                    ? CleanStatusTone.warning
                                    : CleanStatusTone.success),
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Actions',
                        numeric: true,
                        cellBuilder: (_, u) => CleanButton(
                          label: 'Reset Password',
                          icon: LucideIcons.keyRound,
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () => _resetPassword(u),
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, u) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                u['full_name']?.toString() ?? 'Account',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                            CleanStatusBadge(
                              label: _formatRole((u['role'] ?? '').toString()),
                              tone: _roleTone((u['role'] ?? '').toString()),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          u['email']?.toString() ?? '-',
                          style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        CleanButton(
                          label: 'Reset Password',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () => _resetPassword(u),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
