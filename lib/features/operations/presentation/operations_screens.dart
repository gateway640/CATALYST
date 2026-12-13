import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/services/pdf_generator_service.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../shared/presentation/announcements_screen.dart';
import '../data/operations_repository.dart';
import '../domain/operations_models.dart';

/// Combined Student Hub for Fee Ledger, Official Receipts & QR Certificates.
class StudentOperationsHubScreen extends StatefulWidget {
  const StudentOperationsHubScreen({
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final int initialTab;
  final bool standaloneSection;

  @override
  State<StudentOperationsHubScreen> createState() =>
      _StudentOperationsHubScreenState();
}

class _StudentOperationsHubScreenState extends State<StudentOperationsHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      StudentFeesScreen(),
      StudentCertificatesScreen(),
    ];
    if (widget.standaloneSection) {
      return pages[widget.initialTab.clamp(0, pages.length - 1)];
    }

    return Column(
      children: [
        TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Fees & Receipts'),
            Tab(text: 'My Certificates'),
          ],
        ),
        const Divider(height: 1),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: pages,
          ),
        ),
      ],
    );
  }
}

class StudentFeesScreen extends ConsumerStatefulWidget {
  const StudentFeesScreen({super.key});

  @override
  ConsumerState<StudentFeesScreen> createState() => _StudentFeesScreenState();
}

class _StudentFeesScreenState extends ConsumerState<StudentFeesScreen> {
  List<FeeAllocationItem> _allocations = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref
          .read(operationsRepositoryProvider)
          .fetchStudentFeeAllocations();
      if (mounted) setState(() => _allocations = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _viewPaymentsAndReceipt(FeeAllocationItem a) async {
    final payments = await ref
        .read(operationsRepositoryProvider)
        .fetchPaymentsForAllocation(a.id);
    final student =
        await ref.read(academicRepositoryProvider).fetchCurrentStudentRecord();
    final college = ref.read(collegeProfileProvider).value;
    final boot = ref.read(bootControllerProvider).value;
    if (!mounted) return;

    await showCatalystDialog<void>(
      context: context,
      maxWidth: 640,
      title: 'Fee Receipts — ${a.feeStructures?['name'] ?? 'Term Fee'}',
      content: payments.isEmpty
          ? const Text('No payments recorded against this allocation yet.')
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: payments
                  .map((p) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: CatalystSpacing.s8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${p.receiptNumber} | INR ${p.amountPaid.toStringAsFixed(0)} (${p.paymentMode})',
                              ),
                            ),
                            Wrap(
                              spacing: CatalystSpacing.s8,
                              children: [
                                CatalystButton(
                                  label: 'PDF Receipt',
                                  variant: CatalystButtonVariant.secondary,
                                  size: CatalystButtonSize.compact,
                                  icon: LucideIcons.fileText,
                                  onPressed: () async {
                                    final bytes = await CatalystPdfService
                                        .buildFeeReceiptPdf(
                                      collegeName: college?['name']?.toString() ??
                                          'Catalyst Institution',
                                      collegeAddress:
                                          college?['address']?.toString(),
                                      receiptNumber: p.receiptNumber,
                                      paymentDate: p.paymentDate
                                          .toIso8601String()
                                          .split('T')
                                          .first,
                                      studentName:
                                          boot?.fullName ?? 'Student',
                                      pinNumber:
                                          student?.pinNumber ?? 'STUDENT',
                                      feeName: a.feeStructures?['name']
                                              ?.toString() ??
                                          'Term Fee',
                                      assignedAmount: a.assignedAmount,
                                      discountAmount: a.discountAmount,
                                      amountPaid: p.amountPaid,
                                      totalPaid: a.paidAmount,
                                      paymentMode: p.paymentMode,
                                      transactionRef: p.transactionRef,
                                    );
                                    await CatalystPdfService.shareOrPrintPdf(
                                      bytes: bytes,
                                      filename: 'Receipt_${p.receiptNumber}.pdf',
                                    );
                                  },
                                ),
                                CatalystButton(
                                  label: 'Details',
                                  variant: CatalystButtonVariant.ghost,
                                  size: CatalystButtonSize.compact,
                                  onPressed: () async {
                                    final data = await ref
                                        .read(operationsRepositoryProvider)
                                        .generateReceiptHtml(p.id);
                                    if (!mounted) return;
                                    await showCatalystDialog<void>(
                                      context: context,
                                      title:
                                          'Verified Receipt — ${data['receipt_number'] ?? p.receiptNumber}',
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                              'Institution: ${data['college_name'] ?? college?['name'] ?? '-'}'),
                                          Text(
                                              'Student: ${data['student_name'] ?? boot?.fullName ?? '-'}'),
                                          Text(
                                              'Amount Paid: INR ${data['amount_paid'] ?? p.amountPaid}'),
                                          Text(
                                              'Mode: ${data['payment_mode'] ?? p.paymentMode}'),
                                          Text(
                                              'Date: ${data['payment_date'] ?? p.paymentDate.toIso8601String().split('T').first}'),
                                          if (p.transactionRef != null &&
                                              p.transactionRef!.isNotEmpty)
                                            Text(
                                                'Reference: ${p.transactionRef}'),
                                        ],
                                      ),
                                      actions: [
                                        CatalystButton(
                                          label: 'Close',
                                          onPressed: () =>
                                              Navigator.pop(context),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
      actions: [
        CatalystButton(
          label: 'Close',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Future<void> _payOnlineDialog(FeeAllocationItem a, double balance) async {
    final amtCtrl = TextEditingController(text: balance.toStringAsFixed(0));
    final refCtrl = TextEditingController();
    var mode = 'upi';

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Online Fee Payment — ${a.feeStructures?['name'] ?? 'Term Fee'}',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Pending Balance: INR ${balance.toStringAsFixed(0)}'),
            const SizedBox(height: CatalystSpacing.s12),
            CatalystTextField(
              controller: amtCtrl,
              label: 'Amount to Pay (INR) *',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: mode,
              decoration: const InputDecoration(labelText: 'Payment Channel'),
              items: const [
                DropdownMenuItem(value: 'upi', child: Text('UPI / QR Instant')),
                DropdownMenuItem(
                    value: 'netbanking', child: Text('NetBanking')),
                DropdownMenuItem(value: 'card', child: Text('Debit / Credit Card')),
              ],
              onChanged: (v) => setD(() => mode = v ?? 'upi'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
              controller: refCtrl,
              label: 'UPI / Gateway Transaction ID (optional)',
              hint: 'Leave blank for instant auto-reference',
            ),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Pay Now & Issue Receipt',
          icon: LucideIcons.creditCard,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    final amt = double.tryParse(amtCtrl.text);
    if (amt == null || amt <= 0) return;
    try {
      final res = await ref.read(operationsRepositoryProvider).submitOnlineFeePayment(
            allocationId: a.id,
            amountPaid: amt,
            paymentMode: mode,
            gatewayRef: refCtrl.text.trim().isEmpty ? null : refCtrl.text,
          );
      if (mounted) {
        CatalystToast.show(
          context,
          'Payment confirmed! Receipt ${res['receipt_number']} issued.',
          tone: CatalystToastTone.success,
        );
      }
      _load();
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Payment failed: $e',
            tone: CatalystToastTone.danger);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.feesEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(CatalystSpacing.s24),
        child: CatalystEmptyState(
          icon: LucideIcons.ban,
          title: 'Fees Module Disabled',
          message:
              'Your institution has turned off the Fees & Receipts module on this plan.',
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: CatalystSpacing.s12,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Fee Ledger & Receipts',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text('Institutional fee statements and official receipts.',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              CatalystButton(
                label: 'Refresh',
                variant: CatalystButtonVariant.ghost,
                icon: LucideIcons.refreshCw,
                onPressed: _load,
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          if (_loading)
            const CatalystLoadingState(message: 'Loading fee statement...')
          else if (_error != null)
            CatalystErrorState(message: _error!, onRetry: _load)
          else if (_allocations.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.receipt,
              title: 'No fee allocations',
              message:
                  'Fee dues and official receipts will appear here once allocated.',
            )
          else
            ..._allocations.map((a) {
              final balance = (a.assignedAmount - a.discountAmount - a.paidAmount)
                  .clamp(0.0, double.infinity);
              return Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
                child: CatalystCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: CatalystSpacing.s12,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Text(
                            a.feeStructures?['name']?.toString() ?? 'Term Fee',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          CatalystBadge(
                            label: a.status.toUpperCase(),
                            tone: a.status == 'paid'
                                ? CatalystBadgeTone.success
                                : a.status == 'partial'
                                    ? CatalystBadgeTone.warning
                                    : CatalystBadgeTone.danger,
                          ),
                        ],
                      ),
                      const SizedBox(height: CatalystSpacing.s8),
                      Wrap(
                        spacing: CatalystSpacing.s20,
                        children: [
                          Text(
                            'Assigned: INR ${a.assignedAmount.toStringAsFixed(0)}',
                            style: catalystMonoStyle(context, fontSize: 13),
                          ),
                          Text(
                            'Paid: INR ${a.paidAmount.toStringAsFixed(0)}',
                            style: catalystMonoStyle(context,
                                fontSize: 13, color: c.success),
                          ),
                          Text(
                            'Balance: INR ${balance.toStringAsFixed(0)}',
                            style: catalystMonoStyle(
                              context,
                              fontSize: 13,
                              color: balance > 0 ? c.danger : c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: CatalystSpacing.s12),
                      Wrap(
                        spacing: CatalystSpacing.s8,
                        children: [
                          if (balance > 0)
                            CatalystButton(
                              label: 'Pay Online',
                              icon: LucideIcons.creditCard,
                              size: CatalystButtonSize.compact,
                              onPressed: () => _payOnlineDialog(a, balance),
                            ),
                          CatalystButton(
                            label: 'View Payments & Receipts',
                            variant: CatalystButtonVariant.secondary,
                            size: CatalystButtonSize.compact,
                            onPressed: () => _viewPaymentsAndReceipt(a),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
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
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref
          .read(operationsRepositoryProvider)
          .fetchStudentCertificates();
      if (mounted) setState(() => _certs = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.certificatesEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(CatalystSpacing.s24),
        child: CatalystEmptyState(
          icon: LucideIcons.ban,
          title: 'Certificates Module Disabled',
          message:
              'Your institution has disabled Digital Certificates on its current plan.',
        ),
      );
    }
    final collegeName =
        ref.watch(collegeProfileProvider).value?['name']?.toString() ??
            'Catalyst College';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: CatalystSpacing.s12,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Digital Certificates',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text('Issued bonafide, transfer, and merit credentials.',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              CatalystButton(
                label: 'Refresh',
                variant: CatalystButtonVariant.ghost,
                icon: LucideIcons.refreshCw,
                onPressed: _load,
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          if (_loading)
            const CatalystLoadingState(message: 'Loading certificates...')
          else if (_error != null)
            CatalystErrorState(message: _error!, onRetry: _load)
          else if (_certs.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.award,
              title: 'No certificates issued yet',
              message:
                  'Certificates issued by College Admin appear here with QR verification.',
            )
          else
            ..._certs.map((cert) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
                  child: CatalystCard(
                    child: Wrap(
                      spacing: CatalystSpacing.s12,
                      runSpacing: CatalystSpacing.s8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cert.certificateTemplates?['name']?.toString() ??
                                  'Official Certificate',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              'Cert No: ${cert.certificateNumber}  |  Issued: ${cert.issueDate.toIso8601String().split('T').first}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: CatalystSpacing.s8,
                          children: [
                            CatalystBadge(
                              label: cert.isRevoked ? 'REVOKED' : 'VERIFIED',
                              tone: cert.isRevoked
                                  ? CatalystBadgeTone.danger
                                  : CatalystBadgeTone.success,
                            ),
                            CatalystButton(
                              label: 'Download PDF',
                              variant: CatalystButtonVariant.secondary,
                              size: CatalystButtonSize.compact,
                              icon: LucideIcons.fileText,
                              onPressed: () async {
                                final bytes = await CatalystPdfService
                                    .buildCertificatePdf(
                                  collegeName: collegeName,
                                  certificateTitle: cert
                                          .certificateTemplates?['name']
                                          ?.toString() ??
                                      'Official Certificate',
                                  studentName: boot?.fullName ?? 'Student',
                                  pinNumber: cert.studentId.substring(0, 8),
                                  serialNumber: cert.certificateNumber,
                                  verificationToken: cert.verificationToken,
                                  issueDate: cert.issueDate
                                      .toIso8601String()
                                      .split('T')
                                      .first,
                                );
                                await CatalystPdfService.shareOrPrintPdf(
                                  bytes: bytes,
                                  filename: '${cert.certificateNumber}.pdf',
                                );
                              },
                            ),
                            CatalystButton(
                              label: 'QR Verify',
                              size: CatalystButtonSize.compact,
                              icon: LucideIcons.qrCode,
                              onPressed: () => showCatalystDialog<void>(
                                context: context,
                                title: 'Public Certificate Verification',
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      color: Colors.white,
                                      child: QrImageView(
                                        data: cert.verificationToken,
                                        size: 180,
                                      ),
                                    ),
                                    const SizedBox(height: CatalystSpacing.s12),
                                    SelectableText(
                                      'Serial: ${cert.certificateNumber}\nToken: ${cert.verificationToken}',
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                                actions: [
                                  CatalystButton(
                                    label: 'Copy Token',
                                    variant: CatalystButtonVariant.secondary,
                                    onPressed: () async {
                                      await Clipboard.setData(ClipboardData(
                                          text: cert.verificationToken));
                                      if (context.mounted) {
                                        CatalystToast.show(context,
                                            'Verification token copied.',
                                            tone: CatalystToastTone.success);
                                      }
                                    },
                                  ),
                                  CatalystButton(
                                    label: 'Close',
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) => const SharedAnnouncementsScreen();
}
