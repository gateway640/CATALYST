// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttendanceSession {

 String get id;@JsonKey(name: 'college_id') String get collegeId;@JsonKey(name: 'section_id') String get sectionId;@JsonKey(name: 'subject_id') String get subjectId;@JsonKey(name: 'faculty_id') String get facultyId;@JsonKey(name: 'session_date') DateTime get sessionDate;@JsonKey(name: 'start_time') String? get startTime;@JsonKey(name: 'end_time') String? get endTime;@JsonKey(name: 'topic_covered') String? get topicCovered;@JsonKey(name: 'is_finalized') bool get isFinalized;
/// Create a copy of AttendanceSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceSessionCopyWith<AttendanceSession> get copyWith => _$AttendanceSessionCopyWithImpl<AttendanceSession>(this as AttendanceSession, _$identity);

  /// Serializes this AttendanceSession to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceSession&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.facultyId, facultyId) || other.facultyId == facultyId)&&(identical(other.sessionDate, sessionDate) || other.sessionDate == sessionDate)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.topicCovered, topicCovered) || other.topicCovered == topicCovered)&&(identical(other.isFinalized, isFinalized) || other.isFinalized == isFinalized));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,sectionId,subjectId,facultyId,sessionDate,startTime,endTime,topicCovered,isFinalized);

@override
String toString() {
  return 'AttendanceSession(id: $id, collegeId: $collegeId, sectionId: $sectionId, subjectId: $subjectId, facultyId: $facultyId, sessionDate: $sessionDate, startTime: $startTime, endTime: $endTime, topicCovered: $topicCovered, isFinalized: $isFinalized)';
}


}

/// @nodoc
abstract mixin class $AttendanceSessionCopyWith<$Res>  {
  factory $AttendanceSessionCopyWith(AttendanceSession value, $Res Function(AttendanceSession) _then) = _$AttendanceSessionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId,@JsonKey(name: 'section_id') String sectionId,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'faculty_id') String facultyId,@JsonKey(name: 'session_date') DateTime sessionDate,@JsonKey(name: 'start_time') String? startTime,@JsonKey(name: 'end_time') String? endTime,@JsonKey(name: 'topic_covered') String? topicCovered,@JsonKey(name: 'is_finalized') bool isFinalized
});




}
/// @nodoc
class _$AttendanceSessionCopyWithImpl<$Res>
    implements $AttendanceSessionCopyWith<$Res> {
  _$AttendanceSessionCopyWithImpl(this._self, this._then);

  final AttendanceSession _self;
  final $Res Function(AttendanceSession) _then;

/// Create a copy of AttendanceSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? collegeId = null,Object? sectionId = null,Object? subjectId = null,Object? facultyId = null,Object? sessionDate = null,Object? startTime = freezed,Object? endTime = freezed,Object? topicCovered = freezed,Object? isFinalized = null,}) {
  return _then(AttendanceSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,sectionId: null == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,facultyId: null == facultyId ? _self.facultyId : facultyId // ignore: cast_nullable_to_non_nullable
as String,sessionDate: null == sessionDate ? _self.sessionDate : sessionDate // ignore: cast_nullable_to_non_nullable
as DateTime,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,topicCovered: freezed == topicCovered ? _self.topicCovered : topicCovered // ignore: cast_nullable_to_non_nullable
as String?,isFinalized: null == isFinalized ? _self.isFinalized : isFinalized // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendanceSession].
extension AttendanceSessionPatterns on AttendanceSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendanceSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendanceSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendanceSession value)  $default,){
final _that = this;
switch (_that) {
case _AttendanceSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendanceSession value)?  $default,){
final _that = this;
switch (_that) {
case _AttendanceSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'section_id')  String sectionId, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'faculty_id')  String facultyId, @JsonKey(name: 'session_date')  DateTime sessionDate, @JsonKey(name: 'start_time')  String? startTime, @JsonKey(name: 'end_time')  String? endTime, @JsonKey(name: 'topic_covered')  String? topicCovered, @JsonKey(name: 'is_finalized')  bool isFinalized)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendanceSession() when $default != null:
return $default(_that.id,_that.collegeId,_that.sectionId,_that.subjectId,_that.facultyId,_that.sessionDate,_that.startTime,_that.endTime,_that.topicCovered,_that.isFinalized);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'section_id')  String sectionId, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'faculty_id')  String facultyId, @JsonKey(name: 'session_date')  DateTime sessionDate, @JsonKey(name: 'start_time')  String? startTime, @JsonKey(name: 'end_time')  String? endTime, @JsonKey(name: 'topic_covered')  String? topicCovered, @JsonKey(name: 'is_finalized')  bool isFinalized)  $default,) {final _that = this;
switch (_that) {
case _AttendanceSession():
return $default(_that.id,_that.collegeId,_that.sectionId,_that.subjectId,_that.facultyId,_that.sessionDate,_that.startTime,_that.endTime,_that.topicCovered,_that.isFinalized);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'section_id')  String sectionId, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'faculty_id')  String facultyId, @JsonKey(name: 'session_date')  DateTime sessionDate, @JsonKey(name: 'start_time')  String? startTime, @JsonKey(name: 'end_time')  String? endTime, @JsonKey(name: 'topic_covered')  String? topicCovered, @JsonKey(name: 'is_finalized')  bool isFinalized)?  $default,) {final _that = this;
switch (_that) {
case _AttendanceSession() when $default != null:
return $default(_that.id,_that.collegeId,_that.sectionId,_that.subjectId,_that.facultyId,_that.sessionDate,_that.startTime,_that.endTime,_that.topicCovered,_that.isFinalized);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttendanceSession implements AttendanceSession {
  const _AttendanceSession({required this.id, @JsonKey(name: 'college_id') required this.collegeId, @JsonKey(name: 'section_id') required this.sectionId, @JsonKey(name: 'subject_id') required this.subjectId, @JsonKey(name: 'faculty_id') required this.facultyId, @JsonKey(name: 'session_date') required this.sessionDate, @JsonKey(name: 'start_time') this.startTime, @JsonKey(name: 'end_time') this.endTime, @JsonKey(name: 'topic_covered') this.topicCovered, @JsonKey(name: 'is_finalized') this.isFinalized = false});
  factory _AttendanceSession.fromJson(Map<String, dynamic> json) => _$AttendanceSessionFromJson(json);

@override final  String id;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override@JsonKey(name: 'section_id') final  String sectionId;
@override@JsonKey(name: 'subject_id') final  String subjectId;
@override@JsonKey(name: 'faculty_id') final  String facultyId;
@override@JsonKey(name: 'session_date') final  DateTime sessionDate;
@override@JsonKey(name: 'start_time') final  String? startTime;
@override@JsonKey(name: 'end_time') final  String? endTime;
@override@JsonKey(name: 'topic_covered') final  String? topicCovered;
@override@JsonKey(name: 'is_finalized') final  bool isFinalized;

/// Create a copy of AttendanceSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceSessionCopyWith<_AttendanceSession> get copyWith => __$AttendanceSessionCopyWithImpl<_AttendanceSession>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttendanceSessionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceSession&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.facultyId, facultyId) || other.facultyId == facultyId)&&(identical(other.sessionDate, sessionDate) || other.sessionDate == sessionDate)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.topicCovered, topicCovered) || other.topicCovered == topicCovered)&&(identical(other.isFinalized, isFinalized) || other.isFinalized == isFinalized));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,sectionId,subjectId,facultyId,sessionDate,startTime,endTime,topicCovered,isFinalized);

@override
String toString() {
  return 'AttendanceSession(id: $id, collegeId: $collegeId, sectionId: $sectionId, subjectId: $subjectId, facultyId: $facultyId, sessionDate: $sessionDate, startTime: $startTime, endTime: $endTime, topicCovered: $topicCovered, isFinalized: $isFinalized)';
}


}

/// @nodoc
abstract mixin class _$AttendanceSessionCopyWith<$Res> implements $AttendanceSessionCopyWith<$Res> {
  factory _$AttendanceSessionCopyWith(_AttendanceSession value, $Res Function(_AttendanceSession) _then) = __$AttendanceSessionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId,@JsonKey(name: 'section_id') String sectionId,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'faculty_id') String facultyId,@JsonKey(name: 'session_date') DateTime sessionDate,@JsonKey(name: 'start_time') String? startTime,@JsonKey(name: 'end_time') String? endTime,@JsonKey(name: 'topic_covered') String? topicCovered,@JsonKey(name: 'is_finalized') bool isFinalized
});




}
/// @nodoc
class __$AttendanceSessionCopyWithImpl<$Res>
    implements _$AttendanceSessionCopyWith<$Res> {
  __$AttendanceSessionCopyWithImpl(this._self, this._then);

  final _AttendanceSession _self;
  final $Res Function(_AttendanceSession) _then;

/// Create a copy of AttendanceSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? collegeId = null,Object? sectionId = null,Object? subjectId = null,Object? facultyId = null,Object? sessionDate = null,Object? startTime = freezed,Object? endTime = freezed,Object? topicCovered = freezed,Object? isFinalized = null,}) {
  return _then(_AttendanceSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,sectionId: null == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,facultyId: null == facultyId ? _self.facultyId : facultyId // ignore: cast_nullable_to_non_nullable
as String,sessionDate: null == sessionDate ? _self.sessionDate : sessionDate // ignore: cast_nullable_to_non_nullable
as DateTime,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,topicCovered: freezed == topicCovered ? _self.topicCovered : topicCovered // ignore: cast_nullable_to_non_nullable
as String?,isFinalized: null == isFinalized ? _self.isFinalized : isFinalized // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$AttendanceRecord {

 String get id;@JsonKey(name: 'session_id') String get sessionId;@JsonKey(name: 'student_id') String get studentId;@JsonKey(name: 'college_id') String get collegeId; String get status; String? get remarks;@JsonKey(name: 'marked_by') String get markedBy;
/// Create a copy of AttendanceRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceRecordCopyWith<AttendanceRecord> get copyWith => _$AttendanceRecordCopyWithImpl<AttendanceRecord>(this as AttendanceRecord, _$identity);

  /// Serializes this AttendanceRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.status, status) || other.status == status)&&(identical(other.remarks, remarks) || other.remarks == remarks)&&(identical(other.markedBy, markedBy) || other.markedBy == markedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,sessionId,studentId,collegeId,status,remarks,markedBy);

@override
String toString() {
  return 'AttendanceRecord(id: $id, sessionId: $sessionId, studentId: $studentId, collegeId: $collegeId, status: $status, remarks: $remarks, markedBy: $markedBy)';
}


}

/// @nodoc
abstract mixin class $AttendanceRecordCopyWith<$Res>  {
  factory $AttendanceRecordCopyWith(AttendanceRecord value, $Res Function(AttendanceRecord) _then) = _$AttendanceRecordCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'session_id') String sessionId,@JsonKey(name: 'student_id') String studentId,@JsonKey(name: 'college_id') String collegeId, String status, String? remarks,@JsonKey(name: 'marked_by') String markedBy
});




}
/// @nodoc
class _$AttendanceRecordCopyWithImpl<$Res>
    implements $AttendanceRecordCopyWith<$Res> {
  _$AttendanceRecordCopyWithImpl(this._self, this._then);

  final AttendanceRecord _self;
  final $Res Function(AttendanceRecord) _then;

/// Create a copy of AttendanceRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sessionId = null,Object? studentId = null,Object? collegeId = null,Object? status = null,Object? remarks = freezed,Object? markedBy = null,}) {
  return _then(AttendanceRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,remarks: freezed == remarks ? _self.remarks : remarks // ignore: cast_nullable_to_non_nullable
as String?,markedBy: null == markedBy ? _self.markedBy : markedBy // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendanceRecord].
extension AttendanceRecordPatterns on AttendanceRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendanceRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendanceRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendanceRecord value)  $default,){
final _that = this;
switch (_that) {
case _AttendanceRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendanceRecord value)?  $default,){
final _that = this;
switch (_that) {
case _AttendanceRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'session_id')  String sessionId, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'college_id')  String collegeId,  String status,  String? remarks, @JsonKey(name: 'marked_by')  String markedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendanceRecord() when $default != null:
return $default(_that.id,_that.sessionId,_that.studentId,_that.collegeId,_that.status,_that.remarks,_that.markedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'session_id')  String sessionId, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'college_id')  String collegeId,  String status,  String? remarks, @JsonKey(name: 'marked_by')  String markedBy)  $default,) {final _that = this;
switch (_that) {
case _AttendanceRecord():
return $default(_that.id,_that.sessionId,_that.studentId,_that.collegeId,_that.status,_that.remarks,_that.markedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'session_id')  String sessionId, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'college_id')  String collegeId,  String status,  String? remarks, @JsonKey(name: 'marked_by')  String markedBy)?  $default,) {final _that = this;
switch (_that) {
case _AttendanceRecord() when $default != null:
return $default(_that.id,_that.sessionId,_that.studentId,_that.collegeId,_that.status,_that.remarks,_that.markedBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttendanceRecord implements AttendanceRecord {
  const _AttendanceRecord({required this.id, @JsonKey(name: 'session_id') required this.sessionId, @JsonKey(name: 'student_id') required this.studentId, @JsonKey(name: 'college_id') required this.collegeId, required this.status, this.remarks, @JsonKey(name: 'marked_by') required this.markedBy});
  factory _AttendanceRecord.fromJson(Map<String, dynamic> json) => _$AttendanceRecordFromJson(json);

@override final  String id;
@override@JsonKey(name: 'session_id') final  String sessionId;
@override@JsonKey(name: 'student_id') final  String studentId;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override final  String status;
@override final  String? remarks;
@override@JsonKey(name: 'marked_by') final  String markedBy;

/// Create a copy of AttendanceRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceRecordCopyWith<_AttendanceRecord> get copyWith => __$AttendanceRecordCopyWithImpl<_AttendanceRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttendanceRecordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.status, status) || other.status == status)&&(identical(other.remarks, remarks) || other.remarks == remarks)&&(identical(other.markedBy, markedBy) || other.markedBy == markedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,sessionId,studentId,collegeId,status,remarks,markedBy);

@override
String toString() {
  return 'AttendanceRecord(id: $id, sessionId: $sessionId, studentId: $studentId, collegeId: $collegeId, status: $status, remarks: $remarks, markedBy: $markedBy)';
}


}

/// @nodoc
abstract mixin class _$AttendanceRecordCopyWith<$Res> implements $AttendanceRecordCopyWith<$Res> {
  factory _$AttendanceRecordCopyWith(_AttendanceRecord value, $Res Function(_AttendanceRecord) _then) = __$AttendanceRecordCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'session_id') String sessionId,@JsonKey(name: 'student_id') String studentId,@JsonKey(name: 'college_id') String collegeId, String status, String? remarks,@JsonKey(name: 'marked_by') String markedBy
});




}
/// @nodoc
class __$AttendanceRecordCopyWithImpl<$Res>
    implements _$AttendanceRecordCopyWith<$Res> {
  __$AttendanceRecordCopyWithImpl(this._self, this._then);

  final _AttendanceRecord _self;
  final $Res Function(_AttendanceRecord) _then;

/// Create a copy of AttendanceRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sessionId = null,Object? studentId = null,Object? collegeId = null,Object? status = null,Object? remarks = freezed,Object? markedBy = null,}) {
  return _then(_AttendanceRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,remarks: freezed == remarks ? _self.remarks : remarks // ignore: cast_nullable_to_non_nullable
as String?,markedBy: null == markedBy ? _self.markedBy : markedBy // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StudentAttendanceItem {

 String get studentId; String get pinNumber; String get fullName; String get status; String? get remarks;
/// Create a copy of StudentAttendanceItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentAttendanceItemCopyWith<StudentAttendanceItem> get copyWith => _$StudentAttendanceItemCopyWithImpl<StudentAttendanceItem>(this as StudentAttendanceItem, _$identity);

  /// Serializes this StudentAttendanceItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentAttendanceItem&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.pinNumber, pinNumber) || other.pinNumber == pinNumber)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.status, status) || other.status == status)&&(identical(other.remarks, remarks) || other.remarks == remarks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,studentId,pinNumber,fullName,status,remarks);

@override
String toString() {
  return 'StudentAttendanceItem(studentId: $studentId, pinNumber: $pinNumber, fullName: $fullName, status: $status, remarks: $remarks)';
}


}

/// @nodoc
abstract mixin class $StudentAttendanceItemCopyWith<$Res>  {
  factory $StudentAttendanceItemCopyWith(StudentAttendanceItem value, $Res Function(StudentAttendanceItem) _then) = _$StudentAttendanceItemCopyWithImpl;
@useResult
$Res call({
 String studentId, String pinNumber, String fullName, String status, String? remarks
});




}
/// @nodoc
class _$StudentAttendanceItemCopyWithImpl<$Res>
    implements $StudentAttendanceItemCopyWith<$Res> {
  _$StudentAttendanceItemCopyWithImpl(this._self, this._then);

  final StudentAttendanceItem _self;
  final $Res Function(StudentAttendanceItem) _then;

/// Create a copy of StudentAttendanceItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? pinNumber = null,Object? fullName = null,Object? status = null,Object? remarks = freezed,}) {
  return _then(StudentAttendanceItem(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,pinNumber: null == pinNumber ? _self.pinNumber : pinNumber // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,remarks: freezed == remarks ? _self.remarks : remarks // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentAttendanceItem].
extension StudentAttendanceItemPatterns on StudentAttendanceItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentAttendanceItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentAttendanceItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentAttendanceItem value)  $default,){
final _that = this;
switch (_that) {
case _StudentAttendanceItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentAttendanceItem value)?  $default,){
final _that = this;
switch (_that) {
case _StudentAttendanceItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String studentId,  String pinNumber,  String fullName,  String status,  String? remarks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentAttendanceItem() when $default != null:
return $default(_that.studentId,_that.pinNumber,_that.fullName,_that.status,_that.remarks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String studentId,  String pinNumber,  String fullName,  String status,  String? remarks)  $default,) {final _that = this;
switch (_that) {
case _StudentAttendanceItem():
return $default(_that.studentId,_that.pinNumber,_that.fullName,_that.status,_that.remarks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String studentId,  String pinNumber,  String fullName,  String status,  String? remarks)?  $default,) {final _that = this;
switch (_that) {
case _StudentAttendanceItem() when $default != null:
return $default(_that.studentId,_that.pinNumber,_that.fullName,_that.status,_that.remarks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StudentAttendanceItem implements StudentAttendanceItem {
  const _StudentAttendanceItem({required this.studentId, required this.pinNumber, required this.fullName, this.status = 'present', this.remarks});
  factory _StudentAttendanceItem.fromJson(Map<String, dynamic> json) => _$StudentAttendanceItemFromJson(json);

@override final  String studentId;
@override final  String pinNumber;
@override final  String fullName;
@override@JsonKey() final  String status;
@override final  String? remarks;

/// Create a copy of StudentAttendanceItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentAttendanceItemCopyWith<_StudentAttendanceItem> get copyWith => __$StudentAttendanceItemCopyWithImpl<_StudentAttendanceItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StudentAttendanceItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentAttendanceItem&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.pinNumber, pinNumber) || other.pinNumber == pinNumber)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.status, status) || other.status == status)&&(identical(other.remarks, remarks) || other.remarks == remarks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,studentId,pinNumber,fullName,status,remarks);

@override
String toString() {
  return 'StudentAttendanceItem(studentId: $studentId, pinNumber: $pinNumber, fullName: $fullName, status: $status, remarks: $remarks)';
}


}

/// @nodoc
abstract mixin class _$StudentAttendanceItemCopyWith<$Res> implements $StudentAttendanceItemCopyWith<$Res> {
  factory _$StudentAttendanceItemCopyWith(_StudentAttendanceItem value, $Res Function(_StudentAttendanceItem) _then) = __$StudentAttendanceItemCopyWithImpl;
@override @useResult
$Res call({
 String studentId, String pinNumber, String fullName, String status, String? remarks
});




}
/// @nodoc
class __$StudentAttendanceItemCopyWithImpl<$Res>
    implements _$StudentAttendanceItemCopyWith<$Res> {
  __$StudentAttendanceItemCopyWithImpl(this._self, this._then);

  final _StudentAttendanceItem _self;
  final $Res Function(_StudentAttendanceItem) _then;

/// Create a copy of StudentAttendanceItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? pinNumber = null,Object? fullName = null,Object? status = null,Object? remarks = freezed,}) {
  return _then(_StudentAttendanceItem(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,pinNumber: null == pinNumber ? _self.pinNumber : pinNumber // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,remarks: freezed == remarks ? _self.remarks : remarks // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
