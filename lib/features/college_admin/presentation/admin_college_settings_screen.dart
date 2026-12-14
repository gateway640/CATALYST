import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../shared/presentation/account_settings_screen.dart';

class AdminCollegeSettingsScreen extends ConsumerWidget {
  const AdminCollegeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const _CollegeBrandingPolicyTab();
  }
}

class _CollegeBrandingPolicyTab extends ConsumerStatefulWidget {
  const _CollegeBrandingPolicyTab();

  @override
  ConsumerState<_CollegeBrandingPolicyTab> createState() =>
      _CollegeBrandingPolicyTabState();
}

class _CollegeBrandingPolicyTabState
    extends ConsumerState<_CollegeBrandingPolicyTab> {
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _thresholdCtrl = TextEditingController();
  final _editWinCtrl = TextEditingController();
  bool _initialized = false;
  bool _saving = false;
  bool _uploadingLogo = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _thresholdCtrl.dispose();
    _editWinCtrl.dispose();
    super.dispose();
  }

  Future<void> _uploadLogo(String schoolId) async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) return;
    setState(() => _uploadingLogo = true);
    try {
      final bytes = await file.readAsBytes();
      await ref.read(academicRepositoryProvider).uploadSchoolLogo(
            schoolId: schoolId,
            bytes: bytes,
            fileName: file.name,
          );
      ref.invalidate(schoolProfileProvider);
      if (mounted) {
        CatalystToast.show(context, 'School logo uploaded.',
            tone: CatalystToastTone.success);
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Logo upload failed: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _uploadingLogo = false);
    }
  }

  Future<void> _savePolicy(
    String schoolId, {
    required bool canOverrideAttendance,
    required double fallbackThreshold,
    required int fallbackEditHours,
  }) async {
    var confirmed = false;
    final thresholdVal = canOverrideAttendance
        ? (double.tryParse(_thresholdCtrl.text) ?? fallbackThreshold)
        : fallbackThreshold;
    final editWinVal = canOverrideAttendance
        ? (int.tryParse(_editWinCtrl.text) ?? fallbackEditHours)
        : fallbackEditHours;

    final proceed = await showCleanStatefulSidePanel<bool>(
      context: context,
      title: 'Confirm School Settings',
      subtitle: 'Updates school profile & attendance policy rules',
      width: 440,
      builder: (panelCtx, _) {
        final c = panelCtx.clean;
        return Container(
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
                'POLICY SUMMARY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'School: ${_nameCtrl.text.trim()}',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                'Email: ${_emailCtrl.text.trim().isEmpty ? 'Not set' : _emailCtrl.text.trim()}',
                style: TextStyle(fontSize: 12.5, color: c.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                'Attendance Threshold: $thresholdVal% • Faculty Edit Window: $editWinVal hrs',
                style: TextStyle(
                  fontSize: 12.5,
                  color: c.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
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
              'Confirm applying these school profile and attendance rules.',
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
                onPressed: () => Navigator.of(panelCtx).pop(false),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Save',
                size: CleanButtonSize.compact,
                onPressed: confirmed
                    ? () => Navigator.of(panelCtx).pop(true)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    if (proceed != true) return;

    setState(() => _saving = true);
    try {
      await ref.read(academicRepositoryProvider).updateSchoolProfile(
            schoolId: schoolId,
            name: _nameCtrl.text,
            address: _addressCtrl.text,
            contactEmail: _emailCtrl.text,
            contactPhone: _phoneCtrl.text,
            attendanceThresholdPct: thresholdVal,
            attendanceEditWindowHours: editWinVal,
          );
      ref.invalidate(schoolProfileProvider);
      if (mounted) {
        CatalystToast.show(context, 'School settings saved.',
            tone: CatalystToastTone.success);
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Save failed: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    final schoolId = ref.watch(schoolIdProvider);
    final profileAsync = ref.watch(schoolProfileProvider);
    if (schoolId == null) return const SizedBox.shrink();

    return profileAsync.when(
      loading: () => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: const [
            ShadSkeleton(height: 180),
            SizedBox(height: 16),
            ShadSkeleton(height: 140),
          ],
        ),
      ),
      error: (e, _) => CatalystErrorState(
        message: e.toString(),
        onRetry: () => ref.invalidate(schoolProfileProvider),
      ),
      data: (col) {
        if (!_initialized) {
          _initialized = true;
          _nameCtrl.text = col['name']?.toString() ?? '';
          _addressCtrl.text = col['address']?.toString() ?? '';
          _emailCtrl.text = col['contact_email']?.toString() ?? '';
          _phoneCtrl.text = col['contact_phone']?.toString() ?? '';
          _thresholdCtrl.text =
              (col['attendance_threshold_pct'] ?? 75).toString();
          _editWinCtrl.text =
              (col['attendance_edit_window_hours'] ?? 24).toString();
        }
        final fallbackThreshold =
            (col['attendance_threshold_pct'] as num?)?.toDouble() ?? 75.0;
        final fallbackEditHours =
            (col['attendance_edit_window_hours'] as num?)?.toInt() ?? 24;
        final canOverrideAttendance =
            (boot?.allowSchoolPolicyOverrides ?? false) ||
                (col['allow_policy_overrides'] == true);
        final logoUrl = ref
            .read(academicRepositoryProvider)
            .getSchoolLogoPublicUrl(col['logo_path']?.toString());

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(schoolProfileProvider),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              CleanCard(
                padding: const EdgeInsets.all(16),
                title: 'School Identity & Logo',
                subtitle:
                    '${boot?.institutionName ?? 'College'} • Shown on school headers & documents',
                trailing: CleanButton(
                  label: 'Upload Logo',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.image,
                  isLoading: _uploadingLogo,
                  onPressed: () => _uploadLogo(schoolId),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CatalystAvatar(
                          name: col['name']?.toString() ?? 'S',
                          imageUrl: logoUrl,
                          size: 48,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                col['name']?.toString() ?? '',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'School Code: ${col['code'] ?? ''}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CleanStatusBadge(
                          label: col['code']?.toString().toUpperCase() ?? 'CODE',
                          tone: CleanStatusTone.neutral,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const ShadDivider(),
                    const SizedBox(height: 16),
                    CatalystTextField(
                      controller: _nameCtrl,
                      label: 'School Name',
                    ),
                    const SizedBox(height: 12),
                    CatalystTextField(
                      controller: _addressCtrl,
                      label: 'School Wing / Building Address',
                      minLines: 3,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (_, box) {
                        final wide = box.maxWidth >= 500;
                        if (!wide) {
                          return Column(
                            children: [
                              CatalystTextField(
                                controller: _emailCtrl,
                                label: 'Official Email',
                              ),
                              const SizedBox(height: 12),
                              CatalystTextField(
                                controller: _phoneCtrl,
                                label: 'Official Phone',
                              ),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(
                              child: CatalystTextField(
                                controller: _emailCtrl,
                                label: 'Official Email',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CatalystTextField(
                                controller: _phoneCtrl,
                                label: 'Official Phone',
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Reflected in school sidebar title bar and generated reports',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.clean.textMuted,
                          ),
                        ),
                        CleanButton(
                          label: 'Save School Identity',
                          size: CleanButtonSize.compact,
                          isLoading: _saving,
                          onPressed: () => _savePolicy(
                            schoolId,
                            canOverrideAttendance: canOverrideAttendance,
                            fallbackThreshold: fallbackThreshold,
                            fallbackEditHours: fallbackEditHours,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              CleanCard(
                padding: const EdgeInsets.all(16),
                title: 'Academic & Attendance Policy',
                subtitle: canOverrideAttendance
                    ? 'School override enabled — threshold rules and faculty edit windows'
                    : 'Governed college-wide by Super Admin (school policy overrides disabled)',
                trailing: CleanStatusBadge(
                  label: canOverrideAttendance ? 'Override Allowed' : 'College-Wide',
                  tone: canOverrideAttendance
                      ? CleanStatusTone.blue
                      : CleanStatusTone.neutral,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (_, box) {
                        final wide = box.maxWidth >= 500;
                        if (!wide) {
                          return Column(
                            children: [
                              CatalystTextField(
                                controller: _thresholdCtrl,
                                label: 'Attendance Shortage Threshold %',
                                keyboardType: TextInputType.number,
                                enabled: canOverrideAttendance,
                              ),
                              const SizedBox(height: 12),
                              CatalystTextField(
                                controller: _editWinCtrl,
                                label: 'Faculty Edit Window (hours)',
                                keyboardType: TextInputType.number,
                                enabled: canOverrideAttendance,
                              ),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(
                              child: CatalystTextField(
                                controller: _thresholdCtrl,
                                label: 'Attendance Shortage Threshold %',
                                keyboardType: TextInputType.number,
                                enabled: canOverrideAttendance,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CatalystTextField(
                                controller: _editWinCtrl,
                                label: 'Faculty Edit Window (hours)',
                                keyboardType: TextInputType.number,
                                enabled: canOverrideAttendance,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          canOverrideAttendance
                              ? 'Applied to student shortage alerts and period edit locks'
                              : 'Ask Super Admin to enable per-school policy overrides if needed',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.clean.textMuted,
                          ),
                        ),
                        if (canOverrideAttendance)
                          CleanButton(
                            label: 'Save School Policy',
                            size: CleanButtonSize.compact,
                            isLoading: _saving,
                            onPressed: () => _savePolicy(
                              schoolId,
                              canOverrideAttendance: canOverrideAttendance,
                              fallbackThreshold: fallbackThreshold,
                              fallbackEditHours: fallbackEditHours,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const AccountSettingsScreen(embedded: true),
            ],
          ),
        );
      },
    );
  }
}
