// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExamItem _$ExamItemFromJson(Map<String, dynamic> json) => _ExamItem(
  id: json['id'] as String,
  schoolId: json['school_id'] as String,
  academicYearId: json['academic_year_id'] as String,
  termId: json['term_id'] as String,
  name: json['name'] as String,
  examType: json['exam_type'] as String? ?? 'internal',
  startDate: DateTime.parse(json['start_date'] as String),
  endDate: DateTime.parse(json['end_date'] as String),
  isPublished: json['is_published'] as bool? ?? false,
  status: json['status'] as String? ?? 'scheduled',
);

Map<String, dynamic> _$ExamItemToJson(_ExamItem instance) => <String, dynamic>{
  'id': instance.id,
  'school_id': instance.schoolId,
  'academic_year_id': instance.academicYearId,
  'term_id': instance.termId,
  'name': instance.name,
  'exam_type': instance.examType,
  'start_date': instance.startDate.toIso8601String(),
  'end_date': instance.endDate.toIso8601String(),
  'is_published': instance.isPublished,
  'status': instance.status,
};

_ExamSubjectItem _$ExamSubjectItemFromJson(Map<String, dynamic> json) =>
    _ExamSubjectItem(
      id: json['id'] as String,
      examId: json['exam_id'] as String,
      subjectId: json['subject_id'] as String,
      sectionId: json['section_id'] as String,
      examDate: DateTime.parse(json['exam_date'] as String),
      maxMarks: (json['max_marks'] as num?)?.toDouble() ?? 100.0,
      passMarks: (json['pass_marks'] as num?)?.toDouble() ?? 35.0,
      subjects: json['subjects'] as Map<String, dynamic>?,
      sections: json['sections'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ExamSubjectItemToJson(_ExamSubjectItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'exam_id': instance.examId,
      'subject_id': instance.subjectId,
      'section_id': instance.sectionId,
      'exam_date': instance.examDate.toIso8601String(),
      'max_marks': instance.maxMarks,
      'pass_marks': instance.passMarks,
      'subjects': instance.subjects,
      'sections': instance.sections,
    };

_ExamMarkEntry _$ExamMarkEntryFromJson(Map<String, dynamic> json) =>
    _ExamMarkEntry(
      studentId: json['studentId'] as String,
      pinNumber: json['pinNumber'] as String,
      fullName: json['fullName'] as String,
      marksObtained: (json['marksObtained'] as num?)?.toDouble(),
      isAbsent: json['isAbsent'] as bool? ?? false,
      grade: json['grade'] as String?,
      remarks: json['remarks'] as String?,
    );

Map<String, dynamic> _$ExamMarkEntryToJson(_ExamMarkEntry instance) =>
    <String, dynamic>{
      'studentId': instance.studentId,
      'pinNumber': instance.pinNumber,
      'fullName': instance.fullName,
      'marksObtained': instance.marksObtained,
      'isAbsent': instance.isAbsent,
      'grade': instance.grade,
      'remarks': instance.remarks,
    };

_AiStudySession _$AiStudySessionFromJson(Map<String, dynamic> json) =>
    _AiStudySession(
      id: json['id'] as String,
      studentId: json['student_id'] as String,
      subjectId: json['subject_id'] as String,
      prompt: json['prompt'] as String,
      responseMarkdown: json['response_markdown'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$AiStudySessionToJson(_AiStudySession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'student_id': instance.studentId,
      'subject_id': instance.subjectId,
      'prompt': instance.prompt,
      'response_markdown': instance.responseMarkdown,
      'created_at': instance.createdAt.toIso8601String(),
    };
