// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BootStatus _$BootStatusFromJson(Map<String, dynamic> json) => _BootStatus(
  authenticated: json['authenticated'] as bool? ?? false,
  userId: json['user_id'] as String?,
  role: json['role'] as String?,
  collegeId: json['college_id'] as String?,
  fullName: json['full_name'] as String?,
  profileStatus: json['profile_status'] as String?,
  isDeleted: json['is_deleted'] as bool? ?? false,
  mustChangePassword: json['must_change_password'] as bool? ?? false,
  consentAccepted: json['consent_accepted'] as bool? ?? false,
  globalMaintenance: json['global_maintenance'] as bool? ?? false,
  globalMessage: json['global_message'] as String?,
  globalEndsAt: json['global_ends_at'] == null
      ? null
      : DateTime.parse(json['global_ends_at'] as String),
  collegeMaintenance: json['college_maintenance'] as bool? ?? false,
  collegeMessage: json['college_message'] as String?,
  collegeEndsAt: json['college_ends_at'] == null
      ? null
      : DateTime.parse(json['college_ends_at'] as String),
  collegeStatus: json['college_status'] as String?,
  collegeFlags: json['college_flags'] as Map<String, dynamic>?,
  minAppVersion: json['min_app_version'] as String? ?? '1.0.0',
  platformAnnouncement: json['platform_announcement'] as String?,
);

Map<String, dynamic> _$BootStatusToJson(_BootStatus instance) =>
    <String, dynamic>{
      'authenticated': instance.authenticated,
      'user_id': instance.userId,
      'role': instance.role,
      'college_id': instance.collegeId,
      'full_name': instance.fullName,
      'profile_status': instance.profileStatus,
      'is_deleted': instance.isDeleted,
      'must_change_password': instance.mustChangePassword,
      'consent_accepted': instance.consentAccepted,
      'global_maintenance': instance.globalMaintenance,
      'global_message': instance.globalMessage,
      'global_ends_at': instance.globalEndsAt?.toIso8601String(),
      'college_maintenance': instance.collegeMaintenance,
      'college_message': instance.collegeMessage,
      'college_ends_at': instance.collegeEndsAt?.toIso8601String(),
      'college_status': instance.collegeStatus,
      'college_flags': instance.collegeFlags,
      'min_app_version': instance.minAppVersion,
      'platform_announcement': instance.platformAnnouncement,
    };
