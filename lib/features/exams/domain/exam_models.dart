import 'package:freezed_annotation/freezed_annotation.dart';

part 'exam_models.freezed.dart';
part 'exam_models.g.dart';

@freezed
abstract class ExamItem with _$ExamItem {
  const factory ExamItem({
    required String id,
    @JsonKey(name: 'school_id') required String schoolId,
    @JsonKey(name: 'academic_year_id') required String academicYearId,
    @JsonKey(name: 'term_id') required String termId,
    required String name,
    @JsonKey(name: 'exam_type') @Default('internal') String examType,
    @JsonKey(name: 'start_date') required DateTime startDate,
    @JsonKey(name: 'end_date') required DateTime endDate,
    @JsonKey(name: 'is_published') @Default(false) bool isPublished,
    @Default('scheduled') String status,
  }) = _ExamItem;

  factory ExamItem.fromJson(Map<String, dynamic> json) =>
      _$ExamItemFromJson(json);
}

@freezed
abstract class ExamSubjectItem with _$ExamSubjectItem {
  const factory ExamSubjectItem({
    required String id,
    @JsonKey(name: 'exam_id') required String examId,
    @JsonKey(name: 'subject_id') required String subjectId,
    @JsonKey(name: 'section_id') required String sectionId,
    @JsonKey(name: 'exam_date') required DateTime examDate,
    @JsonKey(name: 'max_marks') @Default(100.0) double maxMarks,
    @JsonKey(name: 'pass_marks') @Default(35.0) double passMarks,
    Map<String, dynamic>? subjects,
    Map<String, dynamic>? sections,
  }) = _ExamSubjectItem;

  factory ExamSubjectItem.fromJson(Map<String, dynamic> json) =>
      _$ExamSubjectItemFromJson(json);
}

@freezed
abstract class ExamMarkEntry with _$ExamMarkEntry {
  const factory ExamMarkEntry({
    required String studentId,
    required String pinNumber,
    required String fullName,
    double? marksObtained,
    @Default(false) bool isAbsent,
    String? grade,
    String? remarks,
  }) = _ExamMarkEntry;

  factory ExamMarkEntry.fromJson(Map<String, dynamic> json) =>
      _$ExamMarkEntryFromJson(json);
}

@freezed
abstract class AiStudySession with _$AiStudySession {
  const factory AiStudySession({
    required String id,
    @JsonKey(name: 'student_id') required String studentId,
    @JsonKey(name: 'subject_id') required String subjectId,
    required String prompt,
    @JsonKey(name: 'response_markdown') required String responseMarkdown,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _AiStudySession;

  factory AiStudySession.fromJson(Map<String, dynamic> json) =>
      _$AiStudySessionFromJson(json);
}
