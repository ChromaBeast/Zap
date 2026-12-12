// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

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
    Locale('ar'),
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('ja'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('zh')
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

  /// No description provided for @trayOpenZap.
  ///
  /// In en, this message translates to:
  /// **'Open Zap'**
  String get trayOpenZap;

  /// No description provided for @trayStatusTransferring.
  ///
  /// In en, this message translates to:
  /// **'Zap — Transferring'**
  String get trayStatusTransferring;

  /// No description provided for @trayStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Zap — Ready to receive'**
  String get trayStatusReady;

  /// No description provided for @trayCloseMessage.
  ///
  /// In en, this message translates to:
  /// **'Zap is still running in the system tray. Use the tray menu to quit.'**
  String get trayCloseMessage;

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
  /// **'Every transfer is verified end-to-end, so files arrive exactly as they were sent.'**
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

  /// No description provided for @ui4d2cf951.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get ui4d2cf951;

  /// No description provided for @ui65393754.
  ///
  /// In en, this message translates to:
  /// **'Receiving… {p0}%'**
  String ui65393754(String p0);

  /// No description provided for @ui76fc465e.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get ui76fc465e;

  /// No description provided for @uife2079dc.
  ///
  /// In en, this message translates to:
  /// **'Zap'**
  String get uife2079dc;

  /// No description provided for @ui2fce4529.
  ///
  /// In en, this message translates to:
  /// **'Signal'**
  String get ui2fce4529;

  /// No description provided for @uidb9cc3e.
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get uidb9cc3e;

  /// No description provided for @uib6e9217c.
  ///
  /// In en, this message translates to:
  /// **'Bloom'**
  String get uib6e9217c;

  /// No description provided for @ui7354314e.
  ///
  /// In en, this message translates to:
  /// **'Electric blue with warm amber transfer accents.'**
  String get ui7354314e;

  /// No description provided for @uif39caff4.
  ///
  /// In en, this message translates to:
  /// **'Purple social glow with blue connection accents.'**
  String get uif39caff4;

  /// No description provided for @ui3c45c2e2.
  ///
  /// In en, this message translates to:
  /// **'Amber movement with living green completion accents.'**
  String get ui3c45c2e2;

  /// No description provided for @ui29cc3b47.
  ///
  /// In en, this message translates to:
  /// **'Daylight'**
  String get ui29cc3b47;

  /// No description provided for @ui3f412a9e.
  ///
  /// In en, this message translates to:
  /// **'Eclipse'**
  String get ui3f412a9e;

  /// No description provided for @uifc321421.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get uifc321421;

  /// No description provided for @uic2954bc2.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get uic2954bc2;

  /// No description provided for @uicd86acc3.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get uicd86acc3;

  /// No description provided for @ui9c70263c.
  ///
  /// In en, this message translates to:
  /// **'Color swatch'**
  String get ui9c70263c;

  /// No description provided for @ui35afca3b.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get ui35afca3b;

  /// No description provided for @uif28e14cf.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get uif28e14cf;

  /// No description provided for @uiabcd3a39.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get uiabcd3a39;

  /// No description provided for @uia0fee571.
  ///
  /// In en, this message translates to:
  /// **'File type'**
  String get uia0fee571;

  /// No description provided for @ui1a36a166.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get ui1a36a166;

  /// No description provided for @ui826bac69.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get ui826bac69;

  /// No description provided for @ui5a13e946.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get ui5a13e946;

  /// No description provided for @ui500e3555.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get ui500e3555;

  /// No description provided for @uicd577cde.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get uicd577cde;

  /// No description provided for @uid36a45c0.
  ///
  /// In en, this message translates to:
  /// **'Sharing is not ready. Please try again.'**
  String get uid36a45c0;

  /// No description provided for @ui71ab25f5.
  ///
  /// In en, this message translates to:
  /// **'Some selected items could not be read.'**
  String get ui71ab25f5;

  /// No description provided for @ui521fb838.
  ///
  /// In en, this message translates to:
  /// **'Replace selected files?'**
  String get ui521fb838;

  /// No description provided for @uif18a56fc.
  ///
  /// In en, this message translates to:
  /// **'Your existing draft will be replaced with the files from Explorer.'**
  String get uif18a56fc;

  /// No description provided for @uie4d54f63.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get uie4d54f63;

  /// No description provided for @uic7d473a.
  ///
  /// In en, this message translates to:
  /// **'Quit Zap?'**
  String get uic7d473a;

  /// No description provided for @uiac87c7d.
  ///
  /// In en, this message translates to:
  /// **'Active transfers will be interrupted. You can retry them when Zap opens again.'**
  String get uiac87c7d;

  /// No description provided for @uic7b3d356.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get uic7b3d356;

  /// No description provided for @ui545ead3e.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty'**
  String get ui545ead3e;

  /// No description provided for @uicdff6b87.
  ///
  /// In en, this message translates to:
  /// **'Could not read clipboard'**
  String get uicdff6b87;

  /// No description provided for @uifbaf1b33.
  ///
  /// In en, this message translates to:
  /// **'Target sync'**
  String get uifbaf1b33;

  /// No description provided for @ui2bb86d40.
  ///
  /// In en, this message translates to:
  /// **'Loading devices and saved targets'**
  String get ui2bb86d40;

  /// No description provided for @ui4e570d50.
  ///
  /// In en, this message translates to:
  /// **'Friend sync'**
  String get ui4e570d50;

  /// No description provided for @ui327af582.
  ///
  /// In en, this message translates to:
  /// **'Loading friends and shared targets'**
  String get ui327af582;

  /// No description provided for @uiba669c74.
  ///
  /// In en, this message translates to:
  /// **'Transfer running in background'**
  String get uiba669c74;

  /// No description provided for @uic60cabbb.
  ///
  /// In en, this message translates to:
  /// **'iOS allows up to ~30 seconds — keep the app open for large files.'**
  String get uic60cabbb;

  /// No description provided for @uid3c61db7.
  ///
  /// In en, this message translates to:
  /// **'Notification center'**
  String get uid3c61db7;

  /// No description provided for @ui6d267c97.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get ui6d267c97;

  /// No description provided for @ui797a9445.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get ui797a9445;

  /// No description provided for @ui265915f3.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get ui265915f3;

  /// No description provided for @uib057c8ee.
  ///
  /// In en, this message translates to:
  /// **'Send to device'**
  String get uib057c8ee;

  /// No description provided for @ui766a583e.
  ///
  /// In en, this message translates to:
  /// **'Start transfer'**
  String get ui766a583e;

  /// No description provided for @uif629ec3e.
  ///
  /// In en, this message translates to:
  /// **'Setup checklist'**
  String get uif629ec3e;

  /// No description provided for @ui27ad7c16.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get ui27ad7c16;

  /// No description provided for @ui381d190f.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get ui381d190f;

  /// No description provided for @ui9cb97ca5.
  ///
  /// In en, this message translates to:
  /// **'Go hidden'**
  String get ui9cb97ca5;

  /// No description provided for @ui48363871.
  ///
  /// In en, this message translates to:
  /// **'Friends will see you as offline until you turn this back on. Transfers you start yourself keep working.'**
  String get ui48363871;

  /// No description provided for @ui24d8dcdf.
  ///
  /// In en, this message translates to:
  /// **'Could not update your status'**
  String get ui24d8dcdf;

  /// No description provided for @ui48ef35cc.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get ui48ef35cc;

  /// No description provided for @uie9ec213f.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get uie9ec213f;

  /// No description provided for @ui8f185e21.
  ///
  /// In en, this message translates to:
  /// **'Send text or link'**
  String get ui8f185e21;

  /// No description provided for @ui6bbd49b1.
  ///
  /// In en, this message translates to:
  /// **'Share notes and links'**
  String get ui6bbd49b1;

  /// No description provided for @ui34f48578.
  ///
  /// In en, this message translates to:
  /// **'Send files'**
  String get ui34f48578;

  /// No description provided for @uieae74749.
  ///
  /// In en, this message translates to:
  /// **'Share any file or media'**
  String get uieae74749;

  /// No description provided for @ui13badd69.
  ///
  /// In en, this message translates to:
  /// **'Receive files'**
  String get ui13badd69;

  /// No description provided for @ui94f2d1a3.
  ///
  /// In en, this message translates to:
  /// **'Show QR code to connect'**
  String get ui94f2d1a3;

  /// No description provided for @ui334aaf1b.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get ui334aaf1b;

  /// No description provided for @uiadef371b.
  ///
  /// In en, this message translates to:
  /// **'Scan a device QR code'**
  String get uiadef371b;

  /// No description provided for @ui4b058728.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get ui4b058728;

  /// No description provided for @ui4c7552b0.
  ///
  /// In en, this message translates to:
  /// **'Manage preferences'**
  String get ui4c7552b0;

  /// No description provided for @ui50e888fe.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get ui50e888fe;

  /// No description provided for @ui708cee6e.
  ///
  /// In en, this message translates to:
  /// **'No recent activity'**
  String get ui708cee6e;

  /// No description provided for @ui9e549ac6.
  ///
  /// In en, this message translates to:
  /// **'Your completed transfers will appear here.'**
  String get ui9e549ac6;

  /// No description provided for @ui5213420e.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get ui5213420e;

  /// No description provided for @ui679a51e9.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get ui679a51e9;

  /// No description provided for @uidcd01328.
  ///
  /// In en, this message translates to:
  /// **'We sent a reset link to {p0}'**
  String uidcd01328(String p0);

  /// No description provided for @ui1742ce50.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send a reset link.'**
  String get ui1742ce50;

  /// No description provided for @ui5b7ba2af.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get ui5b7ba2af;

  /// No description provided for @ui43352167.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get ui43352167;

  /// No description provided for @ui94e61966.
  ///
  /// In en, this message translates to:
  /// **'email@example.com'**
  String get ui94e61966;

  /// No description provided for @uid36dc6d0.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get uid36dc6d0;

  /// No description provided for @uib3bf70c.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get uib3bf70c;

  /// No description provided for @uie10f2988.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get uie10f2988;

  /// No description provided for @ui16437fb6.
  ///
  /// In en, this message translates to:
  /// **'Username saved'**
  String get ui16437fb6;

  /// No description provided for @uif074a3a2.
  ///
  /// In en, this message translates to:
  /// **'Username no longer available'**
  String get uif074a3a2;

  /// No description provided for @ui1086715.
  ///
  /// In en, this message translates to:
  /// **'Choose another username and try again.'**
  String get ui1086715;

  /// No description provided for @uife04fc0.
  ///
  /// In en, this message translates to:
  /// **'Could not save username'**
  String get uife04fc0;

  /// No description provided for @uiddea5a0d.
  ///
  /// In en, this message translates to:
  /// **'Choose your username'**
  String get uiddea5a0d;

  /// No description provided for @uif86cc04a.
  ///
  /// In en, this message translates to:
  /// **'A unique username lets friends find you in Zap.'**
  String get uif86cc04a;

  /// No description provided for @uiab43d664.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get uiab43d664;

  /// No description provided for @ui1ed888f4.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Sign in'**
  String get ui1ed888f4;

  /// No description provided for @ui377594b4.
  ///
  /// In en, this message translates to:
  /// **'Get started with a registered account'**
  String get ui377594b4;

  /// No description provided for @ui2cc30838.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get ui2cc30838;

  /// No description provided for @uif8b9b41.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get uif8b9b41;

  /// No description provided for @uic936ae54.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get uic936ae54;

  /// No description provided for @ui844e6efc.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get ui844e6efc;

  /// No description provided for @uie2619568.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get uie2619568;

  /// No description provided for @ui744be623.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get ui744be623;

  /// No description provided for @ui50dc6622.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get ui50dc6622;

  /// No description provided for @ui54251ef9.
  ///
  /// In en, this message translates to:
  /// **'Create an account to continue'**
  String get ui54251ef9;

  /// No description provided for @ui3ec793ba.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent.'**
  String get ui3ec793ba;

  /// No description provided for @uid92a8284.
  ///
  /// In en, this message translates to:
  /// **'Email verified. Opening Zap.'**
  String get uid92a8284;

  /// No description provided for @ui39cc21f6.
  ///
  /// In en, this message translates to:
  /// **'Still waiting for verification.'**
  String get ui39cc21f6;

  /// No description provided for @ui50ec3767.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get ui50ec3767;

  /// No description provided for @ui8904008f.
  ///
  /// In en, this message translates to:
  /// **'Open the link we sent, then return here.'**
  String get ui8904008f;

  /// No description provided for @uifdf49204.
  ///
  /// In en, this message translates to:
  /// **'Check verification status'**
  String get uifdf49204;

  /// No description provided for @ui45102e8a.
  ///
  /// In en, this message translates to:
  /// **'Resend email ({p0}s)'**
  String ui45102e8a(String p0);

  /// No description provided for @ui329d64e6.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get ui329d64e6;

  /// No description provided for @ui7f914f2a.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get ui7f914f2a;

  /// No description provided for @uif481a681.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get uif481a681;

  /// No description provided for @ui8e631098.
  ///
  /// In en, this message translates to:
  /// **'Check your email and password, then try again.'**
  String get ui8e631098;

  /// No description provided for @uid3bc332e.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get uid3bc332e;

  /// No description provided for @ui956341cc.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account. Try signing in or use a different email.'**
  String get ui956341cc;

  /// No description provided for @uic9e0e45c.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get uic9e0e45c;

  /// No description provided for @ui3d1de66e.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get ui3d1de66e;

  /// No description provided for @ui12b2ce2a.
  ///
  /// In en, this message translates to:
  /// **'Email and password sign-in is not enabled.'**
  String get ui12b2ce2a;

  /// No description provided for @uidac1b838.
  ///
  /// In en, this message translates to:
  /// **'That sign-in method is already linked to another account.'**
  String get uidac1b838;

  /// No description provided for @uia7731081.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to continue.'**
  String get uia7731081;

  /// No description provided for @ui637088ba.
  ///
  /// In en, this message translates to:
  /// **'This link has expired. Request a new one.'**
  String get ui637088ba;

  /// No description provided for @uia20799ab.
  ///
  /// In en, this message translates to:
  /// **'This link is no longer valid. Request a new one.'**
  String get uia20799ab;

  /// No description provided for @ui1553cfbc.
  ///
  /// In en, this message translates to:
  /// **'Username is already taken. Please choose another.'**
  String get ui1553cfbc;

  /// No description provided for @ui3cf999d2.
  ///
  /// In en, this message translates to:
  /// **'Username requirements not met.'**
  String get ui3cf999d2;

  /// No description provided for @uib583a9e3.
  ///
  /// In en, this message translates to:
  /// **'Username format is invalid.'**
  String get uib583a9e3;

  /// No description provided for @uib3c04cad.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get uib3c04cad;

  /// No description provided for @uiad7b0fa9.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue.'**
  String get uiad7b0fa9;

  /// No description provided for @ui452214db.
  ///
  /// In en, this message translates to:
  /// **'Service temporarily unavailable. Try again later.'**
  String get ui452214db;

  /// No description provided for @ui24546606.
  ///
  /// In en, this message translates to:
  /// **'Update installed'**
  String get ui24546606;

  /// No description provided for @ui98f5003c.
  ///
  /// In en, this message translates to:
  /// **'Patch {p0} has been downloaded. Restart Zap to finish applying the update.'**
  String ui98f5003c(String p0);

  /// No description provided for @uic309c973.
  ///
  /// In en, this message translates to:
  /// **'A new update has been downloaded. Restart Zap to finish applying it.'**
  String get uic309c973;

  /// No description provided for @ui8dfd6c42.
  ///
  /// In en, this message translates to:
  /// **'Starting Zap…'**
  String get ui8dfd6c42;

  /// No description provided for @uibbcf88.
  ///
  /// In en, this message translates to:
  /// **'Opening Zap…'**
  String get uibbcf88;

  /// No description provided for @uid36ed6cc.
  ///
  /// In en, this message translates to:
  /// **'3–20 letters, numbers, or underscores'**
  String get uid36ed6cc;

  /// No description provided for @ui1c08d4d9.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get ui1c08d4d9;

  /// No description provided for @uic6127a81.
  ///
  /// In en, this message translates to:
  /// **'your_handle'**
  String get uic6127a81;

  /// No description provided for @ui373bfc47.
  ///
  /// In en, this message translates to:
  /// **'Use 3–20 letters, numbers, or underscores'**
  String get ui373bfc47;

  /// No description provided for @uiacf22070.
  ///
  /// In en, this message translates to:
  /// **'Choose an available username'**
  String get uiacf22070;

  /// No description provided for @ui56a785a9.
  ///
  /// In en, this message translates to:
  /// **'Let people find me by username'**
  String get ui56a785a9;

  /// No description provided for @uid450faf4.
  ///
  /// In en, this message translates to:
  /// **'This setting is separate from email search and can be changed later.'**
  String get uid450faf4;

  /// No description provided for @uif88ce2e9.
  ///
  /// In en, this message translates to:
  /// **'Password strength'**
  String get uif88ce2e9;

  /// No description provided for @ui49614039.
  ///
  /// In en, this message translates to:
  /// **'I agree with the terms and conditions'**
  String get ui49614039;

  /// No description provided for @ui2e6acad.
  ///
  /// In en, this message translates to:
  /// **'Terms required'**
  String get ui2e6acad;

  /// No description provided for @ui909885ac.
  ///
  /// In en, this message translates to:
  /// **'Please accept terms & conditions.'**
  String get ui909885ac;

  /// No description provided for @uid0c9f614.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent. Check inbox.'**
  String get uid0c9f614;

  /// No description provided for @ui9010932f.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get ui9010932f;

  /// No description provided for @ui45e079f8.
  ///
  /// In en, this message translates to:
  /// **'John Doe'**
  String get ui45e079f8;

  /// No description provided for @ui55f3e10b.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get ui55f3e10b;

  /// No description provided for @ui5ad9dc20.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get ui5ad9dc20;

  /// No description provided for @uia8bf4976.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get uia8bf4976;

  /// No description provided for @ui2c681f6f.
  ///
  /// In en, this message translates to:
  /// **'Could not search right now'**
  String get ui2c681f6f;

  /// No description provided for @uifb1ac22a.
  ///
  /// In en, this message translates to:
  /// **'Accepted {p0}/{p1} requests'**
  String uifb1ac22a(String p0, String p1);

  /// No description provided for @uie843d29a.
  ///
  /// In en, this message translates to:
  /// **'Accepted {p0} requests'**
  String uie843d29a(String p0);

  /// No description provided for @ui2ae1864f.
  ///
  /// In en, this message translates to:
  /// **'Declined {p0}/{p1} requests'**
  String ui2ae1864f(String p0, String p1);

  /// No description provided for @ui1d6dd199.
  ///
  /// In en, this message translates to:
  /// **'Declined {p0} requests'**
  String ui1d6dd199(String p0);

  /// No description provided for @ui1b6055cb.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get ui1b6055cb;

  /// No description provided for @uie3423280.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove {p0}?'**
  String uie3423280(String p0);

  /// No description provided for @ui21a5901d.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get ui21a5901d;

  /// No description provided for @ui690f1139.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get ui690f1139;

  /// No description provided for @ui36189d23.
  ///
  /// In en, this message translates to:
  /// **'Block {p0}? They will not be able to find you or send new requests.'**
  String ui36189d23(String p0);

  /// No description provided for @uibd074002.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get uibd074002;

  /// No description provided for @uib0a2dbb9.
  ///
  /// In en, this message translates to:
  /// **'Could not block user'**
  String get uib0a2dbb9;

  /// No description provided for @ui1e440972.
  ///
  /// In en, this message translates to:
  /// **'Search for someone you can add first'**
  String get ui1e440972;

  /// No description provided for @ui765bc5a9.
  ///
  /// In en, this message translates to:
  /// **'Email search'**
  String get ui765bc5a9;

  /// No description provided for @ui3c2dfe59.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get ui3c2dfe59;

  /// No description provided for @ui9dada1a2.
  ///
  /// In en, this message translates to:
  /// **'People can find you using the beginning of your email address.'**
  String get ui9dada1a2;

  /// No description provided for @ui8acc49b4.
  ///
  /// In en, this message translates to:
  /// **'Your profile will not appear in Find People email search.'**
  String get ui8acc49b4;

  /// No description provided for @uif955511d.
  ///
  /// In en, this message translates to:
  /// **'Find people'**
  String get uif955511d;

  /// No description provided for @ui6e1e19e9.
  ///
  /// In en, this message translates to:
  /// **'Search by handle or email'**
  String get ui6e1e19e9;

  /// No description provided for @ui63cc7b7a.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get ui63cc7b7a;

  /// No description provided for @ui65720d51.
  ///
  /// In en, this message translates to:
  /// **'Manage your connections and requests'**
  String get ui65720d51;

  /// No description provided for @ui47a22ca6.
  ///
  /// In en, this message translates to:
  /// **'Friend request sent'**
  String get ui47a22ca6;

  /// No description provided for @ui499ffd12.
  ///
  /// In en, this message translates to:
  /// **'New friend request'**
  String get ui499ffd12;

  /// No description provided for @uie3932ed8.
  ///
  /// In en, this message translates to:
  /// **'{p0} sent you a friend request.'**
  String uie3932ed8(String p0);

  /// No description provided for @ui8e251a0d.
  ///
  /// In en, this message translates to:
  /// **'Friend removed'**
  String get ui8e251a0d;

  /// No description provided for @ui83750471.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove friend'**
  String get ui83750471;

  /// No description provided for @uia12c6979.
  ///
  /// In en, this message translates to:
  /// **'Failed to update favourite'**
  String get uia12c6979;

  /// No description provided for @uid4027991.
  ///
  /// In en, this message translates to:
  /// **'Friend request accepted'**
  String get uid4027991;

  /// No description provided for @uid349b94e.
  ///
  /// In en, this message translates to:
  /// **'Failed to accept request'**
  String get uid349b94e;

  /// No description provided for @ui3bde9a3a.
  ///
  /// In en, this message translates to:
  /// **'Friend request rejected'**
  String get ui3bde9a3a;

  /// No description provided for @ui584d551d.
  ///
  /// In en, this message translates to:
  /// **'Failed to reject request'**
  String get ui584d551d;

  /// No description provided for @ui84cf15cb.
  ///
  /// In en, this message translates to:
  /// **'Friend request cancelled'**
  String get ui84cf15cb;

  /// No description provided for @ui266258b4.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel request'**
  String get ui266258b4;

  /// No description provided for @uif4392052.
  ///
  /// In en, this message translates to:
  /// **'User blocked'**
  String get uif4392052;

  /// No description provided for @ui33be84c3.
  ///
  /// In en, this message translates to:
  /// **'User unblocked'**
  String get ui33be84c3;

  /// No description provided for @ui71322d9f.
  ///
  /// In en, this message translates to:
  /// **'Friend details'**
  String get ui71322d9f;

  /// No description provided for @ui13788018.
  ///
  /// In en, this message translates to:
  /// **'Quick share files'**
  String get ui13788018;

  /// No description provided for @ui95ed8147.
  ///
  /// In en, this message translates to:
  /// **'Remove favorite'**
  String get ui95ed8147;

  /// No description provided for @ui90dc84ec.
  ///
  /// In en, this message translates to:
  /// **'Mark favorite'**
  String get ui90dc84ec;

  /// No description provided for @ui67624834.
  ///
  /// In en, this message translates to:
  /// **'Search friends'**
  String get ui67624834;

  /// No description provided for @ui5cf817d2.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get ui5cf817d2;

  /// No description provided for @ui3171a39a.
  ///
  /// In en, this message translates to:
  /// **'Bulk actions'**
  String get ui3171a39a;

  /// No description provided for @ui74b18739.
  ///
  /// In en, this message translates to:
  /// **'Accept all requests?'**
  String get ui74b18739;

  /// No description provided for @ui4ecbf2b9.
  ///
  /// In en, this message translates to:
  /// **'This will accept {p0} incoming requests.'**
  String ui4ecbf2b9(String p0);

  /// No description provided for @ui77e04f49.
  ///
  /// In en, this message translates to:
  /// **'Decline all requests?'**
  String get ui77e04f49;

  /// No description provided for @uib763d4a9.
  ///
  /// In en, this message translates to:
  /// **'This will decline {p0} incoming requests.'**
  String uib763d4a9(String p0);

  /// No description provided for @uie28dfb9f.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get uie28dfb9f;

  /// No description provided for @uia183c9ef.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get uia183c9ef;

  /// No description provided for @ui3074e04b.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get ui3074e04b;

  /// No description provided for @uif42ffecf.
  ///
  /// In en, this message translates to:
  /// **'Offline or hidden'**
  String get uif42ffecf;

  /// No description provided for @ui50b26149.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get ui50b26149;

  /// No description provided for @ui58eaef39.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get ui58eaef39;

  /// No description provided for @uif47caeb8.
  ///
  /// In en, this message translates to:
  /// **'Find nearby devices instantly'**
  String get uif47caeb8;

  /// No description provided for @ui4b7508ea.
  ///
  /// In en, this message translates to:
  /// **'Devices on your local Wi-Fi or hotspot appear right away. No pairing codes, no friction.'**
  String get ui4b7508ea;

  /// No description provided for @uiecaa0a37.
  ///
  /// In en, this message translates to:
  /// **'No pairing needed'**
  String get uiecaa0a37;

  /// No description provided for @ui3b47703b.
  ///
  /// In en, this message translates to:
  /// **'Local Wi-Fi & Hotspot'**
  String get ui3b47703b;

  /// No description provided for @ui91174e97.
  ///
  /// In en, this message translates to:
  /// **'Android & Windows'**
  String get ui91174e97;

  /// No description provided for @ui8da5a8b1.
  ///
  /// In en, this message translates to:
  /// **'Send anything, uncompressed'**
  String get ui8da5a8b1;

  /// No description provided for @uibe5273e7.
  ///
  /// In en, this message translates to:
  /// **'Raw photos, 4K videos, full folders, and large archives. Everything arrives bit-for-bit identical.'**
  String get uibe5273e7;

  /// No description provided for @ui23b67f3b.
  ///
  /// In en, this message translates to:
  /// **'Original 4K & RAW'**
  String get ui23b67f3b;

  /// No description provided for @ui8cd313dd.
  ///
  /// In en, this message translates to:
  /// **'No size limits'**
  String get ui8cd313dd;

  /// No description provided for @ui2d382b77.
  ///
  /// In en, this message translates to:
  /// **'Full directories'**
  String get ui2d382b77;

  /// No description provided for @uic6706d3a.
  ///
  /// In en, this message translates to:
  /// **'Max speed, zero cloud detour'**
  String get uic6706d3a;

  /// No description provided for @ui8dca926a.
  ///
  /// In en, this message translates to:
  /// **'Files stream directly from device to device at full local bandwidth. Nothing touches a cloud server.'**
  String get ui8dca926a;

  /// No description provided for @uiad890318.
  ///
  /// In en, this message translates to:
  /// **'Up to 100+ MB/s'**
  String get uiad890318;

  /// No description provided for @ui9cc40c3b.
  ///
  /// In en, this message translates to:
  /// **'Zero cloud storage'**
  String get ui9cc40c3b;

  /// No description provided for @uibc3af3b2.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get uibc3af3b2;

  /// No description provided for @uidf37cdd1.
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get uidf37cdd1;

  /// No description provided for @ui4b56bf67.
  ///
  /// In en, this message translates to:
  /// **'Direct peer-to-peer connection with cryptographic verification. Your transfers never leave your room.'**
  String get ui4b56bf67;

  /// No description provided for @uia7f835fc.
  ///
  /// In en, this message translates to:
  /// **'End-to-end verified'**
  String get uia7f835fc;

  /// No description provided for @ui15661eb9.
  ///
  /// In en, this message translates to:
  /// **'100% On-device'**
  String get ui15661eb9;

  /// No description provided for @ui4265a5f2.
  ///
  /// In en, this message translates to:
  /// **'Direct P2P link'**
  String get ui4265a5f2;

  /// No description provided for @uie83ca5ee.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get uie83ca5ee;

  /// No description provided for @ui65f50b6b.
  ///
  /// In en, this message translates to:
  /// **'Run setup checklist'**
  String get ui65f50b6b;

  /// No description provided for @ui49e4f6f5.
  ///
  /// In en, this message translates to:
  /// **'Full Quality'**
  String get ui49e4f6f5;

  /// No description provided for @ui9570ab7e.
  ///
  /// In en, this message translates to:
  /// **'Direct P2P'**
  String get ui9570ab7e;

  /// No description provided for @uid8afe88c.
  ///
  /// In en, this message translates to:
  /// **'Log sharing is not available on web'**
  String get uid8afe88c;

  /// No description provided for @ui6241dfc.
  ///
  /// In en, this message translates to:
  /// **'Log service unavailable'**
  String get ui6241dfc;

  /// No description provided for @uic595853.
  ///
  /// In en, this message translates to:
  /// **'No log file available yet'**
  String get uic595853;

  /// No description provided for @uid7ecab2a.
  ///
  /// In en, this message translates to:
  /// **'Log file is empty'**
  String get uid7ecab2a;

  /// No description provided for @ui47971dfd.
  ///
  /// In en, this message translates to:
  /// **'Log clearing is not available on web'**
  String get ui47971dfd;

  /// No description provided for @uid012157a.
  ///
  /// In en, this message translates to:
  /// **'Logs cleared'**
  String get uid012157a;

  /// No description provided for @ui5bce1716.
  ///
  /// In en, this message translates to:
  /// **'Export generated'**
  String get ui5bce1716;

  /// No description provided for @ui2ffbfcdc.
  ///
  /// In en, this message translates to:
  /// **'Could not generate export'**
  String get ui2ffbfcdc;

  /// No description provided for @ui9c9a92a1.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get ui9c9a92a1;

  /// No description provided for @ui644e46a1.
  ///
  /// In en, this message translates to:
  /// **'Could not delete account'**
  String get ui644e46a1;

  /// No description provided for @ui76a85421.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get ui76a85421;

  /// No description provided for @ui5a7b4d74.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get ui5a7b4d74;

  /// No description provided for @uicfeba444.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE'**
  String get uicfeba444;

  /// No description provided for @ui7b5830fd.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get ui7b5830fd;

  /// No description provided for @uid8100383.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get uid8100383;

  /// No description provided for @ui40192f12.
  ///
  /// In en, this message translates to:
  /// **'Account & Data'**
  String get ui40192f12;

  /// No description provided for @ui68ed19b4.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get ui68ed19b4;

  /// No description provided for @ui4cbbbdfc.
  ///
  /// In en, this message translates to:
  /// **'Request export'**
  String get ui4cbbbdfc;

  /// No description provided for @uie87485d0.
  ///
  /// In en, this message translates to:
  /// **'Export ready'**
  String get uie87485d0;

  /// No description provided for @ui6964bb19.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get ui6964bb19;

  /// No description provided for @ui37cb16ff.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get ui37cb16ff;

  /// No description provided for @ui70ad7706.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get ui70ad7706;

  /// No description provided for @uif6458364.
  ///
  /// In en, this message translates to:
  /// **'Copy email'**
  String get uif6458364;

  /// No description provided for @ui88c6d8b5.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get ui88c6d8b5;

  /// No description provided for @ui114b5092.
  ///
  /// In en, this message translates to:
  /// **'Sign out of Zap on this device?'**
  String get ui114b5092;

  /// No description provided for @uicd17328e.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get uicd17328e;

  /// No description provided for @ui81f51acc.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get ui81f51acc;

  /// No description provided for @ui58fd874f.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get ui58fd874f;

  /// No description provided for @ui9ea4ff9.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get ui9ea4ff9;

  /// No description provided for @ui31018b9f.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get ui31018b9f;

  /// No description provided for @uida76db83.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Discovery'**
  String get uida76db83;

  /// No description provided for @uifb84c56c.
  ///
  /// In en, this message translates to:
  /// **'Account & Security'**
  String get uifb84c56c;

  /// No description provided for @ui837a3d6.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get ui837a3d6;

  /// No description provided for @ui18916907.
  ///
  /// In en, this message translates to:
  /// **'Support & About'**
  String get ui18916907;

  /// No description provided for @uia0c93121.
  ///
  /// In en, this message translates to:
  /// **'Photos & Files access'**
  String get uia0c93121;

  /// No description provided for @ui6a53f14d.
  ///
  /// In en, this message translates to:
  /// **'Choose files to send and a folder for received files.'**
  String get ui6a53f14d;

  /// No description provided for @ui1684f7fd.
  ///
  /// In en, this message translates to:
  /// **'Camera QR pairing'**
  String get ui1684f7fd;

  /// No description provided for @uibb8748ee.
  ///
  /// In en, this message translates to:
  /// **'To pair devices by scanning QR codes.'**
  String get uibb8748ee;

  /// No description provided for @uied8c0511.
  ///
  /// In en, this message translates to:
  /// **'Background notifications'**
  String get uied8c0511;

  /// No description provided for @ui8693f92b.
  ///
  /// In en, this message translates to:
  /// **'To alert you when transfers finish in background.'**
  String get ui8693f92b;

  /// No description provided for @ui363398db.
  ///
  /// In en, this message translates to:
  /// **'No export generated yet'**
  String get ui363398db;

  /// No description provided for @uiff45ebb4.
  ///
  /// In en, this message translates to:
  /// **'Support email copied'**
  String get uiff45ebb4;

  /// No description provided for @uie90c6bba.
  ///
  /// In en, this message translates to:
  /// **'Send your first file'**
  String get uie90c6bba;

  /// No description provided for @ui829f4dad.
  ///
  /// In en, this message translates to:
  /// **'Add a friend'**
  String get ui829f4dad;

  /// No description provided for @ui3c004cbe.
  ///
  /// In en, this message translates to:
  /// **'Set up transfer alerts'**
  String get ui3c004cbe;

  /// No description provided for @ui9978a05f.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code'**
  String get ui9978a05f;

  /// No description provided for @ui547179c9.
  ///
  /// In en, this message translates to:
  /// **'Connect QR receiver'**
  String get ui547179c9;

  /// No description provided for @ui9eacf9c8.
  ///
  /// In en, this message translates to:
  /// **'Customize profile & avatar'**
  String get ui9eacf9c8;

  /// No description provided for @uibc3b88aa.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get uibc3b88aa;

  /// No description provided for @ui31c91431.
  ///
  /// In en, this message translates to:
  /// **'Show my QR'**
  String get ui31c91431;

  /// No description provided for @ui27acf320.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get ui27acf320;

  /// No description provided for @ui6c31e08c.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get ui6c31e08c;

  /// No description provided for @uid479447a.
  ///
  /// In en, this message translates to:
  /// **'Send a password reset link to {p0}?'**
  String uid479447a(String p0);

  /// No description provided for @ui54c6f521.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get ui54c6f521;

  /// No description provided for @ui38e640cf.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent'**
  String get ui38e640cf;

  /// No description provided for @ui336da2ba.
  ///
  /// In en, this message translates to:
  /// **'Failed to send reset email'**
  String get ui336da2ba;

  /// No description provided for @ui54d2ca80.
  ///
  /// In en, this message translates to:
  /// **'Account data & export'**
  String get ui54d2ca80;

  /// No description provided for @uia4b2c4d7.
  ///
  /// In en, this message translates to:
  /// **'Export transfer history or manage account data'**
  String get uia4b2c4d7;

  /// No description provided for @ui6d09e012.
  ///
  /// In en, this message translates to:
  /// **'Send password reset link to {p0}'**
  String ui6d09e012(String p0);

  /// No description provided for @ui8a2b0259.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get ui8a2b0259;

  /// No description provided for @uif93c7238.
  ///
  /// In en, this message translates to:
  /// **'Select theme'**
  String get uif93c7238;

  /// No description provided for @ui4eaf7c92.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get ui4eaf7c92;

  /// No description provided for @ui9a73db9b.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get ui9a73db9b;

  /// No description provided for @uid238c97c.
  ///
  /// In en, this message translates to:
  /// **'Current: {p0}'**
  String uid238c97c(String p0);

  /// No description provided for @uid1d5de63.
  ///
  /// In en, this message translates to:
  /// **'Connection routing'**
  String get uid1d5de63;

  /// No description provided for @ui70ef668d.
  ///
  /// In en, this message translates to:
  /// **'Routing settings updated'**
  String get ui70ef668d;

  /// No description provided for @uifc85b24a.
  ///
  /// In en, this message translates to:
  /// **'Automatic (Recommended)'**
  String get uifc85b24a;

  /// No description provided for @uicfe7e163.
  ///
  /// In en, this message translates to:
  /// **'Automatically picks the fastest available route.'**
  String get uicfe7e163;

  /// No description provided for @ui22fab1fb.
  ///
  /// In en, this message translates to:
  /// **'Force Local Network (LAN)'**
  String get ui22fab1fb;

  /// No description provided for @ui1569be44.
  ///
  /// In en, this message translates to:
  /// **'Direct connections only. Internet relays are disabled.'**
  String get ui1569be44;

  /// No description provided for @ui98651be4.
  ///
  /// In en, this message translates to:
  /// **'Privacy Relay (TURN Only)'**
  String get ui98651be4;

  /// No description provided for @ui71aeb879.
  ///
  /// In en, this message translates to:
  /// **'Force all traffic through relay servers. Masks your IP.'**
  String get ui71aeb879;

  /// No description provided for @uieaa9a274.
  ///
  /// In en, this message translates to:
  /// **'Custom STUN/TURN Servers'**
  String get uieaa9a274;

  /// No description provided for @ui71c0f1f0.
  ///
  /// In en, this message translates to:
  /// **'stun:my-server.com:3478\n(one per line, optional)'**
  String get ui71c0f1f0;

  /// No description provided for @ui61efb279.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get ui61efb279;

  /// No description provided for @ui7d7f936a.
  ///
  /// In en, this message translates to:
  /// **'Automatic (Best Route)'**
  String get ui7d7f936a;

  /// No description provided for @uib66ebd5a.
  ///
  /// In en, this message translates to:
  /// **'Advanced connection settings'**
  String get uib66ebd5a;

  /// No description provided for @ui2bf6e11a.
  ///
  /// In en, this message translates to:
  /// **'Could not update desktop settings. Please try again.'**
  String get ui2bf6e11a;

  /// No description provided for @uidb418603.
  ///
  /// In en, this message translates to:
  /// **'Desktop behavior'**
  String get uidb418603;

  /// No description provided for @ui3a50cdbd.
  ///
  /// In en, this message translates to:
  /// **'When closing Zap'**
  String get ui3a50cdbd;

  /// No description provided for @uibf2098b8.
  ///
  /// In en, this message translates to:
  /// **'Start with Windows'**
  String get uibf2098b8;

  /// No description provided for @uic9d7cf4d.
  ///
  /// In en, this message translates to:
  /// **'Add Zap to Explorer’s Send to menu'**
  String get uic9d7cf4d;

  /// No description provided for @uia61983c1.
  ///
  /// In en, this message translates to:
  /// **'Transfer completions'**
  String get uia61983c1;

  /// No description provided for @uie72ef35f.
  ///
  /// In en, this message translates to:
  /// **'Notify on completed files'**
  String get uie72ef35f;

  /// No description provided for @uic07e2bc4.
  ///
  /// In en, this message translates to:
  /// **'Transfer requests'**
  String get uic07e2bc4;

  /// No description provided for @ui23d195e1.
  ///
  /// In en, this message translates to:
  /// **'Alert on incoming files'**
  String get ui23d195e1;

  /// No description provided for @uid40ba662.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get uid40ba662;

  /// No description provided for @ui9398a773.
  ///
  /// In en, this message translates to:
  /// **'Play a cue when transfers finish or fail'**
  String get ui9398a773;

  /// No description provided for @uiaf2641f5.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get uiaf2641f5;

  /// No description provided for @uic21b5ad6.
  ///
  /// In en, this message translates to:
  /// **'Vibration on taps and outcomes'**
  String get uic21b5ad6;

  /// No description provided for @uiecb1db73.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours & overrides'**
  String get uiecb1db73;

  /// No description provided for @ui442ba761.
  ///
  /// In en, this message translates to:
  /// **'Schedule quiet time and configure per-friend alerts'**
  String get ui442ba761;

  /// No description provided for @uib9d1cbf9.
  ///
  /// In en, this message translates to:
  /// **'Username search, email visibility, invites & blocked users'**
  String get uib9d1cbf9;

  /// No description provided for @uia2e83a6c.
  ///
  /// In en, this message translates to:
  /// **'Configure permissions and options'**
  String get uia2e83a6c;

  /// No description provided for @uid3dc12ac.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get uid3dc12ac;

  /// No description provided for @ui541948d9.
  ///
  /// In en, this message translates to:
  /// **'Read our privacy commitments'**
  String get ui541948d9;

  /// No description provided for @ui51325705.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get ui51325705;

  /// No description provided for @uie8f636f6.
  ///
  /// In en, this message translates to:
  /// **'Send logs or feedback via email'**
  String get uie8f636f6;

  /// No description provided for @uid98ffb79.
  ///
  /// In en, this message translates to:
  /// **'About Zap'**
  String get uid98ffb79;

  /// No description provided for @uie0635379.
  ///
  /// In en, this message translates to:
  /// **'Version and legal information'**
  String get uie0635379;

  /// No description provided for @ui9ccbf986.
  ///
  /// In en, this message translates to:
  /// **'Default save location'**
  String get ui9ccbf986;

  /// No description provided for @uic4e2f181.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get uic4e2f181;

  /// No description provided for @ui254f60a5.
  ///
  /// In en, this message translates to:
  /// **'Choosing…'**
  String get ui254f60a5;

  /// No description provided for @uia1de2fdd.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get uia1de2fdd;

  /// No description provided for @uie1eb1c2f.
  ///
  /// In en, this message translates to:
  /// **'Duplicate handling'**
  String get uie1eb1c2f;

  /// No description provided for @uib10902e.
  ///
  /// In en, this message translates to:
  /// **'Action on existing files'**
  String get uib10902e;

  /// No description provided for @ui509b7286.
  ///
  /// In en, this message translates to:
  /// **'Auto-accept from Friends'**
  String get ui509b7286;

  /// No description provided for @uieeb2e737.
  ///
  /// In en, this message translates to:
  /// **'Skip dialog for trusted friends'**
  String get uieeb2e737;

  /// No description provided for @ui87c520ea.
  ///
  /// In en, this message translates to:
  /// **'Data & Storage'**
  String get ui87c520ea;

  /// No description provided for @ui2f9e56fd.
  ///
  /// In en, this message translates to:
  /// **'Total transfers'**
  String get ui2f9e56fd;

  /// No description provided for @ui8ff341c9.
  ///
  /// In en, this message translates to:
  /// **'Data sent'**
  String get ui8ff341c9;

  /// No description provided for @ui1ebf690.
  ///
  /// In en, this message translates to:
  /// **'Data received'**
  String get ui1ebf690;

  /// No description provided for @uife7aeb98.
  ///
  /// In en, this message translates to:
  /// **'Total data moved'**
  String get uife7aeb98;

  /// No description provided for @uie54b24e9.
  ///
  /// In en, this message translates to:
  /// **'Clear transfer history'**
  String get uie54b24e9;

  /// No description provided for @ui10a76e23.
  ///
  /// In en, this message translates to:
  /// **'Clear History?'**
  String get ui10a76e23;

  /// No description provided for @ui6cd71667.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all transfer history records.'**
  String get ui6cd71667;

  /// No description provided for @ui4a57fc2.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get ui4a57fc2;

  /// No description provided for @uif77ba266.
  ///
  /// In en, this message translates to:
  /// **'Transfer history cleared'**
  String get uif77ba266;

  /// No description provided for @uic737aba3.
  ///
  /// In en, this message translates to:
  /// **'Name cannot be empty'**
  String get uic737aba3;

  /// No description provided for @ui2247edc5.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get ui2247edc5;

  /// No description provided for @uia2efbfb7.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile'**
  String get uia2efbfb7;

  /// No description provided for @ui4e167b8c.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get ui4e167b8c;

  /// No description provided for @uida35da87.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get uida35da87;

  /// No description provided for @ui319d40af.
  ///
  /// In en, this message translates to:
  /// **'Could not change username'**
  String get ui319d40af;

  /// No description provided for @ui7dbb062c.
  ///
  /// In en, this message translates to:
  /// **'It may have been taken. Choose another and try again.'**
  String get ui7dbb062c;

  /// No description provided for @ui9560812f.
  ///
  /// In en, this message translates to:
  /// **'Change username'**
  String get ui9560812f;

  /// No description provided for @ui4d2d5d68.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get ui4d2d5d68;

  /// No description provided for @uibe88f667.
  ///
  /// In en, this message translates to:
  /// **'System permission and in-app alert preferences'**
  String get uibe88f667;

  /// No description provided for @ui66fb0320.
  ///
  /// In en, this message translates to:
  /// **'In-app alert preferences'**
  String get ui66fb0320;

  /// No description provided for @uic663e65c.
  ///
  /// In en, this message translates to:
  /// **'These switches are saved on this device and only change what Zap shows.'**
  String get uic663e65c;

  /// No description provided for @uie1ff4a96.
  ///
  /// In en, this message translates to:
  /// **'Incoming transfer requests'**
  String get uie1ff4a96;

  /// No description provided for @ui87ace084.
  ///
  /// In en, this message translates to:
  /// **'Shows an alert when someone wants to send you a file.'**
  String get ui87ace084;

  /// No description provided for @ui84605b6d.
  ///
  /// In en, this message translates to:
  /// **'Transfer progress'**
  String get ui84605b6d;

  /// No description provided for @ui5d8a3798.
  ///
  /// In en, this message translates to:
  /// **'Shows updates while a transfer is in progress.'**
  String get ui5d8a3798;

  /// No description provided for @ui970e09a8.
  ///
  /// In en, this message translates to:
  /// **'Transfer completion'**
  String get ui970e09a8;

  /// No description provided for @uibd5cf30d.
  ///
  /// In en, this message translates to:
  /// **'Shows a final alert when the transfer finishes.'**
  String get uibd5cf30d;

  /// No description provided for @ui721abce4.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get ui721abce4;

  /// No description provided for @ui9eedccd0.
  ///
  /// In en, this message translates to:
  /// **'Suppress all notifications during this local time window.'**
  String get ui9eedccd0;

  /// No description provided for @uia5605bc0.
  ///
  /// In en, this message translates to:
  /// **'Start (HH:mm)'**
  String get uia5605bc0;

  /// No description provided for @uid596144d.
  ///
  /// In en, this message translates to:
  /// **'End (HH:mm)'**
  String get uid596144d;

  /// No description provided for @uic08934ed.
  ///
  /// In en, this message translates to:
  /// **'Clear quiet hours'**
  String get uic08934ed;

  /// No description provided for @uia61b1804.
  ///
  /// In en, this message translates to:
  /// **'Save window'**
  String get uia61b1804;

  /// No description provided for @ui79d57a06.
  ///
  /// In en, this message translates to:
  /// **'Advanced overrides'**
  String get ui79d57a06;

  /// No description provided for @uiea0dd92d.
  ///
  /// In en, this message translates to:
  /// **'Enable per-friend or per-device preference overrides.'**
  String get uiea0dd92d;

  /// No description provided for @ui2eed3132.
  ///
  /// In en, this message translates to:
  /// **'Per-friend overrides'**
  String get ui2eed3132;

  /// No description provided for @ui99605347.
  ///
  /// In en, this message translates to:
  /// **'Allow contact-level notification override rules.'**
  String get ui99605347;

  /// No description provided for @ui25d3a27d.
  ///
  /// In en, this message translates to:
  /// **'Manage friend rules'**
  String get ui25d3a27d;

  /// No description provided for @ui8d39bbdf.
  ///
  /// In en, this message translates to:
  /// **'{p0} configured'**
  String ui8d39bbdf(String p0);

  /// No description provided for @ui5c7cd9d8.
  ///
  /// In en, this message translates to:
  /// **'Per-device overrides'**
  String get ui5c7cd9d8;

  /// No description provided for @ui3e9afb6a.
  ///
  /// In en, this message translates to:
  /// **'Allow target-device specific notification rules.'**
  String get ui3e9afb6a;

  /// No description provided for @ui97aa1d3.
  ///
  /// In en, this message translates to:
  /// **'Manage device rules'**
  String get ui97aa1d3;

  /// No description provided for @ui760aaee6.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled'**
  String get ui760aaee6;

  /// No description provided for @ui43bcacf1.
  ///
  /// In en, this message translates to:
  /// **'Notifications are still off. You can enable them later in system settings.'**
  String get ui43bcacf1;

  /// No description provided for @uif66eef1d.
  ///
  /// In en, this message translates to:
  /// **'Could not save notification preferences'**
  String get uif66eef1d;

  /// No description provided for @uid5487daf.
  ///
  /// In en, this message translates to:
  /// **'Friend notification rules'**
  String get uid5487daf;

  /// No description provided for @uif998f5a9.
  ///
  /// In en, this message translates to:
  /// **'Device notification rules'**
  String get uif998f5a9;

  /// No description provided for @ui340586f3.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get ui340586f3;

  /// No description provided for @uieb58d4c7.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get uieb58d4c7;

  /// No description provided for @uifff00206.
  ///
  /// In en, this message translates to:
  /// **'Control username and email discovery, requests, and blocks'**
  String get uifff00206;

  /// No description provided for @uiedfc4af6.
  ///
  /// In en, this message translates to:
  /// **'No username set'**
  String get uiedfc4af6;

  /// No description provided for @uia9ac1cbb.
  ///
  /// In en, this message translates to:
  /// **'Find me by username'**
  String get uia9ac1cbb;

  /// No description provided for @uia70e3092.
  ///
  /// In en, this message translates to:
  /// **'People can find your account by username prefix. This does not change email search visibility.'**
  String get uia70e3092;

  /// No description provided for @ui1ac70285.
  ///
  /// In en, this message translates to:
  /// **'Accept new friend requests'**
  String get ui1ac70285;

  /// No description provided for @ui432b5f5c.
  ///
  /// In en, this message translates to:
  /// **'Turn this off to stop new Find People and QR requests.'**
  String get ui432b5f5c;

  /// No description provided for @ui21e3bb05.
  ///
  /// In en, this message translates to:
  /// **'Show my online status'**
  String get ui21e3bb05;

  /// No description provided for @ui9e3aa962.
  ///
  /// In en, this message translates to:
  /// **'Turn this off to appear offline to friends while you use Zap.'**
  String get ui9e3aa962;

  /// No description provided for @ui987c7d5f.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get ui987c7d5f;

  /// No description provided for @ui1ed50feb.
  ///
  /// In en, this message translates to:
  /// **'All files'**
  String get ui1ed50feb;

  /// No description provided for @ui277ef7e2.
  ///
  /// In en, this message translates to:
  /// **'Discard selected files?'**
  String get ui277ef7e2;

  /// No description provided for @uifbcf46f0.
  ///
  /// In en, this message translates to:
  /// **'You have a transfer batch ready. Leaving now will remove the selected files.'**
  String get uifbcf46f0;

  /// No description provided for @ui1e706c21.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get ui1e706c21;

  /// No description provided for @uid233d38c.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get uid233d38c;

  /// No description provided for @ui4dce18e.
  ///
  /// In en, this message translates to:
  /// **'Select files'**
  String get ui4dce18e;

  /// No description provided for @ui17ec53cb.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get ui17ec53cb;

  /// No description provided for @ui63609fed.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get ui63609fed;

  /// No description provided for @ui88971439.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get ui88971439;

  /// No description provided for @ui8fcacbf2.
  ///
  /// In en, this message translates to:
  /// **'Docs'**
  String get ui8fcacbf2;

  /// No description provided for @ui542fed8a.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get ui542fed8a;

  /// No description provided for @uifee74d6e.
  ///
  /// In en, this message translates to:
  /// **'Selected {p0} - total {p1}'**
  String uifee74d6e(String p0, String p1);

  /// No description provided for @uib27e438d.
  ///
  /// In en, this message translates to:
  /// **'Pick files first, then choose a target.'**
  String get uib27e438d;

  /// No description provided for @uie71d1b30.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get uie71d1b30;

  /// No description provided for @uia6478e7c.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get uia6478e7c;

  /// No description provided for @ui7914d749.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get ui7914d749;

  /// No description provided for @ui48d3f4c1.
  ///
  /// In en, this message translates to:
  /// **'Faster on the same Wi-Fi, slower over the internet.'**
  String get ui48d3f4c1;

  /// No description provided for @uif99fb30d.
  ///
  /// In en, this message translates to:
  /// **'Remove invalid files'**
  String get uif99fb30d;

  /// No description provided for @ui7c773c02.
  ///
  /// In en, this message translates to:
  /// **'No files selected'**
  String get ui7c773c02;

  /// No description provided for @uib1bca6e.
  ///
  /// In en, this message translates to:
  /// **'Add files or a folder to build a transfer batch.'**
  String get uib1bca6e;

  /// No description provided for @uife07306.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get uife07306;

  /// No description provided for @uid155d06d.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get uid155d06d;

  /// No description provided for @uieb66e456.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get uieb66e456;

  /// No description provided for @ui8dd31791.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get ui8dd31791;

  /// No description provided for @uib7b36609.
  ///
  /// In en, this message translates to:
  /// **'Choose target'**
  String get uib7b36609;

  /// No description provided for @uidd45c7bb.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get uidd45c7bb;

  /// No description provided for @uiee6f9829.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code instead'**
  String get uiee6f9829;

  /// No description provided for @uiee58d1e6.
  ///
  /// In en, this message translates to:
  /// **'Invalid file'**
  String get uiee58d1e6;

  /// No description provided for @uic554a193.
  ///
  /// In en, this message translates to:
  /// **'File size is not valid.'**
  String get uic554a193;

  /// No description provided for @uif1892a1a.
  ///
  /// In en, this message translates to:
  /// **'File too large'**
  String get uif1892a1a;

  /// No description provided for @ui3ee793bb.
  ///
  /// In en, this message translates to:
  /// **'Max size is {p0} GB.'**
  String ui3ee793bb(String p0);

  /// No description provided for @ui625e6b4b.
  ///
  /// In en, this message translates to:
  /// **'Can\'t send from this device'**
  String get ui625e6b4b;

  /// No description provided for @ui15fdc3ba.
  ///
  /// In en, this message translates to:
  /// **'This device can\'t make direct connections. Update Zap or send from another device.'**
  String get ui15fdc3ba;

  /// No description provided for @uia7785792.
  ///
  /// In en, this message translates to:
  /// **'Friend required'**
  String get uia7785792;

  /// No description provided for @uif572bb6b.
  ///
  /// In en, this message translates to:
  /// **'You can only send files to friends.'**
  String get uif572bb6b;

  /// No description provided for @ui1ad8fd82.
  ///
  /// In en, this message translates to:
  /// **'Batch too large'**
  String get ui1ad8fd82;

  /// No description provided for @uif1a39bc.
  ///
  /// In en, this message translates to:
  /// **'Total size exceeds {p0} GB.'**
  String uif1a39bc(String p0);

  /// No description provided for @uiad344b0c.
  ///
  /// In en, this message translates to:
  /// **'Friend appears offline'**
  String get uiad344b0c;

  /// No description provided for @ui6683a89c.
  ///
  /// In en, this message translates to:
  /// **'{p0} appears offline. Send the request anyway?'**
  String ui6683a89c(String p0);

  /// No description provided for @ui95b82514.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get ui95b82514;

  /// No description provided for @ui81d492e6.
  ///
  /// In en, this message translates to:
  /// **'Rate limit reached'**
  String get ui81d492e6;

  /// No description provided for @ui2bdd8816.
  ///
  /// In en, this message translates to:
  /// **'You can send up to {p0} request(s) per {p1} to the same recipient. Try again in {p2}.'**
  String ui2bdd8816(String p0, String p1, String p2);

  /// No description provided for @ui4ef954ed.
  ///
  /// In en, this message translates to:
  /// **'Queued {p0} transfer(s)'**
  String ui4ef954ed(String p0);

  /// No description provided for @ui6fb649ee.
  ///
  /// In en, this message translates to:
  /// **'Transfer could not start. Please retry.'**
  String get ui6fb649ee;

  /// No description provided for @uie3cc5c0a.
  ///
  /// In en, this message translates to:
  /// **'Removed from queue'**
  String get uie3cc5c0a;

  /// No description provided for @uifc966021.
  ///
  /// In en, this message translates to:
  /// **'Device not ready'**
  String get uifc966021;

  /// No description provided for @uiae9f3da4.
  ///
  /// In en, this message translates to:
  /// **'Please try again in a moment.'**
  String get uiae9f3da4;

  /// No description provided for @ui9021f278.
  ///
  /// In en, this message translates to:
  /// **'Waiting for sender connection…'**
  String get ui9021f278;

  /// No description provided for @ui92243173.
  ///
  /// In en, this message translates to:
  /// **'Transfer accepted'**
  String get ui92243173;

  /// No description provided for @ui6c1f346c.
  ///
  /// In en, this message translates to:
  /// **'Request already handled'**
  String get ui6c1f346c;

  /// No description provided for @ui4896335f.
  ///
  /// In en, this message translates to:
  /// **'Another device accepted or rejected it.'**
  String get ui4896335f;

  /// No description provided for @ui14d643a6.
  ///
  /// In en, this message translates to:
  /// **'Accept failed'**
  String get ui14d643a6;

  /// No description provided for @uiae4bc148.
  ///
  /// In en, this message translates to:
  /// **'Open Zap and try accepting again in a moment.'**
  String get uiae4bc148;

  /// No description provided for @ui9b539395.
  ///
  /// In en, this message translates to:
  /// **'Transfer complete.'**
  String get ui9b539395;

  /// No description provided for @ui7c1c51d0.
  ///
  /// In en, this message translates to:
  /// **'The sender stopped the transfer.'**
  String get ui7c1c51d0;

  /// No description provided for @ui878b22e0.
  ///
  /// In en, this message translates to:
  /// **'Progress updates timed out while waiting for the sender.'**
  String get ui878b22e0;

  /// No description provided for @uicdb373ba.
  ///
  /// In en, this message translates to:
  /// **'Permission denied while reading sender progress.'**
  String get uicdb373ba;

  /// No description provided for @ui7128e835.
  ///
  /// In en, this message translates to:
  /// **'Could not read sender progress.'**
  String get ui7128e835;

  /// No description provided for @ui8abd0241.
  ///
  /// In en, this message translates to:
  /// **'Receiving from {p0}'**
  String ui8abd0241(String p0);

  /// No description provided for @ui38a50b10.
  ///
  /// In en, this message translates to:
  /// **'Using your saved receive defaults.'**
  String get ui38a50b10;

  /// No description provided for @ui1aeb17a2.
  ///
  /// In en, this message translates to:
  /// **'Incoming files'**
  String get ui1aeb17a2;

  /// No description provided for @uiaf565765.
  ///
  /// In en, this message translates to:
  /// **'Incoming file'**
  String get uiaf565765;

  /// No description provided for @ui708f6d67.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage'**
  String get ui708f6d67;

  /// No description provided for @ui9a8f1dc1.
  ///
  /// In en, this message translates to:
  /// **'Choose another folder and try again.'**
  String get ui9a8f1dc1;

  /// No description provided for @ui7b9999aa.
  ///
  /// In en, this message translates to:
  /// **'Tap Retry to continue sending.'**
  String get ui7b9999aa;

  /// No description provided for @uie8a961bd.
  ///
  /// In en, this message translates to:
  /// **'The original files are no longer available.'**
  String get uie8a961bd;

  /// No description provided for @ui18c6da5f.
  ///
  /// In en, this message translates to:
  /// **'Missing files were removed from this retry.'**
  String get ui18c6da5f;

  /// No description provided for @ui8036af59.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get ui8036af59;

  /// No description provided for @ui34a5f472.
  ///
  /// In en, this message translates to:
  /// **'Waiting for acceptance…'**
  String get ui34a5f472;

  /// No description provided for @uif5910557.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get uif5910557;

  /// No description provided for @ui8d95e2ad.
  ///
  /// In en, this message translates to:
  /// **'Retry batch'**
  String get ui8d95e2ad;

  /// No description provided for @uia884d27c.
  ///
  /// In en, this message translates to:
  /// **'Transfer request failed'**
  String get uia884d27c;

  /// No description provided for @ui3688ca7f.
  ///
  /// In en, this message translates to:
  /// **'Tap Cancel to stop'**
  String get ui3688ca7f;

  /// No description provided for @ui6437cb8b.
  ///
  /// In en, this message translates to:
  /// **'Retry connection'**
  String get ui6437cb8b;

  /// No description provided for @uie182a7a6.
  ///
  /// In en, this message translates to:
  /// **'Direct connection is open.'**
  String get uie182a7a6;

  /// No description provided for @ui5bfa2ae0.
  ///
  /// In en, this message translates to:
  /// **'Recipient confirmed the file was saved.'**
  String get ui5bfa2ae0;

  /// No description provided for @ui93faae63.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by {p0}.'**
  String ui93faae63(String p0);

  /// No description provided for @ui7cbb7401.
  ///
  /// In en, this message translates to:
  /// **'Transfer cancelled.'**
  String get ui7cbb7401;

  /// No description provided for @ui9b839d1.
  ///
  /// In en, this message translates to:
  /// **'Permission denied while checking request status.'**
  String get ui9b839d1;

  /// No description provided for @ui1bae747e.
  ///
  /// In en, this message translates to:
  /// **'Transfer request is no longer available'**
  String get ui1bae747e;

  /// No description provided for @ui61753079.
  ///
  /// In en, this message translates to:
  /// **'The recipient did not accept the transfer.'**
  String get ui61753079;

  /// No description provided for @ui3434c2ff.
  ///
  /// In en, this message translates to:
  /// **'Friend did not accept the transfer.'**
  String get ui3434c2ff;

  /// No description provided for @ui3e21cc4b.
  ///
  /// In en, this message translates to:
  /// **'Friend did not accept the transfer'**
  String get ui3e21cc4b;

  /// No description provided for @uia9b0c64.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by you.'**
  String get uia9b0c64;

  /// No description provided for @uidc1b10a2.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by you'**
  String get uidc1b10a2;

  /// No description provided for @ui35eb80b5.
  ///
  /// In en, this message translates to:
  /// **'Transfer cancelled'**
  String get ui35eb80b5;

  /// No description provided for @uif93b3e8e.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Please retry.'**
  String get uif93b3e8e;

  /// No description provided for @uidf515d7.
  ///
  /// In en, this message translates to:
  /// **'Cancel transfer?'**
  String get uidf515d7;

  /// No description provided for @uib454ab75.
  ///
  /// In en, this message translates to:
  /// **'This will stop {p0} and end the current session.'**
  String uib454ab75(String p0);

  /// No description provided for @ui8228f82b.
  ///
  /// In en, this message translates to:
  /// **'Keep transfer'**
  String get ui8228f82b;

  /// No description provided for @ui5f355512.
  ///
  /// In en, this message translates to:
  /// **'Cancel transfer'**
  String get ui5f355512;

  /// No description provided for @ui6d23bbbc.
  ///
  /// In en, this message translates to:
  /// **'Stopping transfer…'**
  String get ui6d23bbbc;

  /// No description provided for @uib6e11c0e.
  ///
  /// In en, this message translates to:
  /// **'File received'**
  String get uib6e11c0e;

  /// No description provided for @ui538b10e9.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ui538b10e9;

  /// No description provided for @ui63890d31.
  ///
  /// In en, this message translates to:
  /// **'Show in folder'**
  String get ui63890d31;

  /// No description provided for @uia130993f.
  ///
  /// In en, this message translates to:
  /// **'Another transfer is in progress'**
  String get uia130993f;

  /// No description provided for @ui17da6d71.
  ///
  /// In en, this message translates to:
  /// **'Finish the current transfer, then try again.'**
  String get ui17da6d71;

  /// No description provided for @ui10380094.
  ///
  /// In en, this message translates to:
  /// **'Current session: {p0}'**
  String ui10380094(String p0);

  /// No description provided for @ui3f5decad.
  ///
  /// In en, this message translates to:
  /// **'Deleted file and history'**
  String get ui3f5decad;

  /// No description provided for @uifd4a0565.
  ///
  /// In en, this message translates to:
  /// **'Removed from history'**
  String get uifd4a0565;

  /// No description provided for @uia8594442.
  ///
  /// In en, this message translates to:
  /// **'File is no longer available'**
  String get uia8594442;

  /// No description provided for @uibd78d3a1.
  ///
  /// In en, this message translates to:
  /// **'Open is not available on this platform'**
  String get uibd78d3a1;

  /// No description provided for @ui7607c754.
  ///
  /// In en, this message translates to:
  /// **'Reveal is not available on this platform'**
  String get ui7607c754;

  /// No description provided for @uie369b5f1.
  ///
  /// In en, this message translates to:
  /// **'Device \"{p0}\" reconnected. Resuming failed transfer…'**
  String uie369b5f1(String p0);

  /// No description provided for @ui9dd9e17a.
  ///
  /// In en, this message translates to:
  /// **'Friend \"{p0}\" is online. Resuming failed transfer…'**
  String ui9dd9e17a(String p0);

  /// No description provided for @ui9ed8952.
  ///
  /// In en, this message translates to:
  /// **'Selected files are no longer available'**
  String get ui9ed8952;

  /// No description provided for @uic2540667.
  ///
  /// In en, this message translates to:
  /// **'Prepared {p0} files for resend'**
  String uic2540667(String p0);

  /// No description provided for @uifed724f6.
  ///
  /// In en, this message translates to:
  /// **'File ready. Choose a target to send.'**
  String get uifed724f6;

  /// No description provided for @uiba26331a.
  ///
  /// In en, this message translates to:
  /// **'Batch is no longer available'**
  String get uiba26331a;

  /// No description provided for @uic658d87d.
  ///
  /// In en, this message translates to:
  /// **'Files are no longer available'**
  String get uic658d87d;

  /// No description provided for @ui56056156.
  ///
  /// In en, this message translates to:
  /// **'Sending to {p0} again…'**
  String ui56056156(String p0);

  /// No description provided for @ui9a89f696.
  ///
  /// In en, this message translates to:
  /// **'{p0} files'**
  String ui9a89f696(String p0);

  /// No description provided for @uia2a24532.
  ///
  /// In en, this message translates to:
  /// **'File & Transfer Details'**
  String get uia2a24532;

  /// No description provided for @uic6ad2d39.
  ///
  /// In en, this message translates to:
  /// **'File information'**
  String get uic6ad2d39;

  /// No description provided for @ui84aecf35.
  ///
  /// In en, this message translates to:
  /// **'Status on disk'**
  String get ui84aecf35;

  /// No description provided for @ui789c166c.
  ///
  /// In en, this message translates to:
  /// **'Available locally'**
  String get ui789c166c;

  /// No description provided for @ui21b18e23.
  ///
  /// In en, this message translates to:
  /// **'Not on device'**
  String get ui21b18e23;

  /// No description provided for @uifd6a4df1.
  ///
  /// In en, this message translates to:
  /// **'Storage path'**
  String get uifd6a4df1;

  /// No description provided for @ui8f1204.
  ///
  /// In en, this message translates to:
  /// **'Transfer information'**
  String get ui8f1204;

  /// No description provided for @ui61fefc0a.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get ui61fefc0a;

  /// No description provided for @ui1e9b3a8b.
  ///
  /// In en, this message translates to:
  /// **'Sent file'**
  String get ui1e9b3a8b;

  /// No description provided for @uifb1b510.
  ///
  /// In en, this message translates to:
  /// **'Received file'**
  String get uifb1b510;

  /// No description provided for @ui3d8e8284.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get ui3d8e8284;

  /// No description provided for @ui282db3b3.
  ///
  /// In en, this message translates to:
  /// **'Completed at'**
  String get ui282db3b3;

  /// No description provided for @ui6ed44af3.
  ///
  /// In en, this message translates to:
  /// **'Transfer route'**
  String get ui6ed44af3;

  /// No description provided for @uic2fe21db.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get uic2fe21db;

  /// No description provided for @ui5a874e8.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted'**
  String get ui5a874e8;

  /// No description provided for @uic01ba290.
  ///
  /// In en, this message translates to:
  /// **'Standard connection'**
  String get uic01ba290;

  /// No description provided for @uibd385078.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get uibd385078;

  /// No description provided for @uiaf6bd13a.
  ///
  /// In en, this message translates to:
  /// **'Auto-resume on reconnect'**
  String get uiaf6bd13a;

  /// No description provided for @ui53557dd.
  ///
  /// In en, this message translates to:
  /// **'Starts transfer automatically when peer is online'**
  String get ui53557dd;

  /// No description provided for @ui210d68ec.
  ///
  /// In en, this message translates to:
  /// **'Share receipt'**
  String get ui210d68ec;

  /// No description provided for @ui2514b55c.
  ///
  /// In en, this message translates to:
  /// **'Resend file'**
  String get ui2514b55c;

  /// No description provided for @ui74b93237.
  ///
  /// In en, this message translates to:
  /// **'Receipt exported successfully'**
  String get ui74b93237;

  /// No description provided for @ui2094b3ad.
  ///
  /// In en, this message translates to:
  /// **'Could not export proof'**
  String get ui2094b3ad;

  /// No description provided for @ui500bcacd.
  ///
  /// In en, this message translates to:
  /// **'File path is invalid'**
  String get ui500bcacd;

  /// No description provided for @ui1acb7a85.
  ///
  /// In en, this message translates to:
  /// **'Could not open file'**
  String get ui1acb7a85;

  /// No description provided for @ui8d6d2c2f.
  ///
  /// In en, this message translates to:
  /// **'Failed to open file'**
  String get ui8d6d2c2f;

  /// No description provided for @ui59caa9be.
  ///
  /// In en, this message translates to:
  /// **'Could not share file'**
  String get ui59caa9be;

  /// No description provided for @ui3e890e04.
  ///
  /// In en, this message translates to:
  /// **'Open in…'**
  String get ui3e890e04;

  /// No description provided for @ui4f856dd8.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get ui4f856dd8;

  /// No description provided for @uiec24245.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get uiec24245;

  /// No description provided for @uie3e47f.
  ///
  /// In en, this message translates to:
  /// **'File no longer exists on disk'**
  String get uie3e47f;

  /// No description provided for @uiff50eb3.
  ///
  /// In en, this message translates to:
  /// **'Preview not supported for this file type'**
  String get uiff50eb3;

  /// No description provided for @ui7beee351.
  ///
  /// In en, this message translates to:
  /// **'Delete files'**
  String get ui7beee351;

  /// No description provided for @ui91b42fd0.
  ///
  /// In en, this message translates to:
  /// **'{p0} selected transfers will be permanently deleted from this device and removed from history.'**
  String ui91b42fd0(String p0);

  /// No description provided for @ui5797ea6a.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get ui5797ea6a;

  /// No description provided for @uie7409664.
  ///
  /// In en, this message translates to:
  /// **'No transfers yet'**
  String get uie7409664;

  /// No description provided for @uie7ed6381.
  ///
  /// In en, this message translates to:
  /// **'Completed, failed, timed-out, and cancelled transfers will show up here so you can reopen, resend, and recover them quickly.'**
  String get uie7ed6381;

  /// No description provided for @ui3f5279c5.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get ui3f5279c5;

  /// No description provided for @ui9c85df05.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get ui9c85df05;

  /// No description provided for @ui136a35ae.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get ui136a35ae;

  /// No description provided for @uib26d54ce.
  ///
  /// In en, this message translates to:
  /// **'Select / Bulk Action'**
  String get uib26d54ce;

  /// No description provided for @ui5f9ef9c3.
  ///
  /// In en, this message translates to:
  /// **'Remove from history'**
  String get ui5f9ef9c3;

  /// No description provided for @uicc200e59.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get uicc200e59;

  /// No description provided for @uif333e253.
  ///
  /// In en, this message translates to:
  /// **'Encrypted'**
  String get uif333e253;

  /// No description provided for @ui7d96597f.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get ui7d96597f;

  /// No description provided for @uic25fc0d8.
  ///
  /// In en, this message translates to:
  /// **'{p0} transfers  •  {p1} sent  •  {p2} volume'**
  String uic25fc0d8(String p0, String p1, String p2);

  /// No description provided for @ui3813826e.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get ui3813826e;

  /// No description provided for @uic8612678.
  ///
  /// In en, this message translates to:
  /// **'Delete file'**
  String get uic8612678;

  /// No description provided for @uiea033631.
  ///
  /// In en, this message translates to:
  /// **'\"{p0}\" will be permanently deleted from this device and removed from history.'**
  String uiea033631(String p0);

  /// No description provided for @uid485938d.
  ///
  /// In en, this message translates to:
  /// **'Open with…'**
  String get uid485938d;

  /// No description provided for @ui1236df3e.
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get ui1236df3e;

  /// No description provided for @ui38781f66.
  ///
  /// In en, this message translates to:
  /// **'Resend batch'**
  String get ui38781f66;

  /// No description provided for @ui121c8c1e.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get ui121c8c1e;

  /// No description provided for @ui5d8d5261.
  ///
  /// In en, this message translates to:
  /// **'Trusted device auto-accepted'**
  String get ui5d8d5261;

  /// No description provided for @uid2ed9494.
  ///
  /// In en, this message translates to:
  /// **'Saving to {p0}'**
  String uid2ed9494(String p0);

  /// No description provided for @uiddec938b.
  ///
  /// In en, this message translates to:
  /// **'Downloading {p0}…'**
  String uiddec938b(String p0);

  /// No description provided for @ui7348bc60.
  ///
  /// In en, this message translates to:
  /// **'Preparing the selected device to receive automatically.'**
  String get ui7348bc60;

  /// No description provided for @ui1c278f46.
  ///
  /// In en, this message translates to:
  /// **'Recipient device confirmed the file was saved.'**
  String get ui1c278f46;

  /// No description provided for @uibf2605b5.
  ///
  /// In en, this message translates to:
  /// **'The recipient device did not connect in time.'**
  String get uibf2605b5;

  /// No description provided for @ui7ecf7d6a.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out'**
  String get ui7ecf7d6a;

  /// No description provided for @ui9d6aad16.
  ///
  /// In en, this message translates to:
  /// **'Check your network and try again.'**
  String get ui9d6aad16;

  /// No description provided for @ui57610f00.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel transfer'**
  String get ui57610f00;

  /// No description provided for @ui7a27ff7d.
  ///
  /// In en, this message translates to:
  /// **'Scan code'**
  String get ui7a27ff7d;

  /// No description provided for @ui912a6556.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get ui912a6556;

  /// No description provided for @ui5d7875.
  ///
  /// In en, this message translates to:
  /// **'Connection code or link'**
  String get ui5d7875;

  /// No description provided for @uidb89a899.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get uidb89a899;

  /// No description provided for @ui69e2109a.
  ///
  /// In en, this message translates to:
  /// **'Sending to {p0}'**
  String ui69e2109a(String p0);

  /// No description provided for @ui213e90fa.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get ui213e90fa;

  /// No description provided for @ui14f08730.
  ///
  /// In en, this message translates to:
  /// **'Manual code'**
  String get ui14f08730;

  /// No description provided for @ui87f62cb7.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get ui87f62cb7;

  /// No description provided for @uicc19f4c0.
  ///
  /// In en, this message translates to:
  /// **'My code'**
  String get uicc19f4c0;

  /// No description provided for @ui9662f8e6.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard'**
  String get ui9662f8e6;

  /// No description provided for @uia15f37e4.
  ///
  /// In en, this message translates to:
  /// **'Copy connection link'**
  String get uia15f37e4;

  /// No description provided for @ui8aa23e3f.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get ui8aa23e3f;

  /// No description provided for @uidc152062.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String get uidc152062;

  /// No description provided for @ui81adfaaa.
  ///
  /// In en, this message translates to:
  /// **'Connection code copied'**
  String get ui81adfaaa;

  /// No description provided for @ui26237259.
  ///
  /// In en, this message translates to:
  /// **'The connection code must start with \"Zap://connect\"'**
  String get ui26237259;

  /// No description provided for @uia726bd10.
  ///
  /// In en, this message translates to:
  /// **'Invalid connection code format'**
  String get uia726bd10;

  /// No description provided for @uid1dcc966.
  ///
  /// In en, this message translates to:
  /// **'The connection code is missing required information'**
  String get uid1dcc966;

  /// No description provided for @ui1db070cf.
  ///
  /// In en, this message translates to:
  /// **'The connection code is missing user information. Please paste the full link.'**
  String get ui1db070cf;

  /// No description provided for @uifeb00abc.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {p0}…'**
  String uifeb00abc(String p0);

  /// No description provided for @uidfbac333.
  ///
  /// In en, this message translates to:
  /// **'Device not registered yet. Try again in a moment.'**
  String get uidfbac333;

  /// No description provided for @ui91379574.
  ///
  /// In en, this message translates to:
  /// **'You must be signed in to connect'**
  String get ui91379574;

  /// No description provided for @ui70048249.
  ///
  /// In en, this message translates to:
  /// **'Failed to process connection code'**
  String get ui70048249;

  /// No description provided for @uic5358468.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get uic5358468;

  /// No description provided for @uida059c79.
  ///
  /// In en, this message translates to:
  /// **'Point camera at a Zap QR code'**
  String get uida059c79;

  /// No description provided for @ui330fe8a5.
  ///
  /// In en, this message translates to:
  /// **'Send to {p0}?'**
  String ui330fe8a5(String p0);

  /// No description provided for @ui86b3c8a8.
  ///
  /// In en, this message translates to:
  /// **'Check the name on the other device before sending.'**
  String get ui86b3c8a8;

  /// No description provided for @ui65293d55.
  ///
  /// In en, this message translates to:
  /// **'Manual connection'**
  String get ui65293d55;

  /// No description provided for @uia16fe8e4.
  ///
  /// In en, this message translates to:
  /// **'QR scanning is not available on this platform. Please enter the connection code manually:'**
  String get uia16fe8e4;

  /// No description provided for @uicbc2fe2.
  ///
  /// In en, this message translates to:
  /// **'Connection code'**
  String get uicbc2fe2;

  /// No description provided for @uief97074d.
  ///
  /// In en, this message translates to:
  /// **'Zap://connect?id=...'**
  String get uief97074d;

  /// No description provided for @ui659f8cca.
  ///
  /// In en, this message translates to:
  /// **'Camera permission needed'**
  String get ui659f8cca;

  /// No description provided for @uid014e1bd.
  ///
  /// In en, this message translates to:
  /// **'Camera access is blocked in system settings. Open Settings to enable it, or enter the connection code manually.'**
  String get uid014e1bd;

  /// No description provided for @uic55522fc.
  ///
  /// In en, this message translates to:
  /// **'Camera access is needed to scan QR codes. Open Settings to enable it, or enter the connection code manually.'**
  String get uic55522fc;

  /// No description provided for @ui1336b4d6.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get ui1336b4d6;

  /// No description provided for @ui34462.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get ui34462;

  /// No description provided for @uif96641ba.
  ///
  /// In en, this message translates to:
  /// **'Please select files to share first'**
  String get uif96641ba;

  /// No description provided for @ui79b86482.
  ///
  /// In en, this message translates to:
  /// **'Select nearby device'**
  String get ui79b86482;

  /// No description provided for @ui14c7dcec.
  ///
  /// In en, this message translates to:
  /// **'Signed in with your account'**
  String get ui14c7dcec;

  /// No description provided for @ui5f6451c1.
  ///
  /// In en, this message translates to:
  /// **'Device {p0}'**
  String ui5f6451c1(String p0);

  /// No description provided for @uiad97af38.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the active connection.'**
  String get uiad97af38;

  /// No description provided for @uidb6dc985.
  ///
  /// In en, this message translates to:
  /// **'Batch cancelled by the user.'**
  String get uidb6dc985;

  /// No description provided for @ui24e3c7be.
  ///
  /// In en, this message translates to:
  /// **'Skipped unreadable file: {p0}'**
  String ui24e3c7be(String p0);

  /// No description provided for @uif5dcb0bb.
  ///
  /// In en, this message translates to:
  /// **'Select friend'**
  String get uif5dcb0bb;

  /// No description provided for @ui6d441aba.
  ///
  /// In en, this message translates to:
  /// **'Local connection unavailable'**
  String get ui6d441aba;

  /// No description provided for @ui9620257b.
  ///
  /// In en, this message translates to:
  /// **'Select a nearby device on the same Wi-Fi or hotspot, or choose Internet.'**
  String get ui9620257b;

  /// No description provided for @ui6e664a47.
  ///
  /// In en, this message translates to:
  /// **'User with email {p0} not found'**
  String ui6e664a47(String p0);

  /// No description provided for @ui567eaecc.
  ///
  /// In en, this message translates to:
  /// **'Transfer rejected by recipient.'**
  String get ui567eaecc;

  /// No description provided for @ui5717ee8e.
  ///
  /// In en, this message translates to:
  /// **'Accepted request missing target device.'**
  String get ui5717ee8e;

  /// No description provided for @ui28765aea.
  ///
  /// In en, this message translates to:
  /// **'No response from recipient.'**
  String get ui28765aea;

  /// No description provided for @uie1be7ddb.
  ///
  /// In en, this message translates to:
  /// **'Folders are not supported here'**
  String get uie1be7ddb;

  /// No description provided for @uia55cd584.
  ///
  /// In en, this message translates to:
  /// **'Folder picking is available on mobile and desktop builds.'**
  String get uia55cd584;

  /// No description provided for @ui52b8bfaa.
  ///
  /// In en, this message translates to:
  /// **'Folder is empty'**
  String get ui52b8bfaa;

  /// No description provided for @uiaa3f8ce0.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder that contains files to share.'**
  String get uiaa3f8ce0;

  /// No description provided for @ui58742b43.
  ///
  /// In en, this message translates to:
  /// **'Folder added'**
  String get ui58742b43;

  /// No description provided for @uiec8c7db2.
  ///
  /// In en, this message translates to:
  /// **'{p0} files added from {p1}.'**
  String uiec8c7db2(String p0, String p1);

  /// No description provided for @uicc0eb1a.
  ///
  /// In en, this message translates to:
  /// **'{p0} duplicate files skipped'**
  String uicc0eb1a(String p0);

  /// No description provided for @ui835808fb.
  ///
  /// In en, this message translates to:
  /// **'Transfer started'**
  String get ui835808fb;

  /// No description provided for @ui856d5122.
  ///
  /// In en, this message translates to:
  /// **'{p0} files queued for {p1}.'**
  String ui856d5122(String p0, String p1);

  /// No description provided for @ui300cf4c9.
  ///
  /// In en, this message translates to:
  /// **'Connect both devices to the same Wi-Fi or hotspot, or choose Internet.'**
  String get ui300cf4c9;

  /// No description provided for @uibdb86db1.
  ///
  /// In en, this message translates to:
  /// **'Pick files first'**
  String get uibdb86db1;

  /// No description provided for @ui1d90bf8e.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more files before selecting a target.'**
  String get ui1d90bf8e;

  /// No description provided for @ui894da8a3.
  ///
  /// In en, this message translates to:
  /// **'You must be signed in to send files'**
  String get ui894da8a3;

  /// No description provided for @uiee3b7825.
  ///
  /// In en, this message translates to:
  /// **'Recent resend is unavailable here'**
  String get uiee3b7825;

  /// No description provided for @ui7898aac4.
  ///
  /// In en, this message translates to:
  /// **'Use the regular picker to choose files in the browser.'**
  String get ui7898aac4;

  /// No description provided for @uie6036a04.
  ///
  /// In en, this message translates to:
  /// **'Last file is no longer available'**
  String get uie6036a04;

  /// No description provided for @ui4757389d.
  ///
  /// In en, this message translates to:
  /// **'Choose another file to send to {p0}.'**
  String ui4757389d(String p0);

  /// No description provided for @uie70470ef.
  ///
  /// In en, this message translates to:
  /// **'Choose a device on the same Wi-Fi or hotspot, or use Internet.'**
  String get uie70470ef;

  /// No description provided for @ui8aca607b.
  ///
  /// In en, this message translates to:
  /// **'Accepted on this device.'**
  String get ui8aca607b;

  /// No description provided for @uid365c52f.
  ///
  /// In en, this message translates to:
  /// **'Waiting for connection…'**
  String get uid365c52f;

  /// No description provided for @uia83cf3e4.
  ///
  /// In en, this message translates to:
  /// **'Sign in required'**
  String get uia83cf3e4;

  /// No description provided for @uifc27d663.
  ///
  /// In en, this message translates to:
  /// **'Please sign in before sending files.'**
  String get uifc27d663;

  /// No description provided for @ui141b4d41.
  ///
  /// In en, this message translates to:
  /// **'Verify your email first'**
  String get ui141b4d41;

  /// No description provided for @ui82ed0536.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox, verify your account, then retry.'**
  String get ui82ed0536;

  /// No description provided for @uic66ecba3.
  ///
  /// In en, this message translates to:
  /// **'Evicted: maximum active remote transfers reached.'**
  String get uic66ecba3;

  /// No description provided for @ui9710b1e6.
  ///
  /// In en, this message translates to:
  /// **'Transfer evicted'**
  String get ui9710b1e6;

  /// No description provided for @ui222d636a.
  ///
  /// In en, this message translates to:
  /// **'Maximum limit of {p0} active remote transfers reached. The oldest transfer was cancelled.'**
  String ui222d636a(String p0);

  /// No description provided for @uia20e7220.
  ///
  /// In en, this message translates to:
  /// **'Incoming file request'**
  String get uia20e7220;

  /// No description provided for @ui9396bdf6.
  ///
  /// In en, this message translates to:
  /// **'Saving to your selected folder.'**
  String get ui9396bdf6;

  /// No description provided for @uif03a7352.
  ///
  /// In en, this message translates to:
  /// **'This will stop {p0} and remove the current connection.'**
  String uif03a7352(String p0);

  /// No description provided for @ui7a1a59cc.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get ui7a1a59cc;

  /// No description provided for @ui792e2160.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipient, then select files.'**
  String get ui792e2160;

  /// No description provided for @ui31d6d95d.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipient for {p0}.'**
  String ui31d6d95d(String p0);

  /// No description provided for @uic627bfbe.
  ///
  /// In en, this message translates to:
  /// **'Change files'**
  String get uic627bfbe;

  /// No description provided for @ui95bc003f.
  ///
  /// In en, this message translates to:
  /// **'Search recipients'**
  String get ui95bc003f;

  /// No description provided for @ui301a1bca.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get ui301a1bca;

  /// No description provided for @ui17b9f9c.
  ///
  /// In en, this message translates to:
  /// **'My devices'**
  String get ui17b9f9c;

  /// No description provided for @ui2db80312.
  ///
  /// In en, this message translates to:
  /// **'Direct Wi-Fi receiving unavailable'**
  String get ui2db80312;

  /// No description provided for @uif71092f2.
  ///
  /// In en, this message translates to:
  /// **'This device could not start its local transfer server, so other devices cannot send to it over Wi-Fi directly. Internet transfers still work.'**
  String get uif71092f2;

  /// No description provided for @uid740be84.
  ///
  /// In en, this message translates to:
  /// **'Route: LAN socket'**
  String get uid740be84;

  /// No description provided for @ui44cad7a6.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device over LAN.'**
  String get ui44cad7a6;

  /// No description provided for @uif9663874.
  ///
  /// In en, this message translates to:
  /// **'Skipped because the file already exists.'**
  String get uif9663874;

  /// No description provided for @ui2b5d3fd5.
  ///
  /// In en, this message translates to:
  /// **'Saved on recipient device over LAN.'**
  String get ui2b5d3fd5;

  /// No description provided for @ui32ab404a.
  ///
  /// In en, this message translates to:
  /// **'LAN transfer failed: {p0}'**
  String ui32ab404a(String p0);

  /// No description provided for @ui927195cc.
  ///
  /// In en, this message translates to:
  /// **'Route: LAN socket | {p0}'**
  String ui927195cc(String p0);

  /// No description provided for @uif0a4409.
  ///
  /// In en, this message translates to:
  /// **'Route: LAN socket | {p0} | {p1}'**
  String uif0a4409(String p0, String p1);

  /// No description provided for @ui9dadb872.
  ///
  /// In en, this message translates to:
  /// **'Route: Nearby native'**
  String get ui9dadb872;

  /// No description provided for @ui5e6f1bf1.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device over nearby native.'**
  String get ui5e6f1bf1;

  /// No description provided for @ui2a951d42.
  ///
  /// In en, this message translates to:
  /// **'Incoming nearby file'**
  String get ui2a951d42;

  /// No description provided for @ui48eddaf4.
  ///
  /// In en, this message translates to:
  /// **'Recipient rejected the nearby native transfer.'**
  String get ui48eddaf4;

  /// No description provided for @ui69cd4420.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to use Nearby.'**
  String get ui69cd4420;

  /// No description provided for @ui54878ff8.
  ///
  /// In en, this message translates to:
  /// **'Nearby needs this device to finish registering.'**
  String get ui54878ff8;

  /// No description provided for @uif36a7f67.
  ///
  /// In en, this message translates to:
  /// **'Nearby could not start. Please try again.'**
  String get uif36a7f67;

  /// No description provided for @uic06fb671.
  ///
  /// In en, this message translates to:
  /// **'Visible nearby for {p0}'**
  String uic06fb671(String p0);

  /// No description provided for @uib026ff84.
  ///
  /// In en, this message translates to:
  /// **'Nearby could not start. {p0}'**
  String uib026ff84(String p0);

  /// No description provided for @uif0447a17.
  ///
  /// In en, this message translates to:
  /// **'Connect to the same Wi-Fi or hotspot to use Local Share.'**
  String get uif0447a17;

  /// No description provided for @uic52d5021.
  ///
  /// In en, this message translates to:
  /// **'Nearby is ready.'**
  String get uic52d5021;

  /// No description provided for @ui3b79aa8.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by receiver.'**
  String get ui3b79aa8;

  /// No description provided for @ui1a22b397.
  ///
  /// In en, this message translates to:
  /// **'Tap Retry to continue on the same local network.'**
  String get ui1a22b397;

  /// No description provided for @ui584b2813.
  ///
  /// In en, this message translates to:
  /// **'Verify nearby device'**
  String get ui584b2813;

  /// No description provided for @uie526e4a9.
  ///
  /// In en, this message translates to:
  /// **'Code matches'**
  String get uie526e4a9;

  /// No description provided for @uiaef49b77.
  ///
  /// In en, this message translates to:
  /// **'Nearby session expired'**
  String get uiaef49b77;

  /// No description provided for @ui1172895a.
  ///
  /// In en, this message translates to:
  /// **'Open Nearby sharing and try again.'**
  String get ui1172895a;

  /// No description provided for @uibff05de0.
  ///
  /// In en, this message translates to:
  /// **'Nearby unavailable'**
  String get uibff05de0;

  /// No description provided for @ui7dd1497a.
  ///
  /// In en, this message translates to:
  /// **'Nearby transfer was declined'**
  String get ui7dd1497a;

  /// No description provided for @uic48aaa77.
  ///
  /// In en, this message translates to:
  /// **'Cancel Transfer?'**
  String get uic48aaa77;

  /// No description provided for @ui76e862a.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get ui76e862a;

  /// No description provided for @ui8f6e8163.
  ///
  /// In en, this message translates to:
  /// **'Transfer failed'**
  String get ui8f6e8163;

  /// No description provided for @ui8e848f3.
  ///
  /// In en, this message translates to:
  /// **'The selected file could not be read in this session.'**
  String get ui8e848f3;

  /// No description provided for @ui993a9730.
  ///
  /// In en, this message translates to:
  /// **'LAN'**
  String get ui993a9730;

  /// No description provided for @ui7bfbbbbc.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get ui7bfbbbbc;

  /// No description provided for @uibeea5c62.
  ///
  /// In en, this message translates to:
  /// **'Relay'**
  String get uibeea5c62;

  /// No description provided for @uic0cc603d.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get uic0cc603d;

  /// No description provided for @uie7f50dc1.
  ///
  /// In en, this message translates to:
  /// **'LAN optimized'**
  String get uie7f50dc1;

  /// No description provided for @ui55e92233.
  ///
  /// In en, this message translates to:
  /// **'Relay optimized'**
  String get ui55e92233;

  /// No description provided for @uibecb56cc.
  ///
  /// In en, this message translates to:
  /// **'Review the transfer on this device to continue.'**
  String get uibecb56cc;

  /// No description provided for @ui8061cac0.
  ///
  /// In en, this message translates to:
  /// **'Incoming transfer'**
  String get ui8061cac0;

  /// No description provided for @ui66888157.
  ///
  /// In en, this message translates to:
  /// **'{p0} is ready to review.'**
  String ui66888157(String p0);

  /// No description provided for @uieaf9dad1.
  ///
  /// In en, this message translates to:
  /// **'Direct connections only'**
  String get uieaf9dad1;

  /// No description provided for @uia966d0f0.
  ///
  /// In en, this message translates to:
  /// **'Relay servers are unreachable right now. Transfers will use direct connections and may fail on strict networks.'**
  String get uia966d0f0;

  /// No description provided for @uid66e00f2.
  ///
  /// In en, this message translates to:
  /// **'Action needed: review {p0}'**
  String uid66e00f2(String p0);

  /// No description provided for @ui75655f13.
  ///
  /// In en, this message translates to:
  /// **'{p0} wants to send you a file'**
  String ui75655f13(String p0);

  /// No description provided for @ui7f9bd4c.
  ///
  /// In en, this message translates to:
  /// **'Could not receive this file'**
  String get ui7f9bd4c;

  /// No description provided for @uia62c1875.
  ///
  /// In en, this message translates to:
  /// **'Could not send this file'**
  String get uia62c1875;

  /// No description provided for @uia4392345.
  ///
  /// In en, this message translates to:
  /// **'Receiving'**
  String get uia4392345;

  /// No description provided for @ui83fd00e9.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get ui83fd00e9;

  /// No description provided for @uie84a8faf.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get uie84a8faf;

  /// No description provided for @uiffb5b7dd.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the recipient to save'**
  String get uiffb5b7dd;

  /// No description provided for @ui4d2c3701.
  ///
  /// In en, this message translates to:
  /// **'Alerts you when someone wants to send you files'**
  String get ui4d2c3701;

  /// No description provided for @ui5be345b4.
  ///
  /// In en, this message translates to:
  /// **'Shows files while they are being sent or received'**
  String get ui5be345b4;

  /// No description provided for @ui1d2c3b8b.
  ///
  /// In en, this message translates to:
  /// **'Finished transfers'**
  String get ui1d2c3b8b;

  /// No description provided for @uif92c11a3.
  ///
  /// In en, this message translates to:
  /// **'Tells you when a transfer finishes or fails'**
  String get uif92c11a3;

  /// No description provided for @uiae17e2d0.
  ///
  /// In en, this message translates to:
  /// **'Live transfer updates'**
  String get uiae17e2d0;

  /// No description provided for @ui9d70a4.
  ///
  /// In en, this message translates to:
  /// **'Shows active transfers as a live update in the status bar'**
  String get ui9d70a4;

  /// No description provided for @ui4f5a851d.
  ///
  /// In en, this message translates to:
  /// **'Background transfers'**
  String get ui4f5a851d;

  /// No description provided for @ui8cc7feb0.
  ///
  /// In en, this message translates to:
  /// **'Keeps transfers running while Zap is in the background'**
  String get ui8cc7feb0;

  /// No description provided for @ui682e977.
  ///
  /// In en, this message translates to:
  /// **'Other updates'**
  String get ui682e977;

  /// No description provided for @uid5e1cfac.
  ///
  /// In en, this message translates to:
  /// **'Other notifications from Zap'**
  String get uid5e1cfac;

  /// No description provided for @ui3ecdc898.
  ///
  /// In en, this message translates to:
  /// **'Transfer in progress'**
  String get ui3ecdc898;

  /// No description provided for @uid63ab2d5.
  ///
  /// In en, this message translates to:
  /// **'Keeping your transfer running in the background'**
  String get uid63ab2d5;

  /// No description provided for @ui9ddc09b.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get ui9ddc09b;

  /// No description provided for @uib3eed218.
  ///
  /// In en, this message translates to:
  /// **'Saved on recipient device'**
  String get uib3eed218;

  /// No description provided for @ui7d00138b.
  ///
  /// In en, this message translates to:
  /// **'Transfer active on this device'**
  String get ui7d00138b;

  /// No description provided for @uie51a102.
  ///
  /// In en, this message translates to:
  /// **'Transfer active to recipient'**
  String get uie51a102;

  /// No description provided for @ui8877d311.
  ///
  /// In en, this message translates to:
  /// **'Open Zap to view this update'**
  String get ui8877d311;

  /// No description provided for @ui76965f17.
  ///
  /// In en, this message translates to:
  /// **'{p0} wants to send you \"{p1}\"'**
  String ui76965f17(String p0, String p1);

  /// No description provided for @ui2ac7a3f9.
  ///
  /// In en, this message translates to:
  /// **'Preparing to receive'**
  String get ui2ac7a3f9;

  /// No description provided for @uif74cf0e.
  ///
  /// In en, this message translates to:
  /// **'Preparing transfer'**
  String get uif74cf0e;

  /// No description provided for @uic9854ac.
  ///
  /// In en, this message translates to:
  /// **'Transfer declined'**
  String get uic9854ac;

  /// No description provided for @uidb2a1cea.
  ///
  /// In en, this message translates to:
  /// **'Failed to accept transfer'**
  String get uidb2a1cea;

  /// No description provided for @uif7b0257e.
  ///
  /// In en, this message translates to:
  /// **'Failed to decline transfer'**
  String get uif7b0257e;

  /// No description provided for @ui4f748fdf.
  ///
  /// In en, this message translates to:
  /// **'Transfer request'**
  String get ui4f748fdf;

  /// No description provided for @ui183bdd3.
  ///
  /// In en, this message translates to:
  /// **'Open Zap to continue accepting this transfer.'**
  String get ui183bdd3;

  /// No description provided for @ui85d95242.
  ///
  /// In en, this message translates to:
  /// **'Open Zap to finish declining this request.'**
  String get ui85d95242;

  /// No description provided for @uicc29904e.
  ///
  /// In en, this message translates to:
  /// **'Could not open the app in time. Please try sharing again.'**
  String get uicc29904e;

  /// No description provided for @uic5e1f8b.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi direct unavailable — using internet route'**
  String get uic5e1f8b;

  /// No description provided for @ui126befb6.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get ui126befb6;

  /// No description provided for @ui8570d5.
  ///
  /// In en, this message translates to:
  /// **'Force direct'**
  String get ui8570d5;

  /// No description provided for @uid8ab261d.
  ///
  /// In en, this message translates to:
  /// **'Force relay'**
  String get uid8ab261d;

  /// No description provided for @ui7a9b0017.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get ui7a9b0017;

  /// No description provided for @ui60d134c0.
  ///
  /// In en, this message translates to:
  /// **'Replace existing'**
  String get ui60d134c0;

  /// No description provided for @ui75072687.
  ///
  /// In en, this message translates to:
  /// **'Skip duplicate'**
  String get ui75072687;

  /// No description provided for @ui3d54363b.
  ///
  /// In en, this message translates to:
  /// **'Authenticated connection ready.'**
  String get ui3d54363b;

  /// No description provided for @uie030dc74.
  ///
  /// In en, this message translates to:
  /// **'Probe timed out.'**
  String get uie030dc74;

  /// No description provided for @ui9dd9ee2a.
  ///
  /// In en, this message translates to:
  /// **'LAN upload failed after transfer started'**
  String get ui9dd9ee2a;

  /// No description provided for @ui28b223a8.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get ui28b223a8;

  /// No description provided for @uida0f373.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get uida0f373;

  /// No description provided for @ui96668938.
  ///
  /// In en, this message translates to:
  /// **'Prefer a local connection, otherwise use the internet.'**
  String get ui96668938;

  /// No description provided for @ui328845a1.
  ///
  /// In en, this message translates to:
  /// **'Use the same Wi-Fi or hotspot. No internet fallback.'**
  String get ui328845a1;

  /// No description provided for @ui2ea7ce3d.
  ///
  /// In en, this message translates to:
  /// **'Use an internet connection to reach another device.'**
  String get ui2ea7ce3d;

  /// No description provided for @ui9cbdb4d.
  ///
  /// In en, this message translates to:
  /// **'Failed to send \"{p0}\" to {p1}'**
  String ui9cbdb4d(String p0, String p1);

  /// No description provided for @ui77b9c131.
  ///
  /// In en, this message translates to:
  /// **'Failed to receive \"{p0}\" from {p1}'**
  String ui77b9c131(String p0, String p1);

  /// No description provided for @ui3352afdc.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get ui3352afdc;

  /// No description provided for @ui383a8dc6.
  ///
  /// In en, this message translates to:
  /// **'Awaiting acceptance'**
  String get ui383a8dc6;

  /// No description provided for @ui41d09a60.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get ui41d09a60;

  /// No description provided for @ui30e84ec7.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get ui30e84ec7;

  /// No description provided for @uiabc58ffc.
  ///
  /// In en, this message translates to:
  /// **'Transferring'**
  String get uiabc58ffc;

  /// No description provided for @uif47b555d.
  ///
  /// In en, this message translates to:
  /// **'Recovering'**
  String get uif47b555d;

  /// No description provided for @uiec88aab2.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get uiec88aab2;

  /// No description provided for @ui5579c3d4.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get ui5579c3d4;

  /// No description provided for @uia62b09bc.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get uia62b09bc;

  /// No description provided for @ui478d190e.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get ui478d190e;

  /// No description provided for @uic89721e5.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get uic89721e5;

  /// No description provided for @uicfc2598b.
  ///
  /// In en, this message translates to:
  /// **'Verification failed'**
  String get uicfc2598b;

  /// No description provided for @uife5bd142.
  ///
  /// In en, this message translates to:
  /// **'Verification skipped'**
  String get uife5bd142;

  /// No description provided for @uif7f62b49.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get uif7f62b49;

  /// No description provided for @ui8614a9ee.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get ui8614a9ee;

  /// No description provided for @ui2e823442.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get ui2e823442;

  /// No description provided for @uic4e23f84.
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get uic4e23f84;

  /// No description provided for @ui3bc0e3b7.
  ///
  /// In en, this message translates to:
  /// **'Scan to connect'**
  String get ui3bc0e3b7;

  /// No description provided for @ui3dd0a1d9.
  ///
  /// In en, this message translates to:
  /// **'Pick a file, then send to another device on your account.'**
  String get ui3dd0a1d9;

  /// No description provided for @uie13c6bd0.
  ///
  /// In en, this message translates to:
  /// **'Scan first, then choose files only after a device is found.'**
  String get uie13c6bd0;

  /// No description provided for @uic0a8e29e.
  ///
  /// In en, this message translates to:
  /// **'Choose a file, then send to one of your contacts.'**
  String get uic0a8e29e;

  /// No description provided for @ui2fce5efe.
  ///
  /// In en, this message translates to:
  /// **'Let your own devices scan and connect quickly.'**
  String get ui2fce5efe;

  /// No description provided for @ui90344cd2.
  ///
  /// In en, this message translates to:
  /// **'Nearby receive stopped'**
  String get ui90344cd2;

  /// No description provided for @uib3e104e6.
  ///
  /// In en, this message translates to:
  /// **'This device is no longer visible on the local network.'**
  String get uib3e104e6;

  /// No description provided for @uid9b1545a.
  ///
  /// In en, this message translates to:
  /// **'Nearby receive enabled'**
  String get uid9b1545a;

  /// No description provided for @uidb25d2e4.
  ///
  /// In en, this message translates to:
  /// **'This device is visible on the same local network for 15 minutes.'**
  String get uidb25d2e4;

  /// No description provided for @ui37c9f0fa.
  ///
  /// In en, this message translates to:
  /// **'Use internet'**
  String get ui37c9f0fa;

  /// No description provided for @ui6a7bbb34.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get ui6a7bbb34;

  /// No description provided for @uiaff0c27f.
  ///
  /// In en, this message translates to:
  /// **'Connection options'**
  String get uiaff0c27f;

  /// No description provided for @uiafa6c0a3.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get uiafa6c0a3;

  /// No description provided for @uib46dd872.
  ///
  /// In en, this message translates to:
  /// **'This content could not be previewed.'**
  String get uib46dd872;

  /// No description provided for @ui658f3664.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get ui658f3664;

  /// No description provided for @ui173a8def.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get ui173a8def;

  /// No description provided for @ui1ecc4ef9.
  ///
  /// In en, this message translates to:
  /// **'Could not open this link.'**
  String get ui1ecc4ef9;

  /// No description provided for @ui6d2a6275.
  ///
  /// In en, this message translates to:
  /// **'Your existing draft will be replaced with this text or link.'**
  String get ui6d2a6275;

  /// No description provided for @uiff76963e.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare this content. Please try again.'**
  String get uiff76963e;

  /// No description provided for @ui8cffd9d1.
  ///
  /// In en, this message translates to:
  /// **'Text or HTTP/HTTPS link'**
  String get ui8cffd9d1;

  /// No description provided for @uif2d8afbf.
  ///
  /// In en, this message translates to:
  /// **'Choose recipient'**
  String get uif2d8afbf;

  /// No description provided for @ui98bfff6f.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get ui98bfff6f;

  /// No description provided for @uic9450e48.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get uic9450e48;

  /// No description provided for @ui299ee3d4.
  ///
  /// In en, this message translates to:
  /// **'Verifying'**
  String get ui299ee3d4;

  /// No description provided for @uied8ccc73.
  ///
  /// In en, this message translates to:
  /// **'Preparing secure channel'**
  String get uied8ccc73;

  /// No description provided for @ui4a737cc6.
  ///
  /// In en, this message translates to:
  /// **'Waiting for peer confirmation'**
  String get ui4a737cc6;

  /// No description provided for @uib0a79728.
  ///
  /// In en, this message translates to:
  /// **'Moving files now'**
  String get uib0a79728;

  /// No description provided for @uic9bf778.
  ///
  /// In en, this message translates to:
  /// **'Running integrity checks'**
  String get uic9bf778;

  /// No description provided for @ui6dc68a8b.
  ///
  /// In en, this message translates to:
  /// **'Receipt available in History'**
  String get ui6dc68a8b;

  /// No description provided for @ui675d458e.
  ///
  /// In en, this message translates to:
  /// **'Retry from action buttons'**
  String get ui675d458e;

  /// No description provided for @ui5207cfce.
  ///
  /// In en, this message translates to:
  /// **'Resume or resend from History'**
  String get ui5207cfce;

  /// No description provided for @ui59ec076.
  ///
  /// In en, this message translates to:
  /// **'An update is required to continue.'**
  String get ui59ec076;

  /// No description provided for @ui5edca568.
  ///
  /// In en, this message translates to:
  /// **'App is up to date.'**
  String get ui5edca568;

  /// No description provided for @ui40c424d6.
  ///
  /// In en, this message translates to:
  /// **'App update state is not loaded yet.'**
  String get ui40c424d6;

  /// No description provided for @ui27b05f68.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates'**
  String get ui27b05f68;

  /// No description provided for @ui825b7695.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get ui825b7695;

  /// No description provided for @uibbbbda26.
  ///
  /// In en, this message translates to:
  /// **'Restart to update'**
  String get uibbbbda26;

  /// No description provided for @ui676409df.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get ui676409df;

  /// No description provided for @ui889579c.
  ///
  /// In en, this message translates to:
  /// **'Could not start update'**
  String get ui889579c;

  /// No description provided for @uib883fc60.
  ///
  /// In en, this message translates to:
  /// **'Cloud function failed (HTTP {p0})'**
  String uib883fc60(String p0);

  /// No description provided for @ui4941342a.
  ///
  /// In en, this message translates to:
  /// **'The operation timed out. Check connection and try again.'**
  String get ui4941342a;

  /// No description provided for @uia7c8539.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable. Reconnect and retry.'**
  String get uia7c8539;

  /// No description provided for @ui20fb27c9.
  ///
  /// In en, this message translates to:
  /// **'Storage access failed. Check file availability and permissions.'**
  String get ui20fb27c9;

  /// No description provided for @ui79280c61.
  ///
  /// In en, this message translates to:
  /// **'Permission is required to continue. Update access settings.'**
  String get ui79280c61;

  /// No description provided for @ui7fc42596.
  ///
  /// In en, this message translates to:
  /// **'Service is temporarily unavailable. Try again shortly.'**
  String get ui7fc42596;

  /// No description provided for @ui73a78f5c.
  ///
  /// In en, this message translates to:
  /// **'Access was denied. Verify account permissions and retry.'**
  String get ui73a78f5c;

  /// No description provided for @ui4877bc61.
  ///
  /// In en, this message translates to:
  /// **'Authentication expired. Sign in again and retry.'**
  String get ui4877bc61;

  /// No description provided for @uib61a81f9.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach the service. Check connection and retry.'**
  String get uib61a81f9;

  /// No description provided for @uibaf32f26.
  ///
  /// In en, this message translates to:
  /// **'Service is currently unavailable. Retry in a moment.'**
  String get uibaf32f26;

  /// No description provided for @uib3e407d5.
  ///
  /// In en, this message translates to:
  /// **'Network issue detected. Check connection and retry.'**
  String get uib3e407d5;

  /// No description provided for @ui6a8b7280.
  ///
  /// In en, this message translates to:
  /// **'Service is unavailable right now. Try again shortly.'**
  String get ui6a8b7280;

  /// No description provided for @ui4670fe76.
  ///
  /// In en, this message translates to:
  /// **'Invalid input or unsupported data. Please verify and retry.'**
  String get ui4670fe76;

  /// No description provided for @uif7eb6dc4.
  ///
  /// In en, this message translates to:
  /// **'Timed out'**
  String get uif7eb6dc4;

  /// No description provided for @uiddf203fe.
  ///
  /// In en, this message translates to:
  /// **'Updates are unavailable in this build.'**
  String get uiddf203fe;

  /// No description provided for @ui23ca2c1c.
  ///
  /// In en, this message translates to:
  /// **'Use a Shorebird release build to test in-app updates.'**
  String get ui23ca2c1c;

  /// No description provided for @uia96577a4.
  ///
  /// In en, this message translates to:
  /// **'App is already up to date.'**
  String get uia96577a4;

  /// No description provided for @uib37ba663.
  ///
  /// In en, this message translates to:
  /// **'Update available.'**
  String get uib37ba663;

  /// No description provided for @ui2ea337a6.
  ///
  /// In en, this message translates to:
  /// **'Patch size and download progress are not exposed by Shorebird yet.'**
  String get ui2ea337a6;

  /// No description provided for @ui429ca228.
  ///
  /// In en, this message translates to:
  /// **'Update downloaded successfully.'**
  String get ui429ca228;

  /// No description provided for @ui4f0090fc.
  ///
  /// In en, this message translates to:
  /// **'Patch {p0} is ready and will be applied after restart.'**
  String ui4f0090fc(String p0);

  /// No description provided for @uia7fb6121.
  ///
  /// In en, this message translates to:
  /// **'Restart the app to apply the downloaded patch.'**
  String get uia7fb6121;

  /// No description provided for @uibe6379ec.
  ///
  /// In en, this message translates to:
  /// **'A downloaded update is waiting to be applied.'**
  String get uibe6379ec;

  /// No description provided for @uidd414563.
  ///
  /// In en, this message translates to:
  /// **'Patch {p0} is ready. Restart the app to finish updating.'**
  String uidd414563(String p0);

  /// No description provided for @ui2aebbf4.
  ///
  /// In en, this message translates to:
  /// **'Restart the app to finish updating.'**
  String get ui2aebbf4;

  /// No description provided for @ui910d6c54.
  ///
  /// In en, this message translates to:
  /// **'Stack Trace:'**
  String get ui910d6c54;

  /// No description provided for @uicb4844e6.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get uicb4844e6;

  /// No description provided for @ui744f18ca.
  ///
  /// In en, this message translates to:
  /// **'Accept selected'**
  String get ui744f18ca;

  /// No description provided for @uia8ce5bdf.
  ///
  /// In en, this message translates to:
  /// **'Free space: {p0}'**
  String uia8ce5bdf(String p0);

  /// No description provided for @ui539307de.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get ui539307de;

  /// No description provided for @uif8f3c436.
  ///
  /// In en, this message translates to:
  /// **'Other files'**
  String get uif8f3c436;

  /// No description provided for @ui6749c5ea.
  ///
  /// In en, this message translates to:
  /// **'Enter some text or a link.'**
  String get ui6749c5ea;

  /// No description provided for @ui403528f5.
  ///
  /// In en, this message translates to:
  /// **'Text must be 64 KiB or smaller.'**
  String get ui403528f5;

  /// No description provided for @uibafcdd26.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid HTTP or HTTPS link.'**
  String get uibafcdd26;

  /// No description provided for @ui93a27e55.
  ///
  /// In en, this message translates to:
  /// **'Reset failed'**
  String get ui93a27e55;

  /// No description provided for @ui743c7de0.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get ui743c7de0;

  /// No description provided for @uib62966b7.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get uib62966b7;

  /// No description provided for @uibb5088ab.
  ///
  /// In en, this message translates to:
  /// **'Resend failed'**
  String get uibb5088ab;

  /// No description provided for @ui5a5fd5d.
  ///
  /// In en, this message translates to:
  /// **'Try again soon.'**
  String get ui5a5fd5d;

  /// No description provided for @ui6dc44571.
  ///
  /// In en, this message translates to:
  /// **'Refresh failed'**
  String get ui6dc44571;

  /// No description provided for @uicd97d886.
  ///
  /// In en, this message translates to:
  /// **'Signup failed'**
  String get uicd97d886;

  /// No description provided for @uia57007d7.
  ///
  /// In en, this message translates to:
  /// **'Could not update name'**
  String get uia57007d7;

  /// No description provided for @uia636709e.
  ///
  /// In en, this message translates to:
  /// **'Could not send logs'**
  String get uia636709e;

  /// No description provided for @uiddf4f36b.
  ///
  /// In en, this message translates to:
  /// **'Check storage access and retry.'**
  String get uiddf4f36b;

  /// No description provided for @ui68939bad.
  ///
  /// In en, this message translates to:
  /// **'Could not clear logs'**
  String get ui68939bad;

  /// No description provided for @ui96b112a1.
  ///
  /// In en, this message translates to:
  /// **'Could not update settings'**
  String get ui96b112a1;

  /// No description provided for @uif74b459a.
  ///
  /// In en, this message translates to:
  /// **'Could not unblock user'**
  String get uif74b459a;

  /// No description provided for @ui433d7a46.
  ///
  /// In en, this message translates to:
  /// **'Could not accept the transfer request.'**
  String get ui433d7a46;

  /// No description provided for @uidab04c8e.
  ///
  /// In en, this message translates to:
  /// **'Please try cancelling again.'**
  String get uidab04c8e;

  /// No description provided for @ui111d6118.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear history'**
  String get ui111d6118;

  /// No description provided for @uid85891e0.
  ///
  /// In en, this message translates to:
  /// **'Could not remove item'**
  String get uid85891e0;

  /// No description provided for @ui37b532df.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare resend'**
  String get ui37b532df;

  /// No description provided for @ui659e4021.
  ///
  /// In en, this message translates to:
  /// **'Please check file availability and retry.'**
  String get ui659e4021;

  /// No description provided for @ui9a1e579f.
  ///
  /// In en, this message translates to:
  /// **'Remote transfer failed'**
  String get ui9a1e579f;

  /// No description provided for @ui43abdc9.
  ///
  /// In en, this message translates to:
  /// **'Check connection and target availability, then retry.'**
  String get ui43abdc9;

  /// No description provided for @ui4593fae8.
  ///
  /// In en, this message translates to:
  /// **'Failed to resolve user'**
  String get ui4593fae8;

  /// No description provided for @ui6631dde3.
  ///
  /// In en, this message translates to:
  /// **'Check email and connection, then retry.'**
  String get ui6631dde3;

  /// No description provided for @ui91d68789.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick files'**
  String get ui91d68789;

  /// No description provided for @ui2194336e.
  ///
  /// In en, this message translates to:
  /// **'Check storage access and try again.'**
  String get ui2194336e;

  /// No description provided for @ui939972b6.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick folder'**
  String get ui939972b6;

  /// No description provided for @uif99572e0.
  ///
  /// In en, this message translates to:
  /// **'Check folder access permissions and retry.'**
  String get uif99572e0;

  /// No description provided for @ui6e13cbcb.
  ///
  /// In en, this message translates to:
  /// **'Check connection and try sending again.'**
  String get ui6e13cbcb;

  /// No description provided for @uiff9fd14e.
  ///
  /// In en, this message translates to:
  /// **'Check recipient availability and retry.'**
  String get uiff9fd14e;

  /// No description provided for @ui5f8d9a4a.
  ///
  /// In en, this message translates to:
  /// **'Nearby transfer could not start. Try again.'**
  String get ui5f8d9a4a;

  /// No description provided for @uia79b77ff.
  ///
  /// In en, this message translates to:
  /// **'Could not reach target device. Retry in a moment.'**
  String get uia79b77ff;

  /// No description provided for @ui55c5943a.
  ///
  /// In en, this message translates to:
  /// **'Nearby transfer failed'**
  String get ui55c5943a;

  /// No description provided for @uiebb598e8.
  ///
  /// In en, this message translates to:
  /// **'Ensure both devices are on the same network and retry.'**
  String get uiebb598e8;

  /// No description provided for @ui5dd76094.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. The team has been notified.'**
  String get ui5dd76094;

  /// No description provided for @ui14515e31.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get ui14515e31;

  /// No description provided for @uicc810ae4.
  ///
  /// In en, this message translates to:
  /// **'Share copied link'**
  String get uicc810ae4;

  /// No description provided for @ui27e1123.
  ///
  /// In en, this message translates to:
  /// **'Share copied text'**
  String get ui27e1123;

  /// No description provided for @ui4b0fd830.
  ///
  /// In en, this message translates to:
  /// **'Tap × to dismiss'**
  String get ui4b0fd830;

  /// No description provided for @uibbd12f21.
  ///
  /// In en, this message translates to:
  /// **'Direct device-to-device sharing'**
  String get uibbd12f21;

  /// No description provided for @uib71d4612.
  ///
  /// In en, this message translates to:
  /// **'Select photos, videos, or folders to send directly to nearby devices or friends.'**
  String get uib71d4612;

  /// No description provided for @uicb7a044f.
  ///
  /// In en, this message translates to:
  /// **'Visible to friends'**
  String get uicb7a044f;

  /// No description provided for @uidbaec539.
  ///
  /// In en, this message translates to:
  /// **'Hidden — tap to go visible'**
  String get uidbaec539;

  /// No description provided for @uia9789e95.
  ///
  /// In en, this message translates to:
  /// **'Zap update'**
  String get uia9789e95;

  /// No description provided for @ui642d8934.
  ///
  /// In en, this message translates to:
  /// **'Update check'**
  String get ui642d8934;

  /// No description provided for @uiedd06259.
  ///
  /// In en, this message translates to:
  /// **'Version unavailable'**
  String get uiedd06259;

  /// No description provided for @ui1609c444.
  ///
  /// In en, this message translates to:
  /// **'Current version: {p0}'**
  String ui1609c444(String p0);

  /// No description provided for @ui6f2c7466.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree and accept our '**
  String get ui6f2c7466;

  /// No description provided for @ui2526541f.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get ui2526541f;

  /// No description provided for @uid63843d4.
  ///
  /// In en, this message translates to:
  /// **'Transfer at the speed of light'**
  String get uid63843d4;

  /// No description provided for @uic47c37c8.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get uic47c37c8;

  /// No description provided for @uid0efcbee.
  ///
  /// In en, this message translates to:
  /// **'Accept all'**
  String get uid0efcbee;

  /// No description provided for @ui60937e5e.
  ///
  /// In en, this message translates to:
  /// **'Decline all'**
  String get ui60937e5e;

  /// No description provided for @uiccc53ed6.
  ///
  /// In en, this message translates to:
  /// **'Unfavorite'**
  String get uiccc53ed6;

  /// No description provided for @ui7c6c19ed.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get ui7c6c19ed;

  /// No description provided for @ui75995d2b.
  ///
  /// In en, this message translates to:
  /// **'{p0} · Pending'**
  String ui75995d2b(String p0);

  /// No description provided for @uic197c7e2.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get uic197c7e2;

  /// No description provided for @ui1742fd3e.
  ///
  /// In en, this message translates to:
  /// **'MacBook Pro'**
  String get ui1742fd3e;

  /// No description provided for @ui8d5a8c84.
  ///
  /// In en, this message translates to:
  /// **'Ready to receive'**
  String get ui8d5a8c84;

  /// No description provided for @uif3e05a2c.
  ///
  /// In en, this message translates to:
  /// **'Alex\'s Pixel 9'**
  String get uif3e05a2c;

  /// No description provided for @ui5f1c1daf.
  ///
  /// In en, this message translates to:
  /// **'Same Wi-Fi network'**
  String get ui5f1c1daf;

  /// No description provided for @uib8b931bf.
  ///
  /// In en, this message translates to:
  /// **'Vacation_RAW'**
  String get uib8b931bf;

  /// No description provided for @uiaed3c5d8.
  ///
  /// In en, this message translates to:
  /// **'48 files · 4.8 GB'**
  String get uiaed3c5d8;

  /// No description provided for @uia36eb1db.
  ///
  /// In en, this message translates to:
  /// **'Project_Film_4K.mov'**
  String get uia36eb1db;

  /// No description provided for @uifb771552.
  ///
  /// In en, this message translates to:
  /// **'ProRes · 8.2 GB'**
  String get uifb771552;

  /// No description provided for @uie427b7c.
  ///
  /// In en, this message translates to:
  /// **'End-to-End Verified'**
  String get uie427b7c;

  /// No description provided for @ui959e38be.
  ///
  /// In en, this message translates to:
  /// **'Safety Code: '**
  String get ui959e38be;

  /// No description provided for @uic02ae80.
  ///
  /// In en, this message translates to:
  /// **'Transfers never leave your local network'**
  String get uic02ae80;

  /// No description provided for @ui694c5671.
  ///
  /// In en, this message translates to:
  /// **'58 MB/s'**
  String get ui694c5671;

  /// No description provided for @uibdaa9426.
  ///
  /// In en, this message translates to:
  /// **'3.2 GB of 4.5 GB'**
  String get uibdaa9426;

  /// No description provided for @uife5eef91.
  ///
  /// In en, this message translates to:
  /// **'18s remaining'**
  String get uife5eef91;

  /// No description provided for @uia143683f.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, profile, and transfer metadata. Type DELETE to unlock the final action.'**
  String get uia143683f;

  /// No description provided for @ui819f3fe.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get ui819f3fe;

  /// No description provided for @uib307f160.
  ///
  /// In en, this message translates to:
  /// **'Generate a package containing your account settings and transfer metadata statistics.'**
  String get uib307f160;

  /// No description provided for @uic748bef3.
  ///
  /// In en, this message translates to:
  /// **'Last requested {p0}'**
  String uic748bef3(String p0);

  /// No description provided for @uib10d4f4e.
  ///
  /// In en, this message translates to:
  /// **'Once you delete your account, there is no going back.'**
  String get uib10d4f4e;

  /// No description provided for @uia620b366.
  ///
  /// In en, this message translates to:
  /// **'Questions or Data Requests?'**
  String get uia620b366;

  /// No description provided for @ui3d2097b4.
  ///
  /// In en, this message translates to:
  /// **'First setup'**
  String get ui3d2097b4;

  /// No description provided for @ui32e60e16.
  ///
  /// In en, this message translates to:
  /// **'I\'ll finish later'**
  String get ui32e60e16;

  /// No description provided for @uib281961f.
  ///
  /// In en, this message translates to:
  /// **'More things to try'**
  String get uib281961f;

  /// No description provided for @ui603ef3f7.
  ///
  /// In en, this message translates to:
  /// **'Activity & Storage'**
  String get ui603ef3f7;

  /// No description provided for @ui6a180d15.
  ///
  /// In en, this message translates to:
  /// **'Manage files'**
  String get ui6a180d15;

  /// No description provided for @uif8c2e14f.
  ///
  /// In en, this message translates to:
  /// **'Zap moved {p0} across {p1} transfers.'**
  String uif8c2e14f(String p0, String p1);

  /// No description provided for @ui7ca39490.
  ///
  /// In en, this message translates to:
  /// **'All systems active'**
  String get ui7ca39490;

  /// No description provided for @ui77006e3e.
  ///
  /// In en, this message translates to:
  /// **'System configuration'**
  String get ui77006e3e;

  /// No description provided for @ui884edc85.
  ///
  /// In en, this message translates to:
  /// **'You are ready to send and receive files instantly.'**
  String get ui884edc85;

  /// No description provided for @ui72bb6e29.
  ///
  /// In en, this message translates to:
  /// **'Grant the required permissions below to enable nearby sharing.'**
  String get ui72bb6e29;

  /// No description provided for @ui917dae9.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1} configured'**
  String ui917dae9(String p0, String p1);

  /// No description provided for @ui7da450dc.
  ///
  /// In en, this message translates to:
  /// **'Choose how Zap routes your connection and configure custom STUN/TURN servers.'**
  String get ui7da450dc;

  /// No description provided for @uie352a53a.
  ///
  /// In en, this message translates to:
  /// **'Minimize to tray'**
  String get uie352a53a;

  /// No description provided for @uief198661.
  ///
  /// In en, this message translates to:
  /// **'Quit app'**
  String get uief198661;

  /// No description provided for @uib4bb78d9.
  ///
  /// In en, this message translates to:
  /// **'Choose avatar'**
  String get uib4bb78d9;

  /// No description provided for @ui6e3c0713.
  ///
  /// In en, this message translates to:
  /// **'Choose background color'**
  String get ui6e3c0713;

  /// No description provided for @uif9528907.
  ///
  /// In en, this message translates to:
  /// **'Control the system permission separately from the three alert categories below.'**
  String get uif9528907;

  /// No description provided for @ui97c1cc57.
  ///
  /// In en, this message translates to:
  /// **'System notifications are currently blocked, so these preferences will apply once permission is restored.'**
  String get ui97c1cc57;

  /// No description provided for @ui83fd046f.
  ///
  /// In en, this message translates to:
  /// **'Email search visibility'**
  String get ui83fd046f;

  /// No description provided for @ui1fc1a882.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get ui1fc1a882;

  /// No description provided for @ui4a4ae4ba.
  ///
  /// In en, this message translates to:
  /// **'Nobody is blocked right now.'**
  String get ui4a4ae4ba;

  /// No description provided for @uic2c76cb1.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get uic2c76cb1;

  /// No description provided for @ui138f40b0.
  ///
  /// In en, this message translates to:
  /// **'Browse files'**
  String get ui138f40b0;

  /// No description provided for @ui43efba47.
  ///
  /// In en, this message translates to:
  /// **'Choose photos, videos, documents, or archives'**
  String get ui43efba47;

  /// No description provided for @uif4acc73a.
  ///
  /// In en, this message translates to:
  /// **'Ready for target selection'**
  String get uif4acc73a;

  /// No description provided for @ui74a0ae7.
  ///
  /// In en, this message translates to:
  /// **'Build your send queue'**
  String get ui74a0ae7;

  /// No description provided for @uid7a29917.
  ///
  /// In en, this message translates to:
  /// **'{p0} files are missing a path. Remove or replace them before sending.'**
  String uid7a29917(String p0);

  /// No description provided for @ui13d0aec.
  ///
  /// In en, this message translates to:
  /// **'0 files · 0 KB'**
  String get ui13d0aec;

  /// No description provided for @uic4eeaa73.
  ///
  /// In en, this message translates to:
  /// **'{p0} ready | {p1}'**
  String uic4eeaa73(String p0, String p1);

  /// No description provided for @ui3bef723f.
  ///
  /// In en, this message translates to:
  /// **'No details available'**
  String get ui3bef723f;

  /// No description provided for @ui72a02209.
  ///
  /// In en, this message translates to:
  /// **'No media files found'**
  String get ui72a02209;

  /// No description provided for @ui927aaf9a.
  ///
  /// In en, this message translates to:
  /// **'Failed to play video'**
  String get ui927aaf9a;

  /// No description provided for @uibcade02b.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get uibcade02b;

  /// No description provided for @ui3826ddde.
  ///
  /// In en, this message translates to:
  /// **'{p0} selected'**
  String ui3826ddde(String p0);

  /// No description provided for @ui2124c3c5.
  ///
  /// In en, this message translates to:
  /// **'7-Day Volume'**
  String get ui2124c3c5;

  /// No description provided for @uidfa4f7c7.
  ///
  /// In en, this message translates to:
  /// **'Max: {p0}'**
  String uidfa4f7c7(String p0);

  /// No description provided for @uibba2a3f0.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get uibba2a3f0;

  /// No description provided for @uiade3b28d.
  ///
  /// In en, this message translates to:
  /// **'Delete file and history'**
  String get uiade3b28d;

  /// No description provided for @uiece34790.
  ///
  /// In en, this message translates to:
  /// **'{p0} • {p1} File'**
  String uiece34790(String p0, String p1);

  /// No description provided for @ui8300979f.
  ///
  /// In en, this message translates to:
  /// **'Batch summary'**
  String get ui8300979f;

  /// No description provided for @uiee83229e.
  ///
  /// In en, this message translates to:
  /// **'Transfer summary'**
  String get uiee83229e;

  /// No description provided for @uic5f11e28.
  ///
  /// In en, this message translates to:
  /// **'Transfer successful'**
  String get uic5f11e28;

  /// No description provided for @ui1b927d2.
  ///
  /// In en, this message translates to:
  /// **'Sent to:'**
  String get ui1b927d2;

  /// No description provided for @ui72ad2498.
  ///
  /// In en, this message translates to:
  /// **'Received from:'**
  String get ui72ad2498;

  /// No description provided for @uib4a5eeab.
  ///
  /// In en, this message translates to:
  /// **'Camera scanning unavailable'**
  String get uib4a5eeab;

  /// No description provided for @ui4bc33d06.
  ///
  /// In en, this message translates to:
  /// **'Enter the connection code shown on the other device to pair and send your files.'**
  String get ui4bc33d06;

  /// No description provided for @ui21350d43.
  ///
  /// In en, this message translates to:
  /// **'Connection established'**
  String get ui21350d43;

  /// No description provided for @uicba1427f.
  ///
  /// In en, this message translates to:
  /// **'Scanning connection QR…'**
  String get uicba1427f;

  /// No description provided for @uid781bc61.
  ///
  /// In en, this message translates to:
  /// **'Can\'t show your code yet'**
  String get uid781bc61;

  /// No description provided for @ui9391d555.
  ///
  /// In en, this message translates to:
  /// **'Finishing setup for this device. Try again in a moment.'**
  String get ui9391d555;

  /// No description provided for @ui90a7e9cd.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Zap so nearby devices can verify it\'s really you.'**
  String get ui90a7e9cd;

  /// No description provided for @ui7d564449.
  ///
  /// In en, this message translates to:
  /// **'Device: {p0}'**
  String ui7d564449(String p0);

  /// No description provided for @ui58007d04.
  ///
  /// In en, this message translates to:
  /// **'User: {p0}'**
  String ui58007d04(String p0);

  /// No description provided for @uifd349395.
  ///
  /// In en, this message translates to:
  /// **'No nearby devices are available right now'**
  String get uifd349395;

  /// No description provided for @ui5808e843.
  ///
  /// In en, this message translates to:
  /// **'Local nearby'**
  String get ui5808e843;

  /// No description provided for @ui5c29b1fb.
  ///
  /// In en, this message translates to:
  /// **'No friends found'**
  String get ui5c29b1fb;

  /// No description provided for @ui1cae4d3b.
  ///
  /// In en, this message translates to:
  /// **'Auto-accepted from {p0} — transfer starting'**
  String ui1cae4d3b(String p0);

  /// No description provided for @ui6199fa64.
  ///
  /// In en, this message translates to:
  /// **'Compare this code with {p0} before sending.'**
  String ui6199fa64(String p0);

  /// No description provided for @ui5455f616.
  ///
  /// In en, this message translates to:
  /// **'Ask {p0} to confirm this code before receiving files.'**
  String ui5455f616(String p0);

  /// No description provided for @ui4289de6b.
  ///
  /// In en, this message translates to:
  /// **'Stop {p0} now? Partial data will be removed and the transfer will not resume.'**
  String ui4289de6b(String p0);

  /// No description provided for @uif174705b.
  ///
  /// In en, this message translates to:
  /// **'Enable status bar updates'**
  String get uif174705b;

  /// No description provided for @ui1d350ed9.
  ///
  /// In en, this message translates to:
  /// **'See real-time file transfer progress directly in your status bar chip and ongoing notifications.'**
  String get ui1d350ed9;

  /// No description provided for @ui4da23db0.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipient, then files'**
  String get ui4da23db0;

  /// No description provided for @uib7833b1d.
  ///
  /// In en, this message translates to:
  /// **'Pick files first, then choose where to send them.'**
  String get uib7833b1d;

  /// No description provided for @ui5ba40b6c.
  ///
  /// In en, this message translates to:
  /// **'Choose how other devices should send files to this device.'**
  String get ui5ba40b6c;

  /// No description provided for @ui9a76fea7.
  ///
  /// In en, this message translates to:
  /// **'Active transfers'**
  String get ui9a76fea7;

  /// No description provided for @ui4e66f4c5.
  ///
  /// In en, this message translates to:
  /// **'No recipients available'**
  String get ui4e66f4c5;

  /// No description provided for @ui18f82bd3.
  ///
  /// In en, this message translates to:
  /// **'Connect both devices to the same Wi-Fi or hotspot and open Zap. Local mode will not use an internet fallback.'**
  String get ui18f82bd3;

  /// No description provided for @uid3ffc33f.
  ///
  /// In en, this message translates to:
  /// **'Connect both devices to the internet and open Zap. Add a friend or scan their QR code to connect.'**
  String get uid3ffc33f;

  /// No description provided for @ui76d1b7d7.
  ///
  /// In en, this message translates to:
  /// **'Open Zap on another device. Use the same Wi-Fi for a local connection, or add a friend to send over the internet.'**
  String get ui76d1b7d7;

  /// No description provided for @ui8fd4cc07.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get ui8fd4cc07;

  /// No description provided for @uia475d9f3.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get uia475d9f3;

  /// No description provided for @ui1b4eb2a.
  ///
  /// In en, this message translates to:
  /// **'Automatic (recommended)'**
  String get ui1b4eb2a;

  /// No description provided for @ui3e142d5e.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get ui3e142d5e;

  /// No description provided for @ui8e08e589.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get ui8e08e589;

  /// No description provided for @ui7e289577.
  ///
  /// In en, this message translates to:
  /// **'File {p0} of {p1}'**
  String ui7e289577(String p0, String p1);

  /// No description provided for @uide98eb3e.
  ///
  /// In en, this message translates to:
  /// **'This screen couldn\'t be shown:'**
  String get uide98eb3e;

  /// No description provided for @uif1c67ab1.
  ///
  /// In en, this message translates to:
  /// **'Save to'**
  String get uif1c67ab1;

  /// No description provided for @uief87c8fb.
  ///
  /// In en, this message translates to:
  /// **'If a file already exists'**
  String get uief87c8fb;

  /// No description provided for @uic6e4fcbf.
  ///
  /// In en, this message translates to:
  /// **'Future requests will use your saved folder and duplicate policy.'**
  String get uic6e4fcbf;

  /// No description provided for @ui3f51462b.
  ///
  /// In en, this message translates to:
  /// **'Selected size: {p0}'**
  String ui3f51462b(String p0);

  /// No description provided for @ui823681e8.
  ///
  /// In en, this message translates to:
  /// **'Files to receive'**
  String get ui823681e8;

  /// No description provided for @uie7855fa0.
  ///
  /// In en, this message translates to:
  /// **'{p0}/{p1} selected'**
  String uie7855fa0(String p0, String p1);

  /// No description provided for @uic75b62f6.
  ///
  /// In en, this message translates to:
  /// **'{p0} files · {p1}'**
  String uic75b62f6(String p0, String p1);

  /// No description provided for @ui52f50eae.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get ui52f50eae;

  /// No description provided for @ui6de87ae9.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get ui6de87ae9;

  /// No description provided for @ui82fa0d53.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get ui82fa0d53;

  /// No description provided for @ui7a8c7df8.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ui7a8c7df8;

  /// No description provided for @uidad409a.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get uidad409a;

  /// No description provided for @ui1b9ae0bb.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get ui1b9ae0bb;

  /// No description provided for @ui6afed25.
  ///
  /// In en, this message translates to:
  /// **'Warm parchment light theme'**
  String get ui6afed25;

  /// No description provided for @ui55e3ba2f.
  ///
  /// In en, this message translates to:
  /// **'Deep charcoal dark theme'**
  String get ui55e3ba2f;

  /// No description provided for @uif6fe6860.
  ///
  /// In en, this message translates to:
  /// **'Pure OLED black'**
  String get uif6fe6860;

  /// No description provided for @ui6a4179d8.
  ///
  /// In en, this message translates to:
  /// **'No extra permission needed'**
  String get ui6a4179d8;

  /// No description provided for @ui3966b4e5.
  ///
  /// In en, this message translates to:
  /// **'This device can show Zap alerts without a separate notification prompt.'**
  String get ui3966b4e5;

  /// No description provided for @ui59a6ebea.
  ///
  /// In en, this message translates to:
  /// **'Notifications are on'**
  String get ui59a6ebea;

  /// No description provided for @uiab0ffc47.
  ///
  /// In en, this message translates to:
  /// **'Transfer alerts are enabled for this device.'**
  String get uiab0ffc47;

  /// No description provided for @uibdb15edc.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get uibdb15edc;

  /// No description provided for @ui81aead6b.
  ///
  /// In en, this message translates to:
  /// **'Turn them on to receive transfer requests and progress alerts.'**
  String get ui81aead6b;

  /// No description provided for @ui3fe0ca70.
  ///
  /// In en, this message translates to:
  /// **'Blocked in system settings'**
  String get ui3fe0ca70;

  /// No description provided for @uiea76c8ab.
  ///
  /// In en, this message translates to:
  /// **'Open system settings to enable notifications again.'**
  String get uiea76c8ab;

  /// No description provided for @ui79d04770.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get ui79d04770;

  /// No description provided for @ui4e4885ac.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get ui4e4885ac;

  /// No description provided for @ui5353e207.
  ///
  /// In en, this message translates to:
  /// **'Zap transfer'**
  String get ui5353e207;

  /// No description provided for @uid48ce16f.
  ///
  /// In en, this message translates to:
  /// **'Preparing to receive…'**
  String get uid48ce16f;

  /// No description provided for @uid6a53243.
  ///
  /// In en, this message translates to:
  /// **'Action needed on this device'**
  String get uid6a53243;

  /// No description provided for @ui67dde974.
  ///
  /// In en, this message translates to:
  /// **'Incoming request'**
  String get ui67dde974;

  /// No description provided for @ui444dd63a.
  ///
  /// In en, this message translates to:
  /// **'Preparing to send'**
  String get ui444dd63a;

  /// No description provided for @ui349f4172.
  ///
  /// In en, this message translates to:
  /// **'Outgoing transfer'**
  String get ui349f4172;

  /// No description provided for @uie6cbf045.
  ///
  /// In en, this message translates to:
  /// **'Connecting to sender'**
  String get uie6cbf045;

  /// No description provided for @ui980aa8d3.
  ///
  /// In en, this message translates to:
  /// **'Connecting to recipient'**
  String get ui980aa8d3;

  /// No description provided for @ui1c282c33.
  ///
  /// In en, this message translates to:
  /// **'Accepted. Waiting for sender'**
  String get ui1c282c33;

  /// No description provided for @ui92a54e06.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get ui92a54e06;

  /// No description provided for @ui38be57e4.
  ///
  /// In en, this message translates to:
  /// **'Receiving on this device'**
  String get ui38be57e4;

  /// No description provided for @ui5d93a339.
  ///
  /// In en, this message translates to:
  /// **'Sending to recipient'**
  String get ui5d93a339;

  /// No description provided for @ui6e0a640c.
  ///
  /// In en, this message translates to:
  /// **'Resuming receive'**
  String get ui6e0a640c;

  /// No description provided for @uif4f6d601.
  ///
  /// In en, this message translates to:
  /// **'Resuming send'**
  String get uif4f6d601;

  /// No description provided for @uid285f18e.
  ///
  /// In en, this message translates to:
  /// **'Saving to this device'**
  String get uid285f18e;

  /// No description provided for @uia613a292.
  ///
  /// In en, this message translates to:
  /// **'Waiting for recipient save confirmation'**
  String get uia613a292;

  /// No description provided for @ui652ef2f5.
  ///
  /// In en, this message translates to:
  /// **'Finalizing receive'**
  String get ui652ef2f5;

  /// No description provided for @ui4a9494b6.
  ///
  /// In en, this message translates to:
  /// **'Finalizing send'**
  String get ui4a9494b6;

  /// No description provided for @ui699ef19.
  ///
  /// In en, this message translates to:
  /// **'Transfer complete'**
  String get ui699ef19;

  /// No description provided for @ui36df4431.
  ///
  /// In en, this message translates to:
  /// **'Existing file kept on this device'**
  String get ui36df4431;

  /// No description provided for @ui3bd2fc46.
  ///
  /// In en, this message translates to:
  /// **'Recipient kept the existing file'**
  String get ui3bd2fc46;

  /// No description provided for @uia5d944ca.
  ///
  /// In en, this message translates to:
  /// **'Transfer skipped'**
  String get uia5d944ca;

  /// No description provided for @uia16b60bf.
  ///
  /// In en, this message translates to:
  /// **'Could not save on this device'**
  String get uia16b60bf;

  /// No description provided for @ui1cd10190.
  ///
  /// In en, this message translates to:
  /// **'Recipient could not save the file'**
  String get ui1cd10190;

  /// No description provided for @ui5290260f.
  ///
  /// In en, this message translates to:
  /// **'Transfer stopped'**
  String get ui5290260f;

  /// No description provided for @uid95075eb.
  ///
  /// In en, this message translates to:
  /// **'Transfer update'**
  String get uid95075eb;

  /// No description provided for @ui9e437c74.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get ui9e437c74;

  /// No description provided for @ui86e0e3ee.
  ///
  /// In en, this message translates to:
  /// **'Finishing'**
  String get ui86e0e3ee;

  /// No description provided for @uiSidebarExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get uiSidebarExpand;

  /// No description provided for @uiSidebarCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get uiSidebarCollapse;

  /// No description provided for @uiManageSavedDevice.
  ///
  /// In en, this message translates to:
  /// **'Manage saved device'**
  String get uiManageSavedDevice;

  /// No description provided for @uiRemoveSavedDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove saved device'**
  String get uiRemoveSavedDevice;

  /// No description provided for @uiQueuePosition.
  ///
  /// In en, this message translates to:
  /// **'Queue #{p0}'**
  String uiQueuePosition(String p0);

  /// No description provided for @uiaf34335c.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get uiaf34335c;

  /// No description provided for @ui62fda38d.
  ///
  /// In en, this message translates to:
  /// **'How it connects'**
  String get ui62fda38d;

  /// No description provided for @ui4b91d34b.
  ///
  /// In en, this message translates to:
  /// **'Use internet instead'**
  String get ui4b91d34b;

  /// No description provided for @uic5f1f3fb.
  ///
  /// In en, this message translates to:
  /// **'Nearby when possible, otherwise over the internet.'**
  String get uic5f1f3fb;

  /// No description provided for @ui982b5338.
  ///
  /// In en, this message translates to:
  /// **'Same Wi-Fi or hotspot only. No internet needed.'**
  String get ui982b5338;

  /// No description provided for @ui1b5b590f.
  ///
  /// In en, this message translates to:
  /// **'Works anywhere both devices are online.'**
  String get ui1b5b590f;

  /// No description provided for @uie99bd022.
  ///
  /// In en, this message translates to:
  /// **'Looking for devices…'**
  String get uie99bd022;

  /// No description provided for @uie3f24339.
  ///
  /// In en, this message translates to:
  /// **'Open Zap on your other device, or add a friend.'**
  String get uie3f24339;

  /// No description provided for @uife31b3f8.
  ///
  /// In en, this message translates to:
  /// **'Open Zap on a device on the same Wi-Fi or hotspot.'**
  String get uife31b3f8;

  /// No description provided for @ui13820c38.
  ///
  /// In en, this message translates to:
  /// **'Add a friend or scan their QR code to connect.'**
  String get ui13820c38;

  /// No description provided for @uifd8a0849.
  ///
  /// In en, this message translates to:
  /// **'Anything you send or receive shows up here.'**
  String get uifd8a0849;

  /// No description provided for @uif61870e7.
  ///
  /// In en, this message translates to:
  /// **'{p0} transfers in progress'**
  String uif61870e7(String p0);

  /// No description provided for @ui502b7d7a.
  ///
  /// In en, this message translates to:
  /// **'Keep Zap open until this finishes'**
  String get ui502b7d7a;

  /// No description provided for @ui1aed6aaa.
  ///
  /// In en, this message translates to:
  /// **'iOS pauses transfers about 30 seconds after you leave the app.'**
  String get ui1aed6aaa;

  /// No description provided for @ui5d0f1e01.
  ///
  /// In en, this message translates to:
  /// **'Drop files to send'**
  String get ui5d0f1e01;

  /// No description provided for @ui32d7a557.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get ui32d7a557;

  /// No description provided for @uif050c067.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get uif050c067;

  /// No description provided for @uid29421ef.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get uid29421ef;

  /// No description provided for @uic7dd223e.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search or filters.'**
  String get uic7dd223e;

  /// No description provided for @ui240d53c9.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get ui240d53c9;

  /// No description provided for @ui4c107cc7.
  ///
  /// In en, this message translates to:
  /// **'Searching older transfers…'**
  String get ui4c107cc7;

  /// No description provided for @uie7c0775e.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get uie7c0775e;

  /// No description provided for @ui93ae68c7.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get ui93ae68c7;

  /// No description provided for @uif0a1b2c3.
  ///
  /// In en, this message translates to:
  /// **'Select folder to share'**
  String get uif0a1b2c3;

  /// No description provided for @ui3c9d5e71.
  ///
  /// In en, this message translates to:
  /// **'Skipped {p0} unreadable item(s)'**
  String ui3c9d5e71(String p0);

  /// No description provided for @ui7a2e4b90.
  ///
  /// In en, this message translates to:
  /// **'Scanning folder… {p0} files'**
  String ui7a2e4b90(String p0);

  /// No description provided for @uid4e6f803.
  ///
  /// In en, this message translates to:
  /// **'Share with your devices and friends over the internet.'**
  String get uid4e6f803;

  /// No description provided for @uiSenderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sender cancelled'**
  String get uiSenderCancelled;

  /// No description provided for @uiChooseReceiveFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose where to save received files'**
  String get uiChooseReceiveFolder;

  /// No description provided for @uiVerifyEmailPending.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet. Open the link in the email we sent, then check again. It can take a minute, so check your spam folder too.'**
  String get uiVerifyEmailPending;

  /// No description provided for @uiVerifyEmailWrongAddress.
  ///
  /// In en, this message translates to:
  /// **'Wrong address?'**
  String get uiVerifyEmailWrongAddress;

  /// No description provided for @uiVerifyEmailUseDifferent.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get uiVerifyEmailUseDifferent;

  /// No description provided for @uiTransferSendingNow.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get uiTransferSendingNow;

  /// No description provided for @uiTransferReceivingNow.
  ///
  /// In en, this message translates to:
  /// **'Receiving…'**
  String get uiTransferReceivingNow;

  /// No description provided for @uiTransferSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get uiTransferSending;

  /// No description provided for @uiTransferReceiving.
  ///
  /// In en, this message translates to:
  /// **'Receiving'**
  String get uiTransferReceiving;

  /// No description provided for @uiTransferTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'About {p0} left'**
  String uiTransferTimeLeft(String p0);

  /// No description provided for @uiTransferToTarget.
  ///
  /// In en, this message translates to:
  /// **'To {p0}'**
  String uiTransferToTarget(String p0);

  /// No description provided for @uiTransferFromTarget.
  ///
  /// In en, this message translates to:
  /// **'From {p0}'**
  String uiTransferFromTarget(String p0);

  /// No description provided for @uiTransferWaitingForSender.
  ///
  /// In en, this message translates to:
  /// **'Waiting for sender'**
  String get uiTransferWaitingForSender;

  /// No description provided for @uiTransferWaitingForNamed.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {p0} to send'**
  String uiTransferWaitingForNamed(String p0);

  /// No description provided for @uiTransferFailedSendHint.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped before this file finished. You can send it again from History.'**
  String get uiTransferFailedSendHint;

  /// No description provided for @uiTransferFailedReceiveHint.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped before this file finished. Ask the sender to send it again.'**
  String get uiTransferFailedReceiveHint;

  /// No description provided for @uiTargetNearbyDevice.
  ///
  /// In en, this message translates to:
  /// **'Nearby device'**
  String get uiTargetNearbyDevice;

  /// No description provided for @uiTargetOnYourNetwork.
  ///
  /// In en, this message translates to:
  /// **'On your network'**
  String get uiTargetOnYourNetwork;

  /// No description provided for @uiTargetCloseBy.
  ///
  /// In en, this message translates to:
  /// **'Close by'**
  String get uiTargetCloseBy;

  /// No description provided for @uiTargetOpenZapOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Open Zap on this device'**
  String get uiTargetOpenZapOnDevice;

  /// No description provided for @uiTargetOnYourWifi.
  ///
  /// In en, this message translates to:
  /// **'On your Wi-Fi'**
  String get uiTargetOnYourWifi;

  /// No description provided for @uiTargetNotFoundNearby.
  ///
  /// In en, this message translates to:
  /// **'Not found nearby yet'**
  String get uiTargetNotFoundNearby;

  /// No description provided for @uiTargetOverInternet.
  ///
  /// In en, this message translates to:
  /// **'Over the internet'**
  String get uiTargetOverInternet;

  /// No description provided for @uiTargetOfflineRequest.
  ///
  /// In en, this message translates to:
  /// **'Offline · they\'ll get a request'**
  String get uiTargetOfflineRequest;

  /// No description provided for @uiTargetFriendFallback.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get uiTargetFriendFallback;

  /// No description provided for @uiTargetRoleMyDevice.
  ///
  /// In en, this message translates to:
  /// **'My device'**
  String get uiTargetRoleMyDevice;

  /// No description provided for @uiTargetAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get uiTargetAvailable;

  /// No description provided for @uiModeAutoSummary.
  ///
  /// In en, this message translates to:
  /// **'Connects automatically: nearby when possible, otherwise over the internet.'**
  String get uiModeAutoSummary;

  /// No description provided for @uiHotspotHelpLink.
  ///
  /// In en, this message translates to:
  /// **'No Wi-Fi? Use a hotspot'**
  String get uiHotspotHelpLink;

  /// No description provided for @uiHotspotHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Share without Wi-Fi'**
  String get uiHotspotHelpTitle;

  /// No description provided for @uiHotspotHelpIntro.
  ///
  /// In en, this message translates to:
  /// **'One phone\'s hotspot can be the network. Zap then sends straight between the two devices.'**
  String get uiHotspotHelpIntro;

  /// No description provided for @uiHotspotStepTurnOn.
  ///
  /// In en, this message translates to:
  /// **'On one phone, turn on its mobile hotspot in Settings.'**
  String get uiHotspotStepTurnOn;

  /// No description provided for @uiHotspotStepJoin.
  ///
  /// In en, this message translates to:
  /// **'On the other device, join that hotspot\'s Wi-Fi network.'**
  String get uiHotspotStepJoin;

  /// No description provided for @uiHotspotStepOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Zap on both. The other device appears under Nearby.'**
  String get uiHotspotStepOpen;

  /// No description provided for @uiHotspotHelpNoData.
  ///
  /// In en, this message translates to:
  /// **'Files sent this way do not use mobile data.'**
  String get uiHotspotHelpNoData;

  /// No description provided for @uiHotspotHelpDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get uiHotspotHelpDone;

  /// No description provided for @uiPickerNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No one matches \"{p0}\"'**
  String uiPickerNoMatches(String p0);

  /// No description provided for @uiFileCountOne.
  ///
  /// In en, this message translates to:
  /// **'1 file'**
  String get uiFileCountOne;

  /// No description provided for @uiFileCountMany.
  ///
  /// In en, this message translates to:
  /// **'{p0} files'**
  String uiFileCountMany(String p0);

  /// No description provided for @uiFilesQueuedOne.
  ///
  /// In en, this message translates to:
  /// **'1 file queued for {p0}.'**
  String uiFilesQueuedOne(String p0);

  /// No description provided for @uiFilesAddedOne.
  ///
  /// In en, this message translates to:
  /// **'1 file added from {p0}.'**
  String uiFilesAddedOne(String p0);

  /// No description provided for @uiDuplicatesSkippedOne.
  ///
  /// In en, this message translates to:
  /// **'1 duplicate file skipped'**
  String get uiDuplicatesSkippedOne;

  /// No description provided for @uiMissingPathOne.
  ///
  /// In en, this message translates to:
  /// **'1 file is missing a path. Remove or replace it before sending.'**
  String get uiMissingPathOne;

  /// No description provided for @uiPickerNoOneYet.
  ///
  /// In en, this message translates to:
  /// **'No one to send to yet'**
  String get uiPickerNoOneYet;

  /// No description provided for @uiSelectionDirectPicks.
  ///
  /// In en, this message translates to:
  /// **'Picked files'**
  String get uiSelectionDirectPicks;

  /// No description provided for @uiSelectionRootFolder.
  ///
  /// In en, this message translates to:
  /// **'Top folder'**
  String get uiSelectionRootFolder;

  /// No description provided for @uiCancelAll.
  ///
  /// In en, this message translates to:
  /// **'Cancel all'**
  String get uiCancelAll;

  /// No description provided for @uiCancelAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel all transfers?'**
  String get uiCancelAllTitle;

  /// No description provided for @uiCancelAllBody.
  ///
  /// In en, this message translates to:
  /// **'{p0} running transfers will stop.'**
  String uiCancelAllBody(String p0);

  /// No description provided for @uiTransferBytesOf.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1}'**
  String uiTransferBytesOf(String p0, String p1);

  /// No description provided for @uiFriendInternetLimitNote.
  ///
  /// In en, this message translates to:
  /// **'Friends can receive up to {p0} per send over the internet. Your own devices can take more.'**
  String uiFriendInternetLimitNote(String p0);

  /// No description provided for @uiDropToAddFiles.
  ///
  /// In en, this message translates to:
  /// **'Drop to add files'**
  String get uiDropToAddFiles;

  /// No description provided for @uiBrowseOrDropFiles.
  ///
  /// In en, this message translates to:
  /// **'Drop files here, or choose photos, videos, documents, or archives'**
  String get uiBrowseOrDropFiles;

  /// No description provided for @uiUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get uiUndo;

  /// No description provided for @uiSelectionClearedOne.
  ///
  /// In en, this message translates to:
  /// **'Removed 1 file from your selection'**
  String get uiSelectionClearedOne;

  /// No description provided for @uiSelectionClearedMany.
  ///
  /// In en, this message translates to:
  /// **'Removed {p0} files from your selection'**
  String uiSelectionClearedMany(String p0);

  /// No description provided for @uiDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{p0} s'**
  String uiDurationSeconds(String p0);

  /// No description provided for @uiDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{p0} min'**
  String uiDurationMinutes(String p0);

  /// No description provided for @uiDurationHours.
  ///
  /// In en, this message translates to:
  /// **'{p0} h'**
  String uiDurationHours(String p0);

  /// No description provided for @uiNavItemWithCount.
  ///
  /// In en, this message translates to:
  /// **'{p0}, {p1} new'**
  String uiNavItemWithCount(String p0, String p1);

  /// No description provided for @uiSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get uiSignOut;

  /// No description provided for @uiHandleRules.
  ///
  /// In en, this message translates to:
  /// **'Usernames can only contain letters, numbers, and underscores (3-20 chars)'**
  String get uiHandleRules;

  /// No description provided for @uiHandleAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get uiHandleAvailable;

  /// No description provided for @uiHandleTaken.
  ///
  /// In en, this message translates to:
  /// **'That handle is taken'**
  String get uiHandleTaken;

  /// No description provided for @uiHandleCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check availability. Try again.'**
  String get uiHandleCheckFailed;

  /// No description provided for @uiRestartApp.
  ///
  /// In en, this message translates to:
  /// **'Restart app'**
  String get uiRestartApp;

  /// No description provided for @uiZapUser.
  ///
  /// In en, this message translates to:
  /// **'Zap user'**
  String get uiZapUser;

  /// No description provided for @uiSetupFilesReady.
  ///
  /// In en, this message translates to:
  /// **'File picker is ready to use.'**
  String get uiSetupFilesReady;

  /// No description provided for @uiSetupNoSetupNeeded.
  ///
  /// In en, this message translates to:
  /// **'No setup needed'**
  String get uiSetupNoSetupNeeded;

  /// No description provided for @uiSetupCameraWeb.
  ///
  /// In en, this message translates to:
  /// **'Your browser asks for camera access when you scan.'**
  String get uiSetupCameraWeb;

  /// No description provided for @uiSetupCameraReady.
  ///
  /// In en, this message translates to:
  /// **'Looking official already!'**
  String get uiSetupCameraReady;

  /// No description provided for @uiSetupNearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby sharing'**
  String get uiSetupNearbyTitle;

  /// No description provided for @uiSetupNearbyReady.
  ///
  /// In en, this message translates to:
  /// **'Zap can find phones around you.'**
  String get uiSetupNearbyReady;

  /// No description provided for @uiSetupNotificationsReady.
  ///
  /// In en, this message translates to:
  /// **'Transfer alerts enabled!'**
  String get uiSetupNotificationsReady;

  /// No description provided for @uiSetupTimeSeconds.
  ///
  /// In en, this message translates to:
  /// **'~ {p0} sec'**
  String uiSetupTimeSeconds(String p0);

  /// No description provided for @uiChecklistAllActive.
  ///
  /// In en, this message translates to:
  /// **'All systems active!'**
  String get uiChecklistAllActive;

  /// No description provided for @uiChecklistHalfway.
  ///
  /// In en, this message translates to:
  /// **'More than halfway there!'**
  String get uiChecklistHalfway;

  /// No description provided for @uiChecklistGreatStart.
  ///
  /// In en, this message translates to:
  /// **'Great start! Keep going.'**
  String get uiChecklistGreatStart;

  /// No description provided for @uiChecklistAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'Already done'**
  String get uiChecklistAlreadyDone;

  /// No description provided for @uiSaveFolderIos.
  ///
  /// In en, this message translates to:
  /// **'Saving to the app documents folder (managed by iOS)'**
  String get uiSaveFolderIos;

  /// No description provided for @uiSaveFolderAndroid.
  ///
  /// In en, this message translates to:
  /// **'Saving to Downloads/Zap (managed by Android)'**
  String get uiSaveFolderAndroid;

  /// No description provided for @uiChooseDefaultReceiveFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose default receive folder'**
  String get uiChooseDefaultReceiveFolder;

  /// No description provided for @uiSaveFolderWeb.
  ///
  /// In en, this message translates to:
  /// **'Downloads are saved by your browser.'**
  String get uiSaveFolderWeb;

  /// No description provided for @uiAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Help us improve the product'**
  String get uiAnalyticsTitle;

  /// No description provided for @uiAnalyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share anonymous connection and performance data'**
  String get uiAnalyticsSubtitle;

  /// No description provided for @uiUpdatePreferenceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save update preference. Please try again.'**
  String get uiUpdatePreferenceSaveFailed;

  /// No description provided for @uiDiscoveryOn.
  ///
  /// In en, this message translates to:
  /// **'People can now find you by username'**
  String get uiDiscoveryOn;

  /// No description provided for @uiDiscoveryOff.
  ///
  /// In en, this message translates to:
  /// **'Username discovery turned off'**
  String get uiDiscoveryOff;

  /// No description provided for @uiVisibilityUpdated.
  ///
  /// In en, this message translates to:
  /// **'Visibility updated'**
  String get uiVisibilityUpdated;

  /// No description provided for @uiFriendRequestsOn.
  ///
  /// In en, this message translates to:
  /// **'Friend requests turned on'**
  String get uiFriendRequestsOn;

  /// No description provided for @uiFriendRequestsOff.
  ///
  /// In en, this message translates to:
  /// **'Friend requests turned off'**
  String get uiFriendRequestsOff;

  /// No description provided for @uiPresenceOnline.
  ///
  /// In en, this message translates to:
  /// **'You appear online to friends'**
  String get uiPresenceOnline;

  /// No description provided for @uiPresenceOffline.
  ///
  /// In en, this message translates to:
  /// **'You now appear offline'**
  String get uiPresenceOffline;

  /// No description provided for @uiTurnOnNotifications.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get uiTurnOnNotifications;

  /// No description provided for @uiOpenSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'Open system settings'**
  String get uiOpenSystemSettings;

  /// No description provided for @uiNoDevicesFound.
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get uiNoDevicesFound;

  /// No description provided for @uiFriendRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get uiFriendRequestSent;

  /// No description provided for @uiFriendRequestReceived.
  ///
  /// In en, this message translates to:
  /// **'Request received'**
  String get uiFriendRequestReceived;

  /// No description provided for @uiNoPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get uiNoPendingRequests;

  /// No description provided for @uiNoPendingRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'New requests will show up here.'**
  String get uiNoPendingRequestsBody;

  /// No description provided for @uiAddFirstFriend.
  ///
  /// In en, this message translates to:
  /// **'Add your first friend'**
  String get uiAddFirstFriend;

  /// No description provided for @uiAddFirstFriendBody.
  ///
  /// In en, this message translates to:
  /// **'Share files over the internet with people you trust.'**
  String get uiAddFirstFriendBody;

  /// No description provided for @uiIncomingRequestFrom.
  ///
  /// In en, this message translates to:
  /// **'Incoming request • {p0}'**
  String uiIncomingRequestFrom(String p0);

  /// No description provided for @uiRemoveSavedDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove saved device?'**
  String get uiRemoveSavedDeviceTitle;

  /// No description provided for @uiRemoveSavedDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'Remove “{p0}” from your device list? It will appear again if you open Zap on that device.\n\nLast active: {p1}'**
  String uiRemoveSavedDeviceBody(String p0, String p1);

  /// No description provided for @uiSavedDeviceRemoved.
  ///
  /// In en, this message translates to:
  /// **'Saved device removed'**
  String get uiSavedDeviceRemoved;

  /// No description provided for @uiRemoveDeviceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove device. Please try again.'**
  String get uiRemoveDeviceFailed;

  /// No description provided for @uiSentToPeer.
  ///
  /// In en, this message translates to:
  /// **'Sent to {p0}'**
  String uiSentToPeer(String p0);

  /// No description provided for @uiReceivedFromPeer.
  ///
  /// In en, this message translates to:
  /// **'Received from {p0}'**
  String uiReceivedFromPeer(String p0);

  /// No description provided for @uiDismissPreview.
  ///
  /// In en, this message translates to:
  /// **'Dismiss preview'**
  String get uiDismissPreview;

  /// No description provided for @uiCategoryMusicAudio.
  ///
  /// In en, this message translates to:
  /// **'Music & Audio'**
  String get uiCategoryMusicAudio;

  /// No description provided for @uiCategoryDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get uiCategoryDocuments;

  /// No description provided for @uiCategoryArchives.
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get uiCategoryArchives;

  /// No description provided for @uiTransferWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'Transfer was cancelled.'**
  String get uiTransferWasCancelled;

  /// No description provided for @uiTransferFailedToComplete.
  ///
  /// In en, this message translates to:
  /// **'Transfer failed to complete.'**
  String get uiTransferFailedToComplete;

  /// No description provided for @uiInvalidQrCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR code'**
  String get uiInvalidQrCode;

  /// No description provided for @uiFileSendFailed.
  ///
  /// In en, this message translates to:
  /// **'File send failed'**
  String get uiFileSendFailed;

  /// No description provided for @uiNoNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get uiNoNotificationsYet;

  /// No description provided for @uiNoNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Transfer updates and friend requests will appear here.'**
  String get uiNoNotificationsBody;

  /// No description provided for @uiAlertSettingOn.
  ///
  /// In en, this message translates to:
  /// **'{p0} on'**
  String uiAlertSettingOn(String p0);

  /// No description provided for @uiAlertSettingOff.
  ///
  /// In en, this message translates to:
  /// **'{p0} off'**
  String uiAlertSettingOff(String p0);

  /// No description provided for @uiGreetingAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Hey there'**
  String get uiGreetingAnonymous;

  /// No description provided for @uiGreetingNamed.
  ///
  /// In en, this message translates to:
  /// **'Hey, {p0}'**
  String uiGreetingNamed(String p0);

  /// No description provided for @uiKeychainError.
  ///
  /// In en, this message translates to:
  /// **'Zap could not access secure Keychain storage. Install the latest Mac build and approve macOS Keychain access if prompted.'**
  String get uiKeychainError;

  /// No description provided for @uiDesktopUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'App updates'**
  String get uiDesktopUpdateTitle;

  /// No description provided for @uiDesktopUpdatePreference.
  ///
  /// In en, this message translates to:
  /// **'Update preference'**
  String get uiDesktopUpdatePreference;

  /// No description provided for @uiDesktopUpdateManual.
  ///
  /// In en, this message translates to:
  /// **'Manual checks only'**
  String get uiDesktopUpdateManual;

  /// No description provided for @uiDesktopUpdateNotify.
  ///
  /// In en, this message translates to:
  /// **'Notify me at startup'**
  String get uiDesktopUpdateNotify;

  /// No description provided for @uiDesktopUpdateAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Install automatically at startup'**
  String get uiDesktopUpdateAutomatic;

  /// No description provided for @uiDesktopUpdateCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get uiDesktopUpdateCheck;

  /// No description provided for @uiDesktopUpdateInstall.
  ///
  /// In en, this message translates to:
  /// **'Install and restart'**
  String get uiDesktopUpdateInstall;

  /// No description provided for @uiDesktopUpdateCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel pending update'**
  String get uiDesktopUpdateCancel;

  /// No description provided for @uiDesktopUpdateDescription.
  ///
  /// In en, this message translates to:
  /// **'Startup checks repeat every 6 hours while Zap is running. Updates wait for active transfers to finish.'**
  String get uiDesktopUpdateDescription;

  /// No description provided for @uiDesktopUpdateManualDescription.
  ///
  /// In en, this message translates to:
  /// **'Zap checks only when you choose Check for updates. Installation waits for active transfers to finish.'**
  String get uiDesktopUpdateManualDescription;

  /// No description provided for @uiDesktopUpdateUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'Updates are unavailable in this build. Install an official release.'**
  String get uiDesktopUpdateUnconfigured;

  /// No description provided for @uiDesktopUpdateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'A Zap update is available'**
  String get uiDesktopUpdateAvailableTitle;

  /// No description provided for @uiDesktopUpdateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'Zap {p0} is ready. Open Settings → App updates to install.'**
  String uiDesktopUpdateAvailableBody(String p0);

  /// No description provided for @uiDesktopUpdateIdle.
  ///
  /// In en, this message translates to:
  /// **'Check when you are ready.'**
  String get uiDesktopUpdateIdle;

  /// No description provided for @uiDesktopUpdateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get uiDesktopUpdateChecking;

  /// No description provided for @uiDesktopUpdateCurrent.
  ///
  /// In en, this message translates to:
  /// **'You have the latest version.'**
  String get uiDesktopUpdateCurrent;

  /// No description provided for @uiDesktopUpdateVersionAvailable.
  ///
  /// In en, this message translates to:
  /// **'Version {p0} is available.'**
  String uiDesktopUpdateVersionAvailable(String p0);

  /// No description provided for @uiDesktopUpdateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update… {p0}%'**
  String uiDesktopUpdateDownloading(String p0);

  /// No description provided for @uiDesktopUpdateWaiting.
  ///
  /// In en, this message translates to:
  /// **'Update downloaded. Waiting for transfers to finish before restarting.'**
  String get uiDesktopUpdateWaiting;

  /// No description provided for @uiDesktopUpdateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing update. Zap will reopen…'**
  String get uiDesktopUpdateInstalling;

  /// No description provided for @uiDesktopUpdateReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Move Zap to a writable Applications folder, then try the update again.'**
  String get uiDesktopUpdateReadOnly;

  /// No description provided for @uiDesktopUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'The update could not be completed. Check your connection and try again.'**
  String get uiDesktopUpdateFailed;

  /// No description provided for @uiChecklistGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get you set up!'**
  String get uiChecklistGetStarted;

  /// No description provided for @uiThemeMatchDevice.
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get uiThemeMatchDevice;

  /// No description provided for @uiThemeMatchDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Light or dark, following your device'**
  String get uiThemeMatchDeviceHint;

  /// No description provided for @uiLanguageMatchDevice.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get uiLanguageMatchDevice;

  /// No description provided for @uiRiskyFilesWarning.
  ///
  /// In en, this message translates to:
  /// **'Some files can run code on your device (for example .apk or .exe). Only accept them if you trust the sender.'**
  String get uiRiskyFilesWarning;

  /// No description provided for @uiTransferFromSender.
  ///
  /// In en, this message translates to:
  /// **'From {p0}'**
  String uiTransferFromSender(String p0);

  /// No description provided for @uiAlwaysAcceptFrom.
  ///
  /// In en, this message translates to:
  /// **'Always accept from {p0}'**
  String uiAlwaysAcceptFrom(String p0);

  /// No description provided for @uiSomeone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get uiSomeone;

  /// No description provided for @uiThisFriend.
  ///
  /// In en, this message translates to:
  /// **'this friend'**
  String get uiThisFriend;

  /// No description provided for @uiDeclineFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t decline the request'**
  String get uiDeclineFailed;

  /// No description provided for @uiShareUsageDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Share usage data?'**
  String get uiShareUsageDataTitle;

  /// No description provided for @uiShareUsageDataBody.
  ///
  /// In en, this message translates to:
  /// **'Anonymous crash reports and usage stats help us fix bugs. Your files are never included. You can change this anytime in Settings.'**
  String get uiShareUsageDataBody;

  /// No description provided for @uiNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get uiNotNow;

  /// No description provided for @uiAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get uiAllow;

  /// No description provided for @uiOpenWithDefaultApp.
  ///
  /// In en, this message translates to:
  /// **'Open with the default app'**
  String get uiOpenWithDefaultApp;

  /// No description provided for @uiSendWithAnotherApp.
  ///
  /// In en, this message translates to:
  /// **'Send with another app'**
  String get uiSendWithAnotherApp;

  /// No description provided for @uiSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get uiSendRequest;

  /// No description provided for @uiResendMessageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied. Paste it to the sender.'**
  String get uiResendMessageCopied;

  /// No description provided for @uiCopyResendRequest.
  ///
  /// In en, this message translates to:
  /// **'Copy resend request'**
  String get uiCopyResendRequest;

  /// No description provided for @uiResendRequestNamed.
  ///
  /// In en, this message translates to:
  /// **'{p0}, \"{p1}\" did not finish arriving on my side. Could you send it again? Zap continues from where it stopped.'**
  String uiResendRequestNamed(String p0, String p1);

  /// No description provided for @uiResendRequestUnnamed.
  ///
  /// In en, this message translates to:
  /// **'\"{p0}\" did not finish arriving on my side. Could you send it again? Zap continues from where it stopped.'**
  String uiResendRequestUnnamed(String p0);

  /// No description provided for @uiAskNameToSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask {p0} to send it again.'**
  String uiAskNameToSendAgain(String p0);

  /// No description provided for @uiConnectionDroppedBeforeFinish.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped before this file finished.'**
  String get uiConnectionDroppedBeforeFinish;

  /// No description provided for @uiStalled.
  ///
  /// In en, this message translates to:
  /// **'Stalled'**
  String get uiStalled;

  /// No description provided for @uiCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating…'**
  String get uiCalculating;

  /// No description provided for @uiBulkRemovedOne.
  ///
  /// In en, this message translates to:
  /// **'1 removed from history'**
  String get uiBulkRemovedOne;

  /// No description provided for @uiBulkRemovedOther.
  ///
  /// In en, this message translates to:
  /// **'{p0} removed from history'**
  String uiBulkRemovedOther(String p0);

  /// No description provided for @uiBulkRemovedFailed.
  ///
  /// In en, this message translates to:
  /// **'{p0} removed, {p1} failed'**
  String uiBulkRemovedFailed(String p0, String p1);

  /// No description provided for @uiBulkSkippedOne.
  ///
  /// In en, this message translates to:
  /// **'1 skipped: file no longer on this device'**
  String get uiBulkSkippedOne;

  /// No description provided for @uiBulkSkippedOther.
  ///
  /// In en, this message translates to:
  /// **'{p0} skipped: files no longer on this device'**
  String uiBulkSkippedOther(String p0);

  /// No description provided for @uiSearchHistory.
  ///
  /// In en, this message translates to:
  /// **'Search history'**
  String get uiSearchHistory;

  /// No description provided for @uiSharedStat.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get uiSharedStat;

  /// No description provided for @uiFileKindImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get uiFileKindImage;

  /// No description provided for @uiFileKindVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get uiFileKindVideo;

  /// No description provided for @uiFileKindDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get uiFileKindDocument;

  /// No description provided for @uiFileKindArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get uiFileKindArchive;

  /// No description provided for @uiFileKindFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get uiFileKindFile;

  /// No description provided for @uiSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get uiSelect;

  /// No description provided for @uiReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get uiReview;

  /// No description provided for @uiWaitingForYourDecision.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your decision'**
  String get uiWaitingForYourDecision;

  /// No description provided for @uiLocalConnectionUnavailableDetail.
  ///
  /// In en, this message translates to:
  /// **'Local connection unavailable. Choose a nearby device on the same Wi-Fi or use Internet.'**
  String get uiLocalConnectionUnavailableDetail;

  /// No description provided for @uiCouldNotSignOut.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out. Try again.'**
  String get uiCouldNotSignOut;

  /// No description provided for @uiAddFriendCodeOnlyId.
  ///
  /// In en, this message translates to:
  /// **'This code only has an ID. Ask them to share their @handle, then search for it here.'**
  String get uiAddFriendCodeOnlyId;

  /// No description provided for @uiAddFriendScanMismatch.
  ///
  /// In en, this message translates to:
  /// **'This person does not match the scanned code. No request was sent.'**
  String get uiAddFriendScanMismatch;

  /// No description provided for @uiAddPersonTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {p0}?'**
  String uiAddPersonTitle(String p0);

  /// No description provided for @uiAddPersonBody.
  ///
  /// In en, this message translates to:
  /// **'Zap will send them a friend request. Check that this is the right person.'**
  String get uiAddPersonBody;

  /// No description provided for @uiFriendCodeScanHint.
  ///
  /// In en, this message translates to:
  /// **'This is a friend code. Use Find people to add friends.'**
  String get uiFriendCodeScanHint;

  /// No description provided for @uiTorchOff.
  ///
  /// In en, this message translates to:
  /// **'Turn flashlight off'**
  String get uiTorchOff;

  /// No description provided for @uiTorchOn.
  ///
  /// In en, this message translates to:
  /// **'Turn flashlight on'**
  String get uiTorchOn;

  /// No description provided for @uiShareConnectionLink.
  ///
  /// In en, this message translates to:
  /// **'Share connection link'**
  String get uiShareConnectionLink;

  /// No description provided for @uiQrConnectLabel.
  ///
  /// In en, this message translates to:
  /// **'QR code to connect with this device'**
  String get uiQrConnectLabel;

  /// No description provided for @uiInternetLimitBanner.
  ///
  /// In en, this message translates to:
  /// **'Over {p0}: send over Wi-Fi or nearby, or it will fail on the internet route.'**
  String uiInternetLimitBanner(String p0);

  /// No description provided for @uiStorageNoSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough space in {p0}: choose another folder.'**
  String uiStorageNoSpace(String p0);

  /// No description provided for @uiStorageCannotSave.
  ///
  /// In en, this message translates to:
  /// **'Cannot save to {p0}: choose another folder.'**
  String uiStorageCannotSave(String p0);

  /// No description provided for @uiYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get uiYou;

  /// No description provided for @uiAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get uiAdd;

  /// No description provided for @uiYourEmail.
  ///
  /// In en, this message translates to:
  /// **'your email'**
  String get uiYourEmail;

  /// No description provided for @uiAboutLegalese.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Zap Authors'**
  String get uiAboutLegalese;

  /// No description provided for @uiDeleteConfirmPhrase.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get uiDeleteConfirmPhrase;

  /// No description provided for @uiTypePhrase.
  ///
  /// In en, this message translates to:
  /// **'Type {p0}'**
  String uiTypePhrase(String p0);

  /// No description provided for @uiDeleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, profile, and transfer metadata. Type {p0} to unlock the final action.'**
  String uiDeleteAccountConfirmBody(String p0);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'bn',
        'de',
        'en',
        'es',
        'fr',
        'hi',
        'id',
        'ja',
        'pt',
        'ru',
        'tr',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
