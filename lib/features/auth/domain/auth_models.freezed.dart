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

 bool get authenticated;@JsonKey(name: 'user_id') String? get userId; String? get role;@JsonKey(name: 'college_id') String? get collegeId;@JsonKey(name: 'full_name') String? get fullName;@JsonKey(name: 'profile_status') String? get profileStatus;@JsonKey(name: 'is_deleted') bool get isDeleted;@JsonKey(name: 'must_change_password') bool get mustChangePassword;@JsonKey(name: 'consent_accepted') bool get consentAccepted;@JsonKey(name: 'global_maintenance') bool get globalMaintenance;@JsonKey(name: 'global_message') String? get globalMessage;@JsonKey(name: 'global_ends_at') DateTime? get globalEndsAt;@JsonKey(name: 'college_maintenance') bool get collegeMaintenance;@JsonKey(name: 'college_message') String? get collegeMessage;@JsonKey(name: 'college_ends_at') DateTime? get collegeEndsAt;@JsonKey(name: 'college_status') String? get collegeStatus;@JsonKey(name: 'college_flags') Map<String, dynamic>? get collegeFlags;@JsonKey(name: 'min_app_version') String get minAppVersion;@JsonKey(name: 'platform_announcement') String? get platformAnnouncement;
/// Create a copy of BootStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BootStatusCopyWith<BootStatus> get copyWith => _$BootStatusCopyWithImpl<BootStatus>(this as BootStatus, _$identity);

  /// Serializes this BootStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BootStatus&&(identical(other.authenticated, authenticated) || other.authenticated == authenticated)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.role, role) || other.role == role)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.profileStatus, profileStatus) || other.profileStatus == profileStatus)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.mustChangePassword, mustChangePassword) || other.mustChangePassword == mustChangePassword)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted)&&(identical(other.globalMaintenance, globalMaintenance) || other.globalMaintenance == globalMaintenance)&&(identical(other.globalMessage, globalMessage) || other.globalMessage == globalMessage)&&(identical(other.globalEndsAt, globalEndsAt) || other.globalEndsAt == globalEndsAt)&&(identical(other.collegeMaintenance, collegeMaintenance) || other.collegeMaintenance == collegeMaintenance)&&(identical(other.collegeMessage, collegeMessage) || other.collegeMessage == collegeMessage)&&(identical(other.collegeEndsAt, collegeEndsAt) || other.collegeEndsAt == collegeEndsAt)&&(identical(other.collegeStatus, collegeStatus) || other.collegeStatus == collegeStatus)&&const DeepCollectionEquality().equals(other.collegeFlags, collegeFlags)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.platformAnnouncement, platformAnnouncement) || other.platformAnnouncement == platformAnnouncement));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,authenticated,userId,role,collegeId,fullName,profileStatus,isDeleted,mustChangePassword,consentAccepted,globalMaintenance,globalMessage,globalEndsAt,collegeMaintenance,collegeMessage,collegeEndsAt,collegeStatus,const DeepCollectionEquality().hash(collegeFlags),minAppVersion,platformAnnouncement]);

@override
String toString() {
  return 'BootStatus(authenticated: $authenticated, userId: $userId, role: $role, collegeId: $collegeId, fullName: $fullName, profileStatus: $profileStatus, isDeleted: $isDeleted, mustChangePassword: $mustChangePassword, consentAccepted: $consentAccepted, globalMaintenance: $globalMaintenance, globalMessage: $globalMessage, globalEndsAt: $globalEndsAt, collegeMaintenance: $collegeMaintenance, collegeMessage: $collegeMessage, collegeEndsAt: $collegeEndsAt, collegeStatus: $collegeStatus, collegeFlags: $collegeFlags, minAppVersion: $minAppVersion, platformAnnouncement: $platformAnnouncement)';
}


}

/// @nodoc
abstract mixin class $BootStatusCopyWith<$Res>  {
  factory $BootStatusCopyWith(BootStatus value, $Res Function(BootStatus) _then) = _$BootStatusCopyWithImpl;
@useResult
$Res call({
 bool authenticated,@JsonKey(name: 'user_id') String? userId, String? role,@JsonKey(name: 'college_id') String? collegeId,@JsonKey(name: 'full_name') String? fullName,@JsonKey(name: 'profile_status') String? profileStatus,@JsonKey(name: 'is_deleted') bool isDeleted,@JsonKey(name: 'must_change_password') bool mustChangePassword,@JsonKey(name: 'consent_accepted') bool consentAccepted,@JsonKey(name: 'global_maintenance') bool globalMaintenance,@JsonKey(name: 'global_message') String? globalMessage,@JsonKey(name: 'global_ends_at') DateTime? globalEndsAt,@JsonKey(name: 'college_maintenance') bool collegeMaintenance,@JsonKey(name: 'college_message') String? collegeMessage,@JsonKey(name: 'college_ends_at') DateTime? collegeEndsAt,@JsonKey(name: 'college_status') String? collegeStatus,@JsonKey(name: 'college_flags') Map<String, dynamic>? collegeFlags,@JsonKey(name: 'min_app_version') String minAppVersion,@JsonKey(name: 'platform_announcement') String? platformAnnouncement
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
@pragma('vm:prefer-inline') @override $Res call({Object? authenticated = null,Object? userId = freezed,Object? role = freezed,Object? collegeId = freezed,Object? fullName = freezed,Object? profileStatus = freezed,Object? isDeleted = null,Object? mustChangePassword = null,Object? consentAccepted = null,Object? globalMaintenance = null,Object? globalMessage = freezed,Object? globalEndsAt = freezed,Object? collegeMaintenance = null,Object? collegeMessage = freezed,Object? collegeEndsAt = freezed,Object? collegeStatus = freezed,Object? collegeFlags = freezed,Object? minAppVersion = null,Object? platformAnnouncement = freezed,}) {
  return _then(BootStatus(
authenticated: null == authenticated ? _self.authenticated : authenticated // ignore: cast_nullable_to_non_nullable
as bool,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,collegeId: freezed == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,profileStatus: freezed == profileStatus ? _self.profileStatus : profileStatus // ignore: cast_nullable_to_non_nullable
as String?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,mustChangePassword: null == mustChangePassword ? _self.mustChangePassword : mustChangePassword // ignore: cast_nullable_to_non_nullable
as bool,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,globalMaintenance: null == globalMaintenance ? _self.globalMaintenance : globalMaintenance // ignore: cast_nullable_to_non_nullable
as bool,globalMessage: freezed == globalMessage ? _self.globalMessage : globalMessage // ignore: cast_nullable_to_non_nullable
as String?,globalEndsAt: freezed == globalEndsAt ? _self.globalEndsAt : globalEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,collegeMaintenance: null == collegeMaintenance ? _self.collegeMaintenance : collegeMaintenance // ignore: cast_nullable_to_non_nullable
as bool,collegeMessage: freezed == collegeMessage ? _self.collegeMessage : collegeMessage // ignore: cast_nullable_to_non_nullable
as String?,collegeEndsAt: freezed == collegeEndsAt ? _self.collegeEndsAt : collegeEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,collegeStatus: freezed == collegeStatus ? _self.collegeStatus : collegeStatus // ignore: cast_nullable_to_non_nullable
as String?,collegeFlags: freezed == collegeFlags ? _self.collegeFlags : collegeFlags // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,platformAnnouncement: freezed == platformAnnouncement ? _self.platformAnnouncement : platformAnnouncement // ignore: cast_nullable_to_non_nullable
as String?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool authenticated, @JsonKey(name: 'user_id')  String? userId,  String? role, @JsonKey(name: 'college_id')  String? collegeId, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'profile_status')  String? profileStatus, @JsonKey(name: 'is_deleted')  bool isDeleted, @JsonKey(name: 'must_change_password')  bool mustChangePassword, @JsonKey(name: 'consent_accepted')  bool consentAccepted, @JsonKey(name: 'global_maintenance')  bool globalMaintenance, @JsonKey(name: 'global_message')  String? globalMessage, @JsonKey(name: 'global_ends_at')  DateTime? globalEndsAt, @JsonKey(name: 'college_maintenance')  bool collegeMaintenance, @JsonKey(name: 'college_message')  String? collegeMessage, @JsonKey(name: 'college_ends_at')  DateTime? collegeEndsAt, @JsonKey(name: 'college_status')  String? collegeStatus, @JsonKey(name: 'college_flags')  Map<String, dynamic>? collegeFlags, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BootStatus() when $default != null:
return $default(_that.authenticated,_that.userId,_that.role,_that.collegeId,_that.fullName,_that.profileStatus,_that.isDeleted,_that.mustChangePassword,_that.consentAccepted,_that.globalMaintenance,_that.globalMessage,_that.globalEndsAt,_that.collegeMaintenance,_that.collegeMessage,_that.collegeEndsAt,_that.collegeStatus,_that.collegeFlags,_that.minAppVersion,_that.platformAnnouncement);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool authenticated, @JsonKey(name: 'user_id')  String? userId,  String? role, @JsonKey(name: 'college_id')  String? collegeId, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'profile_status')  String? profileStatus, @JsonKey(name: 'is_deleted')  bool isDeleted, @JsonKey(name: 'must_change_password')  bool mustChangePassword, @JsonKey(name: 'consent_accepted')  bool consentAccepted, @JsonKey(name: 'global_maintenance')  bool globalMaintenance, @JsonKey(name: 'global_message')  String? globalMessage, @JsonKey(name: 'global_ends_at')  DateTime? globalEndsAt, @JsonKey(name: 'college_maintenance')  bool collegeMaintenance, @JsonKey(name: 'college_message')  String? collegeMessage, @JsonKey(name: 'college_ends_at')  DateTime? collegeEndsAt, @JsonKey(name: 'college_status')  String? collegeStatus, @JsonKey(name: 'college_flags')  Map<String, dynamic>? collegeFlags, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement)  $default,) {final _that = this;
switch (_that) {
case _BootStatus():
return $default(_that.authenticated,_that.userId,_that.role,_that.collegeId,_that.fullName,_that.profileStatus,_that.isDeleted,_that.mustChangePassword,_that.consentAccepted,_that.globalMaintenance,_that.globalMessage,_that.globalEndsAt,_that.collegeMaintenance,_that.collegeMessage,_that.collegeEndsAt,_that.collegeStatus,_that.collegeFlags,_that.minAppVersion,_that.platformAnnouncement);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool authenticated, @JsonKey(name: 'user_id')  String? userId,  String? role, @JsonKey(name: 'college_id')  String? collegeId, @JsonKey(name: 'full_name')  String? fullName, @JsonKey(name: 'profile_status')  String? profileStatus, @JsonKey(name: 'is_deleted')  bool isDeleted, @JsonKey(name: 'must_change_password')  bool mustChangePassword, @JsonKey(name: 'consent_accepted')  bool consentAccepted, @JsonKey(name: 'global_maintenance')  bool globalMaintenance, @JsonKey(name: 'global_message')  String? globalMessage, @JsonKey(name: 'global_ends_at')  DateTime? globalEndsAt, @JsonKey(name: 'college_maintenance')  bool collegeMaintenance, @JsonKey(name: 'college_message')  String? collegeMessage, @JsonKey(name: 'college_ends_at')  DateTime? collegeEndsAt, @JsonKey(name: 'college_status')  String? collegeStatus, @JsonKey(name: 'college_flags')  Map<String, dynamic>? collegeFlags, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement)?  $default,) {final _that = this;
switch (_that) {
case _BootStatus() when $default != null:
return $default(_that.authenticated,_that.userId,_that.role,_that.collegeId,_that.fullName,_that.profileStatus,_that.isDeleted,_that.mustChangePassword,_that.consentAccepted,_that.globalMaintenance,_that.globalMessage,_that.globalEndsAt,_that.collegeMaintenance,_that.collegeMessage,_that.collegeEndsAt,_that.collegeStatus,_that.collegeFlags,_that.minAppVersion,_that.platformAnnouncement);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BootStatus extends BootStatus {
  const _BootStatus({this.authenticated = false, @JsonKey(name: 'user_id') this.userId, this.role, @JsonKey(name: 'college_id') this.collegeId, @JsonKey(name: 'full_name') this.fullName, @JsonKey(name: 'profile_status') this.profileStatus, @JsonKey(name: 'is_deleted') this.isDeleted = false, @JsonKey(name: 'must_change_password') this.mustChangePassword = false, @JsonKey(name: 'consent_accepted') this.consentAccepted = false, @JsonKey(name: 'global_maintenance') this.globalMaintenance = false, @JsonKey(name: 'global_message') this.globalMessage, @JsonKey(name: 'global_ends_at') this.globalEndsAt, @JsonKey(name: 'college_maintenance') this.collegeMaintenance = false, @JsonKey(name: 'college_message') this.collegeMessage, @JsonKey(name: 'college_ends_at') this.collegeEndsAt, @JsonKey(name: 'college_status') this.collegeStatus, @JsonKey(name: 'college_flags')  Map<String, dynamic>? collegeFlags, @JsonKey(name: 'min_app_version') this.minAppVersion = '1.0.0', @JsonKey(name: 'platform_announcement') this.platformAnnouncement}): _collegeFlags = collegeFlags,super._();
  factory _BootStatus.fromJson(Map<String, dynamic> json) => _$BootStatusFromJson(json);

@override@JsonKey() final  bool authenticated;
@override@JsonKey(name: 'user_id') final  String? userId;
@override final  String? role;
@override@JsonKey(name: 'college_id') final  String? collegeId;
@override@JsonKey(name: 'full_name') final  String? fullName;
@override@JsonKey(name: 'profile_status') final  String? profileStatus;
@override@JsonKey(name: 'is_deleted') final  bool isDeleted;
@override@JsonKey(name: 'must_change_password') final  bool mustChangePassword;
@override@JsonKey(name: 'consent_accepted') final  bool consentAccepted;
@override@JsonKey(name: 'global_maintenance') final  bool globalMaintenance;
@override@JsonKey(name: 'global_message') final  String? globalMessage;
@override@JsonKey(name: 'global_ends_at') final  DateTime? globalEndsAt;
@override@JsonKey(name: 'college_maintenance') final  bool collegeMaintenance;
@override@JsonKey(name: 'college_message') final  String? collegeMessage;
@override@JsonKey(name: 'college_ends_at') final  DateTime? collegeEndsAt;
@override@JsonKey(name: 'college_status') final  String? collegeStatus;
 final  Map<String, dynamic>? _collegeFlags;
@override@JsonKey(name: 'college_flags') Map<String, dynamic>? get collegeFlags {
  final value = _collegeFlags;
  if (value == null) return null;
  if (_collegeFlags is EqualUnmodifiableMapView) return _collegeFlags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey(name: 'min_app_version') final  String minAppVersion;
@override@JsonKey(name: 'platform_announcement') final  String? platformAnnouncement;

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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BootStatus&&(identical(other.authenticated, authenticated) || other.authenticated == authenticated)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.role, role) || other.role == role)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.profileStatus, profileStatus) || other.profileStatus == profileStatus)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.mustChangePassword, mustChangePassword) || other.mustChangePassword == mustChangePassword)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted)&&(identical(other.globalMaintenance, globalMaintenance) || other.globalMaintenance == globalMaintenance)&&(identical(other.globalMessage, globalMessage) || other.globalMessage == globalMessage)&&(identical(other.globalEndsAt, globalEndsAt) || other.globalEndsAt == globalEndsAt)&&(identical(other.collegeMaintenance, collegeMaintenance) || other.collegeMaintenance == collegeMaintenance)&&(identical(other.collegeMessage, collegeMessage) || other.collegeMessage == collegeMessage)&&(identical(other.collegeEndsAt, collegeEndsAt) || other.collegeEndsAt == collegeEndsAt)&&(identical(other.collegeStatus, collegeStatus) || other.collegeStatus == collegeStatus)&&const DeepCollectionEquality().equals(other._collegeFlags, _collegeFlags)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.platformAnnouncement, platformAnnouncement) || other.platformAnnouncement == platformAnnouncement));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,authenticated,userId,role,collegeId,fullName,profileStatus,isDeleted,mustChangePassword,consentAccepted,globalMaintenance,globalMessage,globalEndsAt,collegeMaintenance,collegeMessage,collegeEndsAt,collegeStatus,const DeepCollectionEquality().hash(_collegeFlags),minAppVersion,platformAnnouncement]);

@override
String toString() {
  return 'BootStatus(authenticated: $authenticated, userId: $userId, role: $role, collegeId: $collegeId, fullName: $fullName, profileStatus: $profileStatus, isDeleted: $isDeleted, mustChangePassword: $mustChangePassword, consentAccepted: $consentAccepted, globalMaintenance: $globalMaintenance, globalMessage: $globalMessage, globalEndsAt: $globalEndsAt, collegeMaintenance: $collegeMaintenance, collegeMessage: $collegeMessage, collegeEndsAt: $collegeEndsAt, collegeStatus: $collegeStatus, collegeFlags: $collegeFlags, minAppVersion: $minAppVersion, platformAnnouncement: $platformAnnouncement)';
}


}

/// @nodoc
abstract mixin class _$BootStatusCopyWith<$Res> implements $BootStatusCopyWith<$Res> {
  factory _$BootStatusCopyWith(_BootStatus value, $Res Function(_BootStatus) _then) = __$BootStatusCopyWithImpl;
@override @useResult
$Res call({
 bool authenticated,@JsonKey(name: 'user_id') String? userId, String? role,@JsonKey(name: 'college_id') String? collegeId,@JsonKey(name: 'full_name') String? fullName,@JsonKey(name: 'profile_status') String? profileStatus,@JsonKey(name: 'is_deleted') bool isDeleted,@JsonKey(name: 'must_change_password') bool mustChangePassword,@JsonKey(name: 'consent_accepted') bool consentAccepted,@JsonKey(name: 'global_maintenance') bool globalMaintenance,@JsonKey(name: 'global_message') String? globalMessage,@JsonKey(name: 'global_ends_at') DateTime? globalEndsAt,@JsonKey(name: 'college_maintenance') bool collegeMaintenance,@JsonKey(name: 'college_message') String? collegeMessage,@JsonKey(name: 'college_ends_at') DateTime? collegeEndsAt,@JsonKey(name: 'college_status') String? collegeStatus,@JsonKey(name: 'college_flags') Map<String, dynamic>? collegeFlags,@JsonKey(name: 'min_app_version') String minAppVersion,@JsonKey(name: 'platform_announcement') String? platformAnnouncement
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
@override @pragma('vm:prefer-inline') $Res call({Object? authenticated = null,Object? userId = freezed,Object? role = freezed,Object? collegeId = freezed,Object? fullName = freezed,Object? profileStatus = freezed,Object? isDeleted = null,Object? mustChangePassword = null,Object? consentAccepted = null,Object? globalMaintenance = null,Object? globalMessage = freezed,Object? globalEndsAt = freezed,Object? collegeMaintenance = null,Object? collegeMessage = freezed,Object? collegeEndsAt = freezed,Object? collegeStatus = freezed,Object? collegeFlags = freezed,Object? minAppVersion = null,Object? platformAnnouncement = freezed,}) {
  return _then(_BootStatus(
authenticated: null == authenticated ? _self.authenticated : authenticated // ignore: cast_nullable_to_non_nullable
as bool,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,collegeId: freezed == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,profileStatus: freezed == profileStatus ? _self.profileStatus : profileStatus // ignore: cast_nullable_to_non_nullable
as String?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,mustChangePassword: null == mustChangePassword ? _self.mustChangePassword : mustChangePassword // ignore: cast_nullable_to_non_nullable
as bool,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,globalMaintenance: null == globalMaintenance ? _self.globalMaintenance : globalMaintenance // ignore: cast_nullable_to_non_nullable
as bool,globalMessage: freezed == globalMessage ? _self.globalMessage : globalMessage // ignore: cast_nullable_to_non_nullable
as String?,globalEndsAt: freezed == globalEndsAt ? _self.globalEndsAt : globalEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,collegeMaintenance: null == collegeMaintenance ? _self.collegeMaintenance : collegeMaintenance // ignore: cast_nullable_to_non_nullable
as bool,collegeMessage: freezed == collegeMessage ? _self.collegeMessage : collegeMessage // ignore: cast_nullable_to_non_nullable
as String?,collegeEndsAt: freezed == collegeEndsAt ? _self.collegeEndsAt : collegeEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,collegeStatus: freezed == collegeStatus ? _self.collegeStatus : collegeStatus // ignore: cast_nullable_to_non_nullable
as String?,collegeFlags: freezed == collegeFlags ? _self._collegeFlags : collegeFlags // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,platformAnnouncement: freezed == platformAnnouncement ? _self.platformAnnouncement : platformAnnouncement // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
