import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/ui/catalyst_tokens.dart';
import '../../../core/ui/widgets/catalyst_badge.dart';
import '../../../core/ui/widgets/catalyst_button.dart';
import '../../../core/ui/widgets/catalyst_card.dart';
import '../../../core/ui/widgets/catalyst_states.dart';
import '../data/operations_repository.dart';
import '../domain/operations_models.dart';

class StudentFeesScreen extends ConsumerStatefulWidget {
  const StudentFeesScreen({super.key});

  @override
  ConsumerState<StudentFeesScreen> createState() => _StudentFeesScreenState();
}

class _StudentFeesScreenState extends ConsumerState<StudentFeesScreen> {
  List<FeeAllocationItem> _dues = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDues();
  }

  Future<void> _loadDues() async {
    setState(() => _isLoading = true);
    try {
      final list = await ref.read(operationsRepositoryProvider).fetchStudentFeeAllocations();
      setState(() => _dues = list);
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
                  Text('Fee Dues & Payments', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text('View assigned fee structures, balances, and official receipts.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          )),
                ],
              ),
              CatalystButton(
                label: 'Refresh',
                icon: LucideIcons.refreshCw,
                variant: CatalystButtonVariant.secondary,
                onPressed: _loadDues,
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          Expanded(
            child: _isLoading
                ? const CatalystSkeletonLoader(height: 200)
                : _dues.isEmpty
                    ? const CatalystEmptyState(
                        icon: LucideIcons.receipt,
                        title: 'No Pending Dues',
                        message: 'All your academic fee records are clear.',
                      )
                    : ListView.separated(
                        itemCount: _dues.length,
                        separatorBuilder: (_, _) => const SizedBox(height: CatalystSpacing.s12),
                        itemBuilder: (context, index) {
                          final item = _dues[index];
                          final structureName = item.feeStructures?['name'] as String? ?? 'Academic Fee';
                          final balance = item.assignedAmount - item.paidAmount;
                          return CatalystCard(
                            child: Padding(
                              padding: const EdgeInsets.all(CatalystSpacing.s16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(structureName, style: Theme.of(context).textTheme.titleMedium),
                                      const SizedBox(height: 4),
                                      Text('Total: ₹${item.assignedAmount}  •  Paid: ₹${item.paidAmount}'),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      CatalystBadge(
                                        label: item.status.toUpperCase(),
                                        tone: item.status == 'paid'
                                            ? CatalystBadgeTone.success
                                            : CatalystBadgeTone.warning,
                                      ),
                                      const SizedBox(height: 4),
                                      if (balance > 0)
                                        Text('Due: ₹$balance',
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                                    ],
                                  ),
                                ],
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

class AnnouncementsScreen extends ConsumerStatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  ConsumerState<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends ConsumerState<AnnouncementsScreen> {
  List<AnnouncementItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      // In production, collegeId is read from current user profile
      final list = await ref.read(operationsRepositoryProvider).fetchAnnouncements('');
      setState(() => _items = list);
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
                  Text('Announcements & Notices', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text('Official college broadcasts, circulars, and urgent notices.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                : _items.isEmpty
                    ? const CatalystEmptyState(
                        icon: LucideIcons.bell,
                        title: 'No Announcements',
                        message: 'There are no active notices at this time.',
                      )
                    : ListView.separated(
                        itemCount: _items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: CatalystSpacing.s12),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          return CatalystCard(
                            child: ListTile(
                              leading: Icon(
                                item.priority == 'urgent' ? LucideIcons.triangleAlert : LucideIcons.info,
                                color: item.priority == 'urgent' ? Colors.red : null,
                              ),
                              title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(item.body),
                              trailing: CatalystBadge(
                                label: item.priority.toUpperCase(),
                                tone: item.priority == 'urgent'
                                    ? CatalystBadgeTone.danger
                                    : CatalystBadgeTone.neutral,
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
