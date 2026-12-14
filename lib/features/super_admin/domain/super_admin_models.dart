import 'package:freezed_annotation/freezed_annotation.dart';

part 'super_admin_models.freezed.dart';
part 'super_admin_models.g.dart';

@freezed
abstract class InstitutionModel with _$InstitutionModel {
  const factory InstitutionModel({
    required int id,
    required String name,
    @JsonKey(name: 'short_code') @Default('CAT') String shortCode,
    @JsonKey(name: 'logo_path') String? logoPath,
    String? address,
    @JsonKey(name: 'contact_email') String? contactEmail,
    @JsonKey(name: 'contact_phone') String? contactPhone,
    String? website,
    @Default('Asia/Kolkata') String timezone,
    @JsonKey(name: 'pin_length') @Default(10) int pinLength,
    @JsonKey(name: 'pin_format_hint') String? pinFormatHint,
    @JsonKey(name: 'bootstrapped_at') DateTime? bootstrappedAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _InstitutionModel;

  factory InstitutionModel.fromJson(Map<String, dynamic> json) =>
      _$InstitutionModelFromJson(json);
}

@freezed
abstract class InstitutionSettingsModel with _$InstitutionSettingsModel {
  const factory InstitutionSettingsModel({
    required int id,
    @JsonKey(name: 'maintenance_enabled') @Default(false) bool maintenanceEnabled,
    @JsonKey(name: 'maintenance_message') required String maintenanceMessage,
    @JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt,
    @JsonKey(name: 'min_app_version') @Default('1.0.0') String minAppVersion,
    @JsonKey(name: 'platform_announcement') String? platformAnnouncement,
    @JsonKey(name: 'attendance_threshold_pct')
    @Default(75.0)
    double attendanceThresholdPct,
    @JsonKey(name: 'attendance_edit_window_hours')
    @Default(24)
    int attendanceEditWindowHours,
    @JsonKey(name: 'allow_school_policy_overrides')
    @Default(false)
    bool allowSchoolPolicyOverrides,
    @JsonKey(name: 'require_super_admin_result_approval')
    @Default(false)
    bool requireSuperAdminResultApproval,
    @JsonKey(name: 'cross_school_approval_mode')
    @Default('either_or_super')
    String crossSchoolApprovalMode,
    @JsonKey(name: 'visibility_controls_json')
    Map<String, dynamic>? visibilityControlsJson,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _InstitutionSettingsModel;

  factory InstitutionSettingsModel.fromJson(Map<String, dynamic> json) =>
      _$InstitutionSettingsModelFromJson(json);
}

@freezed
abstract class SchoolModel with _$SchoolModel {
  const factory SchoolModel({
    required String id,
    required String name,
    required String code,
    String? description,
    @JsonKey(name: 'logo_path') String? logoPath,
    String? address,
    @JsonKey(name: 'contact_email') String? contactEmail,
    @JsonKey(name: 'contact_phone') String? contactPhone,
    @JsonKey(name: 'pin_length') @Default(10) int pinLength,
    @JsonKey(name: 'attendance_threshold_pct')
    @Default(75.0)
    double attendanceThresholdPct,
    @JsonKey(name: 'attendance_edit_window_hours')
    @Default(24)
    int attendanceEditWindowHours,
    @Default('active') String status,
    @JsonKey(name: 'omr_enabled') @Default(true) bool omrEnabled,
    @JsonKey(name: 'ai_enabled') @Default(true) bool aiEnabled,
    @JsonKey(name: 'quizzes_enabled') @Default(true) bool quizzesEnabled,
    @JsonKey(name: 'fees_enabled') @Default(true) bool feesEnabled,
    @JsonKey(name: 'certificates_enabled') @Default(true) bool certificatesEnabled,
    @JsonKey(name: 'admissions_enabled') @Default(true) bool admissionsEnabled,
    @JsonKey(name: 'hostel_enabled') @Default(true) bool hostelEnabled,
    @JsonKey(name: 'transport_enabled') @Default(true) bool transportEnabled,
    @JsonKey(name: 'library_enabled') @Default(true) bool libraryEnabled,
    @JsonKey(name: 'placements_enabled') @Default(true) bool placementsEnabled,
    @JsonKey(name: 'allow_policy_overrides')
    @Default(false)
    bool allowPolicyOverrides,
    @JsonKey(name: 'max_students') int? maxStudents,
    @JsonKey(name: 'max_faculty') int? maxFaculty,
    @JsonKey(name: 'storage_quota_mb') @Default(4096) int storageQuotaMb,
    @JsonKey(name: 'maintenance_enabled') @Default(false) bool maintenanceEnabled,
    @JsonKey(name: 'maintenance_message') String? maintenanceMessage,
    @JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt,
    @JsonKey(name: 'omr_auto_validate') @Default(false) bool omrAutoValidate,
    @JsonKey(name: 'leave_approval_levels') @Default(1) int leaveApprovalLevels,
    @JsonKey(name: 'visibility_controls_json')
    Map<String, dynamic>? visibilityControlsJson,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'deleted_at') DateTime? deletedAt,
  }) = _SchoolModel;

  factory SchoolModel.fromJson(Map<String, dynamic> json) =>
      _$SchoolModelFromJson(json);
}

@freezed
abstract class AuditLogModel with _$AuditLogModel {
  const factory AuditLogModel({
    required String id,
    @JsonKey(name: 'actor_id') String? actorId,
    @JsonKey(name: 'actor_role') String? actorRole,
    @JsonKey(name: 'school_id') String? schoolId,
    required String action,
    required String entity,
    @JsonKey(name: 'entity_id') String? entityId,
    @JsonKey(name: 'before_json') Map<String, dynamic>? beforeJson,
    @JsonKey(name: 'after_json') Map<String, dynamic>? afterJson,
    @JsonKey(name: 'ip_address') String? ipAddress,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _AuditLogModel;

  factory AuditLogModel.fromJson(Map<String, dynamic> json) =>
      _$AuditLogModelFromJson(json);
}

@freezed
abstract class PlatformMetrics with _$PlatformMetrics {
  const factory PlatformMetrics({
    required int totalSchools,
    required int activeSchools,
    required int suspendedSchools,
    required int totalUsers,
    required int superAdmins,
    required int schoolAdmins,
    required int facultyCount,
    required int studentCount,
  }) = _PlatformMetrics;
}

@freezed
abstract class ImpersonationState with _$ImpersonationState {
  const factory ImpersonationState({
    required String schoolId,
    required String schoolName,
    required String schoolCode,
    required SchoolModel? school,
    required List<Map<String, dynamic>> admins,
  }) = _ImpersonationState;
}

class DailyPlatformActivity {
  const DailyPlatformActivity({
    required this.label,
    required this.dateKey,
    required this.auditActions,
    required this.newUsers,
    this.alertEvents = 0,
  });

  final String label;
  final String dateKey;
  final int auditActions;
  final int newUsers;
  final int alertEvents;
}

class SchoolUsageSummary {
  const SchoolUsageSummary({
    required this.school,
    required this.studentCount,
    required this.facultyCount,
    required this.adminCount,
    required this.departmentCount,
    required this.activeUsers7d,
    this.avgAttendancePct = 100.0,
    this.publishedExams = 0,
    this.pendingLeaves = 0,
  });

  final SchoolModel school;
  final int studentCount;
  final int facultyCount;
  final int adminCount;
  final int departmentCount;
  final int activeUsers7d;
  final double avgAttendancePct;
  final int publishedExams;
  final int pendingLeaves;

  int get totalUsers => studentCount + facultyCount + adminCount;
  String get status => school.status;

  int get enabledModulesCount => [
        school.omrEnabled,
        school.aiEnabled,
        school.quizzesEnabled,
        school.feesEnabled,
        school.certificatesEnabled,
        school.admissionsEnabled,
        school.hostelEnabled,
        school.transportEnabled,
        school.libraryEnabled,
        school.placementsEnabled,
      ].where((e) => e).length;
}

class PlatformAnalytics {
  const PlatformAnalytics({
    required this.metrics,
    required this.activeUsers24h,
    required this.activeUsers7d,
    required this.newUsers7d,
    required this.newUsersPrev7d,
    required this.omrEnabledSchools,
    required this.aiEnabledSchools,
    required this.quizzesEnabledSchools,
    required this.feesEnabledSchools,
    required this.certificatesEnabledSchools,
    required this.outboxProcessed,
    required this.outboxPending,
    required this.outboxFailed,
    required this.dailyActivity,
    required this.schools,
    this.activeProfiles = 0,
    this.inactiveProfiles = 0,
    this.invitedProfiles = 0,
    this.activatedProfiles = 0,
    this.totalAuditEvents7d = 0,
    this.pendingCrossSchoolRequests = 0,
    this.pendingExamApprovals = 0,
    this.totalDepartments = 0,
    this.totalExams = 0,
    this.collegeBroadcasts = 0,
  });

  final PlatformMetrics metrics;
  final int activeUsers24h;
  final int activeUsers7d;
  final int newUsers7d;
  final int newUsersPrev7d;
  final int omrEnabledSchools;
  final int aiEnabledSchools;
  final int quizzesEnabledSchools;
  final int feesEnabledSchools;
  final int certificatesEnabledSchools;
  final int outboxProcessed;
  final int outboxPending;
  final int outboxFailed;
  final List<DailyPlatformActivity> dailyActivity;
  final List<SchoolUsageSummary> schools;
  final int activeProfiles;
  final int inactiveProfiles;
  final int invitedProfiles;
  final int activatedProfiles;
  final int totalAuditEvents7d;
  final int pendingCrossSchoolRequests;
  final int pendingExamApprovals;
  final int totalDepartments;
  final int totalExams;
  final int collegeBroadcasts;
}
