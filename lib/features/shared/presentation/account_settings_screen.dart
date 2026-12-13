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
  bool _obscurePass = true;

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
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    final locale = ref.watch(localeProvider);
    final college = _profile?['colleges'] as Map<String, dynamic>?;

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShadSkeleton(height: 28, width: 220),
            SizedBox(height: 16),
            ShadSkeleton(height: 180),
            SizedBox(height: 16),
            ShadSkeleton(height: 140),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Account & Preferences',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Manage your profile identity, contact info, language, and account security.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            CleanCard(
              padding: const EdgeInsets.all(20),
              title: 'Profile & Contact',
              subtitle: 'Your institutional identity and phone number',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CatalystAvatar(name: boot?.fullName ?? 'User', size: 46),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _profile?['full_name']?.toString() ??
                                  boot?.fullName ??
                                  'Catalyst User',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_profile?['email'] ?? '—'}  •  ${college?['name'] ?? 'Platform'}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      CleanStatusBadge(
                        label: boot?.parsedRole?.displayLabel ?? 'User',
                        tone: CleanStatusTone.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const ShadDivider(),
                  const SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (_, box) {
                      final wide = box.maxWidth >= 480;
                      if (!wide) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CatalystTextField(
                              label: 'Contact Phone',
                              controller: _phoneCtrl,
                              hint: '+91 9876543210',
                              keyboardType: TextInputType.phone,
                              prefixIcon: LucideIcons.phone,
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: CleanButton(
                                label: 'Save Contact',
                                variant: CleanButtonVariant.outline,
                                isLoading: _savingContact,
                                onPressed: _savePhone,
                              ),
                            ),
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: CatalystTextField(
                              label: 'Contact Phone',
                              controller: _phoneCtrl,
                              hint: '+91 9876543210',
                              keyboardType: TextInputType.phone,
                              prefixIcon: LucideIcons.phone,
                            ),
                          ),
                          const SizedBox(width: 12),
                          CleanButton(
                            label: 'Save Contact',
                            variant: CleanButtonVariant.outline,
                            isLoading: _savingContact,
                            onPressed: _savePhone,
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
              title: 'Workspace Preferences',
              subtitle: 'Interface language and visual display mode',
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Workspace Appearance',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Clean high-clarity light surface theme enabled workspace-wide',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const CleanStatusBadge(
                        label: 'Clean Light Mode',
                        tone: CleanStatusTone.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const ShadDivider(),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Display Language',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Localized dates, labels & academic modules',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 210,
                        child: DropdownButtonFormField<String>(
                          initialValue: locale.languageCode,
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'en', child: Text('English')),
                            DropdownMenuItem(
                                value: 'te', child: Text('తెలుగు (Telugu)')),
                            DropdownMenuItem(
                                value: 'hi', child: Text('हिन्दी (Hindi)')),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              ref
                                  .read(localeProvider.notifier)
                                  .setLocale(Locale(v));
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CleanCard(
              padding: const EdgeInsets.all(20),
              title: 'Password & Security',
              subtitle: 'Update password and access institutional tools',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (_, box) {
                      final wide = box.maxWidth >= 480;
                      final field = CatalystTextField(
                        label: 'New Password (minimum 8 characters)',
                        controller: _newPassCtrl,
                        obscureText: _obscurePass,
                        prefixIcon: LucideIcons.lock,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePass
                                ? LucideIcons.eye
                                : LucideIcons.eyeOff,
                            size: 16,
                            color: c.textMuted,
                          ),
                          onPressed: () =>
                              setState(() => _obscurePass = !_obscurePass),
                        ),
                      );
                      final btn = CleanButton(
                        label: 'Update Password',
                        isLoading: _savingPass,
                        onPressed: _changePassword,
                      );
                      if (!wide) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            field,
                            const SizedBox(height: 12),
                            Align(alignment: Alignment.centerRight, child: btn),
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(child: field),
                          const SizedBox(width: 12),
                          btn,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const ShadDivider(),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          CleanButton(
                            label: 'Privacy Policy & Terms',
                            icon: LucideIcons.shield,
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () => context.push('/privacy'),
                          ),
                          CleanButton(
                            label: 'Verify Certificate',
                            icon: LucideIcons.qrCode,
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () => context.push('/verify-certificate'),
                          ),
                        ],
                      ),
                      CleanButton(
                        label: 'Sign out',
                        icon: LucideIcons.logOut,
                        variant: CleanButtonVariant.destructive,
                        size: CleanButtonSize.compact,
                        onPressed: () =>
                            ref.read(bootControllerProvider.notifier).signOut(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
