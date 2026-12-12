// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'academic_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AcademicYear {

 String get id;@JsonKey(name: 'college_id') String get collegeId; String get name;@JsonKey(name: 'start_date') DateTime get startDate;@JsonKey(name: 'end_date') DateTime get endDate;@JsonKey(name: 'is_current') bool get isCurrent;@JsonKey(name: 'is_archived') bool get isArchived;
/// Create a copy of AcademicYear
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AcademicYearCopyWith<AcademicYear> get copyWith => _$AcademicYearCopyWithImpl<AcademicYear>(this as AcademicYear, _$identity);

  /// Serializes this AcademicYear to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AcademicYear&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.isCurrent, isCurrent) || other.isCurrent == isCurrent)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,name,startDate,endDate,isCurrent,isArchived);

@override
String toString() {
  return 'AcademicYear(id: $id, collegeId: $collegeId, name: $name, startDate: $startDate, endDate: $endDate, isCurrent: $isCurrent, isArchived: $isArchived)';
}


}

/// @nodoc
abstract mixin class $AcademicYearCopyWith<$Res>  {
  factory $AcademicYearCopyWith(AcademicYear value, $Res Function(AcademicYear) _then) = _$AcademicYearCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId, String name,@JsonKey(name: 'start_date') DateTime startDate,@JsonKey(name: 'end_date') DateTime endDate,@JsonKey(name: 'is_current') bool isCurrent,@JsonKey(name: 'is_archived') bool isArchived
});




}
/// @nodoc
class _$AcademicYearCopyWithImpl<$Res>
    implements $AcademicYearCopyWith<$Res> {
  _$AcademicYearCopyWithImpl(this._self, this._then);

  final AcademicYear _self;
  final $Res Function(AcademicYear) _then;

/// Create a copy of AcademicYear
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? collegeId = null,Object? name = null,Object? startDate = null,Object? endDate = null,Object? isCurrent = null,Object? isArchived = null,}) {
  return _then(AcademicYear(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,isCurrent: null == isCurrent ? _self.isCurrent : isCurrent // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AcademicYear].
extension AcademicYearPatterns on AcademicYear {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AcademicYear value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AcademicYear() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AcademicYear value)  $default,){
final _that = this;
switch (_that) {
case _AcademicYear():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AcademicYear value)?  $default,){
final _that = this;
switch (_that) {
case _AcademicYear() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId,  String name, @JsonKey(name: 'start_date')  DateTime startDate, @JsonKey(name: 'end_date')  DateTime endDate, @JsonKey(name: 'is_current')  bool isCurrent, @JsonKey(name: 'is_archived')  bool isArchived)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AcademicYear() when $default != null:
return $default(_that.id,_that.collegeId,_that.name,_that.startDate,_that.endDate,_that.isCurrent,_that.isArchived);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId,  String name, @JsonKey(name: 'start_date')  DateTime startDate, @JsonKey(name: 'end_date')  DateTime endDate, @JsonKey(name: 'is_current')  bool isCurrent, @JsonKey(name: 'is_archived')  bool isArchived)  $default,) {final _that = this;
switch (_that) {
case _AcademicYear():
return $default(_that.id,_that.collegeId,_that.name,_that.startDate,_that.endDate,_that.isCurrent,_that.isArchived);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'college_id')  String collegeId,  String name, @JsonKey(name: 'start_date')  DateTime startDate, @JsonKey(name: 'end_date')  DateTime endDate, @JsonKey(name: 'is_current')  bool isCurrent, @JsonKey(name: 'is_archived')  bool isArchived)?  $default,) {final _that = this;
switch (_that) {
case _AcademicYear() when $default != null:
return $default(_that.id,_that.collegeId,_that.name,_that.startDate,_that.endDate,_that.isCurrent,_that.isArchived);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AcademicYear implements AcademicYear {
  const _AcademicYear({required this.id, @JsonKey(name: 'college_id') required this.collegeId, required this.name, @JsonKey(name: 'start_date') required this.startDate, @JsonKey(name: 'end_date') required this.endDate, @JsonKey(name: 'is_current') this.isCurrent = false, @JsonKey(name: 'is_archived') this.isArchived = false});
  factory _AcademicYear.fromJson(Map<String, dynamic> json) => _$AcademicYearFromJson(json);

@override final  String id;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override final  String name;
@override@JsonKey(name: 'start_date') final  DateTime startDate;
@override@JsonKey(name: 'end_date') final  DateTime endDate;
@override@JsonKey(name: 'is_current') final  bool isCurrent;
@override@JsonKey(name: 'is_archived') final  bool isArchived;

/// Create a copy of AcademicYear
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AcademicYearCopyWith<_AcademicYear> get copyWith => __$AcademicYearCopyWithImpl<_AcademicYear>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AcademicYearToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AcademicYear&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.isCurrent, isCurrent) || other.isCurrent == isCurrent)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,name,startDate,endDate,isCurrent,isArchived);

@override
String toString() {
  return 'AcademicYear(id: $id, collegeId: $collegeId, name: $name, startDate: $startDate, endDate: $endDate, isCurrent: $isCurrent, isArchived: $isArchived)';
}


}

/// @nodoc
abstract mixin class _$AcademicYearCopyWith<$Res> implements $AcademicYearCopyWith<$Res> {
  factory _$AcademicYearCopyWith(_AcademicYear value, $Res Function(_AcademicYear) _then) = __$AcademicYearCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId, String name,@JsonKey(name: 'start_date') DateTime startDate,@JsonKey(name: 'end_date') DateTime endDate,@JsonKey(name: 'is_current') bool isCurrent,@JsonKey(name: 'is_archived') bool isArchived
});




}
/// @nodoc
class __$AcademicYearCopyWithImpl<$Res>
    implements _$AcademicYearCopyWith<$Res> {
  __$AcademicYearCopyWithImpl(this._self, this._then);

  final _AcademicYear _self;
  final $Res Function(_AcademicYear) _then;

/// Create a copy of AcademicYear
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? collegeId = null,Object? name = null,Object? startDate = null,Object? endDate = null,Object? isCurrent = null,Object? isArchived = null,}) {
  return _then(_AcademicYear(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,isCurrent: null == isCurrent ? _self.isCurrent : isCurrent // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Term {

 String get id;@JsonKey(name: 'academic_year_id') String get academicYearId;@JsonKey(name: 'college_id') String get collegeId; String get name;@JsonKey(name: 'term_number') int get termNumber;@JsonKey(name: 'start_date') DateTime get startDate;@JsonKey(name: 'end_date') DateTime get endDate;@JsonKey(name: 'is_current') bool get isCurrent;
/// Create a copy of Term
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TermCopyWith<Term> get copyWith => _$TermCopyWithImpl<Term>(this as Term, _$identity);

  /// Serializes this Term to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Term&&(identical(other.id, id) || other.id == id)&&(identical(other.academicYearId, academicYearId) || other.academicYearId == academicYearId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.termNumber, termNumber) || other.termNumber == termNumber)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.isCurrent, isCurrent) || other.isCurrent == isCurrent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,academicYearId,collegeId,name,termNumber,startDate,endDate,isCurrent);

@override
String toString() {
  return 'Term(id: $id, academicYearId: $academicYearId, collegeId: $collegeId, name: $name, termNumber: $termNumber, startDate: $startDate, endDate: $endDate, isCurrent: $isCurrent)';
}


}

/// @nodoc
abstract mixin class $TermCopyWith<$Res>  {
  factory $TermCopyWith(Term value, $Res Function(Term) _then) = _$TermCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'academic_year_id') String academicYearId,@JsonKey(name: 'college_id') String collegeId, String name,@JsonKey(name: 'term_number') int termNumber,@JsonKey(name: 'start_date') DateTime startDate,@JsonKey(name: 'end_date') DateTime endDate,@JsonKey(name: 'is_current') bool isCurrent
});




}
/// @nodoc
class _$TermCopyWithImpl<$Res>
    implements $TermCopyWith<$Res> {
  _$TermCopyWithImpl(this._self, this._then);

  final Term _self;
  final $Res Function(Term) _then;

/// Create a copy of Term
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? academicYearId = null,Object? collegeId = null,Object? name = null,Object? termNumber = null,Object? startDate = null,Object? endDate = null,Object? isCurrent = null,}) {
  return _then(Term(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,academicYearId: null == academicYearId ? _self.academicYearId : academicYearId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,termNumber: null == termNumber ? _self.termNumber : termNumber // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,isCurrent: null == isCurrent ? _self.isCurrent : isCurrent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Term].
extension TermPatterns on Term {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Term value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Term() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Term value)  $default,){
final _that = this;
switch (_that) {
case _Term():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Term value)?  $default,){
final _that = this;
switch (_that) {
case _Term() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'college_id')  String collegeId,  String name, @JsonKey(name: 'term_number')  int termNumber, @JsonKey(name: 'start_date')  DateTime startDate, @JsonKey(name: 'end_date')  DateTime endDate, @JsonKey(name: 'is_current')  bool isCurrent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Term() when $default != null:
return $default(_that.id,_that.academicYearId,_that.collegeId,_that.name,_that.termNumber,_that.startDate,_that.endDate,_that.isCurrent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'college_id')  String collegeId,  String name, @JsonKey(name: 'term_number')  int termNumber, @JsonKey(name: 'start_date')  DateTime startDate, @JsonKey(name: 'end_date')  DateTime endDate, @JsonKey(name: 'is_current')  bool isCurrent)  $default,) {final _that = this;
switch (_that) {
case _Term():
return $default(_that.id,_that.academicYearId,_that.collegeId,_that.name,_that.termNumber,_that.startDate,_that.endDate,_that.isCurrent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'college_id')  String collegeId,  String name, @JsonKey(name: 'term_number')  int termNumber, @JsonKey(name: 'start_date')  DateTime startDate, @JsonKey(name: 'end_date')  DateTime endDate, @JsonKey(name: 'is_current')  bool isCurrent)?  $default,) {final _that = this;
switch (_that) {
case _Term() when $default != null:
return $default(_that.id,_that.academicYearId,_that.collegeId,_that.name,_that.termNumber,_that.startDate,_that.endDate,_that.isCurrent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Term implements Term {
  const _Term({required this.id, @JsonKey(name: 'academic_year_id') required this.academicYearId, @JsonKey(name: 'college_id') required this.collegeId, required this.name, @JsonKey(name: 'term_number') required this.termNumber, @JsonKey(name: 'start_date') required this.startDate, @JsonKey(name: 'end_date') required this.endDate, @JsonKey(name: 'is_current') this.isCurrent = false});
  factory _Term.fromJson(Map<String, dynamic> json) => _$TermFromJson(json);

@override final  String id;
@override@JsonKey(name: 'academic_year_id') final  String academicYearId;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override final  String name;
@override@JsonKey(name: 'term_number') final  int termNumber;
@override@JsonKey(name: 'start_date') final  DateTime startDate;
@override@JsonKey(name: 'end_date') final  DateTime endDate;
@override@JsonKey(name: 'is_current') final  bool isCurrent;

/// Create a copy of Term
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TermCopyWith<_Term> get copyWith => __$TermCopyWithImpl<_Term>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TermToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Term&&(identical(other.id, id) || other.id == id)&&(identical(other.academicYearId, academicYearId) || other.academicYearId == academicYearId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.termNumber, termNumber) || other.termNumber == termNumber)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.isCurrent, isCurrent) || other.isCurrent == isCurrent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,academicYearId,collegeId,name,termNumber,startDate,endDate,isCurrent);

@override
String toString() {
  return 'Term(id: $id, academicYearId: $academicYearId, collegeId: $collegeId, name: $name, termNumber: $termNumber, startDate: $startDate, endDate: $endDate, isCurrent: $isCurrent)';
}


}

/// @nodoc
abstract mixin class _$TermCopyWith<$Res> implements $TermCopyWith<$Res> {
  factory _$TermCopyWith(_Term value, $Res Function(_Term) _then) = __$TermCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'academic_year_id') String academicYearId,@JsonKey(name: 'college_id') String collegeId, String name,@JsonKey(name: 'term_number') int termNumber,@JsonKey(name: 'start_date') DateTime startDate,@JsonKey(name: 'end_date') DateTime endDate,@JsonKey(name: 'is_current') bool isCurrent
});




}
/// @nodoc
class __$TermCopyWithImpl<$Res>
    implements _$TermCopyWith<$Res> {
  __$TermCopyWithImpl(this._self, this._then);

  final _Term _self;
  final $Res Function(_Term) _then;

/// Create a copy of Term
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? academicYearId = null,Object? collegeId = null,Object? name = null,Object? termNumber = null,Object? startDate = null,Object? endDate = null,Object? isCurrent = null,}) {
  return _then(_Term(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,academicYearId: null == academicYearId ? _self.academicYearId : academicYearId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,termNumber: null == termNumber ? _self.termNumber : termNumber // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,isCurrent: null == isCurrent ? _self.isCurrent : isCurrent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Department {

 String get id;@JsonKey(name: 'college_id') String get collegeId; String get name; String get code;@JsonKey(name: 'hod_faculty_id') String? get hodFacultyId;
/// Create a copy of Department
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DepartmentCopyWith<Department> get copyWith => _$DepartmentCopyWithImpl<Department>(this as Department, _$identity);

  /// Serializes this Department to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Department&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.hodFacultyId, hodFacultyId) || other.hodFacultyId == hodFacultyId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,name,code,hodFacultyId);

@override
String toString() {
  return 'Department(id: $id, collegeId: $collegeId, name: $name, code: $code, hodFacultyId: $hodFacultyId)';
}


}

/// @nodoc
abstract mixin class $DepartmentCopyWith<$Res>  {
  factory $DepartmentCopyWith(Department value, $Res Function(Department) _then) = _$DepartmentCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId, String name, String code,@JsonKey(name: 'hod_faculty_id') String? hodFacultyId
});




}
/// @nodoc
class _$DepartmentCopyWithImpl<$Res>
    implements $DepartmentCopyWith<$Res> {
  _$DepartmentCopyWithImpl(this._self, this._then);

  final Department _self;
  final $Res Function(Department) _then;

/// Create a copy of Department
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? collegeId = null,Object? name = null,Object? code = null,Object? hodFacultyId = freezed,}) {
  return _then(Department(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,hodFacultyId: freezed == hodFacultyId ? _self.hodFacultyId : hodFacultyId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Department].
extension DepartmentPatterns on Department {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Department value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Department() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Department value)  $default,){
final _that = this;
switch (_that) {
case _Department():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Department value)?  $default,){
final _that = this;
switch (_that) {
case _Department() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId,  String name,  String code, @JsonKey(name: 'hod_faculty_id')  String? hodFacultyId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Department() when $default != null:
return $default(_that.id,_that.collegeId,_that.name,_that.code,_that.hodFacultyId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId,  String name,  String code, @JsonKey(name: 'hod_faculty_id')  String? hodFacultyId)  $default,) {final _that = this;
switch (_that) {
case _Department():
return $default(_that.id,_that.collegeId,_that.name,_that.code,_that.hodFacultyId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'college_id')  String collegeId,  String name,  String code, @JsonKey(name: 'hod_faculty_id')  String? hodFacultyId)?  $default,) {final _that = this;
switch (_that) {
case _Department() when $default != null:
return $default(_that.id,_that.collegeId,_that.name,_that.code,_that.hodFacultyId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Department implements Department {
  const _Department({required this.id, @JsonKey(name: 'college_id') required this.collegeId, required this.name, required this.code, @JsonKey(name: 'hod_faculty_id') this.hodFacultyId});
  factory _Department.fromJson(Map<String, dynamic> json) => _$DepartmentFromJson(json);

@override final  String id;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override final  String name;
@override final  String code;
@override@JsonKey(name: 'hod_faculty_id') final  String? hodFacultyId;

/// Create a copy of Department
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DepartmentCopyWith<_Department> get copyWith => __$DepartmentCopyWithImpl<_Department>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DepartmentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Department&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.hodFacultyId, hodFacultyId) || other.hodFacultyId == hodFacultyId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,name,code,hodFacultyId);

@override
String toString() {
  return 'Department(id: $id, collegeId: $collegeId, name: $name, code: $code, hodFacultyId: $hodFacultyId)';
}


}

/// @nodoc
abstract mixin class _$DepartmentCopyWith<$Res> implements $DepartmentCopyWith<$Res> {
  factory _$DepartmentCopyWith(_Department value, $Res Function(_Department) _then) = __$DepartmentCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId, String name, String code,@JsonKey(name: 'hod_faculty_id') String? hodFacultyId
});




}
/// @nodoc
class __$DepartmentCopyWithImpl<$Res>
    implements _$DepartmentCopyWith<$Res> {
  __$DepartmentCopyWithImpl(this._self, this._then);

  final _Department _self;
  final $Res Function(_Department) _then;

/// Create a copy of Department
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? collegeId = null,Object? name = null,Object? code = null,Object? hodFacultyId = freezed,}) {
  return _then(_Department(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,hodFacultyId: freezed == hodFacultyId ? _self.hodFacultyId : hodFacultyId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Program {

 String get id;@JsonKey(name: 'department_id') String get departmentId;@JsonKey(name: 'college_id') String get collegeId; String get name; String get code;@JsonKey(name: 'duration_years') int get durationYears;@JsonKey(name: 'total_semesters') int get totalSemesters;
/// Create a copy of Program
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgramCopyWith<Program> get copyWith => _$ProgramCopyWithImpl<Program>(this as Program, _$identity);

  /// Serializes this Program to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Program&&(identical(other.id, id) || other.id == id)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.durationYears, durationYears) || other.durationYears == durationYears)&&(identical(other.totalSemesters, totalSemesters) || other.totalSemesters == totalSemesters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,departmentId,collegeId,name,code,durationYears,totalSemesters);

@override
String toString() {
  return 'Program(id: $id, departmentId: $departmentId, collegeId: $collegeId, name: $name, code: $code, durationYears: $durationYears, totalSemesters: $totalSemesters)';
}


}

/// @nodoc
abstract mixin class $ProgramCopyWith<$Res>  {
  factory $ProgramCopyWith(Program value, $Res Function(Program) _then) = _$ProgramCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'department_id') String departmentId,@JsonKey(name: 'college_id') String collegeId, String name, String code,@JsonKey(name: 'duration_years') int durationYears,@JsonKey(name: 'total_semesters') int totalSemesters
});




}
/// @nodoc
class _$ProgramCopyWithImpl<$Res>
    implements $ProgramCopyWith<$Res> {
  _$ProgramCopyWithImpl(this._self, this._then);

  final Program _self;
  final $Res Function(Program) _then;

/// Create a copy of Program
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? departmentId = null,Object? collegeId = null,Object? name = null,Object? code = null,Object? durationYears = null,Object? totalSemesters = null,}) {
  return _then(Program(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,durationYears: null == durationYears ? _self.durationYears : durationYears // ignore: cast_nullable_to_non_nullable
as int,totalSemesters: null == totalSemesters ? _self.totalSemesters : totalSemesters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Program].
extension ProgramPatterns on Program {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Program value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Program() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Program value)  $default,){
final _that = this;
switch (_that) {
case _Program():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Program value)?  $default,){
final _that = this;
switch (_that) {
case _Program() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'department_id')  String departmentId, @JsonKey(name: 'college_id')  String collegeId,  String name,  String code, @JsonKey(name: 'duration_years')  int durationYears, @JsonKey(name: 'total_semesters')  int totalSemesters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Program() when $default != null:
return $default(_that.id,_that.departmentId,_that.collegeId,_that.name,_that.code,_that.durationYears,_that.totalSemesters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'department_id')  String departmentId, @JsonKey(name: 'college_id')  String collegeId,  String name,  String code, @JsonKey(name: 'duration_years')  int durationYears, @JsonKey(name: 'total_semesters')  int totalSemesters)  $default,) {final _that = this;
switch (_that) {
case _Program():
return $default(_that.id,_that.departmentId,_that.collegeId,_that.name,_that.code,_that.durationYears,_that.totalSemesters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'department_id')  String departmentId, @JsonKey(name: 'college_id')  String collegeId,  String name,  String code, @JsonKey(name: 'duration_years')  int durationYears, @JsonKey(name: 'total_semesters')  int totalSemesters)?  $default,) {final _that = this;
switch (_that) {
case _Program() when $default != null:
return $default(_that.id,_that.departmentId,_that.collegeId,_that.name,_that.code,_that.durationYears,_that.totalSemesters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Program implements Program {
  const _Program({required this.id, @JsonKey(name: 'department_id') required this.departmentId, @JsonKey(name: 'college_id') required this.collegeId, required this.name, required this.code, @JsonKey(name: 'duration_years') this.durationYears = 4, @JsonKey(name: 'total_semesters') this.totalSemesters = 8});
  factory _Program.fromJson(Map<String, dynamic> json) => _$ProgramFromJson(json);

@override final  String id;
@override@JsonKey(name: 'department_id') final  String departmentId;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override final  String name;
@override final  String code;
@override@JsonKey(name: 'duration_years') final  int durationYears;
@override@JsonKey(name: 'total_semesters') final  int totalSemesters;

/// Create a copy of Program
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgramCopyWith<_Program> get copyWith => __$ProgramCopyWithImpl<_Program>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProgramToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Program&&(identical(other.id, id) || other.id == id)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.durationYears, durationYears) || other.durationYears == durationYears)&&(identical(other.totalSemesters, totalSemesters) || other.totalSemesters == totalSemesters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,departmentId,collegeId,name,code,durationYears,totalSemesters);

@override
String toString() {
  return 'Program(id: $id, departmentId: $departmentId, collegeId: $collegeId, name: $name, code: $code, durationYears: $durationYears, totalSemesters: $totalSemesters)';
}


}

/// @nodoc
abstract mixin class _$ProgramCopyWith<$Res> implements $ProgramCopyWith<$Res> {
  factory _$ProgramCopyWith(_Program value, $Res Function(_Program) _then) = __$ProgramCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'department_id') String departmentId,@JsonKey(name: 'college_id') String collegeId, String name, String code,@JsonKey(name: 'duration_years') int durationYears,@JsonKey(name: 'total_semesters') int totalSemesters
});




}
/// @nodoc
class __$ProgramCopyWithImpl<$Res>
    implements _$ProgramCopyWith<$Res> {
  __$ProgramCopyWithImpl(this._self, this._then);

  final _Program _self;
  final $Res Function(_Program) _then;

/// Create a copy of Program
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? departmentId = null,Object? collegeId = null,Object? name = null,Object? code = null,Object? durationYears = null,Object? totalSemesters = null,}) {
  return _then(_Program(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,durationYears: null == durationYears ? _self.durationYears : durationYears // ignore: cast_nullable_to_non_nullable
as int,totalSemesters: null == totalSemesters ? _self.totalSemesters : totalSemesters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$AcademicClass {

 String get id;@JsonKey(name: 'program_id') String get programId;@JsonKey(name: 'academic_year_id') String get academicYearId;@JsonKey(name: 'college_id') String get collegeId; String get name;@JsonKey(name: 'year_number') int get yearNumber;
/// Create a copy of AcademicClass
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AcademicClassCopyWith<AcademicClass> get copyWith => _$AcademicClassCopyWithImpl<AcademicClass>(this as AcademicClass, _$identity);

  /// Serializes this AcademicClass to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AcademicClass&&(identical(other.id, id) || other.id == id)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.academicYearId, academicYearId) || other.academicYearId == academicYearId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.yearNumber, yearNumber) || other.yearNumber == yearNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,programId,academicYearId,collegeId,name,yearNumber);

@override
String toString() {
  return 'AcademicClass(id: $id, programId: $programId, academicYearId: $academicYearId, collegeId: $collegeId, name: $name, yearNumber: $yearNumber)';
}


}

/// @nodoc
abstract mixin class $AcademicClassCopyWith<$Res>  {
  factory $AcademicClassCopyWith(AcademicClass value, $Res Function(AcademicClass) _then) = _$AcademicClassCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'program_id') String programId,@JsonKey(name: 'academic_year_id') String academicYearId,@JsonKey(name: 'college_id') String collegeId, String name,@JsonKey(name: 'year_number') int yearNumber
});




}
/// @nodoc
class _$AcademicClassCopyWithImpl<$Res>
    implements $AcademicClassCopyWith<$Res> {
  _$AcademicClassCopyWithImpl(this._self, this._then);

  final AcademicClass _self;
  final $Res Function(AcademicClass) _then;

/// Create a copy of AcademicClass
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? programId = null,Object? academicYearId = null,Object? collegeId = null,Object? name = null,Object? yearNumber = null,}) {
  return _then(AcademicClass(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,programId: null == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as String,academicYearId: null == academicYearId ? _self.academicYearId : academicYearId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,yearNumber: null == yearNumber ? _self.yearNumber : yearNumber // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AcademicClass].
extension AcademicClassPatterns on AcademicClass {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AcademicClass value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AcademicClass() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AcademicClass value)  $default,){
final _that = this;
switch (_that) {
case _AcademicClass():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AcademicClass value)?  $default,){
final _that = this;
switch (_that) {
case _AcademicClass() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'program_id')  String programId, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'college_id')  String collegeId,  String name, @JsonKey(name: 'year_number')  int yearNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AcademicClass() when $default != null:
return $default(_that.id,_that.programId,_that.academicYearId,_that.collegeId,_that.name,_that.yearNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'program_id')  String programId, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'college_id')  String collegeId,  String name, @JsonKey(name: 'year_number')  int yearNumber)  $default,) {final _that = this;
switch (_that) {
case _AcademicClass():
return $default(_that.id,_that.programId,_that.academicYearId,_that.collegeId,_that.name,_that.yearNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'program_id')  String programId, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'college_id')  String collegeId,  String name, @JsonKey(name: 'year_number')  int yearNumber)?  $default,) {final _that = this;
switch (_that) {
case _AcademicClass() when $default != null:
return $default(_that.id,_that.programId,_that.academicYearId,_that.collegeId,_that.name,_that.yearNumber);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AcademicClass implements AcademicClass {
  const _AcademicClass({required this.id, @JsonKey(name: 'program_id') required this.programId, @JsonKey(name: 'academic_year_id') required this.academicYearId, @JsonKey(name: 'college_id') required this.collegeId, required this.name, @JsonKey(name: 'year_number') required this.yearNumber});
  factory _AcademicClass.fromJson(Map<String, dynamic> json) => _$AcademicClassFromJson(json);

@override final  String id;
@override@JsonKey(name: 'program_id') final  String programId;
@override@JsonKey(name: 'academic_year_id') final  String academicYearId;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override final  String name;
@override@JsonKey(name: 'year_number') final  int yearNumber;

/// Create a copy of AcademicClass
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AcademicClassCopyWith<_AcademicClass> get copyWith => __$AcademicClassCopyWithImpl<_AcademicClass>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AcademicClassToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AcademicClass&&(identical(other.id, id) || other.id == id)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.academicYearId, academicYearId) || other.academicYearId == academicYearId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.yearNumber, yearNumber) || other.yearNumber == yearNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,programId,academicYearId,collegeId,name,yearNumber);

@override
String toString() {
  return 'AcademicClass(id: $id, programId: $programId, academicYearId: $academicYearId, collegeId: $collegeId, name: $name, yearNumber: $yearNumber)';
}


}

/// @nodoc
abstract mixin class _$AcademicClassCopyWith<$Res> implements $AcademicClassCopyWith<$Res> {
  factory _$AcademicClassCopyWith(_AcademicClass value, $Res Function(_AcademicClass) _then) = __$AcademicClassCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'program_id') String programId,@JsonKey(name: 'academic_year_id') String academicYearId,@JsonKey(name: 'college_id') String collegeId, String name,@JsonKey(name: 'year_number') int yearNumber
});




}
/// @nodoc
class __$AcademicClassCopyWithImpl<$Res>
    implements _$AcademicClassCopyWith<$Res> {
  __$AcademicClassCopyWithImpl(this._self, this._then);

  final _AcademicClass _self;
  final $Res Function(_AcademicClass) _then;

/// Create a copy of AcademicClass
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? programId = null,Object? academicYearId = null,Object? collegeId = null,Object? name = null,Object? yearNumber = null,}) {
  return _then(_AcademicClass(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,programId: null == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as String,academicYearId: null == academicYearId ? _self.academicYearId : academicYearId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,yearNumber: null == yearNumber ? _self.yearNumber : yearNumber // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Section {

 String get id;@JsonKey(name: 'class_id') String get classId;@JsonKey(name: 'college_id') String get collegeId; String get name; int get capacity;@JsonKey(name: 'class_teacher_faculty_id') String? get classTeacherFacultyId;
/// Create a copy of Section
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SectionCopyWith<Section> get copyWith => _$SectionCopyWithImpl<Section>(this as Section, _$identity);

  /// Serializes this Section to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Section&&(identical(other.id, id) || other.id == id)&&(identical(other.classId, classId) || other.classId == classId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.classTeacherFacultyId, classTeacherFacultyId) || other.classTeacherFacultyId == classTeacherFacultyId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,classId,collegeId,name,capacity,classTeacherFacultyId);

@override
String toString() {
  return 'Section(id: $id, classId: $classId, collegeId: $collegeId, name: $name, capacity: $capacity, classTeacherFacultyId: $classTeacherFacultyId)';
}


}

/// @nodoc
abstract mixin class $SectionCopyWith<$Res>  {
  factory $SectionCopyWith(Section value, $Res Function(Section) _then) = _$SectionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'class_id') String classId,@JsonKey(name: 'college_id') String collegeId, String name, int capacity,@JsonKey(name: 'class_teacher_faculty_id') String? classTeacherFacultyId
});




}
/// @nodoc
class _$SectionCopyWithImpl<$Res>
    implements $SectionCopyWith<$Res> {
  _$SectionCopyWithImpl(this._self, this._then);

  final Section _self;
  final $Res Function(Section) _then;

/// Create a copy of Section
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? classId = null,Object? collegeId = null,Object? name = null,Object? capacity = null,Object? classTeacherFacultyId = freezed,}) {
  return _then(Section(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,classId: null == classId ? _self.classId : classId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,classTeacherFacultyId: freezed == classTeacherFacultyId ? _self.classTeacherFacultyId : classTeacherFacultyId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Section].
extension SectionPatterns on Section {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Section value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Section() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Section value)  $default,){
final _that = this;
switch (_that) {
case _Section():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Section value)?  $default,){
final _that = this;
switch (_that) {
case _Section() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'class_id')  String classId, @JsonKey(name: 'college_id')  String collegeId,  String name,  int capacity, @JsonKey(name: 'class_teacher_faculty_id')  String? classTeacherFacultyId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Section() when $default != null:
return $default(_that.id,_that.classId,_that.collegeId,_that.name,_that.capacity,_that.classTeacherFacultyId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'class_id')  String classId, @JsonKey(name: 'college_id')  String collegeId,  String name,  int capacity, @JsonKey(name: 'class_teacher_faculty_id')  String? classTeacherFacultyId)  $default,) {final _that = this;
switch (_that) {
case _Section():
return $default(_that.id,_that.classId,_that.collegeId,_that.name,_that.capacity,_that.classTeacherFacultyId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'class_id')  String classId, @JsonKey(name: 'college_id')  String collegeId,  String name,  int capacity, @JsonKey(name: 'class_teacher_faculty_id')  String? classTeacherFacultyId)?  $default,) {final _that = this;
switch (_that) {
case _Section() when $default != null:
return $default(_that.id,_that.classId,_that.collegeId,_that.name,_that.capacity,_that.classTeacherFacultyId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Section implements Section {
  const _Section({required this.id, @JsonKey(name: 'class_id') required this.classId, @JsonKey(name: 'college_id') required this.collegeId, required this.name, this.capacity = 60, @JsonKey(name: 'class_teacher_faculty_id') this.classTeacherFacultyId});
  factory _Section.fromJson(Map<String, dynamic> json) => _$SectionFromJson(json);

@override final  String id;
@override@JsonKey(name: 'class_id') final  String classId;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override final  String name;
@override@JsonKey() final  int capacity;
@override@JsonKey(name: 'class_teacher_faculty_id') final  String? classTeacherFacultyId;

/// Create a copy of Section
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SectionCopyWith<_Section> get copyWith => __$SectionCopyWithImpl<_Section>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SectionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Section&&(identical(other.id, id) || other.id == id)&&(identical(other.classId, classId) || other.classId == classId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.classTeacherFacultyId, classTeacherFacultyId) || other.classTeacherFacultyId == classTeacherFacultyId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,classId,collegeId,name,capacity,classTeacherFacultyId);

@override
String toString() {
  return 'Section(id: $id, classId: $classId, collegeId: $collegeId, name: $name, capacity: $capacity, classTeacherFacultyId: $classTeacherFacultyId)';
}


}

/// @nodoc
abstract mixin class _$SectionCopyWith<$Res> implements $SectionCopyWith<$Res> {
  factory _$SectionCopyWith(_Section value, $Res Function(_Section) _then) = __$SectionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'class_id') String classId,@JsonKey(name: 'college_id') String collegeId, String name, int capacity,@JsonKey(name: 'class_teacher_faculty_id') String? classTeacherFacultyId
});




}
/// @nodoc
class __$SectionCopyWithImpl<$Res>
    implements _$SectionCopyWith<$Res> {
  __$SectionCopyWithImpl(this._self, this._then);

  final _Section _self;
  final $Res Function(_Section) _then;

/// Create a copy of Section
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? classId = null,Object? collegeId = null,Object? name = null,Object? capacity = null,Object? classTeacherFacultyId = freezed,}) {
  return _then(_Section(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,classId: null == classId ? _self.classId : classId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,classTeacherFacultyId: freezed == classTeacherFacultyId ? _self.classTeacherFacultyId : classTeacherFacultyId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Subject {

 String get id;@JsonKey(name: 'college_id') String get collegeId;@JsonKey(name: 'department_id') String get departmentId; String get name; String get code; String get type; double get credits;@JsonKey(name: 'syllabus_summary') String? get syllabusSummary;
/// Create a copy of Subject
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubjectCopyWith<Subject> get copyWith => _$SubjectCopyWithImpl<Subject>(this as Subject, _$identity);

  /// Serializes this Subject to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Subject&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.type, type) || other.type == type)&&(identical(other.credits, credits) || other.credits == credits)&&(identical(other.syllabusSummary, syllabusSummary) || other.syllabusSummary == syllabusSummary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,departmentId,name,code,type,credits,syllabusSummary);

@override
String toString() {
  return 'Subject(id: $id, collegeId: $collegeId, departmentId: $departmentId, name: $name, code: $code, type: $type, credits: $credits, syllabusSummary: $syllabusSummary)';
}


}

/// @nodoc
abstract mixin class $SubjectCopyWith<$Res>  {
  factory $SubjectCopyWith(Subject value, $Res Function(Subject) _then) = _$SubjectCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId,@JsonKey(name: 'department_id') String departmentId, String name, String code, String type, double credits,@JsonKey(name: 'syllabus_summary') String? syllabusSummary
});




}
/// @nodoc
class _$SubjectCopyWithImpl<$Res>
    implements $SubjectCopyWith<$Res> {
  _$SubjectCopyWithImpl(this._self, this._then);

  final Subject _self;
  final $Res Function(Subject) _then;

/// Create a copy of Subject
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? collegeId = null,Object? departmentId = null,Object? name = null,Object? code = null,Object? type = null,Object? credits = null,Object? syllabusSummary = freezed,}) {
  return _then(Subject(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,credits: null == credits ? _self.credits : credits // ignore: cast_nullable_to_non_nullable
as double,syllabusSummary: freezed == syllabusSummary ? _self.syllabusSummary : syllabusSummary // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Subject].
extension SubjectPatterns on Subject {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Subject value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Subject() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Subject value)  $default,){
final _that = this;
switch (_that) {
case _Subject():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Subject value)?  $default,){
final _that = this;
switch (_that) {
case _Subject() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'department_id')  String departmentId,  String name,  String code,  String type,  double credits, @JsonKey(name: 'syllabus_summary')  String? syllabusSummary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Subject() when $default != null:
return $default(_that.id,_that.collegeId,_that.departmentId,_that.name,_that.code,_that.type,_that.credits,_that.syllabusSummary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'department_id')  String departmentId,  String name,  String code,  String type,  double credits, @JsonKey(name: 'syllabus_summary')  String? syllabusSummary)  $default,) {final _that = this;
switch (_that) {
case _Subject():
return $default(_that.id,_that.collegeId,_that.departmentId,_that.name,_that.code,_that.type,_that.credits,_that.syllabusSummary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'department_id')  String departmentId,  String name,  String code,  String type,  double credits, @JsonKey(name: 'syllabus_summary')  String? syllabusSummary)?  $default,) {final _that = this;
switch (_that) {
case _Subject() when $default != null:
return $default(_that.id,_that.collegeId,_that.departmentId,_that.name,_that.code,_that.type,_that.credits,_that.syllabusSummary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Subject implements Subject {
  const _Subject({required this.id, @JsonKey(name: 'college_id') required this.collegeId, @JsonKey(name: 'department_id') required this.departmentId, required this.name, required this.code, this.type = 'theory', this.credits = 3.0, @JsonKey(name: 'syllabus_summary') this.syllabusSummary});
  factory _Subject.fromJson(Map<String, dynamic> json) => _$SubjectFromJson(json);

@override final  String id;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override@JsonKey(name: 'department_id') final  String departmentId;
@override final  String name;
@override final  String code;
@override@JsonKey() final  String type;
@override@JsonKey() final  double credits;
@override@JsonKey(name: 'syllabus_summary') final  String? syllabusSummary;

/// Create a copy of Subject
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubjectCopyWith<_Subject> get copyWith => __$SubjectCopyWithImpl<_Subject>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubjectToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Subject&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.type, type) || other.type == type)&&(identical(other.credits, credits) || other.credits == credits)&&(identical(other.syllabusSummary, syllabusSummary) || other.syllabusSummary == syllabusSummary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,departmentId,name,code,type,credits,syllabusSummary);

@override
String toString() {
  return 'Subject(id: $id, collegeId: $collegeId, departmentId: $departmentId, name: $name, code: $code, type: $type, credits: $credits, syllabusSummary: $syllabusSummary)';
}


}

/// @nodoc
abstract mixin class _$SubjectCopyWith<$Res> implements $SubjectCopyWith<$Res> {
  factory _$SubjectCopyWith(_Subject value, $Res Function(_Subject) _then) = __$SubjectCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId,@JsonKey(name: 'department_id') String departmentId, String name, String code, String type, double credits,@JsonKey(name: 'syllabus_summary') String? syllabusSummary
});




}
/// @nodoc
class __$SubjectCopyWithImpl<$Res>
    implements _$SubjectCopyWith<$Res> {
  __$SubjectCopyWithImpl(this._self, this._then);

  final _Subject _self;
  final $Res Function(_Subject) _then;

/// Create a copy of Subject
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? collegeId = null,Object? departmentId = null,Object? name = null,Object? code = null,Object? type = null,Object? credits = null,Object? syllabusSummary = freezed,}) {
  return _then(_Subject(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,credits: null == credits ? _self.credits : credits // ignore: cast_nullable_to_non_nullable
as double,syllabusSummary: freezed == syllabusSummary ? _self.syllabusSummary : syllabusSummary // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$FacultyMember {

 String get id;@JsonKey(name: 'profile_id') String get profileId;@JsonKey(name: 'college_id') String get collegeId;@JsonKey(name: 'department_id') String get departmentId;@JsonKey(name: 'employee_id') String get employeeId; String get designation; String? get qualification; String? get specialization;@JsonKey(name: 'is_active') bool get isActive; Map<String, dynamic>? get profiles; Map<String, dynamic>? get departments;
/// Create a copy of FacultyMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FacultyMemberCopyWith<FacultyMember> get copyWith => _$FacultyMemberCopyWithImpl<FacultyMember>(this as FacultyMember, _$identity);

  /// Serializes this FacultyMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FacultyMember&&(identical(other.id, id) || other.id == id)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.employeeId, employeeId) || other.employeeId == employeeId)&&(identical(other.designation, designation) || other.designation == designation)&&(identical(other.qualification, qualification) || other.qualification == qualification)&&(identical(other.specialization, specialization) || other.specialization == specialization)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other.profiles, profiles)&&const DeepCollectionEquality().equals(other.departments, departments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,profileId,collegeId,departmentId,employeeId,designation,qualification,specialization,isActive,const DeepCollectionEquality().hash(profiles),const DeepCollectionEquality().hash(departments));

@override
String toString() {
  return 'FacultyMember(id: $id, profileId: $profileId, collegeId: $collegeId, departmentId: $departmentId, employeeId: $employeeId, designation: $designation, qualification: $qualification, specialization: $specialization, isActive: $isActive, profiles: $profiles, departments: $departments)';
}


}

/// @nodoc
abstract mixin class $FacultyMemberCopyWith<$Res>  {
  factory $FacultyMemberCopyWith(FacultyMember value, $Res Function(FacultyMember) _then) = _$FacultyMemberCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'profile_id') String profileId,@JsonKey(name: 'college_id') String collegeId,@JsonKey(name: 'department_id') String departmentId,@JsonKey(name: 'employee_id') String employeeId, String designation, String? qualification, String? specialization,@JsonKey(name: 'is_active') bool isActive, Map<String, dynamic>? profiles, Map<String, dynamic>? departments
});




}
/// @nodoc
class _$FacultyMemberCopyWithImpl<$Res>
    implements $FacultyMemberCopyWith<$Res> {
  _$FacultyMemberCopyWithImpl(this._self, this._then);

  final FacultyMember _self;
  final $Res Function(FacultyMember) _then;

/// Create a copy of FacultyMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? profileId = null,Object? collegeId = null,Object? departmentId = null,Object? employeeId = null,Object? designation = null,Object? qualification = freezed,Object? specialization = freezed,Object? isActive = null,Object? profiles = freezed,Object? departments = freezed,}) {
  return _then(FacultyMember(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as String,employeeId: null == employeeId ? _self.employeeId : employeeId // ignore: cast_nullable_to_non_nullable
as String,designation: null == designation ? _self.designation : designation // ignore: cast_nullable_to_non_nullable
as String,qualification: freezed == qualification ? _self.qualification : qualification // ignore: cast_nullable_to_non_nullable
as String?,specialization: freezed == specialization ? _self.specialization : specialization // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,profiles: freezed == profiles ? _self.profiles : profiles // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,departments: freezed == departments ? _self.departments : departments // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [FacultyMember].
extension FacultyMemberPatterns on FacultyMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FacultyMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FacultyMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FacultyMember value)  $default,){
final _that = this;
switch (_that) {
case _FacultyMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FacultyMember value)?  $default,){
final _that = this;
switch (_that) {
case _FacultyMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'profile_id')  String profileId, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'department_id')  String departmentId, @JsonKey(name: 'employee_id')  String employeeId,  String designation,  String? qualification,  String? specialization, @JsonKey(name: 'is_active')  bool isActive,  Map<String, dynamic>? profiles,  Map<String, dynamic>? departments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FacultyMember() when $default != null:
return $default(_that.id,_that.profileId,_that.collegeId,_that.departmentId,_that.employeeId,_that.designation,_that.qualification,_that.specialization,_that.isActive,_that.profiles,_that.departments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'profile_id')  String profileId, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'department_id')  String departmentId, @JsonKey(name: 'employee_id')  String employeeId,  String designation,  String? qualification,  String? specialization, @JsonKey(name: 'is_active')  bool isActive,  Map<String, dynamic>? profiles,  Map<String, dynamic>? departments)  $default,) {final _that = this;
switch (_that) {
case _FacultyMember():
return $default(_that.id,_that.profileId,_that.collegeId,_that.departmentId,_that.employeeId,_that.designation,_that.qualification,_that.specialization,_that.isActive,_that.profiles,_that.departments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'profile_id')  String profileId, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'department_id')  String departmentId, @JsonKey(name: 'employee_id')  String employeeId,  String designation,  String? qualification,  String? specialization, @JsonKey(name: 'is_active')  bool isActive,  Map<String, dynamic>? profiles,  Map<String, dynamic>? departments)?  $default,) {final _that = this;
switch (_that) {
case _FacultyMember() when $default != null:
return $default(_that.id,_that.profileId,_that.collegeId,_that.departmentId,_that.employeeId,_that.designation,_that.qualification,_that.specialization,_that.isActive,_that.profiles,_that.departments);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FacultyMember implements FacultyMember {
  const _FacultyMember({required this.id, @JsonKey(name: 'profile_id') required this.profileId, @JsonKey(name: 'college_id') required this.collegeId, @JsonKey(name: 'department_id') required this.departmentId, @JsonKey(name: 'employee_id') required this.employeeId, this.designation = 'Assistant Professor', this.qualification, this.specialization, @JsonKey(name: 'is_active') this.isActive = true,  Map<String, dynamic>? profiles,  Map<String, dynamic>? departments}): _profiles = profiles,_departments = departments;
  factory _FacultyMember.fromJson(Map<String, dynamic> json) => _$FacultyMemberFromJson(json);

@override final  String id;
@override@JsonKey(name: 'profile_id') final  String profileId;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override@JsonKey(name: 'department_id') final  String departmentId;
@override@JsonKey(name: 'employee_id') final  String employeeId;
@override@JsonKey() final  String designation;
@override final  String? qualification;
@override final  String? specialization;
@override@JsonKey(name: 'is_active') final  bool isActive;
 final  Map<String, dynamic>? _profiles;
@override Map<String, dynamic>? get profiles {
  final value = _profiles;
  if (value == null) return null;
  if (_profiles is EqualUnmodifiableMapView) return _profiles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _departments;
@override Map<String, dynamic>? get departments {
  final value = _departments;
  if (value == null) return null;
  if (_departments is EqualUnmodifiableMapView) return _departments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of FacultyMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FacultyMemberCopyWith<_FacultyMember> get copyWith => __$FacultyMemberCopyWithImpl<_FacultyMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FacultyMemberToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FacultyMember&&(identical(other.id, id) || other.id == id)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.employeeId, employeeId) || other.employeeId == employeeId)&&(identical(other.designation, designation) || other.designation == designation)&&(identical(other.qualification, qualification) || other.qualification == qualification)&&(identical(other.specialization, specialization) || other.specialization == specialization)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other._profiles, _profiles)&&const DeepCollectionEquality().equals(other._departments, _departments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,profileId,collegeId,departmentId,employeeId,designation,qualification,specialization,isActive,const DeepCollectionEquality().hash(_profiles),const DeepCollectionEquality().hash(_departments));

@override
String toString() {
  return 'FacultyMember(id: $id, profileId: $profileId, collegeId: $collegeId, departmentId: $departmentId, employeeId: $employeeId, designation: $designation, qualification: $qualification, specialization: $specialization, isActive: $isActive, profiles: $profiles, departments: $departments)';
}


}

/// @nodoc
abstract mixin class _$FacultyMemberCopyWith<$Res> implements $FacultyMemberCopyWith<$Res> {
  factory _$FacultyMemberCopyWith(_FacultyMember value, $Res Function(_FacultyMember) _then) = __$FacultyMemberCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'profile_id') String profileId,@JsonKey(name: 'college_id') String collegeId,@JsonKey(name: 'department_id') String departmentId,@JsonKey(name: 'employee_id') String employeeId, String designation, String? qualification, String? specialization,@JsonKey(name: 'is_active') bool isActive, Map<String, dynamic>? profiles, Map<String, dynamic>? departments
});




}
/// @nodoc
class __$FacultyMemberCopyWithImpl<$Res>
    implements _$FacultyMemberCopyWith<$Res> {
  __$FacultyMemberCopyWithImpl(this._self, this._then);

  final _FacultyMember _self;
  final $Res Function(_FacultyMember) _then;

/// Create a copy of FacultyMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? profileId = null,Object? collegeId = null,Object? departmentId = null,Object? employeeId = null,Object? designation = null,Object? qualification = freezed,Object? specialization = freezed,Object? isActive = null,Object? profiles = freezed,Object? departments = freezed,}) {
  return _then(_FacultyMember(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as String,employeeId: null == employeeId ? _self.employeeId : employeeId // ignore: cast_nullable_to_non_nullable
as String,designation: null == designation ? _self.designation : designation // ignore: cast_nullable_to_non_nullable
as String,qualification: freezed == qualification ? _self.qualification : qualification // ignore: cast_nullable_to_non_nullable
as String?,specialization: freezed == specialization ? _self.specialization : specialization // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,profiles: freezed == profiles ? _self._profiles : profiles // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,departments: freezed == departments ? _self._departments : departments // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}


/// @nodoc
mixin _$StudentRecord {

 String get id;@JsonKey(name: 'profile_id') String get profileId;@JsonKey(name: 'college_id') String get collegeId;@JsonKey(name: 'pin_number') String get pinNumber;@JsonKey(name: 'admission_number') String? get admissionNumber;@JsonKey(name: 'parent_name') String? get parentName;@JsonKey(name: 'parent_phone') String? get parentPhone;@JsonKey(name: 'is_active') bool get isActive; Map<String, dynamic>? get profiles;
/// Create a copy of StudentRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentRecordCopyWith<StudentRecord> get copyWith => _$StudentRecordCopyWithImpl<StudentRecord>(this as StudentRecord, _$identity);

  /// Serializes this StudentRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.pinNumber, pinNumber) || other.pinNumber == pinNumber)&&(identical(other.admissionNumber, admissionNumber) || other.admissionNumber == admissionNumber)&&(identical(other.parentName, parentName) || other.parentName == parentName)&&(identical(other.parentPhone, parentPhone) || other.parentPhone == parentPhone)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other.profiles, profiles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,profileId,collegeId,pinNumber,admissionNumber,parentName,parentPhone,isActive,const DeepCollectionEquality().hash(profiles));

@override
String toString() {
  return 'StudentRecord(id: $id, profileId: $profileId, collegeId: $collegeId, pinNumber: $pinNumber, admissionNumber: $admissionNumber, parentName: $parentName, parentPhone: $parentPhone, isActive: $isActive, profiles: $profiles)';
}


}

/// @nodoc
abstract mixin class $StudentRecordCopyWith<$Res>  {
  factory $StudentRecordCopyWith(StudentRecord value, $Res Function(StudentRecord) _then) = _$StudentRecordCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'profile_id') String profileId,@JsonKey(name: 'college_id') String collegeId,@JsonKey(name: 'pin_number') String pinNumber,@JsonKey(name: 'admission_number') String? admissionNumber,@JsonKey(name: 'parent_name') String? parentName,@JsonKey(name: 'parent_phone') String? parentPhone,@JsonKey(name: 'is_active') bool isActive, Map<String, dynamic>? profiles
});




}
/// @nodoc
class _$StudentRecordCopyWithImpl<$Res>
    implements $StudentRecordCopyWith<$Res> {
  _$StudentRecordCopyWithImpl(this._self, this._then);

  final StudentRecord _self;
  final $Res Function(StudentRecord) _then;

/// Create a copy of StudentRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? profileId = null,Object? collegeId = null,Object? pinNumber = null,Object? admissionNumber = freezed,Object? parentName = freezed,Object? parentPhone = freezed,Object? isActive = null,Object? profiles = freezed,}) {
  return _then(StudentRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,pinNumber: null == pinNumber ? _self.pinNumber : pinNumber // ignore: cast_nullable_to_non_nullable
as String,admissionNumber: freezed == admissionNumber ? _self.admissionNumber : admissionNumber // ignore: cast_nullable_to_non_nullable
as String?,parentName: freezed == parentName ? _self.parentName : parentName // ignore: cast_nullable_to_non_nullable
as String?,parentPhone: freezed == parentPhone ? _self.parentPhone : parentPhone // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,profiles: freezed == profiles ? _self.profiles : profiles // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentRecord].
extension StudentRecordPatterns on StudentRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentRecord value)  $default,){
final _that = this;
switch (_that) {
case _StudentRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentRecord value)?  $default,){
final _that = this;
switch (_that) {
case _StudentRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'profile_id')  String profileId, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'pin_number')  String pinNumber, @JsonKey(name: 'admission_number')  String? admissionNumber, @JsonKey(name: 'parent_name')  String? parentName, @JsonKey(name: 'parent_phone')  String? parentPhone, @JsonKey(name: 'is_active')  bool isActive,  Map<String, dynamic>? profiles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentRecord() when $default != null:
return $default(_that.id,_that.profileId,_that.collegeId,_that.pinNumber,_that.admissionNumber,_that.parentName,_that.parentPhone,_that.isActive,_that.profiles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'profile_id')  String profileId, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'pin_number')  String pinNumber, @JsonKey(name: 'admission_number')  String? admissionNumber, @JsonKey(name: 'parent_name')  String? parentName, @JsonKey(name: 'parent_phone')  String? parentPhone, @JsonKey(name: 'is_active')  bool isActive,  Map<String, dynamic>? profiles)  $default,) {final _that = this;
switch (_that) {
case _StudentRecord():
return $default(_that.id,_that.profileId,_that.collegeId,_that.pinNumber,_that.admissionNumber,_that.parentName,_that.parentPhone,_that.isActive,_that.profiles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'profile_id')  String profileId, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'pin_number')  String pinNumber, @JsonKey(name: 'admission_number')  String? admissionNumber, @JsonKey(name: 'parent_name')  String? parentName, @JsonKey(name: 'parent_phone')  String? parentPhone, @JsonKey(name: 'is_active')  bool isActive,  Map<String, dynamic>? profiles)?  $default,) {final _that = this;
switch (_that) {
case _StudentRecord() when $default != null:
return $default(_that.id,_that.profileId,_that.collegeId,_that.pinNumber,_that.admissionNumber,_that.parentName,_that.parentPhone,_that.isActive,_that.profiles);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StudentRecord implements StudentRecord {
  const _StudentRecord({required this.id, @JsonKey(name: 'profile_id') required this.profileId, @JsonKey(name: 'college_id') required this.collegeId, @JsonKey(name: 'pin_number') required this.pinNumber, @JsonKey(name: 'admission_number') this.admissionNumber, @JsonKey(name: 'parent_name') this.parentName, @JsonKey(name: 'parent_phone') this.parentPhone, @JsonKey(name: 'is_active') this.isActive = true,  Map<String, dynamic>? profiles}): _profiles = profiles;
  factory _StudentRecord.fromJson(Map<String, dynamic> json) => _$StudentRecordFromJson(json);

@override final  String id;
@override@JsonKey(name: 'profile_id') final  String profileId;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override@JsonKey(name: 'pin_number') final  String pinNumber;
@override@JsonKey(name: 'admission_number') final  String? admissionNumber;
@override@JsonKey(name: 'parent_name') final  String? parentName;
@override@JsonKey(name: 'parent_phone') final  String? parentPhone;
@override@JsonKey(name: 'is_active') final  bool isActive;
 final  Map<String, dynamic>? _profiles;
@override Map<String, dynamic>? get profiles {
  final value = _profiles;
  if (value == null) return null;
  if (_profiles is EqualUnmodifiableMapView) return _profiles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of StudentRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentRecordCopyWith<_StudentRecord> get copyWith => __$StudentRecordCopyWithImpl<_StudentRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StudentRecordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.pinNumber, pinNumber) || other.pinNumber == pinNumber)&&(identical(other.admissionNumber, admissionNumber) || other.admissionNumber == admissionNumber)&&(identical(other.parentName, parentName) || other.parentName == parentName)&&(identical(other.parentPhone, parentPhone) || other.parentPhone == parentPhone)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other._profiles, _profiles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,profileId,collegeId,pinNumber,admissionNumber,parentName,parentPhone,isActive,const DeepCollectionEquality().hash(_profiles));

@override
String toString() {
  return 'StudentRecord(id: $id, profileId: $profileId, collegeId: $collegeId, pinNumber: $pinNumber, admissionNumber: $admissionNumber, parentName: $parentName, parentPhone: $parentPhone, isActive: $isActive, profiles: $profiles)';
}


}

/// @nodoc
abstract mixin class _$StudentRecordCopyWith<$Res> implements $StudentRecordCopyWith<$Res> {
  factory _$StudentRecordCopyWith(_StudentRecord value, $Res Function(_StudentRecord) _then) = __$StudentRecordCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'profile_id') String profileId,@JsonKey(name: 'college_id') String collegeId,@JsonKey(name: 'pin_number') String pinNumber,@JsonKey(name: 'admission_number') String? admissionNumber,@JsonKey(name: 'parent_name') String? parentName,@JsonKey(name: 'parent_phone') String? parentPhone,@JsonKey(name: 'is_active') bool isActive, Map<String, dynamic>? profiles
});




}
/// @nodoc
class __$StudentRecordCopyWithImpl<$Res>
    implements _$StudentRecordCopyWith<$Res> {
  __$StudentRecordCopyWithImpl(this._self, this._then);

  final _StudentRecord _self;
  final $Res Function(_StudentRecord) _then;

/// Create a copy of StudentRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? profileId = null,Object? collegeId = null,Object? pinNumber = null,Object? admissionNumber = freezed,Object? parentName = freezed,Object? parentPhone = freezed,Object? isActive = null,Object? profiles = freezed,}) {
  return _then(_StudentRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,pinNumber: null == pinNumber ? _self.pinNumber : pinNumber // ignore: cast_nullable_to_non_nullable
as String,admissionNumber: freezed == admissionNumber ? _self.admissionNumber : admissionNumber // ignore: cast_nullable_to_non_nullable
as String?,parentName: freezed == parentName ? _self.parentName : parentName // ignore: cast_nullable_to_non_nullable
as String?,parentPhone: freezed == parentPhone ? _self.parentPhone : parentPhone // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,profiles: freezed == profiles ? _self._profiles : profiles // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}


/// @nodoc
mixin _$BulkImportResult {

@JsonKey(name: 'job_id') String get jobId; String get status; int get total; int get success; int get errors;@JsonKey(name: 'error_details') List<Map<String, dynamic>> get errorDetails;
/// Create a copy of BulkImportResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BulkImportResultCopyWith<BulkImportResult> get copyWith => _$BulkImportResultCopyWithImpl<BulkImportResult>(this as BulkImportResult, _$identity);

  /// Serializes this BulkImportResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BulkImportResult&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.status, status) || other.status == status)&&(identical(other.total, total) || other.total == total)&&(identical(other.success, success) || other.success == success)&&(identical(other.errors, errors) || other.errors == errors)&&const DeepCollectionEquality().equals(other.errorDetails, errorDetails));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,jobId,status,total,success,errors,const DeepCollectionEquality().hash(errorDetails));

@override
String toString() {
  return 'BulkImportResult(jobId: $jobId, status: $status, total: $total, success: $success, errors: $errors, errorDetails: $errorDetails)';
}


}

/// @nodoc
abstract mixin class $BulkImportResultCopyWith<$Res>  {
  factory $BulkImportResultCopyWith(BulkImportResult value, $Res Function(BulkImportResult) _then) = _$BulkImportResultCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'job_id') String jobId, String status, int total, int success, int errors,@JsonKey(name: 'error_details') List<Map<String, dynamic>> errorDetails
});




}
/// @nodoc
class _$BulkImportResultCopyWithImpl<$Res>
    implements $BulkImportResultCopyWith<$Res> {
  _$BulkImportResultCopyWithImpl(this._self, this._then);

  final BulkImportResult _self;
  final $Res Function(BulkImportResult) _then;

/// Create a copy of BulkImportResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? jobId = null,Object? status = null,Object? total = null,Object? success = null,Object? errors = null,Object? errorDetails = null,}) {
  return _then(BulkImportResult(
jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as int,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as int,errorDetails: null == errorDetails ? _self.errorDetails : errorDetails // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}

}


/// Adds pattern-matching-related methods to [BulkImportResult].
extension BulkImportResultPatterns on BulkImportResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BulkImportResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BulkImportResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BulkImportResult value)  $default,){
final _that = this;
switch (_that) {
case _BulkImportResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BulkImportResult value)?  $default,){
final _that = this;
switch (_that) {
case _BulkImportResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'job_id')  String jobId,  String status,  int total,  int success,  int errors, @JsonKey(name: 'error_details')  List<Map<String, dynamic>> errorDetails)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BulkImportResult() when $default != null:
return $default(_that.jobId,_that.status,_that.total,_that.success,_that.errors,_that.errorDetails);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'job_id')  String jobId,  String status,  int total,  int success,  int errors, @JsonKey(name: 'error_details')  List<Map<String, dynamic>> errorDetails)  $default,) {final _that = this;
switch (_that) {
case _BulkImportResult():
return $default(_that.jobId,_that.status,_that.total,_that.success,_that.errors,_that.errorDetails);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'job_id')  String jobId,  String status,  int total,  int success,  int errors, @JsonKey(name: 'error_details')  List<Map<String, dynamic>> errorDetails)?  $default,) {final _that = this;
switch (_that) {
case _BulkImportResult() when $default != null:
return $default(_that.jobId,_that.status,_that.total,_that.success,_that.errors,_that.errorDetails);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BulkImportResult implements BulkImportResult {
  const _BulkImportResult({@JsonKey(name: 'job_id') required this.jobId, required this.status, required this.total, required this.success, required this.errors, @JsonKey(name: 'error_details')  List<Map<String, dynamic>> errorDetails = const []}): _errorDetails = errorDetails;
  factory _BulkImportResult.fromJson(Map<String, dynamic> json) => _$BulkImportResultFromJson(json);

@override@JsonKey(name: 'job_id') final  String jobId;
@override final  String status;
@override final  int total;
@override final  int success;
@override final  int errors;
 final  List<Map<String, dynamic>> _errorDetails;
@override@JsonKey(name: 'error_details') List<Map<String, dynamic>> get errorDetails {
  if (_errorDetails is EqualUnmodifiableListView) return _errorDetails;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_errorDetails);
}


/// Create a copy of BulkImportResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BulkImportResultCopyWith<_BulkImportResult> get copyWith => __$BulkImportResultCopyWithImpl<_BulkImportResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BulkImportResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BulkImportResult&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.status, status) || other.status == status)&&(identical(other.total, total) || other.total == total)&&(identical(other.success, success) || other.success == success)&&(identical(other.errors, errors) || other.errors == errors)&&const DeepCollectionEquality().equals(other._errorDetails, _errorDetails));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,jobId,status,total,success,errors,const DeepCollectionEquality().hash(_errorDetails));

@override
String toString() {
  return 'BulkImportResult(jobId: $jobId, status: $status, total: $total, success: $success, errors: $errors, errorDetails: $errorDetails)';
}


}

/// @nodoc
abstract mixin class _$BulkImportResultCopyWith<$Res> implements $BulkImportResultCopyWith<$Res> {
  factory _$BulkImportResultCopyWith(_BulkImportResult value, $Res Function(_BulkImportResult) _then) = __$BulkImportResultCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'job_id') String jobId, String status, int total, int success, int errors,@JsonKey(name: 'error_details') List<Map<String, dynamic>> errorDetails
});




}
/// @nodoc
class __$BulkImportResultCopyWithImpl<$Res>
    implements _$BulkImportResultCopyWith<$Res> {
  __$BulkImportResultCopyWithImpl(this._self, this._then);

  final _BulkImportResult _self;
  final $Res Function(_BulkImportResult) _then;

/// Create a copy of BulkImportResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? jobId = null,Object? status = null,Object? total = null,Object? success = null,Object? errors = null,Object? errorDetails = null,}) {
  return _then(_BulkImportResult(
jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as int,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as int,errorDetails: null == errorDetails ? _self._errorDetails : errorDetails // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}


}

// dart format on
