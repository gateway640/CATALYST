// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'super_admin_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlatformSettingsModel _$PlatformSettingsModelFromJson(
  Map<String, dynamic> json,
) => _PlatformSettingsModel(
  id: (json['id'] as num).toInt(),
  maintenanceEnabled: json['maintenance_enabled'] as bool? ?? false,
  maintenanceMessage: json['maintenance_message'] as String,
  maintenanceEndsAt: json['maintenance_ends_at'] == null
      ? null
      : DateTime.parse(json['maintenance_ends_at'] as String),
  minAppVersion: json['min_app_version'] as String? ?? '1.0.0',
  platformAnnouncement: json['platform_announcement'] as String?,
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$PlatformSettingsModelToJson(
  _PlatformSettingsModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'maintenance_enabled': instance.maintenanceEnabled,
  'maintenance_message': instance.maintenanceMessage,
  'maintenance_ends_at': instance.maintenanceEndsAt?.toIso8601String(),
  'min_app_version': instance.minAppVersion,
  'platform_announcement': instance.platformAnnouncement,
  'updated_at': instance.updatedAt?.toIso8601String(),
};

_CollegeSettingsModel _$CollegeSettingsModelFromJson(
  Map<String, dynamic> json,
) => _CollegeSettingsModel(
  collegeId: json['college_id'] as String,
  status: json['status'] as String? ?? 'active',
  plan: json['plan'] as String? ?? 'trial',
  trialEndsAt: json['trial_ends_at'] == null
      ? null
      : DateTime.parse(json['trial_ends_at'] as String),
  omrEnabled: json['omr_enabled'] as bool? ?? false,
  aiEnabled: json['ai_enabled'] as bool? ?? false,
  quizzesEnabled: json['quizzes_enabled'] as bool? ?? true,
  feesEnabled: json['fees_enabled'] as bool? ?? true,
  certificatesEnabled: json['certificates_enabled'] as bool? ?? true,
  maxStudents: (json['max_students'] as num?)?.toInt() ?? 500,
  maxFaculty: (json['max_faculty'] as num?)?.toInt() ?? 50,
  storageQuotaMb: (json['storage_quota_mb'] as num?)?.toInt() ?? 2048,
  maintenanceEnabled: json['maintenance_enabled'] as bool? ?? false,
  maintenanceMessage: json['maintenance_message'] as String?,
  maintenanceEndsAt: json['maintenance_ends_at'] == null
      ? null
      : DateTime.parse(json['maintenance_ends_at'] as String),
);

Map<String, dynamic> _$CollegeSettingsModelToJson(
  _CollegeSettingsModel instance,
) => <String, dynamic>{
  'college_id': instance.collegeId,
  'status': instance.status,
  'plan': instance.plan,
  'trial_ends_at': instance.trialEndsAt?.toIso8601String(),
  'omr_enabled': instance.omrEnabled,
  'ai_enabled': instance.aiEnabled,
  'quizzes_enabled': instance.quizzesEnabled,
  'fees_enabled': instance.feesEnabled,
  'certificates_enabled': instance.certificatesEnabled,
  'max_students': instance.maxStudents,
  'max_faculty': instance.maxFaculty,
  'storage_quota_mb': instance.storageQuotaMb,
  'maintenance_enabled': instance.maintenanceEnabled,
  'maintenance_message': instance.maintenanceMessage,
  'maintenance_ends_at': instance.maintenanceEndsAt?.toIso8601String(),
};

_CollegeModel _$CollegeModelFromJson(Map<String, dynamic> json) =>
    _CollegeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      logoPath: json['logo_path'] as String?,
      address: json['address'] as String?,
      contactEmail: json['contact_email'] as String?,
      contactPhone: json['contact_phone'] as String?,
      pinLength: (json['pin_length'] as num?)?.toInt() ?? 10,
      attendanceThresholdPct:
          (json['attendance_threshold_pct'] as num?)?.toDouble() ?? 75.0,
      attendanceEditWindowHours:
          (json['attendance_edit_window_hours'] as num?)?.toInt() ?? 24,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      deletedAt: json['deleted_at'] == null
          ? null
          : DateTime.parse(json['deleted_at'] as String),
      settings: json['college_settings'] == null
          ? null
          : CollegeSettingsModel.fromJson(
              json['college_settings'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$CollegeModelToJson(_CollegeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'logo_path': instance.logoPath,
      'address': instance.address,
      'contact_email': instance.contactEmail,
      'contact_phone': instance.contactPhone,
      'pin_length': instance.pinLength,
      'attendance_threshold_pct': instance.attendanceThresholdPct,
      'attendance_edit_window_hours': instance.attendanceEditWindowHours,
      'created_at': instance.createdAt?.toIso8601String(),
      'deleted_at': instance.deletedAt?.toIso8601String(),
      'college_settings': instance.settings,
    };

_AuditLogModel _$AuditLogModelFromJson(Map<String, dynamic> json) =>
    _AuditLogModel(
      id: json['id'] as String,
      actorId: json['actor_id'] as String?,
      actorRole: json['actor_role'] as String?,
      collegeId: json['college_id'] as String?,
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
      'college_id': instance.collegeId,
      'action': instance.action,
      'entity': instance.entity,
      'entity_id': instance.entityId,
      'before_json': instance.beforeJson,
      'after_json': instance.afterJson,
      'ip_address': instance.ipAddress,
      'created_at': instance.createdAt.toIso8601String(),
    };
