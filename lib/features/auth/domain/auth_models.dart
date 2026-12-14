import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_models.freezed.dart';
part 'auth_models.g.dart';

enum UserRole {
  superAdmin,
  schoolAdmin,
  faculty,
  student;

  static UserRole? fromDb(String? value) {
    return switch (value) {
      'super_admin' => UserRole.superAdmin,
      'school_admin' => UserRole.schoolAdmin,
      'faculty' => UserRole.faculty,
      'student' => UserRole.student,
      _ => null,
    };
  }

  String get dbValue => switch (this) {
        UserRole.superAdmin => 'super_admin',
        UserRole.schoolAdmin => 'school_admin',
        UserRole.faculty => 'faculty',
        UserRole.student => 'student',
      };

  String get displayLabel => switch (this) {
        UserRole.superAdmin => 'Super Admin',
        UserRole.schoolAdmin => 'School Admin',
        UserRole.faculty => 'Faculty',
        UserRole.student => 'Student',
      };
}

@freezed
abstract class BootStatus with _$BootStatus {
  const BootStatus._();

  const factory BootStatus({
    @Default(true) bool bootstrapped,
    @Default(false) bool authenticated,
    @JsonKey(name: 'user_id') String? userId,
    String? role,
    @JsonKey(name: 'school_id') String? schoolId,
    @JsonKey(name: 'full_name') String? fullName,
    @JsonKey(name: 'profile_status') String? profileStatus,
    @JsonKey(name: 'is_deleted') @Default(false) bool isDeleted,
    @JsonKey(name: 'must_change_password') @Default(false) bool mustChangePassword,
    @JsonKey(name: 'consent_accepted') @Default(false) bool consentAccepted,
    @JsonKey(name: 'institution_name') @Default('Catalyst University') String institutionName,
    @JsonKey(name: 'institution_short_code') @Default('CAT') String institutionShortCode,
    @JsonKey(name: 'institution_logo_path') String? institutionLogoPath,
    @JsonKey(name: 'pin_length') @Default(10) int pinLength,
    @JsonKey(name: 'global_maintenance') @Default(false) bool globalMaintenance,
    @JsonKey(name: 'global_message') String? globalMessage,
    @JsonKey(name: 'global_ends_at') DateTime? globalEndsAt,
    @JsonKey(name: 'school_maintenance') @Default(false) bool schoolMaintenance,
    @JsonKey(name: 'school_message') String? schoolMessage,
    @JsonKey(name: 'school_ends_at') DateTime? schoolEndsAt,
    @JsonKey(name: 'school_status') String? schoolStatus,
    @JsonKey(name: 'school_name') String? schoolName,
    @JsonKey(name: 'school_code') String? schoolCode,
    @JsonKey(name: 'school_flags') Map<String, dynamic>? schoolFlags,
    @JsonKey(name: 'min_app_version') @Default('1.0.0') String minAppVersion,
    @JsonKey(name: 'platform_announcement') String? platformAnnouncement,
    @JsonKey(name: 'allow_school_policy_overrides') @Default(false) bool allowSchoolPolicyOverrides,
    @JsonKey(name: 'require_super_admin_result_approval') @Default(false) bool requireSuperAdminResultApproval,
    @JsonKey(name: 'cross_school_approval_mode') @Default('either_or_super') String crossSchoolApprovalMode,
    @JsonKey(name: 'visibility_controls') Map<String, dynamic>? visibilityControls,
  }) = _BootStatus;

  factory BootStatus.fromJson(Map<String, dynamic> json) =>
      _$BootStatusFromJson(json);

  /// Parses the structured payload returned by the `boot-status` Edge Function.
  factory BootStatus.fromServerPayload(Map<String, dynamic> raw) {
    final inst = raw['institution'] is Map
        ? Map<String, dynamic>.from(raw['institution'] as Map)
        : const <String, dynamic>{};
    final instSettings = raw['institution_settings'] is Map
        ? Map<String, dynamic>.from(raw['institution_settings'] as Map)
        : const <String, dynamic>{};
    final prof = raw['caller_profile'] is Map
        ? Map<String, dynamic>.from(raw['caller_profile'] as Map)
        : null;
    final sch = raw['caller_school'] is Map
        ? Map<String, dynamic>.from(raw['caller_school'] as Map)
        : null;

    DateTime? parseDt(dynamic v) =>
        v is String && v.isNotEmpty ? DateTime.tryParse(v) : null;

    return BootStatus(
      bootstrapped: raw['bootstrapped'] != false,
      authenticated: prof != null,
      userId: prof?['id']?.toString(),
      role: prof?['role']?.toString(),
      schoolId: prof?['school_id']?.toString(),
      fullName: prof?['full_name']?.toString(),
      profileStatus: prof?['status']?.toString(),
      isDeleted: prof?['deleted_at'] != null,
      mustChangePassword: prof?['must_change_password'] == true,
      consentAccepted: prof?['consent_accepted_at'] != null,
      institutionName:
          inst['name']?.toString().trim().isNotEmpty == true
              ? inst['name'].toString().trim()
              : 'Catalyst University',
      institutionShortCode:
          inst['short_code']?.toString().trim().isNotEmpty == true
              ? inst['short_code'].toString().trim().toUpperCase()
              : 'CAT',
      institutionLogoPath: inst['logo_path']?.toString(),
      pinLength: (inst['pin_length'] as num?)?.toInt() ?? 10,
      globalMaintenance: instSettings['maintenance_enabled'] == true,
      globalMessage: instSettings['maintenance_message']?.toString(),
      globalEndsAt: parseDt(instSettings['maintenance_ends_at']),
      schoolMaintenance: sch?['maintenance_enabled'] == true,
      schoolMessage: sch?['maintenance_message']?.toString(),
      schoolEndsAt: parseDt(sch?['maintenance_ends_at']),
      schoolStatus: sch?['status']?.toString(),
      schoolName: sch?['name']?.toString(),
      schoolCode: sch?['code']?.toString(),
      schoolFlags: sch,
      minAppVersion:
          instSettings['min_app_version']?.toString() ?? '1.0.0',
      platformAnnouncement:
          instSettings['platform_announcement']?.toString(),
      allowSchoolPolicyOverrides:
          instSettings['allow_school_policy_overrides'] == true,
      requireSuperAdminResultApproval:
          instSettings['require_super_admin_result_approval'] == true,
      crossSchoolApprovalMode:
          instSettings['cross_school_approval_mode']?.toString() ??
              'either_or_super',
      visibilityControls: instSettings['visibility_controls_json'] is Map
          ? Map<String, dynamic>.from(
              instSettings['visibility_controls_json'] as Map,
            )
          : null,
    );
  }

  Map<String, dynamic>? get _schoolVisibilityOverrides {
    final raw = schoolFlags?['visibility_controls_json'];
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return null;
  }

  bool isModuleVisible(String moduleKey, {String? forRole}) {
    final effectiveRole = forRole ?? role;
    if (effectiveRole == 'super_admin') return true;

    // 1. Honor legacy school-level boolean columns first
    final schoolColEnabled = switch (moduleKey) {
      'omr' => omrEnabled,
      'ai_prep' => aiEnabled,
      'quizzes' => quizzesEnabled,
      'fees' => feesEnabled,
      'certificates' => certificatesEnabled,
      'admissions' => admissionsEnabled,
      'hostel' => hostelEnabled,
      'transport' => transportEnabled,
      'library' => libraryEnabled,
      'placements' => placementsEnabled,
      _ => true,
    };
    if (!schoolColEnabled) return false;

    // 2. Check global module switch in institution_settings.visibility_controls_json
    final globalModules = visibilityControls?['modules'];
    if (globalModules is Map && globalModules[moduleKey] == false) {
      return false;
    }

    // 3. Check per-school module visibility override (can hide even if global is on)
    final schoolModules = _schoolVisibilityOverrides?['modules'];
    if (schoolModules is Map && schoolModules[moduleKey] == false) {
      return false;
    }

    // 4. Check per-role hidden lists (global & per-school)
    if (effectiveRole != null && effectiveRole.isNotEmpty) {
      final globalRoleHidden = visibilityControls?['role_hidden'];
      if (globalRoleHidden is Map) {
        final hiddenList = globalRoleHidden[effectiveRole];
        if (hiddenList is List &&
            hiddenList.any((e) => e?.toString() == moduleKey)) {
          return false;
        }
      }
      final schoolRoleHidden = _schoolVisibilityOverrides?['role_hidden'];
      if (schoolRoleHidden is Map) {
        final hiddenList = schoolRoleHidden[effectiveRole];
        if (hiddenList is List &&
            hiddenList.any((e) => e?.toString() == moduleKey)) {
          return false;
        }
      }
    }

    return true;
  }

  bool featureSwitch(String switchKey, {bool defaultValue = true}) {
    final schoolSwitches = _schoolVisibilityOverrides?['feature_switches'];
    if (schoolSwitches is Map && schoolSwitches[switchKey] is bool) {
      return schoolSwitches[switchKey] as bool;
    }
    final globalSwitches = visibilityControls?['feature_switches'];
    if (globalSwitches is Map && globalSwitches[switchKey] is bool) {
      return globalSwitches[switchKey] as bool;
    }
    return defaultValue;
  }

  bool get omrEnabled => schoolFlags?['omr_enabled'] != false;
  bool get aiEnabled => schoolFlags?['ai_enabled'] != false;
  bool get quizzesEnabled => schoolFlags?['quizzes_enabled'] != false;
  bool get feesEnabled => schoolFlags?['fees_enabled'] != false;
  bool get certificatesEnabled => schoolFlags?['certificates_enabled'] != false;
  bool get admissionsEnabled => schoolFlags?['admissions_enabled'] != false;
  bool get hostelEnabled => schoolFlags?['hostel_enabled'] != false;
  bool get transportEnabled => schoolFlags?['transport_enabled'] != false;
  bool get libraryEnabled => schoolFlags?['library_enabled'] != false;
  bool get placementsEnabled => schoolFlags?['placements_enabled'] != false;

  UserRole? get parsedRole => UserRole.fromDb(role);

  bool get isSuperAdmin => parsedRole == UserRole.superAdmin;

  bool get isAccountBlocked =>
      authenticated &&
      (isDeleted || profileStatus == 'suspended' || parsedRole == null);

  bool get isBlockedByMaintenance {
    if (isSuperAdmin) return false;
    if (globalMaintenance) return true;
    if (!authenticated) return false;
    return schoolMaintenance || schoolStatus == 'suspended';
  }

  String get activeMaintenanceMessage {
    if (globalMaintenance) {
      return globalMessage ??
          'Catalyst is undergoing scheduled maintenance. Please check back shortly.';
    }
    if (schoolStatus == 'suspended') {
      return 'Your school portal is currently suspended. Contact the Chairperson / Principal office.';
    }
    return schoolMessage ??
        'Your school portal is currently undergoing maintenance.';
  }

  DateTime? get activeMaintenanceEndsAt =>
      globalMaintenance ? globalEndsAt : schoolEndsAt;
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
