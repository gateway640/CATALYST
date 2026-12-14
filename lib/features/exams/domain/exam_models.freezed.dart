// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'exam_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExamItem {

 String get id;@JsonKey(name: 'school_id') String get schoolId;@JsonKey(name: 'academic_year_id') String get academicYearId;@JsonKey(name: 'term_id') String get termId; String get name;@JsonKey(name: 'exam_type') String get examType;@JsonKey(name: 'start_date') DateTime get startDate;@JsonKey(name: 'end_date') DateTime get endDate;@JsonKey(name: 'is_published') bool get isPublished; String get status;
/// Create a copy of ExamItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExamItemCopyWith<ExamItem> get copyWith => _$ExamItemCopyWithImpl<ExamItem>(this as ExamItem, _$identity);

  /// Serializes this ExamItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExamItem&&(identical(other.id, id) || other.id == id)&&(identical(other.schoolId, schoolId) || other.schoolId == schoolId)&&(identical(other.academicYearId, academicYearId) || other.academicYearId == academicYearId)&&(identical(other.termId, termId) || other.termId == termId)&&(identical(other.name, name) || other.name == name)&&(identical(other.examType, examType) || other.examType == examType)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,schoolId,academicYearId,termId,name,examType,startDate,endDate,isPublished,status);

@override
String toString() {
  return 'ExamItem(id: $id, schoolId: $schoolId, academicYearId: $academicYearId, termId: $termId, name: $name, examType: $examType, startDate: $startDate, endDate: $endDate, isPublished: $isPublished, status: $status)';
}


}

/// @nodoc
abstract mixin class $ExamItemCopyWith<$Res>  {
  factory $ExamItemCopyWith(ExamItem value, $Res Function(ExamItem) _then) = _$ExamItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'school_id') String schoolId,@JsonKey(name: 'academic_year_id') String academicYearId,@JsonKey(name: 'term_id') String termId, String name,@JsonKey(name: 'exam_type') String examType,@JsonKey(name: 'start_date') DateTime startDate,@JsonKey(name: 'end_date') DateTime endDate,@JsonKey(name: 'is_published') bool isPublished, String status
});




}
/// @nodoc
class _$ExamItemCopyWithImpl<$Res>
    implements $ExamItemCopyWith<$Res> {
  _$ExamItemCopyWithImpl(this._self, this._then);

  final ExamItem _self;
  final $Res Function(ExamItem) _then;

/// Create a copy of ExamItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? schoolId = null,Object? academicYearId = null,Object? termId = null,Object? name = null,Object? examType = null,Object? startDate = null,Object? endDate = null,Object? isPublished = null,Object? status = null,}) {
  return _then(ExamItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,schoolId: null == schoolId ? _self.schoolId : schoolId // ignore: cast_nullable_to_non_nullable
as String,academicYearId: null == academicYearId ? _self.academicYearId : academicYearId // ignore: cast_nullable_to_non_nullable
as String,termId: null == termId ? _self.termId : termId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,examType: null == examType ? _self.examType : examType // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ExamItem].
extension ExamItemPatterns on ExamItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExamItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExamItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExamItem value)  $default,){
final _that = this;
switch (_that) {
case _ExamItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExamItem value)?  $default,){
final _that = this;
switch (_that) {
case _ExamItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'school_id')  String schoolId, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'term_id')  String termId,  String name, @JsonKey(name: 'exam_type')  String examType, @JsonKey(name: 'start_date')  DateTime startDate, @JsonKey(name: 'end_date')  DateTime endDate, @JsonKey(name: 'is_published')  bool isPublished,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExamItem() when $default != null:
return $default(_that.id,_that.schoolId,_that.academicYearId,_that.termId,_that.name,_that.examType,_that.startDate,_that.endDate,_that.isPublished,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'school_id')  String schoolId, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'term_id')  String termId,  String name, @JsonKey(name: 'exam_type')  String examType, @JsonKey(name: 'start_date')  DateTime startDate, @JsonKey(name: 'end_date')  DateTime endDate, @JsonKey(name: 'is_published')  bool isPublished,  String status)  $default,) {final _that = this;
switch (_that) {
case _ExamItem():
return $default(_that.id,_that.schoolId,_that.academicYearId,_that.termId,_that.name,_that.examType,_that.startDate,_that.endDate,_that.isPublished,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'school_id')  String schoolId, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'term_id')  String termId,  String name, @JsonKey(name: 'exam_type')  String examType, @JsonKey(name: 'start_date')  DateTime startDate, @JsonKey(name: 'end_date')  DateTime endDate, @JsonKey(name: 'is_published')  bool isPublished,  String status)?  $default,) {final _that = this;
switch (_that) {
case _ExamItem() when $default != null:
return $default(_that.id,_that.schoolId,_that.academicYearId,_that.termId,_that.name,_that.examType,_that.startDate,_that.endDate,_that.isPublished,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExamItem implements ExamItem {
  const _ExamItem({required this.id, @JsonKey(name: 'school_id') required this.schoolId, @JsonKey(name: 'academic_year_id') required this.academicYearId, @JsonKey(name: 'term_id') required this.termId, required this.name, @JsonKey(name: 'exam_type') this.examType = 'internal', @JsonKey(name: 'start_date') required this.startDate, @JsonKey(name: 'end_date') required this.endDate, @JsonKey(name: 'is_published') this.isPublished = false, this.status = 'scheduled'});
  factory _ExamItem.fromJson(Map<String, dynamic> json) => _$ExamItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'school_id') final  String schoolId;
@override@JsonKey(name: 'academic_year_id') final  String academicYearId;
@override@JsonKey(name: 'term_id') final  String termId;
@override final  String name;
@override@JsonKey(name: 'exam_type') final  String examType;
@override@JsonKey(name: 'start_date') final  DateTime startDate;
@override@JsonKey(name: 'end_date') final  DateTime endDate;
@override@JsonKey(name: 'is_published') final  bool isPublished;
@override@JsonKey() final  String status;

/// Create a copy of ExamItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExamItemCopyWith<_ExamItem> get copyWith => __$ExamItemCopyWithImpl<_ExamItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExamItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExamItem&&(identical(other.id, id) || other.id == id)&&(identical(other.schoolId, schoolId) || other.schoolId == schoolId)&&(identical(other.academicYearId, academicYearId) || other.academicYearId == academicYearId)&&(identical(other.termId, termId) || other.termId == termId)&&(identical(other.name, name) || other.name == name)&&(identical(other.examType, examType) || other.examType == examType)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,schoolId,academicYearId,termId,name,examType,startDate,endDate,isPublished,status);

@override
String toString() {
  return 'ExamItem(id: $id, schoolId: $schoolId, academicYearId: $academicYearId, termId: $termId, name: $name, examType: $examType, startDate: $startDate, endDate: $endDate, isPublished: $isPublished, status: $status)';
}


}

/// @nodoc
abstract mixin class _$ExamItemCopyWith<$Res> implements $ExamItemCopyWith<$Res> {
  factory _$ExamItemCopyWith(_ExamItem value, $Res Function(_ExamItem) _then) = __$ExamItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'school_id') String schoolId,@JsonKey(name: 'academic_year_id') String academicYearId,@JsonKey(name: 'term_id') String termId, String name,@JsonKey(name: 'exam_type') String examType,@JsonKey(name: 'start_date') DateTime startDate,@JsonKey(name: 'end_date') DateTime endDate,@JsonKey(name: 'is_published') bool isPublished, String status
});




}
/// @nodoc
class __$ExamItemCopyWithImpl<$Res>
    implements _$ExamItemCopyWith<$Res> {
  __$ExamItemCopyWithImpl(this._self, this._then);

  final _ExamItem _self;
  final $Res Function(_ExamItem) _then;

/// Create a copy of ExamItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? schoolId = null,Object? academicYearId = null,Object? termId = null,Object? name = null,Object? examType = null,Object? startDate = null,Object? endDate = null,Object? isPublished = null,Object? status = null,}) {
  return _then(_ExamItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,schoolId: null == schoolId ? _self.schoolId : schoolId // ignore: cast_nullable_to_non_nullable
as String,academicYearId: null == academicYearId ? _self.academicYearId : academicYearId // ignore: cast_nullable_to_non_nullable
as String,termId: null == termId ? _self.termId : termId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,examType: null == examType ? _self.examType : examType // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ExamSubjectItem {

 String get id;@JsonKey(name: 'exam_id') String get examId;@JsonKey(name: 'subject_id') String get subjectId;@JsonKey(name: 'section_id') String get sectionId;@JsonKey(name: 'exam_date') DateTime get examDate;@JsonKey(name: 'max_marks') double get maxMarks;@JsonKey(name: 'pass_marks') double get passMarks; Map<String, dynamic>? get subjects; Map<String, dynamic>? get sections;
/// Create a copy of ExamSubjectItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExamSubjectItemCopyWith<ExamSubjectItem> get copyWith => _$ExamSubjectItemCopyWithImpl<ExamSubjectItem>(this as ExamSubjectItem, _$identity);

  /// Serializes this ExamSubjectItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExamSubjectItem&&(identical(other.id, id) || other.id == id)&&(identical(other.examId, examId) || other.examId == examId)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.examDate, examDate) || other.examDate == examDate)&&(identical(other.maxMarks, maxMarks) || other.maxMarks == maxMarks)&&(identical(other.passMarks, passMarks) || other.passMarks == passMarks)&&const DeepCollectionEquality().equals(other.subjects, subjects)&&const DeepCollectionEquality().equals(other.sections, sections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,examId,subjectId,sectionId,examDate,maxMarks,passMarks,const DeepCollectionEquality().hash(subjects),const DeepCollectionEquality().hash(sections));

@override
String toString() {
  return 'ExamSubjectItem(id: $id, examId: $examId, subjectId: $subjectId, sectionId: $sectionId, examDate: $examDate, maxMarks: $maxMarks, passMarks: $passMarks, subjects: $subjects, sections: $sections)';
}


}

/// @nodoc
abstract mixin class $ExamSubjectItemCopyWith<$Res>  {
  factory $ExamSubjectItemCopyWith(ExamSubjectItem value, $Res Function(ExamSubjectItem) _then) = _$ExamSubjectItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'exam_id') String examId,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'section_id') String sectionId,@JsonKey(name: 'exam_date') DateTime examDate,@JsonKey(name: 'max_marks') double maxMarks,@JsonKey(name: 'pass_marks') double passMarks, Map<String, dynamic>? subjects, Map<String, dynamic>? sections
});




}
/// @nodoc
class _$ExamSubjectItemCopyWithImpl<$Res>
    implements $ExamSubjectItemCopyWith<$Res> {
  _$ExamSubjectItemCopyWithImpl(this._self, this._then);

  final ExamSubjectItem _self;
  final $Res Function(ExamSubjectItem) _then;

/// Create a copy of ExamSubjectItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? examId = null,Object? subjectId = null,Object? sectionId = null,Object? examDate = null,Object? maxMarks = null,Object? passMarks = null,Object? subjects = freezed,Object? sections = freezed,}) {
  return _then(ExamSubjectItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,examId: null == examId ? _self.examId : examId // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,sectionId: null == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as String,examDate: null == examDate ? _self.examDate : examDate // ignore: cast_nullable_to_non_nullable
as DateTime,maxMarks: null == maxMarks ? _self.maxMarks : maxMarks // ignore: cast_nullable_to_non_nullable
as double,passMarks: null == passMarks ? _self.passMarks : passMarks // ignore: cast_nullable_to_non_nullable
as double,subjects: freezed == subjects ? _self.subjects : subjects // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,sections: freezed == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExamSubjectItem].
extension ExamSubjectItemPatterns on ExamSubjectItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExamSubjectItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExamSubjectItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExamSubjectItem value)  $default,){
final _that = this;
switch (_that) {
case _ExamSubjectItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExamSubjectItem value)?  $default,){
final _that = this;
switch (_that) {
case _ExamSubjectItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'exam_id')  String examId, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'section_id')  String sectionId, @JsonKey(name: 'exam_date')  DateTime examDate, @JsonKey(name: 'max_marks')  double maxMarks, @JsonKey(name: 'pass_marks')  double passMarks,  Map<String, dynamic>? subjects,  Map<String, dynamic>? sections)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExamSubjectItem() when $default != null:
return $default(_that.id,_that.examId,_that.subjectId,_that.sectionId,_that.examDate,_that.maxMarks,_that.passMarks,_that.subjects,_that.sections);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'exam_id')  String examId, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'section_id')  String sectionId, @JsonKey(name: 'exam_date')  DateTime examDate, @JsonKey(name: 'max_marks')  double maxMarks, @JsonKey(name: 'pass_marks')  double passMarks,  Map<String, dynamic>? subjects,  Map<String, dynamic>? sections)  $default,) {final _that = this;
switch (_that) {
case _ExamSubjectItem():
return $default(_that.id,_that.examId,_that.subjectId,_that.sectionId,_that.examDate,_that.maxMarks,_that.passMarks,_that.subjects,_that.sections);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'exam_id')  String examId, @JsonKey(name: 'subject_id')  String subjectId, @JsonKey(name: 'section_id')  String sectionId, @JsonKey(name: 'exam_date')  DateTime examDate, @JsonKey(name: 'max_marks')  double maxMarks, @JsonKey(name: 'pass_marks')  double passMarks,  Map<String, dynamic>? subjects,  Map<String, dynamic>? sections)?  $default,) {final _that = this;
switch (_that) {
case _ExamSubjectItem() when $default != null:
return $default(_that.id,_that.examId,_that.subjectId,_that.sectionId,_that.examDate,_that.maxMarks,_that.passMarks,_that.subjects,_that.sections);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExamSubjectItem implements ExamSubjectItem {
  const _ExamSubjectItem({required this.id, @JsonKey(name: 'exam_id') required this.examId, @JsonKey(name: 'subject_id') required this.subjectId, @JsonKey(name: 'section_id') required this.sectionId, @JsonKey(name: 'exam_date') required this.examDate, @JsonKey(name: 'max_marks') this.maxMarks = 100.0, @JsonKey(name: 'pass_marks') this.passMarks = 35.0,  Map<String, dynamic>? subjects,  Map<String, dynamic>? sections}): _subjects = subjects,_sections = sections;
  factory _ExamSubjectItem.fromJson(Map<String, dynamic> json) => _$ExamSubjectItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'exam_id') final  String examId;
@override@JsonKey(name: 'subject_id') final  String subjectId;
@override@JsonKey(name: 'section_id') final  String sectionId;
@override@JsonKey(name: 'exam_date') final  DateTime examDate;
@override@JsonKey(name: 'max_marks') final  double maxMarks;
@override@JsonKey(name: 'pass_marks') final  double passMarks;
 final  Map<String, dynamic>? _subjects;
@override Map<String, dynamic>? get subjects {
  final value = _subjects;
  if (value == null) return null;
  if (_subjects is EqualUnmodifiableMapView) return _subjects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _sections;
@override Map<String, dynamic>? get sections {
  final value = _sections;
  if (value == null) return null;
  if (_sections is EqualUnmodifiableMapView) return _sections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of ExamSubjectItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExamSubjectItemCopyWith<_ExamSubjectItem> get copyWith => __$ExamSubjectItemCopyWithImpl<_ExamSubjectItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExamSubjectItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExamSubjectItem&&(identical(other.id, id) || other.id == id)&&(identical(other.examId, examId) || other.examId == examId)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.examDate, examDate) || other.examDate == examDate)&&(identical(other.maxMarks, maxMarks) || other.maxMarks == maxMarks)&&(identical(other.passMarks, passMarks) || other.passMarks == passMarks)&&const DeepCollectionEquality().equals(other._subjects, _subjects)&&const DeepCollectionEquality().equals(other._sections, _sections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,examId,subjectId,sectionId,examDate,maxMarks,passMarks,const DeepCollectionEquality().hash(_subjects),const DeepCollectionEquality().hash(_sections));

@override
String toString() {
  return 'ExamSubjectItem(id: $id, examId: $examId, subjectId: $subjectId, sectionId: $sectionId, examDate: $examDate, maxMarks: $maxMarks, passMarks: $passMarks, subjects: $subjects, sections: $sections)';
}


}

/// @nodoc
abstract mixin class _$ExamSubjectItemCopyWith<$Res> implements $ExamSubjectItemCopyWith<$Res> {
  factory _$ExamSubjectItemCopyWith(_ExamSubjectItem value, $Res Function(_ExamSubjectItem) _then) = __$ExamSubjectItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'exam_id') String examId,@JsonKey(name: 'subject_id') String subjectId,@JsonKey(name: 'section_id') String sectionId,@JsonKey(name: 'exam_date') DateTime examDate,@JsonKey(name: 'max_marks') double maxMarks,@JsonKey(name: 'pass_marks') double passMarks, Map<String, dynamic>? subjects, Map<String, dynamic>? sections
});




}
/// @nodoc
class __$ExamSubjectItemCopyWithImpl<$Res>
    implements _$ExamSubjectItemCopyWith<$Res> {
  __$ExamSubjectItemCopyWithImpl(this._self, this._then);

  final _ExamSubjectItem _self;
  final $Res Function(_ExamSubjectItem) _then;

/// Create a copy of ExamSubjectItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? examId = null,Object? subjectId = null,Object? sectionId = null,Object? examDate = null,Object? maxMarks = null,Object? passMarks = null,Object? subjects = freezed,Object? sections = freezed,}) {
  return _then(_ExamSubjectItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,examId: null == examId ? _self.examId : examId // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,sectionId: null == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as String,examDate: null == examDate ? _self.examDate : examDate // ignore: cast_nullable_to_non_nullable
as DateTime,maxMarks: null == maxMarks ? _self.maxMarks : maxMarks // ignore: cast_nullable_to_non_nullable
as double,passMarks: null == passMarks ? _self.passMarks : passMarks // ignore: cast_nullable_to_non_nullable
as double,subjects: freezed == subjects ? _self._subjects : subjects // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,sections: freezed == sections ? _self._sections : sections // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}


/// @nodoc
mixin _$ExamMarkEntry {

 String get studentId; String get pinNumber; String get fullName; double? get marksObtained; bool get isAbsent; String? get grade; String? get remarks;
/// Create a copy of ExamMarkEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExamMarkEntryCopyWith<ExamMarkEntry> get copyWith => _$ExamMarkEntryCopyWithImpl<ExamMarkEntry>(this as ExamMarkEntry, _$identity);

  /// Serializes this ExamMarkEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExamMarkEntry&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.pinNumber, pinNumber) || other.pinNumber == pinNumber)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.marksObtained, marksObtained) || other.marksObtained == marksObtained)&&(identical(other.isAbsent, isAbsent) || other.isAbsent == isAbsent)&&(identical(other.grade, grade) || other.grade == grade)&&(identical(other.remarks, remarks) || other.remarks == remarks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,studentId,pinNumber,fullName,marksObtained,isAbsent,grade,remarks);

@override
String toString() {
  return 'ExamMarkEntry(studentId: $studentId, pinNumber: $pinNumber, fullName: $fullName, marksObtained: $marksObtained, isAbsent: $isAbsent, grade: $grade, remarks: $remarks)';
}


}

/// @nodoc
abstract mixin class $ExamMarkEntryCopyWith<$Res>  {
  factory $ExamMarkEntryCopyWith(ExamMarkEntry value, $Res Function(ExamMarkEntry) _then) = _$ExamMarkEntryCopyWithImpl;
@useResult
$Res call({
 String studentId, String pinNumber, String fullName, double? marksObtained, bool isAbsent, String? grade, String? remarks
});




}
/// @nodoc
class _$ExamMarkEntryCopyWithImpl<$Res>
    implements $ExamMarkEntryCopyWith<$Res> {
  _$ExamMarkEntryCopyWithImpl(this._self, this._then);

  final ExamMarkEntry _self;
  final $Res Function(ExamMarkEntry) _then;

/// Create a copy of ExamMarkEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? pinNumber = null,Object? fullName = null,Object? marksObtained = freezed,Object? isAbsent = null,Object? grade = freezed,Object? remarks = freezed,}) {
  return _then(ExamMarkEntry(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,pinNumber: null == pinNumber ? _self.pinNumber : pinNumber // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,marksObtained: freezed == marksObtained ? _self.marksObtained : marksObtained // ignore: cast_nullable_to_non_nullable
as double?,isAbsent: null == isAbsent ? _self.isAbsent : isAbsent // ignore: cast_nullable_to_non_nullable
as bool,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as String?,remarks: freezed == remarks ? _self.remarks : remarks // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExamMarkEntry].
extension ExamMarkEntryPatterns on ExamMarkEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExamMarkEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExamMarkEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExamMarkEntry value)  $default,){
final _that = this;
switch (_that) {
case _ExamMarkEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExamMarkEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ExamMarkEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String studentId,  String pinNumber,  String fullName,  double? marksObtained,  bool isAbsent,  String? grade,  String? remarks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExamMarkEntry() when $default != null:
return $default(_that.studentId,_that.pinNumber,_that.fullName,_that.marksObtained,_that.isAbsent,_that.grade,_that.remarks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String studentId,  String pinNumber,  String fullName,  double? marksObtained,  bool isAbsent,  String? grade,  String? remarks)  $default,) {final _that = this;
switch (_that) {
case _ExamMarkEntry():
return $default(_that.studentId,_that.pinNumber,_that.fullName,_that.marksObtained,_that.isAbsent,_that.grade,_that.remarks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String studentId,  String pinNumber,  String fullName,  double? marksObtained,  bool isAbsent,  String? grade,  String? remarks)?  $default,) {final _that = this;
switch (_that) {
case _ExamMarkEntry() when $default != null:
return $default(_that.studentId,_that.pinNumber,_that.fullName,_that.marksObtained,_that.isAbsent,_that.grade,_that.remarks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExamMarkEntry implements ExamMarkEntry {
  const _ExamMarkEntry({required this.studentId, required this.pinNumber, required this.fullName, this.marksObtained, this.isAbsent = false, this.grade, this.remarks});
  factory _ExamMarkEntry.fromJson(Map<String, dynamic> json) => _$ExamMarkEntryFromJson(json);

@override final  String studentId;
@override final  String pinNumber;
@override final  String fullName;
@override final  double? marksObtained;
@override@JsonKey() final  bool isAbsent;
@override final  String? grade;
@override final  String? remarks;

/// Create a copy of ExamMarkEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExamMarkEntryCopyWith<_ExamMarkEntry> get copyWith => __$ExamMarkEntryCopyWithImpl<_ExamMarkEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExamMarkEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExamMarkEntry&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.pinNumber, pinNumber) || other.pinNumber == pinNumber)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.marksObtained, marksObtained) || other.marksObtained == marksObtained)&&(identical(other.isAbsent, isAbsent) || other.isAbsent == isAbsent)&&(identical(other.grade, grade) || other.grade == grade)&&(identical(other.remarks, remarks) || other.remarks == remarks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,studentId,pinNumber,fullName,marksObtained,isAbsent,grade,remarks);

@override
String toString() {
  return 'ExamMarkEntry(studentId: $studentId, pinNumber: $pinNumber, fullName: $fullName, marksObtained: $marksObtained, isAbsent: $isAbsent, grade: $grade, remarks: $remarks)';
}


}

/// @nodoc
abstract mixin class _$ExamMarkEntryCopyWith<$Res> implements $ExamMarkEntryCopyWith<$Res> {
  factory _$ExamMarkEntryCopyWith(_ExamMarkEntry value, $Res Function(_ExamMarkEntry) _then) = __$ExamMarkEntryCopyWithImpl;
@override @useResult
$Res call({
 String studentId, String pinNumber, String fullName, double? marksObtained, bool isAbsent, String? grade, String? remarks
});




}
/// @nodoc
class __$ExamMarkEntryCopyWithImpl<$Res>
    implements _$ExamMarkEntryCopyWith<$Res> {
  __$ExamMarkEntryCopyWithImpl(this._self, this._then);

  final _ExamMarkEntry _self;
  final $Res Function(_ExamMarkEntry) _then;

/// Create a copy of ExamMarkEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? pinNumber = null,Object? fullName = null,Object? marksObtained = freezed,Object? isAbsent = null,Object? grade = freezed,Object? remarks = freezed,}) {
  return _then(_ExamMarkEntry(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,pinNumber: null == pinNumber ? _self.pinNumber : pinNumber // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,marksObtained: freezed == marksObtained ? _self.marksObtained : marksObtained // ignore: cast_nullable_to_non_nullable
as double?,isAbsent: null == isAbsent ? _self.isAbsent : isAbsent // ignore: cast_nullable_to_non_nullable
as bool,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as String?,remarks: freezed == remarks ? _self.remarks : remarks // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AiStudySession {

 String get id;@JsonKey(name: 'student_id') String get studentId;@JsonKey(name: 'subject_id') String get subjectId; String get prompt;@JsonKey(name: 'response_markdown') String get responseMarkdown;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of AiStudySession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiStudySessionCopyWith<AiStudySession> get copyWith => _$AiStudySessionCopyWithImpl<AiStudySession>(this as AiStudySession, _$identity);

  /// Serializes this AiStudySession to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiStudySession&&(identical(other.id, id) || other.id == id)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.responseMarkdown, responseMarkdown) || other.responseMarkdown == responseMarkdown)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,studentId,subjectId,prompt,responseMarkdown,createdAt);

@override
String toString() {
  return 'AiStudySession(id: $id, studentId: $studentId, subjectId: $subjectId, prompt: $prompt, responseMarkdown: $responseMarkdown, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $AiStudySessionCopyWith<$Res>  {
  factory $AiStudySessionCopyWith(AiStudySession value, $Res Function(AiStudySession) _then) = _$AiStudySessionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'student_id') String studentId,@JsonKey(name: 'subject_id') String subjectId, String prompt,@JsonKey(name: 'response_markdown') String responseMarkdown,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$AiStudySessionCopyWithImpl<$Res>
    implements $AiStudySessionCopyWith<$Res> {
  _$AiStudySessionCopyWithImpl(this._self, this._then);

  final AiStudySession _self;
  final $Res Function(AiStudySession) _then;

/// Create a copy of AiStudySession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? studentId = null,Object? subjectId = null,Object? prompt = null,Object? responseMarkdown = null,Object? createdAt = null,}) {
  return _then(AiStudySession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,responseMarkdown: null == responseMarkdown ? _self.responseMarkdown : responseMarkdown // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AiStudySession].
extension AiStudySessionPatterns on AiStudySession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiStudySession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiStudySession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiStudySession value)  $default,){
final _that = this;
switch (_that) {
case _AiStudySession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiStudySession value)?  $default,){
final _that = this;
switch (_that) {
case _AiStudySession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'subject_id')  String subjectId,  String prompt, @JsonKey(name: 'response_markdown')  String responseMarkdown, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiStudySession() when $default != null:
return $default(_that.id,_that.studentId,_that.subjectId,_that.prompt,_that.responseMarkdown,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'subject_id')  String subjectId,  String prompt, @JsonKey(name: 'response_markdown')  String responseMarkdown, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _AiStudySession():
return $default(_that.id,_that.studentId,_that.subjectId,_that.prompt,_that.responseMarkdown,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'subject_id')  String subjectId,  String prompt, @JsonKey(name: 'response_markdown')  String responseMarkdown, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AiStudySession() when $default != null:
return $default(_that.id,_that.studentId,_that.subjectId,_that.prompt,_that.responseMarkdown,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiStudySession implements AiStudySession {
  const _AiStudySession({required this.id, @JsonKey(name: 'student_id') required this.studentId, @JsonKey(name: 'subject_id') required this.subjectId, required this.prompt, @JsonKey(name: 'response_markdown') required this.responseMarkdown, @JsonKey(name: 'created_at') required this.createdAt});
  factory _AiStudySession.fromJson(Map<String, dynamic> json) => _$AiStudySessionFromJson(json);

@override final  String id;
@override@JsonKey(name: 'student_id') final  String studentId;
@override@JsonKey(name: 'subject_id') final  String subjectId;
@override final  String prompt;
@override@JsonKey(name: 'response_markdown') final  String responseMarkdown;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of AiStudySession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiStudySessionCopyWith<_AiStudySession> get copyWith => __$AiStudySessionCopyWithImpl<_AiStudySession>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiStudySessionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiStudySession&&(identical(other.id, id) || other.id == id)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.subjectId, subjectId) || other.subjectId == subjectId)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.responseMarkdown, responseMarkdown) || other.responseMarkdown == responseMarkdown)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,studentId,subjectId,prompt,responseMarkdown,createdAt);

@override
String toString() {
  return 'AiStudySession(id: $id, studentId: $studentId, subjectId: $subjectId, prompt: $prompt, responseMarkdown: $responseMarkdown, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AiStudySessionCopyWith<$Res> implements $AiStudySessionCopyWith<$Res> {
  factory _$AiStudySessionCopyWith(_AiStudySession value, $Res Function(_AiStudySession) _then) = __$AiStudySessionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'student_id') String studentId,@JsonKey(name: 'subject_id') String subjectId, String prompt,@JsonKey(name: 'response_markdown') String responseMarkdown,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$AiStudySessionCopyWithImpl<$Res>
    implements _$AiStudySessionCopyWith<$Res> {
  __$AiStudySessionCopyWithImpl(this._self, this._then);

  final _AiStudySession _self;
  final $Res Function(_AiStudySession) _then;

/// Create a copy of AiStudySession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? studentId = null,Object? subjectId = null,Object? prompt = null,Object? responseMarkdown = null,Object? createdAt = null,}) {
  return _then(_AiStudySession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,subjectId: null == subjectId ? _self.subjectId : subjectId // ignore: cast_nullable_to_non_nullable
as String,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,responseMarkdown: null == responseMarkdown ? _self.responseMarkdown : responseMarkdown // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
