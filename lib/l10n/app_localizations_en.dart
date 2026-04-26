// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingFinish => 'Finish';

  @override
  String get onboardingSetupChecklist => 'Run Setup Checklist';

  @override
  String get onboardingSendTitle => 'Send In Seconds';

  @override
  String get onboardingSendDescription =>
      'Pick files, choose a target, and send in one flow without uploading to a public link first.';

  @override
  String get onboardingPrivacyTitle => 'Stay Discoverable on Your Terms';

  @override
  String get onboardingPrivacyDescription =>
      'People can find you by exact email only, and you can hide discovery or block anyone you do not trust.';

  @override
  String get onboardingTrackTitle => 'Track Every Transfer';

  @override
  String get onboardingTrackDescription =>
      'Use setup checks to enable permissions and keep transfer progress visible from start to finish.';

  @override
  String get qrMyCodeTitle => 'My QR Code';

  @override
  String get qrSetupNotReadyTitle => 'QR setup is not ready yet';

  @override
  String get qrSetupNotReadyMessage =>
      'Please wait for device registration to finish, then open this screen again.';

  @override
  String get qrScanToConnect => 'Scan to Connect';

  @override
  String get qrConnectionCode => 'Connection code';

  @override
  String get qrCopyConnectionCode => 'Copy code';

  @override
  String get qrConnectionCodeCopied => 'Connection code copied';

  @override
  String get qrShowConnectionDetails => 'Show connection details';

  @override
  String get qrHideConnectionDetails => 'Hide connection details';

  @override
  String get qrConnectionDetailsWarning =>
      'Only share this code with someone you want to connect with.';
}
