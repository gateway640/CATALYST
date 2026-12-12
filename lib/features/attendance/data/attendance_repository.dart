import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/offline/local_database.dart';
import '../domain/attendance_models.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(
    Supabase.instance.client,
    ref.read(catalystLocalDbProvider),
  );
});

class AttendanceRepository {
  final SupabaseClient _client;
  final CatalystLocalDb? _localDb;

  AttendanceRepository(this._client, this._localDb);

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

  /// Submits attendance session and records. If offline, stores in Drift queue.
  Future<void> submitAttendance({
    required String collegeId,
    required String sectionId,
    required String subjectId,
    required String facultyId,
    required String markedBy,
    required DateTime sessionDate,
    required List<StudentAttendanceItem> items,
    String? topicCovered,
  }) async {
    final payload = {
      'college_id': collegeId,
      'section_id': sectionId,
      'subject_id': subjectId,
      'faculty_id': facultyId,
      'marked_by': markedBy,
      'session_date': sessionDate.toIso8601String().split('T').first,
      'topic_covered': topicCovered,
      'records': items
          .map((i) => {
                'student_id': i.studentId,
                'status': i.status,
                'remarks': i.remarks,
              })
          .toList(),
    };

    try {
      // Create Attendance Session
      final session = await _client
          .from('attendance_sessions')
          .insert({
            'college_id': collegeId,
            'section_id': sectionId,
            'subject_id': subjectId,
            'faculty_id': facultyId,
            'session_date': sessionDate.toIso8601String().split('T').first,
            'topic_covered': topicCovered,
            'is_finalized': true,
          })
          .select('id')
          .single();

      final sessionId = session['id'] as String;

      // Insert Records in Batch
      final records = items
          .map((i) => {
                'session_id': sessionId,
                'student_id': i.studentId,
                'college_id': collegeId,
                'status': i.status,
                'remarks': i.remarks,
                'marked_by': markedBy,
              })
          .toList();

      await _client.from('attendance_records').insert(records);
    } catch (e) {
      // Offline fallback: Queue mutation to local Drift database
      await _localDb?.queueOfflineMutation(
        idempotencyKey:
            'att_${sectionId}_${subjectId}_${sessionDate.toIso8601String()}',
        entityType: 'attendance',
        payloadJson: jsonEncode(payload),
      );
    }
  }

  /// Syncs queued attendance records once online connectivity is restored
  Future<int> processOfflineSyncQueue() async {
    final db = _localDb;
    if (db == null) return 0;
    final pending = await db.getPendingQueue();
    int syncedCount = 0;

    for (final item in pending) {
      if (item.entityType == 'attendance') {
        try {
          final data = jsonDecode(item.payloadJson) as Map<String, dynamic>;
          final records = data['records'] as List<dynamic>;

          final session = await _client
              .from('attendance_sessions')
              .insert({
                'college_id': data['college_id'],
                'section_id': data['section_id'],
                'subject_id': data['subject_id'],
                'faculty_id': data['faculty_id'],
                'session_date': data['session_date'],
                'topic_covered': data['topic_covered'],
                'is_finalized': true,
              })
              .select('id')
              .single();

          final sessionId = session['id'] as String;

          final recordInserts = records
              .map((r) => {
                    'session_id': sessionId,
                    'student_id': r['student_id'],
                    'college_id': data['college_id'],
                    'status': r['status'],
                    'remarks': r['remarks'],
                    'marked_by': data['marked_by'],
                  })
              .toList();

          await _client.from('attendance_records').insert(recordInserts);
          await db.markQueueItemProcessed(item.id);
          syncedCount++;
        } catch (_) {
          // Leave in queue for next retry cycle
        }
      }
    }
    return syncedCount;
  }
}
