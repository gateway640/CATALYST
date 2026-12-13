import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../domain/super_admin_models.dart';
import 'super_admin_controller.dart';

class SuperAdminCollegesScreen extends ConsumerStatefulWidget {
  const SuperAdminCollegesScreen({super.key});

  @override
  ConsumerState<SuperAdminCollegesScreen> createState() =>
      _SuperAdminCollegesScreenState();
}

class _SuperAdminCollegesScreenState
    extends ConsumerState<SuperAdminCollegesScreen> {
  final _searchCtrl = TextEditingController();
  bool _showDeleted = false;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(collegesListProvider(_showDeleted));
    ref.invalidate(platformMetricsProvider);
  }

  Future<void> _openCreateCollegeDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final adminNameCtrl = TextEditingController();
    final adminEmailCtrl = TextEditingController();
    final adminPassCtrl = TextEditingController();
    var saving = false;

    await showCatalystDialog<void>(
      context: context,
      title: 'Create college & primary admin',
      content: StatefulBuilder(
        builder: (ctx, setStateDialog) => Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CatalystTextField(
                label: 'College name',
                controller: nameCtrl,
                hint: 'Apex Engineering College',
                validator: (v) =>
                    (v == null || v.trim().length < 2) ? 'Required' : null,
              ),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(
                label: 'College code (lowercase alphanumeric)',
                controller: codeCtrl,
                hint: 'aec',
                validator: (v) =>
                    !RegExp(r'^[a-z0-9]{2,16}$').hasMatch((v ?? '').trim())
                        ? 'Use 2–16 lowercase letters or digits'
                        : null,
              ),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(
                label: 'Contact email (optional)',
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: CatalystSpacing.s16),
              const Divider(),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(
                label: 'Primary admin full name',
                controller: adminNameCtrl,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(
                label: 'Primary admin email',
                controller: adminEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Valid email required'
                    : null,
              ),
              const SizedBox(height: CatalystSpacing.s12),
              CatalystTextField(
                label: 'Temporary password (min 8 chars)',
                controller: adminPassCtrl,
                obscureText: true,
                validator: (v) =>
                    (v == null || v.length < 8) ? 'Min 8 characters' : null,
              ),
              const SizedBox(height: CatalystSpacing.s20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CatalystButton(
                    label: 'Cancel',
                    variant: CatalystButtonVariant.ghost,
                    onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  CatalystButton(
                    label: 'Create college',
                    isLoading: saving,
                    onPressed: () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      setStateDialog(() => saving = true);
                      try {
                        await ref
                            .read(superAdminRepositoryProvider)
                            .createCollegeWithAdmin(
                              name: nameCtrl.text,
                              code: codeCtrl.text,
                              contactEmail: emailCtrl.text,
                              adminName: adminNameCtrl.text,
                              adminEmail: adminEmailCtrl.text,
                              adminTempPassword: adminPassCtrl.text,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        _refresh();
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'College and admin created.',
                            tone: CatalystToastTone.success,
                          );
                        }
                      } catch (e) {
                        setStateDialog(() => saving = false);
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
              ),
            ],
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    codeCtrl.dispose();
    emailCtrl.dispose();
    adminNameCtrl.dispose();
    adminEmailCtrl.dispose();
    adminPassCtrl.dispose();
  }

  Future<void> _openFlagsAndQuotasDialog(CollegeModel college) async {
    final current = college.settings ?? CollegeSettingsModel(collegeId: college.id);
    var status = current.status;
    var plan = current.plan;
    var omr = current.omrEnabled;
    var ai = current.aiEnabled;
    var quizzes = current.quizzesEnabled;
    var fees = current.feesEnabled;
    var certs = current.certificatesEnabled;
    final maxStudentsCtrl = TextEditingController(text: '${current.maxStudents}');
    final maxFacultyCtrl = TextEditingController(text: '${current.maxFaculty}');
    final storageCtrl = TextEditingController(text: '${current.storageQuotaMb}');
    var saving = false;

    await showCatalystDialog<void>(
      context: context,
      title: 'Limits & flags: ${college.name}',
      content: StatefulBuilder(
        builder: (ctx, setDialog) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(labelText: 'Tenant status'),
              items: const [
                DropdownMenuItem(value: 'active', child: Text('Active')),
                DropdownMenuItem(value: 'suspended', child: Text('Suspended')),
                DropdownMenuItem(value: 'expired', child: Text('Expired')),
              ],
              onChanged: (v) => setDialog(() => status = v ?? status),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            DropdownButtonFormField<String>(
              initialValue: plan,
              decoration: const InputDecoration(labelText: 'Subscription plan'),
              items: const [
                DropdownMenuItem(value: 'trial', child: Text('Trial')),
                DropdownMenuItem(value: 'starter', child: Text('Starter')),
                DropdownMenuItem(value: 'growth', child: Text('Growth')),
                DropdownMenuItem(value: 'enterprise', child: Text('Enterprise')),
              ],
              onChanged: (v) => setDialog(() => plan = v ?? plan),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('OMR scanning module'),
              value: omr,
              onChanged: (v) => setDialog(() => omr = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('AI exam preparation'),
              value: ai,
              onChanged: (v) => setDialog(() => ai = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Quizzes module'),
              value: quizzes,
              onChanged: (v) => setDialog(() => quizzes = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Fees module'),
              value: fees,
              onChanged: (v) => setDialog(() => fees = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Certificates module'),
              value: certs,
              onChanged: (v) => setDialog(() => certs = v),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: CatalystTextField(
                    label: 'Max students',
                    controller: maxStudentsCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s12),
                Expanded(
                  child: CatalystTextField(
                    label: 'Max faculty',
                    controller: maxFacultyCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: CatalystSpacing.s12),
            CatalystTextField(
              label: 'Storage quota (MB)',
              controller: storageCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: CatalystSpacing.s20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CatalystButton(
                  label: 'Cancel',
                  variant: CatalystButtonVariant.ghost,
                  onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                ),
                const SizedBox(width: CatalystSpacing.s8),
                CatalystButton(
                  label: 'Save changes',
                  isLoading: saving,
                  onPressed: () async {
                    setDialog(() => saving = true);
                    try {
                      await ref
                          .read(superAdminRepositoryProvider)
                          .updateCollegeSettings(
                            current.copyWith(
                              status: status,
                              plan: plan,
                              omrEnabled: omr,
                              aiEnabled: ai,
                              quizzesEnabled: quizzes,
                              feesEnabled: fees,
                              certificatesEnabled: certs,
                              maxStudents:
                                  int.tryParse(maxStudentsCtrl.text) ?? 500,
                              maxFaculty:
                                  int.tryParse(maxFacultyCtrl.text) ?? 50,
                              storageQuotaMb:
                                  int.tryParse(storageCtrl.text) ?? 2048,
                            ),
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      _refresh();
                    } catch (e) {
                      setDialog(() => saving = false);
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
            ),
          ],
        ),
      ),
    );
    maxStudentsCtrl.dispose();
    maxFacultyCtrl.dispose();
    storageCtrl.dispose();
  }

  Future<void> _impersonateCollege(CollegeModel college) async {
    try {
      await ref.read(impersonationProvider.notifier).start(college.id);
      if (mounted) context.go('/college-admin');
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, e.toString(), tone: CatalystToastTone.danger);
      }
    }
  }

  Future<void> _openEditCollegeDialog(CollegeModel col) async {
    final nameCtrl = TextEditingController(text: col.name);
    final emailCtrl = TextEditingController(text: col.contactEmail ?? '');
    final phoneCtrl = TextEditingController(text: col.contactPhone ?? '');
    final addressCtrl = TextEditingController(text: col.address ?? '');
    final pinLenCtrl = TextEditingController(text: '${col.pinLength}');
    final threshCtrl = TextEditingController(text: '${col.attendanceThresholdPct}');
    var subDaysCtrl = TextEditingController(text: '365');
    var saving = false;

    await showCatalystDialog<void>(
      context: context,
      title: 'Edit College — ${col.code}',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(label: 'College Name', controller: nameCtrl),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(label: 'Address', controller: addressCtrl),
            const SizedBox(height: CatalystSpacing.s8),
            Row(
              children: [
                Expanded(
                  child: CatalystTextField(
                      label: 'Contact Email', controller: emailCtrl),
                ),
                const SizedBox(width: CatalystSpacing.s8),
                Expanded(
                  child: CatalystTextField(
                      label: 'Contact Phone', controller: phoneCtrl),
                ),
              ],
            ),
            const SizedBox(height: CatalystSpacing.s8),
            Row(
              children: [
                Expanded(
                  child: CatalystTextField(
                    label: 'PIN Length',
                    controller: pinLenCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: CatalystSpacing.s8),
                Expanded(
                  child: CatalystTextField(
                    label: 'Min Attendance %',
                    controller: threshCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
              label: 'Extend Subscription (days from today)',
              controller: subDaysCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: CatalystSpacing.s16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CatalystButton(
                  label: 'Cancel',
                  variant: CatalystButtonVariant.ghost,
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
                const SizedBox(width: CatalystSpacing.s8),
                CatalystButton(
                  label: 'Save College',
                  isLoading: saving,
                  onPressed: () async {
                    setD(() => saving = true);
                    try {
                      final repo = ref.read(superAdminRepositoryProvider);
                      await repo.updateCollege(
                        collegeId: col.id,
                        name: nameCtrl.text,
                        address: addressCtrl.text,
                        contactEmail: emailCtrl.text,
                        contactPhone: phoneCtrl.text,
                        pinLength: int.tryParse(pinLenCtrl.text) ?? col.pinLength,
                        attendanceThresholdPct:
                            double.tryParse(threshCtrl.text) ??
                                col.attendanceThresholdPct,
                      );
                      final extDays = int.tryParse(subDaysCtrl.text);
                      if (extDays != null && extDays > 0) {
                        await repo.updateCollegePlanDates(
                          collegeId: col.id,
                          subscriptionEndsAt:
                              DateTime.now().add(Duration(days: extDays)),
                        );
                      }
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      _refresh();
                      if (mounted) {
                        CatalystToast.show(context, 'College profile updated.',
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
          ],
        ),
      ),
    );
  }

  Future<void> _openManageAdminsDialog(CollegeModel college) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    var saving = false;
    await showCatalystDialog<void>(
      context: context,
      title: 'Admins • ${college.name}',
      content: StatefulBuilder(
        builder: (ctx, setD) => FutureBuilder<List<Map<String, dynamic>>>(
          future: ref.read(superAdminRepositoryProvider).fetchCollegeAdmins(college.id),
          builder: (_, snap) {
            final admins = snap.data ?? [];
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (snap.connectionState == ConnectionState.waiting)
                  const CatalystSkeletonLoader(height: 60)
                else if (admins.isEmpty)
                  const Text('No college admins assigned yet.')
                else
                  for (final a in admins)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(a['full_name']?.toString() ?? ''),
                      subtitle: Text(a['email']?.toString() ?? ''),
                      trailing: CatalystButton(
                        label: 'Reset Pass',
                        size: CatalystButtonSize.compact,
                        variant: CatalystButtonVariant.secondary,
                        onPressed: () async {
                          final temp = 'CatReset!${DateTime.now().millisecond + 100}';
                          await ref.read(superAdminRepositoryProvider).resetUserPassword(
                                targetUserId: a['id'].toString(),
                                temporaryPassword: temp,
                              );
                          if (mounted) {
                            CatalystToast.show(
                              context,
                              'Temporary password set to: $temp',
                              tone: CatalystToastTone.success,
                            );
                          }
                        },
                      ),
                    ),
                const Divider(height: 24),
                Text('Assign Additional / Replacement Admin',
                    style: Theme.of(ctx).textTheme.titleSmall),
                const SizedBox(height: CatalystSpacing.s8),
                CatalystTextField(label: 'Full Name', controller: nameCtrl),
                const SizedBox(height: CatalystSpacing.s8),
                CatalystTextField(label: 'Email', controller: emailCtrl),
                const SizedBox(height: CatalystSpacing.s8),
                CatalystTextField(
                  label: 'Temporary Password (8+ chars)',
                  controller: passCtrl,
                  obscureText: true,
                ),
                const SizedBox(height: CatalystSpacing.s16),
                CatalystButton(
                  label: 'Provision Admin',
                  isLoading: saving,
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty ||
                        !emailCtrl.text.contains('@') ||
                        passCtrl.text.length < 8) {
                      return;
                    }
                    setD(() => saving = true);
                    try {
                      await ref.read(superAdminRepositoryProvider).provisionCollegeAdmin(
                            collegeId: college.id,
                            fullName: nameCtrl.text,
                            email: emailCtrl.text,
                            temporaryPassword: passCtrl.text,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Admin provisioned.',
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
            );
          },
        ),
      ),
    );
    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collegesAsync = ref.watch(collegesListProvider(_showDeleted));

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          runSpacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 300,
              child: CatalystSearchInput(
                controller: _searchCtrl,
                hint: 'Search colleges by name or code',
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilterChip(
                  label: const Text('Include deleted'),
                  selected: _showDeleted,
                  onSelected: (v) => setState(() => _showDeleted = v),
                ),
                const SizedBox(width: CatalystSpacing.s12),
                CatalystButton(
                  label: 'New college',
                  icon: LucideIcons.plus,
                  onPressed: _openCreateCollegeDialog,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s20),
        collegesAsync.when(
          loading: () => const CatalystSkeletonLoader(height: 240),
          error: (e, _) => CatalystErrorState(
            message: e.toString(),
            onRetry: _refresh,
          ),
          data: (list) {
            final filtered = list.where((c) {
              if (_query.isEmpty) return true;
              return c.name.toLowerCase().contains(_query) ||
                  c.code.toLowerCase().contains(_query);
            }).toList();

            return CatalystDataTable<CollegeModel>(
              items: filtered,
              emptyTitle: 'No colleges yet',
              emptyMessage: 'Create the first institution tenant to begin.',
              columns: [
                CatalystColumn(
                  label: 'College',
                  sortValue: (c) => c.name,
                  cellBuilder: (_, col) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        col.name,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        col.code,
                        style: catalystMonoStyle(context, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                CatalystColumn(
                  label: 'Plan',
                  sortValue: (c) => c.settings?.plan ?? 'trial',
                  cellBuilder: (_, col) =>
                      CatalystBadge(label: col.settings?.plan ?? 'trial'),
                ),
                CatalystColumn(
                  label: 'Status',
                  sortValue: (c) => c.settings?.status ?? 'active',
                  cellBuilder: (_, col) {
                    if (col.deletedAt != null) {
                      return const CatalystBadge(
                        label: 'deleted',
                        tone: CatalystBadgeTone.danger,
                      );
                    }
                    final st = col.settings?.status ?? 'active';
                    return CatalystBadge(
                      label: st,
                      tone: st == 'active'
                          ? CatalystBadgeTone.success
                          : CatalystBadgeTone.warning,
                    );
                  },
                ),
                CatalystColumn(
                  label: 'Flags',
                  cellBuilder: (_, col) {
                    final s = col.settings;
                    final flags = [
                      if (s?.omrEnabled == true) 'OMR',
                      if (s?.aiEnabled == true) 'AI',
                      if (s?.quizzesEnabled == true) 'Quiz',
                    ];
                    return Text(flags.isEmpty ? 'Core only' : flags.join(', '));
                  },
                ),
                CatalystColumn(
                  label: 'Actions',
                  cellBuilder: (_, col) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit profile & expiry',
                        icon: const Icon(LucideIcons.pencil, size: 16),
                        onPressed: () => _openEditCollegeDialog(col),
                      ),
                      IconButton(
                        tooltip: 'Flags & limits',
                        icon: const Icon(LucideIcons.slidersHorizontal, size: 16),
                        onPressed: () => _openFlagsAndQuotasDialog(col),
                      ),
                      IconButton(
                        tooltip: 'Assign / reset admin',
                        icon: const Icon(LucideIcons.userCog, size: 16),
                        onPressed: () => _openManageAdminsDialog(col),
                      ),
                      IconButton(
                        tooltip: 'View as College Admin (Read-only)',
                        icon: const Icon(LucideIcons.eye, size: 16),
                        onPressed: () => _impersonateCollege(col),
                      ),
                      if (col.deletedAt == null)
                        IconButton(
                          tooltip: 'Soft delete',
                          icon: Icon(
                            LucideIcons.trash2,
                            size: 16,
                            color: context.colors.danger,
                          ),
                          onPressed: () async {
                            await ref
                                .read(superAdminRepositoryProvider)
                                .softDeleteCollege(col.id);
                            _refresh();
                          },
                        )
                      else
                        IconButton(
                          tooltip: 'Restore',
                          icon: Icon(
                            LucideIcons.rotateCcw,
                            size: 16,
                            color: context.colors.success,
                          ),
                          onPressed: () async {
                            await ref
                                .read(superAdminRepositoryProvider)
                                .restoreCollege(col.id);
                            _refresh();
                          },
                        ),
                    ],
                  ),
                ),
              ],
              mobileCardBuilder: (ctx, col) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          col.name,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      CatalystBadge(label: col.settings?.status ?? 'active'),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Code: ${col.code} • Plan: ${col.settings?.plan ?? 'trial'}',
                    style: catalystMonoStyle(ctx, fontSize: 12),
                  ),
                  const SizedBox(height: CatalystSpacing.s12),
                  Row(
                    children: [
                      CatalystButton(
                        label: 'Limits',
                        size: CatalystButtonSize.compact,
                        variant: CatalystButtonVariant.secondary,
                        onPressed: () => _openFlagsAndQuotasDialog(col),
                      ),
                      const SizedBox(width: CatalystSpacing.s8),
                      CatalystButton(
                        label: 'Inspect',
                        size: CatalystButtonSize.compact,
                        variant: CatalystButtonVariant.ghost,
                        onPressed: () => _impersonateCollege(col),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
