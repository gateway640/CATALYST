import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../../core/ui/theme_controller.dart';
import 'auth_controller.dart';

enum AuthPortalRole { superAdmin, collegeAdmin, faculty, student }

class DedicatedAuthScreen extends ConsumerStatefulWidget {
  final AuthPortalRole portalRole;
  final bool isSignUp;

  const DedicatedAuthScreen({
    super.key,
    required this.portalRole,
    this.isSignUp = false,
  });

  @override
  ConsumerState<DedicatedAuthScreen> createState() => _DedicatedAuthScreenState();
}

class _DedicatedAuthScreenState extends ConsumerState<DedicatedAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _collegeCodeCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _fullNameCtrl = TextEditingController();
  final _collegeNameCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _collegeCodeCtrl.dispose();
    _pinCtrl.dispose();
    _fullNameCtrl.dispose();
    _collegeNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final controller = ref.read(bootControllerProvider.notifier);

      if (widget.isSignUp) {
        if (widget.portalRole == AuthPortalRole.superAdmin) {
          // Super Admin registration demo/setup request
          setState(() {
            _successMessage =
                'Super Admin account request submitted. Check server configuration for activation.';
          });
        } else if (widget.portalRole == AuthPortalRole.collegeAdmin) {
          // Institution self-registration request
          setState(() {
            _successMessage =
                'Registration received! Platform Super Admin will review "${_collegeNameCtrl.text}" shortly.';
          });
        }
      } else {
        // Sign-In Flow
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (portalTitle, portalSubtitle, portalIcon, accentColor) = switch (widget.portalRole) {
      AuthPortalRole.superAdmin => (
          'Super Admin Portal',
          'Platform Governance & Multi-Tenant Management',
          LucideIcons.shieldCheck,
          Colors.indigo,
        ),
      AuthPortalRole.collegeAdmin => (
          'College Admin Portal',
          'Manage Academic Structure, Faculty & Students',
          LucideIcons.building2,
          Colors.blue,
        ),
      AuthPortalRole.faculty => (
          'Faculty Portal',
          'Classroom Attendance, Exams & Teaching Workspace',
          LucideIcons.users,
          Colors.teal,
        ),
      AuthPortalRole.student => (
          'Student Portal',
          'PIN Authentication, AI Prep & Academic Records',
          LucideIcons.graduationCap,
          Colors.amber,
        ),
    };

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(CatalystSpacing.s24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Logo & Theme Switcher
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: accentColor,
                            borderRadius: BorderRadius.circular(CatalystRadius.control),
                          ),
                          child: Icon(portalIcon, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: CatalystSpacing.s12),
                        Text(
                          'Catalyst',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(
                        isDark ? LucideIcons.sun : LucideIcons.moon,
                        size: 20,
                      ),
                      onPressed: () => ref
                          .read(themeModeProvider.notifier)
                          .toggle(theme.brightness),
                    ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s24),

                // Role Navigation Switcher Tabs
                Card(
                  elevation: 0,
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(CatalystRadius.card),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(CatalystSpacing.s4),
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
                          label: 'College Admin',
                          icon: LucideIcons.building2,
                          isSelected: widget.portalRole == AuthPortalRole.collegeAdmin,
                          onTap: () => context.go('/login/college-admin'),
                        ),
                        _RoleTabButton(
                          label: 'Super Admin',
                          icon: LucideIcons.shieldCheck,
                          isSelected: widget.portalRole == AuthPortalRole.superAdmin,
                          onTap: () => context.go('/login/super-admin'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: CatalystSpacing.s24),

                // Main Form Card
                CatalystCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.isSignUp ? 'Create $portalTitle Account' : portalTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: CatalystSpacing.s4),
                        Text(
                          portalSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: CatalystSpacing.s20),

                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(CatalystSpacing.s12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(CatalystRadius.control),
                            ),
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(color: theme.colorScheme.onErrorContainer),
                            ),
                          ),
                          const SizedBox(height: CatalystSpacing.s16),
                        ],

                        if (_successMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(CatalystSpacing.s12),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(CatalystRadius.control),
                              border: Border.all(color: Colors.green),
                            ),
                            child: Text(
                              _successMessage!,
                              style: const TextStyle(color: Colors.green),
                            ),
                          ),
                          const SizedBox(height: CatalystSpacing.s16),
                        ],

                        // Sign-Up Specific Fields
                        if (widget.isSignUp) ...[
                          CatalystTextField(
                            controller: _fullNameCtrl,
                            label: 'Full Name',
                            hint: 'Dr. Jane Doe',
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Full Name is required'
                                : null,
                          ),
                          const SizedBox(height: CatalystSpacing.s16),
                          if (widget.portalRole == AuthPortalRole.collegeAdmin) ...[
                            CatalystTextField(
                              controller: _collegeNameCtrl,
                              label: 'College / University Name',
                              hint: 'Stanford Institute of Technology',
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'College Name is required'
                                  : null,
                            ),
                            const SizedBox(height: CatalystSpacing.s16),
                          ],
                        ],

                        // Student PIN Mode vs Staff Email Mode
                        if (widget.portalRole == AuthPortalRole.student && !widget.isSignUp) ...[
                          CatalystTextField(
                            controller: _collegeCodeCtrl,
                            label: 'College Code',
                            hint: 'e.g. STANFORD',
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'College Code is required'
                                : null,
                          ),
                          const SizedBox(height: CatalystSpacing.s16),
                          CatalystTextField(
                            controller: _pinCtrl,
                            label: 'Student PIN / Roll Number',
                            hint: 'e.g. 21031A0501',
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'PIN Number is required'
                                : null,
                          ),
                          const SizedBox(height: CatalystSpacing.s16),
                        ] else ...[
                          CatalystTextField(
                            controller: _emailCtrl,
                            label: 'Email address',
                            hint: 'admin@college.edu',
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Email is required';
                              if (!v.contains('@')) return 'Enter a valid email address';
                              return null;
                            },
                          ),
                          const SizedBox(height: CatalystSpacing.s16),
                        ],

                        // Password Field
                        CatalystTextField(
                          controller: _passwordCtrl,
                          label: 'Password',
                          obscureText: _obscurePassword,
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Password must be at least 6 characters'
                              : null,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
                              size: 18,
                            ),
                            onPressed: () =>
                                setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        const SizedBox(height: CatalystSpacing.s24),

                        CatalystButton(
                          label: widget.isSignUp ? 'Submit Registration' : 'Sign in',
                          isLoading: _isSubmitting,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: CatalystSpacing.s16),

                        // Secondary Actions & Links
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (!widget.isSignUp && widget.portalRole == AuthPortalRole.collegeAdmin)
                              TextButton(
                                onPressed: () => context.go('/signup/college-admin'),
                                child: const Text('Register College'),
                              ),
                            if (widget.isSignUp)
                              TextButton(
                                onPressed: () => context.go('/login/college-admin'),
                                child: const Text('Back to Sign in'),
                              ),
                            if (!widget.isSignUp)
                              TextButton(
                                onPressed: () {
                                  CatalystToast.show(
                                    context,
                                    'Contact your College Administrator to reset credentials.',
                                  );
                                },
                                child: const Text('Forgot password?'),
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
    final theme = Theme.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: CatalystSpacing.s8),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(CatalystRadius.control),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ]
                : [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
