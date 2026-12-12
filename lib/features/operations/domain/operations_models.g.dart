// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operations_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FeeStructureItem _$FeeStructureItemFromJson(Map<String, dynamic> json) =>
    _FeeStructureItem(
      id: json['id'] as String,
      collegeId: json['college_id'] as String,
      academicYearId: json['academic_year_id'] as String,
      programId: json['program_id'] as String,
      name: json['name'] as String,
      totalAmount: (json['total_amount'] as num).toDouble(),
      dueDate: DateTime.parse(json['due_date'] as String),
      breakdownJson:
          (json['breakdown_json'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$FeeStructureItemToJson(_FeeStructureItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'college_id': instance.collegeId,
      'academic_year_id': instance.academicYearId,
      'program_id': instance.programId,
      'name': instance.name,
      'total_amount': instance.totalAmount,
      'due_date': instance.dueDate.toIso8601String(),
      'breakdown_json': instance.breakdownJson,
    };

_FeeAllocationItem _$FeeAllocationItemFromJson(Map<String, dynamic> json) =>
    _FeeAllocationItem(
      id: json['id'] as String,
      feeStructureId: json['fee_structure_id'] as String,
      studentId: json['student_id'] as String,
      assignedAmount: (json['assigned_amount'] as num).toDouble(),
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'unpaid',
      feeStructures: json['fee_structures'] as Map<String, dynamic>?,
      students: json['students'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$FeeAllocationItemToJson(_FeeAllocationItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fee_structure_id': instance.feeStructureId,
      'student_id': instance.studentId,
      'assigned_amount': instance.assignedAmount,
      'discount_amount': instance.discountAmount,
      'paid_amount': instance.paidAmount,
      'status': instance.status,
      'fee_structures': instance.feeStructures,
      'students': instance.students,
    };

_FeePaymentItem _$FeePaymentItemFromJson(Map<String, dynamic> json) =>
    _FeePaymentItem(
      id: json['id'] as String,
      feeAllocationId: json['fee_allocation_id'] as String,
      receiptNumber: json['receipt_number'] as String,
      amountPaid: (json['amount_paid'] as num).toDouble(),
      paymentMode: json['payment_mode'] as String? ?? 'cash',
      transactionRef: json['transaction_ref'] as String?,
      paymentDate: DateTime.parse(json['payment_date'] as String),
    );

Map<String, dynamic> _$FeePaymentItemToJson(_FeePaymentItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fee_allocation_id': instance.feeAllocationId,
      'receipt_number': instance.receiptNumber,
      'amount_paid': instance.amountPaid,
      'payment_mode': instance.paymentMode,
      'transaction_ref': instance.transactionRef,
      'payment_date': instance.paymentDate.toIso8601String(),
    };

_AnnouncementItem _$AnnouncementItemFromJson(Map<String, dynamic> json) =>
    _AnnouncementItem(
      id: json['id'] as String,
      collegeId: json['college_id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      targetScope: json['target_scope'] as String? ?? 'all',
      priority: json['priority'] as String? ?? 'normal',
      attachmentUrl: json['attachment_url'] as String?,
      publishedAt: DateTime.parse(json['published_at'] as String),
    );

Map<String, dynamic> _$AnnouncementItemToJson(_AnnouncementItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'college_id': instance.collegeId,
      'title': instance.title,
      'body': instance.body,
      'target_scope': instance.targetScope,
      'priority': instance.priority,
      'attachment_url': instance.attachmentUrl,
      'published_at': instance.publishedAt.toIso8601String(),
    };

_IssuedCertificateItem _$IssuedCertificateItemFromJson(
  Map<String, dynamic> json,
) => _IssuedCertificateItem(
  id: json['id'] as String,
  templateId: json['template_id'] as String,
  studentId: json['student_id'] as String,
  certificateNumber: json['certificate_number'] as String,
  verificationToken: json['verification_token'] as String,
  issueDate: DateTime.parse(json['issue_date'] as String),
  renderedPdfPath: json['rendered_pdf_path'] as String?,
  isRevoked: json['is_revoked'] as bool? ?? false,
  certificateTemplates: json['certificate_templates'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$IssuedCertificateItemToJson(
  _IssuedCertificateItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'template_id': instance.templateId,
  'student_id': instance.studentId,
  'certificate_number': instance.certificateNumber,
  'verification_token': instance.verificationToken,
  'issue_date': instance.issueDate.toIso8601String(),
  'rendered_pdf_path': instance.renderedPdfPath,
  'is_revoked': instance.isRevoked,
  'certificate_templates': instance.certificateTemplates,
};
