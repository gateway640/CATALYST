import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/flavors.dart';
import '../../../core/error/app_failure.dart';
import '../domain/exam_models.dart';

final examRepositoryProvider = Provider<ExamRepository>((ref) {
  return ExamRepository(Supabase.instance.client);
});

class ExamRepository {
  final SupabaseClient _client;

  ExamRepository(this._client);

  // --- Exams & Exam Subjects ---
  Future<List<ExamItem>> fetchExams(String schoolId) async {
    final res = await _client
        .from('exams')
        .select()
        .eq('school_id', schoolId)
        .order('start_date', ascending: false);
    return res.map((e) => ExamItem.fromJson(e)).toList();
  }

  Future<ExamItem> createExam({
    required String schoolId,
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
          'school_id': schoolId,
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

  Future<List<Map<String, dynamic>>> fetchSchoolExamSubjects(
      String schoolId) async {
    final res = await _client
        .from('exam_subjects')
        .select('*, exams(name, exam_type, is_published, status), subjects(name, code), sections(name)')
        .eq('school_id', schoolId)
        .order('exam_date', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<ExamSubjectItem> createExamSubject({
    required String examId,
    required String schoolId,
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
          'school_id': schoolId,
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
    required String schoolId,
    required String enteredBy,
    required List<ExamMarkEntry> entries,
  }) async {
    final rows = entries.map((e) {
      return {
        'exam_subject_id': examSubjectId,
        'student_id': e.studentId,
        'school_id': schoolId,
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
    final res = await publishExamWithStatus(examId);
    if (res['published_results'] is int) {
      return res['published_results'] as int;
    }
    return 0;
  }

  Future<Map<String, dynamic>> publishExamWithStatus(String examId) async {
    final res = await _client.rpc('publish_exam', params: {
      'p_exam_id': examId,
    });
    if (res is Map) {
      return Map<String, dynamic>.from(res);
    }
    return const <String, dynamic>{};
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
  Future<List<Map<String, dynamic>>> fetchGradingSchemes(String schoolId) async {
    final query = _client.from('grading_schemes').select();
    final res = schoolId.isEmpty
        ? await query
            .isFilter('school_id', null)
            .order('is_default', ascending: false)
        : await query
            .or('school_id.is.null,school_id.eq.$schoolId')
            .order('is_default', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // --- Question Banks & Question Papers ---
  Future<List<Map<String, dynamic>>> fetchQuestionBanks(String schoolId) async {
    final res = await _client
        .from('question_banks')
        .select('*, subjects(name, code)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> createQuestionBank({
    required String schoolId,
    required String subjectId,
    required String title,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const AppFailure('Not authenticated');
    final res = await _client
        .from('question_banks')
        .insert({
          'school_id': schoolId,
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
    required String schoolId,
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
      'school_id': schoolId,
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

  Future<List<Map<String, dynamic>>> fetchQuestionPapers(String schoolId) async {
    final res = await _client
        .from('question_papers')
        .select('*, subjects(name, code)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createQuestionPaper({
    required String schoolId,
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
      'school_id': schoolId,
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
  Future<List<Map<String, dynamic>>> fetchModelPapers(String schoolId) async {
    final res = await _client
        .from('model_papers')
        .select('*, subjects(name, code), classes(name)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> uploadModelPaper({
    required String schoolId,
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
        '$schoolId/$subjectId/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await _client.storage.from('model-papers').uploadBinary(
          storagePath,
          fileBytes,
          fileOptions: const FileOptions(contentType: 'application/pdf'),
        );
    await _client.from('model_papers').insert({
      'school_id': schoolId,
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
  Future<List<Map<String, dynamic>>> fetchQuizzes(String schoolId) async {
    final res = await _client
        .from('quizzes')
        .select('*, subjects(name, code), sections(name)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> createQuiz({
    required String schoolId,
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
          'school_id': schoolId,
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
            'school_id': schoolId,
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
    required String schoolId,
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
          'school_id': schoolId,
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
  Future<List<Map<String, dynamic>>> fetchOmrTemplates(String schoolId) async {
    final query = _client.from('omr_templates').select();
    final res = schoolId.isEmpty
        ? await query
            .or('is_global.eq.true,school_id.is.null')
            .order('question_count')
        : await query
            .or('is_global.eq.true,school_id.is.null,school_id.eq.$schoolId')
            .order('question_count');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchOmrExams(String schoolId) async {
    final res = await _client
        .from('omr_exams')
        .select('*, omr_templates(name, question_count, option_count, pin_digits), exam_subjects(exam_id, max_marks, exams(name), subjects(name, code), sections(name))')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> createOmrExam({
    required String schoolId,
    required String examSubjectId,
    required String templateId,
    required Map<String, dynamic> answerKeys,
    required Map<String, dynamic> markingScheme,
  }) async {
    final res = await _client
        .from('omr_exams')
        .upsert({
          'school_id': schoolId,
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
    required String schoolId,
    required String omrExamId,
    required Uint8List imageBytes,
    required String fileName,
    String? batchId,
  }) async {
    final cleanFileName =
        fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path =
        '$schoolId/$omrExamId/${DateTime.now().millisecondsSinceEpoch}_$cleanFileName';
    await _client.storage.from('omr-scans').uploadBinary(
          path,
          imageBytes,
          fileOptions: const FileOptions(upsert: true),
        );

    final localOmrUrl = AppFlavorConfig.effectiveLocalOmrUrl.trim();
    try {
      final res = await _client.functions.invoke(
        'omr-process',
        body: {
          'omr_exam_id': omrExamId,
          'storage_path': path,
          'batch_id': ?batchId,
        },
      );
      final data = res.data is Map
          ? Map<String, dynamic>.from(res.data as Map)
          : <String, dynamic>{};
      if (res.status < 400 && data['error'] == null) {
        return data;
      }
      final code = data['code']?.toString() ?? '';
      final errMsg = data['error']?.toString() ?? 'OMR processing failed';
      if (_shouldFallbackToLocalOmr(
        localOmrUrl: localOmrUrl,
        status: res.status,
        code: code,
        message: errMsg,
      )) {
        return _processViaLocalOmrService(
          localOmrUrl: localOmrUrl,
          schoolId: schoolId,
          omrExamId: omrExamId,
          storagePath: path,
          imageBytes: imageBytes,
          fileName: cleanFileName,
          batchId: batchId,
        );
      }
      throw AppFailure(errMsg);
    } on FunctionException catch (e) {
      final detailsMap =
          e.details is Map ? Map<String, dynamic>.from(e.details as Map) : null;
      final code = detailsMap?['code']?.toString() ?? '';
      final message = detailsMap?['error']?.toString() ??
          e.details?.toString() ??
          e.reasonPhrase ??
          e.toString();
      if (_shouldFallbackToLocalOmr(
        localOmrUrl: localOmrUrl,
        status: e.status,
        code: code,
        message: message,
      )) {
        return _processViaLocalOmrService(
          localOmrUrl: localOmrUrl,
          schoolId: schoolId,
          omrExamId: omrExamId,
          storagePath: path,
          imageBytes: imageBytes,
          fileName: cleanFileName,
          batchId: batchId,
        );
      }
      throw AppFailure(message);
    }
  }

  bool _shouldFallbackToLocalOmr({
    required String localOmrUrl,
    required int status,
    required String code,
    required String message,
  }) {
    if (localOmrUrl.isEmpty) return false;
    if (code == 'OMR_SERVICE_UNCONFIGURED') return true;
    if (status == 503 && message.contains('OMR_SERVICE_URL')) return true;
    if (status == 0) return true;
    return false;
  }

  Future<Map<String, dynamic>> _processViaLocalOmrService({
    required String localOmrUrl,
    required String schoolId,
    required String omrExamId,
    required String storagePath,
    required Uint8List imageBytes,
    required String fileName,
    String? batchId,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AppFailure('Authentication required to scan OMR sheets.');
    }

    final caller = await _client
        .from('profiles')
        .select('id, role, school_id, status, deleted_at')
        .eq('id', userId)
        .maybeSingle();
    final callerRole = caller?['role']?.toString();
    if (caller == null ||
        caller['deleted_at'] != null ||
        caller['status'] == 'suspended') {
      throw const AppFailure('Account inactive or suspended.');
    }
    if (callerRole != 'faculty' &&
        callerRole != 'school_admin' &&
        callerRole != 'super_admin') {
      throw const AppFailure('Only faculty or school admin can run OMR processing.');
    }

    final omrExam = await _client
        .from('omr_exams')
        .select(
          'id, school_id, exam_subject_id, template_id, answer_keys_json, marking_scheme_json, '
          'omr_templates(question_count, option_count, pin_digits), exam_subjects(section_id)',
        )
        .eq('id', omrExamId)
        .maybeSingle();
    if (omrExam == null) {
      throw const AppFailure('OMR exam configuration not found.');
    }
    if (callerRole != 'super_admin' &&
        caller['school_id']?.toString() != omrExam['school_id']?.toString()) {
      throw const AppFailure('School isolation violation.');
    }

    final instSettings = await _client
        .from('institution_settings')
        .select('maintenance_enabled')
        .eq('id', 1)
        .maybeSingle();
    final settings = await _client
        .from('schools')
        .select('omr_enabled, maintenance_enabled, status')
        .eq('id', omrExam['school_id'].toString())
        .maybeSingle();
    if (settings?['omr_enabled'] != true) {
      throw const AppFailure('OMR module is disabled for this school.');
    }
    if (instSettings?['maintenance_enabled'] == true ||
        settings?['maintenance_enabled'] == true ||
        settings?['status'] != 'active') {
      throw const AppFailure('School or college is suspended or in maintenance mode.');
    }

    final tpl = (omrExam['omr_templates'] as Map?) ?? const {};
    final examSubj = (omrExam['exam_subjects'] as Map?) ?? const {};
    final expectedSectionId = examSubj['section_id']?.toString();
    final qCount = (tpl['question_count'] as num?)?.toInt() ?? 50;
    final optCount = (tpl['option_count'] as num?)?.toInt() ?? 4;
    final pinDigits = (tpl['pin_digits'] as num?)?.toInt() ?? 10;

    final baseUri = localOmrUrl.replaceAll(RegExp(r'/+$'), '');
    final request = http.MultipartRequest('POST', Uri.parse('$baseUri/evaluate'))
      ..fields['question_count'] = '$qCount'
      ..fields['option_count'] = '$optCount'
      ..fields['pin_digits'] = '$pinDigits'
      ..fields['answer_key_json'] =
          jsonEncode(omrExam['answer_keys_json'] ?? const <String, dynamic>{})
      ..fields['marking_scheme_json'] =
          jsonEncode(omrExam['marking_scheme_json'] ?? const <String, dynamic>{})
      ..files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: fileName,
        ),
      );

    late final http.Response cvResp;
    try {
      final streamed = await request.send().timeout(const Duration(seconds: 30));
      cvResp = await http.Response.fromStream(streamed);
    } catch (e) {
      throw AppFailure(
        'Could not reach local OMR backend at $baseUri ($e). '
        'Start services/omr_service with uvicorn on port 8000.',
      );
    }

    if (cvResp.statusCode < 200 || cvResp.statusCode >= 300) {
      throw AppFailure(
        'OMR vision service returned HTTP ${cvResp.statusCode}: ${cvResp.body}',
      );
    }

    final cv = Map<String, dynamic>.from(jsonDecode(cvResp.body) as Map);
    final detectedPin = cv['detected_pin']?.toString();
    final flags = <String>[
      if (cv['flags'] is List)
        ...(cv['flags'] as List).map((e) => e.toString()),
    ];

    String? matchedStudentId;
    Map<String, dynamic>? matchedStudentInfo;
    var scanStatus = 'not_found';

    if (cv['status'] == 'unreadable') {
      scanStatus = 'error';
    } else if (detectedPin != null &&
        detectedPin.isNotEmpty &&
        !detectedPin.contains('?')) {
      final student = await _client
          .from('students')
          .select('id, pin_number, profiles(full_name)')
          .eq('school_id', omrExam['school_id'].toString())
          .ilike('pin_number', detectedPin)
          .limit(1)
          .maybeSingle();

      if (student != null) {
        matchedStudentId = student['id'].toString();
        final prof = student['profiles'] as Map?;
        matchedStudentInfo = {
          'id': matchedStudentId,
          'pin_number': student['pin_number'],
          'full_name': prof?['full_name']?.toString() ?? 'Student',
        };

        if (expectedSectionId != null && expectedSectionId.isNotEmpty) {
          final inSection = await _client
              .from('class_enrollments')
              .select('id')
              .eq('student_id', matchedStudentId)
              .eq('section_id', expectedSectionId)
              .eq('status', 'active')
              .limit(1)
              .maybeSingle();
          if (inSection == null) {
            flags.add('WRONG_SECTION');
          }
        }

        final existingResult = await _client
            .from('omr_results')
            .select('id, scan_id')
            .eq('omr_exam_id', omrExamId)
            .eq('student_id', matchedStudentId)
            .limit(1)
            .maybeSingle();

        if (existingResult != null) {
          flags.add('DUPLICATE_PIN');
          scanStatus = 'duplicate';
        } else if (flags.isNotEmpty) {
          scanStatus = 'flagged';
        } else {
          scanStatus = 'matched';
        }
      } else {
        flags.add('STUDENT_NOT_FOUND');
        scanStatus = 'not_found';
      }
    } else {
      flags.add('PIN_INCOMPLETE');
      scanStatus = 'not_found';
    }

    final scanRow = await _client
        .from('omr_scans')
        .insert({
          'school_id': omrExam['school_id'],
          'omr_exam_id': omrExamId,
          'exam_subject_id': omrExam['exam_subject_id'],
          'template_id': omrExam['template_id'],
          'batch_id': ?batchId,
          'student_id': matchedStudentId,
          'detected_pin': detectedPin,
          'detected_set': cv['detected_set'],
          'storage_path': storagePath,
          'score': cv['score'] ?? 0,
          'responses_json': cv['responses'] ?? const <String, dynamic>{},
          'flags_json': flags,
          'confidence_score': cv['confidence_min'],
          'processing_ms': cv['processing_ms'],
          'status': scanStatus,
          'scanned_by': userId,
        })
        .select('*, students(pin_number, profiles(full_name))')
        .single();

    if (matchedStudentId != null && scanStatus != 'duplicate') {
      await _client.from('omr_results').upsert(
        {
          'school_id': omrExam['school_id'],
          'scan_id': scanRow['id'],
          'omr_exam_id': omrExamId,
          'student_id': matchedStudentId,
          'correct_count': cv['correct_count'] ?? 0,
          'incorrect_count': cv['incorrect_count'] ?? 0,
          'unmarked_count': cv['unmarked_count'] ?? 0,
          'multi_count': cv['multi_count'] ?? 0,
          'total_score': cv['score'] ?? 0,
          'per_question_json': cv['responses'] ?? const <String, dynamic>{},
        },
        onConflict: 'omr_exam_id,student_id',
      );
    }

    return {
      'scan': Map<String, dynamic>.from(scanRow),
      'student': matchedStudentInfo,
      'evaluation': cv,
      'flags': flags,
      'status': scanStatus,
    };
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

  Future<List<Map<String, dynamic>>> fetchSchoolRevaluations(String schoolId) async {
    final res = await _client
        .from('revaluation_requests')
        .select('*, students(pin_number, profiles(full_name)), exam_subjects(max_marks, subjects(name, code), exams(name))')
        .eq('school_id', schoolId)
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
