// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => '????';

  @override
  String get settingsLanguage => '????';

  @override
  String get languageEnglish => '?????????';

  @override
  String get languageHindi => '?????';

  @override
  String get onboardingSkip => 'छोड़ें';

  @override
  String get onboardingContinue => 'जारी रखें';

  @override
  String get onboardingFinish => 'समाप्त';

  @override
  String get onboardingSetupChecklist => 'सेटअप चेकलिस्ट चलाएं';

  @override
  String get onboardingSendTitle => 'सेकंडों में भेजें';

  @override
  String get onboardingSendDescription =>
      'फाइलें चुनें, लक्ष्य चुनें, और सार्वजनिक लिंक अपलोड किए बिना एक ही प्रवाह में भेजें।';

  @override
  String get onboardingPrivacyTitle => 'अपनी शर्तों पर खोजे जाएं';

  @override
  String get onboardingPrivacyDescription =>
      'लोग आपको केवल सटीक ईमेल से ढूंढ सकते हैं, और आप खोज छिपा सकते हैं या अविश्वसनीय लोगों को ब्लॉक कर सकते हैं।';

  @override
  String get onboardingTrackTitle => 'हर ट्रांसफर ट्रैक करें';

  @override
  String get onboardingTrackDescription =>
      'अनुमतियां सक्षम करने और ट्रांसफर प्रगति को शुरू से अंत तक देखने के लिए सेटअप जांच का उपयोग करें।';

  @override
  String get qrMyCodeTitle => 'मेरा QR कोड';

  @override
  String get qrSetupNotReadyTitle => 'QR सेटअप अभी तैयार नहीं है';

  @override
  String get qrSetupNotReadyMessage =>
      'डिवाइस रजिस्ट्रेशन पूरा होने दें, फिर यह स्क्रीन दोबारा खोलें।';

  @override
  String get qrScanToConnect => 'कनेक्ट करने के लिए स्कैन करें';

  @override
  String get qrConnectionCode => 'कनेक्शन कोड';

  @override
  String get qrCopyConnectionCode => 'कोड कॉपी करें';

  @override
  String get qrConnectionCodeCopied => 'कनेक्शन कोड कॉपी हुआ';

  @override
  String get qrShowConnectionDetails => 'कनेक्शन विवरण दिखाएं';

  @override
  String get qrHideConnectionDetails => 'कनेक्शन विवरण छिपाएं';

  @override
  String get qrConnectionDetailsWarning =>
      'यह कोड केवल उसी व्यक्ति से साझा करें जिससे आप कनेक्ट करना चाहते हैं।';
}
