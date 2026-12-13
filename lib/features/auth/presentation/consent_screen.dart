import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/catalyst_ui.dart';
import 'auth_controller.dart';

class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _checked = false;
  bool _submitting = false;

  Future<void> _accept() async {
    if (!_checked) return;
    setState(() => _submitting = true);
    try {
      await ref.read(bootControllerProvider.notifier).acceptConsent();
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, e.toString(), tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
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
              constraints: const BoxConstraints(maxWidth: 560),
              child: CleanCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.surfaceMuted,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: c.borderLight),
                          ),
                          child: Icon(
                            LucideIcons.fileCheck,
                            size: 18,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.consentTitle,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const ShadDivider(),
                    const SizedBox(height: 16),
                    const _PrivacyCopyBlock(),
                    const SizedBox(height: 16),
                    CheckboxListTile(
                      value: _checked,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: (v) => setState(() => _checked = v ?? false),
                      title: const Text(
                        'I acknowledge and accept the Catalyst institutional data privacy terms.',
                        style: TextStyle(fontSize: 13.5),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CleanButton(
                            label: l10n.signOutAction,
                            variant: CleanButtonVariant.outline,
                            onPressed: () => ref
                                .read(bootControllerProvider.notifier)
                                .signOut(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CleanButton(
                            label: l10n.consentAcceptAction,
                            isLoading: _submitting,
                            onPressed: _checked ? _accept : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PrivacyTermsScreen extends StatelessWidget {
  const PrivacyTermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Scaffold(
      backgroundColor: c.canvasBackground,
      appBar: AppBar(title: const Text('Privacy policy & terms')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: const CleanCard(
              padding: EdgeInsets.all(28),
              child: _PrivacyCopyBlock(),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacyCopyBlock extends StatelessWidget {
  const _PrivacyCopyBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Institutional Data Isolation & Student Privacy',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          '1. Multi-tenant isolation: Your academic records, attendance, examination scores, '
          'and uploaded documents are strictly scoped to your institution and protected by '
          'database-level Row Level Security.\n\n'
          '2. Authorized access: Only designated administrators and faculty assigned to your '
          'classes can view or manage your academic records. All administrative modifications '
          'and support inspections are permanently recorded in an immutable audit log.\n\n'
          '3. AI study tools & data minimization: When enabled by your institution, AI exam '
          'preparation features process only subject syllabus topics and never transmit '
          'personal identifiers to external model providers.\n\n'
          '4. Retention & export: You may request an export or institutional deletion of '
          'academic records in accordance with your college retention policy.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
