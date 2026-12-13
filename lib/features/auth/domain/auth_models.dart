import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_models.freezed.dart';
part 'auth_models.g.dart';

enum UserRole {
  superAdmin,
  collegeAdmin,
  faculty,
  student;

  static UserRole? fromDb(String? value) {
    return switch (value) {
      'super_admin' => UserRole.superAdmin,
      'college_admin' => UserRole.collegeAdmin,
      'faculty' => UserRole.faculty,
      'student' => UserRole.student,
      _ => null,
    };
  }

  String get dbValue => switch (this) {
        UserRole.superAdmin => 'super_admin',
        UserRole.collegeAdmin => 'college_admin',
        UserRole.faculty => 'faculty',
        UserRole.student => 'student',
      };

  String get displayLabel => switch (this) {
        UserRole.superAdmin => 'Super Admin',
        UserRole.collegeAdmin => 'College Admin',
        UserRole.faculty => 'Faculty',
        UserRole.student => 'Student',
      };
}

@freezed
abstract class BootStatus with _$BootStatus {
  const BootStatus._();

  const factory BootStatus({
    @Default(false) bool authenticated,
    @JsonKey(name: 'user_id') String? userId,
    String? role,
    @JsonKey(name: 'college_id') String? collegeId,
    @JsonKey(name: 'full_name') String? fullName,
    @JsonKey(name: 'profile_status') String? profileStatus,
    @JsonKey(name: 'is_deleted') @Default(false) bool isDeleted,
    @JsonKey(name: 'must_change_password') @Default(false) bool mustChangePassword,
    @JsonKey(name: 'consent_accepted') @Default(false) bool consentAccepted,
    @JsonKey(name: 'global_maintenance') @Default(false) bool globalMaintenance,
    @JsonKey(name: 'global_message') String? globalMessage,
    @JsonKey(name: 'global_ends_at') DateTime? globalEndsAt,
    @JsonKey(name: 'college_maintenance') @Default(false) bool collegeMaintenance,
    @JsonKey(name: 'college_message') String? collegeMessage,
    @JsonKey(name: 'college_ends_at') DateTime? collegeEndsAt,
    @JsonKey(name: 'college_status') String? collegeStatus,
    @JsonKey(name: 'college_flags') Map<String, dynamic>? collegeFlags,
    @JsonKey(name: 'min_app_version') @Default('1.0.0') String minAppVersion,
    @JsonKey(name: 'platform_announcement') String? platformAnnouncement,
  }) = _BootStatus;

  factory BootStatus.fromJson(Map<String, dynamic> json) =>
      _$BootStatusFromJson(json);

  bool get omrEnabled => collegeFlags?['omr_enabled'] != false;
  bool get aiEnabled => collegeFlags?['ai_enabled'] != false;
  bool get quizzesEnabled => collegeFlags?['quizzes_enabled'] != false;
  bool get feesEnabled => collegeFlags?['fees_enabled'] != false;
  bool get certificatesEnabled => collegeFlags?['certificates_enabled'] != false;
  bool get admissionsEnabled => collegeFlags?['admissions_enabled'] != false;
  bool get hostelEnabled => collegeFlags?['hostel_enabled'] != false;
  bool get transportEnabled => collegeFlags?['transport_enabled'] != false;
  bool get libraryEnabled => collegeFlags?['library_enabled'] != false;
  bool get placementsEnabled => collegeFlags?['placements_enabled'] != false;

  UserRole? get parsedRole => UserRole.fromDb(role);

  bool get isSuperAdmin => parsedRole == UserRole.superAdmin;

  bool get isAccountBlocked =>
      authenticated &&
      (isDeleted || profileStatus == 'suspended' || parsedRole == null);

  bool get isBlockedByMaintenance {
    if (isSuperAdmin) return false;
    if (globalMaintenance) return true;
    if (!authenticated) return false;
    return collegeMaintenance ||
        collegeStatus == 'suspended' ||
        collegeStatus == 'expired';
  }

  String get activeMaintenanceMessage {
    if (globalMaintenance) {
      return globalMessage ??
          'Catalyst is undergoing scheduled maintenance. Please check back shortly.';
    }
    if (collegeStatus == 'suspended') {
      return 'Your institution account is currently suspended. Contact your administrator.';
    }
    if (collegeStatus == 'expired') {
      return 'Your institution subscription has expired. Contact your administrator.';
    }
    return collegeMessage ??
        'Your institution portal is currently undergoing maintenance.';
  }

  DateTime? get activeMaintenanceEndsAt =>
      globalMaintenance ? globalEndsAt : collegeEndsAt;
}

/// Compares semantic versions `major.minor.patch`. Returns true if [current] < [minimum].
bool isVersionLowerThan(String current, String minimum) {
  List<int> parse(String v) {
    final clean = v.split('+').first.split('-').first.trim();
    final parts = clean.split('.');
    return List<int>.generate(
      3,
      (i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0,
    );
  }

  final c = parse(current);
  final m = parse(minimum);
  for (var i = 0; i < 3; i++) {
    if (c[i] < m[i]) return true;
    if (c[i] > m[i]) return false;
  }
  return false;
}
