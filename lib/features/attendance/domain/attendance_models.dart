import 'package:freezed_annotation/freezed_annotation.dart';

part 'attendance_models.freezed.dart';
part 'attendance_models.g.dart';

@freezed
abstract class AttendanceSession with _$AttendanceSession {
  const factory AttendanceSession({
    required String id,
    @JsonKey(name: 'college_id') required String collegeId,
    @JsonKey(name: 'section_id') required String sectionId,
    @JsonKey(name: 'subject_id') required String subjectId,
    @JsonKey(name: 'faculty_id') required String facultyId,
    @JsonKey(name: 'session_date') required DateTime sessionDate,
    @JsonKey(name: 'start_time') String? startTime,
    @JsonKey(name: 'end_time') String? endTime,
    @JsonKey(name: 'topic_covered') String? topicCovered,
    @JsonKey(name: 'is_finalized') @Default(false) bool isFinalized,
  }) = _AttendanceSession;

  factory AttendanceSession.fromJson(Map<String, dynamic> json) =>
      _$AttendanceSessionFromJson(json);
}

@freezed
abstract class AttendanceRecord with _$AttendanceRecord {
  const factory AttendanceRecord({
    required String id,
    @JsonKey(name: 'session_id') required String sessionId,
    @JsonKey(name: 'student_id') required String studentId,
    @JsonKey(name: 'college_id') required String collegeId,
    required String status, // 'present', 'absent', 'late', 'excused'
    String? remarks,
    @JsonKey(name: 'marked_by') required String markedBy,
  }) = _AttendanceRecord;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      _$AttendanceRecordFromJson(json);
}

@freezed
abstract class StudentAttendanceItem with _$StudentAttendanceItem {
  const factory StudentAttendanceItem({
    required String studentId,
    required String pinNumber,
    required String fullName,
    @Default('present') String status,
    String? remarks,
  }) = _StudentAttendanceItem;

  factory StudentAttendanceItem.fromJson(Map<String, dynamic> json) =>
      _$StudentAttendanceItemFromJson(json);
}
