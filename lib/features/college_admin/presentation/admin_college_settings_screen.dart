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
    extends ConsumerState<AdminCollegeSettingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'College Branding & Policy'),
            Tab(text: 'Account & Preferences'),
          ],
        ),
        const Divider(height: 1),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: const [
              _CollegeBrandingPolicyTab(),
              AccountSettingsScreen(),
            ],
          ),
        ),
      ],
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

        return ListView(
          padding: const EdgeInsets.all(CatalystSpacing.s24),
          children: [
            CatalystCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Institutional Identity & Logo',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: CatalystSpacing.s16),
                  Wrap(
                    spacing: CatalystSpacing.s16,
                    runSpacing: CatalystSpacing.s12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      CatalystAvatar(
                        name: col['name']?.toString() ?? 'C',
                        imageUrl: logoUrl,
                        size: 56,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(col['name']?.toString() ?? '',
                              style: Theme.of(context).textTheme.titleMedium),
                          Text('Unique College Code: ${col['code'] ?? ''}',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      CatalystButton(
                        label: 'Upload Logo',
                        variant: CatalystButtonVariant.secondary,
                        icon: LucideIcons.image,
                        isLoading: _uploadingLogo,
                        onPressed: () => _uploadLogo(collegeId),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  CatalystTextField(
                      controller: _nameCtrl, label: 'Institution Name'),
                  const SizedBox(height: CatalystSpacing.s12),
                  CatalystTextField(
                      controller: _addressCtrl, label: 'Campus Address'),
                  const SizedBox(height: CatalystSpacing.s12),
                  Row(
                    children: [
                      Expanded(
                        child: CatalystTextField(
                            controller: _emailCtrl, label: 'Official Email'),
                      ),
                      const SizedBox(width: CatalystSpacing.s12),
                      Expanded(
                        child: CatalystTextField(
                            controller: _phoneCtrl, label: 'Official Phone'),
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s12),
                  Row(
                    children: [
                      Expanded(
                        child: CatalystTextField(
                          controller: _thresholdCtrl,
                          label: 'Attendance Shortage Threshold %',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: CatalystSpacing.s12),
                      Expanded(
                        child: CatalystTextField(
                          controller: _editWinCtrl,
                          label: 'Faculty Edit Window (hours)',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s20),
                  CatalystButton(
                    label: 'Save Institution Policy',
                    isLoading: _saving,
                    onPressed: () => _savePolicy(collegeId),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
