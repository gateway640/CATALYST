// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'operations_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeeStructureItem {

 String get id;@JsonKey(name: 'college_id') String get collegeId;@JsonKey(name: 'academic_year_id') String get academicYearId;@JsonKey(name: 'program_id') String get programId; String get name;@JsonKey(name: 'total_amount') double get totalAmount;@JsonKey(name: 'due_date') DateTime get dueDate;@JsonKey(name: 'breakdown_json') List<Map<String, dynamic>> get breakdownJson;
/// Create a copy of FeeStructureItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeeStructureItemCopyWith<FeeStructureItem> get copyWith => _$FeeStructureItemCopyWithImpl<FeeStructureItem>(this as FeeStructureItem, _$identity);

  /// Serializes this FeeStructureItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeeStructureItem&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.academicYearId, academicYearId) || other.academicYearId == academicYearId)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.name, name) || other.name == name)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&const DeepCollectionEquality().equals(other.breakdownJson, breakdownJson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,academicYearId,programId,name,totalAmount,dueDate,const DeepCollectionEquality().hash(breakdownJson));

@override
String toString() {
  return 'FeeStructureItem(id: $id, collegeId: $collegeId, academicYearId: $academicYearId, programId: $programId, name: $name, totalAmount: $totalAmount, dueDate: $dueDate, breakdownJson: $breakdownJson)';
}


}

/// @nodoc
abstract mixin class $FeeStructureItemCopyWith<$Res>  {
  factory $FeeStructureItemCopyWith(FeeStructureItem value, $Res Function(FeeStructureItem) _then) = _$FeeStructureItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId,@JsonKey(name: 'academic_year_id') String academicYearId,@JsonKey(name: 'program_id') String programId, String name,@JsonKey(name: 'total_amount') double totalAmount,@JsonKey(name: 'due_date') DateTime dueDate,@JsonKey(name: 'breakdown_json') List<Map<String, dynamic>> breakdownJson
});




}
/// @nodoc
class _$FeeStructureItemCopyWithImpl<$Res>
    implements $FeeStructureItemCopyWith<$Res> {
  _$FeeStructureItemCopyWithImpl(this._self, this._then);

  final FeeStructureItem _self;
  final $Res Function(FeeStructureItem) _then;

/// Create a copy of FeeStructureItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? collegeId = null,Object? academicYearId = null,Object? programId = null,Object? name = null,Object? totalAmount = null,Object? dueDate = null,Object? breakdownJson = null,}) {
  return _then(FeeStructureItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,academicYearId: null == academicYearId ? _self.academicYearId : academicYearId // ignore: cast_nullable_to_non_nullable
as String,programId: null == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double,dueDate: null == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime,breakdownJson: null == breakdownJson ? _self.breakdownJson : breakdownJson // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}

}


/// Adds pattern-matching-related methods to [FeeStructureItem].
extension FeeStructureItemPatterns on FeeStructureItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeeStructureItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeeStructureItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeeStructureItem value)  $default,){
final _that = this;
switch (_that) {
case _FeeStructureItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeeStructureItem value)?  $default,){
final _that = this;
switch (_that) {
case _FeeStructureItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'program_id')  String programId,  String name, @JsonKey(name: 'total_amount')  double totalAmount, @JsonKey(name: 'due_date')  DateTime dueDate, @JsonKey(name: 'breakdown_json')  List<Map<String, dynamic>> breakdownJson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeeStructureItem() when $default != null:
return $default(_that.id,_that.collegeId,_that.academicYearId,_that.programId,_that.name,_that.totalAmount,_that.dueDate,_that.breakdownJson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'program_id')  String programId,  String name, @JsonKey(name: 'total_amount')  double totalAmount, @JsonKey(name: 'due_date')  DateTime dueDate, @JsonKey(name: 'breakdown_json')  List<Map<String, dynamic>> breakdownJson)  $default,) {final _that = this;
switch (_that) {
case _FeeStructureItem():
return $default(_that.id,_that.collegeId,_that.academicYearId,_that.programId,_that.name,_that.totalAmount,_that.dueDate,_that.breakdownJson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'college_id')  String collegeId, @JsonKey(name: 'academic_year_id')  String academicYearId, @JsonKey(name: 'program_id')  String programId,  String name, @JsonKey(name: 'total_amount')  double totalAmount, @JsonKey(name: 'due_date')  DateTime dueDate, @JsonKey(name: 'breakdown_json')  List<Map<String, dynamic>> breakdownJson)?  $default,) {final _that = this;
switch (_that) {
case _FeeStructureItem() when $default != null:
return $default(_that.id,_that.collegeId,_that.academicYearId,_that.programId,_that.name,_that.totalAmount,_that.dueDate,_that.breakdownJson);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeeStructureItem implements FeeStructureItem {
  const _FeeStructureItem({required this.id, @JsonKey(name: 'college_id') required this.collegeId, @JsonKey(name: 'academic_year_id') required this.academicYearId, @JsonKey(name: 'program_id') required this.programId, required this.name, @JsonKey(name: 'total_amount') required this.totalAmount, @JsonKey(name: 'due_date') required this.dueDate, @JsonKey(name: 'breakdown_json')  List<Map<String, dynamic>> breakdownJson = const []}): _breakdownJson = breakdownJson;
  factory _FeeStructureItem.fromJson(Map<String, dynamic> json) => _$FeeStructureItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override@JsonKey(name: 'academic_year_id') final  String academicYearId;
@override@JsonKey(name: 'program_id') final  String programId;
@override final  String name;
@override@JsonKey(name: 'total_amount') final  double totalAmount;
@override@JsonKey(name: 'due_date') final  DateTime dueDate;
 final  List<Map<String, dynamic>> _breakdownJson;
@override@JsonKey(name: 'breakdown_json') List<Map<String, dynamic>> get breakdownJson {
  if (_breakdownJson is EqualUnmodifiableListView) return _breakdownJson;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_breakdownJson);
}


/// Create a copy of FeeStructureItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeeStructureItemCopyWith<_FeeStructureItem> get copyWith => __$FeeStructureItemCopyWithImpl<_FeeStructureItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeeStructureItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeeStructureItem&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.academicYearId, academicYearId) || other.academicYearId == academicYearId)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.name, name) || other.name == name)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&const DeepCollectionEquality().equals(other._breakdownJson, _breakdownJson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,academicYearId,programId,name,totalAmount,dueDate,const DeepCollectionEquality().hash(_breakdownJson));

@override
String toString() {
  return 'FeeStructureItem(id: $id, collegeId: $collegeId, academicYearId: $academicYearId, programId: $programId, name: $name, totalAmount: $totalAmount, dueDate: $dueDate, breakdownJson: $breakdownJson)';
}


}

/// @nodoc
abstract mixin class _$FeeStructureItemCopyWith<$Res> implements $FeeStructureItemCopyWith<$Res> {
  factory _$FeeStructureItemCopyWith(_FeeStructureItem value, $Res Function(_FeeStructureItem) _then) = __$FeeStructureItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId,@JsonKey(name: 'academic_year_id') String academicYearId,@JsonKey(name: 'program_id') String programId, String name,@JsonKey(name: 'total_amount') double totalAmount,@JsonKey(name: 'due_date') DateTime dueDate,@JsonKey(name: 'breakdown_json') List<Map<String, dynamic>> breakdownJson
});




}
/// @nodoc
class __$FeeStructureItemCopyWithImpl<$Res>
    implements _$FeeStructureItemCopyWith<$Res> {
  __$FeeStructureItemCopyWithImpl(this._self, this._then);

  final _FeeStructureItem _self;
  final $Res Function(_FeeStructureItem) _then;

/// Create a copy of FeeStructureItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? collegeId = null,Object? academicYearId = null,Object? programId = null,Object? name = null,Object? totalAmount = null,Object? dueDate = null,Object? breakdownJson = null,}) {
  return _then(_FeeStructureItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,academicYearId: null == academicYearId ? _self.academicYearId : academicYearId // ignore: cast_nullable_to_non_nullable
as String,programId: null == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double,dueDate: null == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime,breakdownJson: null == breakdownJson ? _self._breakdownJson : breakdownJson // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}


}


/// @nodoc
mixin _$FeeAllocationItem {

 String get id;@JsonKey(name: 'fee_structure_id') String get feeStructureId;@JsonKey(name: 'student_id') String get studentId;@JsonKey(name: 'assigned_amount') double get assignedAmount;@JsonKey(name: 'discount_amount') double get discountAmount;@JsonKey(name: 'paid_amount') double get paidAmount; String get status;@JsonKey(name: 'fee_structures') Map<String, dynamic>? get feeStructures; Map<String, dynamic>? get students;
/// Create a copy of FeeAllocationItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeeAllocationItemCopyWith<FeeAllocationItem> get copyWith => _$FeeAllocationItemCopyWithImpl<FeeAllocationItem>(this as FeeAllocationItem, _$identity);

  /// Serializes this FeeAllocationItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeeAllocationItem&&(identical(other.id, id) || other.id == id)&&(identical(other.feeStructureId, feeStructureId) || other.feeStructureId == feeStructureId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.assignedAmount, assignedAmount) || other.assignedAmount == assignedAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.paidAmount, paidAmount) || other.paidAmount == paidAmount)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.feeStructures, feeStructures)&&const DeepCollectionEquality().equals(other.students, students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,feeStructureId,studentId,assignedAmount,discountAmount,paidAmount,status,const DeepCollectionEquality().hash(feeStructures),const DeepCollectionEquality().hash(students));

@override
String toString() {
  return 'FeeAllocationItem(id: $id, feeStructureId: $feeStructureId, studentId: $studentId, assignedAmount: $assignedAmount, discountAmount: $discountAmount, paidAmount: $paidAmount, status: $status, feeStructures: $feeStructures, students: $students)';
}


}

/// @nodoc
abstract mixin class $FeeAllocationItemCopyWith<$Res>  {
  factory $FeeAllocationItemCopyWith(FeeAllocationItem value, $Res Function(FeeAllocationItem) _then) = _$FeeAllocationItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'fee_structure_id') String feeStructureId,@JsonKey(name: 'student_id') String studentId,@JsonKey(name: 'assigned_amount') double assignedAmount,@JsonKey(name: 'discount_amount') double discountAmount,@JsonKey(name: 'paid_amount') double paidAmount, String status,@JsonKey(name: 'fee_structures') Map<String, dynamic>? feeStructures, Map<String, dynamic>? students
});




}
/// @nodoc
class _$FeeAllocationItemCopyWithImpl<$Res>
    implements $FeeAllocationItemCopyWith<$Res> {
  _$FeeAllocationItemCopyWithImpl(this._self, this._then);

  final FeeAllocationItem _self;
  final $Res Function(FeeAllocationItem) _then;

/// Create a copy of FeeAllocationItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? feeStructureId = null,Object? studentId = null,Object? assignedAmount = null,Object? discountAmount = null,Object? paidAmount = null,Object? status = null,Object? feeStructures = freezed,Object? students = freezed,}) {
  return _then(FeeAllocationItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,feeStructureId: null == feeStructureId ? _self.feeStructureId : feeStructureId // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,assignedAmount: null == assignedAmount ? _self.assignedAmount : assignedAmount // ignore: cast_nullable_to_non_nullable
as double,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as double,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,feeStructures: freezed == feeStructures ? _self.feeStructures : feeStructures // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,students: freezed == students ? _self.students : students // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [FeeAllocationItem].
extension FeeAllocationItemPatterns on FeeAllocationItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeeAllocationItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeeAllocationItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeeAllocationItem value)  $default,){
final _that = this;
switch (_that) {
case _FeeAllocationItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeeAllocationItem value)?  $default,){
final _that = this;
switch (_that) {
case _FeeAllocationItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'fee_structure_id')  String feeStructureId, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'assigned_amount')  double assignedAmount, @JsonKey(name: 'discount_amount')  double discountAmount, @JsonKey(name: 'paid_amount')  double paidAmount,  String status, @JsonKey(name: 'fee_structures')  Map<String, dynamic>? feeStructures,  Map<String, dynamic>? students)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeeAllocationItem() when $default != null:
return $default(_that.id,_that.feeStructureId,_that.studentId,_that.assignedAmount,_that.discountAmount,_that.paidAmount,_that.status,_that.feeStructures,_that.students);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'fee_structure_id')  String feeStructureId, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'assigned_amount')  double assignedAmount, @JsonKey(name: 'discount_amount')  double discountAmount, @JsonKey(name: 'paid_amount')  double paidAmount,  String status, @JsonKey(name: 'fee_structures')  Map<String, dynamic>? feeStructures,  Map<String, dynamic>? students)  $default,) {final _that = this;
switch (_that) {
case _FeeAllocationItem():
return $default(_that.id,_that.feeStructureId,_that.studentId,_that.assignedAmount,_that.discountAmount,_that.paidAmount,_that.status,_that.feeStructures,_that.students);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'fee_structure_id')  String feeStructureId, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'assigned_amount')  double assignedAmount, @JsonKey(name: 'discount_amount')  double discountAmount, @JsonKey(name: 'paid_amount')  double paidAmount,  String status, @JsonKey(name: 'fee_structures')  Map<String, dynamic>? feeStructures,  Map<String, dynamic>? students)?  $default,) {final _that = this;
switch (_that) {
case _FeeAllocationItem() when $default != null:
return $default(_that.id,_that.feeStructureId,_that.studentId,_that.assignedAmount,_that.discountAmount,_that.paidAmount,_that.status,_that.feeStructures,_that.students);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeeAllocationItem implements FeeAllocationItem {
  const _FeeAllocationItem({required this.id, @JsonKey(name: 'fee_structure_id') required this.feeStructureId, @JsonKey(name: 'student_id') required this.studentId, @JsonKey(name: 'assigned_amount') required this.assignedAmount, @JsonKey(name: 'discount_amount') this.discountAmount = 0.0, @JsonKey(name: 'paid_amount') this.paidAmount = 0.0, this.status = 'unpaid', @JsonKey(name: 'fee_structures')  Map<String, dynamic>? feeStructures,  Map<String, dynamic>? students}): _feeStructures = feeStructures,_students = students;
  factory _FeeAllocationItem.fromJson(Map<String, dynamic> json) => _$FeeAllocationItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'fee_structure_id') final  String feeStructureId;
@override@JsonKey(name: 'student_id') final  String studentId;
@override@JsonKey(name: 'assigned_amount') final  double assignedAmount;
@override@JsonKey(name: 'discount_amount') final  double discountAmount;
@override@JsonKey(name: 'paid_amount') final  double paidAmount;
@override@JsonKey() final  String status;
 final  Map<String, dynamic>? _feeStructures;
@override@JsonKey(name: 'fee_structures') Map<String, dynamic>? get feeStructures {
  final value = _feeStructures;
  if (value == null) return null;
  if (_feeStructures is EqualUnmodifiableMapView) return _feeStructures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _students;
@override Map<String, dynamic>? get students {
  final value = _students;
  if (value == null) return null;
  if (_students is EqualUnmodifiableMapView) return _students;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of FeeAllocationItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeeAllocationItemCopyWith<_FeeAllocationItem> get copyWith => __$FeeAllocationItemCopyWithImpl<_FeeAllocationItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeeAllocationItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeeAllocationItem&&(identical(other.id, id) || other.id == id)&&(identical(other.feeStructureId, feeStructureId) || other.feeStructureId == feeStructureId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.assignedAmount, assignedAmount) || other.assignedAmount == assignedAmount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.paidAmount, paidAmount) || other.paidAmount == paidAmount)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._feeStructures, _feeStructures)&&const DeepCollectionEquality().equals(other._students, _students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,feeStructureId,studentId,assignedAmount,discountAmount,paidAmount,status,const DeepCollectionEquality().hash(_feeStructures),const DeepCollectionEquality().hash(_students));

@override
String toString() {
  return 'FeeAllocationItem(id: $id, feeStructureId: $feeStructureId, studentId: $studentId, assignedAmount: $assignedAmount, discountAmount: $discountAmount, paidAmount: $paidAmount, status: $status, feeStructures: $feeStructures, students: $students)';
}


}

/// @nodoc
abstract mixin class _$FeeAllocationItemCopyWith<$Res> implements $FeeAllocationItemCopyWith<$Res> {
  factory _$FeeAllocationItemCopyWith(_FeeAllocationItem value, $Res Function(_FeeAllocationItem) _then) = __$FeeAllocationItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'fee_structure_id') String feeStructureId,@JsonKey(name: 'student_id') String studentId,@JsonKey(name: 'assigned_amount') double assignedAmount,@JsonKey(name: 'discount_amount') double discountAmount,@JsonKey(name: 'paid_amount') double paidAmount, String status,@JsonKey(name: 'fee_structures') Map<String, dynamic>? feeStructures, Map<String, dynamic>? students
});




}
/// @nodoc
class __$FeeAllocationItemCopyWithImpl<$Res>
    implements _$FeeAllocationItemCopyWith<$Res> {
  __$FeeAllocationItemCopyWithImpl(this._self, this._then);

  final _FeeAllocationItem _self;
  final $Res Function(_FeeAllocationItem) _then;

/// Create a copy of FeeAllocationItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? feeStructureId = null,Object? studentId = null,Object? assignedAmount = null,Object? discountAmount = null,Object? paidAmount = null,Object? status = null,Object? feeStructures = freezed,Object? students = freezed,}) {
  return _then(_FeeAllocationItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,feeStructureId: null == feeStructureId ? _self.feeStructureId : feeStructureId // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,assignedAmount: null == assignedAmount ? _self.assignedAmount : assignedAmount // ignore: cast_nullable_to_non_nullable
as double,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as double,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,feeStructures: freezed == feeStructures ? _self._feeStructures : feeStructures // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,students: freezed == students ? _self._students : students // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}


/// @nodoc
mixin _$FeePaymentItem {

 String get id;@JsonKey(name: 'fee_allocation_id') String get feeAllocationId;@JsonKey(name: 'receipt_number') String get receiptNumber;@JsonKey(name: 'amount_paid') double get amountPaid;@JsonKey(name: 'payment_mode') String get paymentMode;@JsonKey(name: 'transaction_ref') String? get transactionRef;@JsonKey(name: 'payment_date') DateTime get paymentDate;
/// Create a copy of FeePaymentItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeePaymentItemCopyWith<FeePaymentItem> get copyWith => _$FeePaymentItemCopyWithImpl<FeePaymentItem>(this as FeePaymentItem, _$identity);

  /// Serializes this FeePaymentItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeePaymentItem&&(identical(other.id, id) || other.id == id)&&(identical(other.feeAllocationId, feeAllocationId) || other.feeAllocationId == feeAllocationId)&&(identical(other.receiptNumber, receiptNumber) || other.receiptNumber == receiptNumber)&&(identical(other.amountPaid, amountPaid) || other.amountPaid == amountPaid)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.transactionRef, transactionRef) || other.transactionRef == transactionRef)&&(identical(other.paymentDate, paymentDate) || other.paymentDate == paymentDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,feeAllocationId,receiptNumber,amountPaid,paymentMode,transactionRef,paymentDate);

@override
String toString() {
  return 'FeePaymentItem(id: $id, feeAllocationId: $feeAllocationId, receiptNumber: $receiptNumber, amountPaid: $amountPaid, paymentMode: $paymentMode, transactionRef: $transactionRef, paymentDate: $paymentDate)';
}


}

/// @nodoc
abstract mixin class $FeePaymentItemCopyWith<$Res>  {
  factory $FeePaymentItemCopyWith(FeePaymentItem value, $Res Function(FeePaymentItem) _then) = _$FeePaymentItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'fee_allocation_id') String feeAllocationId,@JsonKey(name: 'receipt_number') String receiptNumber,@JsonKey(name: 'amount_paid') double amountPaid,@JsonKey(name: 'payment_mode') String paymentMode,@JsonKey(name: 'transaction_ref') String? transactionRef,@JsonKey(name: 'payment_date') DateTime paymentDate
});




}
/// @nodoc
class _$FeePaymentItemCopyWithImpl<$Res>
    implements $FeePaymentItemCopyWith<$Res> {
  _$FeePaymentItemCopyWithImpl(this._self, this._then);

  final FeePaymentItem _self;
  final $Res Function(FeePaymentItem) _then;

/// Create a copy of FeePaymentItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? feeAllocationId = null,Object? receiptNumber = null,Object? amountPaid = null,Object? paymentMode = null,Object? transactionRef = freezed,Object? paymentDate = null,}) {
  return _then(FeePaymentItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,feeAllocationId: null == feeAllocationId ? _self.feeAllocationId : feeAllocationId // ignore: cast_nullable_to_non_nullable
as String,receiptNumber: null == receiptNumber ? _self.receiptNumber : receiptNumber // ignore: cast_nullable_to_non_nullable
as String,amountPaid: null == amountPaid ? _self.amountPaid : amountPaid // ignore: cast_nullable_to_non_nullable
as double,paymentMode: null == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as String,transactionRef: freezed == transactionRef ? _self.transactionRef : transactionRef // ignore: cast_nullable_to_non_nullable
as String?,paymentDate: null == paymentDate ? _self.paymentDate : paymentDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [FeePaymentItem].
extension FeePaymentItemPatterns on FeePaymentItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeePaymentItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeePaymentItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeePaymentItem value)  $default,){
final _that = this;
switch (_that) {
case _FeePaymentItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeePaymentItem value)?  $default,){
final _that = this;
switch (_that) {
case _FeePaymentItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'fee_allocation_id')  String feeAllocationId, @JsonKey(name: 'receipt_number')  String receiptNumber, @JsonKey(name: 'amount_paid')  double amountPaid, @JsonKey(name: 'payment_mode')  String paymentMode, @JsonKey(name: 'transaction_ref')  String? transactionRef, @JsonKey(name: 'payment_date')  DateTime paymentDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeePaymentItem() when $default != null:
return $default(_that.id,_that.feeAllocationId,_that.receiptNumber,_that.amountPaid,_that.paymentMode,_that.transactionRef,_that.paymentDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'fee_allocation_id')  String feeAllocationId, @JsonKey(name: 'receipt_number')  String receiptNumber, @JsonKey(name: 'amount_paid')  double amountPaid, @JsonKey(name: 'payment_mode')  String paymentMode, @JsonKey(name: 'transaction_ref')  String? transactionRef, @JsonKey(name: 'payment_date')  DateTime paymentDate)  $default,) {final _that = this;
switch (_that) {
case _FeePaymentItem():
return $default(_that.id,_that.feeAllocationId,_that.receiptNumber,_that.amountPaid,_that.paymentMode,_that.transactionRef,_that.paymentDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'fee_allocation_id')  String feeAllocationId, @JsonKey(name: 'receipt_number')  String receiptNumber, @JsonKey(name: 'amount_paid')  double amountPaid, @JsonKey(name: 'payment_mode')  String paymentMode, @JsonKey(name: 'transaction_ref')  String? transactionRef, @JsonKey(name: 'payment_date')  DateTime paymentDate)?  $default,) {final _that = this;
switch (_that) {
case _FeePaymentItem() when $default != null:
return $default(_that.id,_that.feeAllocationId,_that.receiptNumber,_that.amountPaid,_that.paymentMode,_that.transactionRef,_that.paymentDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeePaymentItem implements FeePaymentItem {
  const _FeePaymentItem({required this.id, @JsonKey(name: 'fee_allocation_id') required this.feeAllocationId, @JsonKey(name: 'receipt_number') required this.receiptNumber, @JsonKey(name: 'amount_paid') required this.amountPaid, @JsonKey(name: 'payment_mode') this.paymentMode = 'cash', @JsonKey(name: 'transaction_ref') this.transactionRef, @JsonKey(name: 'payment_date') required this.paymentDate});
  factory _FeePaymentItem.fromJson(Map<String, dynamic> json) => _$FeePaymentItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'fee_allocation_id') final  String feeAllocationId;
@override@JsonKey(name: 'receipt_number') final  String receiptNumber;
@override@JsonKey(name: 'amount_paid') final  double amountPaid;
@override@JsonKey(name: 'payment_mode') final  String paymentMode;
@override@JsonKey(name: 'transaction_ref') final  String? transactionRef;
@override@JsonKey(name: 'payment_date') final  DateTime paymentDate;

/// Create a copy of FeePaymentItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeePaymentItemCopyWith<_FeePaymentItem> get copyWith => __$FeePaymentItemCopyWithImpl<_FeePaymentItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeePaymentItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeePaymentItem&&(identical(other.id, id) || other.id == id)&&(identical(other.feeAllocationId, feeAllocationId) || other.feeAllocationId == feeAllocationId)&&(identical(other.receiptNumber, receiptNumber) || other.receiptNumber == receiptNumber)&&(identical(other.amountPaid, amountPaid) || other.amountPaid == amountPaid)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.transactionRef, transactionRef) || other.transactionRef == transactionRef)&&(identical(other.paymentDate, paymentDate) || other.paymentDate == paymentDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,feeAllocationId,receiptNumber,amountPaid,paymentMode,transactionRef,paymentDate);

@override
String toString() {
  return 'FeePaymentItem(id: $id, feeAllocationId: $feeAllocationId, receiptNumber: $receiptNumber, amountPaid: $amountPaid, paymentMode: $paymentMode, transactionRef: $transactionRef, paymentDate: $paymentDate)';
}


}

/// @nodoc
abstract mixin class _$FeePaymentItemCopyWith<$Res> implements $FeePaymentItemCopyWith<$Res> {
  factory _$FeePaymentItemCopyWith(_FeePaymentItem value, $Res Function(_FeePaymentItem) _then) = __$FeePaymentItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'fee_allocation_id') String feeAllocationId,@JsonKey(name: 'receipt_number') String receiptNumber,@JsonKey(name: 'amount_paid') double amountPaid,@JsonKey(name: 'payment_mode') String paymentMode,@JsonKey(name: 'transaction_ref') String? transactionRef,@JsonKey(name: 'payment_date') DateTime paymentDate
});




}
/// @nodoc
class __$FeePaymentItemCopyWithImpl<$Res>
    implements _$FeePaymentItemCopyWith<$Res> {
  __$FeePaymentItemCopyWithImpl(this._self, this._then);

  final _FeePaymentItem _self;
  final $Res Function(_FeePaymentItem) _then;

/// Create a copy of FeePaymentItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? feeAllocationId = null,Object? receiptNumber = null,Object? amountPaid = null,Object? paymentMode = null,Object? transactionRef = freezed,Object? paymentDate = null,}) {
  return _then(_FeePaymentItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,feeAllocationId: null == feeAllocationId ? _self.feeAllocationId : feeAllocationId // ignore: cast_nullable_to_non_nullable
as String,receiptNumber: null == receiptNumber ? _self.receiptNumber : receiptNumber // ignore: cast_nullable_to_non_nullable
as String,amountPaid: null == amountPaid ? _self.amountPaid : amountPaid // ignore: cast_nullable_to_non_nullable
as double,paymentMode: null == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as String,transactionRef: freezed == transactionRef ? _self.transactionRef : transactionRef // ignore: cast_nullable_to_non_nullable
as String?,paymentDate: null == paymentDate ? _self.paymentDate : paymentDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$AnnouncementItem {

 String get id;@JsonKey(name: 'college_id') String get collegeId; String get title; String get body;@JsonKey(name: 'target_scope') String get targetScope; String get priority;@JsonKey(name: 'attachment_url') String? get attachmentUrl;@JsonKey(name: 'published_at') DateTime get publishedAt;
/// Create a copy of AnnouncementItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnnouncementItemCopyWith<AnnouncementItem> get copyWith => _$AnnouncementItemCopyWithImpl<AnnouncementItem>(this as AnnouncementItem, _$identity);

  /// Serializes this AnnouncementItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnnouncementItem&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.targetScope, targetScope) || other.targetScope == targetScope)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.attachmentUrl, attachmentUrl) || other.attachmentUrl == attachmentUrl)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,title,body,targetScope,priority,attachmentUrl,publishedAt);

@override
String toString() {
  return 'AnnouncementItem(id: $id, collegeId: $collegeId, title: $title, body: $body, targetScope: $targetScope, priority: $priority, attachmentUrl: $attachmentUrl, publishedAt: $publishedAt)';
}


}

/// @nodoc
abstract mixin class $AnnouncementItemCopyWith<$Res>  {
  factory $AnnouncementItemCopyWith(AnnouncementItem value, $Res Function(AnnouncementItem) _then) = _$AnnouncementItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId, String title, String body,@JsonKey(name: 'target_scope') String targetScope, String priority,@JsonKey(name: 'attachment_url') String? attachmentUrl,@JsonKey(name: 'published_at') DateTime publishedAt
});




}
/// @nodoc
class _$AnnouncementItemCopyWithImpl<$Res>
    implements $AnnouncementItemCopyWith<$Res> {
  _$AnnouncementItemCopyWithImpl(this._self, this._then);

  final AnnouncementItem _self;
  final $Res Function(AnnouncementItem) _then;

/// Create a copy of AnnouncementItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? collegeId = null,Object? title = null,Object? body = null,Object? targetScope = null,Object? priority = null,Object? attachmentUrl = freezed,Object? publishedAt = null,}) {
  return _then(AnnouncementItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,targetScope: null == targetScope ? _self.targetScope : targetScope // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as String,attachmentUrl: freezed == attachmentUrl ? _self.attachmentUrl : attachmentUrl // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AnnouncementItem].
extension AnnouncementItemPatterns on AnnouncementItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnnouncementItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnnouncementItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnnouncementItem value)  $default,){
final _that = this;
switch (_that) {
case _AnnouncementItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnnouncementItem value)?  $default,){
final _that = this;
switch (_that) {
case _AnnouncementItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId,  String title,  String body, @JsonKey(name: 'target_scope')  String targetScope,  String priority, @JsonKey(name: 'attachment_url')  String? attachmentUrl, @JsonKey(name: 'published_at')  DateTime publishedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnnouncementItem() when $default != null:
return $default(_that.id,_that.collegeId,_that.title,_that.body,_that.targetScope,_that.priority,_that.attachmentUrl,_that.publishedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'college_id')  String collegeId,  String title,  String body, @JsonKey(name: 'target_scope')  String targetScope,  String priority, @JsonKey(name: 'attachment_url')  String? attachmentUrl, @JsonKey(name: 'published_at')  DateTime publishedAt)  $default,) {final _that = this;
switch (_that) {
case _AnnouncementItem():
return $default(_that.id,_that.collegeId,_that.title,_that.body,_that.targetScope,_that.priority,_that.attachmentUrl,_that.publishedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'college_id')  String collegeId,  String title,  String body, @JsonKey(name: 'target_scope')  String targetScope,  String priority, @JsonKey(name: 'attachment_url')  String? attachmentUrl, @JsonKey(name: 'published_at')  DateTime publishedAt)?  $default,) {final _that = this;
switch (_that) {
case _AnnouncementItem() when $default != null:
return $default(_that.id,_that.collegeId,_that.title,_that.body,_that.targetScope,_that.priority,_that.attachmentUrl,_that.publishedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnnouncementItem implements AnnouncementItem {
  const _AnnouncementItem({required this.id, @JsonKey(name: 'college_id') required this.collegeId, required this.title, required this.body, @JsonKey(name: 'target_scope') this.targetScope = 'all', this.priority = 'normal', @JsonKey(name: 'attachment_url') this.attachmentUrl, @JsonKey(name: 'published_at') required this.publishedAt});
  factory _AnnouncementItem.fromJson(Map<String, dynamic> json) => _$AnnouncementItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'college_id') final  String collegeId;
@override final  String title;
@override final  String body;
@override@JsonKey(name: 'target_scope') final  String targetScope;
@override@JsonKey() final  String priority;
@override@JsonKey(name: 'attachment_url') final  String? attachmentUrl;
@override@JsonKey(name: 'published_at') final  DateTime publishedAt;

/// Create a copy of AnnouncementItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnnouncementItemCopyWith<_AnnouncementItem> get copyWith => __$AnnouncementItemCopyWithImpl<_AnnouncementItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AnnouncementItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnnouncementItem&&(identical(other.id, id) || other.id == id)&&(identical(other.collegeId, collegeId) || other.collegeId == collegeId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.targetScope, targetScope) || other.targetScope == targetScope)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.attachmentUrl, attachmentUrl) || other.attachmentUrl == attachmentUrl)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,collegeId,title,body,targetScope,priority,attachmentUrl,publishedAt);

@override
String toString() {
  return 'AnnouncementItem(id: $id, collegeId: $collegeId, title: $title, body: $body, targetScope: $targetScope, priority: $priority, attachmentUrl: $attachmentUrl, publishedAt: $publishedAt)';
}


}

/// @nodoc
abstract mixin class _$AnnouncementItemCopyWith<$Res> implements $AnnouncementItemCopyWith<$Res> {
  factory _$AnnouncementItemCopyWith(_AnnouncementItem value, $Res Function(_AnnouncementItem) _then) = __$AnnouncementItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'college_id') String collegeId, String title, String body,@JsonKey(name: 'target_scope') String targetScope, String priority,@JsonKey(name: 'attachment_url') String? attachmentUrl,@JsonKey(name: 'published_at') DateTime publishedAt
});




}
/// @nodoc
class __$AnnouncementItemCopyWithImpl<$Res>
    implements _$AnnouncementItemCopyWith<$Res> {
  __$AnnouncementItemCopyWithImpl(this._self, this._then);

  final _AnnouncementItem _self;
  final $Res Function(_AnnouncementItem) _then;

/// Create a copy of AnnouncementItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? collegeId = null,Object? title = null,Object? body = null,Object? targetScope = null,Object? priority = null,Object? attachmentUrl = freezed,Object? publishedAt = null,}) {
  return _then(_AnnouncementItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,collegeId: null == collegeId ? _self.collegeId : collegeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,targetScope: null == targetScope ? _self.targetScope : targetScope // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as String,attachmentUrl: freezed == attachmentUrl ? _self.attachmentUrl : attachmentUrl // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$IssuedCertificateItem {

 String get id;@JsonKey(name: 'template_id') String get templateId;@JsonKey(name: 'student_id') String get studentId;@JsonKey(name: 'certificate_number') String get certificateNumber;@JsonKey(name: 'verification_token') String get verificationToken;@JsonKey(name: 'issue_date') DateTime get issueDate;@JsonKey(name: 'rendered_pdf_path') String? get renderedPdfPath;@JsonKey(name: 'is_revoked') bool get isRevoked;@JsonKey(name: 'certificate_templates') Map<String, dynamic>? get certificateTemplates;
/// Create a copy of IssuedCertificateItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IssuedCertificateItemCopyWith<IssuedCertificateItem> get copyWith => _$IssuedCertificateItemCopyWithImpl<IssuedCertificateItem>(this as IssuedCertificateItem, _$identity);

  /// Serializes this IssuedCertificateItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IssuedCertificateItem&&(identical(other.id, id) || other.id == id)&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.certificateNumber, certificateNumber) || other.certificateNumber == certificateNumber)&&(identical(other.verificationToken, verificationToken) || other.verificationToken == verificationToken)&&(identical(other.issueDate, issueDate) || other.issueDate == issueDate)&&(identical(other.renderedPdfPath, renderedPdfPath) || other.renderedPdfPath == renderedPdfPath)&&(identical(other.isRevoked, isRevoked) || other.isRevoked == isRevoked)&&const DeepCollectionEquality().equals(other.certificateTemplates, certificateTemplates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,templateId,studentId,certificateNumber,verificationToken,issueDate,renderedPdfPath,isRevoked,const DeepCollectionEquality().hash(certificateTemplates));

@override
String toString() {
  return 'IssuedCertificateItem(id: $id, templateId: $templateId, studentId: $studentId, certificateNumber: $certificateNumber, verificationToken: $verificationToken, issueDate: $issueDate, renderedPdfPath: $renderedPdfPath, isRevoked: $isRevoked, certificateTemplates: $certificateTemplates)';
}


}

/// @nodoc
abstract mixin class $IssuedCertificateItemCopyWith<$Res>  {
  factory $IssuedCertificateItemCopyWith(IssuedCertificateItem value, $Res Function(IssuedCertificateItem) _then) = _$IssuedCertificateItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'template_id') String templateId,@JsonKey(name: 'student_id') String studentId,@JsonKey(name: 'certificate_number') String certificateNumber,@JsonKey(name: 'verification_token') String verificationToken,@JsonKey(name: 'issue_date') DateTime issueDate,@JsonKey(name: 'rendered_pdf_path') String? renderedPdfPath,@JsonKey(name: 'is_revoked') bool isRevoked,@JsonKey(name: 'certificate_templates') Map<String, dynamic>? certificateTemplates
});




}
/// @nodoc
class _$IssuedCertificateItemCopyWithImpl<$Res>
    implements $IssuedCertificateItemCopyWith<$Res> {
  _$IssuedCertificateItemCopyWithImpl(this._self, this._then);

  final IssuedCertificateItem _self;
  final $Res Function(IssuedCertificateItem) _then;

/// Create a copy of IssuedCertificateItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? templateId = null,Object? studentId = null,Object? certificateNumber = null,Object? verificationToken = null,Object? issueDate = null,Object? renderedPdfPath = freezed,Object? isRevoked = null,Object? certificateTemplates = freezed,}) {
  return _then(IssuedCertificateItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,certificateNumber: null == certificateNumber ? _self.certificateNumber : certificateNumber // ignore: cast_nullable_to_non_nullable
as String,verificationToken: null == verificationToken ? _self.verificationToken : verificationToken // ignore: cast_nullable_to_non_nullable
as String,issueDate: null == issueDate ? _self.issueDate : issueDate // ignore: cast_nullable_to_non_nullable
as DateTime,renderedPdfPath: freezed == renderedPdfPath ? _self.renderedPdfPath : renderedPdfPath // ignore: cast_nullable_to_non_nullable
as String?,isRevoked: null == isRevoked ? _self.isRevoked : isRevoked // ignore: cast_nullable_to_non_nullable
as bool,certificateTemplates: freezed == certificateTemplates ? _self.certificateTemplates : certificateTemplates // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [IssuedCertificateItem].
extension IssuedCertificateItemPatterns on IssuedCertificateItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IssuedCertificateItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IssuedCertificateItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IssuedCertificateItem value)  $default,){
final _that = this;
switch (_that) {
case _IssuedCertificateItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IssuedCertificateItem value)?  $default,){
final _that = this;
switch (_that) {
case _IssuedCertificateItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'certificate_number')  String certificateNumber, @JsonKey(name: 'verification_token')  String verificationToken, @JsonKey(name: 'issue_date')  DateTime issueDate, @JsonKey(name: 'rendered_pdf_path')  String? renderedPdfPath, @JsonKey(name: 'is_revoked')  bool isRevoked, @JsonKey(name: 'certificate_templates')  Map<String, dynamic>? certificateTemplates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IssuedCertificateItem() when $default != null:
return $default(_that.id,_that.templateId,_that.studentId,_that.certificateNumber,_that.verificationToken,_that.issueDate,_that.renderedPdfPath,_that.isRevoked,_that.certificateTemplates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'certificate_number')  String certificateNumber, @JsonKey(name: 'verification_token')  String verificationToken, @JsonKey(name: 'issue_date')  DateTime issueDate, @JsonKey(name: 'rendered_pdf_path')  String? renderedPdfPath, @JsonKey(name: 'is_revoked')  bool isRevoked, @JsonKey(name: 'certificate_templates')  Map<String, dynamic>? certificateTemplates)  $default,) {final _that = this;
switch (_that) {
case _IssuedCertificateItem():
return $default(_that.id,_that.templateId,_that.studentId,_that.certificateNumber,_that.verificationToken,_that.issueDate,_that.renderedPdfPath,_that.isRevoked,_that.certificateTemplates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'student_id')  String studentId, @JsonKey(name: 'certificate_number')  String certificateNumber, @JsonKey(name: 'verification_token')  String verificationToken, @JsonKey(name: 'issue_date')  DateTime issueDate, @JsonKey(name: 'rendered_pdf_path')  String? renderedPdfPath, @JsonKey(name: 'is_revoked')  bool isRevoked, @JsonKey(name: 'certificate_templates')  Map<String, dynamic>? certificateTemplates)?  $default,) {final _that = this;
switch (_that) {
case _IssuedCertificateItem() when $default != null:
return $default(_that.id,_that.templateId,_that.studentId,_that.certificateNumber,_that.verificationToken,_that.issueDate,_that.renderedPdfPath,_that.isRevoked,_that.certificateTemplates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _IssuedCertificateItem implements IssuedCertificateItem {
  const _IssuedCertificateItem({required this.id, @JsonKey(name: 'template_id') required this.templateId, @JsonKey(name: 'student_id') required this.studentId, @JsonKey(name: 'certificate_number') required this.certificateNumber, @JsonKey(name: 'verification_token') required this.verificationToken, @JsonKey(name: 'issue_date') required this.issueDate, @JsonKey(name: 'rendered_pdf_path') this.renderedPdfPath, @JsonKey(name: 'is_revoked') this.isRevoked = false, @JsonKey(name: 'certificate_templates')  Map<String, dynamic>? certificateTemplates}): _certificateTemplates = certificateTemplates;
  factory _IssuedCertificateItem.fromJson(Map<String, dynamic> json) => _$IssuedCertificateItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'template_id') final  String templateId;
@override@JsonKey(name: 'student_id') final  String studentId;
@override@JsonKey(name: 'certificate_number') final  String certificateNumber;
@override@JsonKey(name: 'verification_token') final  String verificationToken;
@override@JsonKey(name: 'issue_date') final  DateTime issueDate;
@override@JsonKey(name: 'rendered_pdf_path') final  String? renderedPdfPath;
@override@JsonKey(name: 'is_revoked') final  bool isRevoked;
 final  Map<String, dynamic>? _certificateTemplates;
@override@JsonKey(name: 'certificate_templates') Map<String, dynamic>? get certificateTemplates {
  final value = _certificateTemplates;
  if (value == null) return null;
  if (_certificateTemplates is EqualUnmodifiableMapView) return _certificateTemplates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of IssuedCertificateItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IssuedCertificateItemCopyWith<_IssuedCertificateItem> get copyWith => __$IssuedCertificateItemCopyWithImpl<_IssuedCertificateItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IssuedCertificateItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _IssuedCertificateItem&&(identical(other.id, id) || other.id == id)&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.certificateNumber, certificateNumber) || other.certificateNumber == certificateNumber)&&(identical(other.verificationToken, verificationToken) || other.verificationToken == verificationToken)&&(identical(other.issueDate, issueDate) || other.issueDate == issueDate)&&(identical(other.renderedPdfPath, renderedPdfPath) || other.renderedPdfPath == renderedPdfPath)&&(identical(other.isRevoked, isRevoked) || other.isRevoked == isRevoked)&&const DeepCollectionEquality().equals(other._certificateTemplates, _certificateTemplates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,templateId,studentId,certificateNumber,verificationToken,issueDate,renderedPdfPath,isRevoked,const DeepCollectionEquality().hash(_certificateTemplates));

@override
String toString() {
  return 'IssuedCertificateItem(id: $id, templateId: $templateId, studentId: $studentId, certificateNumber: $certificateNumber, verificationToken: $verificationToken, issueDate: $issueDate, renderedPdfPath: $renderedPdfPath, isRevoked: $isRevoked, certificateTemplates: $certificateTemplates)';
}


}

/// @nodoc
abstract mixin class _$IssuedCertificateItemCopyWith<$Res> implements $IssuedCertificateItemCopyWith<$Res> {
  factory _$IssuedCertificateItemCopyWith(_IssuedCertificateItem value, $Res Function(_IssuedCertificateItem) _then) = __$IssuedCertificateItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'template_id') String templateId,@JsonKey(name: 'student_id') String studentId,@JsonKey(name: 'certificate_number') String certificateNumber,@JsonKey(name: 'verification_token') String verificationToken,@JsonKey(name: 'issue_date') DateTime issueDate,@JsonKey(name: 'rendered_pdf_path') String? renderedPdfPath,@JsonKey(name: 'is_revoked') bool isRevoked,@JsonKey(name: 'certificate_templates') Map<String, dynamic>? certificateTemplates
});




}
/// @nodoc
class __$IssuedCertificateItemCopyWithImpl<$Res>
    implements _$IssuedCertificateItemCopyWith<$Res> {
  __$IssuedCertificateItemCopyWithImpl(this._self, this._then);

  final _IssuedCertificateItem _self;
  final $Res Function(_IssuedCertificateItem) _then;

/// Create a copy of IssuedCertificateItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? templateId = null,Object? studentId = null,Object? certificateNumber = null,Object? verificationToken = null,Object? issueDate = null,Object? renderedPdfPath = freezed,Object? isRevoked = null,Object? certificateTemplates = freezed,}) {
  return _then(_IssuedCertificateItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,certificateNumber: null == certificateNumber ? _self.certificateNumber : certificateNumber // ignore: cast_nullable_to_non_nullable
as String,verificationToken: null == verificationToken ? _self.verificationToken : verificationToken // ignore: cast_nullable_to_non_nullable
as String,issueDate: null == issueDate ? _self.issueDate : issueDate // ignore: cast_nullable_to_non_nullable
as DateTime,renderedPdfPath: freezed == renderedPdfPath ? _self.renderedPdfPath : renderedPdfPath // ignore: cast_nullable_to_non_nullable
as String?,isRevoked: null == isRevoked ? _self.isRevoked : isRevoked // ignore: cast_nullable_to_non_nullable
as bool,certificateTemplates: freezed == certificateTemplates ? _self._certificateTemplates : certificateTemplates // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on
