import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../../core/ui/theme_controller.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/shared_repository.dart';

class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({this.embedded = false, super.key});

  final bool embedded;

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

  Future<void> _confirmAndChangePassword() async {
    final pass = _newPassCtrl.text;
    if (pass.length < 8) {
      CatalystToast.show(context, 'Use at least 8 characters.',
          tone: CatalystToastTone.warning);
      return;
    }
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Confirm Password Update',
      subtitle: 'Update authentication credentials for your Catalyst account',
      width: 420,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Security Notice',
                  style: Theme.of(ctx).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'Your new password takes effect immediately across web and mobile sessions.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm changing my account password.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Cancel',
            variant: CleanButtonVariant.outline,
            onPressed: saving ? null : () => Navigator.of(ctx).pop(),
          ),
          const SizedBox(width: 10),
          CleanButton(
            label: 'Confirm Password',
            icon: LucideIcons.keyRound,
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    setState(() => _savingPass = true);
                    try {
                      await ref
                          .read(authRepositoryProvider)
                          .updateOwnPassword(pass);
                      _newPassCtrl.clear();
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Password updated successfully.',
                          tone: CatalystToastTone.success,
                        );
                      }
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          e.toString(),
                          tone: CatalystToastTone.danger,
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _savingPass = false);
                    }
                  },
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    var confirmed = false;
    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Sign Out of Catalyst',
      subtitle: 'End your current active session on this device',
      width: 400,
      builder: (ctx, setD) => Container(
        decoration: BoxDecoration(
          color: ctx.clean.destructiveBg,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: ctx.clean.destructiveBorder),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: CheckboxListTile(
          value: confirmed,
          onChanged: (v) => setD(() => confirmed = v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
          contentPadding: EdgeInsets.zero,
          activeColor: ctx.clean.destructive,
          title: Text(
            'Confirm signing out and returning to the login screen.',
            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                  color: ctx.clean.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ),
      footerBuilder: (ctx, setD) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Cancel',
            variant: CleanButtonVariant.outline,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          const SizedBox(width: 10),
          CleanButton(
            label: 'Confirm Sign Out',
            variant: CleanButtonVariant.destructive,
            onPressed: !confirmed
                ? null
                : () {
                    Navigator.of(ctx).pop();
                    ref.read(bootControllerProvider.notifier).signOut();
                  },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    final locale = ref.watch(localeProvider);
    final college = _profile?['schools'] as Map<String, dynamic>?;

    if (_loading) {
      final skeleton = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          CleanCard(
            padding: EdgeInsets.all(16),
            child: ShadSkeleton(height: 160),
          ),
          SizedBox(height: 16),
          CleanCard(
            padding: EdgeInsets.all(16),
            child: ShadSkeleton(height: 140),
          ),
        ],
      );
      return widget.embedded
          ? skeleton
          : Padding(padding: const EdgeInsets.all(20), child: skeleton);
    }

    final cards = <Widget>[
          CleanCard(
            padding: const EdgeInsets.all(16),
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
                              '${_profile?['email'] ?? '—'}  •  ${college?['name'] ?? boot?.institutionName ?? 'Catalyst'}',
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
                        child: CleanDropdown<String>(
                          value: locale.languageCode,
                          expandTrigger: true,
                          height: 40,
                          options: const [
                            CleanDropdownOption(
                                value: 'en', label: 'English'),
                            CleanDropdownOption(
                                value: 'te', label: 'తెలుగు (Telugu)'),
                            CleanDropdownOption(
                                value: 'hi', label: 'हिन्दी (Hindi)'),
                          ],
                          onChanged: (v) => ref
                              .read(localeProvider.notifier)
                              .setLocale(Locale(v)),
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
                        onPressed: _confirmAndChangePassword,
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
                        onPressed: _confirmSignOut,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ];

    if (widget.embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: cards,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: cards,
      ),
    );
  }
}
