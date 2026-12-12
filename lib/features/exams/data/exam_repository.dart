import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/exam_models.dart';

final examRepositoryProvider = Provider<ExamRepository>((ref) {
  return ExamRepository(Supabase.instance.client);
});

class ExamRepository {
  final SupabaseClient _client;

  ExamRepository(this._client);

  Future<List<ExamItem>> fetchExams(String collegeId) async {
    final res = await _client
        .from('exams')
        .select()
        .eq('college_id', collegeId)
        .order('start_date', ascending: false);
    return res.map((e) => ExamItem.fromJson(e)).toList();
  }

  Future<ExamItem> createExam({
    required String collegeId,
    required String academicYearId,
    required String termId,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    String examType = 'internal',
  }) async {
    final res = await _client
        .from('exams')
        .insert({
          'college_id': collegeId,
          'academic_year_id': academicYearId,
          'term_id': termId,
          'name': name,
          'exam_type': examType,
          'start_date': startDate.toIso8601String().split('T').first,
          'end_date': endDate.toIso8601String().split('T').first,
        })
        .select()
        .single();
    return ExamItem.fromJson(res);
  }

  Future<void> publishExamResults(String examId) async {
    await _client.from('exams').update({
      'is_published': true,
      'published_at': DateTime.now().toIso8601String(),
    }).eq('id', examId);
  }

  Future<List<ExamSubjectItem>> fetchExamSubjects(String examId) async {
    final res = await _client
        .from('exam_subjects')
        .select('*, subjects(name, code), sections(name)')
        .eq('exam_id', examId);
    return res.map((e) => ExamSubjectItem.fromJson(e)).toList();
  }

  Future<void> saveExamMarks({
    required String examSubjectId,
    required String collegeId,
    required String enteredBy,
    required List<ExamMarkEntry> entries,
  }) async {
    final rows = entries.map((e) {
      return {
        'exam_subject_id': examSubjectId,
        'student_id': e.studentId,
        'college_id': collegeId,
        'marks_obtained': e.marksObtained,
        'is_absent': e.isAbsent,
        'remarks': e.remarks,
        'entered_by': enteredBy,
      };
    }).toList();

    await _client.from('exam_marks').upsert(
          rows,
          onConflict: 'exam_subject_id,student_id',
        );
  }

  // --- Student AI Exam Prep Edge Function ---
  Future<Map<String, dynamic>> promptAiPrep({
    required String subjectId,
    required String prompt,
  }) async {
    final res = await _client.functions.invoke(
      'ai-exam-prep',
      body: {
        'subject_id': subjectId,
        'prompt': prompt,
      },
    );

    if (res.status != 200) {
      final err = res.data is Map ? res.data['error'] : res.data.toString();
      throw Exception(err ?? 'AI Prep request failed');
    }

    return res.data as Map<String, dynamic>;
  }

  Future<List<AiStudySession>> fetchStudentAiSessions() async {
    final res = await _client
        .from('ai_study_sessions')
        .select()
        .order('created_at', ascending: false)
        .limit(20);
    return res.map((e) => AiStudySession.fromJson(e)).toList();
  }
}
