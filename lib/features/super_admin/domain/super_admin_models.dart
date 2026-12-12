import 'package:freezed_annotation/freezed_annotation.dart';

part 'super_admin_models.freezed.dart';
part 'super_admin_models.g.dart';

@freezed
abstract class PlatformSettingsModel with _$PlatformSettingsModel {
  const factory PlatformSettingsModel({
    required int id,
    @JsonKey(name: 'maintenance_enabled') @Default(false) bool maintenanceEnabled,
    @JsonKey(name: 'maintenance_message') required String maintenanceMessage,
    @JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt,
    @JsonKey(name: 'min_app_version') @Default('1.0.0') String minAppVersion,
    @JsonKey(name: 'platform_announcement') String? platformAnnouncement,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _PlatformSettingsModel;

  factory PlatformSettingsModel.fromJson(Map<String, dynamic> json) =>
      _$PlatformSettingsModelFromJson(json);
}

@freezed
abstract class CollegeSettingsModel with _$CollegeSettingsModel {
  const factory CollegeSettingsModel({
    @JsonKey(name: 'college_id') required String collegeId,
    @Default('active') String status,
    @Default('trial') String plan,
    @JsonKey(name: 'trial_ends_at') DateTime? trialEndsAt,
    @JsonKey(name: 'omr_enabled') @Default(false) bool omrEnabled,
    @JsonKey(name: 'ai_enabled') @Default(false) bool aiEnabled,
    @JsonKey(name: 'quizzes_enabled') @Default(true) bool quizzesEnabled,
    @JsonKey(name: 'fees_enabled') @Default(true) bool feesEnabled,
    @JsonKey(name: 'certificates_enabled') @Default(true) bool certificatesEnabled,
    @JsonKey(name: 'max_students') @Default(500) int maxStudents,
    @JsonKey(name: 'max_faculty') @Default(50) int maxFaculty,
    @JsonKey(name: 'storage_quota_mb') @Default(2048) int storageQuotaMb,
    @JsonKey(name: 'maintenance_enabled') @Default(false) bool maintenanceEnabled,
    @JsonKey(name: 'maintenance_message') String? maintenanceMessage,
    @JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt,
  }) = _CollegeSettingsModel;

  factory CollegeSettingsModel.fromJson(Map<String, dynamic> json) =>
      _$CollegeSettingsModelFromJson(json);
}

@freezed
abstract class CollegeModel with _$CollegeModel {
  const factory CollegeModel({
    required String id,
    required String name,
    required String code,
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
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'deleted_at') DateTime? deletedAt,
    @JsonKey(name: 'college_settings') CollegeSettingsModel? settings,
  }) = _CollegeModel;

  factory CollegeModel.fromJson(Map<String, dynamic> json) =>
      _$CollegeModelFromJson(json);
}

@freezed
abstract class AuditLogModel with _$AuditLogModel {
  const factory AuditLogModel({
    required String id,
    @JsonKey(name: 'actor_id') String? actorId,
    @JsonKey(name: 'actor_role') String? actorRole,
    @JsonKey(name: 'college_id') String? collegeId,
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
    required int totalColleges,
    required int activeColleges,
    required int suspendedOrExpiredColleges,
    required int totalUsers,
    required int superAdmins,
    required int collegeAdmins,
    required int facultyCount,
    required int studentCount,
  }) = _PlatformMetrics;
}

@freezed
abstract class ImpersonationState with _$ImpersonationState {
  const factory ImpersonationState({
    required String collegeId,
    required String collegeName,
    required String collegeCode,
    required CollegeSettingsModel? settings,
    required List<Map<String, dynamic>> admins,
  }) = _ImpersonationState;
}
