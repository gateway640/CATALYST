import 'package:freezed_annotation/freezed_annotation.dart';

part 'operations_models.freezed.dart';
part 'operations_models.g.dart';

@freezed
abstract class FeeStructureItem with _$FeeStructureItem {
  const factory FeeStructureItem({
    required String id,
    @JsonKey(name: 'college_id') required String collegeId,
    @JsonKey(name: 'academic_year_id') required String academicYearId,
    @JsonKey(name: 'program_id') required String programId,
    required String name,
    @JsonKey(name: 'total_amount') required double totalAmount,
    @JsonKey(name: 'due_date') required DateTime dueDate,
    @JsonKey(name: 'breakdown_json') @Default([]) List<Map<String, dynamic>> breakdownJson,
  }) = _FeeStructureItem;

  factory FeeStructureItem.fromJson(Map<String, dynamic> json) =>
      _$FeeStructureItemFromJson(json);
}

@freezed
abstract class FeeAllocationItem with _$FeeAllocationItem {
  const factory FeeAllocationItem({
    required String id,
    @JsonKey(name: 'fee_structure_id') required String feeStructureId,
    @JsonKey(name: 'student_id') required String studentId,
    @JsonKey(name: 'assigned_amount') required double assignedAmount,
    @JsonKey(name: 'discount_amount') @Default(0.0) double discountAmount,
    @JsonKey(name: 'paid_amount') @Default(0.0) double paidAmount,
    @Default('unpaid') String status, // unpaid, partial, paid, waived
    @JsonKey(name: 'fee_structures') Map<String, dynamic>? feeStructures,
    Map<String, dynamic>? students,
  }) = _FeeAllocationItem;

  factory FeeAllocationItem.fromJson(Map<String, dynamic> json) =>
      _$FeeAllocationItemFromJson(json);
}

@freezed
abstract class FeePaymentItem with _$FeePaymentItem {
  const factory FeePaymentItem({
    required String id,
    @JsonKey(name: 'fee_allocation_id') required String feeAllocationId,
    @JsonKey(name: 'receipt_number') required String receiptNumber,
    @JsonKey(name: 'amount_paid') required double amountPaid,
    @JsonKey(name: 'payment_mode') @Default('cash') String paymentMode,
    @JsonKey(name: 'transaction_ref') String? transactionRef,
    @JsonKey(name: 'payment_date') required DateTime paymentDate,
  }) = _FeePaymentItem;

  factory FeePaymentItem.fromJson(Map<String, dynamic> json) =>
      _$FeePaymentItemFromJson(json);
}

@freezed
abstract class AnnouncementItem with _$AnnouncementItem {
  const factory AnnouncementItem({
    required String id,
    @JsonKey(name: 'college_id') required String collegeId,
    required String title,
    required String body,
    @JsonKey(name: 'target_scope') @Default('all') String targetScope,
    @Default('normal') String priority,
    @JsonKey(name: 'attachment_url') String? attachmentUrl,
    @JsonKey(name: 'published_at') required DateTime publishedAt,
  }) = _AnnouncementItem;

  factory AnnouncementItem.fromJson(Map<String, dynamic> json) =>
      _$AnnouncementItemFromJson(json);
}

@freezed
abstract class IssuedCertificateItem with _$IssuedCertificateItem {
  const factory IssuedCertificateItem({
    required String id,
    @JsonKey(name: 'template_id') required String templateId,
    @JsonKey(name: 'student_id') required String studentId,
    @JsonKey(name: 'certificate_number') required String certificateNumber,
    @JsonKey(name: 'verification_token') required String verificationToken,
    @JsonKey(name: 'issue_date') required DateTime issueDate,
    @JsonKey(name: 'rendered_pdf_path') String? renderedPdfPath,
    @JsonKey(name: 'is_revoked') @Default(false) bool isRevoked,
    @JsonKey(name: 'certificate_templates') Map<String, dynamic>? certificateTemplates,
  }) = _IssuedCertificateItem;

  factory IssuedCertificateItem.fromJson(Map<String, dynamic> json) =>
      _$IssuedCertificateItemFromJson(json);
}
