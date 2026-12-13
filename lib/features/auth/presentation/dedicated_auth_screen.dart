import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import 'auth_controller.dart';

enum AuthPortalRole { superAdmin, collegeAdmin, faculty, student }

class DedicatedAuthScreen extends ConsumerStatefulWidget {
  final AuthPortalRole portalRole;

  const DedicatedAuthScreen({
    super.key,
    required this.portalRole,
  });

  @override
  ConsumerState<DedicatedAuthScreen> createState() =>
      _DedicatedAuthScreenState();
}

class _DedicatedAuthScreenState extends ConsumerState<DedicatedAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _collegeCodeCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _collegeCodeCtrl.dispose();
    _pinCtrl.dispose();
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
      if (widget.portalRole == AuthPortalRole.student) {
        await controller.signInStudentPin(
          collegeCode: _collegeCodeCtrl.text,
          pin: _pinCtrl.text,
          password: _passwordCtrl.text,
        );
      } else {
        await controller.signInStaff(
          email: _emailCtrl.text,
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
    if (widget.portalRole == AuthPortalRole.student) {
      await showCleanSidePanel<void>(
        context: context,
        width: 440,
        title: 'Student Password Reset',
        subtitle: 'College Code + PIN authentication policy',
        builder: (_) => CleanCard(
          accentBorderColor: c.accentBlue,
          padding: const EdgeInsets.all(16),
          child: Text(
            'Student accounts use College Code + PIN authentication. '
            'Ask your College Administrator or class mentor to issue a temporary password reset.',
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
    final boot = ref.watch(bootControllerProvider).value;

    final (portalTitle, portalSubtitle, portalIcon) = switch (widget.portalRole) {
      AuthPortalRole.superAdmin => (
          'Super Admin Sign In',
          'Platform governance, tenants & security operations',
          LucideIcons.shieldCheck,
        ),
      AuthPortalRole.collegeAdmin => (
          'College Admin Sign In',
          'Academic setup, faculty, students & examinations',
          LucideIcons.building2,
        ),
      AuthPortalRole.faculty => (
          'Faculty Portal Sign In',
          'Attendance, LMS, marks entry & OMR evaluation',
          LucideIcons.users,
        ),
      AuthPortalRole.student => (
          'Student Portal Sign In',
          'PIN sign-in for timetable, attendance & results',
          LucideIcons.graduationCap,
        ),
    };

    return Scaffold(
      backgroundColor: c.canvasBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Minimal FinScope Top Bar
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
                    'Catalyst',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.35,
                      color: c.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Wrap(
                    spacing: 8,
                    children: [
                      CleanButton(
                        label: 'Admissions',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        onPressed: () => context.push('/admissions'),
                      ),
                      CleanButton(
                        label: 'Verify Cert',
                        variant: CleanButtonVariant.outline,
                        size: CleanButtonSize.compact,
                        icon: LucideIcons.qrCode,
                        onPressed: () => context.push('/verify-certificate'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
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
                        // Clean segmented portal role switcher
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: c.surfaceMuted,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: c.borderLight),
                          ),
                          child: Row(
                            children: [
                              _RoleTabButton(
                                label: 'Student',
                                icon: LucideIcons.graduationCap,
                                isSelected:
                                    widget.portalRole == AuthPortalRole.student,
                                onTap: () => context.go('/login/student'),
                              ),
                              _RoleTabButton(
                                label: 'Faculty',
                                icon: LucideIcons.users,
                                isSelected:
                                    widget.portalRole == AuthPortalRole.faculty,
                                onTap: () => context.go('/login/faculty'),
                              ),
                              _RoleTabButton(
                                label: 'Admin',
                                icon: LucideIcons.building2,
                                isSelected: widget.portalRole ==
                                    AuthPortalRole.collegeAdmin,
                                onTap: () => context.go('/login/college-admin'),
                              ),
                              _RoleTabButton(
                                label: 'Platform',
                                icon: LucideIcons.shieldCheck,
                                isSelected: widget.portalRole ==
                                    AuthPortalRole.superAdmin,
                                onTap: () => context.go('/login/super-admin'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        CleanCard(
                          padding: const EdgeInsets.all(28),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: c.surfaceMuted,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(portalIcon,
                                          size: 18, color: c.textPrimary),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            portalTitle,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            portalSubtitle,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                const ShadDivider(),
                                const SizedBox(height: 20),
                                if (_errorMessage != null) ...[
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
                                  const SizedBox(height: 16),
                                ],
                                if (widget.portalRole ==
                                    AuthPortalRole.student) ...[
                                  CatalystTextField(
                                    controller: _collegeCodeCtrl,
                                    label: 'College Code',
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
                                    controller: _pinCtrl,
                                    label: 'Student PIN',
                                    hint: 'e.g. 21031A0599',
                                    prefixIcon: LucideIcons.idCard,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'PIN Number is required'
                                            : null,
                                  ),
                                  const SizedBox(height: 14),
                                ] else ...[
                                  CatalystTextField(
                                    controller: _emailCtrl,
                                    label: 'Email address',
                                    hint: 'name@college.edu',
                                    prefixIcon: LucideIcons.mail,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return 'Email is required';
                                      }
                                      if (!v.contains('@')) {
                                        return 'Enter a valid email address';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                ],
                                CatalystTextField(
                                  controller: _passwordCtrl,
                                  label: 'Password',
                                  prefixIcon: LucideIcons.lock,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(),
                                  validator: (v) => (v == null || v.length < 6)
                                      ? 'Password must be at least 6 characters'
                                      : null,
                                  suffixIcon: IconButton(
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
                                ),
                                const SizedBox(height: 20),
                                CleanButton(
                                  label: 'Sign in',
                                  fullWidth: true,
                                  size: CleanButtonSize.large,
                                  isLoading: _isSubmitting,
                                  onPressed: _submit,
                                ),
                                const SizedBox(height: 16),
                                const ShadDivider(),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    TextButton(
                                      onPressed: _openForgotPassword,
                                      child: const Text('Forgot password?'),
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

class _RoleTabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleTabButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Expanded(
      child: Material(
        color: isSelected ? c.surfaceWhite : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(7),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: isSelected ? Border.all(color: c.borderLight) : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: isSelected ? c.textPrimary : c.textMuted,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? c.textPrimary : c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
