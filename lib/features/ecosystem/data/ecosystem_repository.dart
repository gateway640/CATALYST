import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final ecosystemRepositoryProvider = Provider<EcosystemRepository>(
  (ref) => EcosystemRepository(Supabase.instance.client),
);

class EcosystemRepository {
  EcosystemRepository(this._client);

  final SupabaseClient _client;

  // ---------------------------------------------------------------------------
  // 1. Admissions Portal (Public + Admin)
  // ---------------------------------------------------------------------------
  Future<Map<String, dynamic>> listPublicPrograms([String? schoolCode]) async {
    final res = await _client.rpc('list_public_admission_programs', params: {
      'p_school_code':
          (schoolCode == null || schoolCode.trim().isEmpty) ? null : schoolCode.trim(),
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<Map<String, dynamic>> submitPublicAdmission({
    required String schoolId,
    required String programId,
    required String applicantName,
    required String email,
    required String phone,
    DateTime? dob,
    String? guardianName,
    String? guardianPhone,
    String? previousInstitution,
    double? qualifyingExamPct,
  }) async {
    final res = await _client.rpc('submit_public_admission', params: {
      'p_school_id': schoolId,
      'p_program_id': programId,
      'p_applicant_name': applicantName.trim(),
      'p_email': email.trim(),
      'p_phone': phone.trim(),
      'p_dob': dob?.toIso8601String().split('T').first,
      'p_guardian_name': guardianName?.trim(),
      'p_guardian_phone': guardianPhone?.trim(),
      'p_previous_institution': previousInstitution?.trim(),
      'p_qualifying_exam_pct': qualifyingExamPct,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<Map<String, dynamic>> checkPublicAdmissionStatus({
    required String applicationNo,
    required String email,
  }) async {
    final res = await _client.rpc('check_admission_status_public', params: {
      'p_application_no': applicationNo.trim(),
      'p_email': email.trim(),
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<List<Map<String, dynamic>>> fetchAdmissions(String schoolId) async {
    final res = await _client
        .from('admission_applications')
        .select('*, programs(name, code), sections(name, classes(name))')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> decideAdmission({
    required String applicationId,
    required String status,
    String? remarks,
    String? sectionId,
  }) async {
    await _client.rpc('decide_admission', params: {
      'p_application_id': applicationId,
      'p_status': status,
      'p_remarks': remarks?.trim(),
      'p_section_id': sectionId,
    });
  }

  // ---------------------------------------------------------------------------
  // 2. Course Registration, Syllabus Progress, Materials, Assignments & Mentoring
  // ---------------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchCourseRegistrations(
    String schoolId, {
    String? studentId,
  }) async {
    var query = _client
        .from('course_registrations')
        .select('*, subjects(name, code, credits, type), terms(name), students(pin_number, profiles(full_name))')
        .eq('school_id', schoolId);
    if (studentId != null) {
      query = query.eq('student_id', studentId);
    }
    final res = await query.order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> registerStudentCourse({
    required String schoolId,
    required String studentId,
    required String termId,
    required String subjectId,
    String registrationType = 'elective',
  }) async {
    await _client.from('course_registrations').upsert({
      'school_id': schoolId,
      'student_id': studentId,
      'term_id': termId,
      'subject_id': subjectId,
      'registration_type': registrationType,
      'status': 'registered',
    }, onConflict: 'student_id,term_id,subject_id');
  }

  Future<void> approveCourseRegistration(String regId, String status) async {
    await _client.from('course_registrations').update({
      'status': status,
      'approved_by': _client.auth.currentUser?.id,
    }).eq('id', regId);
  }

  Future<List<Map<String, dynamic>>> fetchSyllabusProgress(
      String schoolId) async {
    final res = await _client
        .from('syllabus_progress')
        .select('*, syllabus_units(unit_number, title, subjects(code, name)), teaching_assignments(subjects(code, name), sections(name, classes(name)))')
        .eq('school_id', schoolId)
        .order('updated_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> upsertSyllabusProgress({
    required String schoolId,
    required String teachingAssignmentId,
    required String syllabusUnitId,
    required String status,
    double completedHours = 0,
    String? lastTopic,
  }) async {
    await _client.from('syllabus_progress').upsert({
      'school_id': schoolId,
      'teaching_assignment_id': teachingAssignmentId,
      'syllabus_unit_id': syllabusUnitId,
      'status': status,
      'completed_hours': completedHours,
      'last_covered_topic': lastTopic?.trim(),
      'updated_by': _client.auth.currentUser?.id,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'teaching_assignment_id,syllabus_unit_id');
  }

  Future<List<Map<String, dynamic>>> fetchStudyMaterials(
      String schoolId) async {
    final res = await _client
        .from('study_materials')
        .select('*, subjects(code, name), sections(name)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createStudyMaterial({
    required String schoolId,
    required String subjectId,
    String? sectionId,
    required String title,
    String? description,
    String materialType = 'notes',
    String? externalUrl,
    int? unitNo,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    String? storagePath;
    if (fileBytes != null && fileName != null) {
      storagePath =
          '$schoolId/$subjectId/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await _client.storage
          .from('study-materials')
          .uploadBinary(storagePath, fileBytes);
    }
    await _client.from('study_materials').insert({
      'school_id': schoolId,
      'subject_id': subjectId,
      'section_id': ?sectionId,
      'uploaded_by': _client.auth.currentUser?.id,
      'title': title.trim(),
      'description': description?.trim(),
      'material_type': materialType,
      'storage_path': ?storagePath,
      'external_url': externalUrl?.trim(),
      'unit_no': ?unitNo,
    });
  }

  Future<String> getStudyMaterialSignedUrl(String path) =>
      _client.storage.from('study-materials').createSignedUrl(path, 180);

  Future<List<Map<String, dynamic>>> fetchAssignments(String schoolId) async {
    final res = await _client
        .from('assignments')
        .select('*, subjects(code, name), sections(name, classes(name))')
        .eq('school_id', schoolId)
        .order('due_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createAssignment({
    required String schoolId,
    required String subjectId,
    required String sectionId,
    String? facultyId,
    required String title,
    String? instructions,
    required DateTime dueAt,
    double maxMarks = 20,
  }) async {
    await _client.from('assignments').insert({
      'school_id': schoolId,
      'subject_id': subjectId,
      'section_id': sectionId,
      'faculty_id': ?facultyId,
      'created_by': _client.auth.currentUser?.id,
      'title': title.trim(),
      'instructions': instructions?.trim(),
      'due_at': dueAt.toUtc().toIso8601String(),
      'max_marks': maxMarks,
      'is_published': true,
    });
  }

  Future<List<Map<String, dynamic>>> fetchAssignmentSubmissions(
      String assignmentId) async {
    final res = await _client
        .from('assignment_submissions')
        .select('*, students(pin_number, profiles(full_name))')
        .eq('assignment_id', assignmentId)
        .order('submitted_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchMyAssignmentSubmissions(
      String studentId) async {
    final res = await _client
        .from('assignment_submissions')
        .select()
        .eq('student_id', studentId);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> submitAssignment({
    required String schoolId,
    required String assignmentId,
    String? submissionText,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    String? attachmentPath;
    if (fileBytes != null && fileName != null) {
      attachmentPath =
          '$schoolId/$assignmentId/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await _client.storage
          .from('assignments')
          .uploadBinary(attachmentPath, fileBytes);
    }
    await _client.rpc('submit_assignment', params: {
      'p_assignment_id': assignmentId,
      'p_submission_text': submissionText?.trim(),
      'p_attachment_path': attachmentPath,
    });
  }

  Future<String> getAssignmentSignedUrl(String path) =>
      _client.storage.from('assignments').createSignedUrl(path, 180);

  Future<void> gradeAssignmentSubmission({
    required String submissionId,
    required double marks,
    String? feedback,
  }) async {
    await _client.rpc('grade_assignment_submission', params: {
      'p_submission_id': submissionId,
      'p_marks': marks,
      'p_feedback': feedback?.trim(),
    });
  }

  Future<List<Map<String, dynamic>>> fetchMentorGroups(String schoolId) async {
    final res = await _client
        .from('mentor_groups')
        .select('*, faculty(employee_id, profiles(full_name)), students(pin_number, profiles(full_name)), mentor_meetings(*)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> assignMentor({
    required String schoolId,
    required String facultyId,
    required String studentId,
    String? notes,
  }) async {
    await _client.from('mentor_groups').upsert({
      'school_id': schoolId,
      'faculty_id': facultyId,
      'student_id': studentId,
      'notes': notes?.trim(),
    }, onConflict: 'school_id,faculty_id,student_id');
  }

  Future<void> logMentorMeeting({
    required String schoolId,
    required String mentorGroupId,
    required String summary,
    String? actionItems,
  }) async {
    await _client.from('mentor_meetings').insert({
      'school_id': schoolId,
      'mentor_group_id': mentorGroupId,
      'summary': summary.trim(),
      'action_items': actionItems?.trim(),
      'created_by': _client.auth.currentUser?.id,
    });
  }

  // ---------------------------------------------------------------------------
  // 3. Student Services, Anonymous Surveys, Helpdesk & Exam Cell
  // ---------------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchDocumentRequests(
      String schoolId) async {
    final res = await _client
        .from('document_requests')
        .select('*, students(pin_number, profiles(full_name))')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createDocumentRequest({
    required String schoolId,
    required String studentId,
    required String documentType,
    required String purpose,
  }) async {
    await _client.from('document_requests').insert({
      'school_id': schoolId,
      'student_id': studentId,
      'document_type': documentType,
      'purpose': purpose.trim(),
    });
  }

  Future<void> decideDocumentRequest({
    required String requestId,
    required String status,
    String? remark,
  }) async {
    await _client.from('document_requests').update({
      'status': status,
      'admin_remark': remark?.trim(),
      'processed_by': _client.auth.currentUser?.id,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', requestId);
  }

  Future<List<Map<String, dynamic>>> fetchHelpdeskTickets(
      String schoolId) async {
    final res = await _client
        .from('helpdesk_tickets')
        .select('*, profiles!helpdesk_tickets_requester_profile_id_fkey(full_name, role)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createHelpdeskTicket({
    required String schoolId,
    required String category,
    required String subject,
    required String description,
    String priority = 'normal',
  }) async {
    await _client.from('helpdesk_tickets').insert({
      'school_id': schoolId,
      'requester_profile_id': _client.auth.currentUser!.id,
      'category': category,
      'subject': subject.trim(),
      'description': description.trim(),
      'priority': priority,
    });
  }

  Future<void> updateHelpdeskTicket({
    required String ticketId,
    required String status,
    String? resolutionNote,
  }) async {
    await _client.from('helpdesk_tickets').update({
      'status': status,
      'resolution_note': resolutionNote?.trim(),
      'assigned_to': _client.auth.currentUser?.id,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', ticketId);
  }

  Future<List<Map<String, dynamic>>> fetchFeedbackSurveys(
      String schoolId) async {
    final res = await _client
        .from('feedback_surveys')
        .select('*, subjects(code, name)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createFeedbackSurvey({
    required String schoolId,
    required String title,
    String targetRole = 'student',
    String? subjectId,
    required List<String> questions,
  }) async {
    await _client.from('feedback_surveys').insert({
      'school_id': schoolId,
      'title': title.trim(),
      'target_role': targetRole,
      'subject_id': ?subjectId,
      'questions_json': questions,
      'created_by': _client.auth.currentUser?.id,
    });
  }

  Future<void> submitFeedbackResponse({
    required String surveyId,
    required Map<String, dynamic> answers,
  }) async {
    await _client.rpc('submit_feedback_response', params: {
      'p_survey_id': surveyId,
      'p_answers_json': answers,
    });
  }

  Future<List<Map<String, dynamic>>> fetchSurveyResponses(
      String surveyId) async {
    final res = await _client
        .from('feedback_responses')
        .select('answers_json, created_at')
        .eq('survey_id', surveyId);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // Exam Cell: Seating, Invigilation & Backlogs
  Future<List<Map<String, dynamic>>> fetchSeatingAllocations(
      String schoolId) async {
    final res = await _client
        .from('exam_seating_allocations')
        .select('*, rooms(name, building), students(pin_number, profiles(full_name)), exam_subjects(exam_date, subjects(code, name), exams(name))')
        .eq('school_id', schoolId)
        .order('seat_number');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> assignExamSeat({
    required String schoolId,
    required String examSubjectId,
    required String roomId,
    required String studentId,
    required String seatNumber,
  }) async {
    await _client.from('exam_seating_allocations').upsert({
      'school_id': schoolId,
      'exam_subject_id': examSubjectId,
      'room_id': roomId,
      'student_id': studentId,
      'seat_number': seatNumber.trim(),
    }, onConflict: 'exam_subject_id,student_id');
  }

  Future<List<Map<String, dynamic>>> fetchInvigilationDuties(
      String schoolId) async {
    final res = await _client
        .from('invigilation_duties')
        .select('*, rooms(name, building), faculty(employee_id, profiles(full_name)), exam_subjects(exam_date, subjects(code, name), exams(name))')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> assignInvigilationDuty({
    required String schoolId,
    required String examSubjectId,
    required String roomId,
    required String facultyId,
    String dutyRole = 'invigilator',
  }) async {
    await _client.from('invigilation_duties').upsert({
      'school_id': schoolId,
      'exam_subject_id': examSubjectId,
      'room_id': roomId,
      'faculty_id': facultyId,
      'duty_role': dutyRole,
    }, onConflict: 'exam_subject_id,room_id,faculty_id');
  }

  Future<List<Map<String, dynamic>>> fetchBacklogRegistrations(
      String schoolId) async {
    final res = await _client
        .from('backlog_registrations')
        .select('*, subjects(code, name), exams(name), students(pin_number, profiles(full_name))')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> registerBacklogExam({
    required String schoolId,
    required String studentId,
    String? examId,
    required String subjectId,
  }) async {
    await _client.from('backlog_registrations').insert({
      'school_id': schoolId,
      'student_id': studentId,
      'exam_id': ?examId,
      'subject_id': subjectId,
    });
  }

  Future<void> updateBacklogStatus(String id, String status, {bool? feePaid}) async {
    await _client.from('backlog_registrations').update({
      'status': status,
      'fee_paid': ?feePaid,
    }).eq('id', id);
  }

  // ---------------------------------------------------------------------------
  // 4. Hostel Ecosystem (Buildings, Rooms, Allocations, Gate Pass QR, Mess, Feedback)
  // ---------------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchHostels(String schoolId) async {
    final query = _client.from('hostels').select('*, hostel_rooms(*)');
    final res = schoolId.isEmpty
        ? await query.isFilter('school_id', null).order('name')
        : await query.or('school_id.is.null,school_id.eq.$schoolId').order('name');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createHostel({
    required String? schoolId,
    required String name,
    required String code,
    required String genderType,
    String? wardenName,
    String? wardenPhone,
    int capacity = 100,
  }) async {
    await _client.from('hostels').insert({
      'school_id': (schoolId == null || schoolId.isEmpty) ? null : schoolId,
      'name': name.trim(),
      'code': code.trim().toUpperCase(),
      'gender_type': genderType,
      'warden_name': wardenName?.trim(),
      'warden_phone': wardenPhone?.trim(),
      'total_capacity': capacity,
    });
  }

  Future<void> createHostelRoom({
    required String schoolId,
    required String hostelId,
    required String roomNumber,
    int capacity = 2,
    String roomType = 'non_ac',
    double monthlyFee = 4500,
  }) async {
    await _client.from('hostel_rooms').insert({
      'school_id': schoolId,
      'hostel_id': hostelId,
      'room_number': roomNumber.trim(),
      'capacity': capacity,
      'room_type': roomType,
      'monthly_fee': monthlyFee,
    });
  }

  Future<List<Map<String, dynamic>>> fetchHostelAllocations(
      String schoolId) async {
    final res = await _client
        .from('hostel_allocations')
        .select('*, hostels(name, code, warden_name, warden_phone), hostel_rooms(room_number, monthly_fee, room_type), students(pin_number, profiles(full_name))')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> allocateHostelRoom({
    required String schoolId,
    required String hostelId,
    required String roomId,
    required String studentId,
    String? bedNo,
  }) async {
    await _client.from('hostel_allocations').insert({
      'school_id': schoolId,
      'hostel_id': hostelId,
      'room_id': roomId,
      'student_id': studentId,
      'bed_no': bedNo?.trim(),
      'status': 'active',
    });
  }

  Future<List<Map<String, dynamic>>> fetchHostelGatePasses(
      String schoolId) async {
    final res = await _client
        .from('hostel_gate_passes')
        .select('*, students(pin_number, profiles(full_name)), hostels(name)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> requestHostelGatePass({
    required String schoolId,
    required String studentId,
    String? hostelId,
    required String passType,
    required String destination,
    required String reason,
    required DateTime departureAt,
    required DateTime expectedReturnAt,
  }) async {
    await _client.from('hostel_gate_passes').insert({
      'school_id': schoolId,
      'student_id': studentId,
      'hostel_id': ?hostelId,
      'pass_type': passType,
      'destination': destination.trim(),
      'reason': reason.trim(),
      'departure_at': departureAt.toUtc().toIso8601String(),
      'expected_return_at': expectedReturnAt.toUtc().toIso8601String(),
    });
  }

  Future<void> decideGatePass({
    required String passId,
    required String status,
    String? remark,
  }) async {
    await _client.rpc('decide_hostel_gate_pass', params: {
      'p_pass_id': passId,
      'p_status': status,
      'p_remark': remark?.trim(),
    });
  }

  Future<List<Map<String, dynamic>>> fetchMessMenus(String schoolId) async {
    final res = await _client
        .from('hostel_mess_menus')
        .select()
        .eq('school_id', schoolId)
        .order('day_of_week');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> upsertMessMenu({
    required String schoolId,
    required int dayOfWeek,
    required String mealType,
    required String menuItems,
    String? timings,
  }) async {
    await _client.from('hostel_mess_menus').upsert({
      'school_id': schoolId,
      'day_of_week': dayOfWeek,
      'meal_type': mealType,
      'menu_items': menuItems.trim(),
      'timings': timings?.trim(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'school_id,day_of_week,meal_type');
  }

  Future<List<Map<String, dynamic>>> fetchHostelFeedback(
      String schoolId) async {
    final res = await _client
        .from('hostel_feedback')
        .select('*, students(pin_number, profiles(full_name)), hostels(name)')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> submitHostelFeedback({
    required String schoolId,
    required String studentId,
    String? hostelId,
    required String category,
    required int rating,
    required String comment,
  }) async {
    await _client.from('hostel_feedback').insert({
      'school_id': schoolId,
      'student_id': studentId,
      'hostel_id': ?hostelId,
      'category': category,
      'rating': rating,
      'comment': comment.trim(),
    });
  }

  Future<void> resolveHostelFeedback(String id, String status, String? note) async {
    await _client.from('hostel_feedback').update({
      'status': status,
      'resolution_note': note?.trim(),
    }).eq('id', id);
  }

  // ---------------------------------------------------------------------------
  // 5. Transport & Live Bus Tracking (Realtime)
  // ---------------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchTransportRoutes(
      String schoolId) async {
    final query = _client.from('transport_routes').select();
    final res = schoolId.isEmpty
        ? await query.isFilter('school_id', null).order('route_code')
        : await query
            .or('school_id.is.null,school_id.eq.$schoolId')
            .order('route_code');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createTransportRoute({
    required String? schoolId,
    required String routeCode,
    required String routeName,
    required String startPoint,
    required List<Map<String, dynamic>> stops,
    String? vehicleNo,
    String? driverName,
    String? driverPhone,
    double annualFee = 18000,
  }) async {
    await _client.from('transport_routes').insert({
      'school_id': (schoolId == null || schoolId.isEmpty) ? null : schoolId,
      'route_code': routeCode.trim().toUpperCase(),
      'route_name': routeName.trim(),
      'start_point': startPoint.trim(),
      'stops_json': stops,
      'vehicle_no': vehicleNo?.trim(),
      'driver_name': driverName?.trim(),
      'driver_phone': driverPhone?.trim(),
      'annual_fee': annualFee,
    });
  }

  Future<void> updateBusLiveStatus({
    required String routeId,
    required String tripStatus,
    required String currentStopName,
    int? etaMinutes,
  }) async {
    await _client.rpc('update_bus_live_status', params: {
      'p_route_id': routeId,
      'p_trip_status': tripStatus,
      'p_current_stop_name': currentStopName.trim(),
      'p_eta_minutes': etaMinutes,
    });
  }

  Future<List<Map<String, dynamic>>> fetchTransportAllocations(
      String schoolId) async {
    final res = await _client
        .from('transport_allocations')
        .select('*, transport_routes(route_code, route_name, vehicle_no, driver_name, driver_phone), students(pin_number, profiles(full_name))')
        .eq('school_id', schoolId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> allocateBusPass({
    required String schoolId,
    required String routeId,
    required String studentId,
    required String boardingStop,
  }) async {
    final passNo =
        'BUS-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 100000}';
    await _client.from('transport_allocations').upsert({
      'school_id': schoolId,
      'route_id': routeId,
      'student_id': studentId,
      'boarding_stop': boardingStop.trim(),
      'pass_number': passNo,
      'status': 'active',
    }, onConflict: 'school_id,student_id,route_id');
  }

  // ---------------------------------------------------------------------------
  // 6. Library Catalog & Book Circulation
  // ---------------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchLibraryBooks(String schoolId) async {
    final query = _client.from('library_books').select();
    final res = schoolId.isEmpty
        ? await query.isFilter('school_id', null).order('title')
        : await query
            .or('school_id.is.null,school_id.eq.$schoolId')
            .order('title');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> addLibraryBook({
    required String? schoolId,
    required String title,
    required String author,
    String? isbn,
    String? category,
    String? shelfCode,
    int totalCopies = 1,
  }) async {
    await _client.from('library_books').insert({
      'school_id': (schoolId == null || schoolId.isEmpty) ? null : schoolId,
      'title': title.trim(),
      'author': author.trim(),
      'isbn': isbn?.trim(),
      'category': category?.trim() ?? 'general',
      'shelf_code': shelfCode?.trim(),
      'total_copies': totalCopies,
      'available_copies': totalCopies,
    });
  }

  Future<List<Map<String, dynamic>>> fetchLibraryIssues(
      String schoolId) async {
    final res = await _client
        .from('library_issues')
        .select('*, library_books(title, author, isbn), profiles!library_issues_borrower_profile_id_fkey(full_name, role)')
        .eq('school_id', schoolId)
        .order('issued_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> issueBook({
    required String bookId,
    required String borrowerProfileId,
    int days = 14,
  }) async {
    await _client.rpc('issue_library_book', params: {
      'p_book_id': bookId,
      'p_borrower_profile_id': borrowerProfileId,
      'p_days': days,
    });
  }

  Future<void> returnBook({
    required String issueId,
    double fineAmount = 0,
  }) async {
    await _client.rpc('return_library_book', params: {
      'p_issue_id': issueId,
      'p_fine_amount': fineAmount,
    });
  }

  // ---------------------------------------------------------------------------
  // 7. Campus Life: Clubs, Events, Placement Drives & Scholarships
  // ---------------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchCampusClubs(String schoolId) async {
    final query =
        _client.from('campus_clubs').select('*, faculty(profiles(full_name))');
    final res = schoolId.isEmpty
        ? await query.isFilter('school_id', null).order('name')
        : await query.or('school_id.is.null,school_id.eq.$schoolId').order('name');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createCampusClub({
    required String? schoolId,
    required String name,
    required String category,
    String? description,
    String? schedule,
  }) async {
    await _client.from('campus_clubs').insert({
      'school_id': (schoolId == null || schoolId.isEmpty) ? null : schoolId,
      'name': name.trim(),
      'category': category.trim(),
      'description': description?.trim(),
      'meeting_schedule': schedule?.trim(),
    });
  }

  Future<List<Map<String, dynamic>>> fetchCampusEvents(String schoolId) async {
    final res = await _client
        .from('campus_events')
        .select('*, campus_clubs(name), event_registrations(id, profile_id)')
        .eq('school_id', schoolId)
        .order('start_at');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createCampusEvent({
    required String schoolId,
    String? clubId,
    required String title,
    required String eventType,
    String? venue,
    required DateTime startAt,
    required DateTime endAt,
    String? description,
  }) async {
    await _client.from('campus_events').insert({
      'school_id': schoolId,
      'club_id': ?clubId,
      'title': title.trim(),
      'event_type': eventType,
      'venue': venue?.trim(),
      'start_at': startAt.toUtc().toIso8601String(),
      'end_at': endAt.toUtc().toIso8601String(),
      'description': description?.trim(),
      'created_by': _client.auth.currentUser?.id,
    });
  }

  Future<void> registerForEvent({
    required String schoolId,
    required String eventId,
  }) async {
    await _client.from('event_registrations').upsert({
      'school_id': schoolId,
      'event_id': eventId,
      'profile_id': _client.auth.currentUser!.id,
    }, onConflict: 'event_id,profile_id');
  }

  Future<List<Map<String, dynamic>>> fetchPlacementDrives(
      String schoolId) async {
    final query = _client
        .from('placement_drives')
        .select('*, placement_applications(id, student_id, status)');
    final res = schoolId.isEmpty
        ? await query.isFilter('school_id', null).order('drive_date')
        : await query
            .or('school_id.is.null,school_id.eq.$schoolId')
            .order('drive_date');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createPlacementDrive({
    required String? schoolId,
    required String companyName,
    required String roleTitle,
    String? packageLpa,
    String? location,
    double minCgpa = 6.0,
    required DateTime driveDate,
    String? description,
  }) async {
    await _client.from('placement_drives').insert({
      'school_id': (schoolId == null || schoolId.isEmpty) ? null : schoolId,
      'company_name': companyName.trim(),
      'role_title': roleTitle.trim(),
      'package_lpa': packageLpa?.trim(),
      'location': location?.trim(),
      'min_cgpa': minCgpa,
      'drive_date': driveDate.toIso8601String().split('T').first,
      'description': description?.trim(),
      'created_by': _client.auth.currentUser?.id,
    });
  }

  Future<void> applyPlacementDrive({
    required String schoolId,
    required String driveId,
    required String studentId,
    double? cgpaSnapshot,
    String? resumeUrl,
  }) async {
    await _client.from('placement_applications').upsert({
      'school_id': schoolId,
      'drive_id': driveId,
      'student_id': studentId,
      'cgpa_snapshot': ?cgpaSnapshot,
      'resume_url': resumeUrl?.trim(),
    }, onConflict: 'drive_id,student_id');
  }

  Future<void> updatePlacementApplicationStatus(String appId, String status) async {
    await _client
        .from('placement_applications')
        .update({'status': status})
        .eq('id', appId);
  }

  Future<List<Map<String, dynamic>>> fetchScholarships(String schoolId) async {
    final query = _client
        .from('scholarships')
        .select('*, scholarship_applications(*, students(pin_number, profiles(full_name)))');
    final res = schoolId.isEmpty
        ? await query.isFilter('school_id', null).order('created_at', ascending: false)
        : await query
            .or('school_id.is.null,school_id.eq.$schoolId')
            .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createScholarship({
    required String? schoolId,
    required String name,
    required String provider,
    required double amount,
    String? eligibility,
  }) async {
    await _client.from('scholarships').insert({
      'school_id': (schoolId == null || schoolId.isEmpty) ? null : schoolId,
      'name': name.trim(),
      'provider': provider,
      'amount': amount,
      'eligibility_criteria': eligibility?.trim(),
    });
  }

  Future<void> applyScholarship({
    required String schoolId,
    required String scholarshipId,
    required String studentId,
    required String statement,
    double? annualIncome,
  }) async {
    await _client.from('scholarship_applications').insert({
      'school_id': schoolId,
      'scholarship_id': scholarshipId,
      'student_id': studentId,
      'statement': statement.trim(),
      'annual_family_income': ?annualIncome,
    });
  }

  Future<void> decideScholarshipApplication({
    required String appId,
    required String status,
    String? remark,
  }) async {
    await _client.from('scholarship_applications').update({
      'status': status,
      'reviewer_remark': remark?.trim(),
      'reviewed_by': _client.auth.currentUser?.id,
    }).eq('id', appId);
  }
}
