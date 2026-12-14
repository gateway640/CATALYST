import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import 'auth_controller.dart';

class BootstrapScreen extends ConsumerStatefulWidget {
  const BootstrapScreen({super.key});

  @override
  ConsumerState<BootstrapScreen> createState() => _BootstrapScreenState();
}

class _BootstrapScreenState extends ConsumerState<BootstrapScreen> {
  final _formKey = GlobalKey<FormState>();
  final _institutionCtrl = TextEditingController();
  final _shortCodeCtrl = TextEditingController();
  final _pinLengthCtrl = TextEditingController(text: '10');
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _submitting = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _institutionCtrl.dispose();
    _shortCodeCtrl.dispose();
    _pinLengthCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(bootControllerProvider.notifier).bootstrapSuperAdmin(
            institutionName: _institutionCtrl.text,
            shortCode: _shortCodeCtrl.text,
            pinLength: int.tryParse(_pinLengthCtrl.text.trim()) ?? 10,
            adminName: _nameCtrl.text,
            adminEmail: _emailCtrl.text,
            password: _passwordCtrl.text,
          );
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Scaffold(
      backgroundColor: c.canvasBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: CleanCard(
                padding: const EdgeInsets.all(28),
                accentColor: c.accentBlue,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              LucideIcons.shieldCheck,
                              size: 20,
                              color: c.primaryForeground,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Initial Institution Setup',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Configure your college branding and create the first Super Admin (Chairperson / Principal).',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const ShadDivider(),
                      const SizedBox(height: 20),
                      if (_error != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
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
                        const SizedBox(height: 16),
                      ],
                      CatalystTextField(
                        controller: _institutionCtrl,
                        label: 'College / University Name',
                        hint: 'e.g. Godavari Global University',
                        prefixIcon: LucideIcons.landmark,
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Enter institution name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      CleanResponsiveRow(
                        breakpoint: 480,
                        flexes: const [2, 1],
                        children: [
                          CatalystTextField(
                            controller: _shortCodeCtrl,
                            label: 'Short Code',
                            hint: 'GGU',
                            validator: (v) {
                              final clean = v?.trim() ?? '';
                              if (!RegExp(r'^[a-zA-Z0-9]{2,12}$')
                                  .hasMatch(clean)) {
                                return '2–12 alphanumeric chars';
                              }
                              return null;
                            },
                          ),
                          CatalystTextField(
                            controller: _pinLengthCtrl,
                            label: 'PIN Length',
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              final n = int.tryParse(v?.trim() ?? '');
                              if (n == null || n < 4 || n > 16) {
                                return '4–16 digits';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'CHAIRPERSON / SUPER ADMIN',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: c.textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      CatalystTextField(
                        controller: _nameCtrl,
                        label: 'Full Name',
                        prefixIcon: LucideIcons.userCheck,
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Full name is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      CatalystTextField(
                        controller: _emailCtrl,
                        label: 'Official Email',
                        prefixIcon: LucideIcons.mail,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) =>
                            (v == null || !v.contains('@'))
                                ? 'Valid email required'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      CatalystTextField(
                        controller: _passwordCtrl,
                        label: 'Password (min 8 chars)',
                        prefixIcon: LucideIcons.lock,
                        obscureText: _obscure,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
                            size: 16,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                        validator: (v) => (v == null || v.length < 8)
                            ? 'Minimum 8 characters required'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      CleanButton(
                        label: 'Initialize Institution & Sign In',
                        fullWidth: true,
                        variant: CleanButtonVariant.success,
                        icon: LucideIcons.circleCheckBig,
                        size: CleanButtonSize.large,
                        isLoading: _submitting,
                        onPressed: _submit,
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
