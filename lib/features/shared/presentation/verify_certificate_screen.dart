import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../data/shared_repository.dart';

class VerifyCertificateScreen extends ConsumerStatefulWidget {
  const VerifyCertificateScreen({this.initialToken, super.key});

  final String? initialToken;

  @override
  ConsumerState<VerifyCertificateScreen> createState() =>
      _VerifyCertificateScreenState();
}

class _VerifyCertificateScreenState
    extends ConsumerState<VerifyCertificateScreen> {
  late final TextEditingController _tokenCtrl;
  bool _loading = false;
  Map<String, dynamic>? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tokenCtrl = TextEditingController(text: widget.initialToken ?? '');
    if (widget.initialToken != null && widget.initialToken!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _verify());
    }
  }

  @override
  void dispose() {
    _tokenCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final q = _tokenCtrl.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final res = await ref.read(sharedRepositoryProvider).verifyCertificate(q);
      if (mounted) setState(() => _result = res);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Certificate Verification'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/login/student'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(CatalystSpacing.s24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: CatalystCard(
              padding: const EdgeInsets.all(CatalystSpacing.s24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(LucideIcons.shieldCheck, size: 24, color: c.accent),
                      const SizedBox(width: CatalystSpacing.s12),
                      Expanded(
                        child: Text(
                          'Verify Institutional Certificate',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CatalystSpacing.s8),
                  Text(
                    'Enter the Certificate Serial Number (e.g., CERT-2026-...) or QR verification token.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s16),
                  Row(
                    children: [
                      Expanded(
                        child: CatalystTextField(
                          label: 'Serial or Verification Token',
                          controller: _tokenCtrl,
                          hint: 'CERT-2026-XXXXXX',
                          onFieldSubmitted: (_) => _verify(),
                        ),
                      ),
                      const SizedBox(width: CatalystSpacing.s12),
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: CatalystButton(
                          label: 'Verify',
                          isLoading: _loading,
                          onPressed: _verify,
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: CatalystSpacing.s16),
                    Text(_error!, style: TextStyle(color: c.danger)),
                  ],
                  if (_result != null) ...[
                    const SizedBox(height: CatalystSpacing.s20),
                    _VerificationResultCard(data: _result!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VerificationResultCard extends StatelessWidget {
  const _VerificationResultCard({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final found = data['found'] == true;
    final valid = data['valid'] == true;
    final isRevoked = data['is_revoked'] == true;

    if (!found) {
      return Container(
        padding: const EdgeInsets.all(CatalystSpacing.s16),
        decoration: BoxDecoration(
          color: c.danger.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(CatalystRadius.control),
          border: Border.all(color: c.danger.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.circleX, color: c.danger),
            const SizedBox(width: CatalystSpacing.s12),
            const Expanded(
              child: Text(
                'No matching certificate was found for this serial or token.',
              ),
            ),
          ],
        ),
      );
    }

    final color = valid ? c.success : c.danger;
    return Container(
      padding: const EdgeInsets.all(CatalystSpacing.s16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(CatalystRadius.control),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                valid ? LucideIcons.badgeCheck : LucideIcons.triangleAlert,
                color: color,
              ),
              const SizedBox(width: CatalystSpacing.s8),
              CatalystBadge(
                label: isRevoked ? 'REVOKED' : 'AUTHENTIC CERTIFICATE',
                tone: valid
                    ? CatalystBadgeTone.success
                    : CatalystBadgeTone.danger,
              ),
            ],
          ),
          const Divider(height: 20),
          _kv(context, 'Certificate', data['template_name']?.toString() ?? '-'),
          _kv(context, 'Serial No', data['certificate_number']?.toString() ?? '-'),
          _kv(context, 'Issued To', '${data['student_name']} (${data['pin_number']})'),
          _kv(context, 'Institution', data['college_name']?.toString() ?? '-'),
          _kv(context, 'Issue Date', data['issue_date']?.toString() ?? '-'),
        ],
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(k, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(v, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
