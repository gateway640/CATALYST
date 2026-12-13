import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/catalyst_ui.dart';
import 'auth_controller.dart';

class ForcePasswordChangeScreen extends ConsumerStatefulWidget {
  const ForcePasswordChangeScreen({super.key});

  @override
  ConsumerState<ForcePasswordChangeScreen> createState() =>
      _ForcePasswordChangeScreenState();
}

class _ForcePasswordChangeScreenState
    extends ConsumerState<ForcePasswordChangeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscure = true;
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await ref
          .read(bootControllerProvider.notifier)
          .completeForcedPasswordChange(_newPassCtrl.text);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.clean;

    return Scaffold(
      backgroundColor: c.canvasBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: CleanCard(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.surfaceMuted,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: c.borderLight),
                          ),
                          child: Icon(
                            LucideIcons.shieldCheck,
                            size: 20,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.changePasswordTitle,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.changePasswordSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      const ShadDivider(),
                      const SizedBox(height: 20),
                      CatalystTextField(
                        label: l10n.newPasswordLabel,
                        controller: _newPassCtrl,
                        obscureText: _obscure,
                        prefixIcon: LucideIcons.lock,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
                            size: 16,
                            color: c.textMuted,
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                        validator: (v) {
                          final value = v ?? '';
                          if (value.length < 8) {
                            return 'Use at least 8 characters';
                          }
                          if (!RegExp(r'[A-Z]').hasMatch(value) ||
                              !RegExp(r'[a-z]').hasMatch(value) ||
                              !RegExp(r'[0-9]').hasMatch(value)) {
                            return 'Include uppercase, lowercase, and a digit';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      CatalystTextField(
                        label: l10n.confirmPasswordLabel,
                        controller: _confirmPassCtrl,
                        obscureText: _obscure,
                        prefixIcon: LucideIcons.lock,
                        validator: (v) => v != _newPassCtrl.text
                            ? 'Passwords do not match'
                            : null,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: c.destructiveBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: c.destructiveBorder),
                          ),
                          child: Text(
                            _error!,
                            style: TextStyle(fontSize: 13, color: c.destructive),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      CleanButton(
                        label: l10n.updatePasswordAction,
                        fullWidth: true,
                        size: CleanButtonSize.large,
                        isLoading: _isSaving,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 8),
                      CleanButton(
                        label: l10n.signOutAction,
                        variant: CleanButtonVariant.ghost,
                        fullWidth: true,
                        onPressed: () =>
                            ref.read(bootControllerProvider.notifier).signOut(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
