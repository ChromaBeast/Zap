import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Zap'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Zap'**
  String get homeTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @friendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friendsTitle;

  /// No description provided for @receiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receiveTitle;

  /// No description provided for @sendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendTitle;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingFinish;

  /// No description provided for @onboardingSetupChecklist.
  ///
  /// In en, this message translates to:
  /// **'Run setup checklist'**
  String get onboardingSetupChecklist;

  /// No description provided for @onboardingStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingStepLabel(int step, int total);

  /// No description provided for @onboardingDiscoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover devices'**
  String get onboardingDiscoverTitle;

  /// No description provided for @onboardingDiscoverDescription.
  ///
  /// In en, this message translates to:
  /// **'Nearby devices show up in an instant. No pairing, no passwords, just tap and go.'**
  String get onboardingDiscoverDescription;

  /// No description provided for @onboardingSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick your files'**
  String get onboardingSelectTitle;

  /// No description provided for @onboardingSelectDescription.
  ///
  /// In en, this message translates to:
  /// **'Photos, videos, documents. Stack them up and send the whole set at once.'**
  String get onboardingSelectDescription;

  /// No description provided for @onboardingTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Instant transfer'**
  String get onboardingTransferTitle;

  /// No description provided for @onboardingTransferDescription.
  ///
  /// In en, this message translates to:
  /// **'Watch files move across the room in real time. No cloud, no waiting.'**
  String get onboardingTransferDescription;

  /// No description provided for @onboardingVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Always verified'**
  String get onboardingVerifyTitle;

  /// No description provided for @onboardingVerifyDescription.
  ///
  /// In en, this message translates to:
  /// **'Every transfer is cryptographically verified, so files arrive exactly as they were sent.'**
  String get onboardingVerifyDescription;

  /// No description provided for @qrMyCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'My QR code'**
  String get qrMyCodeTitle;

  /// No description provided for @qrSetupNotReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'QR setup is not ready yet'**
  String get qrSetupNotReadyTitle;

  /// No description provided for @qrSetupNotReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Please wait for device registration to finish, then open this screen again.'**
  String get qrSetupNotReadyMessage;

  /// No description provided for @qrScanToConnect.
  ///
  /// In en, this message translates to:
  /// **'Scan to connect'**
  String get qrScanToConnect;

  /// No description provided for @qrConnectionCode.
  ///
  /// In en, this message translates to:
  /// **'Connection code'**
  String get qrConnectionCode;

  /// No description provided for @qrCopyConnectionCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get qrCopyConnectionCode;

  /// No description provided for @qrConnectionCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Connection code copied'**
  String get qrConnectionCodeCopied;

  /// No description provided for @qrShowConnectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Show connection details'**
  String get qrShowConnectionDetails;

  /// No description provided for @qrHideConnectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide connection details'**
  String get qrHideConnectionDetails;

  /// No description provided for @qrConnectionDetailsWarning.
  ///
  /// In en, this message translates to:
  /// **'Only share this code with someone you want to connect with.'**
  String get qrConnectionDetailsWarning;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
