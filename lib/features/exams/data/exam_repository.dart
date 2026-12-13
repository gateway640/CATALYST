import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/app_failure.dart';
import '../domain/exam_models.dart';

final examRepositoryProvider = Provider<ExamRepository>((ref) {
  return ExamRepository(Supabase.instance.client);
});

class ExamRepository {
  final SupabaseClient _client;

  ExamRepository(this._client);

  // --- Exams & Exam Subjects ---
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
          'name': name.trim(),
          'exam_type': examType,
          'start_date': startDate.toIso8601String().split('T').first,
          'end_date': endDate.toIso8601String().split('T').first,
          'status': 'scheduled',
          'created_by': _client.auth.currentUser?.id,
        })
        .select()
        .single();
    return ExamItem.fromJson(res);
  }

  Future<List<ExamSubjectItem>> fetchExamSubjects(String examId) async {
    final res = await _client
        .from('exam_subjects')
        .select('*, subjects(name, code), sections(name)')
        .eq('exam_id', examId)
        .order('exam_date');
    return res.map((e) => ExamSubjectItem.fromJson(e)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchCollegeExamSubjects(
      String collegeId) async {
    final res = await _client
        .from('exam_subjects')
        .select('*, exams(name, exam_type, is_published), subjects(name, code), sections(name)')
        .eq('college_id', collegeId)
        .order('exam_date', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<ExamSubjectItem> createExamSubject({
    required String examId,
    required String collegeId,
    required String subjectId,
    required String sectionId,
    required DateTime examDate,
    double maxMarks = 100,
    double passMarks = 35,
  }) async {
    final res = await _client
        .from('exam_subjects')
        .insert({
          'exam_id': examId,
          'college_id': collegeId,
          'subject_id': subjectId,
          'section_id': sectionId,
          'exam_date': examDate.toIso8601String().split('T').first,
          'max_marks': maxMarks,
          'pass_marks': passMarks,
        })
        .select('*, subjects(name, code), sections(name)')
        .single();
    return ExamSubjectItem.fromJson(res);
  }

  // --- Marks Entry, Validation & Publishing ---
  Future<List<Map<String, dynamic>>> fetchMarksForSubject(
      String examSubjectId) async {
    final res = await _client
        .from('exam_marks')
        .select('*, students(pin_number, profiles(full_name))')
        .eq('exam_subject_id', examSubjectId);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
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
        'status': 'draft',
      };
    }).toList();

    await _client.from('exam_marks').upsert(
          rows,
          onConflict: 'exam_subject_id,student_id',
        );
  }

  Future<void> submitMarks(String examSubjectId) async {
    await _client.rpc('submit_marks', params: {
      'p_exam_subject_id': examSubjectId,
    });
  }

  Future<void> validateMarks({
    required String examSubjectId,
    required String action, // 'approve' | 'return'
    String? comment,
  }) async {
    await _client.rpc('validate_marks', params: {
      'p_exam_subject_id': examSubjectId,
      'p_action': action,
      'p_comment': comment,
    });
  }

  Future<int> publishExamResults(String examId) async {
    final res = await _client.rpc('publish_exam', params: {
      'p_exam_id': examId,
    });
    if (res is Map && res['published_results'] is int) {
      return res['published_results'] as int;
    }
    return 0;
  }

  // --- Student Results ---
  Future<List<Map<String, dynamic>>> fetchStudentResults(String studentId) async {
    final res = await _client
        .from('results')
        .select('*, exams(name, exam_type, start_date), terms(name)')
        .eq('student_id', studentId)
        .order('published_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchResultSubjects(String resultId) async {
    final res = await _client
        .from('result_subjects')
        .select('*, subjects(name, code)')
        .eq('result_id', resultId);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // --- Grading Schemes ---
  Future<List<Map<String, dynamic>>> fetchGradingSchemes(String collegeId) async {
    final res = await _client
        .from('grading_schemes')
        .select()
        .eq('college_id', collegeId)
        .order('is_default', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // --- Question Banks & Question Papers ---
  Future<List<Map<String, dynamic>>> fetchQuestionBanks(String collegeId) async {
    final res = await _client
        .from('question_banks')
        .select('*, subjects(name, code)')
        .eq('college_id', collegeId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> createQuestionBank({
    required String collegeId,
    required String subjectId,
    required String title,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    final res = await _client
        .from('question_banks')
        .insert({
          'college_id': collegeId,
          'subject_id': subjectId,
          'title': title.trim(),
          'created_by': uid,
        })
        .select('*, subjects(name, code)')
        .single();
    return Map<String, dynamic>.from(res);
  }

  Future<List<Map<String, dynamic>>> fetchQuestions(String bankId) async {
    final res = await _client
        .from('questions')
        .select()
        .eq('bank_id', bankId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createQuestion({
    required String collegeId,
    required String bankId,
    required String questionText,
    required String questionType,
    required double marks,
    required String difficulty,
    String? topic,
    List<String> options = const [],
    String? correctAnswer,
    String? explanation,
  }) async {
    await _client.from('questions').insert({
      'college_id': collegeId,
      'bank_id': bankId,
      'question_text': questionText.trim(),
      'question_type': questionType,
      'marks': marks,
      'difficulty': difficulty,
      'topic': topic?.trim(),
      'options_json': options,
      'correct_answer_json': correctAnswer ?? '',
      'explanation': explanation?.trim(),
      'created_by': _client.auth.currentUser?.id,
    });
  }

  Future<List<Map<String, dynamic>>> fetchQuestionPapers(String collegeId) async {
    final res = await _client
        .from('question_papers')
        .select('*, subjects(name, code)')
        .eq('college_id', collegeId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createQuestionPaper({
    required String collegeId,
    required String subjectId,
    required String title,
    required String kind,
    required int durationMinutes,
    required double totalMarks,
    String? instructions,
    required List<Map<String, dynamic>> sectionsJson,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    await _client.from('question_papers').insert({
      'college_id': collegeId,
      'subject_id': subjectId,
      'title': title.trim(),
      'kind': kind,
      'duration_minutes': durationMinutes,
      'total_marks': totalMarks,
      'instructions': instructions?.trim(),
      'sections_json': sectionsJson,
      'status': 'ready',
      'created_by': uid,
    });
  }

  // --- Model Papers ---
  Future<List<Map<String, dynamic>>> fetchModelPapers(String collegeId) async {
    final res = await _client
        .from('model_papers')
        .select('*, subjects(name, code), classes(name)')
        .eq('college_id', collegeId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> uploadModelPaper({
    required String collegeId,
    required String classId,
    required String subjectId,
    required String title,
    required String academicYear,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    final storagePath =
        '$collegeId/$subjectId/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await _client.storage.from('model-papers').uploadBinary(
          storagePath,
          fileBytes,
          fileOptions: const FileOptions(contentType: 'application/pdf'),
        );
    await _client.from('model_papers').insert({
      'college_id': collegeId,
      'class_id': classId,
      'subject_id': subjectId,
      'academic_year': academicYear,
      'title': title.trim(),
      'file_path': storagePath,
      'visibility': 'students',
      'uploaded_by': uid,
    });
  }

  Future<String> getModelPaperSignedUrl(String filePath) async {
    return _client.storage.from('model-papers').createSignedUrl(filePath, 180);
  }

  // --- Quizzes & Student Attempts ---
  Future<List<Map<String, dynamic>>> fetchQuizzes(String collegeId) async {
    final res = await _client
        .from('quizzes')
        .select('*, subjects(name, code), sections(name)')
        .eq('college_id', collegeId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> createQuiz({
    required String collegeId,
    required String subjectId,
    String? sectionId,
    required String title,
    required int durationMinutes,
    required List<Map<String, dynamic>> questions,
    bool publishNow = true,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    final quiz = await _client
        .from('quizzes')
        .insert({
          'college_id': collegeId,
          'subject_id': subjectId,
          'section_id': ?sectionId,
          'title': title.trim(),
          'duration_minutes': durationMinutes,
          'is_published': publishNow,
          'created_by': uid,
        })
        .select()
        .single();

    if (questions.isNotEmpty) {
      await _client.from('quiz_questions').insert([
        for (var i = 0; i < questions.length; i++)
          {
            'college_id': collegeId,
            'quiz_id': quiz['id'],
            'question_snapshot_json': questions[i],
            'order_index': i + 1,
            'marks': questions[i]['marks'] ?? 1.0,
          }
      ]);
    }
    return Map<String, dynamic>.from(quiz);
  }

  Future<List<Map<String, dynamic>>> fetchQuizQuestions(String quizId) async {
    final res = await _client
        .from('quiz_questions')
        .select()
        .eq('quiz_id', quizId)
        .order('order_index');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> startQuizAttempt({
    required String collegeId,
    required String quizId,
    required String studentId,
  }) async {
    final existing = await _client
        .from('quiz_attempts')
        .select()
        .eq('quiz_id', quizId)
        .eq('student_id', studentId)
        .order('attempt_no', ascending: false);

    if (existing.isNotEmpty && existing.first['status'] == 'in_progress') {
      return Map<String, dynamic>.from(existing.first);
    }

    final nextAttempt = existing.length + 1;
    final res = await _client
        .from('quiz_attempts')
        .insert({
          'college_id': collegeId,
          'quiz_id': quizId,
          'student_id': studentId,
          'attempt_no': nextAttempt,
        })
        .select()
        .single();
    return Map<String, dynamic>.from(res);
  }

  Future<Map<String, dynamic>> submitQuizAttempt({
    required String attemptId,
    required List<Map<String, dynamic>> answers,
  }) async {
    final res = await _client.rpc('submit_quiz_attempt', params: {
      'p_attempt_id': attemptId,
      'p_answers': answers,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<List<Map<String, dynamic>>> fetchQuizAttempts(String quizId) async {
    final res = await _client
        .from('quiz_attempts')
        .select('*, students(pin_number, profiles(full_name))')
        .eq('quiz_id', quizId)
        .order('submitted_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // --- OMR Pipeline ---
  Future<List<Map<String, dynamic>>> fetchOmrTemplates(String collegeId) async {
    final res = await _client
        .from('omr_templates')
        .select()
        .or('is_global.eq.true,college_id.eq.$collegeId')
        .order('question_count');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchOmrExams(String collegeId) async {
    final res = await _client
        .from('omr_exams')
        .select('*, omr_templates(name, question_count, option_count, pin_digits), exam_subjects(exam_id, max_marks, exams(name), subjects(name, code), sections(name))')
        .eq('college_id', collegeId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> createOmrExam({
    required String collegeId,
    required String examSubjectId,
    required String templateId,
    required Map<String, dynamic> answerKeys,
    required Map<String, dynamic> markingScheme,
  }) async {
    final res = await _client
        .from('omr_exams')
        .upsert({
          'college_id': collegeId,
          'exam_subject_id': examSubjectId,
          'template_id': templateId,
          'answer_keys_json': answerKeys,
          'marking_scheme_json': markingScheme,
          'status': 'active',
          'created_by': _client.auth.currentUser?.id,
        }, onConflict: 'exam_subject_id')
        .select('*, omr_templates(name, question_count, option_count, pin_digits)')
        .single();
    return Map<String, dynamic>.from(res);
  }

  Future<List<Map<String, dynamic>>> fetchOmrScans(String omrExamId) async {
    final res = await _client
        .from('omr_scans')
        .select('*, students(pin_number, profiles(full_name))')
        .eq('omr_exam_id', omrExamId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> uploadAndProcessOmrScan({
    required String collegeId,
    required String omrExamId,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final path =
        '$collegeId/$omrExamId/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await _client.storage.from('omr-scans').uploadBinary(path, imageBytes);

    final res = await _client.functions.invoke(
      'omr-process',
      body: {
        'omr_exam_id': omrExamId,
        'storage_path': path,
      },
    );
    final data = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    if (res.status >= 400 || data['error'] != null) {
      throw AppFailure(data['error']?.toString() ?? 'OMR processing failed');
    }
    return data;
  }

  Future<void> reassignOmrScan({
    required String scanId,
    required String studentId,
  }) async {
    await _client.rpc('reassign_omr_scan', params: {
      'p_scan_id': scanId,
      'p_student_id': studentId,
    });
  }

  Future<int> acceptOmrScans({
    required String omrExamId,
    List<String>? scanIds,
  }) async {
    final res = await _client.rpc('accept_omr_scans', params: {
      'p_omr_exam_id': omrExamId,
      'p_scan_ids': ?scanIds,
    });
    if (res is Map && res['pushed_count'] is int) {
      return res['pushed_count'] as int;
    }
    return 0;
  }

  // --- Student AI Exam Prep Edge Function ---
  Future<Map<String, dynamic>> promptAiPrep({
    required String subjectId,
    required String prompt,
    String mode = 'explain',
  }) async {
    final res = await _client.functions.invoke(
      'ai-exam-prep',
      body: {
        'subject_id': subjectId,
        'prompt': prompt,
        'mode': mode,
      },
    );

    final data = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    if (res.status != 200 || data['error'] != null) {
      throw AppFailure(data['error']?.toString() ?? 'AI Prep request failed');
    }

    return data;
  }

  Future<List<AiStudySession>> fetchStudentAiSessions() async {
    final res = await _client
        .from('ai_study_sessions')
        .select()
        .order('created_at', ascending: false)
        .limit(20);
    return res.map((e) => AiStudySession.fromJson(e)).toList();
  }

  Future<void> deleteStudentAiSession(String id) async {
    await _client.from('ai_study_sessions').delete().eq('id', id);
  }

  Future<void> discardOmrScan(String scanId) async {
    await _client.rpc('discard_omr_scan', params: {'p_scan_id': scanId});
  }

  Future<int> recomputeOmrScores(String omrExamId) async {
    final res = await _client.rpc('recompute_omr_scores', params: {
      'p_omr_exam_id': omrExamId,
    });
    return (res is Map && res['recomputed_count'] is int)
        ? res['recomputed_count'] as int
        : 0;
  }

  Future<String> getOmrScanSignedUrl(String storagePath) async {
    return _client.storage.from('omr-scans').createSignedUrl(storagePath, 180);
  }

  Future<void> updateOmrAnswerKeys({
    required String omrExamId,
    required Map<String, dynamic> answerKeys,
    required Map<String, dynamic> markingScheme,
  }) async {
    await _client.from('omr_exams').update({
      'answer_keys_json': answerKeys,
      'marking_scheme_json': markingScheme,
    }).eq('id', omrExamId);
  }

  Future<void> submitRevaluationRequest({
    required String examSubjectId,
    required String reason,
  }) async {
    await _client.rpc('submit_revaluation_request', params: {
      'p_exam_subject_id': examSubjectId,
      'p_reason': reason,
    });
  }

  Future<List<Map<String, dynamic>>> fetchCollegeRevaluations(String collegeId) async {
    final res = await _client
        .from('revaluation_requests')
        .select('*, students(pin_number, profiles(full_name)), exam_subjects(max_marks, subjects(name, code), exams(name))')
        .eq('college_id', collegeId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> decideRevaluation({
    required String requestId,
    required String decision,
    double? newMarks,
    String? comment,
  }) async {
    await _client.rpc('decide_revaluation', params: {
      'p_request_id': requestId,
      'p_decision': decision,
      'p_new_marks': newMarks,
      'p_comment': comment,
    });
  }

  Future<List<Map<String, dynamic>>> fetchExamResultsLeaderboard(String examId) async {
    final res = await _client
        .from('results')
        .select('*, students(pin_number, profiles(full_name))')
        .eq('exam_id', examId)
        .order('percentage', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchQuizAttemptAnswers(String attemptId) async {
    final res = await _client
        .from('quiz_answers')
        .select('*, quiz_questions(question_snapshot_json, marks)')
        .eq('attempt_id', attemptId);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }
}
