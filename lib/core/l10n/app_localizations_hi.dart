// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Catalyst';

  @override
  String get loginTitle => 'Catalyst में साइन इन करें';

  @override
  String get staffLoginTab => 'स्टाफ';

  @override
  String get studentLoginTab => 'छात्र PIN';

  @override
  String get emailLabel => 'ईमेल पता';

  @override
  String get collegeCodeLabel => 'कॉलेज कोड';

  @override
  String get pinLabel => 'छात्र PIN';

  @override
  String get passwordLabel => 'पासवर्ड';

  @override
  String get signInAction => 'साइन इन करें';

  @override
  String get forgotPasswordAction => 'पासवर्ड भूल गए';

  @override
  String get changePasswordTitle => 'नया पासवर्ड सेट करें';

  @override
  String get changePasswordSubtitle =>
      'आगे बढ़ने के लिए आपको अपना पासवर्ड बदलना होगा।';

  @override
  String get newPasswordLabel => 'नया पासवर्ड';

  @override
  String get confirmPasswordLabel => 'पासवर्ड की पुष्टि करें';

  @override
  String get updatePasswordAction => 'पासवर्ड अपडेट करें';

  @override
  String get maintenanceTitle => 'निर्धारित रखरखाव';

  @override
  String get maintenanceRemainingLabel => 'अनुमानित पूर्णता';

  @override
  String get updateRequiredTitle => 'अपडेट आवश्यक है';

  @override
  String get updateRequiredBody =>
      'आगे बढ़ने के लिए Catalyst का नया संस्करण आवश्यक है।';

  @override
  String get consentTitle => 'गोपनीयता और डेटा सहमति';

  @override
  String get consentAcceptAction => 'स्वीकार करें और आगे बढ़ें';

  @override
  String get dashboardNav => 'डैशबोर्ड';

  @override
  String get collegesNav => 'कॉलेज';

  @override
  String get maintenanceNav => 'रखरखाव';

  @override
  String get auditNav => 'ऑडिट लॉग';

  @override
  String get settingsNav => 'सेटिंग्स';

  @override
  String get overviewNav => 'सारांश';

  @override
  String get academicsNav => 'शैक्षणिक';

  @override
  String get todayNav => 'आज';

  @override
  String get attendanceNav => 'उपस्थिति';

  @override
  String get examsNav => 'परीक्षाएं';

  @override
  String get homeNav => 'होम';

  @override
  String get aiPrepNav => 'AI तैयारी';

  @override
  String get signOutAction => 'साइन आउट';

  @override
  String get retryAction => 'पुनः प्रयास करें';

  @override
  String get offlineBannerText =>
      'आप ऑफ़लाइन हैं। कनेक्शन वापस आने पर बदलाव सिंक हो जाएंगे।';
}
