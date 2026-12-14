// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BootStatus {

 bool get bootstrapped; bool get authenticated;@JsonKey(name: 'user_id') String? get userId; String? get role;@JsonKey(name: 'school_id') String? get schoolId;@JsonKey(name: 'full_name') String? get fullName;@JsonKey(name: 'profile_status') String? get profileStatus;@JsonKey(name: 'is_deleted') bool get isDeleted;@JsonKey(name: 'must_change_password') bool get mustChangePassword;@JsonKey(name: 'consent_accepted') bool get consentAccepted;@JsonKey(name: 'institution_name') String get institutionName;@JsonKey(name: 'institution_short_code') String get institutionShortCode;@JsonKey(name: 'institution_logo_path') String? get institutionLogoPath;@JsonKey(name: 'pin_length') int get pinLength;@JsonKey(name: 'global_maintenance') bool get globalMaintenance;@JsonKey(name: 'global_message') String? get globalMessage;@JsonKey(name: 'global_ends_at') DateTime? get globalEndsAt;@JsonKey(name: 'school_maintenance') bool get schoolMaintenance;@JsonKey(name: 'school_message') String? get schoolMessage;@JsonKey(name: 'school_ends_at') DateTime? get schoolEndsAt;@JsonKey(name: 'school_status') String? get schoolStatus;@JsonKey(name: 'school_name') String? get schoolName;@JsonKey(name: 'school_code') String? get schoolCode;@JsonKey(name: 'school_flags') Map<String, dynamic>? get schoolFlags;@JsonKey(name: 'min_app_version') String get minAppVersion;@JsonKey(name: 'platform_announcement') String? get platformAnnouncement;@JsonKey(name: 'allow_school_policy_overrides') bool get allowSchoolPolicyOverrides;@JsonKey(name: 'require_super_admin_result_approval') bool get requireSuperAdminResultApproval;@JsonKey(name: 'cross_school_approval_mode') String get crossSchoolApprovalMode;@JsonKey(name: 'visibility_controls') Map<String, dynamic>? get visibilityControls;
/// Create a copy of BootStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BootStatusCopyWith<BootStatus> get copyWith => _$BootStatusCopyWithImpl<BootStatus>(this as BootStatus, _$identity);

  /// Serializes this BootStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BootStatus&&(identical(other.bootstrapped, bootstrapped) || other.bootstrapped == bootstrapped)&&(identical(other.authenticated, authenticated) || other.authenticated == authenticated)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.role, role) || other.role == role)&&(identical(other.schoolId, schoolId) || other.schoolId == schoolId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.profileStatus, profileStatus) || other.profileStatus == profileStatus)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.mustChangePassword, mustChangePassword) || other.mustChangePassword == mustChangePassword)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted)&&(identical(other.institutionName, institutionName) || other.institutionName == institutionName)&&(identical(other.institutionShortCode, institutionShortCode) || other.institutionShortCode == institutionShortCode)&&(identical(other.institutionLogoPath, institutionLogoPath) || other.institutionLogoPath == institutionLogoPath)&&(identical(other.pinLength, pinLength) || other.pinLength == pinLength)&&(identical(other.globalMaintenance, globalMaintenance) || other.globalMaintenance == globalMaintenance)&&(identical(other.globalMessage, globalMessage) || other.globalMessage == globalMessage)&&(identical(other.globalEndsAt, globalEndsAt) || other.globalEndsAt == globalEndsAt)&&(identical(other.schoolMaintenance, schoolMaintenance) || other.schoolMaintenance == schoolMaintenance)&&(identical(other.schoolMessage, schoolMessage) || other.schoolMessage == schoolMessage)&&(identical(other.schoolEndsAt, schoolEndsAt) || other.schoolEndsAt == schoolEndsAt)&&(identical(other.schoolStatus, schoolStatus) || other.schoolStatus == schoolStatus)&&(identical(other.schoolName, schoolName) || other.schoolName == schoolName)&&(identical(other.schoolCode, schoolCode) || other.schoolCode == schoolCode)&&const DeepCollectionEquality().equals(other.schoolFlags, schoolFlags)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.platformAnnouncement, platformAnnouncement) || other.platformAnnouncement == platformAnnouncement)&&(identical(other.allowSchoolPolicyOverrides, allowSchoolPolicyOverrides) || other.allowSchoolPolicyOverrides == allowSchoolPolicyOverrides)&&(identical(other.requireSuperAdminResultApproval, requireSuperAdminResultApproval) || other.requireSuperAdminResultApproval == requireSuperAdminResultApproval)&&(identical(other.crossSchoolApprovalMode, crossSchoolApprovalMode) || other.crossSchoolApprovalMode == crossSchoolApprovalMode)&&const DeepCollectionEquality().equals(other.visibilityControls, visibilityControls));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,bootstrapped,authenticated,userId,role,schoolId,fullName,profileStatus,isDeleted,mustChangePassword,consentAccepted,institutionName,institutionShortCode,institutionLogoPath,pinLength,globalMaintenance,globalMessage,globalEndsAt,schoolMaintenance,schoolMessage,schoolEndsAt,schoolStatus,schoolName,schoolCode,const DeepCollectionEquality().hash(schoolFlags),minAppVersion,platformAnnouncement,allowSchoolPolicyOverrides,requireSuperAdminResultApproval,crossSchoolApprovalMode,const DeepCollectionEquality().hash(visibilityControls)]);

@override
String toString() {
  return 'BootStatus(bootstrapped: $bootstrapped, authenticated: $authenticated, userId: $userId, role: $role, schoolId: $schoolId, fullName: $fullName, profileStatus: $profileStatus, isDeleted: $isDeleted, mustChangePassword: $mustChangePassword, consentAccepted: $consentAccepted, institutionName: $institutionName, institutionShortCode: $institutionShortCode, institutionLogoPath: $institutionLogoPath, pinLength: $pinLength, globalMaintenance: $globalMaintenance, globalMessage: $globalMessage, globalEndsAt: $globalEndsAt, schoolMaintenance: $schoolMaintenance, schoolMessage: $schoolMessage, schoolEndsAt: $schoolEndsAt, schoolStatus: $schoolStatus, schoolName: $schoolName, schoolCode: $schoolCode, schoolFlags: $schoolFlags, minAppVersion: $minAppVersion, platformAnnouncement: $platformAnnouncement, allowSchoolPolicyOverrides: $allowSchoolPolicyOverrides, requireSuperAdminResultApproval: $requireSuperAdminResultApproval, crossSchoolApprovalMode: $crossSchoolApprovalMode, visibilityControls: $visibilityControls)';
}


}

/// @nodoc
abstract mixin class $BootStatusCopyWith<$Res>  {
  factory $BootStatusCopyWith(BootStatus value, $Res Function(BootStatus) _then) = _$BootStatusCopyWithImpl;
@useResult
$Res call({
 bool bootstrapped, bool authenticated,@JsonKey(name: 'user_id') String? userId, String? role,@JsonKey(name: 'school_id') String? schoolId,@JsonKey(name: 'full_name') String? fullName,@JsonKey(name: 'profile_status') String? profileStatus,@JsonKey(name: 'is_deleted') bool isDeleted,@JsonKey(name: 'must_change_password') bool mustChangePassword,@JsonKey(name: 'consent_accepted') bool consentAccepted,@JsonKey(name: 'institution_name') String institutionName,@JsonKey(name: 'institution_short_code') String institutionShortCode,@JsonKey(name: 'institution_logo_path') String? institutionLogoPath,@JsonKey(name: 'pin_length') int pinLength,@JsonKey(name: 'global_maintenance') bool globalMaintenance,@JsonKey(name: 'global_message') String? globalMessage,@JsonKey(name: 'global_ends_at') DateTime? globalEndsAt,@JsonKey(name: 'school_maintenance') bool schoolMaintenance,@JsonKey(name: 'school_message') String? schoolMessage,@JsonKey(name: 'school_ends_at') DateTime? schoolEndsAt,@JsonKey(name: 'school_status') String? schoolStatus,@JsonKey(name: 'school_name') String? schoolName,@JsonKey(name: 'school_code') String? schoolCode,@JsonKey(name: 'school_flags') Map<String, dynamic>? schoolFlags,@JsonKey(name: 'min_app_version') String minAppVersion,@JsonKey(name: 'platform_announcement') String? platformAnnouncement,@JsonKey(name: 'allow_school_policy_overrides') bool allowSchoolPolicyOverrides,@JsonKey(name: 'require_super_admin_result_approval') bool requireSuperAdminResultApproval,@JsonKey(name: 'cross_school_approval_mode') String crossSchoolApprovalMode,@JsonKey(name: 'visibility_controls') Map<String, dynamic>? visibilityControls
});




}
/// @nodoc
class _$BootStatusCopyWithImpl<$Res>
    implements $BootStatusCopyWith<$Res> {
  _$BootStatusCopyWithImpl(this._self, this._then);

  final BootStatus _self;
  final $Res Function(BootStatus) _then;

/// Create a copy of BootStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bootstrapped = null,Object? authenticated = null,Object? userId = freezed,Object? role = freezed,Object? schoolId = freezed,Object? fullName = freezed,Object? profileStatus = freezed,Object? isDeleted = null,Object? mustChangePassword = null,Object? consentAccepted = null,Object? institutionName = null,Object? institutionShortCode = null,Object? institutionLogoPath = freezed,Object? pinLength = null,Object? globalMaintenance = null,Object? globalMessage = freezed,Object? globalEndsAt = freezed,Object? schoolMaintenance = null,Object? schoolMessage = freezed,Object? schoolEndsAt = freezed,Object? schoolStatus = freezed,Object? schoolName = freezed,Object? schoolCode = freezed,Object? schoolFlags = freezed,Object? minAppVersion = null,Object? platformAnnouncement = freezed,Object? allowSchoolPolicyOverrides = null,Object? requireSuperAdminResultApproval = null,Object? crossSchoolApprovalMode = null,Object? visibilityControls = freezed,}) {
  return _then(BootStatus(
bootstrapped: null == bootstrapped ? _self.bootstrapped : bootstrapped // ignore: cast_nullable_to_non_nullable
as bool,authenticated: null == authenticated ? _self.authenticated : authenticated // ignore: cast_nullable_to_non_nullable
as bool,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,schoolId: freezed == schoolId ? _self.schoolId : schoolId // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,profileStatus: freezed == profileStatus ? _self.profileStatus : profileStatus // ignore: cast_nullable_to_non_nullable
as String?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,mustChangePassword: null == mustChangePassword ? _self.mustChangePassword : mustChangePassword // ignore: cast_nullable_to_non_nullable
as bool,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,institutionName: null == institutionName ? _self.institutionName : institutionName // ignore: cast_nullable_to_non_nullable
as String,institutionShortCode: null == institutionShortCode ? _self.institutionShortCode : institutionShortCode // ignore: cast_nullable_to_non_nullable
as String,institutionLogoPath: freezed == institutionLogoPath ? _self.institutionLogoPath : institutionLogoPath // ignore: cast_nullable_to_non_nullable
as String?,pinLength: null == pinLength ? _self.pinLength : pinLength // ignore: cast_nullable_to_non_nullable
as int,globalMaintenance: null == globalMaintenance ? _self.globalMaintenance : globalMaintenance // ignore: cast_nullable_to_non_nullable
as bool,globalMessage: freezed == globalMessage ? _self.globalMessage : globalMessage // ignore: cast_nullable_to_non_nullable
as String?,globalEndsAt: freezed == globalEndsAt ? _self.globalEndsAt : globalEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,schoolMaintenance: null == schoolMaintenance ? _self.schoolMaintenance : schoolMaintenance // ignore: cast_nullable_to_non_nullable
as bool,schoolMessage: freezed == schoolMessage ? _self.schoolMessage : schoolMessage // ignore: cast_nullable_to_non_nullable
as String?,schoolEndsAt: freezed == schoolEndsAt ? _self.schoolEndsAt : schoolEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,schoolStatus: freezed == schoolStatus ? _self.schoolStatus : schoolStatus // ignore: cast_nullable_to_non_nullable
as String?,schoolName: freezed == schoolName ? _self.schoolName : schoolName // ignore: cast_nullable_to_non_nullable
as String?,schoolCode: freezed == schoolCode ? _self.schoolCode : schoolCode // ignore: cast_nullable_to_non_nullable
as String?,schoolFlags: freezed == schoolFlags ? _self.schoolFlags : schoolFlags // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,platformAnnouncement: freezed == platformAnnouncement ? _self.platformAnnouncement : platformAnnouncement // ignore: cast_nullable_to_non_nullable
as String?,allowSchoolPolicyOverrides: null == allowSchoolPolicyOverrides ? _self.allowSchoolPolicyOverrides : allowSchoolPolicyOverrides // ignore: cast_nullable_to_non_nullable
as bool,requireSuperAdminResultApproval: null == requireSuperAdminResultApproval ? _self.requireSuperAdminResultApproval : requireSuperAdminResultApproval // ignore: cast_nullable_to_non_nullable
as bool,crossSchoolApprovalMode: null == crossSchoolApprovalMode ? _self.crossSchoolApprovalMode : crossSchoolApprovalMode // ignore: cast_nullable_to_non_nullable
as String,visibilityControls: freezed == visibilityControls ? _self.visibilityControls : visibilityControls // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [BootStatus].
extension BootStatusPatterns on BootStatus {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BootStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BootStatus() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BootStatus value)  $default,){
final _that = this;
switch (_that) {
case _BootStatus():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BootStatus value)?  $default,){
final _that = this;
switch (_that) {
case _BootStatus() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool bootstrapped,  bool authenticated, @JsonKey(name: 'user_id')  String? userId,  String? role, @JsonKey(name: 'school_id')  String? schoolId, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'profile_status')  String? profileStatus, @JsonKey(name: 'is_deleted')  bool isDeleted, @JsonKey(name: 'must_change_password')  bool mustChangePassword, @JsonKey(name: 'consent_accepted')  bool consentAccepted, @JsonKey(name: 'institution_name')  String institutionName, @JsonKey(name: 'institution_short_code')  String institutionShortCode, @JsonKey(name: 'institution_logo_path')  String? institutionLogoPath, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'global_maintenance')  bool globalMaintenance, @JsonKey(name: 'global_message')  String? globalMessage, @JsonKey(name: 'global_ends_at')  DateTime? globalEndsAt, @JsonKey(name: 'school_maintenance')  bool schoolMaintenance, @JsonKey(name: 'school_message')  String? schoolMessage, @JsonKey(name: 'school_ends_at')  DateTime? schoolEndsAt, @JsonKey(name: 'school_status')  String? schoolStatus, @JsonKey(name: 'school_name')  String? schoolName, @JsonKey(name: 'school_code')  String? schoolCode, @JsonKey(name: 'school_flags')  Map<String, dynamic>? schoolFlags, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement, @JsonKey(name: 'allow_school_policy_overrides')  bool allowSchoolPolicyOverrides, @JsonKey(name: 'require_super_admin_result_approval')  bool requireSuperAdminResultApproval, @JsonKey(name: 'cross_school_approval_mode')  String crossSchoolApprovalMode, @JsonKey(name: 'visibility_controls')  Map<String, dynamic>? visibilityControls)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BootStatus() when $default != null:
return $default(_that.bootstrapped,_that.authenticated,_that.userId,_that.role,_that.schoolId,_that.fullName,_that.profileStatus,_that.isDeleted,_that.mustChangePassword,_that.consentAccepted,_that.institutionName,_that.institutionShortCode,_that.institutionLogoPath,_that.pinLength,_that.globalMaintenance,_that.globalMessage,_that.globalEndsAt,_that.schoolMaintenance,_that.schoolMessage,_that.schoolEndsAt,_that.schoolStatus,_that.schoolName,_that.schoolCode,_that.schoolFlags,_that.minAppVersion,_that.platformAnnouncement,_that.allowSchoolPolicyOverrides,_that.requireSuperAdminResultApproval,_that.crossSchoolApprovalMode,_that.visibilityControls);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool bootstrapped,  bool authenticated, @JsonKey(name: 'user_id')  String? userId,  String? role, @JsonKey(name: 'school_id')  String? schoolId, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'profile_status')  String? profileStatus, @JsonKey(name: 'is_deleted')  bool isDeleted, @JsonKey(name: 'must_change_password')  bool mustChangePassword, @JsonKey(name: 'consent_accepted')  bool consentAccepted, @JsonKey(name: 'institution_name')  String institutionName, @JsonKey(name: 'institution_short_code')  String institutionShortCode, @JsonKey(name: 'institution_logo_path')  String? institutionLogoPath, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'global_maintenance')  bool globalMaintenance, @JsonKey(name: 'global_message')  String? globalMessage, @JsonKey(name: 'global_ends_at')  DateTime? globalEndsAt, @JsonKey(name: 'school_maintenance')  bool schoolMaintenance, @JsonKey(name: 'school_message')  String? schoolMessage, @JsonKey(name: 'school_ends_at')  DateTime? schoolEndsAt, @JsonKey(name: 'school_status')  String? schoolStatus, @JsonKey(name: 'school_name')  String? schoolName, @JsonKey(name: 'school_code')  String? schoolCode, @JsonKey(name: 'school_flags')  Map<String, dynamic>? schoolFlags, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement, @JsonKey(name: 'allow_school_policy_overrides')  bool allowSchoolPolicyOverrides, @JsonKey(name: 'require_super_admin_result_approval')  bool requireSuperAdminResultApproval, @JsonKey(name: 'cross_school_approval_mode')  String crossSchoolApprovalMode, @JsonKey(name: 'visibility_controls')  Map<String, dynamic>? visibilityControls)  $default,) {final _that = this;
switch (_that) {
case _BootStatus():
return $default(_that.bootstrapped,_that.authenticated,_that.userId,_that.role,_that.schoolId,_that.fullName,_that.profileStatus,_that.isDeleted,_that.mustChangePassword,_that.consentAccepted,_that.institutionName,_that.institutionShortCode,_that.institutionLogoPath,_that.pinLength,_that.globalMaintenance,_that.globalMessage,_that.globalEndsAt,_that.schoolMaintenance,_that.schoolMessage,_that.schoolEndsAt,_that.schoolStatus,_that.schoolName,_that.schoolCode,_that.schoolFlags,_that.minAppVersion,_that.platformAnnouncement,_that.allowSchoolPolicyOverrides,_that.requireSuperAdminResultApproval,_that.crossSchoolApprovalMode,_that.visibilityControls);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool bootstrapped,  bool authenticated, @JsonKey(name: 'user_id')  String? userId,  String? role, @JsonKey(name: 'school_id')  String? schoolId, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'profile_status')  String? profileStatus, @JsonKey(name: 'is_deleted')  bool isDeleted, @JsonKey(name: 'must_change_password')  bool mustChangePassword, @JsonKey(name: 'consent_accepted')  bool consentAccepted, @JsonKey(name: 'institution_name')  String institutionName, @JsonKey(name: 'institution_short_code')  String institutionShortCode, @JsonKey(name: 'institution_logo_path')  String? institutionLogoPath, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'global_maintenance')  bool globalMaintenance, @JsonKey(name: 'global_message')  String? globalMessage, @JsonKey(name: 'global_ends_at')  DateTime? globalEndsAt, @JsonKey(name: 'school_maintenance')  bool schoolMaintenance, @JsonKey(name: 'school_message')  String? schoolMessage, @JsonKey(name: 'school_ends_at')  DateTime? schoolEndsAt, @JsonKey(name: 'school_status')  String? schoolStatus, @JsonKey(name: 'school_name')  String? schoolName, @JsonKey(name: 'school_code')  String? schoolCode, @JsonKey(name: 'school_flags')  Map<String, dynamic>? schoolFlags, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement, @JsonKey(name: 'allow_school_policy_overrides')  bool allowSchoolPolicyOverrides, @JsonKey(name: 'require_super_admin_result_approval')  bool requireSuperAdminResultApproval, @JsonKey(name: 'cross_school_approval_mode')  String crossSchoolApprovalMode, @JsonKey(name: 'visibility_controls')  Map<String, dynamic>? visibilityControls)?  $default,) {final _that = this;
switch (_that) {
case _BootStatus() when $default != null:
return $default(_that.bootstrapped,_that.authenticated,_that.userId,_that.role,_that.schoolId,_that.fullName,_that.profileStatus,_that.isDeleted,_that.mustChangePassword,_that.consentAccepted,_that.institutionName,_that.institutionShortCode,_that.institutionLogoPath,_that.pinLength,_that.globalMaintenance,_that.globalMessage,_that.globalEndsAt,_that.schoolMaintenance,_that.schoolMessage,_that.schoolEndsAt,_that.schoolStatus,_that.schoolName,_that.schoolCode,_that.schoolFlags,_that.minAppVersion,_that.platformAnnouncement,_that.allowSchoolPolicyOverrides,_that.requireSuperAdminResultApproval,_that.crossSchoolApprovalMode,_that.visibilityControls);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BootStatus extends BootStatus {
  const _BootStatus({this.bootstrapped = true, this.authenticated = false, @JsonKey(name: 'user_id') this.userId, this.role, @JsonKey(name: 'school_id') this.schoolId, @JsonKey(name: 'full_name') this.fullName, @JsonKey(name: 'profile_status') this.profileStatus, @JsonKey(name: 'is_deleted') this.isDeleted = false, @JsonKey(name: 'must_change_password') this.mustChangePassword = false, @JsonKey(name: 'consent_accepted') this.consentAccepted = false, @JsonKey(name: 'institution_name') this.institutionName = 'Catalyst University', @JsonKey(name: 'institution_short_code') this.institutionShortCode = 'CAT', @JsonKey(name: 'institution_logo_path') this.institutionLogoPath, @JsonKey(name: 'pin_length') this.pinLength = 10, @JsonKey(name: 'global_maintenance') this.globalMaintenance = false, @JsonKey(name: 'global_message') this.globalMessage, @JsonKey(name: 'global_ends_at') this.globalEndsAt, @JsonKey(name: 'school_maintenance') this.schoolMaintenance = false, @JsonKey(name: 'school_message') this.schoolMessage, @JsonKey(name: 'school_ends_at') this.schoolEndsAt, @JsonKey(name: 'school_status') this.schoolStatus, @JsonKey(name: 'school_name') this.schoolName, @JsonKey(name: 'school_code') this.schoolCode, @JsonKey(name: 'school_flags')  Map<String, dynamic>? schoolFlags, @JsonKey(name: 'min_app_version') this.minAppVersion = '1.0.0', @JsonKey(name: 'platform_announcement') this.platformAnnouncement, @JsonKey(name: 'allow_school_policy_overrides') this.allowSchoolPolicyOverrides = false, @JsonKey(name: 'require_super_admin_result_approval') this.requireSuperAdminResultApproval = false, @JsonKey(name: 'cross_school_approval_mode') this.crossSchoolApprovalMode = 'either_or_super', @JsonKey(name: 'visibility_controls')  Map<String, dynamic>? visibilityControls}): _schoolFlags = schoolFlags,_visibilityControls = visibilityControls,super._();
  factory _BootStatus.fromJson(Map<String, dynamic> json) => _$BootStatusFromJson(json);

@override@JsonKey() final  bool bootstrapped;
@override@JsonKey() final  bool authenticated;
@override@JsonKey(name: 'user_id') final  String? userId;
@override final  String? role;
@override@JsonKey(name: 'school_id') final  String? schoolId;
@override@JsonKey(name: 'full_name') final  String? fullName;
@override@JsonKey(name: 'profile_status') final  String? profileStatus;
@override@JsonKey(name: 'is_deleted') final  bool isDeleted;
@override@JsonKey(name: 'must_change_password') final  bool mustChangePassword;
@override@JsonKey(name: 'consent_accepted') final  bool consentAccepted;
@override@JsonKey(name: 'institution_name') final  String institutionName;
@override@JsonKey(name: 'institution_short_code') final  String institutionShortCode;
@override@JsonKey(name: 'institution_logo_path') final  String? institutionLogoPath;
@override@JsonKey(name: 'pin_length') final  int pinLength;
@override@JsonKey(name: 'global_maintenance') final  bool globalMaintenance;
@override@JsonKey(name: 'global_message') final  String? globalMessage;
@override@JsonKey(name: 'global_ends_at') final  DateTime? globalEndsAt;
@override@JsonKey(name: 'school_maintenance') final  bool schoolMaintenance;
@override@JsonKey(name: 'school_message') final  String? schoolMessage;
@override@JsonKey(name: 'school_ends_at') final  DateTime? schoolEndsAt;
@override@JsonKey(name: 'school_status') final  String? schoolStatus;
@override@JsonKey(name: 'school_name') final  String? schoolName;
@override@JsonKey(name: 'school_code') final  String? schoolCode;
 final  Map<String, dynamic>? _schoolFlags;
@override@JsonKey(name: 'school_flags') Map<String, dynamic>? get schoolFlags {
  final value = _schoolFlags;
  if (value == null) return null;
  if (_schoolFlags is EqualUnmodifiableMapView) return _schoolFlags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey(name: 'min_app_version') final  String minAppVersion;
@override@JsonKey(name: 'platform_announcement') final  String? platformAnnouncement;
@override@JsonKey(name: 'allow_school_policy_overrides') final  bool allowSchoolPolicyOverrides;
@override@JsonKey(name: 'require_super_admin_result_approval') final  bool requireSuperAdminResultApproval;
@override@JsonKey(name: 'cross_school_approval_mode') final  String crossSchoolApprovalMode;
 final  Map<String, dynamic>? _visibilityControls;
@override@JsonKey(name: 'visibility_controls') Map<String, dynamic>? get visibilityControls {
  final value = _visibilityControls;
  if (value == null) return null;
  if (_visibilityControls is EqualUnmodifiableMapView) return _visibilityControls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of BootStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BootStatusCopyWith<_BootStatus> get copyWith => __$BootStatusCopyWithImpl<_BootStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BootStatusToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BootStatus&&(identical(other.bootstrapped, bootstrapped) || other.bootstrapped == bootstrapped)&&(identical(other.authenticated, authenticated) || other.authenticated == authenticated)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.role, role) || other.role == role)&&(identical(other.schoolId, schoolId) || other.schoolId == schoolId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.profileStatus, profileStatus) || other.profileStatus == profileStatus)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.mustChangePassword, mustChangePassword) || other.mustChangePassword == mustChangePassword)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted)&&(identical(other.institutionName, institutionName) || other.institutionName == institutionName)&&(identical(other.institutionShortCode, institutionShortCode) || other.institutionShortCode == institutionShortCode)&&(identical(other.institutionLogoPath, institutionLogoPath) || other.institutionLogoPath == institutionLogoPath)&&(identical(other.pinLength, pinLength) || other.pinLength == pinLength)&&(identical(other.globalMaintenance, globalMaintenance) || other.globalMaintenance == globalMaintenance)&&(identical(other.globalMessage, globalMessage) || other.globalMessage == globalMessage)&&(identical(other.globalEndsAt, globalEndsAt) || other.globalEndsAt == globalEndsAt)&&(identical(other.schoolMaintenance, schoolMaintenance) || other.schoolMaintenance == schoolMaintenance)&&(identical(other.schoolMessage, schoolMessage) || other.schoolMessage == schoolMessage)&&(identical(other.schoolEndsAt, schoolEndsAt) || other.schoolEndsAt == schoolEndsAt)&&(identical(other.schoolStatus, schoolStatus) || other.schoolStatus == schoolStatus)&&(identical(other.schoolName, schoolName) || other.schoolName == schoolName)&&(identical(other.schoolCode, schoolCode) || other.schoolCode == schoolCode)&&const DeepCollectionEquality().equals(other._schoolFlags, _schoolFlags)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.platformAnnouncement, platformAnnouncement) || other.platformAnnouncement == platformAnnouncement)&&(identical(other.allowSchoolPolicyOverrides, allowSchoolPolicyOverrides) || other.allowSchoolPolicyOverrides == allowSchoolPolicyOverrides)&&(identical(other.requireSuperAdminResultApproval, requireSuperAdminResultApproval) || other.requireSuperAdminResultApproval == requireSuperAdminResultApproval)&&(identical(other.crossSchoolApprovalMode, crossSchoolApprovalMode) || other.crossSchoolApprovalMode == crossSchoolApprovalMode)&&const DeepCollectionEquality().equals(other._visibilityControls, _visibilityControls));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,bootstrapped,authenticated,userId,role,schoolId,fullName,profileStatus,isDeleted,mustChangePassword,consentAccepted,institutionName,institutionShortCode,institutionLogoPath,pinLength,globalMaintenance,globalMessage,globalEndsAt,schoolMaintenance,schoolMessage,schoolEndsAt,schoolStatus,schoolName,schoolCode,const DeepCollectionEquality().hash(_schoolFlags),minAppVersion,platformAnnouncement,allowSchoolPolicyOverrides,requireSuperAdminResultApproval,crossSchoolApprovalMode,const DeepCollectionEquality().hash(_visibilityControls)]);

@override
String toString() {
  return 'BootStatus(bootstrapped: $bootstrapped, authenticated: $authenticated, userId: $userId, role: $role, schoolId: $schoolId, fullName: $fullName, profileStatus: $profileStatus, isDeleted: $isDeleted, mustChangePassword: $mustChangePassword, consentAccepted: $consentAccepted, institutionName: $institutionName, institutionShortCode: $institutionShortCode, institutionLogoPath: $institutionLogoPath, pinLength: $pinLength, globalMaintenance: $globalMaintenance, globalMessage: $globalMessage, globalEndsAt: $globalEndsAt, schoolMaintenance: $schoolMaintenance, schoolMessage: $schoolMessage, schoolEndsAt: $schoolEndsAt, schoolStatus: $schoolStatus, schoolName: $schoolName, schoolCode: $schoolCode, schoolFlags: $schoolFlags, minAppVersion: $minAppVersion, platformAnnouncement: $platformAnnouncement, allowSchoolPolicyOverrides: $allowSchoolPolicyOverrides, requireSuperAdminResultApproval: $requireSuperAdminResultApproval, crossSchoolApprovalMode: $crossSchoolApprovalMode, visibilityControls: $visibilityControls)';
}


}

/// @nodoc
abstract mixin class _$BootStatusCopyWith<$Res> implements $BootStatusCopyWith<$Res> {
  factory _$BootStatusCopyWith(_BootStatus value, $Res Function(_BootStatus) _then) = __$BootStatusCopyWithImpl;
@override @useResult
$Res call({
 bool bootstrapped, bool authenticated,@JsonKey(name: 'user_id') String? userId, String? role,@JsonKey(name: 'school_id') String? schoolId,@JsonKey(name: 'full_name') String? fullName,@JsonKey(name: 'profile_status') String? profileStatus,@JsonKey(name: 'is_deleted') bool isDeleted,@JsonKey(name: 'must_change_password') bool mustChangePassword,@JsonKey(name: 'consent_accepted') bool consentAccepted,@JsonKey(name: 'institution_name') String institutionName,@JsonKey(name: 'institution_short_code') String institutionShortCode,@JsonKey(name: 'institution_logo_path') String? institutionLogoPath,@JsonKey(name: 'pin_length') int pinLength,@JsonKey(name: 'global_maintenance') bool globalMaintenance,@JsonKey(name: 'global_message') String? globalMessage,@JsonKey(name: 'global_ends_at') DateTime? globalEndsAt,@JsonKey(name: 'school_maintenance') bool schoolMaintenance,@JsonKey(name: 'school_message') String? schoolMessage,@JsonKey(name: 'school_ends_at') DateTime? schoolEndsAt,@JsonKey(name: 'school_status') String? schoolStatus,@JsonKey(name: 'school_name') String? schoolName,@JsonKey(name: 'school_code') String? schoolCode,@JsonKey(name: 'school_flags') Map<String, dynamic>? schoolFlags,@JsonKey(name: 'min_app_version') String minAppVersion,@JsonKey(name: 'platform_announcement') String? platformAnnouncement,@JsonKey(name: 'allow_school_policy_overrides') bool allowSchoolPolicyOverrides,@JsonKey(name: 'require_super_admin_result_approval') bool requireSuperAdminResultApproval,@JsonKey(name: 'cross_school_approval_mode') String crossSchoolApprovalMode,@JsonKey(name: 'visibility_controls') Map<String, dynamic>? visibilityControls
});




}
/// @nodoc
class __$BootStatusCopyWithImpl<$Res>
    implements _$BootStatusCopyWith<$Res> {
  __$BootStatusCopyWithImpl(this._self, this._then);

  final _BootStatus _self;
  final $Res Function(_BootStatus) _then;

/// Create a copy of BootStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bootstrapped = null,Object? authenticated = null,Object? userId = freezed,Object? role = freezed,Object? schoolId = freezed,Object? fullName = freezed,Object? profileStatus = freezed,Object? isDeleted = null,Object? mustChangePassword = null,Object? consentAccepted = null,Object? institutionName = null,Object? institutionShortCode = null,Object? institutionLogoPath = freezed,Object? pinLength = null,Object? globalMaintenance = null,Object? globalMessage = freezed,Object? globalEndsAt = freezed,Object? schoolMaintenance = null,Object? schoolMessage = freezed,Object? schoolEndsAt = freezed,Object? schoolStatus = freezed,Object? schoolName = freezed,Object? schoolCode = freezed,Object? schoolFlags = freezed,Object? minAppVersion = null,Object? platformAnnouncement = freezed,Object? allowSchoolPolicyOverrides = null,Object? requireSuperAdminResultApproval = null,Object? crossSchoolApprovalMode = null,Object? visibilityControls = freezed,}) {
  return _then(_BootStatus(
bootstrapped: null == bootstrapped ? _self.bootstrapped : bootstrapped // ignore: cast_nullable_to_non_nullable
as bool,authenticated: null == authenticated ? _self.authenticated : authenticated // ignore: cast_nullable_to_non_nullable
as bool,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,schoolId: freezed == schoolId ? _self.schoolId : schoolId // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,profileStatus: freezed == profileStatus ? _self.profileStatus : profileStatus // ignore: cast_nullable_to_non_nullable
as String?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,mustChangePassword: null == mustChangePassword ? _self.mustChangePassword : mustChangePassword // ignore: cast_nullable_to_non_nullable
as bool,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,institutionName: null == institutionName ? _self.institutionName : institutionName // ignore: cast_nullable_to_non_nullable
as String,institutionShortCode: null == institutionShortCode ? _self.institutionShortCode : institutionShortCode // ignore: cast_nullable_to_non_nullable
as String,institutionLogoPath: freezed == institutionLogoPath ? _self.institutionLogoPath : institutionLogoPath // ignore: cast_nullable_to_non_nullable
as String?,pinLength: null == pinLength ? _self.pinLength : pinLength // ignore: cast_nullable_to_non_nullable
as int,globalMaintenance: null == globalMaintenance ? _self.globalMaintenance : globalMaintenance // ignore: cast_nullable_to_non_nullable
as bool,globalMessage: freezed == globalMessage ? _self.globalMessage : globalMessage // ignore: cast_nullable_to_non_nullable
as String?,globalEndsAt: freezed == globalEndsAt ? _self.globalEndsAt : globalEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,schoolMaintenance: null == schoolMaintenance ? _self.schoolMaintenance : schoolMaintenance // ignore: cast_nullable_to_non_nullable
as bool,schoolMessage: freezed == schoolMessage ? _self.schoolMessage : schoolMessage // ignore: cast_nullable_to_non_nullable
as String?,schoolEndsAt: freezed == schoolEndsAt ? _self.schoolEndsAt : schoolEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,schoolStatus: freezed == schoolStatus ? _self.schoolStatus : schoolStatus // ignore: cast_nullable_to_non_nullable
as String?,schoolName: freezed == schoolName ? _self.schoolName : schoolName // ignore: cast_nullable_to_non_nullable
as String?,schoolCode: freezed == schoolCode ? _self.schoolCode : schoolCode // ignore: cast_nullable_to_non_nullable
as String?,schoolFlags: freezed == schoolFlags ? _self._schoolFlags : schoolFlags // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,platformAnnouncement: freezed == platformAnnouncement ? _self.platformAnnouncement : platformAnnouncement // ignore: cast_nullable_to_non_nullable
as String?,allowSchoolPolicyOverrides: null == allowSchoolPolicyOverrides ? _self.allowSchoolPolicyOverrides : allowSchoolPolicyOverrides // ignore: cast_nullable_to_non_nullable
as bool,requireSuperAdminResultApproval: null == requireSuperAdminResultApproval ? _self.requireSuperAdminResultApproval : requireSuperAdminResultApproval // ignore: cast_nullable_to_non_nullable
as bool,crossSchoolApprovalMode: null == crossSchoolApprovalMode ? _self.crossSchoolApprovalMode : crossSchoolApprovalMode // ignore: cast_nullable_to_non_nullable
as String,visibilityControls: freezed == visibilityControls ? _self._visibilityControls : visibilityControls // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on
