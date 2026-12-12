import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/academic_models.dart';

final academicRepositoryProvider = Provider<AcademicRepository>((ref) {
  return AcademicRepository(Supabase.instance.client);
});

class AcademicRepository {
  final SupabaseClient _client;

  AcademicRepository(this._client);

  // --- Academic Years ---
  Future<List<AcademicYear>> fetchAcademicYears(String collegeId) async {
    final res = await _client
        .from('academic_years')
        .select()
        .eq('college_id', collegeId)
        .order('start_date', ascending: false);
    return res.map((e) => AcademicYear.fromJson(e)).toList();
  }

  Future<AcademicYear> createAcademicYear({
    required String collegeId,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    bool isCurrent = true,
  }) async {
    final res = await _client
        .from('academic_years')
        .insert({
          'college_id': collegeId,
          'name': name,
          'start_date': startDate.toIso8601String().split('T').first,
          'end_date': endDate.toIso8601String().split('T').first,
          'is_current': isCurrent,
        })
        .select()
        .single();
    return AcademicYear.fromJson(res);
  }

  // --- Departments ---
  Future<List<Department>> fetchDepartments(String collegeId) async {
    final res = await _client
        .from('departments')
        .select()
        .eq('college_id', collegeId)
        .order('name');
    return res.map((e) => Department.fromJson(e)).toList();
  }

  Future<Department> createDepartment({
    required String collegeId,
    required String name,
    required String code,
  }) async {
    final res = await _client
        .from('departments')
        .insert({
          'college_id': collegeId,
          'name': name,
          'code': code.toUpperCase(),
        })
        .select()
        .single();
    return Department.fromJson(res);
  }

  // --- Programs ---
  Future<List<Program>> fetchPrograms(String collegeId) async {
    final res = await _client
        .from('programs')
        .select()
        .eq('college_id', collegeId)
        .order('name');
    return res.map((e) => Program.fromJson(e)).toList();
  }

  Future<Program> createProgram({
    required String collegeId,
    required String departmentId,
    required String name,
    required String code,
    int durationYears = 4,
    int totalSemesters = 8,
  }) async {
    final res = await _client
        .from('programs')
        .insert({
          'college_id': collegeId,
          'department_id': departmentId,
          'name': name,
          'code': code.toUpperCase(),
          'duration_years': durationYears,
          'total_semesters': totalSemesters,
        })
        .select()
        .single();
    return Program.fromJson(res);
  }

  // --- Classes & Sections ---
  Future<List<AcademicClass>> fetchClasses(String collegeId) async {
    final res = await _client
        .from('classes')
        .select()
        .eq('college_id', collegeId)
        .order('year_number');
    return res.map((e) => AcademicClass.fromJson(e)).toList();
  }

  Future<AcademicClass> createClass({
    required String collegeId,
    required String programId,
    required String academicYearId,
    required String name,
    required int yearNumber,
  }) async {
    final res = await _client
        .from('classes')
        .insert({
          'college_id': collegeId,
          'program_id': programId,
          'academic_year_id': academicYearId,
          'name': name,
          'year_number': yearNumber,
        })
        .select()
        .single();
    return AcademicClass.fromJson(res);
  }

  Future<List<Section>> fetchSections(String collegeId) async {
    final res = await _client
        .from('sections')
        .select()
        .eq('college_id', collegeId)
        .order('name');
    return res.map((e) => Section.fromJson(e)).toList();
  }

  Future<Section> createSection({
    required String collegeId,
    required String classId,
    required String name,
    int capacity = 60,
  }) async {
    final res = await _client
        .from('sections')
        .insert({
          'college_id': collegeId,
          'class_id': classId,
          'name': name,
          'capacity': capacity,
        })
        .select()
        .single();
    return Section.fromJson(res);
  }

  // --- Subjects ---
  Future<List<Subject>> fetchSubjects(String collegeId) async {
    final res = await _client
        .from('subjects')
        .select()
        .eq('college_id', collegeId)
        .order('code');
    return res.map((e) => Subject.fromJson(e)).toList();
  }

  Future<Subject> createSubject({
    required String collegeId,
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
          'college_id': collegeId,
          'department_id': departmentId,
          'name': name,
          'code': code.toUpperCase(),
          'type': type,
          'credits': credits,
          'syllabus_summary': syllabusSummary,
        })
        .select()
        .single();
    return Subject.fromJson(res);
  }

  // --- Faculty ---
  Future<List<FacultyMember>> fetchFaculty(String collegeId) async {
    final res = await _client
        .from('faculty')
        .select('*, profiles(full_name, email, phone), departments(name, code)')
        .eq('college_id', collegeId)
        .order('employee_id');
    return res.map((e) => FacultyMember.fromJson(e)).toList();
  }

  // --- Students ---
  Future<List<StudentRecord>> fetchStudents(String collegeId) async {
    final res = await _client
        .from('students')
        .select('*, profiles(full_name, email, phone)')
        .eq('college_id', collegeId)
        .order('pin_number');
    return res.map((e) => StudentRecord.fromJson(e)).toList();
  }

  // --- Bulk Import Edge Function ---
  Future<BulkImportResult> bulkImportUsers({
    required String collegeId,
    required String targetType, // 'students' | 'faculty'
    required List<Map<String, dynamic>> rows,
  }) async {
    final res = await _client.functions.invoke(
      'bulk-import-users',
      body: {
        'college_id': collegeId,
        'target_type': targetType,
        'rows': rows,
      },
    );

    if (res.status != 200) {
      final err = res.data is Map ? res.data['error'] : res.data.toString();
      throw Exception(err ?? 'Bulk import failed');
    }

    return BulkImportResult.fromJson(res.data as Map<String, dynamic>);
  }
}
