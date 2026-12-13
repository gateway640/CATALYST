import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/offline/local_database.dart';
import '../domain/attendance_models.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(
    Supabase.instance.client,
    ref.watch(offlineQueueProvider),
  );
});

class AttendanceRepository {
  final SupabaseClient _client;
  final OfflineQueueStore _offlineQueue;

  AttendanceRepository(this._client, this._offlineQueue);

  Future<String?> fetchFacultyIdForCurrentUser() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;
    final row = await _client
        .from('faculty')
        .select('id')
        .eq('profile_id', uid)
        .maybeSingle();
    return row?['id'] as String?;
  }

  Future<String?> fetchStudentIdForCurrentUser() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;
    final row = await _client
        .from('students')
        .select('id')
        .eq('profile_id', uid)
        .maybeSingle();
    return row?['id'] as String?;
  }

  Future<List<StudentAttendanceItem>> fetchStudentsForSection(
      String sectionId) async {
    final res = await _client
        .from('class_enrollments')
        .select('student_id, roll_number, students(pin_number, profiles(full_name))')
        .eq('section_id', sectionId)
        .eq('status', 'active')
        .order('roll_number');

    return res.map((row) {
      final stu = row['students'] as Map<String, dynamic>? ?? {};
      final profile = stu['profiles'] as Map<String, dynamic>? ?? {};
      return StudentAttendanceItem(
        studentId: row['student_id'] as String,
        pinNumber: stu['pin_number'] as String? ?? '—',
        fullName: profile['full_name'] as String? ?? 'Student',
        status: 'present',
      );
    }).toList();
  }

  /// Submits attendance atomically via `save_attendance_batch` RPC.
  /// Falls back to Drift/Web offline queue with idempotency key if offline.
  Future<bool> submitAttendance({
    required String collegeId,
    required String sectionId,
    required String subjectId,
    required String facultyId,
    required DateTime sessionDate,
    required List<StudentAttendanceItem> items,
    String? topicCovered,
  }) async {
    final dateStr = sessionDate.toIso8601String().split('T').first;
    final idempotencyKey = 'att_${sectionId}_${subjectId}_$dateStr';
    final recordsJson = items
        .map((i) => {
              'student_id': i.studentId,
              'status': i.status,
              'remarks': i.remarks,
            })
        .toList();

    final payload = {
      'college_id': collegeId,
      'section_id': sectionId,
      'subject_id': subjectId,
      'faculty_id': facultyId,
      'session_date': dateStr,
      'topic_covered': topicCovered,
      'idempotency_key': idempotencyKey,
      'records': recordsJson,
    };

    try {
      await _client.rpc('save_attendance_batch', params: {
        'p_college_id': collegeId,
        'p_section_id': sectionId,
        'p_subject_id': subjectId,
        'p_faculty_id': facultyId,
        'p_session_date': dateStr,
        'p_topic_covered': topicCovered,
        'p_idempotency_key': idempotencyKey,
        'p_records': recordsJson,
      });
      return true;
    } catch (_) {
      await _offlineQueue.enqueue(
        idempotencyKey: idempotencyKey,
        entityType: 'attendance',
        payloadJson: jsonEncode(payload),
      );
      return false;
    }
  }

  /// Syncs queued attendance batches idempotently on reconnect.
  Future<int> processOfflineSyncQueue() async {
    final pending = await _offlineQueue.getPending();
    int syncedCount = 0;

    for (final item in pending) {
      if (item.entityType == 'attendance') {
        try {
          final data = jsonDecode(item.payloadJson) as Map<String, dynamic>;
          await _client.rpc('save_attendance_batch', params: {
            'p_college_id': data['college_id'],
            'p_section_id': data['section_id'],
            'p_subject_id': data['subject_id'],
            'p_faculty_id': data['faculty_id'],
            'p_session_date': data['session_date'],
            'p_topic_covered': data['topic_covered'],
            'p_idempotency_key': data['idempotency_key'],
            'p_records': data['records'],
          });
          await _offlineQueue.markSynced(item);
          syncedCount++;
        } catch (_) {
          // Retain in queue for next retry
        }
      }
    }
    return syncedCount;
  }

  // --- Attendance History, Defaulters & Corrections ---
  Future<List<Map<String, dynamic>>> fetchCollegeAttendanceSessions(
      String collegeId) async {
    final res = await _client
        .from('attendance_sessions')
        .select('id, session_date, topic_covered, sections(name), subjects(name, code), faculty(profiles(full_name))')
        .eq('college_id', collegeId)
        .order('session_date', ascending: false)
        .limit(60);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchCollegeDefaulters(
    String collegeId, {
    double threshold = 75.0,
  }) async {
    final res = await _client
        .from('attendance_summary')
        .select('student_id, total_sessions, present_count, late_count, excused_count, percentage, subjects(name, code), students(pin_number, profiles(full_name))')
        .eq('college_id', collegeId)
        .lt('percentage', threshold)
        .order('percentage');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchStudentAttendanceSummary(
      String studentId) async {
    final res = await _client
        .from('attendance_summary')
        .select('*, subjects(name, code)')
        .eq('student_id', studentId)
        .order('percentage');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchStudentRecentAttendanceRecords(
      String studentId) async {
    final res = await _client
        .from('attendance_records')
        .select('id, status, remarks, attendance_sessions(session_date, topic_covered, subjects(name, code))')
        .eq('student_id', studentId)
        .order('created_at', ascending: false)
        .limit(60);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // --- Timetable & Clash-Checked Scheduling ---
  Future<List<Map<String, dynamic>>> fetchTimetableSlots(String collegeId) async {
    final res = await _client
        .from('timetable_slots')
        .select()
        .eq('college_id', collegeId)
        .order('slot_order');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createTimetableSlot({
    required String collegeId,
    required String name,
    required String startTime,
    required String endTime,
    required int slotOrder,
  }) async {
    await _client.from('timetable_slots').insert({
      'college_id': collegeId,
      'name': name.trim(),
      'start_time': startTime,
      'end_time': endTime,
      'slot_order': slotOrder,
    });
  }

  Future<List<Map<String, dynamic>>> fetchTimetables(String collegeId) async {
    final res = await _client
        .from('timetables')
        .select('id, day_of_week, section_id, subject_id, faculty_id, room_id, slot_id, term_id, sections(name), subjects(name, code), faculty(profiles(full_name)), rooms(name), timetable_slots(name, start_time, end_time, slot_order)')
        .eq('college_id', collegeId)
        .eq('is_active', true)
        .order('day_of_week');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createTimetableEntry({
    required String collegeId,
    required String termId,
    required String sectionId,
    required String subjectId,
    required String facultyId,
    String? roomId,
    required String slotId,
    required int dayOfWeek,
  }) async {
    try {
      await _client.from('timetables').insert({
        'college_id': collegeId,
        'term_id': termId,
        'section_id': sectionId,
        'subject_id': subjectId,
        'faculty_id': facultyId,
        'room_id': ?roomId,
        'slot_id': slotId,
        'day_of_week': dayOfWeek,
      });
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw const AppFailure(
          'Schedule clash detected: that faculty member, room, or section is already booked for this day & period.',
          code: 'TIMETABLE_CLASH',
        );
      }
      throw AppFailure(e.message);
    }
  }

  Future<void> deleteTimetableEntry(String id) async {
    await _client.from('timetables').delete().eq('id', id);
  }

  Future<Set<String>> fetchApprovedLeaveStudentProfileIds(
      String collegeId, DateTime date) async {
    final d = date.toIso8601String().split('T').first;
    final res = await _client
        .from('leave_requests')
        .select('applicant_id')
        .eq('college_id', collegeId)
        .eq('applicant_role', 'student')
        .eq('status', 'approved')
        .lte('start_date', d)
        .gte('end_date', d);
    return res.map((e) => e['applicant_id'].toString()).toSet();
  }

  Future<Set<String>> fetchApprovedLeaveStudentIds(
      String collegeId, DateTime date) async {
    final profIds = await fetchApprovedLeaveStudentProfileIds(collegeId, date);
    if (profIds.isEmpty) return {};
    final stuRows = await _client
        .from('students')
        .select('id')
        .eq('college_id', collegeId)
        .inFilter('profile_id', profIds.toList());
    return stuRows.map((e) => e['id'].toString()).toSet();
  }

  Future<List<Map<String, dynamic>>> fetchSessionRecords(String sessionId) async {
    final res = await _client
        .from('attendance_records')
        .select('id, status, remarks, student_id, students(pin_number, profiles(full_name))')
        .eq('session_id', sessionId)
        .order('created_at');
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> requestAttendanceCorrection({
    required String recordId,
    required String newStatus,
    required String reason,
  }) async {
    await _client.rpc('request_attendance_correction', params: {
      'p_record_id': recordId,
      'p_new_status': newStatus,
      'p_reason': reason,
    });
  }

  Future<List<Map<String, dynamic>>> fetchCollegeCorrections(String collegeId) async {
    final res = await _client
        .from('attendance_corrections')
        .select('*, attendance_records(session_id, students(pin_number, profiles(full_name)), attendance_sessions(session_date, subjects(code, name))), profiles!attendance_corrections_requested_by_fkey(full_name)')
        .eq('college_id', collegeId)
        .order('created_at', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> decideAttendanceCorrection({
    required String correctionId,
    required String decision,
    String? comment,
  }) async {
    await _client.rpc('decide_attendance_correction', params: {
      'p_correction_id': correctionId,
      'p_decision': decision,
      'p_comment': comment,
    });
  }

  Future<List<Map<String, dynamic>>> fetchTimetableSubstitutions(String collegeId) async {
    final res = await _client
        .from('timetable_substitutions')
        .select('*, timetables(day_of_week, timetable_slots(name), subjects(code), sections(name)), orig:faculty!timetable_substitutions_original_faculty_id_fkey(profiles(full_name)), sub:faculty!timetable_substitutions_substitute_faculty_id_fkey(profiles(full_name))')
        .eq('college_id', collegeId)
        .order('sub_date', ascending: false);
    return res.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> createTimetableSubstitution({
    required String collegeId,
    required String timetableId,
    required DateTime subDate,
    required String originalFacultyId,
    required String substituteFacultyId,
    String? reason,
  }) async {
    await _client.from('timetable_substitutions').insert({
      'college_id': collegeId,
      'timetable_id': timetableId,
      'sub_date': subDate.toIso8601String().split('T').first,
      'original_faculty_id': originalFacultyId,
      'substitute_faculty_id': substituteFacultyId,
      'reason': reason?.trim(),
      'status': 'assigned',
      'created_by': _client.auth.currentUser?.id,
    });
  }
}
