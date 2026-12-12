import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/operations_models.dart';

final operationsRepositoryProvider = Provider<OperationsRepository>((ref) {
  return OperationsRepository(Supabase.instance.client);
});

class OperationsRepository {
  final SupabaseClient _client;

  OperationsRepository(this._client);

  // --- Fees ---
  Future<List<FeeAllocationItem>> fetchStudentFeeAllocations() async {
    final res = await _client
        .from('fee_allocations')
        .select('*, fee_structures(name, total_amount)')
        .order('created_at', ascending: false);
    return res.map((e) => FeeAllocationItem.fromJson(e)).toList();
  }

  Future<List<FeePaymentItem>> fetchPaymentsForAllocation(String allocationId) async {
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
      throw Exception('Failed to generate receipt: ${res.data}');
    }
    return res.data as Map<String, dynamic>;
  }

  // --- Announcements ---
  Future<List<AnnouncementItem>> fetchAnnouncements(String collegeId) async {
    final res = await _client
        .from('announcements')
        .select()
        .eq('college_id', collegeId)
        .order('published_at', ascending: false);
    return res.map((e) => AnnouncementItem.fromJson(e)).toList();
  }

  Future<void> postAnnouncement({
    required String collegeId,
    required String title,
    required String body,
    required String publishedBy,
    String targetScope = 'all',
    String priority = 'normal',
  }) async {
    await _client.from('announcements').insert({
      'college_id': collegeId,
      'title': title,
      'body': body,
      'target_scope': targetScope,
      'priority': priority,
      'published_by': publishedBy,
    });
  }

  // --- Certificates ---
  Future<List<IssuedCertificateItem>> fetchStudentCertificates() async {
    final res = await _client
        .from('issued_certificates')
        .select('*, certificate_templates(name, template_type)')
        .order('issue_date', ascending: false);
    return res.map((e) => IssuedCertificateItem.fromJson(e)).toList();
  }
}
