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
mixin _$PlatformSettingsModel {

 int get id;@JsonKey(name: 'maintenance_enabled') bool get maintenanceEnabled;@JsonKey(name: 'maintenance_message') String get maintenanceMessage;@JsonKey(name: 'maintenance_ends_at') DateTime? get maintenanceEndsAt;@JsonKey(name: 'min_app_version') String get minAppVersion;@JsonKey(name: 'platform_announcement') String? get platformAnnouncement;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of PlatformSettingsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlatformSettingsModelCopyWith<PlatformSettingsModel> get copyWith => _$PlatformSettingsModelCopyWithImpl<PlatformSettingsModel>(this as PlatformSettingsModel, _$identity);

  /// Serializes this PlatformSettingsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlatformSettingsModel&&(identical(other.id, id) || other.id == id)&&(identical(other.maintenanceEnabled, maintenanceEnabled) || other.maintenanceEnabled == maintenanceEnabled)&&(identical(other.maintenanceMessage, maintenanceMessage) || other.maintenanceMessage == maintenanceMessage)&&(identical(other.maintenanceEndsAt, maintenanceEndsAt) || other.maintenanceEndsAt == maintenanceEndsAt)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.platformAnnouncement, platformAnnouncement) || other.platformAnnouncement == platformAnnouncement)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,maintenanceEnabled,maintenanceMessage,maintenanceEndsAt,minAppVersion,platformAnnouncement,updatedAt);

@override
String toString() {
  return 'PlatformSettingsModel(id: $id, maintenanceEnabled: $maintenanceEnabled, maintenanceMessage: $maintenanceMessage, maintenanceEndsAt: $maintenanceEndsAt, minAppVersion: $minAppVersion, platformAnnouncement: $platformAnnouncement, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $PlatformSettingsModelCopyWith<$Res>  {
  factory $PlatformSettingsModelCopyWith(PlatformSettingsModel value, $Res Function(PlatformSettingsModel) _then) = _$PlatformSettingsModelCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'maintenance_enabled') bool maintenanceEnabled,@JsonKey(name: 'maintenance_message') String maintenanceMessage,@JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt,@JsonKey(name: 'min_app_version') String minAppVersion,@JsonKey(name: 'platform_announcement') String? platformAnnouncement,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$PlatformSettingsModelCopyWithImpl<$Res>
    implements $PlatformSettingsModelCopyWith<$Res> {
  _$PlatformSettingsModelCopyWithImpl(this._self, this._then);

  final PlatformSettingsModel _self;
  final $Res Function(PlatformSettingsModel) _then;

/// Create a copy of PlatformSettingsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? maintenanceEnabled = null,Object? maintenanceMessage = null,Object? maintenanceEndsAt = freezed,Object? minAppVersion = null,Object? platformAnnouncement = freezed,Object? updatedAt = freezed,}) {
  return _then(PlatformSettingsModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,maintenanceEnabled: null == maintenanceEnabled ? _self.maintenanceEnabled : maintenanceEnabled // ignore: cast_nullable_to_non_nullable
as bool,maintenanceMessage: null == maintenanceMessage ? _self.maintenanceMessage : maintenanceMessage // ignore: cast_nullable_to_non_nullable
as String,maintenanceEndsAt: freezed == maintenanceEndsAt ? _self.maintenanceEndsAt : maintenanceEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,platformAnnouncement: freezed == platformAnnouncement ? _self.platformAnnouncement : platformAnnouncement // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlatformSettingsModel].
extension PlatformSettingsModelPatterns on PlatformSettingsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlatformSettingsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlatformSettingsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlatformSettingsModel value)  $default,){
final _that = this;
switch (_that) {
case _PlatformSettingsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlatformSettingsModel value)?  $default,){
final _that = this;
switch (_that) {
case _PlatformSettingsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlatformSettingsModel() when $default != null:
return $default(_that.id,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt,_that.minAppVersion,_that.platformAnnouncement,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _PlatformSettingsModel():
return $default(_that.id,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt,_that.minAppVersion,_that.platformAnnouncement,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt, @JsonKey(name: 'min_app_version')  String minAppVersion, @JsonKey(name: 'platform_announcement')  String? platformAnnouncement, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PlatformSettingsModel() when $default != null:
return $default(_that.id,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt,_that.minAppVersion,_that.platformAnnouncement,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlatformSettingsModel implements PlatformSettingsModel {
  const _PlatformSettingsModel({required this.id, @JsonKey(name: 'maintenance_enabled') this.maintenanceEnabled = false, @JsonKey(name: 'maintenance_message') required this.maintenanceMessage, @JsonKey(name: 'maintenance_ends_at') this.maintenanceEndsAt, @JsonKey(name: 'min_app_version') this.minAppVersion = '1.0.0', @JsonKey(name: 'platform_announcement') this.platformAnnouncement, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _PlatformSettingsModel.fromJson(Map<String, dynamic> json) => _$PlatformSettingsModelFromJson(json);

@override final  int id;
@override@JsonKey(name: 'maintenance_enabled') final  bool maintenanceEnabled;
@override@JsonKey(name: 'maintenance_message') final  String maintenanceMessage;
@override@JsonKey(name: 'maintenance_ends_at') final  DateTime? maintenanceEndsAt;
@override@JsonKey(name: 'min_app_version') final  String minAppVersion;
@override@JsonKey(name: 'platform_announcement') final  String? platformAnnouncement;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of PlatformSettingsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlatformSettingsModelCopyWith<_PlatformSettingsModel> get copyWith => __$PlatformSettingsModelCopyWithImpl<_PlatformSettingsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlatformSettingsModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlatformSettingsModel&&(identical(other.id, id) || other.id == id)&&(identical(other.maintenanceEnabled, maintenanceEnabled) || other.maintenanceEnabled == maintenanceEnabled)&&(identical(other.maintenanceMessage, maintenanceMessage) || other.maintenanceMessage == maintenanceMessage)&&(identical(other.maintenanceEndsAt, maintenanceEndsAt) || other.maintenanceEndsAt == maintenanceEndsAt)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.platformAnnouncement, platformAnnouncement) || other.platformAnnouncement == platformAnnouncement)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,maintenanceEnabled,maintenanceMessage,maintenanceEndsAt,minAppVersion,platformAnnouncement,updatedAt);

@override
String toString() {
  return 'PlatformSettingsModel(id: $id, maintenanceEnabled: $maintenanceEnabled, maintenanceMessage: $maintenanceMessage, maintenanceEndsAt: $maintenanceEndsAt, minAppVersion: $minAppVersion, platformAnnouncement: $platformAnnouncement, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PlatformSettingsModelCopyWith<$Res> implements $PlatformSettingsModelCopyWith<$Res> {
  factory _$PlatformSettingsModelCopyWith(_PlatformSettingsModel value, $Res Function(_PlatformSettingsModel) _then) = __$PlatformSettingsModelCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'maintenance_enabled') bool maintenanceEnabled,@JsonKey(name: 'maintenance_message') String maintenanceMessage,@JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt,@JsonKey(name: 'min_app_version') String minAppVersion,@JsonKey(name: 'platform_announcement') String? platformAnnouncement,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$PlatformSettingsModelCopyWithImpl<$Res>
    implements _$PlatformSettingsModelCopyWith<$Res> {
  __$PlatformSettingsModelCopyWithImpl(this._self, this._then);

  final _PlatformSettingsModel _self;
  final $Res Function(_PlatformSettingsModel) _then;

/// Create a copy of PlatformSettingsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? maintenanceEnabled = null,Object? maintenanceMessage = null,Object? maintenanceEndsAt = freezed,Object? minAppVersion = null,Object? platformAnnouncement = freezed,Object? updatedAt = freezed,}) {
  return _then(_PlatformSettingsModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,maintenanceEnabled: null == maintenanceEnabled ? _self.maintenanceEnabled : maintenanceEnabled // ignore: cast_nullable_to_non_nullable
as bool,maintenanceMessage: null == maintenanceMessage ? _self.maintenanceMessage : maintenanceMessage // ignore: cast_nullable_to_non_nullable
as String,maintenanceEndsAt: freezed == maintenanceEndsAt ? _self.maintenanceEndsAt : maintenanceEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,platformAnnouncement: freezed == platformAnnouncement ? _self.platformAnnouncement : platformAnnouncement // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CollegeSettingsModel {

@JsonKey(name: 'college_id') String get collegeId; String get status; String get plan;@JsonKey(name: 'trial_ends_at') DateTime? get trialEndsAt;@JsonKey(name: 'omr_enabled') bool get omrEnabled;@JsonKey(name: 'ai_enabled') bool get aiEnabled;@JsonKey(name: 'quizzes_enabled') bool get quizzesEnabled;@JsonKey(name: 'fees_enabled') bool get feesEnabled;@JsonKey(name: 'certificates_enabled') bool get certificatesEnabled;@JsonKey(name: 'max_students') int get maxStudents;@JsonKey(name: 'max_faculty') int get maxFaculty;@JsonKey(name: 'storage_quota_mb') int get storageQuotaMb;@JsonKey(name: 'maintenance_enabled') bool get maintenanceEnabled;@JsonKey(name: 'maintenance_message') String? get maintenanceMessage;@JsonKey(name: 'maintenance_ends_at') DateTime? get maintenanceEndsAt;
/// Create a copy of CollegeSettingsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CollegeSettingsModelCopyWith<CollegeSettingsModel> get copyWith => _$CollegeSettingsModelCopyWithImpl<CollegeSettingsModel>(this as CollegeSettingsModel, _$identity);

  /// Serializes this CollegeSettingsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CollegeSettingsModel&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.status, status) || other.status == status)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.trialEndsAt, trialEndsAt) || other.trialEndsAt == trialEndsAt)&&(identical(other.omrEnabled, omrEnabled) || other.omrEnabled == omrEnabled)&&(identical(other.aiEnabled, aiEnabled) || other.aiEnabled == aiEnabled)&&(identical(other.quizzesEnabled, quizzesEnabled) || other.quizzesEnabled == quizzesEnabled)&&(identical(other.feesEnabled, feesEnabled) || other.feesEnabled == feesEnabled)&&(identical(other.certificatesEnabled, certificatesEnabled) || other.certificatesEnabled == certificatesEnabled)&&(identical(other.maxStudents, maxStudents) || other.maxStudents == maxStudents)&&(identical(other.maxFaculty, maxFaculty) || other.maxFaculty == maxFaculty)&&(identical(other.storageQuotaMb, storageQuotaMb) || other.storageQuotaMb == storageQuotaMb)&&(identical(other.maintenanceEnabled, maintenanceEnabled) || other.maintenanceEnabled == maintenanceEnabled)&&(identical(other.maintenanceMessage, maintenanceMessage) || other.maintenanceMessage == maintenanceMessage)&&(identical(other.maintenanceEndsAt, maintenanceEndsAt) || other.maintenanceEndsAt == maintenanceEndsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,collegeId,status,plan,trialEndsAt,omrEnabled,aiEnabled,quizzesEnabled,feesEnabled,certificatesEnabled,maxStudents,maxFaculty,storageQuotaMb,maintenanceEnabled,maintenanceMessage,maintenanceEndsAt);

@override
String toString() {
  return 'CollegeSettingsModel(collegeId: $collegeId, status: $status, plan: $plan, trialEndsAt: $trialEndsAt, omrEnabled: $omrEnabled, aiEnabled: $aiEnabled, quizzesEnabled: $quizzesEnabled, feesEnabled: $feesEnabled, certificatesEnabled: $certificatesEnabled, maxStudents: $maxStudents, maxFaculty: $maxFaculty, storageQuotaMb: $storageQuotaMb, maintenanceEnabled: $maintenanceEnabled, maintenanceMessage: $maintenanceMessage, maintenanceEndsAt: $maintenanceEndsAt)';
}


}

/// @nodoc
abstract mixin class $CollegeSettingsModelCopyWith<$Res>  {
  factory $CollegeSettingsModelCopyWith(CollegeSettingsModel value, $Res Function(CollegeSettingsModel) _then) = _$CollegeSettingsModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'college_id') String collegeId, String status, String plan,@JsonKey(name: 'trial_ends_at') DateTime? trialEndsAt,@JsonKey(name: 'omr_enabled') bool omrEnabled,@JsonKey(name: 'ai_enabled') bool aiEnabled,@JsonKey(name: 'quizzes_enabled') bool quizzesEnabled,@JsonKey(name: 'fees_enabled') bool feesEnabled,@JsonKey(name: 'certificates_enabled') bool certificatesEnabled,@JsonKey(name: 'max_students') int maxStudents,@JsonKey(name: 'max_faculty') int maxFaculty,@JsonKey(name: 'storage_quota_mb') int storageQuotaMb,@JsonKey(name: 'maintenance_enabled') bool maintenanceEnabled,@JsonKey(name: 'maintenance_message') String? maintenanceMessage,@JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt
});




}
/// @nodoc
class _$CollegeSettingsModelCopyWithImpl<$Res>
    implements $CollegeSettingsModelCopyWith<$Res> {
  _$CollegeSettingsModelCopyWithImpl(this._self, this._then);

  final CollegeSettingsModel _self;
  final $Res Function(CollegeSettingsModel) _then;

/// Create a copy of CollegeSettingsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? collegeId = null,Object? status = null,Object? plan = null,Object? trialEndsAt = freezed,Object? omrEnabled = null,Object? aiEnabled = null,Object? quizzesEnabled = null,Object? feesEnabled = null,Object? certificatesEnabled = null,Object? maxStudents = null,Object? maxFaculty = null,Object? storageQuotaMb = null,Object? maintenanceEnabled = null,Object? maintenanceMessage = freezed,Object? maintenanceEndsAt = freezed,}) {
  return _then(CollegeSettingsModel(
collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as String,trialEndsAt: freezed == trialEndsAt ? _self.trialEndsAt : trialEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,omrEnabled: null == omrEnabled ? _self.omrEnabled : omrEnabled // ignore: cast_nullable_to_non_nullable
as bool,aiEnabled: null == aiEnabled ? _self.aiEnabled : aiEnabled // ignore: cast_nullable_to_non_nullable
as bool,quizzesEnabled: null == quizzesEnabled ? _self.quizzesEnabled : quizzesEnabled // ignore: cast_nullable_to_non_nullable
as bool,feesEnabled: null == feesEnabled ? _self.feesEnabled : feesEnabled // ignore: cast_nullable_to_non_nullable
as bool,certificatesEnabled: null == certificatesEnabled ? _self.certificatesEnabled : certificatesEnabled // ignore: cast_nullable_to_non_nullable
as bool,maxStudents: null == maxStudents ? _self.maxStudents : maxStudents // ignore: cast_nullable_to_non_nullable
as int,maxFaculty: null == maxFaculty ? _self.maxFaculty : maxFaculty // ignore: cast_nullable_to_non_nullable
as int,storageQuotaMb: null == storageQuotaMb ? _self.storageQuotaMb : storageQuotaMb // ignore: cast_nullable_to_non_nullable
as int,maintenanceEnabled: null == maintenanceEnabled ? _self.maintenanceEnabled : maintenanceEnabled // ignore: cast_nullable_to_non_nullable
as bool,maintenanceMessage: freezed == maintenanceMessage ? _self.maintenanceMessage : maintenanceMessage // ignore: cast_nullable_to_non_nullable
as String?,maintenanceEndsAt: freezed == maintenanceEndsAt ? _self.maintenanceEndsAt : maintenanceEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CollegeSettingsModel].
extension CollegeSettingsModelPatterns on CollegeSettingsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CollegeSettingsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CollegeSettingsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CollegeSettingsModel value)  $default,){
final _that = this;
switch (_that) {
case _CollegeSettingsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CollegeSettingsModel value)?  $default,){
final _that = this;
switch (_that) {
case _CollegeSettingsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'college_id')  String collegeId,  String status,  String plan, @JsonKey(name: 'trial_ends_at')  DateTime? trialEndsAt, @JsonKey(name: 'omr_enabled')  bool omrEnabled, @JsonKey(name: 'ai_enabled')  bool aiEnabled, @JsonKey(name: 'quizzes_enabled')  bool quizzesEnabled, @JsonKey(name: 'fees_enabled')  bool feesEnabled, @JsonKey(name: 'certificates_enabled')  bool certificatesEnabled, @JsonKey(name: 'max_students')  int maxStudents, @JsonKey(name: 'max_faculty')  int maxFaculty, @JsonKey(name: 'storage_quota_mb')  int storageQuotaMb, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String? maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CollegeSettingsModel() when $default != null:
return $default(_that.collegeId,_that.status,_that.plan,_that.trialEndsAt,_that.omrEnabled,_that.aiEnabled,_that.quizzesEnabled,_that.feesEnabled,_that.certificatesEnabled,_that.maxStudents,_that.maxFaculty,_that.storageQuotaMb,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'college_id')  String collegeId,  String status,  String plan, @JsonKey(name: 'trial_ends_at')  DateTime? trialEndsAt, @JsonKey(name: 'omr_enabled')  bool omrEnabled, @JsonKey(name: 'ai_enabled')  bool aiEnabled, @JsonKey(name: 'quizzes_enabled')  bool quizzesEnabled, @JsonKey(name: 'fees_enabled')  bool feesEnabled, @JsonKey(name: 'certificates_enabled')  bool certificatesEnabled, @JsonKey(name: 'max_students')  int maxStudents, @JsonKey(name: 'max_faculty')  int maxFaculty, @JsonKey(name: 'storage_quota_mb')  int storageQuotaMb, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String? maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt)  $default,) {final _that = this;
switch (_that) {
case _CollegeSettingsModel():
return $default(_that.collegeId,_that.status,_that.plan,_that.trialEndsAt,_that.omrEnabled,_that.aiEnabled,_that.quizzesEnabled,_that.feesEnabled,_that.certificatesEnabled,_that.maxStudents,_that.maxFaculty,_that.storageQuotaMb,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'college_id')  String collegeId,  String status,  String plan, @JsonKey(name: 'trial_ends_at')  DateTime? trialEndsAt, @JsonKey(name: 'omr_enabled')  bool omrEnabled, @JsonKey(name: 'ai_enabled')  bool aiEnabled, @JsonKey(name: 'quizzes_enabled')  bool quizzesEnabled, @JsonKey(name: 'fees_enabled')  bool feesEnabled, @JsonKey(name: 'certificates_enabled')  bool certificatesEnabled, @JsonKey(name: 'max_students')  int maxStudents, @JsonKey(name: 'max_faculty')  int maxFaculty, @JsonKey(name: 'storage_quota_mb')  int storageQuotaMb, @JsonKey(name: 'maintenance_enabled')  bool maintenanceEnabled, @JsonKey(name: 'maintenance_message')  String? maintenanceMessage, @JsonKey(name: 'maintenance_ends_at')  DateTime? maintenanceEndsAt)?  $default,) {final _that = this;
switch (_that) {
case _CollegeSettingsModel() when $default != null:
return $default(_that.collegeId,_that.status,_that.plan,_that.trialEndsAt,_that.omrEnabled,_that.aiEnabled,_that.quizzesEnabled,_that.feesEnabled,_that.certificatesEnabled,_that.maxStudents,_that.maxFaculty,_that.storageQuotaMb,_that.maintenanceEnabled,_that.maintenanceMessage,_that.maintenanceEndsAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CollegeSettingsModel implements CollegeSettingsModel {
  const _CollegeSettingsModel({@JsonKey(name: 'college_id') required this.collegeId, this.status = 'active', this.plan = 'trial', @JsonKey(name: 'trial_ends_at') this.trialEndsAt, @JsonKey(name: 'omr_enabled') this.omrEnabled = false, @JsonKey(name: 'ai_enabled') this.aiEnabled = false, @JsonKey(name: 'quizzes_enabled') this.quizzesEnabled = true, @JsonKey(name: 'fees_enabled') this.feesEnabled = true, @JsonKey(name: 'certificates_enabled') this.certificatesEnabled = true, @JsonKey(name: 'max_students') this.maxStudents = 500, @JsonKey(name: 'max_faculty') this.maxFaculty = 50, @JsonKey(name: 'storage_quota_mb') this.storageQuotaMb = 2048, @JsonKey(name: 'maintenance_enabled') this.maintenanceEnabled = false, @JsonKey(name: 'maintenance_message') this.maintenanceMessage, @JsonKey(name: 'maintenance_ends_at') this.maintenanceEndsAt});
  factory _CollegeSettingsModel.fromJson(Map<String, dynamic> json) => _$CollegeSettingsModelFromJson(json);

@override@JsonKey(name: 'college_id') final  String collegeId;
@override@JsonKey() final  String status;
@override@JsonKey() final  String plan;
@override@JsonKey(name: 'trial_ends_at') final  DateTime? trialEndsAt;
@override@JsonKey(name: 'omr_enabled') final  bool omrEnabled;
@override@JsonKey(name: 'ai_enabled') final  bool aiEnabled;
@override@JsonKey(name: 'quizzes_enabled') final  bool quizzesEnabled;
@override@JsonKey(name: 'fees_enabled') final  bool feesEnabled;
@override@JsonKey(name: 'certificates_enabled') final  bool certificatesEnabled;
@override@JsonKey(name: 'max_students') final  int maxStudents;
@override@JsonKey(name: 'max_faculty') final  int maxFaculty;
@override@JsonKey(name: 'storage_quota_mb') final  int storageQuotaMb;
@override@JsonKey(name: 'maintenance_enabled') final  bool maintenanceEnabled;
@override@JsonKey(name: 'maintenance_message') final  String? maintenanceMessage;
@override@JsonKey(name: 'maintenance_ends_at') final  DateTime? maintenanceEndsAt;

/// Create a copy of CollegeSettingsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CollegeSettingsModelCopyWith<_CollegeSettingsModel> get copyWith => __$CollegeSettingsModelCopyWithImpl<_CollegeSettingsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CollegeSettingsModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CollegeSettingsModel&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.status, status) || other.status == status)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.trialEndsAt, trialEndsAt) || other.trialEndsAt == trialEndsAt)&&(identical(other.omrEnabled, omrEnabled) || other.omrEnabled == omrEnabled)&&(identical(other.aiEnabled, aiEnabled) || other.aiEnabled == aiEnabled)&&(identical(other.quizzesEnabled, quizzesEnabled) || other.quizzesEnabled == quizzesEnabled)&&(identical(other.feesEnabled, feesEnabled) || other.feesEnabled == feesEnabled)&&(identical(other.certificatesEnabled, certificatesEnabled) || other.certificatesEnabled == certificatesEnabled)&&(identical(other.maxStudents, maxStudents) || other.maxStudents == maxStudents)&&(identical(other.maxFaculty, maxFaculty) || other.maxFaculty == maxFaculty)&&(identical(other.storageQuotaMb, storageQuotaMb) || other.storageQuotaMb == storageQuotaMb)&&(identical(other.maintenanceEnabled, maintenanceEnabled) || other.maintenanceEnabled == maintenanceEnabled)&&(identical(other.maintenanceMessage, maintenanceMessage) || other.maintenanceMessage == maintenanceMessage)&&(identical(other.maintenanceEndsAt, maintenanceEndsAt) || other.maintenanceEndsAt == maintenanceEndsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,collegeId,status,plan,trialEndsAt,omrEnabled,aiEnabled,quizzesEnabled,feesEnabled,certificatesEnabled,maxStudents,maxFaculty,storageQuotaMb,maintenanceEnabled,maintenanceMessage,maintenanceEndsAt);

@override
String toString() {
  return 'CollegeSettingsModel(collegeId: $collegeId, status: $status, plan: $plan, trialEndsAt: $trialEndsAt, omrEnabled: $omrEnabled, aiEnabled: $aiEnabled, quizzesEnabled: $quizzesEnabled, feesEnabled: $feesEnabled, certificatesEnabled: $certificatesEnabled, maxStudents: $maxStudents, maxFaculty: $maxFaculty, storageQuotaMb: $storageQuotaMb, maintenanceEnabled: $maintenanceEnabled, maintenanceMessage: $maintenanceMessage, maintenanceEndsAt: $maintenanceEndsAt)';
}


}

/// @nodoc
abstract mixin class _$CollegeSettingsModelCopyWith<$Res> implements $CollegeSettingsModelCopyWith<$Res> {
  factory _$CollegeSettingsModelCopyWith(_CollegeSettingsModel value, $Res Function(_CollegeSettingsModel) _then) = __$CollegeSettingsModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'college_id') String collegeId, String status, String plan,@JsonKey(name: 'trial_ends_at') DateTime? trialEndsAt,@JsonKey(name: 'omr_enabled') bool omrEnabled,@JsonKey(name: 'ai_enabled') bool aiEnabled,@JsonKey(name: 'quizzes_enabled') bool quizzesEnabled,@JsonKey(name: 'fees_enabled') bool feesEnabled,@JsonKey(name: 'certificates_enabled') bool certificatesEnabled,@JsonKey(name: 'max_students') int maxStudents,@JsonKey(name: 'max_faculty') int maxFaculty,@JsonKey(name: 'storage_quota_mb') int storageQuotaMb,@JsonKey(name: 'maintenance_enabled') bool maintenanceEnabled,@JsonKey(name: 'maintenance_message') String? maintenanceMessage,@JsonKey(name: 'maintenance_ends_at') DateTime? maintenanceEndsAt
});




}
/// @nodoc
class __$CollegeSettingsModelCopyWithImpl<$Res>
    implements _$CollegeSettingsModelCopyWith<$Res> {
  __$CollegeSettingsModelCopyWithImpl(this._self, this._then);

  final _CollegeSettingsModel _self;
  final $Res Function(_CollegeSettingsModel) _then;

/// Create a copy of CollegeSettingsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? collegeId = null,Object? status = null,Object? plan = null,Object? trialEndsAt = freezed,Object? omrEnabled = null,Object? aiEnabled = null,Object? quizzesEnabled = null,Object? feesEnabled = null,Object? certificatesEnabled = null,Object? maxStudents = null,Object? maxFaculty = null,Object? storageQuotaMb = null,Object? maintenanceEnabled = null,Object? maintenanceMessage = freezed,Object? maintenanceEndsAt = freezed,}) {
  return _then(_CollegeSettingsModel(
collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as String,trialEndsAt: freezed == trialEndsAt ? _self.trialEndsAt : trialEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,omrEnabled: null == omrEnabled ? _self.omrEnabled : omrEnabled // ignore: cast_nullable_to_non_nullable
as bool,aiEnabled: null == aiEnabled ? _self.aiEnabled : aiEnabled // ignore: cast_nullable_to_non_nullable
as bool,quizzesEnabled: null == quizzesEnabled ? _self.quizzesEnabled : quizzesEnabled // ignore: cast_nullable_to_non_nullable
as bool,feesEnabled: null == feesEnabled ? _self.feesEnabled : feesEnabled // ignore: cast_nullable_to_non_nullable
as bool,certificatesEnabled: null == certificatesEnabled ? _self.certificatesEnabled : certificatesEnabled // ignore: cast_nullable_to_non_nullable
as bool,maxStudents: null == maxStudents ? _self.maxStudents : maxStudents // ignore: cast_nullable_to_non_nullable
as int,maxFaculty: null == maxFaculty ? _self.maxFaculty : maxFaculty // ignore: cast_nullable_to_non_nullable
as int,storageQuotaMb: null == storageQuotaMb ? _self.storageQuotaMb : storageQuotaMb // ignore: cast_nullable_to_non_nullable
as int,maintenanceEnabled: null == maintenanceEnabled ? _self.maintenanceEnabled : maintenanceEnabled // ignore: cast_nullable_to_non_nullable
as bool,maintenanceMessage: freezed == maintenanceMessage ? _self.maintenanceMessage : maintenanceMessage // ignore: cast_nullable_to_non_nullable
as String?,maintenanceEndsAt: freezed == maintenanceEndsAt ? _self.maintenanceEndsAt : maintenanceEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CollegeModel {

 String get id; String get name; String get code;@JsonKey(name: 'logo_path') String? get logoPath; String? get address;@JsonKey(name: 'contact_email') String? get contactEmail;@JsonKey(name: 'contact_phone') String? get contactPhone;@JsonKey(name: 'pin_length') int get pinLength;@JsonKey(name: 'attendance_threshold_pct') double get attendanceThresholdPct;@JsonKey(name: 'attendance_edit_window_hours') int get attendanceEditWindowHours;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'deleted_at') DateTime? get deletedAt;@JsonKey(name: 'college_settings') CollegeSettingsModel? get settings;
/// Create a copy of CollegeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CollegeModelCopyWith<CollegeModel> get copyWith => _$CollegeModelCopyWithImpl<CollegeModel>(this as CollegeModel, _$identity);

  /// Serializes this CollegeModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CollegeModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath)&&(identical(other.address, address) || other.address == address)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.pinLength, pinLength) || other.pinLength == pinLength)&&(identical(other.attendanceThresholdPct, attendanceThresholdPct) || other.attendanceThresholdPct == attendanceThresholdPct)&&(identical(other.attendanceEditWindowHours, attendanceEditWindowHours) || other.attendanceEditWindowHours == attendanceEditWindowHours)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.settings, settings) || other.settings == settings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,code,logoPath,address,contactEmail,contactPhone,pinLength,attendanceThresholdPct,attendanceEditWindowHours,createdAt,deletedAt,settings);

@override
String toString() {
  return 'CollegeModel(id: $id, name: $name, code: $code, logoPath: $logoPath, address: $address, contactEmail: $contactEmail, contactPhone: $contactPhone, pinLength: $pinLength, attendanceThresholdPct: $attendanceThresholdPct, attendanceEditWindowHours: $attendanceEditWindowHours, createdAt: $createdAt, deletedAt: $deletedAt, settings: $settings)';
}


}

/// @nodoc
abstract mixin class $CollegeModelCopyWith<$Res>  {
  factory $CollegeModelCopyWith(CollegeModel value, $Res Function(CollegeModel) _then) = _$CollegeModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String code,@JsonKey(name: 'logo_path') String? logoPath, String? address,@JsonKey(name: 'contact_email') String? contactEmail,@JsonKey(name: 'contact_phone') String? contactPhone,@JsonKey(name: 'pin_length') int pinLength,@JsonKey(name: 'attendance_threshold_pct') double attendanceThresholdPct,@JsonKey(name: 'attendance_edit_window_hours') int attendanceEditWindowHours,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'deleted_at') DateTime? deletedAt,@JsonKey(name: 'college_settings') CollegeSettingsModel? settings
});


$CollegeSettingsModelCopyWith<$Res>? get settings;

}
/// @nodoc
class _$CollegeModelCopyWithImpl<$Res>
    implements $CollegeModelCopyWith<$Res> {
  _$CollegeModelCopyWithImpl(this._self, this._then);

  final CollegeModel _self;
  final $Res Function(CollegeModel) _then;

/// Create a copy of CollegeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? code = null,Object? logoPath = freezed,Object? address = freezed,Object? contactEmail = freezed,Object? contactPhone = freezed,Object? pinLength = null,Object? attendanceThresholdPct = null,Object? attendanceEditWindowHours = null,Object? createdAt = freezed,Object? deletedAt = freezed,Object? settings = freezed,}) {
  return _then(CollegeModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,pinLength: null == pinLength ? _self.pinLength : pinLength // ignore: cast_nullable_to_non_nullable
as int,attendanceThresholdPct: null == attendanceThresholdPct ? _self.attendanceThresholdPct : attendanceThresholdPct // ignore: cast_nullable_to_non_nullable
as double,attendanceEditWindowHours: null == attendanceEditWindowHours ? _self.attendanceEditWindowHours : attendanceEditWindowHours // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,settings: freezed == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as CollegeSettingsModel?,
  ));
}
/// Create a copy of CollegeModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollegeSettingsModelCopyWith<$Res>? get settings {
    if (_self.settings == null) {
    return null;
  }

  return $CollegeSettingsModelCopyWith<$Res>(_self.settings!, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// Adds pattern-matching-related methods to [CollegeModel].
extension CollegeModelPatterns on CollegeModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CollegeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CollegeModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CollegeModel value)  $default,){
final _that = this;
switch (_that) {
case _CollegeModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CollegeModel value)?  $default,){
final _that = this;
switch (_that) {
case _CollegeModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String code, @JsonKey(name: 'logo_path')  String? logoPath,  String? address, @JsonKey(name: 'contact_email')  String? contactEmail, @JsonKey(name: 'contact_phone')  String? contactPhone, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'attendance_threshold_pct')  double attendanceThresholdPct, @JsonKey(name: 'attendance_edit_window_hours')  int attendanceEditWindowHours, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'deleted_at')  DateTime? deletedAt, @JsonKey(name: 'college_settings')  CollegeSettingsModel? settings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CollegeModel() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.logoPath,_that.address,_that.contactEmail,_that.contactPhone,_that.pinLength,_that.attendanceThresholdPct,_that.attendanceEditWindowHours,_that.createdAt,_that.deletedAt,_that.settings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String code, @JsonKey(name: 'logo_path')  String? logoPath,  String? address, @JsonKey(name: 'contact_email')  String? contactEmail, @JsonKey(name: 'contact_phone')  String? contactPhone, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'attendance_threshold_pct')  double attendanceThresholdPct, @JsonKey(name: 'attendance_edit_window_hours')  int attendanceEditWindowHours, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'deleted_at')  DateTime? deletedAt, @JsonKey(name: 'college_settings')  CollegeSettingsModel? settings)  $default,) {final _that = this;
switch (_that) {
case _CollegeModel():
return $default(_that.id,_that.name,_that.code,_that.logoPath,_that.address,_that.contactEmail,_that.contactPhone,_that.pinLength,_that.attendanceThresholdPct,_that.attendanceEditWindowHours,_that.createdAt,_that.deletedAt,_that.settings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String code, @JsonKey(name: 'logo_path')  String? logoPath,  String? address, @JsonKey(name: 'contact_email')  String? contactEmail, @JsonKey(name: 'contact_phone')  String? contactPhone, @JsonKey(name: 'pin_length')  int pinLength, @JsonKey(name: 'attendance_threshold_pct')  double attendanceThresholdPct, @JsonKey(name: 'attendance_edit_window_hours')  int attendanceEditWindowHours, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'deleted_at')  DateTime? deletedAt, @JsonKey(name: 'college_settings')  CollegeSettingsModel? settings)?  $default,) {final _that = this;
switch (_that) {
case _CollegeModel() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.logoPath,_that.address,_that.contactEmail,_that.contactPhone,_that.pinLength,_that.attendanceThresholdPct,_that.attendanceEditWindowHours,_that.createdAt,_that.deletedAt,_that.settings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CollegeModel implements CollegeModel {
  const _CollegeModel({required this.id, required this.name, required this.code, @JsonKey(name: 'logo_path') this.logoPath, this.address, @JsonKey(name: 'contact_email') this.contactEmail, @JsonKey(name: 'contact_phone') this.contactPhone, @JsonKey(name: 'pin_length') this.pinLength = 10, @JsonKey(name: 'attendance_threshold_pct') this.attendanceThresholdPct = 75.0, @JsonKey(name: 'attendance_edit_window_hours') this.attendanceEditWindowHours = 24, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'deleted_at') this.deletedAt, @JsonKey(name: 'college_settings') this.settings});
  factory _CollegeModel.fromJson(Map<String, dynamic> json) => _$CollegeModelFromJson(json);

@override final  String id;
@override final  String name;
@override final  String code;
@override@JsonKey(name: 'logo_path') final  String? logoPath;
@override final  String? address;
@override@JsonKey(name: 'contact_email') final  String? contactEmail;
@override@JsonKey(name: 'contact_phone') final  String? contactPhone;
@override@JsonKey(name: 'pin_length') final  int pinLength;
@override@JsonKey(name: 'attendance_threshold_pct') final  double attendanceThresholdPct;
@override@JsonKey(name: 'attendance_edit_window_hours') final  int attendanceEditWindowHours;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'deleted_at') final  DateTime? deletedAt;
@override@JsonKey(name: 'college_settings') final  CollegeSettingsModel? settings;

/// Create a copy of CollegeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CollegeModelCopyWith<_CollegeModel> get copyWith => __$CollegeModelCopyWithImpl<_CollegeModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CollegeModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CollegeModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath)&&(identical(other.address, address) || other.address == address)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.pinLength, pinLength) || other.pinLength == pinLength)&&(identical(other.attendanceThresholdPct, attendanceThresholdPct) || other.attendanceThresholdPct == attendanceThresholdPct)&&(identical(other.attendanceEditWindowHours, attendanceEditWindowHours) || other.attendanceEditWindowHours == attendanceEditWindowHours)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.settings, settings) || other.settings == settings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,code,logoPath,address,contactEmail,contactPhone,pinLength,attendanceThresholdPct,attendanceEditWindowHours,createdAt,deletedAt,settings);

@override
String toString() {
  return 'CollegeModel(id: $id, name: $name, code: $code, logoPath: $logoPath, address: $address, contactEmail: $contactEmail, contactPhone: $contactPhone, pinLength: $pinLength, attendanceThresholdPct: $attendanceThresholdPct, attendanceEditWindowHours: $attendanceEditWindowHours, createdAt: $createdAt, deletedAt: $deletedAt, settings: $settings)';
}


}

/// @nodoc
abstract mixin class _$CollegeModelCopyWith<$Res> implements $CollegeModelCopyWith<$Res> {
  factory _$CollegeModelCopyWith(_CollegeModel value, $Res Function(_CollegeModel) _then) = __$CollegeModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String code,@JsonKey(name: 'logo_path') String? logoPath, String? address,@JsonKey(name: 'contact_email') String? contactEmail,@JsonKey(name: 'contact_phone') String? contactPhone,@JsonKey(name: 'pin_length') int pinLength,@JsonKey(name: 'attendance_threshold_pct') double attendanceThresholdPct,@JsonKey(name: 'attendance_edit_window_hours') int attendanceEditWindowHours,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'deleted_at') DateTime? deletedAt,@JsonKey(name: 'college_settings') CollegeSettingsModel? settings
});


@override $CollegeSettingsModelCopyWith<$Res>? get settings;

}
/// @nodoc
class __$CollegeModelCopyWithImpl<$Res>
    implements _$CollegeModelCopyWith<$Res> {
  __$CollegeModelCopyWithImpl(this._self, this._then);

  final _CollegeModel _self;
  final $Res Function(_CollegeModel) _then;

/// Create a copy of CollegeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? code = null,Object? logoPath = freezed,Object? address = freezed,Object? contactEmail = freezed,Object? contactPhone = freezed,Object? pinLength = null,Object? attendanceThresholdPct = null,Object? attendanceEditWindowHours = null,Object? createdAt = freezed,Object? deletedAt = freezed,Object? settings = freezed,}) {
  return _then(_CollegeModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,pinLength: null == pinLength ? _self.pinLength : pinLength // ignore: cast_nullable_to_non_nullable
as int,attendanceThresholdPct: null == attendanceThresholdPct ? _self.attendanceThresholdPct : attendanceThresholdPct // ignore: cast_nullable_to_non_nullable
as double,attendanceEditWindowHours: null == attendanceEditWindowHours ? _self.attendanceEditWindowHours : attendanceEditWindowHours // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,settings: freezed == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as CollegeSettingsModel?,
  ));
}

/// Create a copy of CollegeModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollegeSettingsModelCopyWith<$Res>? get settings {
    if (_self.settings == null) {
    return null;
  }

  return $CollegeSettingsModelCopyWith<$Res>(_self.settings!, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// @nodoc
mixin _$AuditLogModel {

 String get id;@JsonKey(name: 'actor_id') String? get actorId;@JsonKey(name: 'actor_role') String? get actorRole;@JsonKey(name: 'college_id') String? get collegeId; String get action; String get entity;@JsonKey(name: 'entity_id') String? get entityId;@JsonKey(name: 'before_json') Map<String, dynamic>? get beforeJson;@JsonKey(name: 'after_json') Map<String, dynamic>? get afterJson;@JsonKey(name: 'ip_address') String? get ipAddress;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of AuditLogModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditLogModelCopyWith<AuditLogModel> get copyWith => _$AuditLogModelCopyWithImpl<AuditLogModel>(this as AuditLogModel, _$identity);

  /// Serializes this AuditLogModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditLogModel&&(identical(other.id, id) || other.id == id)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.actorRole, actorRole) || other.actorRole == actorRole)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.action, action) || other.action == action)&&(identical(other.entity, entity) || other.entity == entity)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&const DeepCollectionEquality().equals(other.beforeJson, beforeJson)&&const DeepCollectionEquality().equals(other.afterJson, afterJson)&&(identical(other.ipAddress, ipAddress) || other.ipAddress == ipAddress)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,actorId,actorRole,collegeId,action,entity,entityId,const DeepCollectionEquality().hash(beforeJson),const DeepCollectionEquality().hash(afterJson),ipAddress,createdAt);

@override
String toString() {
  return 'AuditLogModel(id: $id, actorId: $actorId, actorRole: $actorRole, collegeId: $collegeId, action: $action, entity: $entity, entityId: $entityId, beforeJson: $beforeJson, afterJson: $afterJson, ipAddress: $ipAddress, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $AuditLogModelCopyWith<$Res>  {
  factory $AuditLogModelCopyWith(AuditLogModel value, $Res Function(AuditLogModel) _then) = _$AuditLogModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'actor_id') String? actorId,@JsonKey(name: 'actor_role') String? actorRole,@JsonKey(name: 'college_id') String? collegeId, String action, String entity,@JsonKey(name: 'entity_id') String? entityId,@JsonKey(name: 'before_json') Map<String, dynamic>? beforeJson,@JsonKey(name: 'after_json') Map<String, dynamic>? afterJson,@JsonKey(name: 'ip_address') String? ipAddress,@JsonKey(name: 'created_at') DateTime createdAt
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? actorId = freezed,Object? actorRole = freezed,Object? collegeId = freezed,Object? action = null,Object? entity = null,Object? entityId = freezed,Object? beforeJson = freezed,Object? afterJson = freezed,Object? ipAddress = freezed,Object? createdAt = null,}) {
  return _then(AuditLogModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,actorRole: freezed == actorRole ? _self.actorRole : actorRole // ignore: cast_nullable_to_non_nullable
as String?,collegeId: freezed == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'actor_id')  String? actorId, @JsonKey(name: 'actor_role')  String? actorRole, @JsonKey(name: 'college_id')  String? collegeId,  String action,  String entity, @JsonKey(name: 'entity_id')  String? entityId, @JsonKey(name: 'before_json')  Map<String, dynamic>? beforeJson, @JsonKey(name: 'after_json')  Map<String, dynamic>? afterJson, @JsonKey(name: 'ip_address')  String? ipAddress, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditLogModel() when $default != null:
return $default(_that.id,_that.actorId,_that.actorRole,_that.collegeId,_that.action,_that.entity,_that.entityId,_that.beforeJson,_that.afterJson,_that.ipAddress,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'actor_id')  String? actorId, @JsonKey(name: 'actor_role')  String? actorRole, @JsonKey(name: 'college_id')  String? collegeId,  String action,  String entity, @JsonKey(name: 'entity_id')  String? entityId, @JsonKey(name: 'before_json')  Map<String, dynamic>? beforeJson, @JsonKey(name: 'after_json')  Map<String, dynamic>? afterJson, @JsonKey(name: 'ip_address')  String? ipAddress, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _AuditLogModel():
return $default(_that.id,_that.actorId,_that.actorRole,_that.collegeId,_that.action,_that.entity,_that.entityId,_that.beforeJson,_that.afterJson,_that.ipAddress,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'actor_id')  String? actorId, @JsonKey(name: 'actor_role')  String? actorRole, @JsonKey(name: 'college_id')  String? collegeId,  String action,  String entity, @JsonKey(name: 'entity_id')  String? entityId, @JsonKey(name: 'before_json')  Map<String, dynamic>? beforeJson, @JsonKey(name: 'after_json')  Map<String, dynamic>? afterJson, @JsonKey(name: 'ip_address')  String? ipAddress, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AuditLogModel() when $default != null:
return $default(_that.id,_that.actorId,_that.actorRole,_that.collegeId,_that.action,_that.entity,_that.entityId,_that.beforeJson,_that.afterJson,_that.ipAddress,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuditLogModel implements AuditLogModel {
  const _AuditLogModel({required this.id, @JsonKey(name: 'actor_id') this.actorId, @JsonKey(name: 'actor_role') this.actorRole, @JsonKey(name: 'college_id') this.collegeId, required this.action, required this.entity, @JsonKey(name: 'entity_id') this.entityId, @JsonKey(name: 'before_json')  Map<String, dynamic>? beforeJson, @JsonKey(name: 'after_json')  Map<String, dynamic>? afterJson, @JsonKey(name: 'ip_address') this.ipAddress, @JsonKey(name: 'created_at') required this.createdAt}): _beforeJson = beforeJson,_afterJson = afterJson;
  factory _AuditLogModel.fromJson(Map<String, dynamic> json) => _$AuditLogModelFromJson(json);

@override final  String id;
@override@JsonKey(name: 'actor_id') final  String? actorId;
@override@JsonKey(name: 'actor_role') final  String? actorRole;
@override@JsonKey(name: 'college_id') final  String? collegeId;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditLogModel&&(identical(other.id, id) || other.id == id)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.actorRole, actorRole) || other.actorRole == actorRole)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.action, action) || other.action == action)&&(identical(other.entity, entity) || other.entity == entity)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&const DeepCollectionEquality().equals(other._beforeJson, _beforeJson)&&const DeepCollectionEquality().equals(other._afterJson, _afterJson)&&(identical(other.ipAddress, ipAddress) || other.ipAddress == ipAddress)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,actorId,actorRole,collegeId,action,entity,entityId,const DeepCollectionEquality().hash(_beforeJson),const DeepCollectionEquality().hash(_afterJson),ipAddress,createdAt);

@override
String toString() {
  return 'AuditLogModel(id: $id, actorId: $actorId, actorRole: $actorRole, collegeId: $collegeId, action: $action, entity: $entity, entityId: $entityId, beforeJson: $beforeJson, afterJson: $afterJson, ipAddress: $ipAddress, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AuditLogModelCopyWith<$Res> implements $AuditLogModelCopyWith<$Res> {
  factory _$AuditLogModelCopyWith(_AuditLogModel value, $Res Function(_AuditLogModel) _then) = __$AuditLogModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'actor_id') String? actorId,@JsonKey(name: 'actor_role') String? actorRole,@JsonKey(name: 'college_id') String? collegeId, String action, String entity,@JsonKey(name: 'entity_id') String? entityId,@JsonKey(name: 'before_json') Map<String, dynamic>? beforeJson,@JsonKey(name: 'after_json') Map<String, dynamic>? afterJson,@JsonKey(name: 'ip_address') String? ipAddress,@JsonKey(name: 'created_at') DateTime createdAt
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? actorId = freezed,Object? actorRole = freezed,Object? collegeId = freezed,Object? action = null,Object? entity = null,Object? entityId = freezed,Object? beforeJson = freezed,Object? afterJson = freezed,Object? ipAddress = freezed,Object? createdAt = null,}) {
  return _then(_AuditLogModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,actorRole: freezed == actorRole ? _self.actorRole : actorRole // ignore: cast_nullable_to_non_nullable
as String?,collegeId: freezed == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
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

 int get totalColleges; int get activeColleges; int get suspendedOrExpiredColleges; int get totalUsers; int get superAdmins; int get collegeAdmins; int get facultyCount; int get studentCount;
/// Create a copy of PlatformMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlatformMetricsCopyWith<PlatformMetrics> get copyWith => _$PlatformMetricsCopyWithImpl<PlatformMetrics>(this as PlatformMetrics, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlatformMetrics&&(identical(other.totalColleges, totalColleges) || other.totalColleges == totalColleges)&&(identical(other.activeColleges, activeColleges) || other.activeColleges == activeColleges)&&(identical(other.suspendedOrExpiredColleges, suspendedOrExpiredColleges) || other.suspendedOrExpiredColleges == suspendedOrExpiredColleges)&&(identical(other.totalUsers, totalUsers) || other.totalUsers == totalUsers)&&(identical(other.superAdmins, superAdmins) || other.superAdmins == superAdmins)&&(identical(other.collegeAdmins, collegeAdmins) || other.collegeAdmins == collegeAdmins)&&(identical(other.facultyCount, facultyCount) || other.facultyCount == facultyCount)&&(identical(other.studentCount, studentCount) || other.studentCount == studentCount));
}


@override
int get hashCode => Object.hash(runtimeType,totalColleges,activeColleges,suspendedOrExpiredColleges,totalUsers,superAdmins,collegeAdmins,facultyCount,studentCount);

@override
String toString() {
  return 'PlatformMetrics(totalColleges: $totalColleges, activeColleges: $activeColleges, suspendedOrExpiredColleges: $suspendedOrExpiredColleges, totalUsers: $totalUsers, superAdmins: $superAdmins, collegeAdmins: $collegeAdmins, facultyCount: $facultyCount, studentCount: $studentCount)';
}


}

/// @nodoc
abstract mixin class $PlatformMetricsCopyWith<$Res>  {
  factory $PlatformMetricsCopyWith(PlatformMetrics value, $Res Function(PlatformMetrics) _then) = _$PlatformMetricsCopyWithImpl;
@useResult
$Res call({
 int totalColleges, int activeColleges, int suspendedOrExpiredColleges, int totalUsers, int superAdmins, int collegeAdmins, int facultyCount, int studentCount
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
@pragma('vm:prefer-inline') @override $Res call({Object? totalColleges = null,Object? activeColleges = null,Object? suspendedOrExpiredColleges = null,Object? totalUsers = null,Object? superAdmins = null,Object? collegeAdmins = null,Object? facultyCount = null,Object? studentCount = null,}) {
  return _then(PlatformMetrics(
totalColleges: null == totalColleges ? _self.totalColleges : totalColleges // ignore: cast_nullable_to_non_nullable
as int,activeColleges: null == activeColleges ? _self.activeColleges : activeColleges // ignore: cast_nullable_to_non_nullable
as int,suspendedOrExpiredColleges: null == suspendedOrExpiredColleges ? _self.suspendedOrExpiredColleges : suspendedOrExpiredColleges // ignore: cast_nullable_to_non_nullable
as int,totalUsers: null == totalUsers ? _self.totalUsers : totalUsers // ignore: cast_nullable_to_non_nullable
as int,superAdmins: null == superAdmins ? _self.superAdmins : superAdmins // ignore: cast_nullable_to_non_nullable
as int,collegeAdmins: null == collegeAdmins ? _self.collegeAdmins : collegeAdmins // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalColleges,  int activeColleges,  int suspendedOrExpiredColleges,  int totalUsers,  int superAdmins,  int collegeAdmins,  int facultyCount,  int studentCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlatformMetrics() when $default != null:
return $default(_that.totalColleges,_that.activeColleges,_that.suspendedOrExpiredColleges,_that.totalUsers,_that.superAdmins,_that.collegeAdmins,_that.facultyCount,_that.studentCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalColleges,  int activeColleges,  int suspendedOrExpiredColleges,  int totalUsers,  int superAdmins,  int collegeAdmins,  int facultyCount,  int studentCount)  $default,) {final _that = this;
switch (_that) {
case _PlatformMetrics():
return $default(_that.totalColleges,_that.activeColleges,_that.suspendedOrExpiredColleges,_that.totalUsers,_that.superAdmins,_that.collegeAdmins,_that.facultyCount,_that.studentCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalColleges,  int activeColleges,  int suspendedOrExpiredColleges,  int totalUsers,  int superAdmins,  int collegeAdmins,  int facultyCount,  int studentCount)?  $default,) {final _that = this;
switch (_that) {
case _PlatformMetrics() when $default != null:
return $default(_that.totalColleges,_that.activeColleges,_that.suspendedOrExpiredColleges,_that.totalUsers,_that.superAdmins,_that.collegeAdmins,_that.facultyCount,_that.studentCount);case _:
  return null;

}
}

}

/// @nodoc


class _PlatformMetrics implements PlatformMetrics {
  const _PlatformMetrics({required this.totalColleges, required this.activeColleges, required this.suspendedOrExpiredColleges, required this.totalUsers, required this.superAdmins, required this.collegeAdmins, required this.facultyCount, required this.studentCount});
  

@override final  int totalColleges;
@override final  int activeColleges;
@override final  int suspendedOrExpiredColleges;
@override final  int totalUsers;
@override final  int superAdmins;
@override final  int collegeAdmins;
@override final  int facultyCount;
@override final  int studentCount;

/// Create a copy of PlatformMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlatformMetricsCopyWith<_PlatformMetrics> get copyWith => __$PlatformMetricsCopyWithImpl<_PlatformMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlatformMetrics&&(identical(other.totalColleges, totalColleges) || other.totalColleges == totalColleges)&&(identical(other.activeColleges, activeColleges) || other.activeColleges == activeColleges)&&(identical(other.suspendedOrExpiredColleges, suspendedOrExpiredColleges) || other.suspendedOrExpiredColleges == suspendedOrExpiredColleges)&&(identical(other.totalUsers, totalUsers) || other.totalUsers == totalUsers)&&(identical(other.superAdmins, superAdmins) || other.superAdmins == superAdmins)&&(identical(other.collegeAdmins, collegeAdmins) || other.collegeAdmins == collegeAdmins)&&(identical(other.facultyCount, facultyCount) || other.facultyCount == facultyCount)&&(identical(other.studentCount, studentCount) || other.studentCount == studentCount));
}


@override
int get hashCode => Object.hash(runtimeType,totalColleges,activeColleges,suspendedOrExpiredColleges,totalUsers,superAdmins,collegeAdmins,facultyCount,studentCount);

@override
String toString() {
  return 'PlatformMetrics(totalColleges: $totalColleges, activeColleges: $activeColleges, suspendedOrExpiredColleges: $suspendedOrExpiredColleges, totalUsers: $totalUsers, superAdmins: $superAdmins, collegeAdmins: $collegeAdmins, facultyCount: $facultyCount, studentCount: $studentCount)';
}


}

/// @nodoc
abstract mixin class _$PlatformMetricsCopyWith<$Res> implements $PlatformMetricsCopyWith<$Res> {
  factory _$PlatformMetricsCopyWith(_PlatformMetrics value, $Res Function(_PlatformMetrics) _then) = __$PlatformMetricsCopyWithImpl;
@override @useResult
$Res call({
 int totalColleges, int activeColleges, int suspendedOrExpiredColleges, int totalUsers, int superAdmins, int collegeAdmins, int facultyCount, int studentCount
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
@override @pragma('vm:prefer-inline') $Res call({Object? totalColleges = null,Object? activeColleges = null,Object? suspendedOrExpiredColleges = null,Object? totalUsers = null,Object? superAdmins = null,Object? collegeAdmins = null,Object? facultyCount = null,Object? studentCount = null,}) {
  return _then(_PlatformMetrics(
totalColleges: null == totalColleges ? _self.totalColleges : totalColleges // ignore: cast_nullable_to_non_nullable
as int,activeColleges: null == activeColleges ? _self.activeColleges : activeColleges // ignore: cast_nullable_to_non_nullable
as int,suspendedOrExpiredColleges: null == suspendedOrExpiredColleges ? _self.suspendedOrExpiredColleges : suspendedOrExpiredColleges // ignore: cast_nullable_to_non_nullable
as int,totalUsers: null == totalUsers ? _self.totalUsers : totalUsers // ignore: cast_nullable_to_non_nullable
as int,superAdmins: null == superAdmins ? _self.superAdmins : superAdmins // ignore: cast_nullable_to_non_nullable
as int,collegeAdmins: null == collegeAdmins ? _self.collegeAdmins : collegeAdmins // ignore: cast_nullable_to_non_nullable
as int,facultyCount: null == facultyCount ? _self.facultyCount : facultyCount // ignore: cast_nullable_to_non_nullable
as int,studentCount: null == studentCount ? _self.studentCount : studentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ImpersonationState {

 String get collegeId; String get collegeName; String get collegeCode; CollegeSettingsModel? get settings; List<Map<String, dynamic>> get admins;
/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImpersonationStateCopyWith<ImpersonationState> get copyWith => _$ImpersonationStateCopyWithImpl<ImpersonationState>(this as ImpersonationState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImpersonationState&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.collegeName, collegeName) || other.collegeName == collegeName)&&(identical(other.collegeCode, collegeCode) || other.collegeCode == collegeCode)&&(identical(other.settings, settings) || other.settings == settings)&&const DeepCollectionEquality().equals(other.admins, admins));
}


@override
int get hashCode => Object.hash(runtimeType,collegeId,collegeName,collegeCode,settings,const DeepCollectionEquality().hash(admins));

@override
String toString() {
  return 'ImpersonationState(collegeId: $collegeId, collegeName: $collegeName, collegeCode: $collegeCode, settings: $settings, admins: $admins)';
}


}

/// @nodoc
abstract mixin class $ImpersonationStateCopyWith<$Res>  {
  factory $ImpersonationStateCopyWith(ImpersonationState value, $Res Function(ImpersonationState) _then) = _$ImpersonationStateCopyWithImpl;
@useResult
$Res call({
 String collegeId, String collegeName, String collegeCode, CollegeSettingsModel? settings, List<Map<String, dynamic>> admins
});


$CollegeSettingsModelCopyWith<$Res>? get settings;

}
/// @nodoc
class _$ImpersonationStateCopyWithImpl<$Res>
    implements $ImpersonationStateCopyWith<$Res> {
  _$ImpersonationStateCopyWithImpl(this._self, this._then);

  final ImpersonationState _self;
  final $Res Function(ImpersonationState) _then;

/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? collegeId = null,Object? collegeName = null,Object? collegeCode = null,Object? settings = freezed,Object? admins = null,}) {
  return _then(ImpersonationState(
collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,collegeName: null == collegeName ? _self.collegeName : collegeName // ignore: cast_nullable_to_non_nullable
as String,collegeCode: null == collegeCode ? _self.collegeCode : collegeCode // ignore: cast_nullable_to_non_nullable
as String,settings: freezed == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as CollegeSettingsModel?,admins: null == admins ? _self.admins : admins // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}
/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollegeSettingsModelCopyWith<$Res>? get settings {
    if (_self.settings == null) {
    return null;
  }

  return $CollegeSettingsModelCopyWith<$Res>(_self.settings!, (value) {
    return _then(_self.copyWith(settings: value));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String collegeId,  String collegeName,  String collegeCode,  CollegeSettingsModel? settings,  List<Map<String, dynamic>> admins)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImpersonationState() when $default != null:
return $default(_that.collegeId,_that.collegeName,_that.collegeCode,_that.settings,_that.admins);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String collegeId,  String collegeName,  String collegeCode,  CollegeSettingsModel? settings,  List<Map<String, dynamic>> admins)  $default,) {final _that = this;
switch (_that) {
case _ImpersonationState():
return $default(_that.collegeId,_that.collegeName,_that.collegeCode,_that.settings,_that.admins);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String collegeId,  String collegeName,  String collegeCode,  CollegeSettingsModel? settings,  List<Map<String, dynamic>> admins)?  $default,) {final _that = this;
switch (_that) {
case _ImpersonationState() when $default != null:
return $default(_that.collegeId,_that.collegeName,_that.collegeCode,_that.settings,_that.admins);case _:
  return null;

}
}

}

/// @nodoc


class _ImpersonationState implements ImpersonationState {
  const _ImpersonationState({required this.collegeId, required this.collegeName, required this.collegeCode, required this.settings, required  List<Map<String, dynamic>> admins}): _admins = admins;
  

@override final  String collegeId;
@override final  String collegeName;
@override final  String collegeCode;
@override final  CollegeSettingsModel? settings;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImpersonationState&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.collegeName, collegeName) || other.collegeName == collegeName)&&(identical(other.collegeCode, collegeCode) || other.collegeCode == collegeCode)&&(identical(other.settings, settings) || other.settings == settings)&&const DeepCollectionEquality().equals(other._admins, _admins));
}


@override
int get hashCode => Object.hash(runtimeType,collegeId,collegeName,collegeCode,settings,const DeepCollectionEquality().hash(_admins));

@override
String toString() {
  return 'ImpersonationState(collegeId: $collegeId, collegeName: $collegeName, collegeCode: $collegeCode, settings: $settings, admins: $admins)';
}


}

/// @nodoc
abstract mixin class _$ImpersonationStateCopyWith<$Res> implements $ImpersonationStateCopyWith<$Res> {
  factory _$ImpersonationStateCopyWith(_ImpersonationState value, $Res Function(_ImpersonationState) _then) = __$ImpersonationStateCopyWithImpl;
@override @useResult
$Res call({
 String collegeId, String collegeName, String collegeCode, CollegeSettingsModel? settings, List<Map<String, dynamic>> admins
});


@override $CollegeSettingsModelCopyWith<$Res>? get settings;

}
/// @nodoc
class __$ImpersonationStateCopyWithImpl<$Res>
    implements _$ImpersonationStateCopyWith<$Res> {
  __$ImpersonationStateCopyWithImpl(this._self, this._then);

  final _ImpersonationState _self;
  final $Res Function(_ImpersonationState) _then;

/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? collegeId = null,Object? collegeName = null,Object? collegeCode = null,Object? settings = freezed,Object? admins = null,}) {
  return _then(_ImpersonationState(
collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,collegeName: null == collegeName ? _self.collegeName : collegeName // ignore: cast_nullable_to_non_nullable
as String,collegeCode: null == collegeCode ? _self.collegeCode : collegeCode // ignore: cast_nullable_to_non_nullable
as String,settings: freezed == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as CollegeSettingsModel?,admins: null == admins ? _self._admins : admins // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}

/// Create a copy of ImpersonationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollegeSettingsModelCopyWith<$Res>? get settings {
    if (_self.settings == null) {
    return null;
  }

  return $CollegeSettingsModelCopyWith<$Res>(_self.settings!, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}

// dart format on
