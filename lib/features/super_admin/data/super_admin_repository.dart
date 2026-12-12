import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/app_failure.dart';
import '../domain/super_admin_models.dart';

class SuperAdminRepository {
  SuperAdminRepository(this._client);

  final SupabaseClient _client;

  Future<PlatformSettingsModel> fetchPlatformSettings() async {
    final data = await _client
        .from('platform_settings')
        .select()
        .eq('id', 1)
        .single();
    return PlatformSettingsModel.fromJson(data);
  }

  Future<void> updatePlatformSettings({
    required bool maintenanceEnabled,
    required String maintenanceMessage,
    DateTime? maintenanceEndsAt,
    required String minAppVersion,
    String? platformAnnouncement,
  }) async {
    await _client.from('platform_settings').update({
      'maintenance_enabled': maintenanceEnabled,
      'maintenance_message': maintenanceMessage.trim(),
      'maintenance_ends_at': maintenanceEndsAt?.toUtc().toIso8601String(),
      'min_app_version': minAppVersion.trim(),
      'platform_announcement':
          platformAnnouncement?.trim().isEmpty == true ? null : platformAnnouncement?.trim(),
      'updated_by': _client.auth.currentUser?.id,
    }).eq('id', 1);
  }

  Future<List<CollegeModel>> fetchColleges({bool includeDeleted = false}) async {
    var query = _client
        .from('colleges')
        .select('*, college_settings(*)');
    if (!includeDeleted) {
      query = query.isFilter('deleted_at', null);
    }
    final rows = await query.order('created_at', ascending: false).limit(200);
    return rows.map((row) {
      final map = Map<String, dynamic>.from(row);
      final rawSettings = map['college_settings'];
      if (rawSettings is List && rawSettings.isNotEmpty) {
        map['college_settings'] = rawSettings.first;
      } else if (rawSettings is List && rawSettings.isEmpty) {
        map['college_settings'] = null;
      }
      return CollegeModel.fromJson(map);
    }).toList();
  }

  Future<PlatformMetrics> fetchMetrics() async {
    final colleges = await fetchColleges();
    var active = 0;
    var suspendedOrExpired = 0;
    for (final c in colleges) {
      final status = c.settings?.status ?? 'active';
      if (status == 'active') {
        active++;
      } else {
        suspendedOrExpired++;
      }
    }

    final profiles = await _client
        .from('profiles')
        .select('role')
        .isFilter('deleted_at', null);

    var superAdmins = 0;
    var collegeAdmins = 0;
    var faculty = 0;
    var students = 0;
    for (final row in profiles) {
      switch (row['role']) {
        case 'super_admin':
          superAdmins++;
        case 'college_admin':
          collegeAdmins++;
        case 'faculty':
          faculty++;
        case 'student':
          students++;
      }
    }

    return PlatformMetrics(
      totalColleges: colleges.length,
      activeColleges: active,
      suspendedOrExpiredColleges: suspendedOrExpired,
      totalUsers: profiles.length,
      superAdmins: superAdmins,
      collegeAdmins: collegeAdmins,
      facultyCount: faculty,
      studentCount: students,
    );
  }

  /// Creates a college, its default settings, and provisions its primary College Admin.
  Future<void> createCollegeWithAdmin({
    required String name,
    required String code,
    String? address,
    String? contactEmail,
    String? contactPhone,
    int pinLength = 10,
    double attendanceThresholdPct = 75.0,
    required String adminName,
    required String adminEmail,
    required String adminTempPassword,
  }) async {
    final normalizedCode = code.trim().toLowerCase();
    final inserted = await _client
        .from('colleges')
        .insert({
          'name': name.trim(),
          'code': normalizedCode,
          'address': address?.trim().isEmpty == true ? null : address?.trim(),
          'contact_email':
              contactEmail?.trim().isEmpty == true ? null : contactEmail?.trim(),
          'contact_phone':
              contactPhone?.trim().isEmpty == true ? null : contactPhone?.trim(),
          'pin_length': pinLength,
          'attendance_threshold_pct': attendanceThresholdPct,
        })
        .select('id')
        .single();

    final collegeId = inserted['id'] as String;

    await _client.from('college_settings').insert({
      'college_id': collegeId,
      'status': 'active',
      'plan': 'trial',
    });

    try {
      await provisionCollegeAdmin(
        collegeId: collegeId,
        fullName: adminName,
        email: adminEmail,
        temporaryPassword: adminTempPassword,
        isPrimary: true,
      );
    } catch (e) {
      // Roll back college creation if admin provisioning fails
      await _client.from('colleges').delete().eq('id', collegeId);
      rethrow;
    }
  }

  Future<void> updateCollege({
    required String collegeId,
    required String name,
    String? address,
    String? contactEmail,
    String? contactPhone,
    required int pinLength,
    required double attendanceThresholdPct,
  }) async {
    await _client.from('colleges').update({
      'name': name.trim(),
      'address': address?.trim().isEmpty == true ? null : address?.trim(),
      'contact_email':
          contactEmail?.trim().isEmpty == true ? null : contactEmail?.trim(),
      'contact_phone':
          contactPhone?.trim().isEmpty == true ? null : contactPhone?.trim(),
      'pin_length': pinLength,
      'attendance_threshold_pct': attendanceThresholdPct,
    }).eq('id', collegeId);
  }

  Future<void> updateCollegeSettings(CollegeSettingsModel settings) async {
    await _client.from('college_settings').update({
      'status': settings.status,
      'plan': settings.plan,
      'omr_enabled': settings.omrEnabled,
      'ai_enabled': settings.aiEnabled,
      'quizzes_enabled': settings.quizzesEnabled,
      'fees_enabled': settings.feesEnabled,
      'certificates_enabled': settings.certificatesEnabled,
      'max_students': settings.maxStudents,
      'max_faculty': settings.maxFaculty,
      'storage_quota_mb': settings.storageQuotaMb,
      'maintenance_enabled': settings.maintenanceEnabled,
      'maintenance_message': settings.maintenanceMessage,
      'maintenance_ends_at':
          settings.maintenanceEndsAt?.toUtc().toIso8601String(),
    }).eq('college_id', settings.collegeId);
  }

  Future<void> softDeleteCollege(String collegeId) async {
    await _client
        .from('colleges')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', collegeId);
  }

  Future<void> restoreCollege(String collegeId) async {
    await _client
        .from('colleges')
        .update({'deleted_at': null})
        .eq('id', collegeId);
  }

  Future<void> provisionCollegeAdmin({
    required String collegeId,
    required String fullName,
    required String email,
    required String temporaryPassword,
    bool isPrimary = false,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'provision-user',
        body: {
          'role': 'college_admin',
          'college_id': collegeId,
          'full_name': fullName.trim(),
          'email': email.trim().toLowerCase(),
          'temporary_password': temporaryPassword,
          'is_primary_admin': isPrimary,
        },
      );
      final data = res.data is Map ? Map<String, dynamic>.from(res.data as Map) : {};
      if (res.status >= 400 || data['error'] != null) {
        throw AppFailure(data['error']?.toString() ?? 'Provision failed');
      }
    } on FunctionException catch (e) {
      final details = e.details;
      throw AppFailure(
        details is Map && details['error'] != null
            ? details['error'].toString()
            : 'Failed to provision college admin',
      );
    }
  }

  Future<List<Map<String, dynamic>>> fetchCollegeAdmins(String collegeId) async {
    final rows = await _client
        .from('profiles')
        .select('id, full_name, email, status, last_login_at, must_change_password')
        .eq('college_id', collegeId)
        .eq('role', 'college_admin')
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> resetUserPassword({
    required String targetUserId,
    required String temporaryPassword,
  }) async {
    final res = await _client.functions.invoke(
      'reset-user-password',
      body: {
        'target_user_id': targetUserId,
        'temporary_password': temporaryPassword,
      },
    );
    if (res.status >= 400) {
      throw const AppFailure('Failed to reset user password');
    }
  }

  Future<ImpersonationState> startImpersonation({
    required String collegeId,
    required String reason,
  }) async {
    final res = await _client.functions.invoke(
      'impersonate-college',
      body: {
        'college_id': collegeId,
        'action': 'start',
        'reason': reason,
      },
    );
    final data = Map<String, dynamic>.from(res.data as Map);
    if (res.status >= 400 || data['error'] != null) {
      throw AppFailure(data['error']?.toString() ?? 'Impersonation failed');
    }
    final col = Map<String, dynamic>.from(data['college'] as Map);
    final rawSettings = data['college_settings'];
    return ImpersonationState(
      collegeId: col['id'] as String,
      collegeName: col['name'] as String,
      collegeCode: col['code'] as String,
      settings: rawSettings is Map
          ? CollegeSettingsModel.fromJson(Map<String, dynamic>.from(rawSettings))
          : null,
      admins: (data['admins'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
    );
  }

  Future<void> stopImpersonation(String collegeId) async {
    await _client.functions.invoke(
      'impersonate-college',
      body: {'college_id': collegeId, 'action': 'stop'},
    );
  }

  Future<List<AuditLogModel>> fetchAuditLogs({
    String? collegeId,
    String? entity,
    String? action,
    int limit = 150,
  }) async {
    var query = _client.from('audit_logs').select();
    if (collegeId != null && collegeId.isNotEmpty) {
      query = query.eq('college_id', collegeId);
    }
    if (entity != null && entity.isNotEmpty) {
      query = query.eq('entity', entity);
    }
    if (action != null && action.isNotEmpty) {
      query = query.eq('action', action);
    }
    final rows = await query.order('created_at', ascending: false).limit(limit);
    return rows.map(AuditLogModel.fromJson).toList();
  }
}
