import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/academic_repository.dart';
import '../domain/academic_models.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../super_admin/presentation/super_admin_controller.dart';

final schoolIdProvider = Provider<String?>((ref) {
  final impersonation = ref.watch(impersonationProvider);
  if (impersonation != null && impersonation.schoolId.isNotEmpty) {
    return impersonation.schoolId;
  }
  final boot = ref.watch(bootControllerProvider).value;
  if (boot?.schoolId != null && boot!.schoolId!.isNotEmpty) {
    return boot.schoolId;
  }
  if (boot?.isSuperAdmin == true) {
    final selected = ref.watch(selectedPrincipalSchoolIdProvider);
    final schools = ref.watch(activeSchoolsProvider).value ?? const [];
    if (selected != null &&
        selected.isNotEmpty &&
        (schools.isEmpty ||
            schools.any((s) => s['id']?.toString() == selected))) {
      return selected;
    }
    if (schools.isNotEmpty) {
      return schools.first['id']?.toString();
    }
  }
  return null;
});

final schoolProfileProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return {};
  return ref.read(academicRepositoryProvider).fetchSchoolProfile(schoolId);
});

final activeSchoolsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.read(academicRepositoryProvider).fetchActiveSchools();
});

final crossSchoolRequestsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchCrossSchoolRequests(schoolId);
});

final academicYearsProvider = FutureProvider<List<AcademicYear>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchAcademicYears(schoolId);
});

final termsProvider = FutureProvider<List<Term>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchTerms(schoolId);
});

final departmentsProvider = FutureProvider<List<Department>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchDepartments(schoolId);
});

final programsProvider = FutureProvider<List<Program>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchPrograms(schoolId);
});

final classesProvider = FutureProvider<List<AcademicClass>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchClasses(schoolId);
});

final sectionsProvider = FutureProvider<List<Section>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchSections(schoolId);
});

final roomsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchRooms(schoolId);
});

final subjectsProvider = FutureProvider<List<Subject>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchSubjects(schoolId);
});

final teachingAssignmentsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchTeachingAssignments(schoolId);
});

final facultyListProvider = FutureProvider<List<FacultyMember>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchFaculty(schoolId);
});

final studentsListProvider = FutureProvider<List<StudentRecord>>((ref) async {
  final schoolId = ref.watch(schoolIdProvider);
  if (schoolId == null) return [];
  return ref.read(academicRepositoryProvider).fetchStudents(schoolId);
});
