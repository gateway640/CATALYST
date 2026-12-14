import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/app_failure.dart';
import '../domain/academic_models.dart';

final academicRepositoryProvider = Provider<AcademicRepository>((ref) {
  return AcademicRepository(Supabase.instance.client);
});

class AcademicRepository {
  final SupabaseClient _client;

  AcademicRepository(this._client);

  // --- School Profile & Setup Wizard ---
  Future<Map<String, dynamic>> fetchSchoolProfile(String schoolId) async {
    final res = await _client
        .from('schools')
        .select('*')
        .eq('id', schoolId)
        .single();
    return Map<String, dynamic>.from(res);
  }

  Future<List<Map<String, dynamic>>> fetchActiveSchools() async {
    final res = await _client
        .from('schools')
        .select('id, name, code, status, description')
        .isFilter('deleted_at', null)
        .eq('status', 'active')
        .order('name');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> updateSchoolProfile({
    required String schoolId,
    required String name,
    String? address,
    String? contactEmail,
    String? contactPhone,
    required double attendanceThresholdPct,
    required int attendanceEditWindowHours,
    int? setupStep,
    bool markSetupComplete = false,
  }) async {
    await _client.from('schools').update({
      'name': name.trim(),
      'address': address?.trim().isEmpty == true ? null : address?.trim(),
      'contact_email':
          contactEmail?.trim().isEmpty == true ? null : contactEmail?.trim(),
      'contact_phone':
          contactPhone?.trim().isEmpty == true ? null : contactPhone?.trim(),
      'attendance_threshold_pct': attendanceThresholdPct,
      'attendance_edit_window_hours': attendanceEditWindowHours,
      'setup_step': ?setupStep,
      if (markSetupComplete)
        'setup_completed_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', schoolId);
  }

  // --- Academic Years & Terms ---
  Future<List<AcademicYear>> fetchAcademicYears(String schoolId) async {
    final query = _client.from('academic_years').select();
    final res = schoolId.isEmpty
        ? await query
            .isFilter('school_id', null)
            .order('start_date', ascending: false)
        : await query
            .or('school_id.is.null,school_id.eq.$schoolId')
            .order('start_date', ascending: false);
    return res.map((e) => AcademicYear.fromJson(e)).toList();
  }

  Future<AcademicYear> createAcademicYear({
    required String? schoolId,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    bool isCurrent = true,
  }) async {
    final res = await _client
        .from('academic_years')
        .insert({
          'school_id': (schoolId == null || schoolId.isEmpty) ? null : schoolId,
          'name': name.trim(),
          'start_date': startDate.toIso8601String().split('T').first,
          'end_date': endDate.toIso8601String().split('T').first,
          'is_current': isCurrent,
        })
        .select()
        .single();
    return AcademicYear.fromJson(res);
  }

  Future<List<Term>> fetchTerms(String schoolId) async {
    final query = _client.from('terms').select();
    final res = schoolId.isEmpty
        ? await query.isFilter('school_id', null).order('term_number')
        : await query
            .or('school_id.is.null,school_id.eq.$schoolId')
            .order('term_number');
    return res.map((e) => Term.fromJson(e)).toList();
  }

  Future<Term> createTerm({
    required String? schoolId,
    required String academicYearId,
    required String name,
    required int termNumber,
    required DateTime startDate,
    required DateTime endDate,
    bool isCurrent = true,
  }) async {
    final res = await _client
        .from('terms')
        .insert({
          'school_id': (schoolId == null || schoolId.isEmpty) ? null : schoolId,
          'academic_year_id': academicYearId,
          'name': name.trim(),
          'term_number': termNumber,
          'start_date': startDate.toIso8601String().split('T').first,
          'end_date': endDate.toIso8601String().split('T').first,
          'is_current': isCurrent,
        })
        .select()
        .single();
    return Term.fromJson(res);
  }

  // --- Departments & Programs ---
  Future<List<Department>> fetchDepartments(String schoolId) async {
    final res = await _client
        .from('departments')
        .select()
        .eq('school_id', schoolId)
        .order('name');
    return res.map((e) => Department.fromJson(e)).toList();
  }

  Future<Department> createDepartment({
    required String schoolId,
    required String name,
    required String code,
  }) async {
    final res = await _client
        .from('departments')
        .insert({
          'school_id': schoolId,
          'name': name.trim(),
          'code': code.trim().toUpperCase(),
        })
        .select()
        .single();
    return Department.fromJson(res);
  }

  Future<List<Program>> fetchPrograms(String schoolId) async {
    final res = await _client
        .from('programs')
        .select()
        .eq('school_id', schoolId)
        .order('name');
    return res.map((e) => Program.fromJson(e)).toList();
  }

  Future<Program> createProgram({
    required String schoolId,
    required String departmentId,
    required String name,
    required String code,
    int durationYears = 4,
    int totalSemesters = 8,
  }) async {
    final res = await _client
        .from('programs')
        .insert({
          'school_id': schoolId,
          'department_id': departmentId,
          'name': name.trim(),
          'code': code.trim().toUpperCase(),
          'duration_years': durationYears,
          'total_semesters': totalSemesters,
        })
        .select()
        .single();
    return Program.fromJson(res);
  }

  // --- Classes, Sections & Rooms ---
  Future<List<AcademicClass>> fetchClasses(String schoolId) async {
    final res = await _client
        .from('classes')
        .select()
        .eq('school_id', schoolId)
        .order('year_number');
    return res.map((e) => AcademicClass.fromJson(e)).toList();
  }

  Future<AcademicClass> createClass({
    required String schoolId,
    required String programId,
    required String academicYearId,
    required String name,
    required int yearNumber,
  }) async {
    final res = await _client
        .from('classes')
        .insert({
          'school_id': schoolId,
          'program_id': programId,
          'academic_year_id': academicYearId,
          'name': name.trim(),
          'year_number': yearNumber,
        })
        .select()
        .single();
    return AcademicClass.fromJson(res);
  }

  Future<List<Section>> fetchSections(String schoolId) async {
    final res = await _client
        .from('sections')
        .select()
        .eq('school_id', schoolId)
        .order('name');
    return res.map((e) => Section.fromJson(e)).toList();
  }

  Future<Section> createSection({
    required String schoolId,
    required String classId,
    required String name,
    int capacity = 60,
  }) async {
    final res = await _client
        .from('sections')
        .insert({
          'school_id': schoolId,
          'class_id': classId,
          'name': name.trim(),
          'capacity': capacity,
        })
        .select()
        .single();
    return Section.fromJson(res);
  }

  Future<List<Map<String, dynamic>>> fetchRooms(String schoolId) async {
    final res = await _client
        .from('rooms')
        .select()
        .eq('school_id', schoolId)
        .order('name');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createRoom({
    required String schoolId,
    required String name,
    String? building,
    int capacity = 60,
  }) async {
    await _client.from('rooms').insert({
      'school_id': schoolId,
      'name': name.trim(),
      'building': building?.trim().isEmpty == true ? null : building?.trim(),
      'capacity': capacity,
    });
  }

  // --- Subjects & Syllabus Units ---
  Future<List<Subject>> fetchSubjects(String schoolId) async {
    final res = await _client
        .from('subjects')
        .select()
        .eq('school_id', schoolId)
        .order('code');
    return res.map((e) => Subject.fromJson(e)).toList();
  }

  Future<Subject> createSubject({
    required String schoolId,
    required String departmentId,
    required String name,
    required String code,
    String type = 'theory',
    double credits = 3.0,
    String? syllabusSummary,
  }) async {
    final res = await _client
        .from('subjects')
        .insert({
          'school_id': schoolId,
          'department_id': departmentId,
          'name': name.trim(),
          'code': code.trim().toUpperCase(),
          'type': type,
          'credits': credits,
          'syllabus_summary': syllabusSummary,
        })
        .select()
        .single();
    return Subject.fromJson(res);
  }

  Future<List<Map<String, dynamic>>> fetchSyllabusUnits(String subjectId) async {
    final res = await _client
        .from('syllabus_units')
        .select()
        .eq('subject_id', subjectId)
        .order('unit_number');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createSyllabusUnit({
    required String schoolId,
    required String subjectId,
    required int unitNumber,
    required String title,
    required List<String> topics,
    int hours = 8,
  }) async {
    await _client.from('syllabus_units').upsert({
      'school_id': schoolId,
      'subject_id': subjectId,
      'unit_number': unitNumber,
      'title': title.trim(),
      'topics_json': topics,
      'hours': hours,
    }, onConflict: 'subject_id,unit_number');
  }

  // --- Teaching Assignments ---
  Future<List<Map<String, dynamic>>> fetchTeachingAssignments(String schoolId) async {
    final res = await _client
        .from('teaching_assignments')
        .select('id, faculty_id, subject_id, section_id, term_id, faculty(employee_id, profiles(full_name)), subjects(name, code), sections(name, classes(name)), terms(name)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createTeachingAssignment({
    required String schoolId,
    required String facultyId,
    required String subjectId,
    required String sectionId,
    required String termId,
  }) async {
    await _client.from('teaching_assignments').upsert({
      'school_id': schoolId,
      'faculty_id': facultyId,
      'subject_id': subjectId,
      'section_id': sectionId,
      'term_id': termId,
    }, onConflict: 'subject_id,section_id,term_id');
  }

  // --- Holidays & Calendar ---
  Future<List<Map<String, dynamic>>> fetchHolidays(String schoolId) async {
    final query = _client.from('holidays').select();
    final res = schoolId.isEmpty
        ? await query.isFilter('school_id', null).order('holiday_date')
        : await query
            .or('school_id.is.null,school_id.eq.$schoolId')
            .order('holiday_date');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createHoliday({
    required String? schoolId,
    required DateTime date,
    required String title,
    String type = 'college',
  }) async {
    await _client.from('holidays').upsert({
      'school_id': (schoolId == null || schoolId.isEmpty) ? null : schoolId,
      'holiday_date': date.toIso8601String().split('T').first,
      'title': title.trim(),
      'holiday_type': type,
    }, onConflict: 'school_id,holiday_date');
  }

  // --- Faculty & Permissions ---
  Future<List<FacultyMember>> fetchFaculty(String schoolId) async {
    final res = await _client
        .from('faculty')
        .select('*, profiles(full_name, email, phone), departments!faculty_department_id_fkey(name, code)')
        .eq('school_id', schoolId)
        .order('employee_id');
    return res.map((e) => FacultyMember.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> fetchFacultyPermissions(String facultyId) async {
    final res = await _client
        .from('faculty_permissions')
        .select()
        .eq('faculty_id', facultyId)
        .maybeSingle();
    return res == null ? {} : Map<String, dynamic>.from(res);
  }

  Future<void> updateFacultyPermissions({
    required String schoolId,
    required String facultyId,
    required bool canManageTimetables,
    required bool canManageAttendanceExceptions,
    required bool canManageExams,
    required bool canPublishResults,
    required bool canApproveLeave,
  }) async {
    await _client.from('faculty_permissions').upsert({
      'faculty_id': facultyId,
      'school_id': schoolId,
      'can_manage_timetables': canManageTimetables,
      'can_manage_attendance_exceptions': canManageAttendanceExceptions,
      'can_manage_exams': canManageExams,
      'can_publish_results': canPublishResults,
      'can_approve_leave': canApproveLeave,
    }, onConflict: 'faculty_id');
  }

  // --- Students & Lifecycle ---
  Future<List<StudentRecord>> fetchStudents(String schoolId) async {
    final res = await _client
        .from('students')
        .select('*, profiles(full_name, email, phone)')
        .eq('school_id', schoolId)
        .order('pin_number');
    return res.map((e) => StudentRecord.fromJson(e)).toList();
  }

  Future<StudentRecord?> fetchCurrentStudentRecord() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;
    final res = await _client
        .from('students')
        .select('*, profiles(full_name, email, phone)')
        .eq('profile_id', uid)
        .maybeSingle();
    return res == null ? null : StudentRecord.fromJson(res);
  }

  Future<List<Map<String, dynamic>>> fetchStudentEnrollments(String studentId) async {
    final res = await _client
        .from('class_enrollments')
        .select('*, sections(name, classes(name)), academic_years(name)')
        .eq('student_id', studentId)
        .order('enrolled_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> provisionSingleUser({
    required String role,
    required String schoolId,
    required String fullName,
    required String temporaryPassword,
    String? email,
    String? pin,
    String? employeeId,
    String? departmentId,
    String? designation,
    String? phone,
    String? parentName,
    String? parentPhone,
    String? sectionId,
    String? academicYearId,
  }) async {
    final res = await _client.functions.invoke(
      'provision-user',
      body: {
        'role': role,
        'school_id': schoolId,
        'full_name': fullName.trim(),
        'temporary_password': temporaryPassword,
        'email': ?email?.trim().toLowerCase(),
        'pin': ?pin?.trim().toUpperCase(),
        'employee_id': ?employeeId?.trim().toUpperCase(),
        'department_id': ?departmentId,
        'designation': ?designation,
        'phone': ?phone,
        'parent_name': ?parentName,
        'parent_phone': ?parentPhone,
        'section_id': ?sectionId,
        'academic_year_id': ?academicYearId,
      },
    );
    final data = res.data is Map ? Map<String, dynamic>.from(res.data as Map) : {};
    if (res.status >= 400 || data['error'] != null) {
      throw AppFailure(data['error']?.toString() ?? 'Provision user failed');
    }
  }

  Future<void> resetUserPassword({
    required String targetProfileId,
    required String temporaryPassword,
  }) async {
    final res = await _client.functions.invoke(
      'reset-user-password',
      body: {
        'target_user_id': targetProfileId,
        'temporary_password': temporaryPassword,
      },
    );
    if (res.status >= 400) {
      throw const AppFailure('Failed to reset user password');
    }
  }

  Future<void> transferStudent({
    required String studentId,
    required String targetSectionId,
    String reason = 'Section transfer',
  }) async {
    await _client.rpc('transfer_student', params: {
      'p_student_id': studentId,
      'p_target_section_id': targetSectionId,
      'p_reason': reason,
    });
  }

  Future<Map<String, dynamic>> promoteClass({
    required String sourceClassId,
    required String targetSectionId,
    bool dryRun = true,
    List<String> holdBackIds = const [],
  }) async {
    final res = await _client.rpc('promote_class', params: {
      'p_source_class_id': sourceClassId,
      'p_target_section_id': targetSectionId,
      'p_dry_run': dryRun,
      'p_hold_back_ids': holdBackIds,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  // --- Bulk Import Edge Function ---
  Future<Map<String, dynamic>> bulkImportPreviewOrCommit({
    required String schoolId,
    required String targetType,
    required List<Map<String, dynamic>> rows,
    bool dryRun = false,
    String? sectionId,
    String? academicYearId,
  }) async {
    final res = await _client.functions.invoke(
      'bulk-import-users',
      body: {
        'school_id': schoolId,
        'target_type': targetType,
        'dry_run': dryRun,
        'section_id': ?sectionId,
        'academic_year_id': ?academicYearId,
        'rows': rows,
      },
    );

    final data = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    if (res.status >= 400 || data['error'] != null) {
      throw AppFailure(data['error']?.toString() ?? 'Bulk import failed');
    }
    return data;
  }

  Future<BulkImportResult> bulkImportUsers({
    required String schoolId,
    required String targetType,
    required List<Map<String, dynamic>> rows,
  }) async {
    final data = await bulkImportPreviewOrCommit(
      schoolId: schoolId,
      targetType: targetType,
      rows: rows,
    );
    return BulkImportResult.fromJson(data);
  }

  Future<Map<String, dynamic>> exportSchoolData(String schoolId) async {
    final res = await _client.functions.invoke(
      'export-school-data',
      body: {'school_id': schoolId},
    );
    if (res.status >= 400) {
      throw const AppFailure('Export failed');
    }
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<List<Map<String, dynamic>>> fetchSchoolAuditLogs(String schoolId) async {
    final res = await _client
        .from('audit_logs')
        .select('id, actor_role, action, entity, entity_id, created_at, after_json')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false)
        .limit(100);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // --- Academic Structure Updates, HOD, Class Teacher, Curriculum & Calendar ---
  Future<void> setCurrentAcademicYear(String? schoolId, String yearId) async {
    final update = _client.from('academic_years').update({'is_current': false});
    if (schoolId == null || schoolId.isEmpty) {
      await update.isFilter('school_id', null);
    } else {
      await update.eq('school_id', schoolId);
    }
    await _client.from('academic_years').update({'is_current': true}).eq('id', yearId);
  }

  Future<void> setCurrentTerm(String? schoolId, String termId) async {
    final update = _client.from('terms').update({'is_current': false});
    if (schoolId == null || schoolId.isEmpty) {
      await update.isFilter('school_id', null);
    } else {
      await update.eq('school_id', schoolId);
    }
    await _client.from('terms').update({'is_current': true}).eq('id', termId);
  }

  Future<void> updateDepartmentHod({
    required String departmentId,
    String? hodFacultyId,
  }) async {
    await _client
        .from('departments')
        .update({'hod_faculty_id': hodFacultyId})
        .eq('id', departmentId);
  }

  Future<void> updateSectionClassTeacher({
    required String sectionId,
    String? classTeacherFacultyId,
  }) async {
    await _client
        .from('sections')
        .update({'class_teacher_faculty_id': classTeacherFacultyId})
        .eq('id', sectionId);
  }

  Future<List<Map<String, dynamic>>> fetchProgramSubjects(String schoolId) async {
    final res = await _client
        .from('program_subjects')
        .select('*, programs(name, code), subjects(name, code)')
        .eq('school_id', schoolId)
        .order('study_year');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createProgramSubject({
    required String schoolId,
    required String programId,
    required String subjectId,
    required int studyYear,
    required int termNumber,
    bool isElective = false,
  }) async {
    await _client.from('program_subjects').upsert({
      'school_id': schoolId,
      'program_id': programId,
      'subject_id': subjectId,
      'study_year': studyYear,
      'term_number': termNumber,
      'is_elective': isElective,
    }, onConflict: 'school_id,program_id,study_year,term_number,subject_id');
  }

  Future<void> deleteProgramSubject(String id) async {
    await _client.from('program_subjects').delete().eq('id', id);
  }

  Future<List<Map<String, dynamic>>> fetchCalendarEvents(String schoolId) async {
    final res = await _client
        .from('academic_calendar_events')
        .select('*, terms(name)')
        .eq('school_id', schoolId)
        .order('start_at');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createCalendarEvent({
    required String schoolId,
    String? termId,
    required String title,
    String? description,
    required DateTime startAt,
    required DateTime endAt,
    String eventType = 'event',
  }) async {
    await _client.from('academic_calendar_events').insert({
      'school_id': schoolId,
      'term_id': ?termId,
      'title': title.trim(),
      'description': description?.trim(),
      'start_at': startAt.toUtc().toIso8601String(),
      'end_at': endAt.toUtc().toIso8601String(),
      'event_type': eventType,
      'created_by': _client.auth.currentUser?.id,
    });
  }

  Future<void> deleteCalendarEvent(String id) async {
    await _client.from('academic_calendar_events').delete().eq('id', id);
  }

  Future<void> updateStudentProfile({
    required String studentId,
    required String profileId,
    required String fullName,
    String? parentName,
    String? parentPhone,
    bool? isActive,
  }) async {
    await _client.from('profiles').update({
      'full_name': fullName.trim(),
      if (isActive != null) 'status': isActive ? 'active' : 'suspended',
    }).eq('id', profileId);

    await _client.from('students').update({
      'parent_name': parentName?.trim(),
      'parent_phone': parentPhone?.trim(),
      'is_active': ?isActive,
    }).eq('id', studentId);
  }

  Future<void> setFacultyActiveStatus({
    required String facultyId,
    required String profileId,
    required bool isActive,
  }) async {
    await _client
        .from('profiles')
        .update({'status': isActive ? 'active' : 'suspended'}).eq('id', profileId);
    await _client.from('faculty').update({'is_active': isActive}).eq('id', facultyId);
  }

  // --- Student Documents Storage ---
  Future<List<Map<String, dynamic>>> fetchStudentDocuments(String studentId) async {
    final res = await _client
        .from('student_documents')
        .select()
        .eq('student_id', studentId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> uploadStudentDocument({
    required String schoolId,
    required String studentId,
    required String title,
    required String documentType,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final path = '$schoolId/$studentId/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await _client.storage.from('student-documents').uploadBinary(path, bytes);
    await _client.from('student_documents').insert({
      'school_id': schoolId,
      'student_id': studentId,
      'title': title.trim(),
      'document_type': documentType,
      'storage_path': path,
      'file_size_bytes': bytes.length,
    });
  }

  Future<String> getStudentDocumentSignedUrl(String storagePath) async {
    return _client.storage.from('student-documents').createSignedUrl(storagePath, 180);
  }

  Future<void> verifyStudentDocument(String docId, bool verified) async {
    await _client.from('student_documents').update({
      'verified': verified,
      'verified_by': verified ? _client.auth.currentUser?.id : null,
    }).eq('id', docId);
  }

  // --- School Branding & Logo Upload ---
  Future<String> uploadSchoolLogo({
    required String schoolId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final path = '$schoolId/logo_${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await _client.storage.from('college-logos').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    await _client.from('schools').update({'logo_path': path}).eq('id', schoolId);
    return _client.storage.from('college-logos').getPublicUrl(path);
  }

  String? getSchoolLogoPublicUrl(String? logoPath) {
    if (logoPath == null || logoPath.isEmpty) return null;
    return _client.storage.from('college-logos').getPublicUrl(logoPath);
  }

  Future<void> upsertGradingScheme({
    required String? schoolId,
    String? id,
    required String name,
    required Map<String, dynamic> rulesJson,
  }) async {
    if (id != null) {
      await _client
          .from('grading_schemes')
          .update({'name': name.trim(), 'rules_json': rulesJson})
          .eq('id', id);
    } else {
      await _client.from('grading_schemes').insert({
        'school_id': (schoolId == null || schoolId.isEmpty) ? null : schoolId,
        'name': name.trim(),
        'rules_json': rulesJson,
        'is_default': true,
      });
    }
  }

  // --- Cross-School Transfers, Dual Faculty & Open Electives ---
  Future<List<Map<String, dynamic>>> fetchCrossSchoolRequests(String schoolId) async {
    final res = await _client
        .from('cross_school_requests')
        .select(
          '*, source_school:schools!cross_school_requests_source_school_id_fkey(name, code), '
          'target_school:schools!cross_school_requests_target_school_id_fkey(name, code), '
          'students(pin_number, profiles(full_name)), '
          'faculty(employee_id, profiles(full_name)), '
          'subjects(name, code)',
        )
        .or('source_school_id.eq.$schoolId,target_school_id.eq.$schoolId')
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createCrossSchoolRequest({
    required String requestType,
    required String sourceSchoolId,
    required String targetSchoolId,
    required String reason,
    String? studentId,
    String? facultyId,
    String? targetSubjectId,
    String? targetSectionId,
    String? termId,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    await _client.from('cross_school_requests').insert({
      'request_type': requestType,
      'source_school_id': sourceSchoolId,
      'target_school_id': targetSchoolId,
      'student_id': ?studentId,
      'faculty_id': ?facultyId,
      'target_subject_id': ?targetSubjectId,
      'target_section_id': ?targetSectionId,
      'term_id': ?termId,
      'reason': reason.trim(),
      'requested_by': uid,
    });
  }

  Future<Map<String, dynamic>> decideCrossSchoolRequest({
    required String requestId,
    required String decision,
    String? note,
  }) async {
    final res = await _client.rpc('decide_cross_school_request', params: {
      'p_request_id': requestId,
      'p_decision': decision,
      'p_note': note?.trim(),
    });
    return Map<String, dynamic>.from(res as Map);
  }
}
