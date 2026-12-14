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
    final c = context.clean;
    return Scaffold(
      backgroundColor: c.canvasBackground,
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
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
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
                          LucideIcons.shieldCheck,
                          size: 18,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verify Institutional Certificate',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              'Enter serial number or QR verification token',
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
                  LayoutBuilder(
                    builder: (_, box) {
                      final wide = box.maxWidth >= 420;
                      final field = CatalystTextField(
                        label: 'Serial or Verification Token',
                        controller: _tokenCtrl,
                        hint: 'CERT-2026-XXXXXX',
                        onFieldSubmitted: (_) => _verify(),
                      );
                      final btn = CleanButton(
                        label: 'Verify',
                        isLoading: _loading,
                        onPressed: _verify,
                      );
                      if (!wide) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            field,
                            const SizedBox(height: 12),
                            btn,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(child: field),
                          const SizedBox(width: 12),
                          btn,
                        ],
                      );
                    },
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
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
                  ],
                  if (_result != null) ...[
                    const SizedBox(height: 20),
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
    final c = context.clean;
    final found = data['found'] == true;
    final valid = data['valid'] == true;
    final isRevoked = data['is_revoked'] == true;

    if (!found) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.destructiveBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.destructiveBorder),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.circleX, size: 18, color: c.destructive),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'No matching certificate was found for this serial or token.',
                style: TextStyle(fontSize: 13.5),
              ),
            ),
          ],
        ),
      );
    }

    final bg = valid ? c.successBg : c.destructiveBg;
    final border = valid ? c.successBorder : c.destructiveBorder;
    final fg = valid ? c.success : c.destructive;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                valid ? LucideIcons.badgeCheck : LucideIcons.triangleAlert,
                size: 18,
                color: fg,
              ),
              const SizedBox(width: 8),
              CleanStatusBadge(
                label: isRevoked ? 'REVOKED' : 'AUTHENTIC CERTIFICATE',
                tone: valid
                    ? CleanStatusTone.success
                    : CleanStatusTone.danger,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: border),
          const SizedBox(height: 12),
          _kv(context, 'Certificate', data['template_name']?.toString() ?? '-'),
          _kv(
              context, 'Serial No', data['certificate_number']?.toString() ?? '-'),
          _kv(
              context, 'Issued To', '${data['student_name']} (${data['pin_number']})'),
          _kv(
            context,
            'Institution',
            data['institution_name']?.toString() ??
                data['college_name']?.toString() ??
                '-',
          ),
          if (data['school_name'] != null)
            _kv(context, 'School', data['school_name'].toString()),
          _kv(context, 'Issue Date', data['issue_date']?.toString() ?? '-'),
        ],
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(k, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              v,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
