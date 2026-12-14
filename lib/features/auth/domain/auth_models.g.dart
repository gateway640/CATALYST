// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BootStatus _$BootStatusFromJson(Map<String, dynamic> json) => _BootStatus(
  bootstrapped: json['bootstrapped'] as bool? ?? true,
  authenticated: json['authenticated'] as bool? ?? false,
  userId: json['user_id'] as String?,
  role: json['role'] as String?,
  schoolId: json['school_id'] as String?,
  fullName: json['full_name'] as String?,
  profileStatus: json['profile_status'] as String?,
  isDeleted: json['is_deleted'] as bool? ?? false,
  mustChangePassword: json['must_change_password'] as bool? ?? false,
  consentAccepted: json['consent_accepted'] as bool? ?? false,
  institutionName: json['institution_name'] as String? ?? 'Catalyst University',
  institutionShortCode: json['institution_short_code'] as String? ?? 'CAT',
  institutionLogoPath: json['institution_logo_path'] as String?,
  pinLength: (json['pin_length'] as num?)?.toInt() ?? 10,
  globalMaintenance: json['global_maintenance'] as bool? ?? false,
  globalMessage: json['global_message'] as String?,
  globalEndsAt: json['global_ends_at'] == null
      ? null
      : DateTime.parse(json['global_ends_at'] as String),
  schoolMaintenance: json['school_maintenance'] as bool? ?? false,
  schoolMessage: json['school_message'] as String?,
  schoolEndsAt: json['school_ends_at'] == null
      ? null
      : DateTime.parse(json['school_ends_at'] as String),
  schoolStatus: json['school_status'] as String?,
  schoolName: json['school_name'] as String?,
  schoolCode: json['school_code'] as String?,
  schoolFlags: json['school_flags'] as Map<String, dynamic>?,
  minAppVersion: json['min_app_version'] as String? ?? '1.0.0',
  platformAnnouncement: json['platform_announcement'] as String?,
  allowSchoolPolicyOverrides:
      json['allow_school_policy_overrides'] as bool? ?? false,
  requireSuperAdminResultApproval:
      json['require_super_admin_result_approval'] as bool? ?? false,
  crossSchoolApprovalMode:
      json['cross_school_approval_mode'] as String? ?? 'either_or_super',
  visibilityControls: json['visibility_controls'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$BootStatusToJson(_BootStatus instance) =>
    <String, dynamic>{
      'bootstrapped': instance.bootstrapped,
      'authenticated': instance.authenticated,
      'user_id': instance.userId,
      'role': instance.role,
      'school_id': instance.schoolId,
      'full_name': instance.fullName,
      'profile_status': instance.profileStatus,
      'is_deleted': instance.isDeleted,
      'must_change_password': instance.mustChangePassword,
      'consent_accepted': instance.consentAccepted,
      'institution_name': instance.institutionName,
      'institution_short_code': instance.institutionShortCode,
      'institution_logo_path': instance.institutionLogoPath,
      'pin_length': instance.pinLength,
      'global_maintenance': instance.globalMaintenance,
      'global_message': instance.globalMessage,
      'global_ends_at': instance.globalEndsAt?.toIso8601String(),
      'school_maintenance': instance.schoolMaintenance,
      'school_message': instance.schoolMessage,
      'school_ends_at': instance.schoolEndsAt?.toIso8601String(),
      'school_status': instance.schoolStatus,
      'school_name': instance.schoolName,
      'school_code': instance.schoolCode,
      'school_flags': instance.schoolFlags,
      'min_app_version': instance.minAppVersion,
      'platform_announcement': instance.platformAnnouncement,
      'allow_school_policy_overrides': instance.allowSchoolPolicyOverrides,
      'require_super_admin_result_approval':
          instance.requireSuperAdminResultApproval,
      'cross_school_approval_mode': instance.crossSchoolApprovalMode,
      'visibility_controls': instance.visibilityControls,
    };
