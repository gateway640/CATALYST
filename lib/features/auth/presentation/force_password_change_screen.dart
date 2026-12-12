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
    final c = context.colors;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(CatalystSpacing.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: CatalystCard(
                padding: const EdgeInsets.all(CatalystSpacing.s24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.shieldCheck, size: 28, color: c.accent),
                      const SizedBox(height: CatalystSpacing.s16),
                      Text(
                        l10n.changePasswordTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: CatalystSpacing.s8),
                      Text(
                        l10n.changePasswordSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: CatalystSpacing.s20),
                      CatalystTextField(
                        label: l10n.newPasswordLabel,
                        controller: _newPassCtrl,
                        obscureText: _obscure,
                        prefixIcon: LucideIcons.lock,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
                            size: 16,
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
                      const SizedBox(height: CatalystSpacing.s16),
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
                        const SizedBox(height: CatalystSpacing.s12),
                        Text(
                          _error!,
                          style: TextStyle(fontSize: 13, color: c.danger),
                        ),
                      ],
                      const SizedBox(height: CatalystSpacing.s20),
                      CatalystButton(
                        label: l10n.updatePasswordAction,
                        fullWidth: true,
                        isLoading: _isSaving,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: CatalystSpacing.s8),
                      CatalystButton(
                        label: l10n.signOutAction,
                        variant: CatalystButtonVariant.ghost,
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
