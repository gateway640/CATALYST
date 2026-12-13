// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Catalyst';

  @override
  String get loginTitle => 'Sign in to Catalyst';

  @override
  String get staffLoginTab => 'Staff';

  @override
  String get studentLoginTab => 'Student PIN';

  @override
  String get emailLabel => 'Email address';

  @override
  String get collegeCodeLabel => 'College code';

  @override
  String get pinLabel => 'Student PIN';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInAction => 'Sign in';

  @override
  String get forgotPasswordAction => 'Forgot password';

  @override
  String get changePasswordTitle => 'Set a new password';

  @override
  String get changePasswordSubtitle =>
      'Your account requires a password update before continuing.';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get updatePasswordAction => 'Update password';

  @override
  String get maintenanceTitle => 'Scheduled maintenance';

  @override
  String get maintenanceRemainingLabel => 'Estimated completion';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredBody =>
      'A newer version of Catalyst is required to continue.';

  @override
  String get consentTitle => 'Privacy & data consent';

  @override
  String get consentAcceptAction => 'Accept and continue';

  @override
  String get dashboardNav => 'Dashboard';

  @override
  String get collegesNav => 'Colleges';

  @override
  String get maintenanceNav => 'Maintenance';

  @override
  String get auditNav => 'Audit logs';

  @override
  String get settingsNav => 'Settings';

  @override
  String get overviewNav => 'Overview';

  @override
  String get academicsNav => 'Academics';

  @override
  String get todayNav => 'Today';

  @override
  String get attendanceNav => 'Attendance';

  @override
  String get examsNav => 'Exams';

  @override
  String get homeNav => 'Home';

  @override
  String get aiPrepNav => 'AI Prep';

  @override
  String get signOutAction => 'Sign out';

  @override
  String get retryAction => 'Retry';

  @override
  String get offlineBannerText =>
      'You are offline. Changes will sync when reconnected.';
}
