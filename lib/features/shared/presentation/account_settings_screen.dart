import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../../core/ui/theme_controller.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/shared_repository.dart';

class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  ConsumerState<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends ConsumerState<AccountSettingsScreen> {
  final _phoneCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  Map<String, dynamic>? _profile;
  bool _loading = true;
  bool _savingContact = false;
  bool _savingPass = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final p = await ref.read(sharedRepositoryProvider).fetchMyProfileDetails();
      _profile = p;
      _phoneCtrl.text = p['phone']?.toString() ?? '';
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _savePhone() async {
    setState(() => _savingContact = true);
    try {
      await ref
          .read(sharedRepositoryProvider)
          .updateOwnContact(phone: _phoneCtrl.text.trim());
      if (mounted) {
        CatalystToast.show(context, 'Contact details updated.',
            tone: CatalystToastTone.success);
      }
      _load();
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, e.toString(),
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _savingContact = false);
    }
  }

  Future<void> _changePassword() async {
    final pass = _newPassCtrl.text;
    if (pass.length < 8) {
      CatalystToast.show(context, 'Use at least 8 characters.',
          tone: CatalystToastTone.warning);
      return;
    }
    setState(() => _savingPass = true);
    try {
      await ref.read(authRepositoryProvider).updateOwnPassword(pass);
      _newPassCtrl.clear();
      if (mounted) {
        CatalystToast.show(context, 'Password updated successfully.',
            tone: CatalystToastTone.success);
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, e.toString(),
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _savingPass = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    final locale = ref.watch(localeProvider);
    final college = _profile?['colleges'] as Map<String, dynamic>?;

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(CatalystSpacing.s24),
        child: CatalystSkeletonLoader(height: 260),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Text('Account & Preferences',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: CatalystSpacing.s4),
        Text(
          'Manage your contact info, theme, language, and session security.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: CatalystSpacing.s20),
        CatalystCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CatalystAvatar(name: boot?.fullName ?? 'User', size: 44),
                  const SizedBox(width: CatalystSpacing.s16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _profile?['full_name']?.toString() ??
                              boot?.fullName ??
                              'Catalyst User',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          '${_profile?['email'] ?? ''}  •  ${college?['name'] ?? 'Platform'}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  CatalystBadge(label: boot?.parsedRole?.displayLabel ?? 'User'),
                ],
              ),
              const Divider(height: 28),
              Row(
                children: [
                  Expanded(
                    child: CatalystTextField(
                      label: 'Contact Phone',
                      controller: _phoneCtrl,
                      hint: '+91 9876543210',
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                  const SizedBox(width: CatalystSpacing.s12),
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: CatalystButton(
                      label: 'Update',
                      isLoading: _savingContact,
                      onPressed: _savePhone,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: CatalystSpacing.s16),
        CatalystCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Appearance & Language',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: CatalystSpacing.s12),
              Wrap(
                spacing: CatalystSpacing.s16,
                runSpacing: CatalystSpacing.s12,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: CatalystBadge(
                      label: 'THEME: SHADCN LIGHT ONLY',
                      tone: CatalystBadgeTone.accent,
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String>(
                      initialValue: locale.languageCode,
                      decoration: const InputDecoration(labelText: 'Language'),
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'te', child: Text('తెలుగు (Telugu)')),
                        DropdownMenuItem(value: 'hi', child: Text('हिन्दी (Hindi)')),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          ref.read(localeProvider.notifier).setLocale(Locale(v));
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: CatalystSpacing.s16),
        CatalystCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Password & Security',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: CatalystSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: CatalystTextField(
                      label: 'New Password (min 8 chars)',
                      controller: _newPassCtrl,
                      obscureText: true,
                    ),
                  ),
                  const SizedBox(width: CatalystSpacing.s12),
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: CatalystButton(
                      label: 'Change Password',
                      variant: CatalystButtonVariant.secondary,
                      isLoading: _savingPass,
                      onPressed: _changePassword,
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              Wrap(
                spacing: CatalystSpacing.s12,
                runSpacing: CatalystSpacing.s12,
                children: [
                  CatalystButton(
                    label: 'Privacy Policy & Terms',
                    icon: LucideIcons.shield,
                    variant: CatalystButtonVariant.secondary,
                    onPressed: () => context.push('/privacy'),
                  ),
                  CatalystButton(
                    label: 'Verify a Certificate',
                    icon: LucideIcons.qrCode,
                    variant: CatalystButtonVariant.secondary,
                    onPressed: () => context.push('/verify-certificate'),
                  ),
                  CatalystButton(
                    label: 'Sign out',
                    icon: LucideIcons.logOut,
                    variant: CatalystButtonVariant.destructive,
                    onPressed: () =>
                        ref.read(bootControllerProvider.notifier).signOut(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
