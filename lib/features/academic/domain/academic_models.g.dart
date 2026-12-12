// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'academic_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AcademicYear _$AcademicYearFromJson(Map<String, dynamic> json) =>
    _AcademicYear(
      id: json['id'] as String,
      collegeId: json['college_id'] as String,
      name: json['name'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      isCurrent: json['is_current'] as bool? ?? false,
      isArchived: json['is_archived'] as bool? ?? false,
    );

Map<String, dynamic> _$AcademicYearToJson(_AcademicYear instance) =>
    <String, dynamic>{
      'id': instance.id,
      'college_id': instance.collegeId,
      'name': instance.name,
      'start_date': instance.startDate.toIso8601String(),
      'end_date': instance.endDate.toIso8601String(),
      'is_current': instance.isCurrent,
      'is_archived': instance.isArchived,
    };

_Term _$TermFromJson(Map<String, dynamic> json) => _Term(
  id: json['id'] as String,
  academicYearId: json['academic_year_id'] as String,
  collegeId: json['college_id'] as String,
  name: json['name'] as String,
  termNumber: (json['term_number'] as num).toInt(),
  startDate: DateTime.parse(json['start_date'] as String),
  endDate: DateTime.parse(json['end_date'] as String),
  isCurrent: json['is_current'] as bool? ?? false,
);

Map<String, dynamic> _$TermToJson(_Term instance) => <String, dynamic>{
  'id': instance.id,
  'academic_year_id': instance.academicYearId,
  'college_id': instance.collegeId,
  'name': instance.name,
  'term_number': instance.termNumber,
  'start_date': instance.startDate.toIso8601String(),
  'end_date': instance.endDate.toIso8601String(),
  'is_current': instance.isCurrent,
};

_Department _$DepartmentFromJson(Map<String, dynamic> json) => _Department(
  id: json['id'] as String,
  collegeId: json['college_id'] as String,
  name: json['name'] as String,
  code: json['code'] as String,
  hodFacultyId: json['hod_faculty_id'] as String?,
);

Map<String, dynamic> _$DepartmentToJson(_Department instance) =>
    <String, dynamic>{
      'id': instance.id,
      'college_id': instance.collegeId,
      'name': instance.name,
      'code': instance.code,
      'hod_faculty_id': instance.hodFacultyId,
    };

_Program _$ProgramFromJson(Map<String, dynamic> json) => _Program(
  id: json['id'] as String,
  departmentId: json['department_id'] as String,
  collegeId: json['college_id'] as String,
  name: json['name'] as String,
  code: json['code'] as String,
  durationYears: (json['duration_years'] as num?)?.toInt() ?? 4,
  totalSemesters: (json['total_semesters'] as num?)?.toInt() ?? 8,
);

Map<String, dynamic> _$ProgramToJson(_Program instance) => <String, dynamic>{
  'id': instance.id,
  'department_id': instance.departmentId,
  'college_id': instance.collegeId,
  'name': instance.name,
  'code': instance.code,
  'duration_years': instance.durationYears,
  'total_semesters': instance.totalSemesters,
};

_AcademicClass _$AcademicClassFromJson(Map<String, dynamic> json) =>
    _AcademicClass(
      id: json['id'] as String,
      programId: json['program_id'] as String,
      academicYearId: json['academic_year_id'] as String,
      collegeId: json['college_id'] as String,
      name: json['name'] as String,
      yearNumber: (json['year_number'] as num).toInt(),
    );

Map<String, dynamic> _$AcademicClassToJson(_AcademicClass instance) =>
    <String, dynamic>{
      'id': instance.id,
      'program_id': instance.programId,
      'academic_year_id': instance.academicYearId,
      'college_id': instance.collegeId,
      'name': instance.name,
      'year_number': instance.yearNumber,
    };

_Section _$SectionFromJson(Map<String, dynamic> json) => _Section(
  id: json['id'] as String,
  classId: json['class_id'] as String,
  collegeId: json['college_id'] as String,
  name: json['name'] as String,
  capacity: (json['capacity'] as num?)?.toInt() ?? 60,
  classTeacherFacultyId: json['class_teacher_faculty_id'] as String?,
);

Map<String, dynamic> _$SectionToJson(_Section instance) => <String, dynamic>{
  'id': instance.id,
  'class_id': instance.classId,
  'college_id': instance.collegeId,
  'name': instance.name,
  'capacity': instance.capacity,
  'class_teacher_faculty_id': instance.classTeacherFacultyId,
};

_Subject _$SubjectFromJson(Map<String, dynamic> json) => _Subject(
  id: json['id'] as String,
  collegeId: json['college_id'] as String,
  departmentId: json['department_id'] as String,
  name: json['name'] as String,
  code: json['code'] as String,
  type: json['type'] as String? ?? 'theory',
  credits: (json['credits'] as num?)?.toDouble() ?? 3.0,
  syllabusSummary: json['syllabus_summary'] as String?,
);

Map<String, dynamic> _$SubjectToJson(_Subject instance) => <String, dynamic>{
  'id': instance.id,
  'college_id': instance.collegeId,
  'department_id': instance.departmentId,
  'name': instance.name,
  'code': instance.code,
  'type': instance.type,
  'credits': instance.credits,
  'syllabus_summary': instance.syllabusSummary,
};

_FacultyMember _$FacultyMemberFromJson(Map<String, dynamic> json) =>
    _FacultyMember(
      id: json['id'] as String,
      profileId: json['profile_id'] as String,
      collegeId: json['college_id'] as String,
      departmentId: json['department_id'] as String,
      employeeId: json['employee_id'] as String,
      designation: json['designation'] as String? ?? 'Assistant Professor',
      qualification: json['qualification'] as String?,
      specialization: json['specialization'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      profiles: json['profiles'] as Map<String, dynamic>?,
      departments: json['departments'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$FacultyMemberToJson(_FacultyMember instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profile_id': instance.profileId,
      'college_id': instance.collegeId,
      'department_id': instance.departmentId,
      'employee_id': instance.employeeId,
      'designation': instance.designation,
      'qualification': instance.qualification,
      'specialization': instance.specialization,
      'is_active': instance.isActive,
      'profiles': instance.profiles,
      'departments': instance.departments,
    };

_StudentRecord _$StudentRecordFromJson(Map<String, dynamic> json) =>
    _StudentRecord(
      id: json['id'] as String,
      profileId: json['profile_id'] as String,
      collegeId: json['college_id'] as String,
      pinNumber: json['pin_number'] as String,
      admissionNumber: json['admission_number'] as String?,
      parentName: json['parent_name'] as String?,
      parentPhone: json['parent_phone'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      profiles: json['profiles'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$StudentRecordToJson(_StudentRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profile_id': instance.profileId,
      'college_id': instance.collegeId,
      'pin_number': instance.pinNumber,
      'admission_number': instance.admissionNumber,
      'parent_name': instance.parentName,
      'parent_phone': instance.parentPhone,
      'is_active': instance.isActive,
      'profiles': instance.profiles,
    };

_BulkImportResult _$BulkImportResultFromJson(Map<String, dynamic> json) =>
    _BulkImportResult(
      jobId: json['job_id'] as String,
      status: json['status'] as String,
      total: (json['total'] as num).toInt(),
      success: (json['success'] as num).toInt(),
      errors: (json['errors'] as num).toInt(),
      errorDetails:
          (json['error_details'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$BulkImportResultToJson(_BulkImportResult instance) =>
    <String, dynamic>{
      'job_id': instance.jobId,
      'status': instance.status,
      'total': instance.total,
      'success': instance.success,
      'errors': instance.errors,
      'error_details': instance.errorDetails,
    };
