import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../shared/presentation/account_settings_screen.dart';

class AdminCollegeSettingsScreen extends ConsumerStatefulWidget {
  const AdminCollegeSettingsScreen({super.key});

  @override
  ConsumerState<AdminCollegeSettingsScreen> createState() =>
      _AdminCollegeSettingsScreenState();
}

class _AdminCollegeSettingsScreenState
    extends ConsumerState<AdminCollegeSettingsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: c.canvasBackground,
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: c.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: c.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SettingsTabPill(
                    label: 'College Branding & Policy',
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _SettingsTabPill(
                    label: 'Account & Preferences',
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: _tab == 0
              ? const _CollegeBrandingPolicyTab()
              : const AccountSettingsScreen(),
        ),
      ],
    );
  }
}

class _SettingsTabPill extends StatelessWidget {
  const _SettingsTabPill({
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
      color: selected ? c.surfaceWhite : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: selected ? Border.all(color: c.borderLight) : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? c.textPrimary : c.textSecondary,
            ),
          ),
        ),
      ),
    );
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

  Future<void> _uploadLogo(String collegeId) async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) return;
    setState(() => _uploadingLogo = true);
    try {
      final bytes = await file.readAsBytes();
      await ref.read(academicRepositoryProvider).uploadCollegeLogo(
            collegeId: collegeId,
            bytes: bytes,
            fileName: file.name,
          );
      ref.invalidate(collegeProfileProvider);
      if (mounted) {
        CatalystToast.show(context, 'College logo uploaded.',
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

  Future<void> _savePolicy(String collegeId) async {
    setState(() => _saving = true);
    try {
      await ref.read(academicRepositoryProvider).updateCollegeProfile(
            collegeId: collegeId,
            name: _nameCtrl.text,
            address: _addressCtrl.text,
            contactEmail: _emailCtrl.text,
            contactPhone: _phoneCtrl.text,
            attendanceThresholdPct:
                double.tryParse(_thresholdCtrl.text) ?? 75.0,
            attendanceEditWindowHours: int.tryParse(_editWinCtrl.text) ?? 24,
          );
      ref.invalidate(collegeProfileProvider);
      if (mounted) {
        CatalystToast.show(context, 'College settings saved.',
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
    final collegeId = ref.watch(collegeIdProvider);
    final profileAsync = ref.watch(collegeProfileProvider);
    if (collegeId == null) return const SizedBox.shrink();

    return profileAsync.when(
      loading: () =>
          const CatalystLoadingState(message: 'Loading college branding...'),
      error: (e, _) => CatalystErrorState(
        message: e.toString(),
        onRetry: () => ref.invalidate(collegeProfileProvider),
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
        final logoUrl = ref
            .read(academicRepositoryProvider)
            .getCollegeLogoPublicUrl(col['logo_path']?.toString());

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CleanCard(
                  padding: const EdgeInsets.all(20),
                  title: 'Institutional Identity & Logo',
                  subtitle:
                      'Shown on login screens, PDF question papers, report cards & certificates',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CatalystAvatar(
                                name: col['name']?.toString() ?? 'C',
                                imageUrl: logoUrl,
                                size: 52,
                              ),
                              const SizedBox(width: 14),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    col['name']?.toString() ?? '',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'College Code: ${col['code'] ?? ''}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          CleanButton(
                            label: 'Upload Logo',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            icon: LucideIcons.image,
                            isLoading: _uploadingLogo,
                            onPressed: () => _uploadLogo(collegeId),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const ShadDivider(),
                      const SizedBox(height: 20),
                      CatalystTextField(
                        controller: _nameCtrl,
                        label: 'Institution Name',
                      ),
                      const SizedBox(height: 14),
                      CatalystTextField(
                        controller: _addressCtrl,
                        label: 'Campus Address',
                      ),
                      const SizedBox(height: 14),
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
                                const SizedBox(height: 14),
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
                              const SizedBox(width: 14),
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
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                CleanCard(
                  padding: const EdgeInsets.all(20),
                  title: 'Academic & Attendance Policy',
                  subtitle:
                      'Institution-wide threshold rules and faculty edit windows',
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
                                ),
                                const SizedBox(height: 14),
                                CatalystTextField(
                                  controller: _editWinCtrl,
                                  label: 'Faculty Edit Window (hours)',
                                  keyboardType: TextInputType.number,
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
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: CatalystTextField(
                                  controller: _editWinCtrl,
                                  label: 'Faculty Edit Window (hours)',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      const ShadDivider(),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: CleanButton(
                          label: 'Save Institution Policy',
                          isLoading: _saving,
                          onPressed: () => _savePolicy(collegeId),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
