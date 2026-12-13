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
    if (widget.portalRole == AuthPortalRole.student) {
      await showCatalystDialog<void>(
        context: context,
        title: 'Student password reset',
        content: const Text(
          'Student accounts use College Code + PIN authentication. '
          'Ask your College Administrator or class mentor to issue a temporary password reset.',
        ),
        actions: [
          CatalystButton(
            label: 'Close',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
      return;
    }

    final resetCtrl = TextEditingController(text: _emailCtrl.text);
    final resetFormKey = GlobalKey<FormState>();
    var sending = false;

    await showCatalystDialog<void>(
      context: context,
      title: 'Reset staff password',
      content: StatefulBuilder(
        builder: (ctx, setDialogState) => Form(
          key: resetFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Enter your institutional email address to receive a password reset link.',
              ),
              const SizedBox(height: CatalystSpacing.s16),
              CatalystTextField(
                label: 'Email address',
                controller: resetCtrl,
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
              ),
              const SizedBox(height: CatalystSpacing.s16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CatalystButton(
                    label: 'Cancel',
                    variant: CatalystButtonVariant.ghost,
                    onPressed: sending ? null : () => Navigator.of(ctx).pop(),
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  CatalystButton(
                    label: 'Send link',
                    isLoading: sending,
                    onPressed: () async {
                      if (!(resetFormKey.currentState?.validate() ?? false)) {
                        return;
                      }
                      setDialogState(() => sending = true);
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
                        setDialogState(() => sending = false);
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
            ],
          ),
        ),
      ),
    );
    resetCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.colors;
    final boot = ref.watch(bootControllerProvider).value;

    final (portalTitle, portalSubtitle, portalIcon) = switch (widget.portalRole) {
      AuthPortalRole.superAdmin => (
          'Super Admin Portal',
          'Platform Governance & Multi-Tenant Operations',
          LucideIcons.shieldCheck,
        ),
      AuthPortalRole.collegeAdmin => (
          'College Admin Portal',
          'Academic Structure, People & Examinations',
          LucideIcons.building2,
        ),
      AuthPortalRole.faculty => (
          'Faculty Portal',
          'Attendance, Marks, OMR Scanning & Quizzes',
          LucideIcons.users,
        ),
      AuthPortalRole.student => (
          'Student Portal',
          'PIN Sign-In for Attendance, Results & Study Tools',
          LucideIcons.graduationCap,
        ),
    };

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(CatalystSpacing.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: c.accent,
                              borderRadius:
                                  BorderRadius.circular(CatalystRadius.control),
                            ),
                            child: Icon(portalIcon, color: c.onAccent, size: 18),
                          ),
                          const SizedBox(width: CatalystSpacing.s12),
                          Text(
                            'Catalyst',
                            style: theme.textTheme.headlineMedium,
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () => context.push('/verify-certificate'),
                        icon: const Icon(LucideIcons.qrCode, size: 16),
                        label: const Text('Verify Cert'),
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s20),
                  if (boot?.platformAnnouncement != null &&
                      boot!.platformAnnouncement!.trim().isNotEmpty) ...[
                    CatalystCard(
                      padding: const EdgeInsets.all(CatalystSpacing.s12),
                      child: Row(
                        children: [
                          Icon(LucideIcons.megaphone, size: 16, color: c.accent),
                          const SizedBox(width: CatalystSpacing.s8),
                          Expanded(
                            child: Text(
                              boot.platformAnnouncement!,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: CatalystSpacing.s16),
                  ],
                  Container(
                    padding: const EdgeInsets.all(CatalystSpacing.s4),
                    decoration: BoxDecoration(
                      color: c.surfaceRaised,
                      borderRadius: BorderRadius.circular(CatalystRadius.card),
                      border: Border.all(color: c.borderHairline),
                    ),
                    child: Row(
                      children: [
                        _RoleTabButton(
                          label: 'Student',
                          icon: LucideIcons.graduationCap,
                          isSelected: widget.portalRole == AuthPortalRole.student,
                          onTap: () => context.go('/login/student'),
                        ),
                        _RoleTabButton(
                          label: 'Faculty',
                          icon: LucideIcons.users,
                          isSelected: widget.portalRole == AuthPortalRole.faculty,
                          onTap: () => context.go('/login/faculty'),
                        ),
                        _RoleTabButton(
                          label: 'Admin',
                          icon: LucideIcons.building2,
                          isSelected:
                              widget.portalRole == AuthPortalRole.collegeAdmin,
                          onTap: () => context.go('/login/college-admin'),
                        ),
                        _RoleTabButton(
                          label: 'Platform',
                          icon: LucideIcons.shieldCheck,
                          isSelected:
                              widget.portalRole == AuthPortalRole.superAdmin,
                          onTap: () => context.go('/login/super-admin'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: CatalystSpacing.s20),
                  CatalystCard(
                    padding: const EdgeInsets.all(CatalystSpacing.s24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(portalTitle, style: theme.textTheme.headlineMedium),
                          const SizedBox(height: CatalystSpacing.s4),
                          Text(portalSubtitle, style: theme.textTheme.bodyMedium),
                          const SizedBox(height: CatalystSpacing.s20),
                          if (_errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.all(CatalystSpacing.s12),
                              decoration: BoxDecoration(
                                color: c.danger.withValues(alpha: 0.12),
                                borderRadius:
                                    BorderRadius.circular(CatalystRadius.control),
                                border: Border.all(
                                    color: c.danger.withValues(alpha: 0.35)),
                              ),
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(fontSize: 13, color: c.danger),
                              ),
                            ),
                            const SizedBox(height: CatalystSpacing.s16),
                          ],
                          if (widget.portalRole == AuthPortalRole.student) ...[
                            CatalystTextField(
                              controller: _collegeCodeCtrl,
                              label: 'College Code',
                              hint: 'e.g. ggurpu',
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
                            const SizedBox(height: CatalystSpacing.s16),
                            CatalystTextField(
                              controller: _pinCtrl,
                              label: 'Student PIN',
                              hint: 'e.g. 21031A0599',
                              prefixIcon: LucideIcons.idCard,
                              textInputAction: TextInputAction.next,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'PIN Number is required'
                                  : null,
                            ),
                            const SizedBox(height: CatalystSpacing.s16),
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
                            const SizedBox(height: CatalystSpacing.s16),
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
                              ),
                              onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          const SizedBox(height: CatalystSpacing.s20),
                          CatalystButton(
                            label: 'Sign in',
                            fullWidth: true,
                            size: CatalystButtonSize.prominent,
                            isLoading: _isSubmitting,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: CatalystSpacing.s12),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              TextButton(
                                onPressed: _openForgotPassword,
                                child: const Text('Forgot password?'),
                              ),
                              TextButton(
                                onPressed: () => context.push('/admissions'),
                                child: const Text('Apply / Admission Status'),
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
    final c = context.colors;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CatalystRadius.control),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: CatalystSpacing.s8),
          decoration: BoxDecoration(
            color: isSelected ? c.surfaceCard : Colors.transparent,
            borderRadius: BorderRadius.circular(CatalystRadius.control),
            border: isSelected ? Border.all(color: c.borderHairline) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? c.accent : c.textMuted,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  color: isSelected ? c.textPrimary : c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
