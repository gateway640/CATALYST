// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'super_admin_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InstitutionModel _$InstitutionModelFromJson(Map<String, dynamic> json) =>
    _InstitutionModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      shortCode: json['short_code'] as String? ?? 'CAT',
      logoPath: json['logo_path'] as String?,
      address: json['address'] as String?,
      contactEmail: json['contact_email'] as String?,
      contactPhone: json['contact_phone'] as String?,
      website: json['website'] as String?,
      timezone: json['timezone'] as String? ?? 'Asia/Kolkata',
      pinLength: (json['pin_length'] as num?)?.toInt() ?? 10,
      pinFormatHint: json['pin_format_hint'] as String?,
      bootstrappedAt: json['bootstrapped_at'] == null
          ? null
          : DateTime.parse(json['bootstrapped_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$InstitutionModelToJson(_InstitutionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'short_code': instance.shortCode,
      'logo_path': instance.logoPath,
      'address': instance.address,
      'contact_email': instance.contactEmail,
      'contact_phone': instance.contactPhone,
      'website': instance.website,
      'timezone': instance.timezone,
      'pin_length': instance.pinLength,
      'pin_format_hint': instance.pinFormatHint,
      'bootstrapped_at': instance.bootstrappedAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_InstitutionSettingsModel _$InstitutionSettingsModelFromJson(
  Map<String, dynamic> json,
) => _InstitutionSettingsModel(
  id: (json['id'] as num).toInt(),
  maintenanceEnabled: json['maintenance_enabled'] as bool? ?? false,
  maintenanceMessage: json['maintenance_message'] as String,
  maintenanceEndsAt: json['maintenance_ends_at'] == null
      ? null
      : DateTime.parse(json['maintenance_ends_at'] as String),
  minAppVersion: json['min_app_version'] as String? ?? '1.0.0',
  platformAnnouncement: json['platform_announcement'] as String?,
  attendanceThresholdPct:
      (json['attendance_threshold_pct'] as num?)?.toDouble() ?? 75.0,
  attendanceEditWindowHours:
      (json['attendance_edit_window_hours'] as num?)?.toInt() ?? 24,
  allowSchoolPolicyOverrides:
      json['allow_school_policy_overrides'] as bool? ?? false,
  requireSuperAdminResultApproval:
      json['require_super_admin_result_approval'] as bool? ?? false,
  crossSchoolApprovalMode:
      json['cross_school_approval_mode'] as String? ?? 'either_or_super',
  visibilityControlsJson:
      json['visibility_controls_json'] as Map<String, dynamic>?,
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$InstitutionSettingsModelToJson(
  _InstitutionSettingsModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'maintenance_enabled': instance.maintenanceEnabled,
  'maintenance_message': instance.maintenanceMessage,
  'maintenance_ends_at': instance.maintenanceEndsAt?.toIso8601String(),
  'min_app_version': instance.minAppVersion,
  'platform_announcement': instance.platformAnnouncement,
  'attendance_threshold_pct': instance.attendanceThresholdPct,
  'attendance_edit_window_hours': instance.attendanceEditWindowHours,
  'allow_school_policy_overrides': instance.allowSchoolPolicyOverrides,
  'require_super_admin_result_approval':
      instance.requireSuperAdminResultApproval,
  'cross_school_approval_mode': instance.crossSchoolApprovalMode,
  'visibility_controls_json': instance.visibilityControlsJson,
  'updated_at': instance.updatedAt?.toIso8601String(),
};

_SchoolModel _$SchoolModelFromJson(Map<String, dynamic> json) => _SchoolModel(
  id: json['id'] as String,
  name: json['name'] as String,
  code: json['code'] as String,
  description: json['description'] as String?,
  logoPath: json['logo_path'] as String?,
  address: json['address'] as String?,
  contactEmail: json['contact_email'] as String?,
  contactPhone: json['contact_phone'] as String?,
  pinLength: (json['pin_length'] as num?)?.toInt() ?? 10,
  attendanceThresholdPct:
      (json['attendance_threshold_pct'] as num?)?.toDouble() ?? 75.0,
  attendanceEditWindowHours:
      (json['attendance_edit_window_hours'] as num?)?.toInt() ?? 24,
  status: json['status'] as String? ?? 'active',
  omrEnabled: json['omr_enabled'] as bool? ?? true,
  aiEnabled: json['ai_enabled'] as bool? ?? true,
  quizzesEnabled: json['quizzes_enabled'] as bool? ?? true,
  feesEnabled: json['fees_enabled'] as bool? ?? true,
  certificatesEnabled: json['certificates_enabled'] as bool? ?? true,
  admissionsEnabled: json['admissions_enabled'] as bool? ?? true,
  hostelEnabled: json['hostel_enabled'] as bool? ?? true,
  transportEnabled: json['transport_enabled'] as bool? ?? true,
  libraryEnabled: json['library_enabled'] as bool? ?? true,
  placementsEnabled: json['placements_enabled'] as bool? ?? true,
  allowPolicyOverrides: json['allow_policy_overrides'] as bool? ?? false,
  maxStudents: (json['max_students'] as num?)?.toInt(),
  maxFaculty: (json['max_faculty'] as num?)?.toInt(),
  storageQuotaMb: (json['storage_quota_mb'] as num?)?.toInt() ?? 4096,
  maintenanceEnabled: json['maintenance_enabled'] as bool? ?? false,
  maintenanceMessage: json['maintenance_message'] as String?,
  maintenanceEndsAt: json['maintenance_ends_at'] == null
      ? null
      : DateTime.parse(json['maintenance_ends_at'] as String),
  omrAutoValidate: json['omr_auto_validate'] as bool? ?? false,
  leaveApprovalLevels: (json['leave_approval_levels'] as num?)?.toInt() ?? 1,
  visibilityControlsJson:
      json['visibility_controls_json'] as Map<String, dynamic>?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  deletedAt: json['deleted_at'] == null
      ? null
      : DateTime.parse(json['deleted_at'] as String),
);

Map<String, dynamic> _$SchoolModelToJson(_SchoolModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'description': instance.description,
      'logo_path': instance.logoPath,
      'address': instance.address,
      'contact_email': instance.contactEmail,
      'contact_phone': instance.contactPhone,
      'pin_length': instance.pinLength,
      'attendance_threshold_pct': instance.attendanceThresholdPct,
      'attendance_edit_window_hours': instance.attendanceEditWindowHours,
      'status': instance.status,
      'omr_enabled': instance.omrEnabled,
      'ai_enabled': instance.aiEnabled,
      'quizzes_enabled': instance.quizzesEnabled,
      'fees_enabled': instance.feesEnabled,
      'certificates_enabled': instance.certificatesEnabled,
      'admissions_enabled': instance.admissionsEnabled,
      'hostel_enabled': instance.hostelEnabled,
      'transport_enabled': instance.transportEnabled,
      'library_enabled': instance.libraryEnabled,
      'placements_enabled': instance.placementsEnabled,
      'allow_policy_overrides': instance.allowPolicyOverrides,
      'max_students': instance.maxStudents,
      'max_faculty': instance.maxFaculty,
      'storage_quota_mb': instance.storageQuotaMb,
      'maintenance_enabled': instance.maintenanceEnabled,
      'maintenance_message': instance.maintenanceMessage,
      'maintenance_ends_at': instance.maintenanceEndsAt?.toIso8601String(),
      'omr_auto_validate': instance.omrAutoValidate,
      'leave_approval_levels': instance.leaveApprovalLevels,
      'visibility_controls_json': instance.visibilityControlsJson,
      'created_at': instance.createdAt?.toIso8601String(),
      'deleted_at': instance.deletedAt?.toIso8601String(),
    };

_AuditLogModel _$AuditLogModelFromJson(Map<String, dynamic> json) =>
    _AuditLogModel(
      id: json['id'] as String,
      actorId: json['actor_id'] as String?,
      actorRole: json['actor_role'] as String?,
      schoolId: json['school_id'] as String?,
      action: json['action'] as String,
      entity: json['entity'] as String,
      entityId: json['entity_id'] as String?,
      beforeJson: json['before_json'] as Map<String, dynamic>?,
      afterJson: json['after_json'] as Map<String, dynamic>?,
      ipAddress: json['ip_address'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$AuditLogModelToJson(_AuditLogModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'actor_id': instance.actorId,
      'actor_role': instance.actorRole,
      'school_id': instance.schoolId,
      'action': instance.action,
      'entity': instance.entity,
      'entity_id': instance.entityId,
      'before_json': instance.beforeJson,
      'after_json': instance.afterJson,
      'ip_address': instance.ipAddress,
      'created_at': instance.createdAt.toIso8601String(),
    };
