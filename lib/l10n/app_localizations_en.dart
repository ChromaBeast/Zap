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
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => 'Profile';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get historyTitle => 'History';

  @override
  String get friendsTitle => 'Friends';

  @override
  String get receiveTitle => 'Receive';

  @override
  String get sendTitle => 'Send';

  @override
  String get themeTitle => 'Theme';

  @override
  String get languageTitle => 'Language';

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
  String get onboardingFinish => 'Get started';

  @override
  String get onboardingSetupChecklist => 'Run setup checklist';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingDiscoverTitle => 'Discover devices';

  @override
  String get onboardingDiscoverDescription =>
      'Nearby devices show up in an instant. No pairing, no passwords, just tap and go.';

  @override
  String get onboardingSelectTitle => 'Pick your files';

  @override
  String get onboardingSelectDescription =>
      'Photos, videos, documents. Stack them up and send the whole set at once.';

  @override
  String get onboardingTransferTitle => 'Instant transfer';

  @override
  String get onboardingTransferDescription =>
      'Watch files move across the room in real time. No cloud, no waiting.';

  @override
  String get onboardingVerifyTitle => 'Always verified';

  @override
  String get onboardingVerifyDescription =>
      'Every transfer is cryptographically verified, so files arrive exactly as they were sent.';

  @override
  String get qrMyCodeTitle => 'My QR code';

  @override
  String get qrSetupNotReadyTitle => 'QR setup is not ready yet';

  @override
  String get qrSetupNotReadyMessage =>
      'Please wait for device registration to finish, then open this screen again.';

  @override
  String get qrScanToConnect => 'Scan to connect';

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
