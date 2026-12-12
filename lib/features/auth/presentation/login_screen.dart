import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../../core/ui/theme_controller.dart';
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
    if (_mode == _LoginMode.studentPin) {
      await showCatalystDialog<void>(
        context: context,
        title: 'Student password reset',
        content: const Text(
          'Student accounts use College Code and PIN authentication. '
          'Ask your College Administrator or class advisor to issue a temporary password reset.',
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
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final boot = ref.watch(bootControllerProvider).value;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(CatalystSpacing.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.accent,
                              borderRadius:
                                  BorderRadius.circular(CatalystRadius.chip),
                            ),
                            child: Text(
                              'C',
                              style: TextStyle(
                                color: c.onAccent,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(width: CatalystSpacing.s8),
                          Text(
                            l10n.appTitle,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: isDark ? 'Light mode' : 'Dark mode',
                        icon: Icon(
                          isDark ? LucideIcons.sun : LucideIcons.moon,
                          size: 18,
                        ),
                        onPressed: () => ref
                            .read(themeModeProvider.notifier)
                            .toggle(brightness),
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s24),
                  if (boot?.platformAnnouncement != null &&
                      boot!.platformAnnouncement!.trim().isNotEmpty) ...[
                    CatalystCard(
                      padding: const EdgeInsets.all(CatalystSpacing.s16),
                      child: Row(
                        children: [
                          Icon(LucideIcons.megaphone, size: 16, color: c.accent),
                          const SizedBox(width: CatalystSpacing.s12),
                          Expanded(
                            child: Text(
                              boot.platformAnnouncement!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: CatalystSpacing.s16),
                  ],
                  CatalystCard(
                    padding: const EdgeInsets.all(CatalystSpacing.s24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.loginTitle,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: CatalystSpacing.s4),
                          Text(
                            'Access your institution workspace',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: CatalystSpacing.s20),
                          // Mode segmented switch
                          Container(
                            padding: const EdgeInsets.all(CatalystSpacing.s4),
                            decoration: BoxDecoration(
                              color: c.surfaceRaised,
                              borderRadius:
                                  BorderRadius.circular(CatalystRadius.control),
                              border: Border.all(color: c.borderHairline),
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
                                    selected: _mode == _LoginMode.studentPin,
                                    onTap: () => setState(() {
                                      _mode = _LoginMode.studentPin;
                                      _errorMessage = null;
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: CatalystSpacing.s20),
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
                                if (value.isEmpty || !value.contains('@')) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                            )
                          else ...[
                            CatalystTextField(
                              label: l10n.collegeCodeLabel,
                              controller: _collegeCodeCtrl,
                              hint: 'aec',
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
                              label: l10n.pinLabel,
                              controller: _pinCtrl,
                              hint: '21CS101',
                              prefixIcon: LucideIcons.idCard,
                              textInputAction: TextInputAction.next,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Enter your student PIN'
                                  : null,
                            ),
                          ],
                          const SizedBox(height: CatalystSpacing.s16),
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
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                            validator: (v) => (v == null || v.length < 6)
                                ? 'Password must be at least 6 characters'
                                : null,
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: CatalystSpacing.s12),
                            Container(
                              padding: const EdgeInsets.all(CatalystSpacing.s12),
                              decoration: BoxDecoration(
                                color: c.danger.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(
                                  CatalystRadius.control,
                                ),
                                border: Border.all(
                                  color: c.danger.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(fontSize: 13, color: c.danger),
                              ),
                            ),
                          ],
                          const SizedBox(height: CatalystSpacing.s20),
                          CatalystButton(
                            label: l10n.signInAction,
                            fullWidth: true,
                            size: CatalystButtonSize.prominent,
                            isLoading: _isSubmitting,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: CatalystSpacing.s12),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: CatalystSpacing.s8,
                            runSpacing: CatalystSpacing.s4,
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
    final c = context.colors;
    return Material(
      color: selected ? c.surfaceCard : Colors.transparent,
      borderRadius: BorderRadius.circular(CatalystRadius.chip),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CatalystRadius.chip),
        child: Container(
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CatalystRadius.chip),
            border: selected ? Border.all(color: c.borderHairline) : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              color: selected ? c.textPrimary : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
