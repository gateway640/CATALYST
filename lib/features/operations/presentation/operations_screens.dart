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
    final c = context.clean;
    if (widget.standaloneSection) {
      return pages[widget.initialTab.clamp(0, pages.length - 1)];
    }

    return Column(
      children: [
        Container(
          color: c.surfaceWhite,
          child: TabBar(
            controller: _tabCtrl,
            tabs: const [
              Tab(text: 'Fees & Receipts'),
              Tab(text: 'My Certificates'),
            ],
          ),
        ),
        Divider(height: 1, color: c.borderLight),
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
    final college = ref.read(schoolProfileProvider).value;
    final boot = ref.read(bootControllerProvider).value;
    if (!mounted) return;
    final c = context.clean;

    await showCleanSidePanel<void>(
      context: context,
      width: 560,
      title: 'Fee Receipts — ${a.feeStructures?['name'] ?? 'Term Fee'}',
      subtitle: 'Transaction history and official downloadable receipts',
      builder: (panelCtx) => payments.isEmpty
          ? Text(
              'No payments recorded against this allocation yet.',
              style: TextStyle(fontSize: 13, color: c.textMuted),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: payments
                  .map((p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CleanCard(
                          padding: const EdgeInsets.all(14),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.receiptNumber,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures()
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'INR ${p.amountPaid.toStringAsFixed(0)} • ${p.paymentMode.toUpperCase()}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 8,
                                children: [
                                  CleanButton(
                                    label: 'PDF Receipt',
                                    variant: CleanButtonVariant.outline,
                                    size: CleanButtonSize.compact,
                                    icon: LucideIcons.fileText,
                                    onPressed: () async {
                                      final bytes = await CatalystPdfService
                                          .buildFeeReceiptPdf(
                                        collegeName: college?['name']
                                                ?.toString() ??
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
                                        filename:
                                            'Receipt_${p.receiptNumber}.pdf',
                                      );
                                    },
                                  ),
                                  CleanButton(
                                    label: 'Details',
                                    variant: CleanButtonVariant.ghost,
                                    size: CleanButtonSize.compact,
                                    onPressed: () async {
                                      final data = await ref
                                          .read(operationsRepositoryProvider)
                                          .generateReceiptHtml(p.id);
                                      if (!panelCtx.mounted) return;
                                      await showCleanSidePanel<void>(
                                        context: panelCtx,
                                        width: 440,
                                        title:
                                            'Verified Receipt — ${data['receipt_number'] ?? p.receiptNumber}',
                                        subtitle: 'Official institutional ledger record',
                                        builder: (_) => CleanCard(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              _ReceiptKV(
                                                label: 'Institution',
                                                value: data['institution_name']
                                                        ?.toString() ??
                                                    data['school_name']
                                                        ?.toString() ??
                                                    data['college_name']
                                                        ?.toString() ??
                                                    college?['name']
                                                        ?.toString() ??
                                                    '-',
                                              ),
                                              _ReceiptKV(
                                                label: 'Student',
                                                value: data['student_name']
                                                        ?.toString() ??
                                                    boot?.fullName ??
                                                    '-',
                                              ),
                                              _ReceiptKV(
                                                label: 'Amount Paid',
                                                value:
                                                    'INR ${data['amount_paid'] ?? p.amountPaid}',
                                              ),
                                              _ReceiptKV(
                                                label: 'Payment Mode',
                                                value: (data['payment_mode'] ??
                                                        p.paymentMode)
                                                    .toString()
                                                    .toUpperCase(),
                                              ),
                                              _ReceiptKV(
                                                label: 'Date',
                                                value: data['payment_date']
                                                        ?.toString() ??
                                                    p.paymentDate
                                                        .toIso8601String()
                                                        .split('T')
                                                        .first,
                                              ),
                                              if (p.transactionRef != null &&
                                                  p.transactionRef!.isNotEmpty)
                                                _ReceiptKV(
                                                  label: 'Reference',
                                                  value: p.transactionRef!,
                                                ),
                                            ],
                                          ),
                                        ),
                                        footerBuilder: (innerCtx) => Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            CleanButton(
                                              label: 'Close',
                                              variant:
                                                  CleanButtonVariant.outline,
                                              onPressed: () =>
                                                  Navigator.pop(innerCtx),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ))
                  .toList(),
            ),
      footerBuilder: (panelCtx) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Close',
            variant: CleanButtonVariant.outline,
            onPressed: () => Navigator.pop(panelCtx),
          ),
        ],
      ),
    );
  }

  Future<void> _payOnlineDialog(FeeAllocationItem a, double balance) async {
    final c = context.clean;
    final amtCtrl = TextEditingController(text: balance.toStringAsFixed(0));
    final refCtrl = TextEditingController();
    var mode = 'upi';
    var confirmed = false;

    final ok = await showCleanStatefulSidePanel<bool>(
      context: context,
      width: 480,
      title: 'Online Fee Payment — ${a.feeStructures?['name'] ?? 'Term Fee'}',
      subtitle: 'Pending Balance: INR ${balance.toStringAsFixed(0)}',
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            accentBorderColor: c.accentBlue,
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Outstanding Balance',
                  style: TextStyle(fontSize: 13, color: c.textSecondary),
                ),
                Text(
                  'INR ${balance.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          CatalystTextField(
            controller: amtCtrl,
            label: 'Amount to Pay (INR) *',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Payment Channel',
            expandTrigger: true,
            value: mode,
            options: const [
              CleanDropdownOption(value: 'upi', label: 'UPI / QR Instant'),
              CleanDropdownOption(value: 'netbanking', label: 'NetBanking'),
              CleanDropdownOption(value: 'card', label: 'Debit / Credit Card'),
            ],
            onChanged: (v) => setPanel(() => mode = v),
          ),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: refCtrl,
            label: 'UPI / Gateway Transaction ID (optional)',
            hint: 'Leave blank for instant auto-reference',
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: c.borderLight),
            ),
            child: CheckboxListTile(
              value: confirmed,
              onChanged: (v) => setPanel(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              title: Text(
                'Confirm paying INR ${amtCtrl.text.trim()} via ${mode.toUpperCase()} and issuing an official receipt.',
                style: TextStyle(fontSize: 12.5, color: c.textPrimary),
              ),
            ),
          ),
        ],
      ),
      footerBuilder: (ctx, _) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Cancel',
            variant: CleanButtonVariant.outline,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          const SizedBox(width: 8),
          CleanButton(
            label: 'Pay Now & Issue Receipt',
            icon: LucideIcons.creditCard,
            onPressed: confirmed ? () => Navigator.pop(ctx, true) : null,
          ),
        ],
      ),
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
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.feesEnabled ?? true)) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: CleanCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          title: 'Fee Ledger & Receipts',
          subtitle: 'Institutional fee statements and official receipts',
          child: const CatalystEmptyState(
            icon: LucideIcons.ban,
            title: 'Fees Module Disabled',
            message:
                'Your institution has turned off the Fees & Receipts module on this plan.',
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            title: 'Fee Ledger & Receipts',
            subtitle: 'Institutional fee statements and official receipts',
            trailing: CleanStatusBadge(
              label: '${_allocations.length} ledger(s)',
              tone: CleanStatusTone.neutral,
            ),
            child: _loading
                ? Column(
                    children: const [
                      ShadSkeleton(height: 112),
                      SizedBox(height: 12),
                      ShadSkeleton(height: 112),
                    ],
                  )
                : _error != null
                    ? CatalystErrorState(message: _error!, onRetry: _load)
                    : _allocations.isEmpty
                        ? const CatalystEmptyState(
                            icon: LucideIcons.receipt,
                            title: 'No fee allocations',
                            message:
                                'Fee dues and official receipts will appear here once allocated.',
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < _allocations.length; i++)
                                Builder(
                                  builder: (_) {
                                    final a = _allocations[i];
                                    final balance = (a.assignedAmount -
                                            a.discountAmount -
                                            a.paidAmount)
                                        .clamp(0.0, double.infinity);
                                    return Container(
                                      margin: EdgeInsets.only(
                                          bottom: i < _allocations.length - 1
                                              ? 10
                                              : 0),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: c.canvasBackground,
                                        borderRadius: BorderRadius.circular(
                                            AppTheme.radiusMd),
                                        border:
                                            Border.all(color: c.borderLight),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Wrap(
                                            spacing: 12,
                                            runSpacing: 8,
                                            alignment:
                                                WrapAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                a.feeStructures?['name']
                                                        ?.toString() ??
                                                    'Term Fee',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: c.textPrimary,
                                                ),
                                              ),
                                              CleanStatusBadge(
                                                label: a.status.toUpperCase(),
                                                tone: a.status == 'paid'
                                                    ? CleanStatusTone.success
                                                    : a.status == 'partial'
                                                        ? CleanStatusTone
                                                            .warning
                                                        : CleanStatusTone
                                                            .danger,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Wrap(
                                            spacing: 20,
                                            runSpacing: 6,
                                            children: [
                                              Text(
                                                'Assigned: INR ${a.assignedAmount.toStringAsFixed(0)}',
                                                style: catalystMonoStyle(
                                                    context,
                                                    fontSize: 13),
                                              ),
                                              Text(
                                                'Paid: INR ${a.paidAmount.toStringAsFixed(0)}',
                                                style: catalystMonoStyle(
                                                  context,
                                                  fontSize: 13,
                                                  color: c.success,
                                                ),
                                              ),
                                              Text(
                                                'Balance: INR ${balance.toStringAsFixed(0)}',
                                                style: catalystMonoStyle(
                                                  context,
                                                  fontSize: 13,
                                                  color: balance > 0
                                                      ? c.destructive
                                                      : c.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 14),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: [
                                              if (balance > 0)
                                                CleanButton(
                                                  label: 'Pay Online',
                                                  icon: LucideIcons.creditCard,
                                                  size: CleanButtonSize.compact,
                                                  onPressed: () =>
                                                      _payOnlineDialog(
                                                          a, balance),
                                                ),
                                              CleanButton(
                                                label:
                                                    'View Payments & Receipts',
                                                variant:
                                                    CleanButtonVariant.outline,
                                                size: CleanButtonSize.compact,
                                                onPressed: () =>
                                                    _viewPaymentsAndReceipt(a),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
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
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.certificatesEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: CatalystEmptyState(
          icon: LucideIcons.ban,
          title: 'Certificates Module Disabled',
          message:
              'Your institution has disabled Digital Certificates on its current plan.',
        ),
      );
    }
    final collegeName =
        ref.watch(schoolProfileProvider).value?['name']?.toString() ??
            'Catalyst College';

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            title: 'Digital Certificates',
            subtitle: 'Issued bonafide, transfer, and merit credentials',
            trailing: CleanStatusBadge(
              label: '${_certs.length} issued',
              tone: CleanStatusTone.neutral,
            ),
            child: _loading
                ? Column(
                    children: const [
                      ShadSkeleton(height: 92),
                      SizedBox(height: 12),
                      ShadSkeleton(height: 92),
                    ],
                  )
                : _error != null
                    ? CatalystErrorState(message: _error!, onRetry: _load)
                    : _certs.isEmpty
                        ? const CatalystEmptyState(
                            icon: LucideIcons.award,
                            title: 'No certificates issued yet',
                            message:
                                'Certificates issued by School Admin appear here with QR verification.',
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < _certs.length; i++)
                                Builder(
                                  builder: (_) {
                                    final cert = _certs[i];
                                    return Container(
                                      margin: EdgeInsets.only(
                                          bottom:
                                              i < _certs.length - 1 ? 10 : 0),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: c.canvasBackground,
                                        borderRadius: BorderRadius.circular(
                                            AppTheme.radiusMd),
                                        border:
                                            Border.all(color: c.borderLight),
                                      ),
                                      child: Wrap(
                                        spacing: 12,
                                        runSpacing: 10,
                                        alignment: WrapAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                cert.certificateTemplates?[
                                                            'name']
                                                        ?.toString() ??
                                                    'Official Certificate',
                                                style: TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: c.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Cert No: ${cert.certificateNumber}  •  Issued: ${cert.issueDate.toIso8601String().split('T').first}',
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: c.textSecondary,
                                                  fontFeatures: const [
                                                    FontFeature.tabularFigures()
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: [
                                              CleanStatusBadge(
                                                label: cert.isRevoked
                                                    ? 'REVOKED'
                                                    : 'VERIFIED',
                                                tone: cert.isRevoked
                                                    ? CleanStatusTone.danger
                                                    : CleanStatusTone.success,
                                              ),
                                              CleanButton(
                                                label: 'Download PDF',
                                                variant:
                                                    CleanButtonVariant.outline,
                                                size: CleanButtonSize.compact,
                                                icon: LucideIcons.fileText,
                                                onPressed: () async {
                                                  final bytes =
                                                      await CatalystPdfService
                                                          .buildCertificatePdf(
                                                    collegeName: collegeName,
                                                    certificateTitle: cert
                                                            .certificateTemplates?[
                                                                'name']
                                                            ?.toString() ??
                                                        'Official Certificate',
                                                    studentName:
                                                        boot?.fullName ??
                                                            'Student',
                                                    pinNumber: cert.studentId
                                                        .substring(0, 8),
                                                    serialNumber:
                                                        cert.certificateNumber,
                                                    verificationToken:
                                                        cert.verificationToken,
                                                    issueDate: cert.issueDate
                                                        .toIso8601String()
                                                        .split('T')
                                                        .first,
                                                  );
                                                  await CatalystPdfService
                                                      .shareOrPrintPdf(
                                                    bytes: bytes,
                                                    filename:
                                                        '${cert.certificateNumber}.pdf',
                                                  );
                                                },
                                              ),
                                              CleanButton(
                                                label: 'QR Verify',
                                                size: CleanButtonSize.compact,
                                                icon: LucideIcons.qrCode,
                                                onPressed: () =>
                                                    showCleanSidePanel<void>(
                                                  context: context,
                                                  width: 440,
                                                  title:
                                                      'Public Certificate Verification',
                                                  subtitle:
                                                      'Scan QR or copy token to verify',
                                                  builder: (_) => Column(
                                                    children: [
                                                      CleanCard(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(20),
                                                        child: Column(
                                                          children: [
                                                            QrImageView(
                                                              data: cert
                                                                  .verificationToken,
                                                              size: 190,
                                                            ),
                                                            const SizedBox(
                                                                height: 14),
                                                            SelectableText(
                                                              'Serial: ${cert.certificateNumber}\nToken: ${cert.verificationToken}',
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                fontSize: 12.5,
                                                                color: c
                                                                    .textSecondary,
                                                                fontFeatures: const [
                                                                  FontFeature
                                                                      .tabularFigures()
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  footerBuilder: (panelCtx) =>
                                                      Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      CleanButton(
                                                        label: 'Copy Token',
                                                        variant:
                                                            CleanButtonVariant
                                                                .outline,
                                                        onPressed: () async {
                                                          await Clipboard.setData(
                                                              ClipboardData(
                                                                  text: cert
                                                                      .verificationToken));
                                                          if (context.mounted) {
                                                            CatalystToast.show(
                                                                context,
                                                                'Verification token copied.',
                                                                tone: CatalystToastTone
                                                                    .success);
                                                          }
                                                        },
                                                      ),
                                                      const SizedBox(width: 8),
                                                      CleanButton(
                                                        label: 'Close',
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                panelCtx),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptKV extends StatelessWidget {
  const _ReceiptKV({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, color: c.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: c.textPrimary,
              ),
            ),
          ),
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
