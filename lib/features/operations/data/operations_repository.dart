import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/app_failure.dart';
import '../domain/operations_models.dart';

final operationsRepositoryProvider = Provider<OperationsRepository>((ref) {
  return OperationsRepository(Supabase.instance.client);
});

class OperationsRepository {
  final SupabaseClient _client;

  OperationsRepository(this._client);

  // --- Fees ---
  Future<List<FeeStructureItem>> fetchFeeStructures(String collegeId) async {
    final res = await _client
        .from('fee_structures')
        .select()
        .eq('college_id', collegeId)
        .order('due_date', ascending: false);
    return res.map((e) => FeeStructureItem.fromJson(e)).toList();
  }

  Future<FeeStructureItem> createFeeStructure({
    required String collegeId,
    required String academicYearId,
    required String programId,
    required String name,
    required double totalAmount,
    required DateTime dueDate,
  }) async {
    final res = await _client
        .from('fee_structures')
        .insert({
          'college_id': collegeId,
          'academic_year_id': academicYearId,
          'program_id': programId,
          'name': name.trim(),
          'total_amount': totalAmount,
          'due_date': dueDate.toIso8601String().split('T').first,
        })
        .select()
        .single();
    return FeeStructureItem.fromJson(res);
  }

  Future<int> allocateFeeToCollegeStudents({
    required String collegeId,
    required String feeStructureId,
    required double amount,
    required List<String> studentIds,
  }) async {
    if (studentIds.isEmpty) return 0;
    await _client.from('fee_allocations').upsert([
      for (final sid in studentIds)
        {
          'fee_structure_id': feeStructureId,
          'student_id': sid,
          'college_id': collegeId,
          'assigned_amount': amount,
        }
    ], onConflict: 'fee_structure_id,student_id');
    return studentIds.length;
  }

  Future<List<FeeAllocationItem>> fetchCollegeFeeAllocations(
      String collegeId) async {
    final res = await _client
        .from('fee_allocations')
        .select('*, fee_structures(name, total_amount), students(pin_number, profiles(full_name))')
        .eq('college_id', collegeId)
        .order('created_at', ascending: false);
    return res.map((e) => FeeAllocationItem.fromJson(e)).toList();
  }

  Future<List<FeeAllocationItem>> fetchStudentFeeAllocations() async {
    final res = await _client
        .from('fee_allocations')
        .select('*, fee_structures(name, total_amount)')
        .order('created_at', ascending: false);
    return res.map((e) => FeeAllocationItem.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> recordFeePayment({
    required String allocationId,
    required double amountPaid,
    required String paymentMode,
    String? transactionRef,
    String? remarks,
  }) async {
    final res = await _client.rpc('record_fee_payment', params: {
      'p_allocation_id': allocationId,
      'p_amount_paid': amountPaid,
      'p_payment_mode': paymentMode,
      'p_transaction_ref': transactionRef?.trim(),
      'p_remarks': remarks?.trim(),
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<Map<String, dynamic>> submitOnlineFeePayment({
    required String allocationId,
    required double amountPaid,
    required String paymentMode,
    String? gatewayRef,
  }) async {
    final res = await _client.rpc('submit_online_fee_payment', params: {
      'p_allocation_id': allocationId,
      'p_amount': amountPaid,
      'p_payment_mode': paymentMode,
      'p_gateway_ref': gatewayRef?.trim(),
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<List<FeePaymentItem>> fetchPaymentsForAllocation(
      String allocationId) async {
    final res = await _client
        .from('fee_payments')
        .select()
        .eq('fee_allocation_id', allocationId)
        .order('payment_date', ascending: false);
    return res.map((e) => FeePaymentItem.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> generateReceiptHtml(String paymentId) async {
    final res = await _client.functions.invoke(
      'fee-receipt-generate',
      body: {'payment_id': paymentId},
    );
    if (res.status != 200) {
      throw AppFailure('Failed to generate receipt: ${res.data}');
    }
    return Map<String, dynamic>.from(res.data as Map);
  }

  // --- Announcements ---
  Future<List<AnnouncementItem>> fetchAnnouncements(String collegeId) async {
    if (collegeId.isEmpty) return [];
    final res = await _client
        .from('announcements')
        .select()
        .eq('college_id', collegeId)
        .order('published_at', ascending: false);
    return res.map((e) => AnnouncementItem.fromJson(e)).toList();
  }

  // --- Certificates ---
  Future<List<Map<String, dynamic>>> fetchCertificateTemplates(
      String collegeId) async {
    final res = await _client
        .from('certificate_templates')
        .select()
        .eq('college_id', collegeId)
        .order('name');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createCertificateTemplate({
    required String collegeId,
    required String name,
    required String templateType,
    required String templateHtml,
  }) async {
    await _client.from('certificate_templates').insert({
      'college_id': collegeId,
      'name': name.trim(),
      'template_type': templateType,
      'template_html': templateHtml,
    });
  }

  Future<List<Map<String, dynamic>>> fetchCollegeCertificates(
      String collegeId) async {
    final res = await _client
        .from('issued_certificates')
        .select('*, certificate_templates(name, template_type), students(pin_number, profiles(full_name))')
        .eq('college_id', collegeId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> issueCertificate({
    required String templateId,
    required String studentId,
  }) async {
    final res = await _client.rpc('issue_certificate', params: {
      'p_template_id': templateId,
      'p_student_id': studentId,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<void> revokeCertificate(String certificateId) async {
    await _client
        .from('issued_certificates')
        .update({'is_revoked': true})
        .eq('id', certificateId);
  }

  Future<List<IssuedCertificateItem>> fetchStudentCertificates() async {
    final res = await _client
        .from('issued_certificates')
        .select('*, certificate_templates(name, template_type)')
        .order('issue_date', ascending: false);
    return res.map((e) => IssuedCertificateItem.fromJson(e)).toList();
  }

  Future<void> updateFeeDiscount({
    required String allocationId,
    required double discountAmount,
    required double assignedAmount,
    required double paidAmount,
  }) async {
    final netDue = (assignedAmount - discountAmount).clamp(0.0, double.infinity);
    final status = paidAmount >= netDue
        ? 'paid'
        : paidAmount > 0
            ? 'partial'
            : 'unpaid';
    await _client.from('fee_allocations').update({
      'discount_amount': discountAmount,
      'status': status,
    }).eq('id', allocationId);
  }
}
