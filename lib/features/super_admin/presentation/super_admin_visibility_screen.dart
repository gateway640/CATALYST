import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/super_admin_models.dart';
import '../domain/visibility_catalog.dart';
import 'super_admin_controller.dart';

class SuperAdminVisibilityScreen extends ConsumerStatefulWidget {
  const SuperAdminVisibilityScreen({super.key});

  @override
  ConsumerState<SuperAdminVisibilityScreen> createState() =>
      _SuperAdminVisibilityScreenState();
}

class _SuperAdminVisibilityScreenState
    extends ConsumerState<SuperAdminVisibilityScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  int _tabIndex = 0;
  String _selectedRole = 'student';
  String _switchRoleFilter = 'All';
  bool _saving = false;

  Map<String, bool>? _draftGlobalModules;
  Map<String, List<String>>? _draftRoleHidden;
  Map<String, bool>? _draftFeatureSwitches;
  bool _dirty = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _syncFromSettings(InstitutionSettingsModel settings) {
    if (_dirty && _draftGlobalModules != null) return;
    final raw =
        settings.visibilityControlsJson ?? buildDefaultVisibilityControls();
    final defaults = buildDefaultVisibilityControls();
    final defMods = Map<String, dynamic>.from(defaults['modules'] as Map);
    final rawMods = raw['modules'] is Map
        ? Map<String, dynamic>.from(raw['modules'] as Map)
        : <String, dynamic>{};

    _draftGlobalModules = {
      for (final e in defMods.entries)
        e.key: rawMods[e.key] is bool ? rawMods[e.key] as bool : true,
    };

    final rawRoles = raw['role_hidden'] is Map
        ? Map<String, dynamic>.from(raw['role_hidden'] as Map)
        : <String, dynamic>{};
    _draftRoleHidden = {
      for (final r in ['student', 'faculty', 'school_admin'])
        r: (rawRoles[r] is List
                ? (rawRoles[r] as List).map((e) => e.toString()).toList()
                : <String>[])
            .toSet()
            .toList(),
    };

    final defSwitches =
        Map<String, dynamic>.from(defaults['feature_switches'] as Map);
    final rawSwitches = raw['feature_switches'] is Map
        ? Map<String, dynamic>.from(raw['feature_switches'] as Map)
        : <String, dynamic>{};
    _draftFeatureSwitches = {
      for (final e in defSwitches.entries)
        e.key: rawSwitches[e.key] is bool
            ? rawSwitches[e.key] as bool
            : (e.value == true),
    };
  }

  Map<String, dynamic> _buildPayload() => {
        'modules': _draftGlobalModules ?? <String, dynamic>{},
        'role_hidden': _draftRoleHidden ?? <String, dynamic>{},
        'feature_switches': _draftFeatureSwitches ?? <String, dynamic>{},
      };

  Future<void> _confirmSaveGlobal() async {
    final c = context.clean;
    final hiddenMods = (_draftGlobalModules ?? {})
        .entries
        .where((e) => !e.value)
        .map((e) => e.key)
        .toList();
    final roleHiddenCounts = {
      for (final r in ['student', 'faculty', 'school_admin'])
        r: (_draftRoleHidden?[r] ?? []).length,
    };

    var ack = false;
    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Publish Visibility Rules',
      subtitle:
          'Changes apply live across mobile, tablet, desktop and web via Realtime.',
      width: 440,
      builder: (panelCtx, setPanel) {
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
                    'Impact Summary',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hiddenMods.isEmpty
                        ? '• All global college modules are currently Visible.'
                        : '• Globally hidden (${hiddenMods.length}): ${hiddenMods.join(', ')}',
                    style: TextStyle(fontSize: 13, color: c.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Role-specific hidden modules — Student: ${roleHiddenCounts['student']}, Faculty: ${roleHiddenCounts['faculty']}, School Admin: ${roleHiddenCounts['school_admin']}',
                    style: TextStyle(fontSize: 13, color: c.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: ack,
              onChanged: (v) => setPanel(() => ack = v ?? false),
              title: const Text(
                'Confirm updating live navigation & module visibility for the institution',
                style: TextStyle(fontSize: 13.5),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.end,
              children: [
                CleanButton(
                  label: 'Cancel',
                  variant: CleanButtonVariant.outline,
                  onPressed: () => Navigator.of(panelCtx).pop(),
                ),
                CleanButton(
                  label: 'Apply Live Now',
                  variant: CleanButtonVariant.success,
                  icon: LucideIcons.check,
                  isLoading: _saving,
                  onPressed: !ack
                      ? null
                      : () async {
                          Navigator.of(panelCtx).pop();
                          await _saveGlobalVisibility();
                        },
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveGlobalVisibility() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(superAdminRepositoryProvider)
          .updateVisibilityControls(_buildPayload());
      _dirty = false;
      ref.invalidate(institutionSettingsProvider);
      await ref.read(bootControllerProvider.notifier).refresh();
      if (mounted) {
        CatalystToast.show(
          context,
          'Visibility controls updated across the college.',
          tone: CatalystToastTone.success,
        );
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(
          context,
          'Failed to save visibility: $e',
          tone: CatalystToastTone.danger,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _applyPreset(String preset) {
    setState(() {
      _dirty = true;
      if (preset == 'all_visible') {
        for (final m in catalystVisibilityModules) {
          _draftGlobalModules?[m.key] = true;
        }
        _draftRoleHidden = {
          'student': <String>[],
          'faculty': <String>[],
          'school_admin': <String>[],
        };
      } else if (preset == 'academics_focus') {
        const keep = {
          'academics',
          'attendance',
          'exams',
          'omr',
          'quizzes',
          'assignments',
          'ai_prep',
          'certificates',
          'notices',
        };
        for (final m in catalystVisibilityModules) {
          _draftGlobalModules?[m.key] = keep.contains(m.key);
        }
      }
    });
  }

  Future<void> _openSchoolOverrideEditor(SchoolModel school) async {
    final overrides = school.visibilityControlsJson != null
        ? Map<String, dynamic>.from(school.visibilityControlsJson!)
        : <String, dynamic>{};
    final overrideMods = overrides['modules'] is Map
        ? Map<String, dynamic>.from(overrides['modules'] as Map)
        : <String, dynamic>{};

    var omr = school.omrEnabled;
    var ai = school.aiEnabled;
    var quizzes = school.quizzesEnabled;
    var fees = school.feesEnabled;
    var certs = school.certificatesEnabled;
    var admissions = school.admissionsEnabled;
    var hostel = school.hostelEnabled;
    var transport = school.transportEnabled;
    var library = school.libraryEnabled;
    var placements = school.placementsEnabled;
    final hiddenKeys = <String>{
      for (final e in overrideMods.entries)
        if (e.value == false) e.key,
    };
    var ack = false;
    var busy = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Visibility Overrides • ${school.code.toUpperCase()}',
      subtitle: school.name,
      width: 480,
      builder: (panelCtx, setPanel) {
        final c = panelCtx.clean;
        Widget flagTile(String label, bool val, ValueChanged<bool> onChanged) {
          return ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(label, style: const TextStyle(fontSize: 13.5)),
            trailing: CleanSwitch(
              value: val,
              onChanged: (v) => setPanel(() => onChanged(v)),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Core School Module Entitlements',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            flagTile('OMR Evaluation', omr, (v) => omr = v),
            flagTile('AI Exam Prep', ai, (v) => ai = v),
            flagTile('Quizzes & Bank', quizzes, (v) => quizzes = v),
            flagTile('Fees & Receipts', fees, (v) => fees = v),
            flagTile('Certificates & QR', certs, (v) => certs = v),
            flagTile('Online Admissions', admissions, (v) => admissions = v),
            flagTile('Hostel & Mess', hostel, (v) => hostel = v),
            flagTile('Bus & Fleet', transport, (v) => transport = v),
            flagTile('Library Catalog', library, (v) => library = v),
            flagTile('Placements & Aid', placements, (v) => placements = v),
            Divider(color: c.borderLight, height: 24),
            Text(
              'Additional Hide Overrides (${school.code.toUpperCase()})',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Hide specific modules only inside this school even if globally active.',
              style: TextStyle(fontSize: 12.5, color: c.textMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in catalystVisibilityModules
                    .where((m) => m.schoolColumnKey == null))
                  FilterChip(
                    selected: hiddenKeys.contains(m.key),
                    label: Text(
                      hiddenKeys.contains(m.key)
                          ? 'Hidden: ${m.title.split(' ').first}'
                          : 'Show: ${m.title.split(' ').first}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    onSelected: (hide) => setPanel(() {
                      if (hide) {
                        hiddenKeys.add(m.key);
                      } else {
                        hiddenKeys.remove(m.key);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: ack,
              onChanged: (v) => setPanel(() => ack = v ?? false),
              title: Text(
                'Confirm applying visibility changes to ${school.name}',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.end,
              children: [
                CleanButton(
                  label: 'Cancel',
                  variant: CleanButtonVariant.outline,
                  onPressed: busy ? null : () => Navigator.of(panelCtx).pop(),
                ),
                CleanButton(
                  label: 'Save School Visibility',
                  variant: CleanButtonVariant.success,
                  icon: LucideIcons.check,
                  isLoading: busy,
                  onPressed: (!ack || busy)
                      ? null
                      : () async {
                          setPanel(() => busy = true);
                          try {
                            final repo = ref.read(superAdminRepositoryProvider);
                            await repo.updateSchoolGovernance(
                              school.copyWith(
                                omrEnabled: omr,
                                aiEnabled: ai,
                                quizzesEnabled: quizzes,
                                feesEnabled: fees,
                                certificatesEnabled: certs,
                                admissionsEnabled: admissions,
                                hostelEnabled: hostel,
                                transportEnabled: transport,
                                libraryEnabled: library,
                                placementsEnabled: placements,
                              ),
                            );
                            await repo.updateSchoolVisibilityOverrides(
                              schoolId: school.id,
                              visibilityControlsJson: {
                                'modules': {
                                  for (final k in hiddenKeys) k: false,
                                },
                              },
                            );
                            ref.invalidate(schoolsListProvider(false));
                            await ref
                                .read(bootControllerProvider.notifier)
                                .refresh();
                            if (panelCtx.mounted) {
                              Navigator.of(panelCtx).pop();
                            }
                            if (mounted) {
                              CatalystToast.show(
                                context,
                                'Saved visibility for ${school.code.toUpperCase()}.',
                                tone: CatalystToastTone.success,
                              );
                            }
                          } catch (e) {
                            setPanel(() => busy = false);
                            if (mounted) {
                              CatalystToast.show(
                                context,
                                'Update failed: $e',
                                tone: CatalystToastTone.danger,
                              );
                            }
                          }
                        },
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(institutionSettingsProvider);
    final schoolsAsync = ref.watch(schoolsListProvider(false));
    final c = context.clean;

    return settingsAsync.when(
      loading: () => const CatalystLoadingState(),
      error: (err, _) => CatalystErrorState(
        message: err.toString(),
        onRetry: () => ref.invalidate(institutionSettingsProvider),
      ),
      data: (settings) {
        _syncFromSettings(settings);
        final modsMap = _draftGlobalModules!;
        final roleHiddenMap = _draftRoleHidden!;
        final switchMap = _draftFeatureSwitches!;

        final visibleCount = modsMap.values.where((v) => v).length;
        final hiddenCount = modsMap.length - visibleCount;
        final roleHiddenTotal =
            roleHiddenMap.values.fold<int>(0, (sum, l) => sum + l.length);
        final enabledSwitchesCount =
            switchMap.values.where((v) => v).length;

        final q = _search.trim().toLowerCase();
        final filteredModules = catalystVisibilityModules.where((m) {
          if (q.isEmpty) return true;
          return m.title.toLowerCase().contains(q) ||
              m.description.toLowerCase().contains(q) ||
              m.category.toLowerCase().contains(q);
        }).toList();

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _VisibilityKpiPill(
                  icon: LucideIcons.eye,
                  label: 'Visible Modules',
                  value: '$visibleCount / ${modsMap.length}',
                  tone: CleanStatusTone.success,
                ),
                _VisibilityKpiPill(
                  icon: LucideIcons.eyeOff,
                  label: 'Globally Hidden',
                  value: '$hiddenCount',
                  tone: hiddenCount > 0
                      ? CleanStatusTone.warning
                      : CleanStatusTone.neutral,
                ),
                _VisibilityKpiPill(
                  icon: LucideIcons.userCog,
                  label: 'Role Exceptions',
                  value: '$roleHiddenTotal',
                  tone: CleanStatusTone.blue,
                ),
                _VisibilityKpiPill(
                  icon: LucideIcons.slidersHorizontal,
                  label: 'Active Feature Switches',
                  value: '$enabledSwitchesCount / ${switchMap.length}',
                  tone: CleanStatusTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: 16),
            CleanCard(
              title: 'Show & Hide Control Center',
              subtitle:
                  'Instant Super Admin control over every portal module, role view & feature switch',
              trailing: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  CleanButton(
                    label: 'Show All',
                    variant: CleanButtonVariant.secondary,
                    size: CleanButtonSize.compact,
                    onPressed: () => _applyPreset('all_visible'),
                  ),
                  CleanButton(
                    label: 'Academic Focus',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    onPressed: () => _applyPreset('academics_focus'),
                  ),
                  if (_dirty)
                    CleanButton(
                      label: 'Discard',
                      variant: CleanButtonVariant.destructiveOutline,
                      size: CleanButtonSize.compact,
                      onPressed: () => setState(() {
                        _dirty = false;
                        _syncFromSettings(settings);
                      }),
                    ),
                  CleanButton(
                    label: _dirty ? 'Publish Changes *' : 'Publish Changes',
                    variant: CleanButtonVariant.success,
                    icon: LucideIcons.check,
                    size: CleanButtonSize.compact,
                    isLoading: _saving,
                    onPressed: _tabIndex == 3 ? null : _confirmSaveGlobal,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _TabChip(
                        label: 'Global Modules (${catalystVisibilityModules.length})',
                        selected: _tabIndex == 0,
                        onTap: () => setState(() => _tabIndex = 0),
                      ),
                      _TabChip(
                        label: 'By Role (Student / Faculty / Admin)',
                        selected: _tabIndex == 1,
                        onTap: () => setState(() => _tabIndex = 1),
                      ),
                      _TabChip(
                        label: 'Feature Switches (${catalystFeatureSwitches.length})',
                        selected: _tabIndex == 2,
                        onTap: () => setState(() => _tabIndex = 2),
                      ),
                      _TabChip(
                        label: 'Per-School Overrides',
                        selected: _tabIndex == 3,
                        onTap: () => setState(() => _tabIndex = 3),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_tabIndex == 0 || _tabIndex == 1) ...[
                    LayoutBuilder(
                      builder: (_, box) {
                        final stacked = box.maxWidth < 640;
                        final searchField = CleanSearchInput(
                          controller: _searchCtrl,
                          hint: 'Filter modules by name or category...',
                          onChanged: (v) => setState(() => _search = v),
                        );
                        if (_tabIndex == 0) return searchField;
                        final rolePicker = CleanDropdown<String>(
                          value: _selectedRole,
                          expandTrigger: stacked,
                          options: const [
                            CleanDropdownOption(
                              value: 'student',
                              label: 'Role: Student Portal',
                            ),
                            CleanDropdownOption(
                              value: 'faculty',
                              label: 'Role: Faculty Portal',
                            ),
                            CleanDropdownOption(
                              value: 'school_admin',
                              label: 'Role: School Admin',
                            ),
                          ],
                          onChanged: (r) => setState(() => _selectedRole = r),
                        );
                        if (stacked) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              rolePicker,
                              const SizedBox(height: 10),
                              searchField,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: searchField),
                            const SizedBox(width: 12),
                            rolePicker,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    ...filteredModules.map((mod) {
                      final globalOn = modsMap[mod.key] ?? true;
                      final hiddenForSelectedRole =
                          (roleHiddenMap[_selectedRole] ?? []).contains(mod.key);
                      final effectiveRoleShown =
                          globalOn && !hiddenForSelectedRole;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: c.canvasBackground,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(color: c.borderLight),
                        ),
                        child: LayoutBuilder(
                          builder: (_, rowBox) {
                            final narrow = rowBox.maxWidth < 520;
                            final statusWidget = _tabIndex == 0
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CleanStatusBadge(
                                        label: globalOn ? 'Shown' : 'Hidden',
                                        tone: globalOn
                                            ? CleanStatusTone.success
                                            : CleanStatusTone.warning,
                                      ),
                                      const SizedBox(width: 10),
                                      CleanSwitch(
                                        value: globalOn,
                                        activeColor: c.success,
                                        onChanged: (v) => setState(() {
                                          _dirty = true;
                                          modsMap[mod.key] = v;
                                        }),
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CleanStatusBadge(
                                        label: !globalOn
                                            ? 'Hidden Globally'
                                            : (hiddenForSelectedRole
                                                ? 'Hidden for $_selectedRole'
                                                : 'Visible'),
                                        tone: effectiveRoleShown
                                            ? CleanStatusTone.success
                                            : CleanStatusTone.warning,
                                      ),
                                      const SizedBox(width: 10),
                                      CleanSwitch(
                                        value: effectiveRoleShown,
                                        activeColor: c.success,
                                        onChanged: !globalOn
                                            ? null
                                            : (show) => setState(() {
                                                  _dirty = true;
                                                  final list = roleHiddenMap[
                                                          _selectedRole] ??
                                                      <String>[];
                                                  if (show) {
                                                    list.remove(mod.key);
                                                  } else if (!list
                                                      .contains(mod.key)) {
                                                    list.add(mod.key);
                                                  }
                                                  roleHiddenMap[_selectedRole] =
                                                      list;
                                                }),
                                      ),
                                    ],
                                  );

                            final info = Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: c.surfaceWhite,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: c.borderLight),
                                  ),
                                  child: Icon(
                                    mod.icon,
                                    size: 16,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            mod.title,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              color: c.textPrimary,
                                            ),
                                          ),
                                          CleanStatusBadge(
                                            label: mod.category,
                                            tone: CleanStatusTone.neutral,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        mod.description,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: c.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );

                            if (narrow) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  info,
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: statusWidget,
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(child: info),
                                const SizedBox(width: 14),
                                statusWidget,
                              ],
                            );
                          },
                        ),
                      );
                    }),
                  ] else if (_tabIndex == 2) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final scope in [
                          'All',
                          'Student',
                          'Faculty',
                          'School Admin',
                        ])
                          _TabChip(
                            label: scope,
                            selected: _switchRoleFilter == scope,
                            onTap: () =>
                                setState(() => _switchRoleFilter = scope),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ...catalystFeatureSwitches
                        .where(
                          (f) =>
                              _switchRoleFilter == 'All' ||
                              f.roleScope == _switchRoleFilter,
                        )
                        .map((sw) {
                      final on = switchMap[sw.key] ?? sw.defaultValue;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: c.canvasBackground,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(color: c.borderLight),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        sw.title,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: c.textPrimary,
                                        ),
                                      ),
                                      CleanStatusBadge(
                                        label: sw.roleScope,
                                        tone: CleanStatusTone.blue,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    sw.description,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: c.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            CleanSwitch(
                              value: on,
                              activeColor: c.success,
                              onChanged: (v) => setState(() {
                                _dirty = true;
                                switchMap[sw.key] = v;
                              }),
                            ),
                          ],
                        ),
                      );
                    }),
                  ] else ...[
                    schoolsAsync.when(
                      loading: () => const CatalystLoadingState(),
                      error: (e, _) => CatalystErrorState(
                        message: e.toString(),
                        onRetry: () =>
                            ref.invalidate(schoolsListProvider(false)),
                      ),
                      data: (schools) {
                        if (schools.isEmpty) {
                          return const CatalystEmptyState(
                            icon: LucideIcons.building2,
                            title: 'No schools created yet',
                            message:
                                'Create your first school to customize per-school modules.',
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final school in schools) ...[
                              _SchoolOverrideSummaryRow(
                                school: school,
                                onEdit: () => _openSchoolOverrideEditor(school),
                              ),
                              const SizedBox(height: 10),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _VisibilityKpiPill extends StatelessWidget {
  const _VisibilityKpiPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final String value;
  final CleanStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Container(
      constraints: const BoxConstraints(minWidth: 165),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: c.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: c.textPrimary),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11.5, color: c.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Material(
      color: selected ? c.primary : c.surfaceWhite,
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(
              color: selected ? c.primary : c.borderLight,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: selected ? c.primaryForeground : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SchoolOverrideSummaryRow extends StatelessWidget {
  const _SchoolOverrideSummaryRow({
    required this.school,
    required this.onEdit,
  });

  final SchoolModel school;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final overridesMap = school.visibilityControlsJson?['modules'];
    final customHiddenCount = overridesMap is Map
        ? overridesMap.values.where((v) => v == false).length
        : 0;
    final disabledCoreFlags = [
      if (!school.omrEnabled) 'OMR',
      if (!school.aiEnabled) 'AI Prep',
      if (!school.quizzesEnabled) 'Quizzes',
      if (!school.feesEnabled) 'Fees',
      if (!school.certificatesEnabled) 'Certificates',
      if (!school.admissionsEnabled) 'Admissions',
      if (!school.hostelEnabled) 'Hostel',
      if (!school.transportEnabled) 'Transport',
      if (!school.libraryEnabled) 'Library',
      if (!school.placementsEnabled) 'Placements',
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.canvasBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: c.borderLight),
      ),
      child: LayoutBuilder(
        builder: (_, box) {
          final narrow = box.maxWidth < 540;
          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CleanStatusBadge(
                    label: school.code.toUpperCase(),
                    tone: CleanStatusTone.blue,
                  ),
                  Text(
                    school.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  CleanStatusBadge(
                    label: school.status.toUpperCase(),
                    tone: school.status == 'active'
                        ? CleanStatusTone.success
                        : CleanStatusTone.danger,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                disabledCoreFlags.isEmpty && customHiddenCount == 0
                    ? 'All core and extended modules currently active for this school.'
                    : 'Off in school: ${[...disabledCoreFlags, if (customHiddenCount > 0) '$customHiddenCount extra override(s)'].join(', ')}',
                style: TextStyle(fontSize: 12.5, color: c.textMuted),
              ),
            ],
          );

          final btn = CleanButton(
            label: 'Configure Modules',
            icon: LucideIcons.slidersHorizontal,
            variant: CleanButtonVariant.outline,
            size: CleanButtonSize.compact,
            onPressed: onEdit,
          );

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                details,
                const SizedBox(height: 10),
                btn,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: details),
              const SizedBox(width: 12),
              btn,
            ],
          );
        },
      ),
    );
  }
}
