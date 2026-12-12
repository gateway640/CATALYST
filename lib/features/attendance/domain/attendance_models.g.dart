// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttendanceSession _$AttendanceSessionFromJson(Map<String, dynamic> json) =>
    _AttendanceSession(
      id: json['id'] as String,
      collegeId: json['college_id'] as String,
      sectionId: json['section_id'] as String,
      subjectId: json['subject_id'] as String,
      facultyId: json['faculty_id'] as String,
      sessionDate: DateTime.parse(json['session_date'] as String),
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      topicCovered: json['topic_covered'] as String?,
      isFinalized: json['is_finalized'] as bool? ?? false,
    );

Map<String, dynamic> _$AttendanceSessionToJson(_AttendanceSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'college_id': instance.collegeId,
      'section_id': instance.sectionId,
      'subject_id': instance.subjectId,
      'faculty_id': instance.facultyId,
      'session_date': instance.sessionDate.toIso8601String(),
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'topic_covered': instance.topicCovered,
      'is_finalized': instance.isFinalized,
    };

_AttendanceRecord _$AttendanceRecordFromJson(Map<String, dynamic> json) =>
    _AttendanceRecord(
      id: json['id'] as String,
      sessionId: json['session_id'] as String,
      studentId: json['student_id'] as String,
      collegeId: json['college_id'] as String,
      status: json['status'] as String,
      remarks: json['remarks'] as String?,
      markedBy: json['marked_by'] as String,
    );

Map<String, dynamic> _$AttendanceRecordToJson(_AttendanceRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'session_id': instance.sessionId,
      'student_id': instance.studentId,
      'college_id': instance.collegeId,
      'status': instance.status,
      'remarks': instance.remarks,
      'marked_by': instance.markedBy,
    };

_StudentAttendanceItem _$StudentAttendanceItemFromJson(
  Map<String, dynamic> json,
) => _StudentAttendanceItem(
  studentId: json['studentId'] as String,
  pinNumber: json['pinNumber'] as String,
  fullName: json['fullName'] as String,
  status: json['status'] as String? ?? 'present',
  remarks: json['remarks'] as String?,
);

Map<String, dynamic> _$StudentAttendanceItemToJson(
  _StudentAttendanceItem instance,
) => <String, dynamic>{
  'studentId': instance.studentId,
  'pinNumber': instance.pinNumber,
  'fullName': instance.fullName,
  'status': instance.status,
  'remarks': instance.remarks,
};
