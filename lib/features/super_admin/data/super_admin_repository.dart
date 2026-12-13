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

  /// Live multi-tenant platform analytics computed from colleges, profiles,
  /// recent audit logs, and outbox domain events.
  Future<PlatformAnalytics> fetchPlatformAnalytics() async {
    final collegesFuture = fetchColleges();
    final profilesFuture = _client
        .from('profiles')
        .select(
          'id, role, college_id, status, must_change_password, last_login_at, created_at, deleted_at',
        )
        .then((rows) => rows.map((e) => Map<String, dynamic>.from(e)).toList());
    final auditsFuture = fetchAuditLogs(limit: 200);
    final eventsFuture = fetchDomainEvents();

    final colleges = await collegesFuture;
    final profileRows = await profilesFuture;
    final audits = await auditsFuture;
    final events = await eventsFuture;

    final now = DateTime.now().toUtc();
    final cutoff24h = now.subtract(const Duration(hours: 24));
    final cutoff7d = now.subtract(const Duration(days: 7));
    final cutoff14d = now.subtract(const Duration(days: 14));

    var activeColleges = 0;
    var trialColleges = 0;
    var starterColleges = 0;
    var growthColleges = 0;
    var enterpriseColleges = 0;
    var suspendedColleges = 0;
    var omrEnabled = 0;
    var aiEnabled = 0;
    var quizzesEnabled = 0;
    var feesEnabled = 0;
    var certsEnabled = 0;

    for (final c in colleges) {
      final s = c.settings;
      final status = s?.status ?? 'active';
      final plan = s?.plan ?? 'trial';
      if (status == 'active') {
        activeColleges++;
      } else {
        suspendedColleges++;
      }
      switch (plan) {
        case 'trial':
          trialColleges++;
        case 'starter':
          starterColleges++;
        case 'growth':
          growthColleges++;
        case 'enterprise':
          enterpriseColleges++;
      }
      if (s?.omrEnabled == true) omrEnabled++;
      if (s?.aiEnabled == true) aiEnabled++;
      if (s?.quizzesEnabled ?? true) quizzesEnabled++;
      if (s?.feesEnabled ?? true) feesEnabled++;
      if (s?.certificatesEnabled ?? true) certsEnabled++;
    }

    var liveUserCount = 0;
    var superAdmins = 0;
    var collegeAdmins = 0;
    var faculty = 0;
    var students = 0;
    var activeProfiles = 0;
    var inactiveProfiles = 0;
    var invitedProfiles = 0;
    var activatedProfiles = 0;
    var active24h = 0;
    var active7d = 0;
    var newUsers7d = 0;
    var newUsersPrev7d = 0;

    final stuByCollege = <String, int>{};
    final facByCollege = <String, int>{};
    final admByCollege = <String, int>{};
    final active7dByCollege = <String, int>{};
    final newUsersByDay = <String, int>{};

    for (final raw in profileRows) {
      final row = Map<String, dynamic>.from(raw as Map);
      final deletedAt = row['deleted_at'];
      final accStatus = (row['status'] ?? 'active').toString();
      if (deletedAt != null || accStatus != 'active') {
        inactiveProfiles++;
      } else {
        activeProfiles++;
      }
      if (deletedAt != null) {
        continue;
      }

      liveUserCount++;
      final role = row['role']?.toString();
      final cid = row['college_id']?.toString();
      switch (role) {
        case 'super_admin':
          superAdmins++;
        case 'college_admin':
          collegeAdmins++;
          if (cid != null) admByCollege[cid] = (admByCollege[cid] ?? 0) + 1;
        case 'faculty':
          faculty++;
          if (cid != null) facByCollege[cid] = (facByCollege[cid] ?? 0) + 1;
        case 'student':
          students++;
          if (cid != null) stuByCollege[cid] = (stuByCollege[cid] ?? 0) + 1;
      }

      final mustChange = row['must_change_password'] == true;
      final lastLoginRaw = row['last_login_at']?.toString();
      final lastLogin =
          lastLoginRaw != null ? DateTime.tryParse(lastLoginRaw)?.toUtc() : null;
      if (mustChange || lastLogin == null) {
        invitedProfiles++;
      } else {
        activatedProfiles++;
      }

      if (lastLogin != null) {
        if (lastLogin.isAfter(cutoff24h)) active24h++;
        if (lastLogin.isAfter(cutoff7d)) {
          active7d++;
          if (cid != null) {
            active7dByCollege[cid] = (active7dByCollege[cid] ?? 0) + 1;
          }
        }
      }

      final createdRaw = row['created_at']?.toString();
      final createdAt =
          createdRaw != null ? DateTime.tryParse(createdRaw)?.toUtc() : null;
      if (createdAt != null) {
        if (createdAt.isAfter(cutoff7d)) {
          newUsers7d++;
          final localDay = _dayKey(createdAt.toLocal());
          newUsersByDay[localDay] = (newUsersByDay[localDay] ?? 0) + 1;
        } else if (createdAt.isAfter(cutoff14d)) {
          newUsersPrev7d++;
        }
      }
    }

    final auditsByDay = <String, int>{};
    final alertsByDay = <String, int>{};
    var totalAuditEvents7d = 0;
    for (final a in audits) {
      final local = a.createdAt.toLocal();
      final key = _dayKey(local);
      auditsByDay[key] = (auditsByDay[key] ?? 0) + 1;
      if (a.createdAt.toUtc().isAfter(cutoff7d)) {
        totalAuditEvents7d++;
      }
      final act = a.action.toLowerCase();
      if (act.contains('delete') ||
          act.contains('suspend') ||
          act.contains('maintenance') ||
          act.contains('revoke') ||
          act.contains('error')) {
        alertsByDay[key] = (alertsByDay[key] ?? 0) + 1;
      }
    }

    var outboxProcessed = 0;
    var outboxPending = 0;
    var outboxFailed = 0;
    for (final e in events) {
      final status = e['status']?.toString() ?? 'pending';
      if (status == 'processed') {
        outboxProcessed++;
      } else if (status == 'dead_letter' || status == 'retry') {
        outboxFailed++;
        final evCreated = e['created_at']?.toString();
        final dt = evCreated != null ? DateTime.tryParse(evCreated)?.toLocal() : null;
        if (dt != null) {
          final key = _dayKey(dt);
          alertsByDay[key] = (alertsByDay[key] ?? 0) + 1;
        }
      } else {
        outboxPending++;
      }
    }

    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final todayLocal = DateTime.now();
    final dailyActivity = <DailyPlatformActivity>[];
    for (var offset = 6; offset >= 0; offset--) {
      final d = todayLocal.subtract(Duration(days: offset));
      final key = _dayKey(d);
      dailyActivity.add(
        DailyPlatformActivity(
          label: offset == 0 ? 'Today' : weekdays[d.weekday - 1],
          dateKey: key,
          auditActions: auditsByDay[key] ?? 0,
          newUsers: newUsersByDay[key] ?? 0,
          alertEvents: alertsByDay[key] ?? 0,
        ),
      );
    }

    final tenants = colleges
        .map(
          (c) => TenantUsageSummary(
            college: c,
            studentCount: stuByCollege[c.id] ?? 0,
            facultyCount: facByCollege[c.id] ?? 0,
            adminCount: admByCollege[c.id] ?? 0,
            activeUsers7d: active7dByCollege[c.id] ?? 0,
          ),
        )
        .toList();

    return PlatformAnalytics(
      metrics: PlatformMetrics(
        totalColleges: colleges.length,
        activeColleges: activeColleges,
        suspendedOrExpiredColleges: suspendedColleges,
        totalUsers: liveUserCount,
        superAdmins: superAdmins,
        collegeAdmins: collegeAdmins,
        facultyCount: faculty,
        studentCount: students,
      ),
      trialColleges: trialColleges,
      activeUsers24h: active24h,
      activeUsers7d: active7d,
      newUsers7d: newUsers7d,
      newUsersPrev7d: newUsersPrev7d,
      omrEnabledColleges: omrEnabled,
      aiEnabledColleges: aiEnabled,
      quizzesEnabledColleges: quizzesEnabled,
      feesEnabledColleges: feesEnabled,
      certificatesEnabledColleges: certsEnabled,
      outboxProcessed: outboxProcessed,
      outboxPending: outboxPending,
      outboxFailed: outboxFailed,
      dailyActivity: dailyActivity,
      tenants: tenants,
      activeProfiles: activeProfiles,
      inactiveProfiles: inactiveProfiles,
      invitedProfiles: invitedProfiles,
      activatedProfiles: activatedProfiles,
      starterColleges: starterColleges,
      growthColleges: growthColleges,
      enterpriseColleges: enterpriseColleges,
      totalAuditEvents7d: totalAuditEvents7d,
    );
  }

  String _dayKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  /// Creates a college, its default settings, grading/cert defaults, and primary College Admin atomically via Edge Function.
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
    try {
      final res = await _client.functions.invoke(
        'create-college',
        body: {
          'name': name.trim(),
          'code': code.trim().toLowerCase(),
          'address': address?.trim().isEmpty == true ? null : address?.trim(),
          'contact_email':
              contactEmail?.trim().isEmpty == true ? null : contactEmail?.trim(),
          'contact_phone':
              contactPhone?.trim().isEmpty == true ? null : contactPhone?.trim(),
          'pin_length': pinLength,
          'attendance_threshold_pct': attendanceThresholdPct,
          'admin_name': adminName.trim(),
          'admin_email': adminEmail.trim().toLowerCase(),
          'admin_temp_password': adminTempPassword,
        },
      );
      final data = res.data is Map ? Map<String, dynamic>.from(res.data as Map) : {};
      if (res.status >= 400 || data['error'] != null) {
        throw AppFailure(data['error']?.toString() ?? 'Create college failed');
      }
    } on FunctionException catch (e) {
      final details = e.details;
      throw AppFailure(
        details is Map && details['error'] != null
            ? details['error'].toString()
            : 'Failed to create college',
      );
    }
  }

  Future<List<Map<String, dynamic>>> searchUsersAcrossPlatform(String query) async {
    final q = query.trim();
    var req = _client
        .from('profiles')
        .select('id, role, full_name, email, status, college_id, created_at, colleges(name, code)')
        .isFilter('deleted_at', null);
    if (q.isNotEmpty) {
      req = req.or('full_name.ilike.%$q%,email.ilike.%$q%');
    }
    final rows = await req.order('created_at', ascending: false).limit(50);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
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

  Future<int> broadcastAnnouncement({
    required String title,
    required String body,
    String? collegeId,
  }) async {
    final res = await _client.rpc('broadcast_platform_announcement', params: {
      'p_title': title.trim(),
      'p_body': body.trim(),
      'p_college_id': collegeId,
    });
    return (res is Map && res['recipients'] is int) ? res['recipients'] as int : 0;
  }

  Future<List<Map<String, dynamic>>> fetchDomainEvents({String? status}) async {
    var query = _client.from('domain_events').select();
    if (status != null && status.isNotEmpty) {
      query = query.eq('status', status);
    }
    final rows = await query.order('created_at', ascending: false).limit(100);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> retryDomainEvent(String eventId) async {
    await _client.rpc('retry_domain_event', params: {'p_event_id': eventId});
  }

  Future<Map<String, dynamic>> runOutboxWorkerNow() async {
    final res = await _client.functions.invoke('process-events', body: {'limit': 50});
    if (res.status >= 400) {
      throw const AppFailure('Outbox worker invocation failed');
    }
    return res.data is Map ? Map<String, dynamic>.from(res.data as Map) : <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> fetchGlobalOmrTemplates() async {
    final rows = await _client
        .from('omr_templates')
        .select()
        .eq('is_global', true)
        .order('question_count');
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> updateCollegePlanDates({
    required String collegeId,
    DateTime? trialEndsAt,
    DateTime? subscriptionEndsAt,
  }) async {
    await _client.from('college_settings').update({
      'trial_ends_at': ?trialEndsAt?.toUtc().toIso8601String(),
      'subscription_ends_at': ?subscriptionEndsAt?.toUtc().toIso8601String(),
    }).eq('college_id', collegeId);
  }
}
