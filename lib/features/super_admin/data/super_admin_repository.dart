import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/app_failure.dart';
import '../domain/super_admin_models.dart';

class SuperAdminRepository {
  SuperAdminRepository(this._client);

  final SupabaseClient _client;

  Future<InstitutionModel> fetchInstitution() async {
    final data = await _client.from('institution').select().eq('id', 1).single();
    return InstitutionModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> updateInstitution({
    required String name,
    required String shortCode,
    String? address,
    String? contactEmail,
    String? contactPhone,
    String? website,
    required int pinLength,
  }) async {
    await _client.from('institution').update({
      'name': name.trim(),
      'short_code': shortCode.trim().toUpperCase(),
      'address': address?.trim().isEmpty == true ? null : address?.trim(),
      'contact_email':
          contactEmail?.trim().isEmpty == true ? null : contactEmail?.trim(),
      'contact_phone':
          contactPhone?.trim().isEmpty == true ? null : contactPhone?.trim(),
      'website': website?.trim().isEmpty == true ? null : website?.trim(),
      'pin_length': pinLength,
    }).eq('id', 1);
  }

  Future<InstitutionSettingsModel> fetchInstitutionSettings() async {
    final data = await _client
        .from('institution_settings')
        .select()
        .eq('id', 1)
        .single();
    return InstitutionSettingsModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> updateInstitutionSettings({
    required bool maintenanceEnabled,
    required String maintenanceMessage,
    DateTime? maintenanceEndsAt,
    String? platformAnnouncement,
    required double attendanceThresholdPct,
    required int attendanceEditWindowHours,
    required bool allowSchoolPolicyOverrides,
    required bool requireSuperAdminResultApproval,
    required String crossSchoolApprovalMode,
  }) async {
    await _client.from('institution_settings').update({
      'maintenance_enabled': maintenanceEnabled,
      'maintenance_message': maintenanceMessage.trim(),
      'maintenance_ends_at': maintenanceEndsAt?.toUtc().toIso8601String(),
      'platform_announcement': platformAnnouncement?.trim().isEmpty == true
          ? null
          : platformAnnouncement?.trim(),
      'attendance_threshold_pct': attendanceThresholdPct,
      'attendance_edit_window_hours': attendanceEditWindowHours,
      'allow_school_policy_overrides': allowSchoolPolicyOverrides,
      'require_super_admin_result_approval': requireSuperAdminResultApproval,
      'cross_school_approval_mode': crossSchoolApprovalMode,
      'updated_by': _client.auth.currentUser?.id,
    }).eq('id', 1);
  }

  Future<void> setMaintenance({
    required String scope,
    String? schoolId,
    required bool enabled,
    String? message,
    DateTime? endsAt,
  }) async {
    await _client.rpc('set_maintenance', params: {
      'p_scope': scope,
      'p_school_id': schoolId,
      'p_enabled': enabled,
      'p_message': message?.trim(),
      'p_ends_at': endsAt?.toUtc().toIso8601String(),
    });
  }

  Future<List<SchoolModel>> fetchSchools({bool includeDeleted = false}) async {
    var query = _client.from('schools').select();
    if (!includeDeleted) {
      query = query.isFilter('deleted_at', null);
    }
    final rows = await query.order('created_at', ascending: true).limit(200);
    return rows
        .map((row) => SchoolModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<PlatformMetrics> fetchMetrics() async {
    final schools = await fetchSchools();
    var active = 0;
    var suspended = 0;
    for (final s in schools) {
      if (s.status == 'active') {
        active++;
      } else {
        suspended++;
      }
    }

    final profiles = await _client
        .from('profiles')
        .select('role')
        .isFilter('deleted_at', null);

    var superAdmins = 0;
    var schoolAdmins = 0;
    var faculty = 0;
    var students = 0;
    for (final row in profiles) {
      switch (row['role']) {
        case 'super_admin':
          superAdmins++;
        case 'school_admin':
          schoolAdmins++;
        case 'faculty':
          faculty++;
        case 'student':
          students++;
      }
    }

    return PlatformMetrics(
      totalSchools: schools.length,
      activeSchools: active,
      suspendedSchools: suspended,
      totalUsers: profiles.length,
      superAdmins: superAdmins,
      schoolAdmins: schoolAdmins,
      facultyCount: faculty,
      studentCount: students,
    );
  }

  Future<PlatformAnalytics> fetchPlatformAnalytics() async {
    final schoolsFuture = fetchSchools();
    final profilesFuture = _client
        .from('profiles')
        .select(
          'id, role, school_id, status, must_change_password, last_login_at, created_at, deleted_at',
        )
        .then((rows) => rows.map((e) => Map<String, dynamic>.from(e)).toList());
    final auditsFuture = fetchAuditLogs(limit: 200);
    final eventsFuture = fetchDomainEvents();
    final summaryRpcFuture = _client
        .rpc('get_role_dashboard_summary')
        .then((v) => v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{})
        .catchError((_) => <String, dynamic>{});

    final schools = await schoolsFuture;
    final profileRows = await profilesFuture;
    final audits = await auditsFuture;
    final events = await eventsFuture;
    final rpcSummary = await summaryRpcFuture;

    final now = DateTime.now().toUtc();
    final cutoff24h = now.subtract(const Duration(hours: 24));
    final cutoff7d = now.subtract(const Duration(days: 7));
    final cutoff14d = now.subtract(const Duration(days: 14));

    var activeSchools = 0;
    var suspendedSchools = 0;
    var omrEnabled = 0;
    var aiEnabled = 0;
    var quizzesEnabled = 0;
    var feesEnabled = 0;
    var certsEnabled = 0;

    for (final s in schools) {
      if (s.status == 'active') {
        activeSchools++;
      } else {
        suspendedSchools++;
      }
      if (s.omrEnabled) omrEnabled++;
      if (s.aiEnabled) aiEnabled++;
      if (s.quizzesEnabled) quizzesEnabled++;
      if (s.feesEnabled) feesEnabled++;
      if (s.certificatesEnabled) certsEnabled++;
    }

    var liveUserCount = 0;
    var superAdmins = 0;
    var schoolAdmins = 0;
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

    final stuBySchool = <String, int>{};
    final facBySchool = <String, int>{};
    final admBySchool = <String, int>{};
    final active7dBySchool = <String, int>{};
    final newUsersByDay = <String, int>{};

    for (final row in profileRows) {
      final deletedAt = row['deleted_at'];
      final accStatus = (row['status'] ?? 'active').toString();
      if (deletedAt != null || accStatus != 'active') {
        inactiveProfiles++;
      } else {
        activeProfiles++;
      }
      if (deletedAt != null) continue;

      liveUserCount++;
      final role = row['role']?.toString();
      final sid = row['school_id']?.toString();
      switch (role) {
        case 'super_admin':
          superAdmins++;
        case 'school_admin':
          schoolAdmins++;
          if (sid != null) admBySchool[sid] = (admBySchool[sid] ?? 0) + 1;
        case 'faculty':
          faculty++;
          if (sid != null) facBySchool[sid] = (facBySchool[sid] ?? 0) + 1;
        case 'student':
          students++;
          if (sid != null) stuBySchool[sid] = (stuBySchool[sid] ?? 0) + 1;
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
          if (sid != null) {
            active7dBySchool[sid] = (active7dBySchool[sid] ?? 0) + 1;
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

    final cmpList = (rpcSummary['schools_comparison'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final cmpById = {for (final m in cmpList) m['id']?.toString(): m};

    final schoolSummaries = schools.map((s) {
      final cmp = cmpById[s.id];
      return SchoolUsageSummary(
        school: s,
        studentCount:
            (cmp?['students_count'] as num?)?.toInt() ?? (stuBySchool[s.id] ?? 0),
        facultyCount:
            (cmp?['faculty_count'] as num?)?.toInt() ?? (facBySchool[s.id] ?? 0),
        adminCount: admBySchool[s.id] ?? 0,
        departmentCount: (cmp?['departments_count'] as num?)?.toInt() ?? 0,
        activeUsers7d: active7dBySchool[s.id] ?? 0,
        avgAttendancePct:
            (cmp?['avg_attendance_pct'] as num?)?.toDouble() ?? 100.0,
        publishedExams: (cmp?['published_exams'] as num?)?.toInt() ?? 0,
        pendingLeaves: (cmp?['pending_leaves'] as num?)?.toInt() ?? 0,
      );
    }).toList();

    return PlatformAnalytics(
      metrics: PlatformMetrics(
        totalSchools: schools.length,
        activeSchools: activeSchools,
        suspendedSchools: suspendedSchools,
        totalUsers: liveUserCount,
        superAdmins: superAdmins,
        schoolAdmins: schoolAdmins,
        facultyCount: faculty,
        studentCount: students,
      ),
      activeUsers24h: active24h,
      activeUsers7d: active7d,
      newUsers7d: newUsers7d,
      newUsersPrev7d: newUsersPrev7d,
      omrEnabledSchools: omrEnabled,
      aiEnabledSchools: aiEnabled,
      quizzesEnabledSchools: quizzesEnabled,
      feesEnabledSchools: feesEnabled,
      certificatesEnabledSchools: certsEnabled,
      outboxProcessed: outboxProcessed,
      outboxPending: outboxPending,
      outboxFailed: outboxFailed,
      dailyActivity: dailyActivity,
      schools: schoolSummaries,
      activeProfiles: activeProfiles,
      inactiveProfiles: inactiveProfiles,
      invitedProfiles: invitedProfiles,
      activatedProfiles: activatedProfiles,
      totalAuditEvents7d: totalAuditEvents7d,
      pendingCrossSchoolRequests:
          (rpcSummary['pending_cross_school_requests'] as num?)?.toInt() ?? 0,
      pendingExamApprovals:
          (rpcSummary['pending_exam_approvals'] as num?)?.toInt() ?? 0,
      totalDepartments:
          (rpcSummary['total_departments'] as num?)?.toInt() ?? 0,
      totalExams: (rpcSummary['total_exams'] as num?)?.toInt() ?? 0,
      collegeBroadcasts:
          (rpcSummary['college_broadcasts'] as num?)?.toInt() ?? 0,
    );
  }

  String _dayKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> createSchoolWithAdmin({
    required String name,
    required String code,
    String? description,
    String? contactEmail,
    String? contactPhone,
    double attendanceThresholdPct = 75.0,
    bool omrEnabled = true,
    bool aiEnabled = true,
    int? maxStudents,
    int? maxFaculty,
    required String adminName,
    required String adminEmail,
    required String adminTempPassword,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'create-school',
        body: {
          'name': name.trim(),
          'code': code.trim().toLowerCase(),
          if (description?.trim().isNotEmpty == true)
            'description': description!.trim(),
          if (contactEmail?.trim().isNotEmpty == true)
            'contact_email': contactEmail!.trim(),
          if (contactPhone?.trim().isNotEmpty == true)
            'contact_phone': contactPhone!.trim(),
          'attendance_threshold_pct': attendanceThresholdPct,
          'omr_enabled': omrEnabled,
          'ai_enabled': aiEnabled,
          'max_students': ?maxStudents,
          'max_faculty': ?maxFaculty,
          'admin_name': adminName.trim(),
          'admin_email': adminEmail.trim().toLowerCase(),
          'admin_temp_password': adminTempPassword,
        },
      );
      final data =
          res.data is Map ? Map<String, dynamic>.from(res.data as Map) : {};
      if (res.status >= 400 || data['error'] != null) {
        throw AppFailure(data['error']?.toString() ?? 'Create school failed');
      }
    } on FunctionException catch (e) {
      final details = e.details;
      throw AppFailure(
        details is Map && details['error'] != null
            ? details['error'].toString()
            : 'Failed to create school',
      );
    }
  }

  Future<List<Map<String, dynamic>>> searchUsersAcrossPlatform(
      String query) async {
    final q = query.trim();
    var req = _client
        .from('profiles')
        .select(
          'id, role, full_name, email, status, school_id, created_at, schools(name, code)',
        )
        .isFilter('deleted_at', null);
    if (q.isNotEmpty) {
      req = req.or('full_name.ilike.%$q%,email.ilike.%$q%');
    }
    final rows = await req.order('created_at', ascending: false).limit(60);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> updateSchoolGovernance(SchoolModel school) async {
    await _client.from('schools').update({
      'name': school.name.trim(),
      'description': school.description?.trim().isEmpty == true
          ? null
          : school.description?.trim(),
      'address':
          school.address?.trim().isEmpty == true ? null : school.address?.trim(),
      'contact_email': school.contactEmail?.trim().isEmpty == true
          ? null
          : school.contactEmail?.trim(),
      'contact_phone': school.contactPhone?.trim().isEmpty == true
          ? null
          : school.contactPhone?.trim(),
      'attendance_threshold_pct': school.attendanceThresholdPct,
      'attendance_edit_window_hours': school.attendanceEditWindowHours,
      'status': school.status,
      'omr_enabled': school.omrEnabled,
      'ai_enabled': school.aiEnabled,
      'quizzes_enabled': school.quizzesEnabled,
      'fees_enabled': school.feesEnabled,
      'certificates_enabled': school.certificatesEnabled,
      'admissions_enabled': school.admissionsEnabled,
      'hostel_enabled': school.hostelEnabled,
      'transport_enabled': school.transportEnabled,
      'library_enabled': school.libraryEnabled,
      'placements_enabled': school.placementsEnabled,
      'allow_policy_overrides': school.allowPolicyOverrides,
      'max_students': school.maxStudents,
      'max_faculty': school.maxFaculty,
      'storage_quota_mb': school.storageQuotaMb,
      'maintenance_enabled': school.maintenanceEnabled,
      'maintenance_message': school.maintenanceMessage,
      'maintenance_ends_at':
          school.maintenanceEndsAt?.toUtc().toIso8601String(),
      'omr_auto_validate': school.omrAutoValidate,
      'leave_approval_levels': school.leaveApprovalLevels,
    }).eq('id', school.id);
  }

  Future<void> softDeleteSchool(String schoolId) async {
    await _client
        .from('schools')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', schoolId);
  }

  Future<void> restoreSchool(String schoolId) async {
    await _client.from('schools').update({'deleted_at': null}).eq('id', schoolId);
  }

  Future<void> provisionSchoolAdmin({
    required String schoolId,
    required String fullName,
    required String email,
    required String temporaryPassword,
    bool replaceExisting = false,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'provision-user',
        body: {
          'role': 'school_admin',
          'school_id': schoolId,
          'full_name': fullName.trim(),
          'email': email.trim().toLowerCase(),
          'temporary_password': temporaryPassword,
          'replace_existing': replaceExisting,
        },
      );
      final data =
          res.data is Map ? Map<String, dynamic>.from(res.data as Map) : {};
      if (res.status >= 400 || data['error'] != null) {
        throw AppFailure(data['error']?.toString() ?? 'Provision failed');
      }
    } on FunctionException catch (e) {
      final details = e.details;
      throw AppFailure(
        details is Map && details['error'] != null
            ? details['error'].toString()
            : 'Failed to provision School Admin',
      );
    }
  }

  Future<List<Map<String, dynamic>>> fetchSchoolAdmins(String schoolId) async {
    final rows = await _client
        .from('profiles')
        .select('id, full_name, email, status, last_login_at, must_change_password')
        .eq('school_id', schoolId)
        .eq('role', 'school_admin')
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> suspendOrActivateProfile(String profileId, String status) async {
    await _client
        .from('profiles')
        .update({'status': status})
        .eq('id', profileId);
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
    required String schoolId,
    required String reason,
  }) async {
    final res = await _client.functions.invoke(
      'impersonate-school',
      body: {
        'school_id': schoolId,
        'action': 'start',
        'reason': reason,
      },
    );
    final data = Map<String, dynamic>.from(res.data as Map);
    if (res.status >= 400 || data['error'] != null) {
      throw AppFailure(data['error']?.toString() ?? 'Impersonation failed');
    }
    final schMap = Map<String, dynamic>.from(data['school'] as Map);
    return ImpersonationState(
      schoolId: schMap['id'] as String,
      schoolName: schMap['name'] as String,
      schoolCode: schMap['code'] as String,
      school: SchoolModel.fromJson(schMap),
      admins: (data['admins'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
    );
  }

  Future<void> stopImpersonation(String schoolId) async {
    await _client.functions.invoke(
      'impersonate-school',
      body: {'school_id': schoolId, 'action': 'stop'},
    );
  }

  Future<List<Map<String, dynamic>>> fetchCrossSchoolRequests({
    String? status,
    String? schoolId,
  }) async {
    var query = _client.from('cross_school_requests').select('''
      id, request_type, status, reason, decision_note, created_at, executed_at,
      source_school_id, target_school_id, student_id, faculty_id,
      source_school:schools!cross_school_requests_source_school_id_fkey(name, code),
      target_school:schools!cross_school_requests_target_school_id_fkey(name, code),
      students(pin_number, profiles(full_name)),
      faculty(employee_id, profiles(full_name)),
      subjects(name, code)
    ''');
    if (status != null && status.isNotEmpty) {
      query = query.eq('status', status);
    }
    if (schoolId != null && schoolId.isNotEmpty) {
      query = query.or('source_school_id.eq.$schoolId,target_school_id.eq.$schoolId');
    }
    final rows = await query.order('created_at', ascending: false).limit(100);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> decideCrossSchoolRequest({
    required String requestId,
    required String decision,
    String? note,
  }) async {
    final res = await _client.rpc('decide_cross_school_request', params: {
      'p_request_id': requestId,
      'p_decision': decision,
      'p_note': note?.trim(),
    });
    return res is Map ? Map<String, dynamic>.from(res) : {'ok': true};
  }

  Future<List<Map<String, dynamic>>> fetchPendingExamApprovals() async {
    final rows = await _client
        .from('exams')
        .select('id, name, exam_type, start_date, end_date, status, school_id, schools(name, code), terms(name)')
        .eq('status', 'pending_super_admin')
        .order('updated_at', ascending: false);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> approveAndPublishExam(String examId) async {
    final res = await _client.rpc('publish_exam', params: {'p_exam_id': examId});
    return res is Map ? Map<String, dynamic>.from(res) : {'ok': true};
  }

  Future<List<AuditLogModel>> fetchAuditLogs({
    String? schoolId,
    String? entity,
    String? action,
    int limit = 150,
  }) async {
    var query = _client.from('audit_logs').select();
    if (schoolId != null && schoolId.isNotEmpty) {
      query = query.eq('school_id', schoolId);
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
    String? schoolId,
  }) async {
    final res = await _client.rpc('broadcast_platform_announcement', params: {
      'p_title': title.trim(),
      'p_body': body.trim(),
      'p_school_id': schoolId,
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
    final res =
        await _client.functions.invoke('process-events', body: {'limit': 50});
    if (res.status >= 400) {
      throw const AppFailure('Outbox worker invocation failed');
    }
    return res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> fetchGlobalOmrTemplates() async {
    final rows = await _client
        .from('omr_templates')
        .select()
        .order('question_count');
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createGlobalOmrTemplate({
    required String name,
    required int questionCount,
    required int optionCount,
    required int pinDigits,
    required List<String> setOptions,
  }) async {
    await _client.from('omr_templates').insert({
      'school_id': null,
      'name': name.trim(),
      'question_count': questionCount,
      'option_count': optionCount,
      'pin_digits': pinDigits,
      'set_options': setOptions,
      'is_global': true,
      'answer_key_json': <String, dynamic>{},
      'template_spec_json': <String, dynamic>{
        'questions': questionCount,
        'options': optionCount,
        'pinDigits': pinDigits,
        'sets': setOptions,
      },
    });
  }

  Future<void> updateVisibilityControls(
    Map<String, dynamic> visibilityControlsJson,
  ) async {
    await _client.from('institution_settings').update({
      'visibility_controls_json': visibilityControlsJson,
      'updated_by': _client.auth.currentUser?.id,
    }).eq('id', 1);
  }

  Future<void> updateSchoolVisibilityOverrides({
    required String schoolId,
    required Map<String, dynamic> visibilityControlsJson,
  }) async {
    await _client.from('schools').update({
      'visibility_controls_json': visibilityControlsJson,
    }).eq('id', schoolId);
  }

  Future<List<Map<String, dynamic>>> fetchCollegeAcademicYears() async {
    final rows = await _client
        .from('academic_years')
        .select()
        .isFilter('school_id', null)
        .order('start_date', ascending: false);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createCollegeAcademicYear({
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    bool isCurrent = false,
  }) async {
    if (isCurrent) {
      await _client
          .from('academic_years')
          .update({'is_current': false})
          .isFilter('school_id', null);
    }
    await _client.from('academic_years').insert({
      'school_id': null,
      'name': name.trim(),
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'is_current': isCurrent,
      'is_archived': false,
    });
  }

  Future<void> setCurrentCollegeAcademicYear(String id) async {
    await _client
        .from('academic_years')
        .update({'is_current': false})
        .isFilter('school_id', null);
    await _client
        .from('academic_years')
        .update({'is_current': true})
        .eq('id', id);
  }

  Future<List<Map<String, dynamic>>> fetchCollegeTerms() async {
    final rows = await _client
        .from('terms')
        .select('*, academic_years(name)')
        .isFilter('school_id', null)
        .order('start_date', ascending: false)
        .order('term_number');
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createCollegeTerm({
    required String academicYearId,
    required String name,
    required int termNumber,
    required DateTime startDate,
    required DateTime endDate,
    bool isCurrent = false,
  }) async {
    if (isCurrent) {
      await _client
          .from('terms')
          .update({'is_current': false})
          .isFilter('school_id', null);
    }
    await _client.from('terms').insert({
      'school_id': null,
      'academic_year_id': academicYearId,
      'name': name.trim(),
      'term_number': termNumber,
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'is_current': isCurrent,
    });
  }

  Future<void> setCurrentCollegeTerm(String id) async {
    await _client
        .from('terms')
        .update({'is_current': false})
        .isFilter('school_id', null);
    await _client.from('terms').update({'is_current': true}).eq('id', id);
  }

  Future<List<Map<String, dynamic>>> fetchCollegeHolidays() async {
    final rows = await _client
        .from('holidays')
        .select()
        .isFilter('school_id', null)
        .order('holiday_date', ascending: true);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> addCollegeHoliday({
    required DateTime holidayDate,
    required String title,
    String holidayType = 'public',
  }) async {
    await _client.from('holidays').insert({
      'school_id': null,
      'holiday_date': holidayDate.toIso8601String().split('T').first,
      'title': title.trim(),
      'holiday_type': holidayType,
    });
  }

  Future<void> deleteCollegeHoliday(String id) async {
    await _client.from('holidays').delete().eq('id', id);
  }

  Future<List<Map<String, dynamic>>> fetchCollegeGradingSchemes() async {
    final rows = await _client
        .from('grading_schemes')
        .select()
        .isFilter('school_id', null)
        .order('created_at', ascending: false);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createCollegeGradingScheme({
    required String name,
    required List<Map<String, dynamic>> rulesJson,
    bool isDefault = true,
  }) async {
    if (isDefault) {
      await _client
          .from('grading_schemes')
          .update({'is_default': false})
          .isFilter('school_id', null);
    }
    await _client.from('grading_schemes').insert({
      'school_id': null,
      'name': name.trim(),
      'rules_json': rulesJson,
      'is_default': isDefault,
    });
  }

  Future<List<Map<String, dynamic>>> fetchCollegeCertificateTemplates() async {
    final rows = await _client
        .from('certificate_templates')
        .select()
        .isFilter('school_id', null)
        .order('created_at', ascending: false);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createCollegeCertificateTemplate({
    required String name,
    required String templateType,
    required String templateHtml,
  }) async {
    await _client.from('certificate_templates').insert({
      'school_id': null,
      'name': name.trim(),
      'template_type': templateType,
      'template_html': templateHtml.trim(),
      'is_active': true,
    });
  }

  Future<void> toggleCollegeCertificateTemplate(String id, bool active) async {
    await _client
        .from('certificate_templates')
        .update({'is_active': active})
        .eq('id', id);
  }
}
