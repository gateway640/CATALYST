import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/ui/catalyst_tokens.dart';
import '../../../core/ui/widgets/catalyst_adaptive_shell.dart';
import '../../../core/ui/widgets/catalyst_badge.dart';
import '../../../core/ui/widgets/catalyst_button.dart';
import '../../../core/ui/widgets/catalyst_card.dart';
import '../../../core/ui/widgets/catalyst_states.dart';
import '../../operations/data/operations_repository.dart';
import '../../operations/domain/operations_models.dart';

class StudentShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const StudentShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CatalystAdaptiveShell(
      selectedIndex: navigationShell.currentIndex,
      onSelectIndex: (idx) => navigationShell.goBranch(
        idx,
        initialLocation: idx == navigationShell.currentIndex,
      ),
      title: 'Catalyst Student',
      userName: 'Student',
      userRoleLabel: 'STUDENT',
      destinations: const [
        CatalystNavDestination(
          icon: LucideIcons.layoutDashboard,
          label: 'Overview',
          route: '/student',
        ),
        CatalystNavDestination(
          icon: LucideIcons.sparkles,
          label: 'AI Prep',
          route: '/student/ai-prep',
        ),
        CatalystNavDestination(
          icon: LucideIcons.receipt,
          label: 'Fees',
          route: '/student/fees',
        ),
        CatalystNavDestination(
          icon: LucideIcons.bell,
          label: 'Notices',
          route: '/student/notices',
        ),
        CatalystNavDestination(
          icon: LucideIcons.award,
          label: 'Certificates',
          route: '/student/certificates',
        ),
      ],
      body: navigationShell,
    );
  }
}

class StudentDashboardScreen extends StatelessWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 800;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Student Portal',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: CatalystSpacing.s4),
          Text(
            'Access AI exam preparation, fee dues, notices, and verified certificates.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: CatalystSpacing.s24),
          GridView.count(
            crossAxisCount: isWide ? 3 : 2,
            crossAxisSpacing: CatalystSpacing.s16,
            mainAxisSpacing: CatalystSpacing.s16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: isWide ? 1.8 : 1.4,
            children: const [
              CatalystStatMetric(
                label: 'AI Study Tutor',
                value: 'Active',
                comparison: '20 prompts/day',
              ),
              CatalystStatMetric(
                label: 'Fee Status',
                value: 'Up to date',
              ),
              CatalystStatMetric(
                label: 'Certificates',
                value: 'QR Verified',
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s24),
          Wrap(
            spacing: CatalystSpacing.s12,
            runSpacing: CatalystSpacing.s12,
            children: [
              CatalystButton(
                label: 'Open AI Exam Prep',
                icon: LucideIcons.sparkles,
                onPressed: () => context.go('/student/ai-prep'),
              ),
              CatalystButton(
                label: 'View Fee Dues',
                icon: LucideIcons.receipt,
                variant: CatalystButtonVariant.secondary,
                onPressed: () => context.go('/student/fees'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class StudentCertificatesScreen extends ConsumerStatefulWidget {
  const StudentCertificatesScreen({super.key});

  @override
  ConsumerState<StudentCertificatesScreen> createState() =>
      _StudentCertificatesScreenState();
}

class _StudentCertificatesScreenState
    extends ConsumerState<StudentCertificatesScreen> {
  List<IssuedCertificateItem> _certs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final list = await ref
          .read(operationsRepositoryProvider)
          .fetchStudentCertificates();
      setState(() => _certs = list);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Verified Certificates',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text('Official digital certificates with QR verification tokens.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          )),
                ],
              ),
              CatalystButton(
                label: 'Refresh',
                icon: LucideIcons.refreshCw,
                variant: CatalystButtonVariant.secondary,
                onPressed: _load,
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          Expanded(
            child: _isLoading
                ? const CatalystSkeletonLoader(height: 200)
                : _certs.isEmpty
                    ? const CatalystEmptyState(
                        icon: LucideIcons.award,
                        title: 'No Certificates Issued',
                        message:
                            'Certificates issued by your college will appear here.',
                      )
                    : ListView.separated(
                        itemCount: _certs.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: CatalystSpacing.s12),
                        itemBuilder: (context, index) {
                          final cert = _certs[index];
                          final name = cert.certificateTemplates?['name']
                                  as String? ??
                              'Certificate';
                          return CatalystCard(
                            child: ListTile(
                              leading: const Icon(LucideIcons.award),
                              title: Text(name),
                              subtitle: Text(
                                  'No: ${cert.certificateNumber}  •  Token: ${cert.verificationToken}'),
                              trailing: CatalystBadge(
                                label: cert.isRevoked ? 'Revoked' : 'Verified',
                                tone: cert.isRevoked
                                    ? CatalystBadgeTone.danger
                                    : CatalystBadgeTone.success,
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
