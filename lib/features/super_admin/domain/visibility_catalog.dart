import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../auth/domain/auth_models.dart';

class VisibilityModuleDef {
  const VisibilityModuleDef({
    required this.key,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    this.schoolColumnKey,
    this.rolesAffected = const ['school_admin', 'faculty', 'student'],
  });

  final String key;
  final String title;
  final String description;
  final String category;
  final IconData icon;
  final String? schoolColumnKey;
  final List<String> rolesAffected;
}

class VisibilityFeatureSwitchDef {
  const VisibilityFeatureSwitchDef({
    required this.key,
    required this.title,
    required this.description,
    required this.roleScope,
    this.defaultValue = true,
  });

  final String key;
  final String title;
  final String description;
  final String roleScope;
  final bool defaultValue;
}

const catalystVisibilityModules = <VisibilityModuleDef>[
  VisibilityModuleDef(
    key: 'academics',
    title: 'Academic Structure & Timetable',
    description: 'Years, departments, curriculum, teaching assignments & class timetable.',
    category: 'Core Academics',
    icon: LucideIcons.calendarRange,
  ),
  VisibilityModuleDef(
    key: 'attendance',
    title: 'Attendance & Leaves',
    description: 'Daily period attendance, shortages, corrections and leave requests.',
    category: 'Core Academics',
    icon: LucideIcons.checkSquare,
  ),
  VisibilityModuleDef(
    key: 'exams',
    title: 'Exams, Marks & Results',
    description: 'Exam schedules, marks entry, hall tickets, SGPA/CGPA report cards & backlogs.',
    category: 'Assessments',
    icon: LucideIcons.fileCheck2,
  ),
  VisibilityModuleDef(
    key: 'omr',
    title: 'OMR Scanner & Instant Result',
    description: 'Canonical OMR bubble sheets, answer keys and instant mobile/web evaluation.',
    category: 'Assessments',
    icon: LucideIcons.scanBarcode,
    schoolColumnKey: 'omr_enabled',
    rolesAffected: ['school_admin', 'faculty'],
  ),
  VisibilityModuleDef(
    key: 'quizzes',
    title: 'Online Quizzes & Question Bank',
    description: 'Timed quizzes, question banks, question papers and model papers.',
    category: 'Assessments',
    icon: LucideIcons.zap,
    schoolColumnKey: 'quizzes_enabled',
  ),
  VisibilityModuleDef(
    key: 'assignments',
    title: 'LMS Assignments & Syllabus',
    description: 'Assignments, study materials, syllabus progress, course registration & mentoring.',
    category: 'Learning (LMS)',
    icon: LucideIcons.clipboardList,
  ),
  VisibilityModuleDef(
    key: 'ai_prep',
    title: 'AI Exam Preparation',
    description: 'Syllabus-grounded AI tutor, mock tests and weak-topic plans for students.',
    category: 'Learning (LMS)',
    icon: LucideIcons.bot,
    schoolColumnKey: 'ai_enabled',
    rolesAffected: ['student'],
  ),
  VisibilityModuleDef(
    key: 'fees',
    title: 'Fees & Receipts',
    description: 'Fee structures, dues, challans, payments and downloadable receipts.',
    category: 'Operations',
    icon: LucideIcons.receipt,
    schoolColumnKey: 'fees_enabled',
    rolesAffected: ['school_admin', 'student'],
  ),
  VisibilityModuleDef(
    key: 'certificates',
    title: 'Certificates & QR Verify',
    description: 'Bonafide, transfer and merit certificates with public QR verification.',
    category: 'Operations',
    icon: LucideIcons.badgeCheck,
    schoolColumnKey: 'certificates_enabled',
    rolesAffected: ['school_admin', 'student'],
  ),
  VisibilityModuleDef(
    key: 'admissions',
    title: 'Online Admissions',
    description: 'Prospective applicant pipeline, review workflow and seat enrollment.',
    category: 'Operations',
    icon: LucideIcons.userPlus,
    schoolColumnKey: 'admissions_enabled',
    rolesAffected: ['school_admin'],
  ),
  VisibilityModuleDef(
    key: 'hostel',
    title: 'Hostel, Mess & Gate Pass',
    description: 'Hostel rooms, daily mess menu, QR gate passes and mess feedback.',
    category: 'Campus Life',
    icon: LucideIcons.bedDouble,
    schoolColumnKey: 'hostel_enabled',
  ),
  VisibilityModuleDef(
    key: 'transport',
    title: 'Bus & Fleet Tracking',
    description: 'College bus routes, pickup stops, vehicle telemetry and route passes.',
    category: 'Campus Life',
    icon: LucideIcons.busFront,
    schoolColumnKey: 'transport_enabled',
  ),
  VisibilityModuleDef(
    key: 'library',
    title: 'Library & Book Issues',
    description: 'Library catalog search, book issue/return records and overdue tracking.',
    category: 'Campus Life',
    icon: LucideIcons.bookCopy,
    schoolColumnKey: 'library_enabled',
  ),
  VisibilityModuleDef(
    key: 'placements',
    title: 'Placement Cell & Scholarships',
    description: 'Campus placement drives, eligibility, applications and scholarships.',
    category: 'Campus Life',
    icon: LucideIcons.briefcase,
    schoolColumnKey: 'placements_enabled',
    rolesAffected: ['school_admin', 'student'],
  ),
  VisibilityModuleDef(
    key: 'clubs_events',
    title: 'Clubs & Campus Events',
    description: 'Student clubs, hackathons, seminars and event RSVPs.',
    category: 'Campus Life',
    icon: LucideIcons.sparkles,
  ),
  VisibilityModuleDef(
    key: 'campus_services',
    title: 'Helpdesk, Surveys & Docs',
    description: 'Document requests, feedback surveys and grievance helpdesk tickets.',
    category: 'Services',
    icon: LucideIcons.lifeBuoy,
  ),
  VisibilityModuleDef(
    key: 'notices',
    title: 'Announcements & Notices',
    description: 'College-wide, school-wide and class announcements.',
    category: 'Services',
    icon: LucideIcons.megaphone,
  ),
];

const catalystFeatureSwitches = <VisibilityFeatureSwitchDef>[
  VisibilityFeatureSwitchDef(
    key: 'allow_student_leave_apply',
    title: 'Student Leave Applications',
    description: 'Allow students to submit medical/duty leave requests online.',
    roleScope: 'Student',
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_student_ai_chat',
    title: 'Student AI Assistant Prompts',
    description: 'Allow students to chat with Catalyst AI Exam Prep.',
    roleScope: 'Student',
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_student_self_registration',
    title: 'Self-Service Course Registration',
    description: 'Allow students to enroll in electives during registration windows.',
    roleScope: 'Student',
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_student_revaluation',
    title: 'Exam Revaluation Requests',
    description: 'Allow students to file post-result re-evaluation requests.',
    roleScope: 'Student',
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_student_document_requests',
    title: 'Online Document Requests',
    description: 'Allow students to request bonafide, TC, or study certificates.',
    roleScope: 'Student',
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_student_hostel_gatepass',
    title: 'Hostel Gate Pass Requests',
    description: 'Allow hostellers to request outing/home gate passes.',
    roleScope: 'Student',
  ),
  VisibilityFeatureSwitchDef(
    key: 'show_fee_dues_banner',
    title: 'Show Fee Dues Alert Banner',
    description: 'Display overdue fee reminder banner on student home dashboard.',
    roleScope: 'Student',
  ),
  VisibilityFeatureSwitchDef(
    key: 'show_attendance_shortage_alerts',
    title: 'Show Attendance Shortage Warnings',
    description: 'Highlight below-threshold subjects in red on student dashboards.',
    roleScope: 'Student',
  ),
  VisibilityFeatureSwitchDef(
    key: 'show_leaderboard_to_students',
    title: 'Show Class Rank / Leaderboard',
    description: 'Expose relative rank comparisons to students on results screens.',
    roleScope: 'Student',
    defaultValue: false,
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_faculty_omr_scan',
    title: 'Faculty OMR Sheet Scanning',
    description: 'Permit faculty to launch camera/web OMR scans and batch scoring.',
    roleScope: 'Faculty',
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_faculty_quiz_publish',
    title: 'Faculty Quiz Publishing',
    description: 'Permit faculty to publish timed online quizzes directly to classes.',
    roleScope: 'Faculty',
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_faculty_assignments',
    title: 'Faculty Assignment Creation',
    description: 'Permit faculty to post and grade LMS assignments.',
    roleScope: 'Faculty',
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_faculty_notice_post',
    title: 'Faculty Class Notices',
    description: 'Permit faculty to broadcast announcements to assigned sections.',
    roleScope: 'Faculty',
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_school_admin_admissions',
    title: 'School-Level Admission Decisions',
    description: 'Allow School Admins to approve/admit new applicants.',
    roleScope: 'School Admin',
  ),
  VisibilityFeatureSwitchDef(
    key: 'allow_school_admin_fee_edits',
    title: 'School-Level Fee Waiver / Adjustments',
    description: 'Allow School Admins to record discounts and fee adjustments.',
    roleScope: 'School Admin',
  ),
];

Map<String, dynamic> buildDefaultVisibilityControls() {
  return {
    'modules': {for (final m in catalystVisibilityModules) m.key: true},
    'role_hidden': {
      'student': <String>[],
      'faculty': <String>[],
      'school_admin': <String>[],
    },
    'feature_switches': {
      for (final f in catalystFeatureSwitches) f.key: f.defaultValue,
    },
  };
}

String? moduleKeyForRoute(String route) {
  final p = Uri.tryParse(route)?.path ?? route;
  if (p.endsWith('/settings') ||
      p == '/school-admin' ||
      p == '/faculty' ||
      p == '/student' ||
      p == '/student/profile') {
    return null;
  }
  if (p.contains('omr')) return 'omr';
  if (p.contains('ai-prep')) return 'ai_prep';
  if (p.contains('quiz') || p.contains('question-bank') || p.contains('model-papers')) {
    return 'quizzes';
  }
  if (p.contains('exam') || p.contains('result') || p.contains('seating') || p.contains('hall-ticket')) {
    return 'exams';
  }
  if (p.contains('attendance') || p.contains('leave')) return 'attendance';
  if (p.contains('academics') ||
      p.contains('department') ||
      p.contains('classes') ||
      p.contains('subject') ||
      p.contains('curriculum') ||
      p.contains('teaching') ||
      p.contains('timetable') ||
      p.contains('period-slots') ||
      p.contains('substitution') ||
      p.contains('calendar') ||
      p.contains('promotion')) {
    return 'academics';
  }
  if (p.contains('lms') ||
      p.contains('assignment') ||
      p.contains('material') ||
      p.contains('syllabus') ||
      p.contains('course') ||
      p.contains('mentor')) {
    return 'assignments';
  }
  if (p.contains('fee') || p.endsWith('/operations')) return 'fees';
  if (p.contains('certificate')) return 'certificates';
  if (p.contains('admission')) return 'admissions';
  if (p.contains('hostel') || p.contains('gate-pass') || p.contains('/faculty/campus')) {
    return 'hostel';
  }
  if (p.contains('transport')) return 'transport';
  if (p.contains('library')) return 'library';
  if (p.contains('placement') || p.contains('scholarship') || p.contains('/student/campus-life')) {
    return 'placements';
  }
  if (p.contains('club')) return 'clubs_events';
  if (p.contains('announcement') || p.contains('notice') || p == '/student/more') {
    return 'notices';
  }
  if (p.contains('service') ||
      p.contains('survey') ||
      p.contains('helpdesk') ||
      p.contains('documents-req')) {
    return 'campus_services';
  }
  return null;
}

bool isRouteVisibleForBoot(String route, BootStatus? boot) {
  if (boot == null) return true;
  if (boot.isSuperAdmin) return true;
  final modKey = moduleKeyForRoute(route);
  if (modKey != null && !boot.isModuleVisible(modKey)) {
    return false;
  }
  final p = Uri.tryParse(route)?.path ?? route;
  final role = boot.role;
  if (role == 'student') {
    if (p == '/student/leave' && !boot.featureSwitch('allow_student_leave_apply')) {
      return false;
    }
    if (p == '/student/ai-prep' && !boot.featureSwitch('allow_student_ai_chat')) {
      return false;
    }
    if (p == '/student/courses' &&
        !boot.featureSwitch('allow_student_self_registration')) {
      return false;
    }
    if (p == '/student/documents-req' &&
        !boot.featureSwitch('allow_student_document_requests')) {
      return false;
    }
    if (p == '/student/gate-pass' &&
        !boot.featureSwitch('allow_student_hostel_gatepass')) {
      return false;
    }
  } else if (role == 'faculty') {
    if ((p == '/faculty/omr' || p == '/faculty/omr/instant') &&
        !boot.featureSwitch('allow_faculty_omr_scan')) {
      return false;
    }
    if (p == '/faculty/assignments' &&
        !boot.featureSwitch('allow_faculty_assignments')) {
      return false;
    }
  } else if (role == 'school_admin') {
    if (p == '/school-admin/admissions' &&
        !boot.featureSwitch('allow_school_admin_admissions')) {
      return false;
    }
  }
  return true;
}

class ModuleHiddenGate extends StatelessWidget {
  const ModuleHiddenGate({
    required this.onGoHome,
    this.moduleLabel,
    super.key,
  });

  final VoidCallback onGoHome;
  final String? moduleLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: CleanCard(
            child: CatalystEmptyState(
              icon: LucideIcons.eyeOff,
              title: 'Module Hidden by Administration',
              message: moduleLabel != null
                  ? '$moduleLabel is currently turned off by the Principal / Super Admin.'
                  : 'This portal module is currently turned off by the Principal / Super Admin.',
              actionLabel: 'Back to Home',
              onAction: onGoHome,
            ),
          ),
        ),
      ),
    );
  }
}
