import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/catalyst_ui.dart';
import 'auth_controller.dart';

enum _LoginMode { staff, studentPin }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _collegeCodeCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  _LoginMode _mode = _LoginMode.staff;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _collegeCodeCtrl.dispose();
    _pinCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final controller = ref.read(bootControllerProvider.notifier);
      if (_mode == _LoginMode.staff) {
        await controller.signInStaff(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );
      } else {
        await controller.signInStudentPin(
          collegeCode: _collegeCodeCtrl.text,
          pin: _pinCtrl.text,
          password: _passwordCtrl.text,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _openForgotPassword() async {
    final c = context.clean;
    if (_mode == _LoginMode.studentPin) {
      await showCleanSidePanel<void>(
        context: context,
        width: 440,
        title: 'Student Password Reset',
        subtitle: 'College Code + PIN authentication policy',
        builder: (_) => CleanCard(
          accentBorderColor: c.accentBlue,
          padding: const EdgeInsets.all(16),
          child: Text(
            'Student accounts use College Code and PIN authentication. '
            'Ask your College Administrator or class advisor to issue a temporary password reset.',
            style: TextStyle(fontSize: 13.5, color: c.textSecondary),
          ),
        ),
        footerBuilder: (panelCtx) => Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CleanButton(
              label: 'Close',
              variant: CleanButtonVariant.outline,
              onPressed: () => Navigator.of(panelCtx).pop(),
            ),
          ],
        ),
      );
      return;
    }

    final resetCtrl = TextEditingController(text: _emailCtrl.text);
    final resetFormKey = GlobalKey<FormState>();
    var sending = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      width: 460,
      title: 'Reset Staff Password',
      subtitle: 'Receive a secure recovery link by institutional email',
      builder: (ctx, setPanelState) => Form(
        key: resetFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Enter your institutional email address to receive a password reset link.',
              style: TextStyle(fontSize: 13.5, color: c.textSecondary),
            ),
            const SizedBox(height: 16),
            CatalystTextField(
              label: 'Email address',
              controller: resetCtrl,
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
            ),
          ],
        ),
      ),
      footerBuilder: (ctx, setPanelState) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Cancel',
            variant: CleanButtonVariant.outline,
            size: CleanButtonSize.compact,
            onPressed: sending ? null : () => Navigator.of(ctx).pop(),
          ),
          const SizedBox(width: 8),
          CleanButton(
            label: 'Send Reset Link',
            size: CleanButtonSize.compact,
            isLoading: sending,
            onPressed: () async {
              if (!(resetFormKey.currentState?.validate() ?? false)) {
                return;
              }
              setPanelState(() => sending = true);
              try {
                await ref
                    .read(authRepositoryProvider)
                    .sendStaffPasswordReset(resetCtrl.text);
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (mounted) {
                  CatalystToast.show(
                    context,
                    'Password reset email sent if the account exists.',
                    tone: CatalystToastTone.success,
                  );
                }
              } catch (e) {
                setPanelState(() => sending = false);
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
    );
    resetCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final l10n = AppLocalizations.of(context);
    final boot = ref.watch(bootControllerProvider).value;

    return Scaffold(
      backgroundColor: c.canvasBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Crisp FinScope-style minimal top bar
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: c.surfaceWhite,
                border: Border(bottom: BorderSide(color: c.borderLight)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Icon(
                      LucideIcons.layers3,
                      size: 16,
                      color: c.primaryForeground,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.appTitle,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.35,
                      color: c.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  CleanButton(
                    label: 'Verify Cert',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: LucideIcons.qrCode,
                    onPressed: () => context.push('/verify-certificate'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (boot?.platformAnnouncement != null &&
                            boot!.platformAnnouncement!.trim().isNotEmpty) ...[
                          CleanCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Icon(LucideIcons.megaphone,
                                    size: 16, color: c.accentBlue),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    boot.platformAnnouncement!,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        CleanCard(
                          padding: const EdgeInsets.all(28),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.loginTitle,
                                  style:
                                      Theme.of(context).textTheme.headlineLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Sign in to access your institution workspace',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: c.surfaceMuted,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: c.borderLight),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _ModeTab(
                                          label: l10n.staffLoginTab,
                                          selected: _mode == _LoginMode.staff,
                                          onTap: () => setState(() {
                                            _mode = _LoginMode.staff;
                                            _errorMessage = null;
                                          }),
                                        ),
                                      ),
                                      Expanded(
                                        child: _ModeTab(
                                          label: l10n.studentLoginTab,
                                          selected:
                                              _mode == _LoginMode.studentPin,
                                          onTap: () => setState(() {
                                            _mode = _LoginMode.studentPin;
                                            _errorMessage = null;
                                          }),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                if (_mode == _LoginMode.staff)
                                  CatalystTextField(
                                    label: l10n.emailLabel,
                                    controller: _emailCtrl,
                                    hint: 'name@college.edu',
                                    prefixIcon: LucideIcons.mail,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    validator: (v) {
                                      final value = v?.trim() ?? '';
                                      if (value.isEmpty ||
                                          !value.contains('@')) {
                                        return 'Enter a valid email address';
                                      }
                                      return null;
                                    },
                                  )
                                else ...[
                                  CatalystTextField(
                                    label: l10n.collegeCodeLabel,
                                    controller: _collegeCodeCtrl,
                                    hint: 'e.g. aec',
                                    prefixIcon: LucideIcons.building2,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) {
                                      final value = v?.trim() ?? '';
                                      if (!RegExp(r'^[a-zA-Z0-9]{2,16}$')
                                          .hasMatch(value)) {
                                        return 'Enter 2–16 alphanumeric college code';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  CatalystTextField(
                                    label: l10n.pinLabel,
                                    controller: _pinCtrl,
                                    hint: 'e.g. 21CS101',
                                    prefixIcon: LucideIcons.idCard,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Enter your student PIN'
                                            : null,
                                  ),
                                ],
                                const SizedBox(height: 14),
                                CatalystTextField(
                                  label: l10n.passwordLabel,
                                  controller: _passwordCtrl,
                                  prefixIcon: LucideIcons.lock,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: const [AutofillHints.password],
                                  onFieldSubmitted: (_) => _submit(),
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? 'Show password'
                                        : 'Hide password',
                                    icon: Icon(
                                      _obscurePassword
                                          ? LucideIcons.eye
                                          : LucideIcons.eyeOff,
                                      size: 16,
                                      color: c.textMuted,
                                    ),
                                    onPressed: () => setState(() =>
                                        _obscurePassword = !_obscurePassword),
                                  ),
                                  validator: (v) => (v == null || v.length < 6)
                                      ? 'Password must be at least 6 characters'
                                      : null,
                                ),
                                if (_errorMessage != null) ...[
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: c.destructiveBg,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: c.destructiveBorder),
                                    ),
                                    child: Text(
                                      _errorMessage!,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: c.destructive,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 20),
                                CleanButton(
                                  label: l10n.signInAction,
                                  fullWidth: true,
                                  size: CleanButtonSize.large,
                                  isLoading: _isSubmitting,
                                  onPressed: _submit,
                                ),
                                const SizedBox(height: 16),
                                const ShadDivider(),
                                const SizedBox(height: 12),
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    TextButton(
                                      onPressed: _openForgotPassword,
                                      child: Text(l10n.forgotPasswordAction),
                                    ),
                                    TextButton(
                                      onPressed: () => context.push('/privacy'),
                                      child: const Text('Privacy & terms'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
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
          height: 34,
          alignment: Alignment.center,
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
