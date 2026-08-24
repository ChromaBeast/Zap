// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'ज़ैप';

  @override
  String get homeTitle => 'ज़ैप';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get historyTitle => 'इतिहास';

  @override
  String get friendsTitle => 'मित्र';

  @override
  String get receiveTitle => 'प्राप्त करें';

  @override
  String get sendTitle => 'भेजें';

  @override
  String get themeTitle => 'थीम';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get languageEnglish => 'अंग्रेज़ी';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get onboardingSkip => 'छोड़ें';

  @override
  String get onboardingContinue => 'जारी रखें';

  @override
  String get onboardingFinish => 'शुरू करें';

  @override
  String get onboardingSetupChecklist => 'सेटअप चेकलिस्ट चलाएं';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'चरण $step / $total';
  }

  @override
  String get onboardingDiscoverTitle => 'डिवाइस खोजें';

  @override
  String get onboardingDiscoverDescription =>
      'आस-पास के डिवाइस पल भर में दिख जाते हैं। कोई पेयरिंग नहीं, कोई पासवर्ड नहीं, बस टैप करें और शुरू करें।';

  @override
  String get onboardingSelectTitle => 'फाइलें चुनें';

  @override
  String get onboardingSelectDescription =>
      'फोटो, वीडियो, दस्तावेज़। सबको एक साथ जोड़ें और पूरा सेट एक बार में भेजें।';

  @override
  String get onboardingTransferTitle => 'तुरंत ट्रांसफर';

  @override
  String get onboardingTransferDescription =>
      'फाइलों को वास्तविक समय में कमरे के आर-पार जाते देखें। कोई क्लाउड नहीं, कोई इंतज़ार नहीं।';

  @override
  String get onboardingVerifyTitle => 'हमेशा सत्यापित';

  @override
  String get onboardingVerifyDescription =>
      'हर ट्रांसफर क्रिप्टोग्राफिक रूप से सत्यापित होता है, इसलिए फाइलें ठीक वैसी ही पहुंचती हैं जैसी भेजी गई थीं।';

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
