import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import 'auth_controller.dart';

enum AuthPortalRole { superAdmin, schoolAdmin, faculty, student }

class DedicatedAuthScreen extends ConsumerStatefulWidget {
  const DedicatedAuthScreen({
    required this.portalRole,
    super.key,
  });

  final AuthPortalRole portalRole;

  @override
  ConsumerState<DedicatedAuthScreen> createState() =>
      _DedicatedAuthScreenState();
}

class _DedicatedAuthScreenState extends ConsumerState<DedicatedAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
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
      if (widget.portalRole == AuthPortalRole.student) {
        await controller.signInStudentPin(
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
        subtitle: 'PIN-based authentication policy',
        builder: (_) => CleanCard(
          accentBorderColor: c.accentBlue,
          padding: const EdgeInsets.all(16),
          child: Text(
            'Student accounts sign in using their college-wide PIN number and password. '
            'Please ask your School Administrator or class advisor to issue a temporary password reset.',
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
    final instName = boot?.institutionName ?? 'Catalyst University';
    final instShort = boot?.institutionShortCode ?? 'CAT';

    final (portalTitle, portalSubtitle, portalIcon, portalAccent) =
        switch (widget.portalRole) {
      AuthPortalRole.superAdmin => (
          'Chairperson / Super Admin',
          'College governance, schools, shared policies & audits',
          LucideIcons.shieldCheck,
          const Color(0xFF7C3AED),
        ),
      AuthPortalRole.schoolAdmin => (
          'School Admin Sign In',
          'School departments, faculty, students & examinations',
          LucideIcons.building2,
          c.success,
        ),
      AuthPortalRole.faculty => (
          'Faculty Portal Sign In',
          'Attendance, LMS, marks entry & OMR evaluation',
          LucideIcons.users,
          const Color(0xFF4F46E5),
        ),
      AuthPortalRole.student => (
          'Student Portal Sign In',
          'Sign in with your PIN number and password',
          LucideIcons.graduationCap,
          c.accentBlue,
        ),
    };

    return Scaffold(
      backgroundColor: c.canvasBackground,
      body: SafeArea(
        child: Column(
          children: [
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
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$instShort | ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.35,
                              color: c.textPrimary,
                            ),
                          ),
                          TextSpan(
                            text: 'Catalyst',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.35,
                              color: c.accentBlue,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      CleanButton(
                        label: 'Admissions',
                        variant: CleanButtonVariant.secondary,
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
                        // Fixed College Identity Header
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            children: [
                              CleanStatusBadge(
                                label: instShort,
                                tone: CleanStatusTone.blue,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  instName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: c.surfaceMuted,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: c.infoBorder.withValues(alpha: 0.75),
                            ),
                          ),
                          child: Row(
                            children: [
                              _RoleTabButton(
                                label: 'Student',
                                icon: LucideIcons.graduationCap,
                                accent: c.accentBlue,
                                isSelected:
                                    widget.portalRole == AuthPortalRole.student,
                                onTap: () => context.go('/login/student'),
                              ),
                              _RoleTabButton(
                                label: 'Faculty',
                                icon: LucideIcons.users,
                                accent: const Color(0xFF4F46E5),
                                isSelected:
                                    widget.portalRole == AuthPortalRole.faculty,
                                onTap: () => context.go('/login/faculty'),
                              ),
                              _RoleTabButton(
                                label: 'School',
                                icon: LucideIcons.building2,
                                accent: c.success,
                                isSelected: widget.portalRole ==
                                    AuthPortalRole.schoolAdmin,
                                onTap: () => context.go('/login/school-admin'),
                              ),
                              _RoleTabButton(
                                label: 'Principal',
                                icon: LucideIcons.shieldCheck,
                                accent: const Color(0xFF7C3AED),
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
                          accentColor: portalAccent,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: portalAccent.withValues(
                                            alpha: 0.12),
                                        borderRadius: BorderRadius.circular(9),
                                        border: Border.all(
                                          color: portalAccent.withValues(
                                              alpha: 0.28),
                                        ),
                                      ),
                                      child: Icon(portalIcon,
                                          size: 18, color: portalAccent),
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
  final Color accent;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleTabButton({
    required this.label,
    required this.icon,
    required this.accent,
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
              border: isSelected
                  ? Border.all(color: accent.withValues(alpha: 0.35))
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: isSelected ? accent : c.textMuted,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? accent : c.textSecondary,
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
