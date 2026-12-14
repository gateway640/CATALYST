// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'super_admin_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InstitutionModel {

 int get id; String get name;@JsonKey(name: 'short_code') String get shortCode;@JsonKey(name: 'logo_path') String? get logoPath; String? get address;@JsonKey(name: 'contact_email') String? get contactEmail;@JsonKey(name: 'contact_phone') String? get contactPhone; String? get website; String get timezone;@JsonKey(name: 'pin_length') int get pinLength;@JsonKey(name: 'pin_format_hint') String? get pinFormatHint;@JsonKey(name: 'bootstrapped_at') DateTime? get bootstrappedAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of InstitutionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstitutionModelCopyWith<InstitutionModel> get copyWith => _$InstitutionModelCopyWithImpl<InstitutionModel>(this as InstitutionModel, _$identity);

  /// Serializes this InstitutionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstitutionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortCode, shortCode) || other.shortCode == shortCode)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath)&&(identical(other.address, address) || other.address == address)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.website, website) || other.website == website)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.pinLength, pinLength) || other.pinLength == pinLength)&&(identical(other.pinFormatHint, pinFormatHint) || other.pinFormatHint == pinFormatHint)&&(identical(other.bootstrappedAt, bootstrappedAt) || other.bootstrappedAt == bootstrappedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,shortCode,logoPath,address,contactEmail,contactPhone,website,timezone,pinLength,pinFormatHint,bootstrappedAt,updatedAt);

@override
String toString() {
  return 'InstitutionModel(id: $id, name: $name, shortCode: $shortCode, logoPath: $logoPath, address: $address, contactEmail: $contactEmail, contactPhone: $contactPhone, website: $website, timezone: $timezone, pinLength: $pinLength, pinFormatHint: $pinFormatHint, bootstrappedAt: $bootstrappedAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $InstitutionModelCopyWith<$Res>  {
  factory $InstitutionModelCopyWith(InstitutionModel value, $Res Function(InstitutionModel) _then) = _$InstitutionModelCopyWithImpl;
@useResult
$Res call({
 int id, String name,@JsonKey(name: 'short_code') String shortCode,@JsonKey(name: 'logo_path') String? logoPath, String? address,@JsonKey(name: 'contact_email') String? contactEmail,@JsonKey(name: 'contact_phone') String? contactPhone, String? website, String timezone,@JsonKey(name: 'pin_length') int pinLength,@JsonKey(name: 'pin_format_hint') String? pinFormatHint,@JsonKey(name: 'bootstrapped_at') DateTime? bootstrappedAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$InstitutionModelCopyWithImpl<$Res>
    implements $InstitutionModelCopyWith<$Res> {
  _$InstitutionModelCopyWithImpl(this._self, this._then);

  final InstitutionModel _self;
  final $Res Function(InstitutionModel) _then;

/// Create a copy of InstitutionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? shortCode = null,Object? logoPath = freezed,Object? address = freezed,Object? contactEmail = freezed,Object? contactPhone = freezed,Object? website = freezed,Object? timezone = null,Object? pinLength = null,Object? pinFormatHint = freezed,Object? bootstrappedAt = freezed,Object? updatedAt = freezed,}) {
  return _then(InstitutionModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortCode: null == shortCode ? _self.shortCode : shortCode // ignore: cast_nullable_to_non_nullable
as String,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,pinLength: null == pinLength ? _self.pinLength : pinLength // ignore: cast_nullable_to_non_nullable
as int,pinFormatHint: freezed == pinFormatHint ? _self.pinFormatHint : pinFormatHint // ignore: cast_nullable_to_non_nullable
as String?,bootstrappedAt: freezed == bootstrappedAt ? _self.bootstrappedAt : bootstrappedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [InstitutionModel].
extension InstitutionModelPatterns on InstitutionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstitutionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstitutionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstitutionModel value)  $default,){
final _that = this;
switch (_that) {
case _InstitutionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstitutionModel value)?  $default,){
final _that = this;
switch (_that) {
case _InstitutionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name, @JsonKey(name: 'short_code')  String shortCode, @JsonKey(name: 'logo_path')  String? logoPath,  String? address, @JsonKey(name: 'contact_email')  String? contactEmail, @JsonKey(name: 'contact_phone')  String? contactPhone,  String? website,  String timezone, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'pin_format_hint')  String? pinFormatHint, @JsonKey(name: 'bootstrapped_at')  DateTime? bootstrappedAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstitutionModel() when $default != null:
return $default(_that.id,_that.name,_that.shortCode,_that.logoPath,_that.address,_that.contactEmail,_that.contactPhone,_that.website,_that.timezone,_that.pinLength,_that.pinFormatHint,_that.bootstrappedAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name, @JsonKey(name: 'short_code')  String shortCode, @JsonKey(name: 'logo_path')  String? logoPath,  String? address, @JsonKey(name: 'contact_email')  String? contactEmail, @JsonKey(name: 'contact_phone')  String? contactPhone,  String? website,  String timezone, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'pin_format_hint')  String? pinFormatHint, @JsonKey(name: 'bootstrapped_at')  DateTime? bootstrappedAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _InstitutionModel():
return $default(_that.id,_that.name,_that.shortCode,_that.logoPath,_that.address,_that.contactEmail,_that.contactPhone,_that.website,_that.timezone,_that.pinLength,_that.pinFormatHint,_that.bootstrappedAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name, @JsonKey(name: 'short_code')  String shortCode, @JsonKey(name: 'logo_path')  String? logoPath,  String? address, @JsonKey(name: 'contact_email')  String? contactEmail, @JsonKey(name: 'contact_phone')  String? contactPhone,  String? website,  String timezone, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'pin_format_hint')  String? pinFormatHint, @JsonKey(name: 'bootstrapped_at')  DateTime? bootstrappedAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _InstitutionModel() when $default != null:
return $default(_that.id,_that.name,_that.shortCode,_that.logoPath,_that.address,_that.contactEmail,_that.contactPhone,_that.website,_that.timezone,_that.pinLength,_that.pinFormatHint,_that.bootstrappedAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstitutionModel implements InstitutionModel {
  const _InstitutionModel({required this.id, required this.name, @JsonKey(name: 'short_code') this.shortCode = 'CAT', @JsonKey(name: 'logo_path') this.logoPath, this.address, @JsonKey(name: 'contact_email') this.contactEmail, @JsonKey(name: 'contact_phone') this.contactPhone, this.website, this.timezone = 'Asia/Kolkata', @JsonKey(name: 'pin_length') this.pinLength = 10, @JsonKey(name: 'pin_format_hint') this.pinFormatHint, @JsonKey(name: 'bootstrapped_at') this.bootstrappedAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _InstitutionModel.fromJson(Map<String, dynamic> json) => _$InstitutionModelFromJson(json);

@override final  int id;
@override final  String name;
@override@JsonKey(name: 'short_code') final  String shortCode;
@override@JsonKey(name: 'logo_path') final  String? logoPath;
@override final  String? address;
@override@JsonKey(name: 'contact_email') final  String? contactEmail;
@override@JsonKey(name: 'contact_phone') final  String? contactPhone;
@override final  String? website;
@override@JsonKey() final  String timezone;
@override@JsonKey(name: 'pin_length') final  int pinLength;
@override@JsonKey(name: 'pin_format_hint') final  String? pinFormatHint;
@override@JsonKey(name: 'bootstrapped_at') final  DateTime? bootstrappedAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of InstitutionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstitutionModelCopyWith<_InstitutionModel> get copyWith => __$InstitutionModelCopyWithImpl<_InstitutionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstitutionModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstitutionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortCode, shortCode) || other.shortCode == shortCode)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath)&&(identical(other.address, address) || other.address == address)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.website, website) || other.website == website)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.pinLength, pinLength) || other.pinLength == pinLength)&&(identical(other.pinFormatHint, pinFormatHint) || other.pinFormatHint == pinFormatHint)&&(identical(other.bootstrappedAt, bootstrappedAt) || other.bootstrappedAt == bootstrappedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,shortCode,logoPath,address,contactEmail,contactPhone,website,timezone,pinLength,pinFormatHint,bootstrappedAt,updatedAt);

@override
String toString() {
  return 'InstitutionModel(id: $id, name: $name, shortCode: $shortCode, logoPath: $logoPath, address: $address, contactEmail: $contactEmail, contactPhone: $contactPhone, website: $website, timezone: $timezone, pinLength: $pinLength, pinFormatHint: $pinFormatHint, bootstrappedAt: $bootstrappedAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$InstitutionModelCopyWith<$Res> implements $InstitutionModelCopyWith<$Res> {
  factory _$InstitutionModelCopyWith(_InstitutionModel value, $Res Function(_InstitutionModel) _then) = __$InstitutionModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name,@JsonKey(name: 'short_code') String shortCode,@JsonKey(name: 'logo_path') String? logoPath, String? address,@JsonKey(name: 'contact_email') String? contactEmail,@JsonKey(name: 'contact_phone') String? contactPhone, String? website, String timezone,@JsonKey(name: 'pin_length') int pinLength,@JsonKey(name: 'pin_format_hint') String? pinFormatHint,@JsonKey(name: 'bootstrapped_at') DateTime? bootstrappedAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$InstitutionModelCopyWithImpl<$Res>
    implements _$InstitutionModelCopyWith<$Res> {
  __$InstitutionModelCopyWithImpl(this._self, this._then);

  final _InstitutionModel _self;
  final $Res Function(_InstitutionModel) _then;

/// Create a copy of InstitutionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? shortCode = null,Object? logoPath = freezed,Object? address = freezed,Object? contactEmail = freezed,Object? contactPhone = freezed,Object? website = freezed,Object? timezone = null,Object? pinLength = null,Object? pinFormatHint = freezed,Object? bootstrappedAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_InstitutionModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortCode: null == shortCode ? _self.shortCode : shortCode // ignore: cast_nullable_to_non_nullable
as String,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,pinLength: null == pinLength ? _self.pinLength : pinLength // ignore: cast_nullable_to_non_nullable
as int,pinFormatHint: freezed == pinFormatHint ? _self.pinFormatHint : pinFormatHint // ignore: cast_nullable_to_non_nullable
as String?,bootstrappedAt: freezed == bootstrappedAt ? _self.bootstrappedAt : bootstrappedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$InstitutionSettingsModel {

 int get id;@JsonKey(name: 'maintenance_enabled') bool get maintenanceEnabled;@JsonKey(name: 'maintenance_message') String get maintenanceMessage;@JsonKey(name: 'maintenance_ends_at') DateTime? get maintenanceEndsAt;@JsonKey(name: 'min_app_version') String get minAppVersion;@JsonKey(name: 'platform_announcement') String? get platformAnnouncement;@JsonKey(name: 'attendance_threshold_pct') double get attendanceThresholdPct;@JsonKey(name: 'attendance_edit_window_hours') int get attendanceEditWindowHours;@JsonKey(name: 'allow_school_policy_overrides') bool get allowSchoolPolicyOverrides;@JsonKey(name: 'require_super_admin_result_approval') bool get requireSuperAdminResultApproval;@JsonKey(name: 'cross_school_approval_mode') String get crossSchoolApprovalMode;@JsonKey(name: 'visibility_controls_json') Map<String, dynamic>? get visibilityControlsJson;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of InstitutionSettingsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstitutionSettingsModelCopyWith<InstitutionSettingsModel> get copyWith => _$InstitutionSettingsModelCopyWithImpl<InstitutionSettingsModel>(this as InstitutionSettingsModel, _$identity);

  /// Serializes this InstitutionSettingsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstitutionSettingsModel&&(identical(other.id, id) || other.id == id)&&(identical(other.maintenanceEnabled, maintenanceEnabled) || other.maintenanceEnabled == maintenanceEnabled)&&(identical(other.maintenanceMessage, maintenanceMessage) || other.maintenanceMessage == maintenanceMessage)&&(identical(other.maintenanceEndsAt, maintenanceEndsAt) || other.maintenanceEndsAt == maintenanceEndsAt)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.platformAnnouncement, platformAnnouncement) || other.platformAnnouncement == platformAnnouncement)&&(identical(other.attendanceThresholdPct, attendanceThresholdPct) || other.attendanceThresholdPct == attendanceThresholdPct)&&(identical(other.attendanceEditWindowHours, attendanceEditWindowHours) || other.attendanceEditWindowHours == attendanceEditWindowHours)&&(identical(other.allowSchoolPolicyOverrides, allowSchoolPolicyOverrides) || other.allowSchoolPolicyOverrides == allowSchoolPolicyOverrides)&&(identical(other.requireSuperAdminResultApproval, requireSuperAdminResultApproval) || other.requireSuperAdminResultApproval == requireSuperAdminResultApproval)&&(identical(other.crossSchoolApprovalMode, crossSchoolApprovalMode) || other.crossSchoolApprovalMode == crossSchoolApprovalMode)&&const DeepCollectionEquality().equals(other.visibilityControlsJson, visibilityControlsJson)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,maintenanceEnabled,maintenanceMessage,maintenanceEndsAt,minAppVersion,platformAnnouncement,attendanceThresholdPct,attendanceEditWindowHours,allowSchoolPolicyOverrides,requireSuperAdminResultApproval,crossSchoolApprovalMode,const DeepCollectionEquality().hash(visibilityControlsJson),updatedAt);

@override
String toString() {
  return 'InstitutionSettingsModel(id: $id, maintenanceEnabled: $maintenanceEnabled, maintenanceMessage: $maintenanceMessage, maintenanceEndsAt: $maintenanceEndsAt, minAppVersion: $minAppVersion, platformAnnouncement: $platformAnnouncement, attendanceThresholdPct: $attendanceThresholdPct, attendanceEditWindowHours: $attendanceEditWindowHours, allowSchoolPolicyOverrides: $allowSchoolPolicyOverrides, requireSuperAdminResultApproval: $requireSuperAdminResultApproval, crossSchoolApprovalMode: $crossSchoolApprovalMode, visibilityControlsJson: $visibilityControlsJson, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $InstitutionSettingsModelCopyWith<$Res>  {
  factory $InstitutionSettingsModelCopyWith(InstitutionSettingsModel value, $Res Function(InstitutionSettingsModel) _then) = _$InstitutionSettingsModelCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'maintenance_enabled') bool maintenanceEnabled,@JsonKey(name: 'maintenance_message') String maintenanceMessage,@JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt,@JsonKey(name: 'min_app_version') String minAppVersion,@JsonKey(name: 'platform_announcement') String? platformAnnouncement,@JsonKey(name: 'attendance_threshold_pct') double attendanceThresholdPct,@JsonKey(name: 'attendance_edit_window_hours') int attendanceEditWindowHours,@JsonKey(name: 'allow_school_policy_overrides') bool allowSchoolPolicyOverrides,@JsonKey(name: 'require_super_admin_result_approval') bool requireSuperAdminResultApproval,@JsonKey(name: 'cross_school_approval_mode') String crossSchoolApprovalMode,@JsonKey(name: 'visibility_controls_json') Map<String, dynamic>? visibilityControlsJson,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$InstitutionSettingsModelCopyWithImpl<$Res>
    implements $InstitutionSettingsModelCopyWith<$Res> {
  _$InstitutionSettingsModelCopyWithImpl(this._self, this._then);

  final InstitutionSettingsModel _self;
  final $Res Function(InstitutionSettingsModel) _then;

/// Create a copy of InstitutionSettingsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? maintenanceEnabled = null,Object? maintenanceMessage = null,Object? maintenanceEndsAt = freezed,Object? minAppVersion = null,Object? platformAnnouncement = freezed,Object? attendanceThresholdPct = null,Object? attendanceEditWindowHours = null,Object? allowSchoolPolicyOverrides = null,Object? requireSuperAdminResultApproval = null,Object? crossSchoolApprovalMode = null,Object? visibilityControlsJson = freezed,Object? updatedAt = freezed,}) {
  return _then(InstitutionSettingsModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,maintenanceEnabled: null == maintenanceEnabled ? _self.maintenanceEnabled : maintenanceEnabled // ignore: cast_nullable_to_non_nullable
as bool,maintenanceMessage: null == maintenanceMessage ? _self.maintenanceMessage : maintenanceMessage // ignore: cast_nullable_to_non_nullable
as String,maintenanceEndsAt: freezed == maintenanceEndsAt ? _self.maintenanceEndsAt : maintenanceEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,platformAnnouncement: freezed == platformAnnouncement ? _self.platformAnnouncement : platformAnnouncement // ignore: cast_nullable_to_non_nullable
as String?,attendanceThresholdPct: null == attendanceThresholdPct ? _self.attendanceThresholdPct : attendanceThresholdPct // ignore: cast_nullable_to_non_nullable
as double,attendanceEditWindowHours: null == attendanceEditWindowHours ? _self.attendanceEditWindowHours : attendanceEditWindowHours // ignore: cast_nullable_to_non_nullable
as int,allowSchoolPolicyOverrides: null == allowSchoolPolicyOverrides ? _self.allowSchoolPolicyOverrides : allowSchoolPolicyOverrides // ignore: cast_nullable_to_non_nullable
as bool,requireSuperAdminResultApproval: null == requireSuperAdminResultApproval ? _self.requireSuperAdminResultApproval : requireSuperAdminResultApproval // ignore: cast_nullable_to_non_nullable
as bool,crossSchoolApprovalMode: null == crossSchoolApprovalMode ? _self.crossSchoolApprovalMode : crossSchoolApprovalMode // ignore: cast_nullable_to_non_nullable
as String,visibilityControlsJson: freezed == visibilityControlsJson ? _self.visibilityControlsJson : visibilityControlsJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [InstitutionSettingsModel].
extension InstitutionSettingsModelPatterns on InstitutionSettingsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstitutionSettingsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstitutionSettingsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstitutionSettingsModel value)  $default,){
final _that = this;
switch (_that) {
case _InstitutionSettingsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstitutionSettingsModel value)?  $default,){
final _that = this;
switch (_that) {
case _InstitutionSettingsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement, @JsonKey(name: 'attendance_threshold_pct')  double attendanceThresholdPct, @JsonKey(name: 'attendance_edit_window_hours')  int attendanceEditWindowHours, @JsonKey(name: 'allow_school_policy_overrides')  bool allowSchoolPolicyOverrides, @JsonKey(name: 'require_super_admin_result_approval')  bool requireSuperAdminResultApproval, @JsonKey(name: 'cross_school_approval_mode')  String crossSchoolApprovalMode, @JsonKey(name: 'visibility_controls_json')  Map<String, dynamic>? visibilityControlsJson, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstitutionSettingsModel() when $default != null:
return $default(_that.id,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt,_that.minAppVersion,_that.platformAnnouncement,_that.attendanceThresholdPct,_that.attendanceEditWindowHours,_that.allowSchoolPolicyOverrides,_that.requireSuperAdminResultApproval,_that.crossSchoolApprovalMode,_that.visibilityControlsJson,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement, @JsonKey(name: 'attendance_threshold_pct')  double attendanceThresholdPct, @JsonKey(name: 'attendance_edit_window_hours')  int attendanceEditWindowHours, @JsonKey(name: 'allow_school_policy_overrides')  bool allowSchoolPolicyOverrides, @JsonKey(name: 'require_super_admin_result_approval')  bool requireSuperAdminResultApproval, @JsonKey(name: 'cross_school_approval_mode')  String crossSchoolApprovalMode, @JsonKey(name: 'visibility_controls_json')  Map<String, dynamic>? visibilityControlsJson, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _InstitutionSettingsModel():
return $default(_that.id,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt,_that.minAppVersion,_that.platformAnnouncement,_that.attendanceThresholdPct,_that.attendanceEditWindowHours,_that.allowSchoolPolicyOverrides,_that.requireSuperAdminResultApproval,_that.crossSchoolApprovalMode,_that.visibilityControlsJson,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement, @JsonKey(name: 'attendance_threshold_pct')  double attendanceThresholdPct, @JsonKey(name: 'attendance_edit_window_hours')  int attendanceEditWindowHours, @JsonKey(name: 'allow_school_policy_overrides')  bool allowSchoolPolicyOverrides, @JsonKey(name: 'require_super_admin_result_approval')  bool requireSuperAdminResultApproval, @JsonKey(name: 'cross_school_approval_mode')  String crossSchoolApprovalMode, @JsonKey(name: 'visibility_controls_json')  Map<String, dynamic>? visibilityControlsJson, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _InstitutionSettingsModel() when $default != null:
return $default(_that.id,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt,_that.minAppVersion,_that.platformAnnouncement,_that.attendanceThresholdPct,_that.attendanceEditWindowHours,_that.allowSchoolPolicyOverrides,_that.requireSuperAdminResultApproval,_that.crossSchoolApprovalMode,_that.visibilityControlsJson,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstitutionSettingsModel implements InstitutionSettingsModel {
  const _InstitutionSettingsModel({required this.id, @JsonKey(name: 'maintenance_enabled') this.maintenanceEnabled = false, @JsonKey(name: 'maintenance_message') required this.maintenanceMessage, @JsonKey(name: 'maintenance_ends_at') this.maintenanceEndsAt, @JsonKey(name: 'min_app_version') this.minAppVersion = '1.0.0', @JsonKey(name: 'platform_announcement') this.platformAnnouncement, @JsonKey(name: 'attendance_threshold_pct') this.attendanceThresholdPct = 75.0, @JsonKey(name: 'attendance_edit_window_hours') this.attendanceEditWindowHours = 24, @JsonKey(name: 'allow_school_policy_overrides') this.allowSchoolPolicyOverrides = false, @JsonKey(name: 'require_super_admin_result_approval') this.requireSuperAdminResultApproval = false, @JsonKey(name: 'cross_school_approval_mode') this.crossSchoolApprovalMode = 'either_or_super', @JsonKey(name: 'visibility_controls_json')  Map<String, dynamic>? visibilityControlsJson, @JsonKey(name: 'updated_at') this.updatedAt}): _visibilityControlsJson = visibilityControlsJson;
  factory _InstitutionSettingsModel.fromJson(Map<String, dynamic> json) => _$InstitutionSettingsModelFromJson(json);

@override final  int id;
@override@JsonKey(name: 'maintenance_enabled') final  bool maintenanceEnabled;
@override@JsonKey(name: 'maintenance_message') final  String maintenanceMessage;
@override@JsonKey(name: 'maintenance_ends_at') final  DateTime? maintenanceEndsAt;
@override@JsonKey(name: 'min_app_version') final  String minAppVersion;
@override@JsonKey(name: 'platform_announcement') final  String? platformAnnouncement;
@override@JsonKey(name: 'attendance_threshold_pct') final  double attendanceThresholdPct;
@override@JsonKey(name: 'attendance_edit_window_hours') final  int attendanceEditWindowHours;
@override@JsonKey(name: 'allow_school_policy_overrides') final  bool allowSchoolPolicyOverrides;
@override@JsonKey(name: 'require_super_admin_result_approval') final  bool requireSuperAdminResultApproval;
@override@JsonKey(name: 'cross_school_approval_mode') final  String crossSchoolApprovalMode;
 final  Map<String, dynamic>? _visibilityControlsJson;
@override@JsonKey(name: 'visibility_controls_json') Map<String, dynamic>? get visibilityControlsJson {
  final value = _visibilityControlsJson;
  if (value == null) return null;
  if (_visibilityControlsJson is EqualUnmodifiableMapView) return _visibilityControlsJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of InstitutionSettingsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstitutionSettingsModelCopyWith<_InstitutionSettingsModel> get copyWith => __$InstitutionSettingsModelCopyWithImpl<_InstitutionSettingsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstitutionSettingsModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstitutionSettingsModel&&(identical(other.id, id) || other.id == id)&&(identical(other.maintenanceEnabled, maintenanceEnabled) || other.maintenanceEnabled == maintenanceEnabled)&&(identical(other.maintenanceMessage, maintenanceMessage) || other.maintenanceMessage == maintenanceMessage)&&(identical(other.maintenanceEndsAt, maintenanceEndsAt) || other.maintenanceEndsAt == maintenanceEndsAt)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.platformAnnouncement, platformAnnouncement) || other.platformAnnouncement == platformAnnouncement)&&(identical(other.attendanceThresholdPct, attendanceThresholdPct) || other.attendanceThresholdPct == attendanceThresholdPct)&&(identical(other.attendanceEditWindowHours, attendanceEditWindowHours) || other.attendanceEditWindowHours == attendanceEditWindowHours)&&(identical(other.allowSchoolPolicyOverrides, allowSchoolPolicyOverrides) || other.allowSchoolPolicyOverrides == allowSchoolPolicyOverrides)&&(identical(other.requireSuperAdminResultApproval, requireSuperAdminResultApproval) || other.requireSuperAdminResultApproval == requireSuperAdminResultApproval)&&(identical(other.crossSchoolApprovalMode, crossSchoolApprovalMode) || other.crossSchoolApprovalMode == crossSchoolApprovalMode)&&const DeepCollectionEquality().equals(other._visibilityControlsJson, _visibilityControlsJson)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,maintenanceEnabled,maintenanceMessage,maintenanceEndsAt,minAppVersion,platformAnnouncement,attendanceThresholdPct,attendanceEditWindowHours,allowSchoolPolicyOverrides,requireSuperAdminResultApproval,crossSchoolApprovalMode,const DeepCollectionEquality().hash(_visibilityControlsJson),updatedAt);

@override
String toString() {
  return 'InstitutionSettingsModel(id: $id, maintenanceEnabled: $maintenanceEnabled, maintenanceMessage: $maintenanceMessage, maintenanceEndsAt: $maintenanceEndsAt, minAppVersion: $minAppVersion, platformAnnouncement: $platformAnnouncement, attendanceThresholdPct: $attendanceThresholdPct, attendanceEditWindowHours: $attendanceEditWindowHours, allowSchoolPolicyOverrides: $allowSchoolPolicyOverrides, requireSuperAdminResultApproval: $requireSuperAdminResultApproval, crossSchoolApprovalMode: $crossSchoolApprovalMode, visibilityControlsJson: $visibilityControlsJson, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$InstitutionSettingsModelCopyWith<$Res> implements $InstitutionSettingsModelCopyWith<$Res> {
  factory _$InstitutionSettingsModelCopyWith(_InstitutionSettingsModel value, $Res Function(_InstitutionSettingsModel) _then) = __$InstitutionSettingsModelCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'maintenance_enabled') bool maintenanceEnabled,@JsonKey(name: 'maintenance_message') String maintenanceMessage,@JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt,@JsonKey(name: 'min_app_version') String minAppVersion,@JsonKey(name: 'platform_announcement') String? platformAnnouncement,@JsonKey(name: 'attendance_threshold_pct') double attendanceThresholdPct,@JsonKey(name: 'attendance_edit_window_hours') int attendanceEditWindowHours,@JsonKey(name: 'allow_school_policy_overrides') bool allowSchoolPolicyOverrides,@JsonKey(name: 'require_super_admin_result_approval') bool requireSuperAdminResultApproval,@JsonKey(name: 'cross_school_approval_mode') String crossSchoolApprovalMode,@JsonKey(name: 'visibility_controls_json') Map<String, dynamic>? visibilityControlsJson,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$InstitutionSettingsModelCopyWithImpl<$Res>
    implements _$InstitutionSettingsModelCopyWith<$Res> {
  __$InstitutionSettingsModelCopyWithImpl(this._self, this._then);

  final _InstitutionSettingsModel _self;
  final $Res Function(_InstitutionSettingsModel) _then;

/// Create a copy of InstitutionSettingsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? maintenanceEnabled = null,Object? maintenanceMessage = null,Object? maintenanceEndsAt = freezed,Object? minAppVersion = null,Object? platformAnnouncement = freezed,Object? attendanceThresholdPct = null,Object? attendanceEditWindowHours = null,Object? allowSchoolPolicyOverrides = null,Object? requireSuperAdminResultApproval = null,Object? crossSchoolApprovalMode = null,Object? visibilityControlsJson = freezed,Object? updatedAt = freezed,}) {
  return _then(_InstitutionSettingsModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,maintenanceEnabled: null == maintenanceEnabled ? _self.maintenanceEnabled : maintenanceEnabled // ignore: cast_nullable_to_non_nullable
as bool,maintenanceMessage: null == maintenanceMessage ? _self.maintenanceMessage : maintenanceMessage // ignore: cast_nullable_to_non_nullable
as String,maintenanceEndsAt: freezed == maintenanceEndsAt ? _self.maintenanceEndsAt : maintenanceEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,platformAnnouncement: freezed == platformAnnouncement ? _self.platformAnnouncement : platformAnnouncement // ignore: cast_nullable_to_non_nullable
as String?,attendanceThresholdPct: null == attendanceThresholdPct ? _self.attendanceThresholdPct : attendanceThresholdPct // ignore: cast_nullable_to_non_nullable
as double,attendanceEditWindowHours: null == attendanceEditWindowHours ? _self.attendanceEditWindowHours : attendanceEditWindowHours // ignore: cast_nullable_to_non_nullable
as int,allowSchoolPolicyOverrides: null == allowSchoolPolicyOverrides ? _self.allowSchoolPolicyOverrides : allowSchoolPolicyOverrides // ignore: cast_nullable_to_non_nullable
as bool,requireSuperAdminResultApproval: null == requireSuperAdminResultApproval ? _self.requireSuperAdminResultApproval : requireSuperAdminResultApproval // ignore: cast_nullable_to_non_nullable
as bool,crossSchoolApprovalMode: null == crossSchoolApprovalMode ? _self.crossSchoolApprovalMode : crossSchoolApprovalMode // ignore: cast_nullable_to_non_nullable
as String,visibilityControlsJson: freezed == visibilityControlsJson ? _self._visibilityControlsJson : visibilityControlsJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$SchoolModel {

 String get id; String get name; String get code; String? get description;@JsonKey(name: 'logo_path') String? get logoPath; String? get address;@JsonKey(name: 'contact_email') String? get contactEmail;@JsonKey(name: 'contact_phone') String? get contactPhone;@JsonKey(name: 'pin_length') int get pinLength;@JsonKey(name: 'attendance_threshold_pct') double get attendanceThresholdPct;@JsonKey(name: 'attendance_edit_window_hours') int get attendanceEditWindowHours; String get status;@JsonKey(name: 'omr_enabled') bool get omrEnabled;@JsonKey(name: 'ai_enabled') bool get aiEnabled;@JsonKey(name: 'quizzes_enabled') bool get quizzesEnabled;@JsonKey(name: 'fees_enabled') bool get feesEnabled;@JsonKey(name: 'certificates_enabled') bool get certificatesEnabled;@JsonKey(name: 'admissions_enabled') bool get admissionsEnabled;@JsonKey(name: 'hostel_enabled') bool get hostelEnabled;@JsonKey(name: 'transport_enabled') bool get transportEnabled;@JsonKey(name: 'library_enabled') bool get libraryEnabled;@JsonKey(name: 'placements_enabled') bool get placementsEnabled;@JsonKey(name: 'allow_policy_overrides') bool get allowPolicyOverrides;@JsonKey(name: 'max_students') int? get maxStudents;@JsonKey(name: 'max_faculty') int? get maxFaculty;@JsonKey(name: 'storage_quota_mb') int get storageQuotaMb;@JsonKey(name: 'maintenance_enabled') bool get maintenanceEnabled;@JsonKey(name: 'maintenance_message') String? get maintenanceMessage;@JsonKey(name: 'maintenance_ends_at') DateTime? get maintenanceEndsAt;@JsonKey(name: 'omr_auto_validate') bool get omrAutoValidate;@JsonKey(name: 'leave_approval_levels') int get leaveApprovalLevels;@JsonKey(name: 'visibility_controls_json') Map<String, dynamic>? get visibilityControlsJson;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'deleted_at') DateTime? get deletedAt;
/// Create a copy of SchoolModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SchoolModelCopyWith<SchoolModel> get copyWith => _$SchoolModelCopyWithImpl<SchoolModel>(this as SchoolModel, _$identity);

  /// Serializes this SchoolModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SchoolModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.description, description) || other.description == description)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath)&&(identical(other.address, address) || other.address == address)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.pinLength, pinLength) || other.pinLength == pinLength)&&(identical(other.attendanceThresholdPct, attendanceThresholdPct) || other.attendanceThresholdPct == attendanceThresholdPct)&&(identical(other.attendanceEditWindowHours, attendanceEditWindowHours) || other.attendanceEditWindowHours == attendanceEditWindowHours)&&(identical(other.status, status) || other.status == status)&&(identical(other.omrEnabled, omrEnabled) || other.omrEnabled == omrEnabled)&&(identical(other.aiEnabled, aiEnabled) || other.aiEnabled == aiEnabled)&&(identical(other.quizzesEnabled, quizzesEnabled) || other.quizzesEnabled == quizzesEnabled)&&(identical(other.feesEnabled, feesEnabled) || other.feesEnabled == feesEnabled)&&(identical(other.certificatesEnabled, certificatesEnabled) || other.certificatesEnabled == certificatesEnabled)&&(identical(other.admissionsEnabled, admissionsEnabled) || other.admissionsEnabled == admissionsEnabled)&&(identical(other.hostelEnabled, hostelEnabled) || other.hostelEnabled == hostelEnabled)&&(identical(other.transportEnabled, transportEnabled) || other.transportEnabled == transportEnabled)&&(identical(other.libraryEnabled, libraryEnabled) || other.libraryEnabled == libraryEnabled)&&(identical(other.placementsEnabled, placementsEnabled) || other.placementsEnabled == placementsEnabled)&&(identical(other.allowPolicyOverrides, allowPolicyOverrides) || other.allowPolicyOverrides == allowPolicyOverrides)&&(identical(other.maxStudents, maxStudents) || other.maxStudents == maxStudents)&&(identical(other.maxFaculty, maxFaculty) || other.maxFaculty == maxFaculty)&&(identical(other.storageQuotaMb, storageQuotaMb) || other.storageQuotaMb == storageQuotaMb)&&(identical(other.maintenanceEnabled, maintenanceEnabled) || other.maintenanceEnabled == maintenanceEnabled)&&(identical(other.maintenanceMessage, maintenanceMessage) || other.maintenanceMessage == maintenanceMessage)&&(identical(other.maintenanceEndsAt, maintenanceEndsAt) || other.maintenanceEndsAt == maintenanceEndsAt)&&(identical(other.omrAutoValidate, omrAutoValidate) || other.omrAutoValidate == omrAutoValidate)&&(identical(other.leaveApprovalLevels, leaveApprovalLevels) || other.leaveApprovalLevels == leaveApprovalLevels)&&const DeepCollectionEquality().equals(other.visibilityControlsJson, visibilityControlsJson)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,code,description,logoPath,address,contactEmail,contactPhone,pinLength,attendanceThresholdPct,attendanceEditWindowHours,status,omrEnabled,aiEnabled,quizzesEnabled,feesEnabled,certificatesEnabled,admissionsEnabled,hostelEnabled,transportEnabled,libraryEnabled,placementsEnabled,allowPolicyOverrides,maxStudents,maxFaculty,storageQuotaMb,maintenanceEnabled,maintenanceMessage,maintenanceEndsAt,omrAutoValidate,leaveApprovalLevels,const DeepCollectionEquality().hash(visibilityControlsJson),createdAt,deletedAt]);

@override
String toString() {
  return 'SchoolModel(id: $id, name: $name, code: $code, description: $description, logoPath: $logoPath, address: $address, contactEmail: $contactEmail, contactPhone: $contactPhone, pinLength: $pinLength, attendanceThresholdPct: $attendanceThresholdPct, attendanceEditWindowHours: $attendanceEditWindowHours, status: $status, omrEnabled: $omrEnabled, aiEnabled: $aiEnabled, quizzesEnabled: $quizzesEnabled, feesEnabled: $feesEnabled, certificatesEnabled: $certificatesEnabled, admissionsEnabled: $admissionsEnabled, hostelEnabled: $hostelEnabled, transportEnabled: $transportEnabled, libraryEnabled: $libraryEnabled, placementsEnabled: $placementsEnabled, allowPolicyOverrides: $allowPolicyOverrides, maxStudents: $maxStudents, maxFaculty: $maxFaculty, storageQuotaMb: $storageQuotaMb, maintenanceEnabled: $maintenanceEnabled, maintenanceMessage: $maintenanceMessage, maintenanceEndsAt: $maintenanceEndsAt, omrAutoValidate: $omrAutoValidate, leaveApprovalLevels: $leaveApprovalLevels, visibilityControlsJson: $visibilityControlsJson, createdAt: $createdAt, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $SchoolModelCopyWith<$Res>  {
  factory $SchoolModelCopyWith(SchoolModel value, $Res Function(SchoolModel) _then) = _$SchoolModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String code, String? description,@JsonKey(name: 'logo_path') String? logoPath, String? address,@JsonKey(name: 'contact_email') String? contactEmail,@JsonKey(name: 'contact_phone') String? contactPhone,@JsonKey(name: 'pin_length') int pinLength,@JsonKey(name: 'attendance_threshold_pct') double attendanceThresholdPct,@JsonKey(name: 'attendance_edit_window_hours') int attendanceEditWindowHours, String status,@JsonKey(name: 'omr_enabled') bool omrEnabled,@JsonKey(name: 'ai_enabled') bool aiEnabled,@JsonKey(name: 'quizzes_enabled') bool quizzesEnabled,@JsonKey(name: 'fees_enabled') bool feesEnabled,@JsonKey(name: 'certificates_enabled') bool certificatesEnabled,@JsonKey(name: 'admissions_enabled') bool admissionsEnabled,@JsonKey(name: 'hostel_enabled') bool hostelEnabled,@JsonKey(name: 'transport_enabled') bool transportEnabled,@JsonKey(name: 'library_enabled') bool libraryEnabled,@JsonKey(name: 'placements_enabled') bool placementsEnabled,@JsonKey(name: 'allow_policy_overrides') bool allowPolicyOverrides,@JsonKey(name: 'max_students') int? maxStudents,@JsonKey(name: 'max_faculty') int? maxFaculty,@JsonKey(name: 'storage_quota_mb') int storageQuotaMb,@JsonKey(name: 'maintenance_enabled') bool maintenanceEnabled,@JsonKey(name: 'maintenance_message') String? maintenanceMessage,@JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt,@JsonKey(name: 'omr_auto_validate') bool omrAutoValidate,@JsonKey(name: 'leave_approval_levels') int leaveApprovalLevels,@JsonKey(name: 'visibility_controls_json') Map<String, dynamic>? visibilityControlsJson,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'deleted_at') DateTime? deletedAt
});




}
/// @nodoc
class _$SchoolModelCopyWithImpl<$Res>
    implements $SchoolModelCopyWith<$Res> {
  _$SchoolModelCopyWithImpl(this._self, this._then);

  final SchoolModel _self;
  final $Res Function(SchoolModel) _then;

/// Create a copy of SchoolModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? code = null,Object? description = freezed,Object? logoPath = freezed,Object? address = freezed,Object? contactEmail = freezed,Object? contactPhone = freezed,Object? pinLength = null,Object? attendanceThresholdPct = null,Object? attendanceEditWindowHours = null,Object? status = null,Object? omrEnabled = null,Object? aiEnabled = null,Object? quizzesEnabled = null,Object? feesEnabled = null,Object? certificatesEnabled = null,Object? admissionsEnabled = null,Object? hostelEnabled = null,Object? transportEnabled = null,Object? libraryEnabled = null,Object? placementsEnabled = null,Object? allowPolicyOverrides = null,Object? maxStudents = freezed,Object? maxFaculty = freezed,Object? storageQuotaMb = null,Object? maintenanceEnabled = null,Object? maintenanceMessage = freezed,Object? maintenanceEndsAt = freezed,Object? omrAutoValidate = null,Object? leaveApprovalLevels = null,Object? visibilityControlsJson = freezed,Object? createdAt = freezed,Object? deletedAt = freezed,}) {
  return _then(SchoolModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,pinLength: null == pinLength ? _self.pinLength : pinLength // ignore: cast_nullable_to_non_nullable
as int,attendanceThresholdPct: null == attendanceThresholdPct ? _self.attendanceThresholdPct : attendanceThresholdPct // ignore: cast_nullable_to_non_nullable
as double,attendanceEditWindowHours: null == attendanceEditWindowHours ? _self.attendanceEditWindowHours : attendanceEditWindowHours // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,omrEnabled: null == omrEnabled ? _self.omrEnabled : omrEnabled // ignore: cast_nullable_to_non_nullable
as bool,aiEnabled: null == aiEnabled ? _self.aiEnabled : aiEnabled // ignore: cast_nullable_to_non_nullable
as bool,quizzesEnabled: null == quizzesEnabled ? _self.quizzesEnabled : quizzesEnabled // ignore: cast_nullable_to_non_nullable
as bool,feesEnabled: null == feesEnabled ? _self.feesEnabled : feesEnabled // ignore: cast_nullable_to_non_nullable
as bool,certificatesEnabled: null == certificatesEnabled ? _self.certificatesEnabled : certificatesEnabled // ignore: cast_nullable_to_non_nullable
as bool,admissionsEnabled: null == admissionsEnabled ? _self.admissionsEnabled : admissionsEnabled // ignore: cast_nullable_to_non_nullable
as bool,hostelEnabled: null == hostelEnabled ? _self.hostelEnabled : hostelEnabled // ignore: cast_nullable_to_non_nullable
as bool,transportEnabled: null == transportEnabled ? _self.transportEnabled : transportEnabled // ignore: cast_nullable_to_non_nullable
as bool,libraryEnabled: null == libraryEnabled ? _self.libraryEnabled : libraryEnabled // ignore: cast_nullable_to_non_nullable
as bool,placementsEnabled: null == placementsEnabled ? _self.placementsEnabled : placementsEnabled // ignore: cast_nullable_to_non_nullable
as bool,allowPolicyOverrides: null == allowPolicyOverrides ? _self.allowPolicyOverrides : allowPolicyOverrides // ignore: cast_nullable_to_non_nullable
as bool,maxStudents: freezed == maxStudents ? _self.maxStudents : maxStudents // ignore: cast_nullable_to_non_nullable
as int?,maxFaculty: freezed == maxFaculty ? _self.maxFaculty : maxFaculty // ignore: cast_nullable_to_non_nullable
as int?,storageQuotaMb: null == storageQuotaMb ? _self.storageQuotaMb : storageQuotaMb // ignore: cast_nullable_to_non_nullable
as int,maintenanceEnabled: null == maintenanceEnabled ? _self.maintenanceEnabled : maintenanceEnabled // ignore: cast_nullable_to_non_nullable
as bool,maintenanceMessage: freezed == maintenanceMessage ? _self.maintenanceMessage : maintenanceMessage // ignore: cast_nullable_to_non_nullable
as String?,maintenanceEndsAt: freezed == maintenanceEndsAt ? _self.maintenanceEndsAt : maintenanceEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,omrAutoValidate: null == omrAutoValidate ? _self.omrAutoValidate : omrAutoValidate // ignore: cast_nullable_to_non_nullable
as bool,leaveApprovalLevels: null == leaveApprovalLevels ? _self.leaveApprovalLevels : leaveApprovalLevels // ignore: cast_nullable_to_non_nullable
as int,visibilityControlsJson: freezed == visibilityControlsJson ? _self.visibilityControlsJson : visibilityControlsJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SchoolModel].
extension SchoolModelPatterns on SchoolModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SchoolModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SchoolModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SchoolModel value)  $default,){
final _that = this;
switch (_that) {
case _SchoolModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SchoolModel value)?  $default,){
final _that = this;
switch (_that) {
case _SchoolModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String code,  String? description, @JsonKey(name: 'logo_path')  String? logoPath,  String? address, @JsonKey(name: 'contact_email')  String? contactEmail, @JsonKey(name: 'contact_phone')  String? contactPhone, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'attendance_threshold_pct')  double attendanceThresholdPct, @JsonKey(name: 'attendance_edit_window_hours')  int attendanceEditWindowHours,  String status, @JsonKey(name: 'omr_enabled')  bool omrEnabled, @JsonKey(name: 'ai_enabled')  bool aiEnabled, @JsonKey(name: 'quizzes_enabled')  bool quizzesEnabled, @JsonKey(name: 'fees_enabled')  bool feesEnabled, @JsonKey(name: 'certificates_enabled')  bool certificatesEnabled, @JsonKey(name: 'admissions_enabled')  bool admissionsEnabled, @JsonKey(name: 'hostel_enabled')  bool hostelEnabled, @JsonKey(name: 'transport_enabled')  bool transportEnabled, @JsonKey(name: 'library_enabled')  bool libraryEnabled, @JsonKey(name: 'placements_enabled')  bool placementsEnabled, @JsonKey(name: 'allow_policy_overrides')  bool allowPolicyOverrides, @JsonKey(name: 'max_students')  int? maxStudents, @JsonKey(name: 'max_faculty')  int? maxFaculty, @JsonKey(name: 'storage_quota_mb')  int storageQuotaMb, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String? maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt, @JsonKey(name: 'omr_auto_validate')  bool omrAutoValidate, @JsonKey(name: 'leave_approval_levels')  int leaveApprovalLevels, @JsonKey(name: 'visibility_controls_json')  Map<String, dynamic>? visibilityControlsJson, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'deleted_at')  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SchoolModel() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.description,_that.logoPath,_that.address,_that.contactEmail,_that.contactPhone,_that.pinLength,_that.attendanceThresholdPct,_that.attendanceEditWindowHours,_that.status,_that.omrEnabled,_that.aiEnabled,_that.quizzesEnabled,_that.feesEnabled,_that.certificatesEnabled,_that.admissionsEnabled,_that.hostelEnabled,_that.transportEnabled,_that.libraryEnabled,_that.placementsEnabled,_that.allowPolicyOverrides,_that.maxStudents,_that.maxFaculty,_that.storageQuotaMb,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt,_that.omrAutoValidate,_that.leaveApprovalLevels,_that.visibilityControlsJson,_that.createdAt,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String code,  String? description, @JsonKey(name: 'logo_path')  String? logoPath,  String? address, @JsonKey(name: 'contact_email')  String? contactEmail, @JsonKey(name: 'contact_phone')  String? contactPhone, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'attendance_threshold_pct')  double attendanceThresholdPct, @JsonKey(name: 'attendance_edit_window_hours')  int attendanceEditWindowHours,  String status, @JsonKey(name: 'omr_enabled')  bool omrEnabled, @JsonKey(name: 'ai_enabled')  bool aiEnabled, @JsonKey(name: 'quizzes_enabled')  bool quizzesEnabled, @JsonKey(name: 'fees_enabled')  bool feesEnabled, @JsonKey(name: 'certificates_enabled')  bool certificatesEnabled, @JsonKey(name: 'admissions_enabled')  bool admissionsEnabled, @JsonKey(name: 'hostel_enabled')  bool hostelEnabled, @JsonKey(name: 'transport_enabled')  bool transportEnabled, @JsonKey(name: 'library_enabled')  bool libraryEnabled, @JsonKey(name: 'placements_enabled')  bool placementsEnabled, @JsonKey(name: 'allow_policy_overrides')  bool allowPolicyOverrides, @JsonKey(name: 'max_students')  int? maxStudents, @JsonKey(name: 'max_faculty')  int? maxFaculty, @JsonKey(name: 'storage_quota_mb')  int storageQuotaMb, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String? maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt, @JsonKey(name: 'omr_auto_validate')  bool omrAutoValidate, @JsonKey(name: 'leave_approval_levels')  int leaveApprovalLevels, @JsonKey(name: 'visibility_controls_json')  Map<String, dynamic>? visibilityControlsJson, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'deleted_at')  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _SchoolModel():
return $default(_that.id,_that.name,_that.code,_that.description,_that.logoPath,_that.address,_that.contactEmail,_that.contactPhone,_that.pinLength,_that.attendanceThresholdPct,_that.attendanceEditWindowHours,_that.status,_that.omrEnabled,_that.aiEnabled,_that.quizzesEnabled,_that.feesEnabled,_that.certificatesEnabled,_that.admissionsEnabled,_that.hostelEnabled,_that.transportEnabled,_that.libraryEnabled,_that.placementsEnabled,_that.allowPolicyOverrides,_that.maxStudents,_that.maxFaculty,_that.storageQuotaMb,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt,_that.omrAutoValidate,_that.leaveApprovalLevels,_that.visibilityControlsJson,_that.createdAt,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String code,  String? description, @JsonKey(name: 'logo_path')  String? logoPath,  String? address, @JsonKey(name: 'contact_email')  String? contactEmail, @JsonKey(name: 'contact_phone')  String? contactPhone, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'attendance_threshold_pct')  double attendanceThresholdPct, @JsonKey(name: 'attendance_edit_window_hours')  int attendanceEditWindowHours,  String status, @JsonKey(name: 'omr_enabled')  bool omrEnabled, @JsonKey(name: 'ai_enabled')  bool aiEnabled, @JsonKey(name: 'quizzes_enabled')  bool quizzesEnabled, @JsonKey(name: 'fees_enabled')  bool feesEnabled, @JsonKey(name: 'certificates_enabled')  bool certificatesEnabled, @JsonKey(name: 'admissions_enabled')  bool admissionsEnabled, @JsonKey(name: 'hostel_enabled')  bool hostelEnabled, @JsonKey(name: 'transport_enabled')  bool transportEnabled, @JsonKey(name: 'library_enabled')  bool libraryEnabled, @JsonKey(name: 'placements_enabled')  bool placementsEnabled, @JsonKey(name: 'allow_policy_overrides')  bool allowPolicyOverrides, @JsonKey(name: 'max_students')  int? maxStudents, @JsonKey(name: 'max_faculty')  int? maxFaculty, @JsonKey(name: 'storage_quota_mb')  int storageQuotaMb, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String? maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt, @JsonKey(name: 'omr_auto_validate')  bool omrAutoValidate, @JsonKey(name: 'leave_approval_levels')  int leaveApprovalLevels, @JsonKey(name: 'visibility_controls_json')  Map<String, dynamic>? visibilityControlsJson, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'deleted_at')  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _SchoolModel() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.description,_that.logoPath,_that.address,_that.contactEmail,_that.contactPhone,_that.pinLength,_that.attendanceThresholdPct,_that.attendanceEditWindowHours,_that.status,_that.omrEnabled,_that.aiEnabled,_that.quizzesEnabled,_that.feesEnabled,_that.certificatesEnabled,_that.admissionsEnabled,_that.hostelEnabled,_that.transportEnabled,_that.libraryEnabled,_that.placementsEnabled,_that.allowPolicyOverrides,_that.maxStudents,_that.maxFaculty,_that.storageQuotaMb,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt,_that.omrAutoValidate,_that.leaveApprovalLevels,_that.visibilityControlsJson,_that.createdAt,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SchoolModel implements SchoolModel {
  const _SchoolModel({required this.id, required this.name, required this.code, this.description, @JsonKey(name: 'logo_path') this.logoPath, this.address, @JsonKey(name: 'contact_email') this.contactEmail, @JsonKey(name: 'contact_phone') this.contactPhone, @JsonKey(name: 'pin_length') this.pinLength = 10, @JsonKey(name: 'attendance_threshold_pct') this.attendanceThresholdPct = 75.0, @JsonKey(name: 'attendance_edit_window_hours') this.attendanceEditWindowHours = 24, this.status = 'active', @JsonKey(name: 'omr_enabled') this.omrEnabled = true, @JsonKey(name: 'ai_enabled') this.aiEnabled = true, @JsonKey(name: 'quizzes_enabled') this.quizzesEnabled = true, @JsonKey(name: 'fees_enabled') this.feesEnabled = true, @JsonKey(name: 'certificates_enabled') this.certificatesEnabled = true, @JsonKey(name: 'admissions_enabled') this.admissionsEnabled = true, @JsonKey(name: 'hostel_enabled') this.hostelEnabled = true, @JsonKey(name: 'transport_enabled') this.transportEnabled = true, @JsonKey(name: 'library_enabled') this.libraryEnabled = true, @JsonKey(name: 'placements_enabled') this.placementsEnabled = true, @JsonKey(name: 'allow_policy_overrides') this.allowPolicyOverrides = false, @JsonKey(name: 'max_students') this.maxStudents, @JsonKey(name: 'max_faculty') this.maxFaculty, @JsonKey(name: 'storage_quota_mb') this.storageQuotaMb = 4096, @JsonKey(name: 'maintenance_enabled') this.maintenanceEnabled = false, @JsonKey(name: 'maintenance_message') this.maintenanceMessage, @JsonKey(name: 'maintenance_ends_at') this.maintenanceEndsAt, @JsonKey(name: 'omr_auto_validate') this.omrAutoValidate = false, @JsonKey(name: 'leave_approval_levels') this.leaveApprovalLevels = 1, @JsonKey(name: 'visibility_controls_json')  Map<String, dynamic>? visibilityControlsJson, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'deleted_at') this.deletedAt}): _visibilityControlsJson = visibilityControlsJson;
  factory _SchoolModel.fromJson(Map<String, dynamic> json) => _$SchoolModelFromJson(json);

@override final  String id;
@override final  String name;
@override final  String code;
@override final  String? description;
@override@JsonKey(name: 'logo_path') final  String? logoPath;
@override final  String? address;
@override@JsonKey(name: 'contact_email') final  String? contactEmail;
@override@JsonKey(name: 'contact_phone') final  String? contactPhone;
@override@JsonKey(name: 'pin_length') final  int pinLength;
@override@JsonKey(name: 'attendance_threshold_pct') final  double attendanceThresholdPct;
@override@JsonKey(name: 'attendance_edit_window_hours') final  int attendanceEditWindowHours;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'omr_enabled') final  bool omrEnabled;
@override@JsonKey(name: 'ai_enabled') final  bool aiEnabled;
@override@JsonKey(name: 'quizzes_enabled') final  bool quizzesEnabled;
@override@JsonKey(name: 'fees_enabled') final  bool feesEnabled;
@override@JsonKey(name: 'certificates_enabled') final  bool certificatesEnabled;
@override@JsonKey(name: 'admissions_enabled') final  bool admissionsEnabled;
@override@JsonKey(name: 'hostel_enabled') final  bool hostelEnabled;
@override@JsonKey(name: 'transport_enabled') final  bool transportEnabled;
@override@JsonKey(name: 'library_enabled') final  bool libraryEnabled;
@override@JsonKey(name: 'placements_enabled') final  bool placementsEnabled;
@override@JsonKey(name: 'allow_policy_overrides') final  bool allowPolicyOverrides;
@override@JsonKey(name: 'max_students') final  int? maxStudents;
@override@JsonKey(name: 'max_faculty') final  int? maxFaculty;
@override@JsonKey(name: 'storage_quota_mb') final  int storageQuotaMb;
@override@JsonKey(name: 'maintenance_enabled') final  bool maintenanceEnabled;
@override@JsonKey(name: 'maintenance_message') final  String? maintenanceMessage;
@override@JsonKey(name: 'maintenance_ends_at') final  DateTime? maintenanceEndsAt;
@override@JsonKey(name: 'omr_auto_validate') final  bool omrAutoValidate;
@override@JsonKey(name: 'leave_approval_levels') final  int leaveApprovalLevels;
 final  Map<String, dynamic>? _visibilityControlsJson;
@override@JsonKey(name: 'visibility_controls_json') Map<String, dynamic>? get visibilityControlsJson {
  final value = _visibilityControlsJson;
  if (value == null) return null;
  if (_visibilityControlsJson is EqualUnmodifiableMapView) return _visibilityControlsJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'deleted_at') final  DateTime? deletedAt;

/// Create a copy of SchoolModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SchoolModelCopyWith<_SchoolModel> get copyWith => __$SchoolModelCopyWithImpl<_SchoolModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SchoolModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SchoolModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.description, description) || other.description == description)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath)&&(identical(other.address, address) || other.address == address)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.pinLength, pinLength) || other.pinLength == pinLength)&&(identical(other.attendanceThresholdPct, attendanceThresholdPct) || other.attendanceThresholdPct == attendanceThresholdPct)&&(identical(other.attendanceEditWindowHours, attendanceEditWindowHours) || other.attendanceEditWindowHours == attendanceEditWindowHours)&&(identical(other.status, status) || other.status == status)&&(identical(other.omrEnabled, omrEnabled) || other.omrEnabled == omrEnabled)&&(identical(other.aiEnabled, aiEnabled) || other.aiEnabled == aiEnabled)&&(identical(other.quizzesEnabled, quizzesEnabled) || other.quizzesEnabled == quizzesEnabled)&&(identical(other.feesEnabled, feesEnabled) || other.feesEnabled == feesEnabled)&&(identical(other.certificatesEnabled, certificatesEnabled) || other.certificatesEnabled == certificatesEnabled)&&(identical(other.admissionsEnabled, admissionsEnabled) || other.admissionsEnabled == admissionsEnabled)&&(identical(other.hostelEnabled, hostelEnabled) || other.hostelEnabled == hostelEnabled)&&(identical(other.transportEnabled, transportEnabled) || other.transportEnabled == transportEnabled)&&(identical(other.libraryEnabled, libraryEnabled) || other.libraryEnabled == libraryEnabled)&&(identical(other.placementsEnabled, placementsEnabled) || other.placementsEnabled == placementsEnabled)&&(identical(other.allowPolicyOverrides, allowPolicyOverrides) || other.allowPolicyOverrides == allowPolicyOverrides)&&(identical(other.maxStudents, maxStudents) || other.maxStudents == maxStudents)&&(identical(other.maxFaculty, maxFaculty) || other.maxFaculty == maxFaculty)&&(identical(other.storageQuotaMb, storageQuotaMb) || other.storageQuotaMb == storageQuotaMb)&&(identical(other.maintenanceEnabled, maintenanceEnabled) || other.maintenanceEnabled == maintenanceEnabled)&&(identical(other.maintenanceMessage, maintenanceMessage) || other.maintenanceMessage == maintenanceMessage)&&(identical(other.maintenanceEndsAt, maintenanceEndsAt) || other.maintenanceEndsAt == maintenanceEndsAt)&&(identical(other.omrAutoValidate, omrAutoValidate) || other.omrAutoValidate == omrAutoValidate)&&(identical(other.leaveApprovalLevels, leaveApprovalLevels) || other.leaveApprovalLevels == leaveApprovalLevels)&&const DeepCollectionEquality().equals(other._visibilityControlsJson, _visibilityControlsJson)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,code,description,logoPath,address,contactEmail,contactPhone,pinLength,attendanceThresholdPct,attendanceEditWindowHours,status,omrEnabled,aiEnabled,quizzesEnabled,feesEnabled,certificatesEnabled,admissionsEnabled,hostelEnabled,transportEnabled,libraryEnabled,placementsEnabled,allowPolicyOverrides,maxStudents,maxFaculty,storageQuotaMb,maintenanceEnabled,maintenanceMessage,maintenanceEndsAt,omrAutoValidate,leaveApprovalLevels,const DeepCollectionEquality().hash(_visibilityControlsJson),createdAt,deletedAt]);

@override
String toString() {
  return 'SchoolModel(id: $id, name: $name, code: $code, description: $description, logoPath: $logoPath, address: $address, contactEmail: $contactEmail, contactPhone: $contactPhone, pinLength: $pinLength, attendanceThresholdPct: $attendanceThresholdPct, attendanceEditWindowHours: $attendanceEditWindowHours, status: $status, omrEnabled: $omrEnabled, aiEnabled: $aiEnabled, quizzesEnabled: $quizzesEnabled, feesEnabled: $feesEnabled, certificatesEnabled: $certificatesEnabled, admissionsEnabled: $admissionsEnabled, hostelEnabled: $hostelEnabled, transportEnabled: $transportEnabled, libraryEnabled: $libraryEnabled, placementsEnabled: $placementsEnabled, allowPolicyOverrides: $allowPolicyOverrides, maxStudents: $maxStudents, maxFaculty: $maxFaculty, storageQuotaMb: $storageQuotaMb, maintenanceEnabled: $maintenanceEnabled, maintenanceMessage: $maintenanceMessage, maintenanceEndsAt: $maintenanceEndsAt, omrAutoValidate: $omrAutoValidate, leaveApprovalLevels: $leaveApprovalLevels, visibilityControlsJson: $visibilityControlsJson, createdAt: $createdAt, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$SchoolModelCopyWith<$Res> implements $SchoolModelCopyWith<$Res> {
  factory _$SchoolModelCopyWith(_SchoolModel value, $Res Function(_SchoolModel) _then) = __$SchoolModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String code, String? description,@JsonKey(name: 'logo_path') String? logoPath, String? address,@JsonKey(name: 'contact_email') String? contactEmail,@JsonKey(name: 'contact_phone') String? contactPhone,@JsonKey(name: 'pin_length') int pinLength,@JsonKey(name: 'attendance_threshold_pct') double attendanceThresholdPct,@JsonKey(name: 'attendance_edit_window_hours') int attendanceEditWindowHours, String status,@JsonKey(name: 'omr_enabled') bool omrEnabled,@JsonKey(name: 'ai_enabled') bool aiEnabled,@JsonKey(name: 'quizzes_enabled') bool quizzesEnabled,@JsonKey(name: 'fees_enabled') bool feesEnabled,@JsonKey(name: 'certificates_enabled') bool certificatesEnabled,@JsonKey(name: 'admissions_enabled') bool admissionsEnabled,@JsonKey(name: 'hostel_enabled') bool hostelEnabled,@JsonKey(name: 'transport_enabled') bool transportEnabled,@JsonKey(name: 'library_enabled') bool libraryEnabled,@JsonKey(name: 'placements_enabled') bool placementsEnabled,@JsonKey(name: 'allow_policy_overrides') bool allowPolicyOverrides,@JsonKey(name: 'max_students') int? maxStudents,@JsonKey(name: 'max_faculty') int? maxFaculty,@JsonKey(name: 'storage_quota_mb') int storageQuotaMb,@JsonKey(name: 'maintenance_enabled') bool maintenanceEnabled,@JsonKey(name: 'maintenance_message') String? maintenanceMessage,@JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt,@JsonKey(name: 'omr_auto_validate') bool omrAutoValidate,@JsonKey(name: 'leave_approval_levels') int leaveApprovalLevels,@JsonKey(name: 'visibility_controls_json') Map<String, dynamic>? visibilityControlsJson,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'deleted_at') DateTime? deletedAt
});




}
/// @nodoc
class __$SchoolModelCopyWithImpl<$Res>
    implements _$SchoolModelCopyWith<$Res> {
  __$SchoolModelCopyWithImpl(this._self, this._then);

  final _SchoolModel _self;
  final $Res Function(_SchoolModel) _then;

/// Create a copy of SchoolModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? code = null,Object? description = freezed,Object? logoPath = freezed,Object? address = freezed,Object? contactEmail = freezed,Object? contactPhone = freezed,Object? pinLength = null,Object? attendanceThresholdPct = null,Object? attendanceEditWindowHours = null,Object? status = null,Object? omrEnabled = null,Object? aiEnabled = null,Object? quizzesEnabled = null,Object? feesEnabled = null,Object? certificatesEnabled = null,Object? admissionsEnabled = null,Object? hostelEnabled = null,Object? transportEnabled = null,Object? libraryEnabled = null,Object? placementsEnabled = null,Object? allowPolicyOverrides = null,Object? maxStudents = freezed,Object? maxFaculty = freezed,Object? storageQuotaMb = null,Object? maintenanceEnabled = null,Object? maintenanceMessage = freezed,Object? maintenanceEndsAt = freezed,Object? omrAutoValidate = null,Object? leaveApprovalLevels = null,Object? visibilityControlsJson = freezed,Object? createdAt = freezed,Object? deletedAt = freezed,}) {
  return _then(_SchoolModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,pinLength: null == pinLength ? _self.pinLength : pinLength // ignore: cast_nullable_to_non_nullable
as int,attendanceThresholdPct: null == attendanceThresholdPct ? _self.attendanceThresholdPct : attendanceThresholdPct // ignore: cast_nullable_to_non_nullable
as double,attendanceEditWindowHours: null == attendanceEditWindowHours ? _self.attendanceEditWindowHours : attendanceEditWindowHours // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,omrEnabled: null == omrEnabled ? _self.omrEnabled : omrEnabled // ignore: cast_nullable_to_non_nullable
as bool,aiEnabled: null == aiEnabled ? _self.aiEnabled : aiEnabled // ignore: cast_nullable_to_non_nullable
as bool,quizzesEnabled: null == quizzesEnabled ? _self.quizzesEnabled : quizzesEnabled // ignore: cast_nullable_to_non_nullable
as bool,feesEnabled: null == feesEnabled ? _self.feesEnabled : feesEnabled // ignore: cast_nullable_to_non_nullable
as bool,certificatesEnabled: null == certificatesEnabled ? _self.certificatesEnabled : certificatesEnabled // ignore: cast_nullable_to_non_nullable
as bool,admissionsEnabled: null == admissionsEnabled ? _self.admissionsEnabled : admissionsEnabled // ignore: cast_nullable_to_non_nullable
as bool,hostelEnabled: null == hostelEnabled ? _self.hostelEnabled : hostelEnabled // ignore: cast_nullable_to_non_nullable
as bool,transportEnabled: null == transportEnabled ? _self.transportEnabled : transportEnabled // ignore: cast_nullable_to_non_nullable
as bool,libraryEnabled: null == libraryEnabled ? _self.libraryEnabled : libraryEnabled // ignore: cast_nullable_to_non_nullable
as bool,placementsEnabled: null == placementsEnabled ? _self.placementsEnabled : placementsEnabled // ignore: cast_nullable_to_non_nullable
as bool,allowPolicyOverrides: null == allowPolicyOverrides ? _self.allowPolicyOverrides : allowPolicyOverrides // ignore: cast_nullable_to_non_nullable
as bool,maxStudents: freezed == maxStudents ? _self.maxStudents : maxStudents // ignore: cast_nullable_to_non_nullable
as int?,maxFaculty: freezed == maxFaculty ? _self.maxFaculty : maxFaculty // ignore: cast_nullable_to_non_nullable
as int?,storageQuotaMb: null == storageQuotaMb ? _self.storageQuotaMb : storageQuotaMb // ignore: cast_nullable_to_non_nullable
as int,maintenanceEnabled: null == maintenanceEnabled ? _self.maintenanceEnabled : maintenanceEnabled // ignore: cast_nullable_to_non_nullable
as bool,maintenanceMessage: freezed == maintenanceMessage ? _self.maintenanceMessage : maintenanceMessage // ignore: cast_nullable_to_non_nullable
as String?,maintenanceEndsAt: freezed == maintenanceEndsAt ? _self.maintenanceEndsAt : maintenanceEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,omrAutoValidate: null == omrAutoValidate ? _self.omrAutoValidate : omrAutoValidate // ignore: cast_nullable_to_non_nullable
as bool,leaveApprovalLevels: null == leaveApprovalLevels ? _self.leaveApprovalLevels : leaveApprovalLevels // ignore: cast_nullable_to_non_nullable
as int,visibilityControlsJson: freezed == visibilityControlsJson ? _self._visibilityControlsJson : visibilityControlsJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$AuditLogModel {

 String get id;@JsonKey(name: 'actor_id') String? get actorId;@JsonKey(name: 'actor_role') String? get actorRole;@JsonKey(name: 'school_id') String? get schoolId; String get action; String get entity;@JsonKey(name: 'entity_id') String? get entityId;@JsonKey(name: 'before_json') Map<String, dynamic>? get beforeJson;@JsonKey(name: 'after_json') Map<String, dynamic>? get afterJson;@JsonKey(name: 'ip_address') String? get ipAddress;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of AuditLogModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditLogModelCopyWith<AuditLogModel> get copyWith => _$AuditLogModelCopyWithImpl<AuditLogModel>(this as AuditLogModel, _$identity);

  /// Serializes this AuditLogModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditLogModel&&(identical(other.id, id) || other.id == id)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.actorRole, actorRole) || other.actorRole == actorRole)&&(identical(other.schoolId, schoolId) || other.schoolId == schoolId)&&(identical(other.action, action) || other.action == action)&&(identical(other.entity, entity) || other.entity == entity)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&const DeepCollectionEquality().equals(other.beforeJson, beforeJson)&&const DeepCollectionEquality().equals(other.afterJson, afterJson)&&(identical(other.ipAddress, ipAddress) || other.ipAddress == ipAddress)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,actorId,actorRole,schoolId,action,entity,entityId,const DeepCollectionEquality().hash(beforeJson),const DeepCollectionEquality().hash(afterJson),ipAddress,createdAt);

@override
String toString() {
  return 'AuditLogModel(id: $id, actorId: $actorId, actorRole: $actorRole, schoolId: $schoolId, action: $action, entity: $entity, entityId: $entityId, beforeJson: $beforeJson, afterJson: $afterJson, ipAddress: $ipAddress, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $AuditLogModelCopyWith<$Res>  {
  factory $AuditLogModelCopyWith(AuditLogModel value, $Res Function(AuditLogModel) _then) = _$AuditLogModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'actor_id') String? actorId,@JsonKey(name: 'actor_role') String? actorRole,@JsonKey(name: 'school_id') String? schoolId, String action, String entity,@JsonKey(name: 'entity_id') String? entityId,@JsonKey(name: 'before_json') Map<String, dynamic>? beforeJson,@JsonKey(name: 'after_json') Map<String, dynamic>? afterJson,@JsonKey(name: 'ip_address') String? ipAddress,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$AuditLogModelCopyWithImpl<$Res>
    implements $AuditLogModelCopyWith<$Res> {
  _$AuditLogModelCopyWithImpl(this._self, this._then);

  final AuditLogModel _self;
  final $Res Function(AuditLogModel) _then;

/// Create a copy of AuditLogModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? actorId = freezed,Object? actorRole = freezed,Object? schoolId = freezed,Object? action = null,Object? entity = null,Object? entityId = freezed,Object? beforeJson = freezed,Object? afterJson = freezed,Object? ipAddress = freezed,Object? createdAt = null,}) {
  return _then(AuditLogModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,actorRole: freezed == actorRole ? _self.actorRole : actorRole // ignore: cast_nullable_to_non_nullable
as String?,schoolId: freezed == schoolId ? _self.schoolId : schoolId // ignore: cast_nullable_to_non_nullable
as String?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,entity: null == entity ? _self.entity : entity // ignore: cast_nullable_to_non_nullable
as String,entityId: freezed == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String?,beforeJson: freezed == beforeJson ? _self.beforeJson : beforeJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,afterJson: freezed == afterJson ? _self.afterJson : afterJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,ipAddress: freezed == ipAddress ? _self.ipAddress : ipAddress // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditLogModel].
extension AuditLogModelPatterns on AuditLogModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditLogModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditLogModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditLogModel value)  $default,){
final _that = this;
switch (_that) {
case _AuditLogModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditLogModel value)?  $default,){
final _that = this;
switch (_that) {
case _AuditLogModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'actor_id')  String? actorId, @JsonKey(name: 'actor_role')  String? actorRole, @JsonKey(name: 'school_id')  String? schoolId,  String action,  String entity, @JsonKey(name: 'entity_id')  String? entityId, @JsonKey(name: 'before_json')  Map<String, dynamic>? beforeJson, @JsonKey(name: 'after_json')  Map<String, dynamic>? afterJson, @JsonKey(name: 'ip_address')  String? ipAddress, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditLogModel() when $default != null:
return $default(_that.id,_that.actorId,_that.actorRole,_that.schoolId,_that.action,_that.entity,_that.entityId,_that.beforeJson,_that.afterJson,_that.ipAddress,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'actor_id')  String? actorId, @JsonKey(name: 'actor_role')  String? actorRole, @JsonKey(name: 'school_id')  String? schoolId,  String action,  String entity, @JsonKey(name: 'entity_id')  String? entityId, @JsonKey(name: 'before_json')  Map<String, dynamic>? beforeJson, @JsonKey(name: 'after_json')  Map<String, dynamic>? afterJson, @JsonKey(name: 'ip_address')  String? ipAddress, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _AuditLogModel():
return $default(_that.id,_that.actorId,_that.actorRole,_that.schoolId,_that.action,_that.entity,_that.entityId,_that.beforeJson,_that.afterJson,_that.ipAddress,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'actor_id')  String? actorId, @JsonKey(name: 'actor_role')  String? actorRole, @JsonKey(name: 'school_id')  String? schoolId,  String action,  String entity, @JsonKey(name: 'entity_id')  String? entityId, @JsonKey(name: 'before_json')  Map<String, dynamic>? beforeJson, @JsonKey(name: 'after_json')  Map<String, dynamic>? afterJson, @JsonKey(name: 'ip_address')  String? ipAddress, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AuditLogModel() when $default != null:
return $default(_that.id,_that.actorId,_that.actorRole,_that.schoolId,_that.action,_that.entity,_that.entityId,_that.beforeJson,_that.afterJson,_that.ipAddress,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuditLogModel implements AuditLogModel {
  const _AuditLogModel({required this.id, @JsonKey(name: 'actor_id') this.actorId, @JsonKey(name: 'actor_role') this.actorRole, @JsonKey(name: 'school_id') this.schoolId, required this.action, required this.entity, @JsonKey(name: 'entity_id') this.entityId, @JsonKey(name: 'before_json')  Map<String, dynamic>? beforeJson, @JsonKey(name: 'after_json')  Map<String, dynamic>? afterJson, @JsonKey(name: 'ip_address') this.ipAddress, @JsonKey(name: 'created_at') required this.createdAt}): _beforeJson = beforeJson,_afterJson = afterJson;
  factory _AuditLogModel.fromJson(Map<String, dynamic> json) => _$AuditLogModelFromJson(json);

@override final  String id;
@override@JsonKey(name: 'actor_id') final  String? actorId;
@override@JsonKey(name: 'actor_role') final  String? actorRole;
@override@JsonKey(name: 'school_id') final  String? schoolId;
@override final  String action;
@override final  String entity;
@override@JsonKey(name: 'entity_id') final  String? entityId;
 final  Map<String, dynamic>? _beforeJson;
@override@JsonKey(name: 'before_json') Map<String, dynamic>? get beforeJson {
  final value = _beforeJson;
  if (value == null) return null;
  if (_beforeJson is EqualUnmodifiableMapView) return _beforeJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _afterJson;
@override@JsonKey(name: 'after_json') Map<String, dynamic>? get afterJson {
  final value = _afterJson;
  if (value == null) return null;
  if (_afterJson is EqualUnmodifiableMapView) return _afterJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey(name: 'ip_address') final  String? ipAddress;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of AuditLogModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditLogModelCopyWith<_AuditLogModel> get copyWith => __$AuditLogModelCopyWithImpl<_AuditLogModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuditLogModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditLogModel&&(identical(other.id, id) || other.id == id)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.actorRole, actorRole) || other.actorRole == actorRole)&&(identical(other.schoolId, schoolId) || other.schoolId == schoolId)&&(identical(other.action, action) || other.action == action)&&(identical(other.entity, entity) || other.entity == entity)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&const DeepCollectionEquality().equals(other._beforeJson, _beforeJson)&&const DeepCollectionEquality().equals(other._afterJson, _afterJson)&&(identical(other.ipAddress, ipAddress) || other.ipAddress == ipAddress)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,actorId,actorRole,schoolId,action,entity,entityId,const DeepCollectionEquality().hash(_beforeJson),const DeepCollectionEquality().hash(_afterJson),ipAddress,createdAt);

@override
String toString() {
  return 'AuditLogModel(id: $id, actorId: $actorId, actorRole: $actorRole, schoolId: $schoolId, action: $action, entity: $entity, entityId: $entityId, beforeJson: $beforeJson, afterJson: $afterJson, ipAddress: $ipAddress, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AuditLogModelCopyWith<$Res> implements $AuditLogModelCopyWith<$Res> {
  factory _$AuditLogModelCopyWith(_AuditLogModel value, $Res Function(_AuditLogModel) _then) = __$AuditLogModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'actor_id') String? actorId,@JsonKey(name: 'actor_role') String? actorRole,@JsonKey(name: 'school_id') String? schoolId, String action, String entity,@JsonKey(name: 'entity_id') String? entityId,@JsonKey(name: 'before_json') Map<String, dynamic>? beforeJson,@JsonKey(name: 'after_json') Map<String, dynamic>? afterJson,@JsonKey(name: 'ip_address') String? ipAddress,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$AuditLogModelCopyWithImpl<$Res>
    implements _$AuditLogModelCopyWith<$Res> {
  __$AuditLogModelCopyWithImpl(this._self, this._then);

  final _AuditLogModel _self;
  final $Res Function(_AuditLogModel) _then;

/// Create a copy of AuditLogModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? actorId = freezed,Object? actorRole = freezed,Object? schoolId = freezed,Object? action = null,Object? entity = null,Object? entityId = freezed,Object? beforeJson = freezed,Object? afterJson = freezed,Object? ipAddress = freezed,Object? createdAt = null,}) {
  return _then(_AuditLogModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,actorRole: freezed == actorRole ? _self.actorRole : actorRole // ignore: cast_nullable_to_non_nullable
as String?,schoolId: freezed == schoolId ? _self.schoolId : schoolId // ignore: cast_nullable_to_non_nullable
as String?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,entity: null == entity ? _self.entity : entity // ignore: cast_nullable_to_non_nullable
as String,entityId: freezed == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String?,beforeJson: freezed == beforeJson ? _self._beforeJson : beforeJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,afterJson: freezed == afterJson ? _self._afterJson : afterJson // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,ipAddress: freezed == ipAddress ? _self.ipAddress : ipAddress // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$PlatformMetrics {

 int get totalSchools; int get activeSchools; int get suspendedSchools; int get totalUsers; int get superAdmins; int get schoolAdmins; int get facultyCount; int get studentCount;
/// Create a copy of PlatformMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlatformMetricsCopyWith<PlatformMetrics> get copyWith => _$PlatformMetricsCopyWithImpl<PlatformMetrics>(this as PlatformMetrics, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlatformMetrics&&(identical(other.totalSchools, totalSchools) || other.totalSchools == totalSchools)&&(identical(other.activeSchools, activeSchools) || other.activeSchools == activeSchools)&&(identical(other.suspendedSchools, suspendedSchools) || other.suspendedSchools == suspendedSchools)&&(identical(other.totalUsers, totalUsers) || other.totalUsers == totalUsers)&&(identical(other.superAdmins, superAdmins) || other.superAdmins == superAdmins)&&(identical(other.schoolAdmins, schoolAdmins) || other.schoolAdmins == schoolAdmins)&&(identical(other.facultyCount, facultyCount) || other.facultyCount == facultyCount)&&(identical(other.studentCount, studentCount) || other.studentCount == studentCount));
}


@override
int get hashCode => Object.hash(runtimeType,totalSchools,activeSchools,suspendedSchools,totalUsers,superAdmins,schoolAdmins,facultyCount,studentCount);

@override
String toString() {
  return 'PlatformMetrics(totalSchools: $totalSchools, activeSchools: $activeSchools, suspendedSchools: $suspendedSchools, totalUsers: $totalUsers, superAdmins: $superAdmins, schoolAdmins: $schoolAdmins, facultyCount: $facultyCount, studentCount: $studentCount)';
}


}

/// @nodoc
abstract mixin class $PlatformMetricsCopyWith<$Res>  {
  factory $PlatformMetricsCopyWith(PlatformMetrics value, $Res Function(PlatformMetrics) _then) = _$PlatformMetricsCopyWithImpl;
@useResult
$Res call({
 int totalSchools, int activeSchools, int suspendedSchools, int totalUsers, int superAdmins, int schoolAdmins, int facultyCount, int studentCount
});




}
/// @nodoc
class _$PlatformMetricsCopyWithImpl<$Res>
    implements $PlatformMetricsCopyWith<$Res> {
  _$PlatformMetricsCopyWithImpl(this._self, this._then);

  final PlatformMetrics _self;
  final $Res Function(PlatformMetrics) _then;

/// Create a copy of PlatformMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalSchools = null,Object? activeSchools = null,Object? suspendedSchools = null,Object? totalUsers = null,Object? superAdmins = null,Object? schoolAdmins = null,Object? facultyCount = null,Object? studentCount = null,}) {
  return _then(PlatformMetrics(
totalSchools: null == totalSchools ? _self.totalSchools : totalSchools // ignore: cast_nullable_to_non_nullable
as int,activeSchools: null == activeSchools ? _self.activeSchools : activeSchools // ignore: cast_nullable_to_non_nullable
as int,suspendedSchools: null == suspendedSchools ? _self.suspendedSchools : suspendedSchools // ignore: cast_nullable_to_non_nullable
as int,totalUsers: null == totalUsers ? _self.totalUsers : totalUsers // ignore: cast_nullable_to_non_nullable
as int,superAdmins: null == superAdmins ? _self.superAdmins : superAdmins // ignore: cast_nullable_to_non_nullable
as int,schoolAdmins: null == schoolAdmins ? _self.schoolAdmins : schoolAdmins // ignore: cast_nullable_to_non_nullable
as int,facultyCount: null == facultyCount ? _self.facultyCount : facultyCount // ignore: cast_nullable_to_non_nullable
as int,studentCount: null == studentCount ? _self.studentCount : studentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PlatformMetrics].
extension PlatformMetricsPatterns on PlatformMetrics {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlatformMetrics value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlatformMetrics() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlatformMetrics value)  $default,){
final _that = this;
switch (_that) {
case _PlatformMetrics():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlatformMetrics value)?  $default,){
final _that = this;
switch (_that) {
case _PlatformMetrics() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalSchools,  int activeSchools,  int suspendedSchools,  int totalUsers,  int superAdmins,  int schoolAdmins,  int facultyCount,  int studentCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlatformMetrics() when $default != null:
return $default(_that.totalSchools,_that.activeSchools,_that.suspendedSchools,_that.totalUsers,_that.superAdmins,_that.schoolAdmins,_that.facultyCount,_that.studentCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalSchools,  int activeSchools,  int suspendedSchools,  int totalUsers,  int superAdmins,  int schoolAdmins,  int facultyCount,  int studentCount)  $default,) {final _that = this;
switch (_that) {
case _PlatformMetrics():
return $default(_that.totalSchools,_that.activeSchools,_that.suspendedSchools,_that.totalUsers,_that.superAdmins,_that.schoolAdmins,_that.facultyCount,_that.studentCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalSchools,  int activeSchools,  int suspendedSchools,  int totalUsers,  int superAdmins,  int schoolAdmins,  int facultyCount,  int studentCount)?  $default,) {final _that = this;
switch (_that) {
case _PlatformMetrics() when $default != null:
return $default(_that.totalSchools,_that.activeSchools,_that.suspendedSchools,_that.totalUsers,_that.superAdmins,_that.schoolAdmins,_that.facultyCount,_that.studentCount);case _:
  return null;

}
}

}

/// @nodoc


class _PlatformMetrics implements PlatformMetrics {
  const _PlatformMetrics({required this.totalSchools, required this.activeSchools, required this.suspendedSchools, required this.totalUsers, required this.superAdmins, required this.schoolAdmins, required this.facultyCount, required this.studentCount});
  

@override final  int totalSchools;
@override final  int activeSchools;
@override final  int suspendedSchools;
@override final  int totalUsers;
@override final  int superAdmins;
@override final  int schoolAdmins;
@override final  int facultyCount;
@override final  int studentCount;

/// Create a copy of PlatformMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlatformMetricsCopyWith<_PlatformMetrics> get copyWith => __$PlatformMetricsCopyWithImpl<_PlatformMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlatformMetrics&&(identical(other.totalSchools, totalSchools) || other.totalSchools == totalSchools)&&(identical(other.activeSchools, activeSchools) || other.activeSchools == activeSchools)&&(identical(other.suspendedSchools, suspendedSchools) || other.suspendedSchools == suspendedSchools)&&(identical(other.totalUsers, totalUsers) || other.totalUsers == totalUsers)&&(identical(other.superAdmins, superAdmins) || other.superAdmins == superAdmins)&&(identical(other.schoolAdmins, schoolAdmins) || other.schoolAdmins == schoolAdmins)&&(identical(other.facultyCount, facultyCount) || other.facultyCount == facultyCount)&&(identical(other.studentCount, studentCount) || other.studentCount == studentCount));
}


@override
int get hashCode => Object.hash(runtimeType,totalSchools,activeSchools,suspendedSchools,totalUsers,superAdmins,schoolAdmins,facultyCount,studentCount);

@override
String toString() {
  return 'PlatformMetrics(totalSchools: $totalSchools, activeSchools: $activeSchools, suspendedSchools: $suspendedSchools, totalUsers: $totalUsers, superAdmins: $superAdmins, schoolAdmins: $schoolAdmins, facultyCount: $facultyCount, studentCount: $studentCount)';
}


}

/// @nodoc
abstract mixin class _$PlatformMetricsCopyWith<$Res> implements $PlatformMetricsCopyWith<$Res> {
  factory _$PlatformMetricsCopyWith(_PlatformMetrics value, $Res Function(_PlatformMetrics) _then) = __$PlatformMetricsCopyWithImpl;
@override @useResult
$Res call({
 int totalSchools, int activeSchools, int suspendedSchools, int totalUsers, int superAdmins, int schoolAdmins, int facultyCount, int studentCount
});




}
/// @nodoc
class __$PlatformMetricsCopyWithImpl<$Res>
    implements _$PlatformMetricsCopyWith<$Res> {
  __$PlatformMetricsCopyWithImpl(this._self, this._then);

  final _PlatformMetrics _self;
  final $Res Function(_PlatformMetrics) _then;

/// Create a copy of PlatformMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalSchools = null,Object? activeSchools = null,Object? suspendedSchools = null,Object? totalUsers = null,Object? superAdmins = null,Object? schoolAdmins = null,Object? facultyCount = null,Object? studentCount = null,}) {
  return _then(_PlatformMetrics(
totalSchools: null == totalSchools ? _self.totalSchools : totalSchools // ignore: cast_nullable_to_non_nullable
as int,activeSchools: null == activeSchools ? _self.activeSchools : activeSchools // ignore: cast_nullable_to_non_nullable
as int,suspendedSchools: null == suspendedSchools ? _self.suspendedSchools : suspendedSchools // ignore: cast_nullable_to_non_nullable
as int,totalUsers: null == totalUsers ? _self.totalUsers : totalUsers // ignore: cast_nullable_to_non_nullable
as int,superAdmins: null == superAdmins ? _self.superAdmins : superAdmins // ignore: cast_nullable_to_non_nullable
as int,schoolAdmins: null == schoolAdmins ? _self.schoolAdmins : schoolAdmins // ignore: cast_nullable_to_non_nullable
as int,facultyCount: null == facultyCount ? _self.facultyCount : facultyCount // ignore: cast_nullable_to_non_nullable
as int,studentCount: null == studentCount ? _self.studentCount : studentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ImpersonationState {

 String get schoolId; String get schoolName; String get schoolCode; SchoolModel? get school; List<Map<String, dynamic>> get admins;
/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImpersonationStateCopyWith<ImpersonationState> get copyWith => _$ImpersonationStateCopyWithImpl<ImpersonationState>(this as ImpersonationState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImpersonationState&&(identical(other.schoolId, schoolId) || other.schoolId == schoolId)&&(identical(other.schoolName, schoolName) || other.schoolName == schoolName)&&(identical(other.schoolCode, schoolCode) || other.schoolCode == schoolCode)&&(identical(other.school, school) || other.school == school)&&const DeepCollectionEquality().equals(other.admins, admins));
}


@override
int get hashCode => Object.hash(runtimeType,schoolId,schoolName,schoolCode,school,const DeepCollectionEquality().hash(admins));

@override
String toString() {
  return 'ImpersonationState(schoolId: $schoolId, schoolName: $schoolName, schoolCode: $schoolCode, school: $school, admins: $admins)';
}


}

/// @nodoc
abstract mixin class $ImpersonationStateCopyWith<$Res>  {
  factory $ImpersonationStateCopyWith(ImpersonationState value, $Res Function(ImpersonationState) _then) = _$ImpersonationStateCopyWithImpl;
@useResult
$Res call({
 String schoolId, String schoolName, String schoolCode, SchoolModel? school, List<Map<String, dynamic>> admins
});


$SchoolModelCopyWith<$Res>? get school;

}
/// @nodoc
class _$ImpersonationStateCopyWithImpl<$Res>
    implements $ImpersonationStateCopyWith<$Res> {
  _$ImpersonationStateCopyWithImpl(this._self, this._then);

  final ImpersonationState _self;
  final $Res Function(ImpersonationState) _then;

/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schoolId = null,Object? schoolName = null,Object? schoolCode = null,Object? school = freezed,Object? admins = null,}) {
  return _then(ImpersonationState(
schoolId: null == schoolId ? _self.schoolId : schoolId // ignore: cast_nullable_to_non_nullable
as String,schoolName: null == schoolName ? _self.schoolName : schoolName // ignore: cast_nullable_to_non_nullable
as String,schoolCode: null == schoolCode ? _self.schoolCode : schoolCode // ignore: cast_nullable_to_non_nullable
as String,school: freezed == school ? _self.school : school // ignore: cast_nullable_to_non_nullable
as SchoolModel?,admins: null == admins ? _self.admins : admins // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}
/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SchoolModelCopyWith<$Res>? get school {
    if (_self.school == null) {
    return null;
  }

  return $SchoolModelCopyWith<$Res>(_self.school!, (value) {
    return _then(_self.copyWith(school: value));
  });
}
}


/// Adds pattern-matching-related methods to [ImpersonationState].
extension ImpersonationStatePatterns on ImpersonationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImpersonationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImpersonationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImpersonationState value)  $default,){
final _that = this;
switch (_that) {
case _ImpersonationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImpersonationState value)?  $default,){
final _that = this;
switch (_that) {
case _ImpersonationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String schoolId,  String schoolName,  String schoolCode,  SchoolModel? school,  List<Map<String, dynamic>> admins)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImpersonationState() when $default != null:
return $default(_that.schoolId,_that.schoolName,_that.schoolCode,_that.school,_that.admins);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String schoolId,  String schoolName,  String schoolCode,  SchoolModel? school,  List<Map<String, dynamic>> admins)  $default,) {final _that = this;
switch (_that) {
case _ImpersonationState():
return $default(_that.schoolId,_that.schoolName,_that.schoolCode,_that.school,_that.admins);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String schoolId,  String schoolName,  String schoolCode,  SchoolModel? school,  List<Map<String, dynamic>> admins)?  $default,) {final _that = this;
switch (_that) {
case _ImpersonationState() when $default != null:
return $default(_that.schoolId,_that.schoolName,_that.schoolCode,_that.school,_that.admins);case _:
  return null;

}
}

}

/// @nodoc


class _ImpersonationState implements ImpersonationState {
  const _ImpersonationState({required this.schoolId, required this.schoolName, required this.schoolCode, required this.school, required  List<Map<String, dynamic>> admins}): _admins = admins;
  

@override final  String schoolId;
@override final  String schoolName;
@override final  String schoolCode;
@override final  SchoolModel? school;
 final  List<Map<String, dynamic>> _admins;
@override List<Map<String, dynamic>> get admins {
  if (_admins is EqualUnmodifiableListView) return _admins;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_admins);
}


/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImpersonationStateCopyWith<_ImpersonationState> get copyWith => __$ImpersonationStateCopyWithImpl<_ImpersonationState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImpersonationState&&(identical(other.schoolId, schoolId) || other.schoolId == schoolId)&&(identical(other.schoolName, schoolName) || other.schoolName == schoolName)&&(identical(other.schoolCode, schoolCode) || other.schoolCode == schoolCode)&&(identical(other.school, school) || other.school == school)&&const DeepCollectionEquality().equals(other._admins, _admins));
}


@override
int get hashCode => Object.hash(runtimeType,schoolId,schoolName,schoolCode,school,const DeepCollectionEquality().hash(_admins));

@override
String toString() {
  return 'ImpersonationState(schoolId: $schoolId, schoolName: $schoolName, schoolCode: $schoolCode, school: $school, admins: $admins)';
}


}

/// @nodoc
abstract mixin class _$ImpersonationStateCopyWith<$Res> implements $ImpersonationStateCopyWith<$Res> {
  factory _$ImpersonationStateCopyWith(_ImpersonationState value, $Res Function(_ImpersonationState) _then) = __$ImpersonationStateCopyWithImpl;
@override @useResult
$Res call({
 String schoolId, String schoolName, String schoolCode, SchoolModel? school, List<Map<String, dynamic>> admins
});


@override $SchoolModelCopyWith<$Res>? get school;

}
/// @nodoc
class __$ImpersonationStateCopyWithImpl<$Res>
    implements _$ImpersonationStateCopyWith<$Res> {
  __$ImpersonationStateCopyWithImpl(this._self, this._then);

  final _ImpersonationState _self;
  final $Res Function(_ImpersonationState) _then;

/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schoolId = null,Object? schoolName = null,Object? schoolCode = null,Object? school = freezed,Object? admins = null,}) {
  return _then(_ImpersonationState(
schoolId: null == schoolId ? _self.schoolId : schoolId // ignore: cast_nullable_to_non_nullable
as String,schoolName: null == schoolName ? _self.schoolName : schoolName // ignore: cast_nullable_to_non_nullable
as String,schoolCode: null == schoolCode ? _self.schoolCode : schoolCode // ignore: cast_nullable_to_non_nullable
as String,school: freezed == school ? _self.school : school // ignore: cast_nullable_to_non_nullable
as SchoolModel?,admins: null == admins ? _self._admins : admins // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}

/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SchoolModelCopyWith<$Res>? get school {
    if (_self.school == null) {
    return null;
  }

  return $SchoolModelCopyWith<$Res>(_self.school!, (value) {
    return _then(_self.copyWith(school: value));
  });
}
}

// dart format on
