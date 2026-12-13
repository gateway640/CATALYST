import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/app_failure.dart';
import '../../auth/presentation/auth_controller.dart';

final sharedRepositoryProvider = Provider<SharedRepository>(
  (ref) => SharedRepository(Supabase.instance.client),
);

final dashboardSummaryProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final boot = ref.watch(bootControllerProvider).value;
  if (boot == null || !boot.authenticated) return {};
  return ref.read(sharedRepositoryProvider).fetchDashboardSummary();
});

final notificationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final boot = ref.watch(bootControllerProvider).value;
  if (boot == null || !boot.authenticated || boot.userId == null) return [];

  final client = Supabase.instance.client;
  final channel = client
      .channel('public:notifications:${boot.userId}')
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: boot.userId!,
        ),
        callback: (_) {
          ref.invalidateSelf();
          ref.invalidate(dashboardSummaryProvider);
        },
      )
      .subscribe();
  ref.onDispose(() => channel.unsubscribe());

  return ref.read(sharedRepositoryProvider).fetchNotifications();
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider).value ?? [];
  return list.where((n) => n['is_read'] == false).length;
});

class SharedRepository {
  SharedRepository(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>> fetchDashboardSummary() async {
    final res = await _client.rpc('get_role_dashboard_summary');
    if (res is Map) return Map<String, dynamic>.from(res);
    return {};
  }

  Future<List<Map<String, dynamic>>> fetchNotifications({int limit = 50}) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return [];
    final rows = await _client
        .from('notifications')
        .select('id, category, title, body, data_json, is_read, created_at')
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> markNotificationRead(String id) async {
    await _client.from('notifications').update({'is_read': true}).eq('id', id);
  }

  Future<void> markAllNotificationsRead() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', uid)
        .eq('is_read', false);
  }

  Future<Map<String, dynamic>> fetchMyProfileDetails() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return {};
    final res = await _client
        .from('profiles')
        .select('id, role, college_id, full_name, email, phone, status, last_login_at, consent_accepted_at, colleges(name, code)')
        .eq('id', uid)
        .maybeSingle();
    return res == null ? {} : Map<String, dynamic>.from(res);
  }

  Future<void> updateOwnContact({String? phone}) async {
    await _client.rpc('update_own_contact_details', params: {
      'p_phone': phone,
    });
  }

  // --- Announcements ---
  Future<List<Map<String, dynamic>>> fetchAnnouncements(String collegeId) async {
    if (collegeId.isEmpty) return [];
    final rows = await _client
        .from('announcements')
        .select('id, college_id, title, body, target_scope, priority, published_at, profiles(full_name)')
        .eq('college_id', collegeId)
        .order('published_at', ascending: false)
        .limit(100);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> postAnnouncement({
    required String collegeId,
    required String title,
    required String body,
    String targetScope = 'all',
    String priority = 'normal',
    String? targetId,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    await _client.from('announcements').insert({
      'college_id': collegeId,
      'title': title.trim(),
      'body': body.trim(),
      'target_scope': targetScope,
      'target_id': targetId,
      'priority': priority,
      'published_by': uid,
    });
  }

  // --- Leave Requests ---
  Future<List<Map<String, dynamic>>> fetchMyLeaves() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return [];
    final rows = await _client
        .from('leave_requests')
        .select('id, leave_type, start_date, end_date, reason, status, review_remarks, reviewed_at, created_at')
        .eq('applicant_id', uid)
        .order('created_at', ascending: false)
        .limit(50);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchCollegeLeaveQueue(String collegeId) async {
    final rows = await _client
        .from('leave_requests')
        .select('id, applicant_id, applicant_role, leave_type, start_date, end_date, reason, status, review_remarks, created_at, profiles!leave_requests_applicant_id_fkey(full_name, email)')
        .eq('college_id', collegeId)
        .order('created_at', ascending: false)
        .limit(100);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> submitLeave({
    required String collegeId,
    required String applicantRole,
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    await _client.from('leave_requests').insert({
      'college_id': collegeId,
      'applicant_id': uid,
      'applicant_role': applicantRole,
      'leave_type': leaveType,
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'reason': reason.trim(),
    });
  }

  Future<void> decideLeave({
    required String requestId,
    required String decision,
    String? remarks,
  }) async {
    await _client.rpc('decide_leave', params: {
      'p_request_id': requestId,
      'p_decision': decision,
      'p_remarks': remarks?.trim(),
    });
  }

  // --- Public Certificate Verification ---
  Future<Map<String, dynamic>> verifyCertificate(String tokenOrSerial) async {
    final res = await _client.functions.invoke(
      'verify-certificate',
      body: {'token': tokenOrSerial.trim()},
    );
    if (res.status >= 400) {
      final err = res.data is Map ? res.data['error'] : res.data?.toString();
      throw AppFailure(err?.toString() ?? 'Verification failed');
    }
    return Map<String, dynamic>.from(res.data as Map);
  }
}
