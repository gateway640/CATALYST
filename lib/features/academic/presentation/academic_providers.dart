import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/academic_repository.dart';
import '../domain/academic_models.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../super_admin/presentation/super_admin_controller.dart';

final collegeIdProvider = Provider<String?>((ref) {
  final impersonation = ref.watch(impersonationProvider);
  if (impersonation != null && impersonation.collegeId.isNotEmpty) {
    return impersonation.collegeId;
  }
  final boot = ref.watch(bootControllerProvider).value;
  return boot?.collegeId;
});

final collegeProfileProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return {};
  return ref.read(academicRepositoryProvider).fetchCollegeProfile(collegeId);
});

final academicYearsProvider = FutureProvider<List<AcademicYear>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchAcademicYears(collegeId);
});

final termsProvider = FutureProvider<List<Term>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchTerms(collegeId);
});

final departmentsProvider = FutureProvider<List<Department>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchDepartments(collegeId);
});

final programsProvider = FutureProvider<List<Program>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchPrograms(collegeId);
});

final classesProvider = FutureProvider<List<AcademicClass>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchClasses(collegeId);
});

final sectionsProvider = FutureProvider<List<Section>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchSections(collegeId);
});

final roomsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchRooms(collegeId);
});

final subjectsProvider = FutureProvider<List<Subject>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchSubjects(collegeId);
});

final teachingAssignmentsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchTeachingAssignments(collegeId);
});

final facultyListProvider = FutureProvider<List<FacultyMember>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchFaculty(collegeId);
});

final studentsListProvider = FutureProvider<List<StudentRecord>>((ref) async {
  final collegeId = ref.watch(collegeIdProvider);
  if (collegeId == null) return [];
  return ref.read(academicRepositoryProvider).fetchStudents(collegeId);
});
