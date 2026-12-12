import 'package:freezed_annotation/freezed_annotation.dart';

part 'academic_models.freezed.dart';
part 'academic_models.g.dart';

@freezed
abstract class AcademicYear with _$AcademicYear {
  const factory AcademicYear({
    required String id,
    @JsonKey(name: 'college_id') required String collegeId,
    required String name,
    @JsonKey(name: 'start_date') required DateTime startDate,
    @JsonKey(name: 'end_date') required DateTime endDate,
    @JsonKey(name: 'is_current') @Default(false) bool isCurrent,
    @JsonKey(name: 'is_archived') @Default(false) bool isArchived,
  }) = _AcademicYear;

  factory AcademicYear.fromJson(Map<String, dynamic> json) =>
      _$AcademicYearFromJson(json);
}

@freezed
abstract class Term with _$Term {
  const factory Term({
    required String id,
    @JsonKey(name: 'academic_year_id') required String academicYearId,
    @JsonKey(name: 'college_id') required String collegeId,
    required String name,
    @JsonKey(name: 'term_number') required int termNumber,
    @JsonKey(name: 'start_date') required DateTime startDate,
    @JsonKey(name: 'end_date') required DateTime endDate,
    @JsonKey(name: 'is_current') @Default(false) bool isCurrent,
  }) = _Term;

  factory Term.fromJson(Map<String, dynamic> json) => _$TermFromJson(json);
}

@freezed
abstract class Department with _$Department {
  const factory Department({
    required String id,
    @JsonKey(name: 'college_id') required String collegeId,
    required String name,
    required String code,
    @JsonKey(name: 'hod_faculty_id') String? hodFacultyId,
  }) = _Department;

  factory Department.fromJson(Map<String, dynamic> json) =>
      _$DepartmentFromJson(json);
}

@freezed
abstract class Program with _$Program {
  const factory Program({
    required String id,
    @JsonKey(name: 'department_id') required String departmentId,
    @JsonKey(name: 'college_id') required String collegeId,
    required String name,
    required String code,
    @JsonKey(name: 'duration_years') @Default(4) int durationYears,
    @JsonKey(name: 'total_semesters') @Default(8) int totalSemesters,
  }) = _Program;

  factory Program.fromJson(Map<String, dynamic> json) =>
      _$ProgramFromJson(json);
}

@freezed
abstract class AcademicClass with _$AcademicClass {
  const factory AcademicClass({
    required String id,
    @JsonKey(name: 'program_id') required String programId,
    @JsonKey(name: 'academic_year_id') required String academicYearId,
    @JsonKey(name: 'college_id') required String collegeId,
    required String name,
    @JsonKey(name: 'year_number') required int yearNumber,
  }) = _AcademicClass;

  factory AcademicClass.fromJson(Map<String, dynamic> json) =>
      _$AcademicClassFromJson(json);
}

@freezed
abstract class Section with _$Section {
  const factory Section({
    required String id,
    @JsonKey(name: 'class_id') required String classId,
    @JsonKey(name: 'college_id') required String collegeId,
    required String name,
    @Default(60) int capacity,
    @JsonKey(name: 'class_teacher_faculty_id') String? classTeacherFacultyId,
  }) = _Section;

  factory Section.fromJson(Map<String, dynamic> json) =>
      _$SectionFromJson(json);
}

@freezed
abstract class Subject with _$Subject {
  const factory Subject({
    required String id,
    @JsonKey(name: 'college_id') required String collegeId,
    @JsonKey(name: 'department_id') required String departmentId,
    required String name,
    required String code,
    @Default('theory') String type,
    @Default(3.0) double credits,
    @JsonKey(name: 'syllabus_summary') String? syllabusSummary,
  }) = _Subject;

  factory Subject.fromJson(Map<String, dynamic> json) =>
      _$SubjectFromJson(json);
}

@freezed
abstract class FacultyMember with _$FacultyMember {
  const factory FacultyMember({
    required String id,
    @JsonKey(name: 'profile_id') required String profileId,
    @JsonKey(name: 'college_id') required String collegeId,
    @JsonKey(name: 'department_id') required String departmentId,
    @JsonKey(name: 'employee_id') required String employeeId,
    @Default('Assistant Professor') String designation,
    String? qualification,
    String? specialization,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    Map<String, dynamic>? profiles,
    Map<String, dynamic>? departments,
  }) = _FacultyMember;

  factory FacultyMember.fromJson(Map<String, dynamic> json) =>
      _$FacultyMemberFromJson(json);
}

@freezed
abstract class StudentRecord with _$StudentRecord {
  const factory StudentRecord({
    required String id,
    @JsonKey(name: 'profile_id') required String profileId,
    @JsonKey(name: 'college_id') required String collegeId,
    @JsonKey(name: 'pin_number') required String pinNumber,
    @JsonKey(name: 'admission_number') String? admissionNumber,
    @JsonKey(name: 'parent_name') String? parentName,
    @JsonKey(name: 'parent_phone') String? parentPhone,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    Map<String, dynamic>? profiles,
  }) = _StudentRecord;

  factory StudentRecord.fromJson(Map<String, dynamic> json) =>
      _$StudentRecordFromJson(json);
}

@freezed
abstract class BulkImportResult with _$BulkImportResult {
  const factory BulkImportResult({
    @JsonKey(name: 'job_id') required String jobId,
    required String status,
    required int total,
    required int success,
    required int errors,
    @JsonKey(name: 'error_details') @Default([]) List<Map<String, dynamic>> errorDetails,
  }) = _BulkImportResult;

  factory BulkImportResult.fromJson(Map<String, dynamic> json) =>
      _$BulkImportResultFromJson(json);
}
