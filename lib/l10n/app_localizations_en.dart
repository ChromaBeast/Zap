// ignore_for_file: deprecated_member_use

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
  String get trayOpenZap => 'Open Zap';

  @override
  String get trayStatusTransferring => 'Zap — Transferring';

  @override
  String get trayStatusReady => 'Zap — Ready to receive';

  @override
  String get trayCloseMessage =>
      'Zap is still running in the system tray. Use the tray menu to quit.';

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
      'Every transfer is verified end-to-end, so files arrive exactly as they were sent.';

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

  @override
  String get ui4d2cf951 => 'Connecting…';

  @override
  String ui65393754(String p0) {
    return 'Receiving… $p0%';
  }

  @override
  String get ui76fc465e => 'Something went wrong';

  @override
  String get uife2079dc => 'Zap';

  @override
  String get ui2fce4529 => 'Signal';

  @override
  String get uidb9cc3e => 'Pulse';

  @override
  String get uib6e9217c => 'Bloom';

  @override
  String get ui7354314e => 'Electric blue with warm amber transfer accents.';

  @override
  String get uif39caff4 => 'Purple social glow with blue connection accents.';

  @override
  String get ui3c45c2e2 =>
      'Amber movement with living green completion accents.';

  @override
  String get ui29cc3b47 => 'Daylight';

  @override
  String get ui3f412a9e => 'Eclipse';

  @override
  String get uifc321421 => 'Midnight';

  @override
  String get uic2954bc2 => 'Back';

  @override
  String get uicd86acc3 => 'Close';

  @override
  String get ui9c70263c => 'Color swatch';

  @override
  String get ui35afca3b => 'Cancel';

  @override
  String get uif28e14cf => 'Send';

  @override
  String get uiabcd3a39 => 'Remove file';

  @override
  String get uia0fee571 => 'File type';

  @override
  String get ui1a36a166 => 'Progress';

  @override
  String get ui826bac69 => 'Copy code';

  @override
  String get ui5a13e946 => 'Clear search';

  @override
  String get ui500e3555 => 'Show password';

  @override
  String get uicd577cde => 'Hide password';

  @override
  String get uid36a45c0 => 'Sharing is not ready. Please try again.';

  @override
  String get ui71ab25f5 => 'Some selected items could not be read.';

  @override
  String get ui521fb838 => 'Replace selected files?';

  @override
  String get uif18a56fc =>
      'Your existing draft will be replaced with the files from Explorer.';

  @override
  String get uie4d54f63 => 'Replace';

  @override
  String get uic7d473a => 'Quit Zap?';

  @override
  String get uiac87c7d =>
      'Active transfers will be interrupted. You can retry them when Zap opens again.';

  @override
  String get uic7b3d356 => 'Quit';

  @override
  String get ui545ead3e => 'Clipboard is empty';

  @override
  String get uicdff6b87 => 'Could not read clipboard';

  @override
  String get uifbaf1b33 => 'Target sync';

  @override
  String get ui2bb86d40 => 'Loading devices and saved targets';

  @override
  String get ui4e570d50 => 'Friend sync';

  @override
  String get ui327af582 => 'Loading friends and shared targets';

  @override
  String get uiba669c74 => 'Transfer running in background';

  @override
  String get uic60cabbb =>
      'iOS allows up to ~30 seconds — keep the app open for large files.';

  @override
  String get uid3c61db7 => 'Notification center';

  @override
  String get ui6d267c97 => 'Mark all as read';

  @override
  String get ui797a9445 => 'Clear all';

  @override
  String get ui265915f3 => 'Dismiss';

  @override
  String get uib057c8ee => 'Send to device';

  @override
  String get ui766a583e => 'Start transfer';

  @override
  String get uif629ec3e => 'Setup checklist';

  @override
  String get ui27ad7c16 => 'Paste from clipboard';

  @override
  String get ui381d190f => 'Notifications';

  @override
  String get ui9cb97ca5 => 'Go hidden';

  @override
  String get ui48363871 =>
      'Friends will see you as offline until you turn this back on. Transfers you start yourself keep working.';

  @override
  String get ui24d8dcdf => 'Could not update your status';

  @override
  String get ui48ef35cc => 'Check your connection and try again.';

  @override
  String get uie9ec213f => 'Quick actions';

  @override
  String get ui8f185e21 => 'Send text or link';

  @override
  String get ui6bbd49b1 => 'Share notes and links';

  @override
  String get ui34f48578 => 'Send files';

  @override
  String get uieae74749 => 'Share any file or media';

  @override
  String get ui13badd69 => 'Receive files';

  @override
  String get ui94f2d1a3 => 'Show QR code to connect';

  @override
  String get ui334aaf1b => 'Scan QR';

  @override
  String get uiadef371b => 'Scan a device QR code';

  @override
  String get ui4b058728 => 'Settings';

  @override
  String get ui4c7552b0 => 'Manage preferences';

  @override
  String get ui50e888fe => 'Recent';

  @override
  String get ui708cee6e => 'No recent activity';

  @override
  String get ui9e549ac6 => 'Your completed transfers will appear here.';

  @override
  String get ui5213420e => 'Check your inbox';

  @override
  String get ui679a51e9 => 'Reset password';

  @override
  String uidcd01328(String p0) {
    return 'We sent a reset link to $p0';
  }

  @override
  String get ui1742ce50 => 'Enter your email and we\'ll send a reset link.';

  @override
  String get ui5b7ba2af => 'Back to sign in';

  @override
  String get ui43352167 => 'Email';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => 'Please enter your email';

  @override
  String get uib3bf70c => 'Please enter a valid email';

  @override
  String get uie10f2988 => 'Send reset link';

  @override
  String get ui16437fb6 => 'Username saved';

  @override
  String get uif074a3a2 => 'Username no longer available';

  @override
  String get ui1086715 => 'Choose another username and try again.';

  @override
  String get uife04fc0 => 'Could not save username';

  @override
  String get uiddea5a0d => 'Choose your username';

  @override
  String get uif86cc04a => 'A unique username lets friends find you in Zap.';

  @override
  String get uiab43d664 => 'Continue';

  @override
  String get ui1ed888f4 => 'Let\'s Sign in';

  @override
  String get ui377594b4 => 'Get started with a registered account';

  @override
  String get ui2cc30838 => 'Password';

  @override
  String get uif8b9b41 => 'Please enter your password';

  @override
  String get uic936ae54 => 'Password must be at least 6 characters';

  @override
  String get ui844e6efc => 'Remember me';

  @override
  String get uie2619568 => 'Forgot password?';

  @override
  String get ui744be623 => 'Sign in';

  @override
  String get ui50dc6622 => 'Create account';

  @override
  String get ui54251ef9 => 'Create an account to continue';

  @override
  String get ui3ec793ba => 'Verification email sent.';

  @override
  String get uid92a8284 => 'Email verified. Opening Zap.';

  @override
  String get ui39cc21f6 => 'Still waiting for verification.';

  @override
  String get ui50ec3767 => 'Verify your email';

  @override
  String get ui8904008f => 'Open the link we sent, then return here.';

  @override
  String get uifdf49204 => 'Check verification status';

  @override
  String ui45102e8a(String p0) {
    return 'Resend email (${p0}s)';
  }

  @override
  String get ui329d64e6 => 'Resend email';

  @override
  String get ui7f914f2a => 'Enter a valid email address.';

  @override
  String get uif481a681 => 'The email or password is incorrect.';

  @override
  String get ui8e631098 => 'Check your email and password, then try again.';

  @override
  String get uid3bc332e => 'This account has been disabled.';

  @override
  String get ui956341cc =>
      'Could not create the account. Try signing in or use a different email.';

  @override
  String get uic9e0e45c => 'Choose a stronger password.';

  @override
  String get ui3d1de66e =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get ui12b2ce2a => 'Email and password sign-in is not enabled.';

  @override
  String get uidac1b838 =>
      'That sign-in method is already linked to another account.';

  @override
  String get uia7731081 => 'Please sign in again to continue.';

  @override
  String get ui637088ba => 'This link has expired. Request a new one.';

  @override
  String get uia20799ab => 'This link is no longer valid. Request a new one.';

  @override
  String get ui1553cfbc => 'Username is already taken. Please choose another.';

  @override
  String get ui3cf999d2 => 'Username requirements not met.';

  @override
  String get uib583a9e3 => 'Username format is invalid.';

  @override
  String get uib3c04cad => 'You do not have permission to perform this action.';

  @override
  String get uiad7b0fa9 => 'Please sign in to continue.';

  @override
  String get ui452214db => 'Service temporarily unavailable. Try again later.';

  @override
  String get ui24546606 => 'Update installed';

  @override
  String ui98f5003c(String p0) {
    return 'Patch $p0 has been downloaded. Restart Zap to finish applying the update.';
  }

  @override
  String get uic309c973 =>
      'A new update has been downloaded. Restart Zap to finish applying it.';

  @override
  String get ui8dfd6c42 => 'Starting Zap…';

  @override
  String get uibbcf88 => 'Opening Zap…';

  @override
  String get uid36ed6cc => '3–20 letters, numbers, or underscores';

  @override
  String get ui1c08d4d9 => 'Username';

  @override
  String get uic6127a81 => 'your_handle';

  @override
  String get ui373bfc47 => 'Use 3–20 letters, numbers, or underscores';

  @override
  String get uiacf22070 => 'Choose an available username';

  @override
  String get ui56a785a9 => 'Let people find me by username';

  @override
  String get uid450faf4 =>
      'This setting is separate from email search and can be changed later.';

  @override
  String get uif88ce2e9 => 'Password strength';

  @override
  String get ui49614039 => 'I agree with the terms and conditions';

  @override
  String get ui2e6acad => 'Terms required';

  @override
  String get ui909885ac => 'Please accept terms & conditions.';

  @override
  String get uid0c9f614 => 'Verification email sent. Check inbox.';

  @override
  String get ui9010932f => 'Full name';

  @override
  String get ui45e079f8 => 'John Doe';

  @override
  String get ui55f3e10b => 'Please enter your name';

  @override
  String get ui5ad9dc20 => 'Confirm password';

  @override
  String get uia8bf4976 => 'Passwords do not match';

  @override
  String get ui2c681f6f => 'Could not search right now';

  @override
  String uifb1ac22a(String p0, String p1) {
    return 'Accepted $p0/$p1 requests';
  }

  @override
  String uie843d29a(String p0) {
    return 'Accepted $p0 requests';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return 'Declined $p0/$p1 requests';
  }

  @override
  String ui1d6dd199(String p0) {
    return 'Declined $p0 requests';
  }

  @override
  String get ui1b6055cb => 'Remove friend';

  @override
  String uie3423280(String p0) {
    return 'Are you sure you want to remove $p0?';
  }

  @override
  String get ui21a5901d => 'Remove';

  @override
  String get ui690f1139 => 'Block user';

  @override
  String ui36189d23(String p0) {
    return 'Block $p0? They will not be able to find you or send new requests.';
  }

  @override
  String get uibd074002 => 'Block';

  @override
  String get uib0a2dbb9 => 'Could not block user';

  @override
  String get ui1e440972 => 'Search for someone you can add first';

  @override
  String get ui765bc5a9 => 'Email search';

  @override
  String get ui3c2dfe59 => 'Hidden';

  @override
  String get ui9dada1a2 =>
      'People can find you using the beginning of your email address.';

  @override
  String get ui8acc49b4 =>
      'Your profile will not appear in Find People email search.';

  @override
  String get uif955511d => 'Find people';

  @override
  String get ui6e1e19e9 => 'Search by handle or email';

  @override
  String get ui63cc7b7a => 'Friends';

  @override
  String get ui65720d51 => 'Manage your connections and requests';

  @override
  String get ui47a22ca6 => 'Friend request sent';

  @override
  String get ui499ffd12 => 'New friend request';

  @override
  String uie3932ed8(String p0) {
    return '$p0 sent you a friend request.';
  }

  @override
  String get ui8e251a0d => 'Friend removed';

  @override
  String get ui83750471 => 'Failed to remove friend';

  @override
  String get uia12c6979 => 'Failed to update favourite';

  @override
  String get uid4027991 => 'Friend request accepted';

  @override
  String get uid349b94e => 'Failed to accept request';

  @override
  String get ui3bde9a3a => 'Friend request rejected';

  @override
  String get ui584d551d => 'Failed to reject request';

  @override
  String get ui84cf15cb => 'Friend request cancelled';

  @override
  String get ui266258b4 => 'Failed to cancel request';

  @override
  String get uif4392052 => 'User blocked';

  @override
  String get ui33be84c3 => 'User unblocked';

  @override
  String get ui71322d9f => 'Friend details';

  @override
  String get ui13788018 => 'Quick share files';

  @override
  String get ui95ed8147 => 'Remove favorite';

  @override
  String get ui90dc84ec => 'Mark favorite';

  @override
  String get ui67624834 => 'Search friends';

  @override
  String get ui5cf817d2 => 'Received';

  @override
  String get ui3171a39a => 'Bulk actions';

  @override
  String get ui74b18739 => 'Accept all requests?';

  @override
  String ui4ecbf2b9(String p0) {
    return 'This will accept $p0 incoming requests.';
  }

  @override
  String get ui77e04f49 => 'Decline all requests?';

  @override
  String uib763d4a9(String p0) {
    return 'This will decline $p0 incoming requests.';
  }

  @override
  String get uie28dfb9f => 'Sent';

  @override
  String get uia183c9ef => 'Confirm';

  @override
  String get ui3074e04b => 'More actions';

  @override
  String get uif42ffecf => 'Offline or hidden';

  @override
  String get ui50b26149 => 'Accept';

  @override
  String get ui58eaef39 => 'Decline';

  @override
  String get uif47caeb8 => 'Find nearby devices instantly';

  @override
  String get ui4b7508ea =>
      'Devices on your local Wi-Fi or hotspot appear right away. No pairing codes, no friction.';

  @override
  String get uiecaa0a37 => 'No pairing needed';

  @override
  String get ui3b47703b => 'Local Wi-Fi & Hotspot';

  @override
  String get ui91174e97 => 'Android & Windows';

  @override
  String get ui8da5a8b1 => 'Send anything, uncompressed';

  @override
  String get uibe5273e7 =>
      'Raw photos, 4K videos, full folders, and large archives. Everything arrives bit-for-bit identical.';

  @override
  String get ui23b67f3b => 'Original 4K & RAW';

  @override
  String get ui8cd313dd => 'No size limits';

  @override
  String get ui2d382b77 => 'Full directories';

  @override
  String get uic6706d3a => 'Max speed, zero cloud detour';

  @override
  String get ui8dca926a =>
      'Files stream directly from device to device at full local bandwidth. Nothing touches a cloud server.';

  @override
  String get uiad890318 => 'Up to 100+ MB/s';

  @override
  String get ui9cc40c3b => 'Zero cloud storage';

  @override
  String get uibc3af3b2 => 'Works offline';

  @override
  String get uidf37cdd1 => 'Private by design';

  @override
  String get ui4b56bf67 =>
      'Direct peer-to-peer connection with cryptographic verification. Your transfers never leave your room.';

  @override
  String get uia7f835fc => 'End-to-end verified';

  @override
  String get ui15661eb9 => '100% On-device';

  @override
  String get ui4265a5f2 => 'Direct P2P link';

  @override
  String get uie83ca5ee => 'Get started';

  @override
  String get ui65f50b6b => 'Run setup checklist';

  @override
  String get ui49e4f6f5 => 'Full Quality';

  @override
  String get ui9570ab7e => 'Direct P2P';

  @override
  String get uid8afe88c => 'Log sharing is not available on web';

  @override
  String get ui6241dfc => 'Log service unavailable';

  @override
  String get uic595853 => 'No log file available yet';

  @override
  String get uid7ecab2a => 'Log file is empty';

  @override
  String get ui47971dfd => 'Log clearing is not available on web';

  @override
  String get uid012157a => 'Logs cleared';

  @override
  String get ui5bce1716 => 'Export generated';

  @override
  String get ui2ffbfcdc => 'Could not generate export';

  @override
  String get ui9c9a92a1 => 'Account deleted';

  @override
  String get ui644e46a1 => 'Could not delete account';

  @override
  String get ui76a85421 => 'Delete account';

  @override
  String get ui5a7b4d74 => 'Confirmation';

  @override
  String get uicfeba444 => 'Type DELETE';

  @override
  String get ui7b5830fd => 'Enter your password';

  @override
  String get uid8100383 => 'Delete permanently';

  @override
  String get ui40192f12 => 'Account & Data';

  @override
  String get ui68ed19b4 => 'Danger zone';

  @override
  String get ui4cbbbdfc => 'Request export';

  @override
  String get uie87485d0 => 'Export ready';

  @override
  String get ui6964bb19 => 'Download';

  @override
  String get ui37cb16ff => 'Privacy policy';

  @override
  String get ui70ad7706 => 'Check for updates';

  @override
  String get uif6458364 => 'Copy email';

  @override
  String get ui88c6d8b5 => 'Log out';

  @override
  String get ui114b5092 => 'Sign out of Zap on this device?';

  @override
  String get uicd17328e => 'Profile';

  @override
  String get ui81f51acc => 'App';

  @override
  String get ui58fd874f => 'Transfers';

  @override
  String get ui9ea4ff9 => 'Connection';

  @override
  String get ui31018b9f => 'Appearance';

  @override
  String get uida76db83 => 'Privacy & Discovery';

  @override
  String get uifb84c56c => 'Account & Security';

  @override
  String get ui837a3d6 => 'Setup';

  @override
  String get ui18916907 => 'Support & About';

  @override
  String get uia0c93121 => 'Photos & Files access';

  @override
  String get ui6a53f14d =>
      'Choose files to send and a folder for received files.';

  @override
  String get ui1684f7fd => 'Camera QR pairing';

  @override
  String get uibb8748ee => 'To pair devices by scanning QR codes.';

  @override
  String get uied8c0511 => 'Background notifications';

  @override
  String get ui8693f92b => 'To alert you when transfers finish in background.';

  @override
  String get ui363398db => 'No export generated yet';

  @override
  String get uiff45ebb4 => 'Support email copied';

  @override
  String get uie90c6bba => 'Send your first file';

  @override
  String get ui829f4dad => 'Add a friend';

  @override
  String get ui3c004cbe => 'Set up transfer alerts';

  @override
  String get ui9978a05f => 'Scan a QR code';

  @override
  String get ui547179c9 => 'Connect QR receiver';

  @override
  String get ui9eacf9c8 => 'Customize profile & avatar';

  @override
  String get uibc3b88aa => 'Online';

  @override
  String get ui31c91431 => 'Show my QR';

  @override
  String get ui27acf320 => 'Devices';

  @override
  String get ui6c31e08c => 'Edit profile';

  @override
  String uid479447a(String p0) {
    return 'Send a password reset link to $p0?';
  }

  @override
  String get ui54c6f521 => 'Send link';

  @override
  String get ui38e640cf => 'Password reset email sent';

  @override
  String get ui336da2ba => 'Failed to send reset email';

  @override
  String get ui54d2ca80 => 'Account data & export';

  @override
  String get uia4b2c4d7 => 'Export transfer history or manage account data';

  @override
  String ui6d09e012(String p0) {
    return 'Send password reset link to $p0';
  }

  @override
  String get ui8a2b0259 => 'Select language';

  @override
  String get uif93c7238 => 'Select theme';

  @override
  String get ui4eaf7c92 => 'Theme';

  @override
  String get ui9a73db9b => 'Language';

  @override
  String uid238c97c(String p0) {
    return 'Current: $p0';
  }

  @override
  String get uid1d5de63 => 'Connection routing';

  @override
  String get ui70ef668d => 'Routing settings updated';

  @override
  String get uifc85b24a => 'Automatic (Recommended)';

  @override
  String get uicfe7e163 => 'Automatically picks the fastest available route.';

  @override
  String get ui22fab1fb => 'Force Local Network (LAN)';

  @override
  String get ui1569be44 =>
      'Direct connections only. Internet relays are disabled.';

  @override
  String get ui98651be4 => 'Privacy Relay (TURN Only)';

  @override
  String get ui71aeb879 =>
      'Force all traffic through relay servers. Masks your IP.';

  @override
  String get uieaa9a274 => 'Custom STUN/TURN Servers';

  @override
  String get ui71c0f1f0 => 'stun:my-server.com:3478\n(one per line, optional)';

  @override
  String get ui61efb279 => 'Save changes';

  @override
  String get ui7d7f936a => 'Automatic (Best Route)';

  @override
  String get uib66ebd5a => 'Advanced connection settings';

  @override
  String get ui2bf6e11a =>
      'Could not update desktop settings. Please try again.';

  @override
  String get uidb418603 => 'Desktop behavior';

  @override
  String get ui3a50cdbd => 'When closing Zap';

  @override
  String get uibf2098b8 => 'Start with Windows';

  @override
  String get uic9d7cf4d => 'Add Zap to Explorer’s Send to menu';

  @override
  String get uia61983c1 => 'Transfer completions';

  @override
  String get uie72ef35f => 'Notify on completed files';

  @override
  String get uic07e2bc4 => 'Transfer requests';

  @override
  String get ui23d195e1 => 'Alert on incoming files';

  @override
  String get uid40ba662 => 'Sound effects';

  @override
  String get ui9398a773 => 'Play a cue when transfers finish or fail';

  @override
  String get uiaf2641f5 => 'Haptic feedback';

  @override
  String get uic21b5ad6 => 'Vibration on taps and outcomes';

  @override
  String get uiecb1db73 => 'Quiet hours & overrides';

  @override
  String get ui442ba761 =>
      'Schedule quiet time and configure per-friend alerts';

  @override
  String get uib9d1cbf9 =>
      'Username search, email visibility, invites & blocked users';

  @override
  String get uia2e83a6c => 'Configure permissions and options';

  @override
  String get uid3dc12ac => 'Contact support';

  @override
  String get ui541948d9 => 'Read our privacy commitments';

  @override
  String get ui51325705 => 'Report an issue';

  @override
  String get uie8f636f6 => 'Send logs or feedback via email';

  @override
  String get uid98ffb79 => 'About Zap';

  @override
  String get uie0635379 => 'Version and legal information';

  @override
  String get ui9ccbf986 => 'Default save location';

  @override
  String get uic4e2f181 => 'Loading…';

  @override
  String get ui254f60a5 => 'Choosing…';

  @override
  String get uia1de2fdd => 'Change';

  @override
  String get uie1eb1c2f => 'Duplicate handling';

  @override
  String get uib10902e => 'Action on existing files';

  @override
  String get ui509b7286 => 'Auto-accept from Friends';

  @override
  String get uieeb2e737 => 'Skip dialog for trusted friends';

  @override
  String get ui87c520ea => 'Data & Storage';

  @override
  String get ui2f9e56fd => 'Total transfers';

  @override
  String get ui8ff341c9 => 'Data sent';

  @override
  String get ui1ebf690 => 'Data received';

  @override
  String get uife7aeb98 => 'Total data moved';

  @override
  String get uie54b24e9 => 'Clear transfer history';

  @override
  String get ui10a76e23 => 'Clear History?';

  @override
  String get ui6cd71667 =>
      'This will permanently delete all transfer history records.';

  @override
  String get ui4a57fc2 => 'Clear';

  @override
  String get uif77ba266 => 'Transfer history cleared';

  @override
  String get uic737aba3 => 'Name cannot be empty';

  @override
  String get ui2247edc5 => 'Profile updated';

  @override
  String get uia2efbfb7 => 'Failed to update profile';

  @override
  String get ui4e167b8c => 'Display name';

  @override
  String get uida35da87 => 'Enter your name';

  @override
  String get ui319d40af => 'Could not change username';

  @override
  String get ui7dbb062c =>
      'It may have been taken. Choose another and try again.';

  @override
  String get ui9560812f => 'Change username';

  @override
  String get ui4d2d5d68 => 'Save';

  @override
  String get uibe88f667 => 'System permission and in-app alert preferences';

  @override
  String get ui66fb0320 => 'In-app alert preferences';

  @override
  String get uic663e65c =>
      'These switches are saved on this device and only change what Zap shows.';

  @override
  String get uie1ff4a96 => 'Incoming transfer requests';

  @override
  String get ui87ace084 =>
      'Shows an alert when someone wants to send you a file.';

  @override
  String get ui84605b6d => 'Transfer progress';

  @override
  String get ui5d8a3798 => 'Shows updates while a transfer is in progress.';

  @override
  String get ui970e09a8 => 'Transfer completion';

  @override
  String get uibd5cf30d => 'Shows a final alert when the transfer finishes.';

  @override
  String get ui721abce4 => 'Quiet hours';

  @override
  String get ui9eedccd0 =>
      'Suppress all notifications during this local time window.';

  @override
  String get uia5605bc0 => 'Start (HH:mm)';

  @override
  String get uid596144d => 'End (HH:mm)';

  @override
  String get uic08934ed => 'Clear quiet hours';

  @override
  String get uia61b1804 => 'Save window';

  @override
  String get ui79d57a06 => 'Advanced overrides';

  @override
  String get uiea0dd92d =>
      'Enable per-friend or per-device preference overrides.';

  @override
  String get ui2eed3132 => 'Per-friend overrides';

  @override
  String get ui99605347 => 'Allow contact-level notification override rules.';

  @override
  String get ui25d3a27d => 'Manage friend rules';

  @override
  String ui8d39bbdf(String p0) {
    return '$p0 configured';
  }

  @override
  String get ui5c7cd9d8 => 'Per-device overrides';

  @override
  String get ui3e9afb6a => 'Allow target-device specific notification rules.';

  @override
  String get ui97aa1d3 => 'Manage device rules';

  @override
  String get ui760aaee6 => 'Notifications enabled';

  @override
  String get ui43bcacf1 =>
      'Notifications are still off. You can enable them later in system settings.';

  @override
  String get uif66eef1d => 'Could not save notification preferences';

  @override
  String get uid5487daf => 'Friend notification rules';

  @override
  String get uif998f5a9 => 'Device notification rules';

  @override
  String get ui340586f3 => 'Requests';

  @override
  String get uieb58d4c7 => 'Completion';

  @override
  String get uifff00206 =>
      'Control username and email discovery, requests, and blocks';

  @override
  String get uiedfc4af6 => 'No username set';

  @override
  String get uia9ac1cbb => 'Find me by username';

  @override
  String get uia70e3092 =>
      'People can find your account by username prefix. This does not change email search visibility.';

  @override
  String get ui1ac70285 => 'Accept new friend requests';

  @override
  String get ui432b5f5c =>
      'Turn this off to stop new Find People and QR requests.';

  @override
  String get ui21e3bb05 => 'Show my online status';

  @override
  String get ui9e3aa962 =>
      'Turn this off to appear offline to friends while you use Zap.';

  @override
  String get ui987c7d5f => 'Unblock';

  @override
  String get ui1ed50feb => 'All files';

  @override
  String get ui277ef7e2 => 'Discard selected files?';

  @override
  String get uifbcf46f0 =>
      'You have a transfer batch ready. Leaving now will remove the selected files.';

  @override
  String get ui1e706c21 => 'Discard';

  @override
  String get uid233d38c => 'Keep editing';

  @override
  String get ui4dce18e => 'Select files';

  @override
  String get ui17ec53cb => 'Images';

  @override
  String get ui63609fed => 'Videos';

  @override
  String get ui88971439 => 'Audio';

  @override
  String get ui8fcacbf2 => 'Docs';

  @override
  String get ui542fed8a => 'Folders';

  @override
  String uifee74d6e(String p0, String p1) {
    return 'Selected $p0 - total $p1';
  }

  @override
  String get uib27e438d => 'Pick files first, then choose a target.';

  @override
  String get uie71d1b30 => 'Files';

  @override
  String get uia6478e7c => 'Size';

  @override
  String get ui7914d749 => 'Estimated';

  @override
  String get ui48d3f4c1 =>
      'Faster on the same Wi-Fi, slower over the internet.';

  @override
  String get uif99fb30d => 'Remove invalid files';

  @override
  String get ui7c773c02 => 'No files selected';

  @override
  String get uib1bca6e => 'Add files or a folder to build a transfer batch.';

  @override
  String get uife07306 => 'Name';

  @override
  String get uid155d06d => 'Type';

  @override
  String get uieb66e456 => 'Path';

  @override
  String get ui8dd31791 => 'Done';

  @override
  String get uib7b36609 => 'Choose target';

  @override
  String get uidd45c7bb => 'Add files';

  @override
  String get uiee6f9829 => 'Scan a QR code instead';

  @override
  String get uiee58d1e6 => 'Invalid file';

  @override
  String get uic554a193 => 'File size is not valid.';

  @override
  String get uif1892a1a => 'File too large';

  @override
  String ui3ee793bb(String p0) {
    return 'Max size is $p0 GB.';
  }

  @override
  String get ui625e6b4b => 'Can\'t send from this device';

  @override
  String get ui15fdc3ba =>
      'This device can\'t make direct connections. Update Zap or send from another device.';

  @override
  String get uia7785792 => 'Friend required';

  @override
  String get uif572bb6b => 'You can only send files to friends.';

  @override
  String get ui1ad8fd82 => 'Batch too large';

  @override
  String uif1a39bc(String p0) {
    return 'Total size exceeds $p0 GB.';
  }

  @override
  String get uiad344b0c => 'Friend appears offline';

  @override
  String ui6683a89c(String p0) {
    return '$p0 appears offline. Send the request anyway?';
  }

  @override
  String get ui95b82514 => 'Send anyway';

  @override
  String get ui81d492e6 => 'Rate limit reached';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return 'You can send up to $p0 request(s) per $p1 to the same recipient. Try again in $p2.';
  }

  @override
  String ui4ef954ed(String p0) {
    return 'Queued $p0 transfer(s)';
  }

  @override
  String get ui6fb649ee => 'Transfer could not start. Please retry.';

  @override
  String get uie3cc5c0a => 'Removed from queue';

  @override
  String get uifc966021 => 'Device not ready';

  @override
  String get uiae9f3da4 => 'Please try again in a moment.';

  @override
  String get ui9021f278 => 'Waiting for sender connection…';

  @override
  String get ui92243173 => 'Transfer accepted';

  @override
  String get ui6c1f346c => 'Request already handled';

  @override
  String get ui4896335f => 'Another device accepted or rejected it.';

  @override
  String get ui14d643a6 => 'Accept failed';

  @override
  String get uiae4bc148 => 'Open Zap and try accepting again in a moment.';

  @override
  String get ui9b539395 => 'Transfer complete.';

  @override
  String get ui7c1c51d0 => 'The sender stopped the transfer.';

  @override
  String get ui878b22e0 =>
      'Progress updates timed out while waiting for the sender.';

  @override
  String get uicdb373ba => 'Permission denied while reading sender progress.';

  @override
  String get ui7128e835 => 'Could not read sender progress.';

  @override
  String ui8abd0241(String p0) {
    return 'Receiving from $p0';
  }

  @override
  String get ui38a50b10 => 'Using your saved receive defaults.';

  @override
  String get ui1aeb17a2 => 'Incoming files';

  @override
  String get uiaf565765 => 'Incoming file';

  @override
  String get ui708f6d67 => 'Not enough storage';

  @override
  String get ui9a8f1dc1 => 'Choose another folder and try again.';

  @override
  String get ui7b9999aa => 'Tap Retry to continue sending.';

  @override
  String get uie8a961bd => 'The original files are no longer available.';

  @override
  String get ui18c6da5f => 'Missing files were removed from this retry.';

  @override
  String get ui8036af59 => 'Retry';

  @override
  String get ui34a5f472 => 'Waiting for acceptance…';

  @override
  String get uif5910557 => 'Send again';

  @override
  String get ui8d95e2ad => 'Retry batch';

  @override
  String get uia884d27c => 'Transfer request failed';

  @override
  String get ui3688ca7f => 'Tap Cancel to stop';

  @override
  String get ui6437cb8b => 'Retry connection';

  @override
  String get uie182a7a6 => 'Direct connection is open.';

  @override
  String get ui5bfa2ae0 => 'Recipient confirmed the file was saved.';

  @override
  String ui93faae63(String p0) {
    return 'Cancelled by $p0.';
  }

  @override
  String get ui7cbb7401 => 'Transfer cancelled.';

  @override
  String get ui9b839d1 => 'Permission denied while checking request status.';

  @override
  String get ui1bae747e => 'Transfer request is no longer available';

  @override
  String get ui61753079 => 'The recipient did not accept the transfer.';

  @override
  String get ui3434c2ff => 'Friend did not accept the transfer.';

  @override
  String get ui3e21cc4b => 'Friend did not accept the transfer';

  @override
  String get uia9b0c64 => 'Cancelled by you.';

  @override
  String get uidc1b10a2 => 'Cancelled by you';

  @override
  String get ui35eb80b5 => 'Transfer cancelled';

  @override
  String get uif93b3e8e => 'Connection timed out. Please retry.';

  @override
  String get uidf515d7 => 'Cancel transfer?';

  @override
  String uib454ab75(String p0) {
    return 'This will stop $p0 and end the current session.';
  }

  @override
  String get ui8228f82b => 'Keep transfer';

  @override
  String get ui5f355512 => 'Cancel transfer';

  @override
  String get ui6d23bbbc => 'Stopping transfer…';

  @override
  String get uib6e11c0e => 'File received';

  @override
  String get ui538b10e9 => 'Open';

  @override
  String get ui63890d31 => 'Show in folder';

  @override
  String get uia130993f => 'Another transfer is in progress';

  @override
  String get ui17da6d71 => 'Finish the current transfer, then try again.';

  @override
  String ui10380094(String p0) {
    return 'Current session: $p0';
  }

  @override
  String get ui3f5decad => 'Deleted file and history';

  @override
  String get uifd4a0565 => 'Removed from history';

  @override
  String get uia8594442 => 'File is no longer available';

  @override
  String get uibd78d3a1 => 'Open is not available on this platform';

  @override
  String get ui7607c754 => 'Reveal is not available on this platform';

  @override
  String uie369b5f1(String p0) {
    return 'Device \"$p0\" reconnected. Resuming failed transfer…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return 'Friend \"$p0\" is online. Resuming failed transfer…';
  }

  @override
  String get ui9ed8952 => 'Selected files are no longer available';

  @override
  String uic2540667(String p0) {
    return 'Prepared $p0 files for resend';
  }

  @override
  String get uifed724f6 => 'File ready. Choose a target to send.';

  @override
  String get uiba26331a => 'Batch is no longer available';

  @override
  String get uic658d87d => 'Files are no longer available';

  @override
  String ui56056156(String p0) {
    return 'Sending to $p0 again…';
  }

  @override
  String ui9a89f696(String p0) {
    return '$p0 files';
  }

  @override
  String get uia2a24532 => 'File & Transfer Details';

  @override
  String get uic6ad2d39 => 'File information';

  @override
  String get ui84aecf35 => 'Status on disk';

  @override
  String get ui789c166c => 'Available locally';

  @override
  String get ui21b18e23 => 'Not on device';

  @override
  String get uifd6a4df1 => 'Storage path';

  @override
  String get ui8f1204 => 'Transfer information';

  @override
  String get ui61fefc0a => 'Direction';

  @override
  String get ui1e9b3a8b => 'Sent file';

  @override
  String get uifb1b510 => 'Received file';

  @override
  String get ui3d8e8284 => 'Opponent';

  @override
  String get ui282db3b3 => 'Completed at';

  @override
  String get ui6ed44af3 => 'Transfer route';

  @override
  String get uic2fe21db => 'Security';

  @override
  String get ui5a874e8 => 'End-to-end encrypted';

  @override
  String get uic01ba290 => 'Standard connection';

  @override
  String get uibd385078 => 'Copied to clipboard';

  @override
  String get uiaf6bd13a => 'Auto-resume on reconnect';

  @override
  String get ui53557dd => 'Starts transfer automatically when peer is online';

  @override
  String get ui210d68ec => 'Share receipt';

  @override
  String get ui2514b55c => 'Resend file';

  @override
  String get ui74b93237 => 'Receipt exported successfully';

  @override
  String get ui2094b3ad => 'Could not export proof';

  @override
  String get ui500bcacd => 'File path is invalid';

  @override
  String get ui1acb7a85 => 'Could not open file';

  @override
  String get ui8d6d2c2f => 'Failed to open file';

  @override
  String get ui59caa9be => 'Could not share file';

  @override
  String get ui3e890e04 => 'Open in…';

  @override
  String get ui4f856dd8 => 'Share';

  @override
  String get uiec24245 => 'Details';

  @override
  String get uie3e47f => 'File no longer exists on disk';

  @override
  String get uiff50eb3 => 'Preview not supported for this file type';

  @override
  String get ui7beee351 => 'Delete files';

  @override
  String ui91b42fd0(String p0) {
    return '$p0 selected transfers will be permanently deleted from this device and removed from history.';
  }

  @override
  String get ui5797ea6a => 'Delete';

  @override
  String get uie7409664 => 'No transfers yet';

  @override
  String get uie7ed6381 =>
      'Completed, failed, timed-out, and cancelled transfers will show up here so you can reopen, resend, and recover them quickly.';

  @override
  String get ui3f5279c5 => 'Data';

  @override
  String get ui9c85df05 => 'Open file';

  @override
  String get ui136a35ae => 'View details';

  @override
  String get uib26d54ce => 'Select / Bulk Action';

  @override
  String get ui5f9ef9c3 => 'Remove from history';

  @override
  String get uicc200e59 => 'Unknown';

  @override
  String get uif333e253 => 'Encrypted';

  @override
  String get ui7d96597f => 'History';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return '$p0 transfers  •  $p1 sent  •  $p2 volume';
  }

  @override
  String get ui3813826e => 'Clear history';

  @override
  String get uic8612678 => 'Delete file';

  @override
  String uiea033631(String p0) {
    return '\"$p0\" will be permanently deleted from this device and removed from history.';
  }

  @override
  String get uid485938d => 'Open with…';

  @override
  String get ui1236df3e => 'Share file';

  @override
  String get ui38781f66 => 'Resend batch';

  @override
  String get ui121c8c1e => 'Resend';

  @override
  String get ui5d8d5261 => 'Trusted device auto-accepted';

  @override
  String uid2ed9494(String p0) {
    return 'Saving to $p0';
  }

  @override
  String uiddec938b(String p0) {
    return 'Downloading $p0…';
  }

  @override
  String get ui7348bc60 =>
      'Preparing the selected device to receive automatically.';

  @override
  String get ui1c278f46 => 'Recipient device confirmed the file was saved.';

  @override
  String get uibf2605b5 => 'The recipient device did not connect in time.';

  @override
  String get ui7ecf7d6a => 'Connection timed out';

  @override
  String get ui9d6aad16 => 'Check your network and try again.';

  @override
  String get ui57610f00 => 'Failed to cancel transfer';

  @override
  String get ui7a27ff7d => 'Scan code';

  @override
  String get ui912a6556 => 'Enter code';

  @override
  String get ui5d7875 => 'Connection code or link';

  @override
  String get uidb89a899 => 'Connect';

  @override
  String ui69e2109a(String p0) {
    return 'Sending to $p0';
  }

  @override
  String get ui213e90fa => 'Try again';

  @override
  String get ui14f08730 => 'Manual code';

  @override
  String get ui87f62cb7 => 'Checking…';

  @override
  String get uicc19f4c0 => 'My code';

  @override
  String get ui9662f8e6 => 'Link copied to clipboard';

  @override
  String get uia15f37e4 => 'Copy connection link';

  @override
  String get ui8aa23e3f => 'Hide details';

  @override
  String get uidc152062 => 'Show details';

  @override
  String get ui81adfaaa => 'Connection code copied';

  @override
  String get ui26237259 =>
      'The connection code must start with \"Zap://connect\"';

  @override
  String get uia726bd10 => 'Invalid connection code format';

  @override
  String get uid1dcc966 =>
      'The connection code is missing required information';

  @override
  String get ui1db070cf =>
      'The connection code is missing user information. Please paste the full link.';

  @override
  String uifeb00abc(String p0) {
    return 'Connecting to $p0…';
  }

  @override
  String get uidfbac333 => 'Device not registered yet. Try again in a moment.';

  @override
  String get ui91379574 => 'You must be signed in to connect';

  @override
  String get ui70048249 => 'Failed to process connection code';

  @override
  String get uic5358468 => 'Scan QR code';

  @override
  String get uida059c79 => 'Point camera at a Zap QR code';

  @override
  String ui330fe8a5(String p0) {
    return 'Send to $p0?';
  }

  @override
  String get ui86b3c8a8 => 'Check the name on the other device before sending.';

  @override
  String get ui65293d55 => 'Manual connection';

  @override
  String get uia16fe8e4 =>
      'QR scanning is not available on this platform. Please enter the connection code manually:';

  @override
  String get uicbc2fe2 => 'Connection code';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => 'Camera permission needed';

  @override
  String get uid014e1bd =>
      'Camera access is blocked in system settings. Open Settings to enable it, or enter the connection code manually.';

  @override
  String get uic55522fc =>
      'Camera access is needed to scan QR codes. Open Settings to enable it, or enter the connection code manually.';

  @override
  String get ui1336b4d6 => 'Open settings';

  @override
  String get ui34462 => 'Enter manually';

  @override
  String get uif96641ba => 'Please select files to share first';

  @override
  String get ui79b86482 => 'Select nearby device';

  @override
  String get ui14c7dcec => 'Signed in with your account';

  @override
  String ui5f6451c1(String p0) {
    return 'Device $p0';
  }

  @override
  String get uiad97af38 => 'Waiting for the active connection.';

  @override
  String get uidb6dc985 => 'Batch cancelled by the user.';

  @override
  String ui24e3c7be(String p0) {
    return 'Skipped unreadable file: $p0';
  }

  @override
  String get uif5dcb0bb => 'Select friend';

  @override
  String get ui6d441aba => 'Local connection unavailable';

  @override
  String get ui9620257b =>
      'Select a nearby device on the same Wi-Fi or hotspot, or choose Internet.';

  @override
  String ui6e664a47(String p0) {
    return 'User with email $p0 not found';
  }

  @override
  String get ui567eaecc => 'Transfer rejected by recipient.';

  @override
  String get ui5717ee8e => 'Accepted request missing target device.';

  @override
  String get ui28765aea => 'No response from recipient.';

  @override
  String get uie1be7ddb => 'Folders are not supported here';

  @override
  String get uia55cd584 =>
      'Folder picking is available on mobile and desktop builds.';

  @override
  String get ui52b8bfaa => 'Folder is empty';

  @override
  String get uiaa3f8ce0 => 'Choose a folder that contains files to share.';

  @override
  String get ui58742b43 => 'Folder added';

  @override
  String uiec8c7db2(String p0, String p1) {
    return '$p0 files added from $p1.';
  }

  @override
  String uicc0eb1a(String p0) {
    return '$p0 duplicate files skipped';
  }

  @override
  String get ui835808fb => 'Transfer started';

  @override
  String ui856d5122(String p0, String p1) {
    return '$p0 files queued for $p1.';
  }

  @override
  String get ui300cf4c9 =>
      'Connect both devices to the same Wi-Fi or hotspot, or choose Internet.';

  @override
  String get uibdb86db1 => 'Pick files first';

  @override
  String get ui1d90bf8e =>
      'Choose one or more files before selecting a target.';

  @override
  String get ui894da8a3 => 'You must be signed in to send files';

  @override
  String get uiee3b7825 => 'Recent resend is unavailable here';

  @override
  String get ui7898aac4 =>
      'Use the regular picker to choose files in the browser.';

  @override
  String get uie6036a04 => 'Last file is no longer available';

  @override
  String ui4757389d(String p0) {
    return 'Choose another file to send to $p0.';
  }

  @override
  String get uie70470ef =>
      'Choose a device on the same Wi-Fi or hotspot, or use Internet.';

  @override
  String get ui8aca607b => 'Accepted on this device.';

  @override
  String get uid365c52f => 'Waiting for connection…';

  @override
  String get uia83cf3e4 => 'Sign in required';

  @override
  String get uifc27d663 => 'Please sign in before sending files.';

  @override
  String get ui141b4d41 => 'Verify your email first';

  @override
  String get ui82ed0536 => 'Check your inbox, verify your account, then retry.';

  @override
  String get uic66ecba3 => 'Evicted: maximum active remote transfers reached.';

  @override
  String get ui9710b1e6 => 'Transfer evicted';

  @override
  String ui222d636a(String p0) {
    return 'Maximum limit of $p0 active remote transfers reached. The oldest transfer was cancelled.';
  }

  @override
  String get uia20e7220 => 'Incoming file request';

  @override
  String get ui9396bdf6 => 'Saving to your selected folder.';

  @override
  String uif03a7352(String p0) {
    return 'This will stop $p0 and remove the current connection.';
  }

  @override
  String get ui7a1a59cc => 'Send to';

  @override
  String get ui792e2160 => 'Choose a recipient, then select files.';

  @override
  String ui31d6d95d(String p0) {
    return 'Choose a recipient for $p0.';
  }

  @override
  String get uic627bfbe => 'Change files';

  @override
  String get ui95bc003f => 'Search recipients';

  @override
  String get ui301a1bca => 'Nearby';

  @override
  String get ui17b9f9c => 'My devices';

  @override
  String get ui2db80312 => 'Direct Wi-Fi receiving unavailable';

  @override
  String get uif71092f2 =>
      'This device could not start its local transfer server, so other devices cannot send to it over Wi-Fi directly. Internet transfers still work.';

  @override
  String get uid740be84 => 'Route: LAN socket';

  @override
  String get ui44cad7a6 => 'Saved on this device over LAN.';

  @override
  String get uif9663874 => 'Skipped because the file already exists.';

  @override
  String get ui2b5d3fd5 => 'Saved on recipient device over LAN.';

  @override
  String ui32ab404a(String p0) {
    return 'LAN transfer failed: $p0';
  }

  @override
  String ui927195cc(String p0) {
    return 'Route: LAN socket | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return 'Route: LAN socket | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => 'Route: Nearby native';

  @override
  String get ui5e6f1bf1 => 'Saved on this device over nearby native.';

  @override
  String get ui2a951d42 => 'Incoming nearby file';

  @override
  String get ui48eddaf4 => 'Recipient rejected the nearby native transfer.';

  @override
  String get ui69cd4420 => 'Sign in again to use Nearby.';

  @override
  String get ui54878ff8 => 'Nearby needs this device to finish registering.';

  @override
  String get uif36a7f67 => 'Nearby could not start. Please try again.';

  @override
  String uic06fb671(String p0) {
    return 'Visible nearby for $p0';
  }

  @override
  String uib026ff84(String p0) {
    return 'Nearby could not start. $p0';
  }

  @override
  String get uif0447a17 =>
      'Connect to the same Wi-Fi or hotspot to use Local Share.';

  @override
  String get uic52d5021 => 'Nearby is ready.';

  @override
  String get ui3b79aa8 => 'Cancelled by receiver.';

  @override
  String get ui1a22b397 => 'Tap Retry to continue on the same local network.';

  @override
  String get ui584b2813 => 'Verify nearby device';

  @override
  String get uie526e4a9 => 'Code matches';

  @override
  String get uiaef49b77 => 'Nearby session expired';

  @override
  String get ui1172895a => 'Open Nearby sharing and try again.';

  @override
  String get uibff05de0 => 'Nearby unavailable';

  @override
  String get ui7dd1497a => 'Nearby transfer was declined';

  @override
  String get uic48aaa77 => 'Cancel Transfer?';

  @override
  String get ui76e862a => 'Keep going';

  @override
  String get ui8f6e8163 => 'Transfer failed';

  @override
  String get ui8e848f3 =>
      'The selected file could not be read in this session.';

  @override
  String get ui993a9730 => 'LAN';

  @override
  String get ui7bfbbbbc => 'Direct';

  @override
  String get uibeea5c62 => 'Relay';

  @override
  String get uic0cc603d => 'Balanced';

  @override
  String get uie7f50dc1 => 'LAN optimized';

  @override
  String get ui55e92233 => 'Relay optimized';

  @override
  String get uibecb56cc => 'Review the transfer on this device to continue.';

  @override
  String get ui8061cac0 => 'Incoming transfer';

  @override
  String ui66888157(String p0) {
    return '$p0 is ready to review.';
  }

  @override
  String get uieaf9dad1 => 'Direct connections only';

  @override
  String get uia966d0f0 =>
      'Relay servers are unreachable right now. Transfers will use direct connections and may fail on strict networks.';

  @override
  String uid66e00f2(String p0) {
    return 'Action needed: review $p0';
  }

  @override
  String ui75655f13(String p0) {
    return '$p0 wants to send you a file';
  }

  @override
  String get ui7f9bd4c => 'Could not receive this file';

  @override
  String get uia62c1875 => 'Could not send this file';

  @override
  String get uia4392345 => 'Receiving';

  @override
  String get ui83fd00e9 => 'Sending';

  @override
  String get uie84a8faf => 'Delivered';

  @override
  String get uiffb5b7dd => 'Waiting for the recipient to save';

  @override
  String get ui4d2c3701 => 'Alerts you when someone wants to send you files';

  @override
  String get ui5be345b4 => 'Shows files while they are being sent or received';

  @override
  String get ui1d2c3b8b => 'Finished transfers';

  @override
  String get uif92c11a3 => 'Tells you when a transfer finishes or fails';

  @override
  String get uiae17e2d0 => 'Live transfer updates';

  @override
  String get ui9d70a4 =>
      'Shows active transfers as a live update in the status bar';

  @override
  String get ui4f5a851d => 'Background transfers';

  @override
  String get ui8cc7feb0 =>
      'Keeps transfers running while Zap is in the background';

  @override
  String get ui682e977 => 'Other updates';

  @override
  String get uid5e1cfac => 'Other notifications from Zap';

  @override
  String get ui3ecdc898 => 'Transfer in progress';

  @override
  String get uid63ab2d5 => 'Keeping your transfer running in the background';

  @override
  String get ui9ddc09b => 'Saved on this device';

  @override
  String get uib3eed218 => 'Saved on recipient device';

  @override
  String get ui7d00138b => 'Transfer active on this device';

  @override
  String get uie51a102 => 'Transfer active to recipient';

  @override
  String get ui8877d311 => 'Open Zap to view this update';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 wants to send you \"$p1\"';
  }

  @override
  String get ui2ac7a3f9 => 'Preparing to receive';

  @override
  String get uif74cf0e => 'Preparing transfer';

  @override
  String get uic9854ac => 'Transfer declined';

  @override
  String get uidb2a1cea => 'Failed to accept transfer';

  @override
  String get uif7b0257e => 'Failed to decline transfer';

  @override
  String get ui4f748fdf => 'Transfer request';

  @override
  String get ui183bdd3 => 'Open Zap to continue accepting this transfer.';

  @override
  String get ui85d95242 => 'Open Zap to finish declining this request.';

  @override
  String get uicc29904e =>
      'Could not open the app in time. Please try sharing again.';

  @override
  String get uic5e1f8b => 'Wi-Fi direct unavailable — using internet route';

  @override
  String get ui126befb6 => 'Auto';

  @override
  String get ui8570d5 => 'Force direct';

  @override
  String get uid8ab261d => 'Force relay';

  @override
  String get ui7a9b0017 => 'Keep both';

  @override
  String get ui60d134c0 => 'Replace existing';

  @override
  String get ui75072687 => 'Skip duplicate';

  @override
  String get ui3d54363b => 'Authenticated connection ready.';

  @override
  String get uie030dc74 => 'Probe timed out.';

  @override
  String get ui9dd9ee2a => 'LAN upload failed after transfer started';

  @override
  String get ui28b223a8 => 'Local';

  @override
  String get uida0f373 => 'Remote';

  @override
  String get ui96668938 =>
      'Prefer a local connection, otherwise use the internet.';

  @override
  String get ui328845a1 =>
      'Use the same Wi-Fi or hotspot. No internet fallback.';

  @override
  String get ui2ea7ce3d =>
      'Use an internet connection to reach another device.';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return 'Failed to send \"$p0\" to $p1';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return 'Failed to receive \"$p0\" from $p1';
  }

  @override
  String get ui3352afdc => 'Pending';

  @override
  String get ui383a8dc6 => 'Awaiting acceptance';

  @override
  String get ui41d09a60 => 'Accepted';

  @override
  String get ui30e84ec7 => 'Connecting';

  @override
  String get uiabc58ffc => 'Transferring';

  @override
  String get uif47b555d => 'Recovering';

  @override
  String get uiec88aab2 => 'Completed';

  @override
  String get ui5579c3d4 => 'Failed';

  @override
  String get uia62b09bc => 'Cancelled';

  @override
  String get ui478d190e => 'Not verified';

  @override
  String get uic89721e5 => 'Verified';

  @override
  String get uicfc2598b => 'Verification failed';

  @override
  String get uife5bd142 => 'Verification skipped';

  @override
  String get uif7f62b49 => 'Later';

  @override
  String get ui8614a9ee => 'Enable';

  @override
  String get ui2e823442 => 'Receive';

  @override
  String get uic4e23f84 => 'Show QR code';

  @override
  String get ui3bc0e3b7 => 'Scan to connect';

  @override
  String get ui3dd0a1d9 =>
      'Pick a file, then send to another device on your account.';

  @override
  String get uie13c6bd0 =>
      'Scan first, then choose files only after a device is found.';

  @override
  String get uic0a8e29e => 'Choose a file, then send to one of your contacts.';

  @override
  String get ui2fce5efe => 'Let your own devices scan and connect quickly.';

  @override
  String get ui90344cd2 => 'Nearby receive stopped';

  @override
  String get uib3e104e6 =>
      'This device is no longer visible on the local network.';

  @override
  String get uid9b1545a => 'Nearby receive enabled';

  @override
  String get uidb25d2e4 =>
      'This device is visible on the same local network for 15 minutes.';

  @override
  String get ui37c9f0fa => 'Use internet';

  @override
  String get ui6a7bbb34 => 'Add friend';

  @override
  String get uiaff0c27f => 'Connection options';

  @override
  String get uiafa6c0a3 => 'Search again';

  @override
  String get uib46dd872 => 'This content could not be previewed.';

  @override
  String get ui658f3664 => 'Copy';

  @override
  String get ui173a8def => 'Open link';

  @override
  String get ui1ecc4ef9 => 'Could not open this link.';

  @override
  String get ui6d2a6275 =>
      'Your existing draft will be replaced with this text or link.';

  @override
  String get uiff76963e => 'Could not prepare this content. Please try again.';

  @override
  String get ui8cffd9d1 => 'Text or HTTP/HTTPS link';

  @override
  String get uif2d8afbf => 'Choose recipient';

  @override
  String get ui98bfff6f => 'Preparing';

  @override
  String get uic9450e48 => 'Waiting';

  @override
  String get ui299ee3d4 => 'Verifying';

  @override
  String get uied8ccc73 => 'Preparing secure channel';

  @override
  String get ui4a737cc6 => 'Waiting for peer confirmation';

  @override
  String get uib0a79728 => 'Moving files now';

  @override
  String get uic9bf778 => 'Running integrity checks';

  @override
  String get ui6dc68a8b => 'Receipt available in History';

  @override
  String get ui675d458e => 'Retry from action buttons';

  @override
  String get ui5207cfce => 'Resume or resend from History';

  @override
  String get ui59ec076 => 'An update is required to continue.';

  @override
  String get ui5edca568 => 'App is up to date.';

  @override
  String get ui40c424d6 => 'App update state is not loaded yet.';

  @override
  String get ui27b05f68 => 'Checking for updates';

  @override
  String get ui825b7695 => 'Update required';

  @override
  String get uibbbbda26 => 'Restart to update';

  @override
  String get ui676409df => 'Update available';

  @override
  String get ui889579c => 'Could not start update';

  @override
  String uib883fc60(String p0) {
    return 'Cloud function failed (HTTP $p0)';
  }

  @override
  String get ui4941342a =>
      'The operation timed out. Check connection and try again.';

  @override
  String get uia7c8539 => 'Network unavailable. Reconnect and retry.';

  @override
  String get ui20fb27c9 =>
      'Storage access failed. Check file availability and permissions.';

  @override
  String get ui79280c61 =>
      'Permission is required to continue. Update access settings.';

  @override
  String get ui7fc42596 =>
      'Service is temporarily unavailable. Try again shortly.';

  @override
  String get ui73a78f5c =>
      'Access was denied. Verify account permissions and retry.';

  @override
  String get ui4877bc61 => 'Authentication expired. Sign in again and retry.';

  @override
  String get uib61a81f9 =>
      'Unable to reach the service. Check connection and retry.';

  @override
  String get uibaf32f26 =>
      'Service is currently unavailable. Retry in a moment.';

  @override
  String get uib3e407d5 =>
      'Network issue detected. Check connection and retry.';

  @override
  String get ui6a8b7280 =>
      'Service is unavailable right now. Try again shortly.';

  @override
  String get ui4670fe76 =>
      'Invalid input or unsupported data. Please verify and retry.';

  @override
  String get uif7eb6dc4 => 'Timed out';

  @override
  String get uiddf203fe => 'Updates are unavailable in this build.';

  @override
  String get ui23ca2c1c =>
      'Use a Shorebird release build to test in-app updates.';

  @override
  String get uia96577a4 => 'App is already up to date.';

  @override
  String get uib37ba663 => 'Update available.';

  @override
  String get ui2ea337a6 =>
      'Patch size and download progress are not exposed by Shorebird yet.';

  @override
  String get ui429ca228 => 'Update downloaded successfully.';

  @override
  String ui4f0090fc(String p0) {
    return 'Patch $p0 is ready and will be applied after restart.';
  }

  @override
  String get uia7fb6121 => 'Restart the app to apply the downloaded patch.';

  @override
  String get uibe6379ec => 'A downloaded update is waiting to be applied.';

  @override
  String uidd414563(String p0) {
    return 'Patch $p0 is ready. Restart the app to finish updating.';
  }

  @override
  String get ui2aebbf4 => 'Restart the app to finish updating.';

  @override
  String get ui910d6c54 => 'Stack Trace:';

  @override
  String get uicb4844e6 => 'Reject';

  @override
  String get ui744f18ca => 'Accept selected';

  @override
  String uia8ce5bdf(String p0) {
    return 'Free space: $p0';
  }

  @override
  String get ui539307de => 'Downloads';

  @override
  String get uif8f3c436 => 'Other files';

  @override
  String get ui6749c5ea => 'Enter some text or a link.';

  @override
  String get ui403528f5 => 'Text must be 64 KiB or smaller.';

  @override
  String get uibafcdd26 => 'Enter a valid HTTP or HTTPS link.';

  @override
  String get ui93a27e55 => 'Reset failed';

  @override
  String get ui743c7de0 => 'Please try again.';

  @override
  String get uib62966b7 => 'Login failed';

  @override
  String get uibb5088ab => 'Resend failed';

  @override
  String get ui5a5fd5d => 'Try again soon.';

  @override
  String get ui6dc44571 => 'Refresh failed';

  @override
  String get uicd97d886 => 'Signup failed';

  @override
  String get uia57007d7 => 'Could not update name';

  @override
  String get uia636709e => 'Could not send logs';

  @override
  String get uiddf4f36b => 'Check storage access and retry.';

  @override
  String get ui68939bad => 'Could not clear logs';

  @override
  String get ui96b112a1 => 'Could not update settings';

  @override
  String get uif74b459a => 'Could not unblock user';

  @override
  String get ui433d7a46 => 'Could not accept the transfer request.';

  @override
  String get uidab04c8e => 'Please try cancelling again.';

  @override
  String get ui111d6118 => 'Failed to clear history';

  @override
  String get uid85891e0 => 'Could not remove item';

  @override
  String get ui37b532df => 'Could not prepare resend';

  @override
  String get ui659e4021 => 'Please check file availability and retry.';

  @override
  String get ui9a1e579f => 'Remote transfer failed';

  @override
  String get ui43abdc9 =>
      'Check connection and target availability, then retry.';

  @override
  String get ui4593fae8 => 'Failed to resolve user';

  @override
  String get ui6631dde3 => 'Check email and connection, then retry.';

  @override
  String get ui91d68789 => 'Failed to pick files';

  @override
  String get ui2194336e => 'Check storage access and try again.';

  @override
  String get ui939972b6 => 'Failed to pick folder';

  @override
  String get uif99572e0 => 'Check folder access permissions and retry.';

  @override
  String get ui6e13cbcb => 'Check connection and try sending again.';

  @override
  String get uiff9fd14e => 'Check recipient availability and retry.';

  @override
  String get ui5f8d9a4a => 'Nearby transfer could not start. Try again.';

  @override
  String get uia79b77ff => 'Could not reach target device. Retry in a moment.';

  @override
  String get ui55c5943a => 'Nearby transfer failed';

  @override
  String get uiebb598e8 =>
      'Ensure both devices are on the same network and retry.';

  @override
  String get ui5dd76094 =>
      'An unexpected error occurred. The team has been notified.';

  @override
  String get ui14515e31 => 'Unknown device';

  @override
  String get uicc810ae4 => 'Share copied link';

  @override
  String get ui27e1123 => 'Share copied text';

  @override
  String get ui4b0fd830 => 'Tap × to dismiss';

  @override
  String get uibbd12f21 => 'Direct device-to-device sharing';

  @override
  String get uib71d4612 =>
      'Select photos, videos, or folders to send directly to nearby devices or friends.';

  @override
  String get uicb7a044f => 'Visible to friends';

  @override
  String get uidbaec539 => 'Hidden — tap to go visible';

  @override
  String get uia9789e95 => 'Zap update';

  @override
  String get ui642d8934 => 'Update check';

  @override
  String get uiedd06259 => 'Version unavailable';

  @override
  String ui1609c444(String p0) {
    return 'Current version: $p0';
  }

  @override
  String get ui6f2c7466 => 'By continuing, you agree and accept our ';

  @override
  String get ui2526541f => 'Privacy Policy';

  @override
  String get uid63843d4 => 'Transfer at the speed of light';

  @override
  String get uic47c37c8 => 'Offline';

  @override
  String get uid0efcbee => 'Accept all';

  @override
  String get ui60937e5e => 'Decline all';

  @override
  String get uiccc53ed6 => 'Unfavorite';

  @override
  String get ui7c6c19ed => 'Favorite';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · Pending';
  }

  @override
  String get uic197c7e2 => 'Skip';

  @override
  String get ui1742fd3e => 'MacBook Pro';

  @override
  String get ui8d5a8c84 => 'Ready to receive';

  @override
  String get uif3e05a2c => 'Alex\'s Pixel 9';

  @override
  String get ui5f1c1daf => 'Same Wi-Fi network';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48 files · 4.8 GB';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'ProRes · 8.2 GB';

  @override
  String get uie427b7c => 'End-to-End Verified';

  @override
  String get ui959e38be => 'Safety Code: ';

  @override
  String get uic02ae80 => 'Transfers never leave your local network';

  @override
  String get ui694c5671 => '58 MB/s';

  @override
  String get uibdaa9426 => '3.2 GB of 4.5 GB';

  @override
  String get uife5eef91 => '18s remaining';

  @override
  String get uia143683f =>
      'This permanently deletes your account, profile, and transfer metadata. Type DELETE to unlock the final action.';

  @override
  String get ui819f3fe => 'Your data';

  @override
  String get uib307f160 =>
      'Generate a package containing your account settings and transfer metadata statistics.';

  @override
  String uic748bef3(String p0) {
    return 'Last requested $p0';
  }

  @override
  String get uib10d4f4e =>
      'Once you delete your account, there is no going back.';

  @override
  String get uia620b366 => 'Questions or Data Requests?';

  @override
  String get ui3d2097b4 => 'First setup';

  @override
  String get ui32e60e16 => 'I\'ll finish later';

  @override
  String get uib281961f => 'More things to try';

  @override
  String get ui603ef3f7 => 'Activity & Storage';

  @override
  String get ui6a180d15 => 'Manage files';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'Zap moved $p0 across $p1 transfers.';
  }

  @override
  String get ui7ca39490 => 'All systems active';

  @override
  String get ui77006e3e => 'System configuration';

  @override
  String get ui884edc85 => 'You are ready to send and receive files instantly.';

  @override
  String get ui72bb6e29 =>
      'Grant the required permissions below to enable nearby sharing.';

  @override
  String ui917dae9(String p0, String p1) {
    return '$p0 of $p1 configured';
  }

  @override
  String get ui7da450dc =>
      'Choose how Zap routes your connection and configure custom STUN/TURN servers.';

  @override
  String get uie352a53a => 'Minimize to tray';

  @override
  String get uief198661 => 'Quit app';

  @override
  String get uib4bb78d9 => 'Choose avatar';

  @override
  String get ui6e3c0713 => 'Choose background color';

  @override
  String get uif9528907 =>
      'Control the system permission separately from the three alert categories below.';

  @override
  String get ui97c1cc57 =>
      'System notifications are currently blocked, so these preferences will apply once permission is restored.';

  @override
  String get ui83fd046f => 'Email search visibility';

  @override
  String get ui1fc1a882 => 'Blocked people';

  @override
  String get ui4a4ae4ba => 'Nobody is blocked right now.';

  @override
  String get uic2c76cb1 => 'Edit';

  @override
  String get ui138f40b0 => 'Browse files';

  @override
  String get ui43efba47 => 'Choose photos, videos, documents, or archives';

  @override
  String get uif4acc73a => 'Ready for target selection';

  @override
  String get ui74a0ae7 => 'Build your send queue';

  @override
  String uid7a29917(String p0) {
    return '$p0 files are missing a path. Remove or replace them before sending.';
  }

  @override
  String get ui13d0aec => '0 files · 0 KB';

  @override
  String uic4eeaa73(String p0, String p1) {
    return '$p0 ready | $p1';
  }

  @override
  String get ui3bef723f => 'No details available';

  @override
  String get ui72a02209 => 'No media files found';

  @override
  String get ui927aaf9a => 'Failed to play video';

  @override
  String get uibcade02b => 'Analytics';

  @override
  String ui3826ddde(String p0) {
    return '$p0 selected';
  }

  @override
  String get ui2124c3c5 => '7-Day Volume';

  @override
  String uidfa4f7c7(String p0) {
    return 'Max: $p0';
  }

  @override
  String get uibba2a3f0 => 'Reveal';

  @override
  String get uiade3b28d => 'Delete file and history';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • $p1 File';
  }

  @override
  String get ui8300979f => 'Batch summary';

  @override
  String get uiee83229e => 'Transfer summary';

  @override
  String get uic5f11e28 => 'Transfer successful';

  @override
  String get ui1b927d2 => 'Sent to:';

  @override
  String get ui72ad2498 => 'Received from:';

  @override
  String get uib4a5eeab => 'Camera scanning unavailable';

  @override
  String get ui4bc33d06 =>
      'Enter the connection code shown on the other device to pair and send your files.';

  @override
  String get ui21350d43 => 'Connection established';

  @override
  String get uicba1427f => 'Scanning connection QR…';

  @override
  String get uid781bc61 => 'Can\'t show your code yet';

  @override
  String get ui9391d555 =>
      'Finishing setup for this device. Try again in a moment.';

  @override
  String get ui90a7e9cd =>
      'Sign in to Zap so nearby devices can verify it\'s really you.';

  @override
  String ui7d564449(String p0) {
    return 'Device: $p0';
  }

  @override
  String ui58007d04(String p0) {
    return 'User: $p0';
  }

  @override
  String get uifd349395 => 'No nearby devices are available right now';

  @override
  String get ui5808e843 => 'Local nearby';

  @override
  String get ui5c29b1fb => 'No friends found';

  @override
  String ui1cae4d3b(String p0) {
    return 'Auto-accepted from $p0 — transfer starting';
  }

  @override
  String ui6199fa64(String p0) {
    return 'Compare this code with $p0 before sending.';
  }

  @override
  String ui5455f616(String p0) {
    return 'Ask $p0 to confirm this code before receiving files.';
  }

  @override
  String ui4289de6b(String p0) {
    return 'Stop $p0 now? Partial data will be removed and the transfer will not resume.';
  }

  @override
  String get uif174705b => 'Enable status bar updates';

  @override
  String get ui1d350ed9 =>
      'See real-time file transfer progress directly in your status bar chip and ongoing notifications.';

  @override
  String get ui4da23db0 => 'Choose a recipient, then files';

  @override
  String get uib7833b1d => 'Pick files first, then choose where to send them.';

  @override
  String get ui5ba40b6c =>
      'Choose how other devices should send files to this device.';

  @override
  String get ui9a76fea7 => 'Active transfers';

  @override
  String get ui4e66f4c5 => 'No recipients available';

  @override
  String get ui18f82bd3 =>
      'Connect both devices to the same Wi-Fi or hotspot and open Zap. Local mode will not use an internet fallback.';

  @override
  String get uid3ffc33f =>
      'Connect both devices to the internet and open Zap. Add a friend or scan their QR code to connect.';

  @override
  String get ui76d1b7d7 =>
      'Open Zap on another device. Use the same Wi-Fi for a local connection, or add a friend to send over the internet.';

  @override
  String get ui8fd4cc07 => 'Recent activity';

  @override
  String get uia475d9f3 => 'See all';

  @override
  String get ui1b4eb2a => 'Automatic (recommended)';

  @override
  String get ui3e142d5e => 'Text';

  @override
  String get ui8e08e589 => 'Link';

  @override
  String ui7e289577(String p0, String p1) {
    return 'File $p0 of $p1';
  }

  @override
  String get uide98eb3e => 'This screen couldn\'t be shown:';

  @override
  String get uif1c67ab1 => 'Save to';

  @override
  String get uief87c8fb => 'If a file already exists';

  @override
  String get uic6e4fcbf =>
      'Future requests will use your saved folder and duplicate policy.';

  @override
  String ui3f51462b(String p0) {
    return 'Selected size: $p0';
  }

  @override
  String get ui823681e8 => 'Files to receive';

  @override
  String uie7855fa0(String p0, String p1) {
    return '$p0/$p1 selected';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return '$p0 files · $p1';
  }

  @override
  String get ui52f50eae => 'Home';

  @override
  String get ui6de87ae9 => 'Weak';

  @override
  String get ui82fa0d53 => 'Fair';

  @override
  String get ui7a8c7df8 => 'Good';

  @override
  String get uidad409a => 'Strong';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => 'Warm parchment light theme';

  @override
  String get ui55e3ba2f => 'Deep charcoal dark theme';

  @override
  String get uif6fe6860 => 'Pure OLED black';

  @override
  String get ui6a4179d8 => 'No extra permission needed';

  @override
  String get ui3966b4e5 =>
      'This device can show Zap alerts without a separate notification prompt.';

  @override
  String get ui59a6ebea => 'Notifications are on';

  @override
  String get uiab0ffc47 => 'Transfer alerts are enabled for this device.';

  @override
  String get uibdb15edc => 'Notifications are off';

  @override
  String get ui81aead6b =>
      'Turn them on to receive transfer requests and progress alerts.';

  @override
  String get ui3fe0ca70 => 'Blocked in system settings';

  @override
  String get uiea76c8ab =>
      'Open system settings to enable notifications again.';

  @override
  String get ui79d04770 => 'View history';

  @override
  String get ui4e4885ac => 'View receipt';

  @override
  String get ui5353e207 => 'Zap transfer';

  @override
  String get uid48ce16f => 'Preparing to receive…';

  @override
  String get uid6a53243 => 'Action needed on this device';

  @override
  String get ui67dde974 => 'Incoming request';

  @override
  String get ui444dd63a => 'Preparing to send';

  @override
  String get ui349f4172 => 'Outgoing transfer';

  @override
  String get uie6cbf045 => 'Connecting to sender';

  @override
  String get ui980aa8d3 => 'Connecting to recipient';

  @override
  String get ui1c282c33 => 'Accepted. Waiting for sender';

  @override
  String get ui92a54e06 => 'Waiting for approval';

  @override
  String get ui38be57e4 => 'Receiving on this device';

  @override
  String get ui5d93a339 => 'Sending to recipient';

  @override
  String get ui6e0a640c => 'Resuming receive';

  @override
  String get uif4f6d601 => 'Resuming send';

  @override
  String get uid285f18e => 'Saving to this device';

  @override
  String get uia613a292 => 'Waiting for recipient save confirmation';

  @override
  String get ui652ef2f5 => 'Finalizing receive';

  @override
  String get ui4a9494b6 => 'Finalizing send';

  @override
  String get ui699ef19 => 'Transfer complete';

  @override
  String get ui36df4431 => 'Existing file kept on this device';

  @override
  String get ui3bd2fc46 => 'Recipient kept the existing file';

  @override
  String get uia5d944ca => 'Transfer skipped';

  @override
  String get uia16b60bf => 'Could not save on this device';

  @override
  String get ui1cd10190 => 'Recipient could not save the file';

  @override
  String get ui5290260f => 'Transfer stopped';

  @override
  String get uid95075eb => 'Transfer update';

  @override
  String get ui9e437c74 => 'Queued';

  @override
  String get ui86e0e3ee => 'Finishing';

  @override
  String get uiSidebarExpand => 'Expand sidebar';

  @override
  String get uiSidebarCollapse => 'Collapse sidebar';

  @override
  String get uiManageSavedDevice => 'Manage saved device';

  @override
  String get uiRemoveSavedDevice => 'Remove saved device';

  @override
  String uiQueuePosition(String p0) {
    return 'Queue #$p0';
  }

  @override
  String get uiaf34335c => 'Internet';

  @override
  String get ui62fda38d => 'How it connects';

  @override
  String get ui4b91d34b => 'Use internet instead';

  @override
  String get uic5f1f3fb => 'Nearby when possible, otherwise over the internet.';

  @override
  String get ui982b5338 => 'Same Wi-Fi or hotspot only. No internet needed.';

  @override
  String get ui1b5b590f => 'Works anywhere both devices are online.';

  @override
  String get uie99bd022 => 'Looking for devices…';

  @override
  String get uie3f24339 => 'Open Zap on your other device, or add a friend.';

  @override
  String get uife31b3f8 => 'Open Zap on a device on the same Wi-Fi or hotspot.';

  @override
  String get ui13820c38 => 'Add a friend or scan their QR code to connect.';

  @override
  String get uifd8a0849 => 'Anything you send or receive shows up here.';

  @override
  String uif61870e7(String p0) {
    return '$p0 transfers in progress';
  }

  @override
  String get ui502b7d7a => 'Keep Zap open until this finishes';

  @override
  String get ui1aed6aaa =>
      'iOS pauses transfers about 30 seconds after you leave the app.';

  @override
  String get ui5d0f1e01 => 'Drop files to send';

  @override
  String get ui32d7a557 => 'Skipped';

  @override
  String get uif050c067 => 'Rejected';

  @override
  String get uid29421ef => 'No matches';

  @override
  String get uic7dd223e => 'Nothing matches your search or filters.';

  @override
  String get ui240d53c9 => 'Clear filters';

  @override
  String get ui4c107cc7 => 'Searching older transfers…';

  @override
  String get uie7c0775e => 'Today';

  @override
  String get ui93ae68c7 => 'Yesterday';

  @override
  String get uif0a1b2c3 => 'Select folder to share';

  @override
  String ui3c9d5e71(String p0) {
    return 'Skipped $p0 unreadable item(s)';
  }

  @override
  String ui7a2e4b90(String p0) {
    return 'Scanning folder… $p0 files';
  }

  @override
  String get uid4e6f803 =>
      'Share with your devices and friends over the internet.';

  @override
  String get uiSenderCancelled => 'Sender cancelled';

  @override
  String get uiChooseReceiveFolder => 'Choose where to save received files';

  @override
  String get uiVerifyEmailPending =>
      'Not verified yet. Open the link in the email we sent, then check again. It can take a minute, so check your spam folder too.';

  @override
  String get uiVerifyEmailWrongAddress => 'Wrong address?';

  @override
  String get uiVerifyEmailUseDifferent => 'Use a different email';

  @override
  String get uiTransferSendingNow => 'Sending…';

  @override
  String get uiTransferReceivingNow => 'Receiving…';

  @override
  String get uiTransferSending => 'Sending';

  @override
  String get uiTransferReceiving => 'Receiving';

  @override
  String uiTransferTimeLeft(String p0) {
    return 'About $p0 left';
  }

  @override
  String uiTransferToTarget(String p0) {
    return 'To $p0';
  }

  @override
  String uiTransferFromTarget(String p0) {
    return 'From $p0';
  }

  @override
  String get uiTransferWaitingForSender => 'Waiting for sender';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return 'Waiting for $p0 to send';
  }

  @override
  String get uiTransferFailedSendHint =>
      'The connection dropped before this file finished. You can send it again from History.';

  @override
  String get uiTransferFailedReceiveHint =>
      'The connection dropped before this file finished. Ask the sender to send it again.';

  @override
  String get uiTargetNearbyDevice => 'Nearby device';

  @override
  String get uiTargetOnYourNetwork => 'On your network';

  @override
  String get uiTargetCloseBy => 'Close by';

  @override
  String get uiTargetOpenZapOnDevice => 'Open Zap on this device';

  @override
  String get uiTargetOnYourWifi => 'On your Wi-Fi';

  @override
  String get uiTargetNotFoundNearby => 'Not found nearby yet';

  @override
  String get uiTargetOverInternet => 'Over the internet';

  @override
  String get uiTargetOfflineRequest => 'Offline · they\'ll get a request';

  @override
  String get uiTargetFriendFallback => 'Friend';

  @override
  String get uiTargetRoleMyDevice => 'My device';

  @override
  String get uiTargetAvailable => 'Available';

  @override
  String get uiModeAutoSummary =>
      'Connects automatically: nearby when possible, otherwise over the internet.';

  @override
  String get uiHotspotHelpLink => 'No Wi-Fi? Use a hotspot';

  @override
  String get uiHotspotHelpTitle => 'Share without Wi-Fi';

  @override
  String get uiHotspotHelpIntro =>
      'One phone\'s hotspot can be the network. Zap then sends straight between the two devices.';

  @override
  String get uiHotspotStepTurnOn =>
      'On one phone, turn on its mobile hotspot in Settings.';

  @override
  String get uiHotspotStepJoin =>
      'On the other device, join that hotspot\'s Wi-Fi network.';

  @override
  String get uiHotspotStepOpen =>
      'Open Zap on both. The other device appears under Nearby.';

  @override
  String get uiHotspotHelpNoData =>
      'Files sent this way do not use mobile data.';

  @override
  String get uiHotspotHelpDone => 'Got it';

  @override
  String uiPickerNoMatches(String p0) {
    return 'No one matches \"$p0\"';
  }

  @override
  String get uiFileCountOne => '1 file';

  @override
  String uiFileCountMany(String p0) {
    return '$p0 files';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return '1 file queued for $p0.';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return '1 file added from $p0.';
  }

  @override
  String get uiDuplicatesSkippedOne => '1 duplicate file skipped';

  @override
  String get uiMissingPathOne =>
      '1 file is missing a path. Remove or replace it before sending.';

  @override
  String get uiPickerNoOneYet => 'No one to send to yet';

  @override
  String get uiSelectionDirectPicks => 'Picked files';

  @override
  String get uiSelectionRootFolder => 'Top folder';

  @override
  String get uiCancelAll => 'Cancel all';

  @override
  String get uiCancelAllTitle => 'Cancel all transfers?';

  @override
  String uiCancelAllBody(String p0) {
    return '$p0 running transfers will stop.';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 of $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return 'Friends can receive up to $p0 per send over the internet. Your own devices can take more.';
  }

  @override
  String get uiDropToAddFiles => 'Drop to add files';

  @override
  String get uiBrowseOrDropFiles =>
      'Drop files here, or choose photos, videos, documents, or archives';

  @override
  String get uiUndo => 'Undo';

  @override
  String get uiSelectionClearedOne => 'Removed 1 file from your selection';

  @override
  String uiSelectionClearedMany(String p0) {
    return 'Removed $p0 files from your selection';
  }

  @override
  String uiDurationSeconds(String p0) {
    return '$p0 s';
  }

  @override
  String uiDurationMinutes(String p0) {
    return '$p0 min';
  }

  @override
  String uiDurationHours(String p0) {
    return '$p0 h';
  }

  @override
  String uiNavItemWithCount(String p0, String p1) {
    return '$p0, $p1 new';
  }

  @override
  String get uiSignOut => 'Sign out';

  @override
  String get uiHandleRules =>
      'Usernames can only contain letters, numbers, and underscores (3-20 chars)';

  @override
  String get uiHandleAvailable => 'Available';

  @override
  String get uiHandleTaken => 'That handle is taken';

  @override
  String get uiHandleCheckFailed => 'Could not check availability. Try again.';

  @override
  String get uiRestartApp => 'Restart app';

  @override
  String get uiZapUser => 'Zap user';

  @override
  String get uiSetupFilesReady => 'File picker is ready to use.';

  @override
  String get uiSetupNoSetupNeeded => 'No setup needed';

  @override
  String get uiSetupCameraWeb =>
      'Your browser asks for camera access when you scan.';

  @override
  String get uiSetupCameraReady => 'Looking official already!';

  @override
  String get uiSetupNearbyTitle => 'Nearby sharing';

  @override
  String get uiSetupNearbyReady => 'Zap can find phones around you.';

  @override
  String get uiSetupNotificationsReady => 'Transfer alerts enabled!';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '~ $p0 sec';
  }

  @override
  String get uiChecklistAllActive => 'All systems active!';

  @override
  String get uiChecklistHalfway => 'More than halfway there!';

  @override
  String get uiChecklistGreatStart => 'Great start! Keep going.';

  @override
  String get uiChecklistAlreadyDone => 'Already done';

  @override
  String get uiSaveFolderIos =>
      'Saving to the app documents folder (managed by iOS)';

  @override
  String get uiSaveFolderAndroid =>
      'Saving to Downloads/Zap (managed by Android)';

  @override
  String get uiChooseDefaultReceiveFolder => 'Choose default receive folder';

  @override
  String get uiSaveFolderWeb => 'Downloads are saved by your browser.';

  @override
  String get uiAnalyticsTitle => 'Help us improve the product';

  @override
  String get uiAnalyticsSubtitle =>
      'Share anonymous connection and performance data';

  @override
  String get uiUpdatePreferenceSaveFailed =>
      'Could not save update preference. Please try again.';

  @override
  String get uiDiscoveryOn => 'People can now find you by username';

  @override
  String get uiDiscoveryOff => 'Username discovery turned off';

  @override
  String get uiVisibilityUpdated => 'Visibility updated';

  @override
  String get uiFriendRequestsOn => 'Friend requests turned on';

  @override
  String get uiFriendRequestsOff => 'Friend requests turned off';

  @override
  String get uiPresenceOnline => 'You appear online to friends';

  @override
  String get uiPresenceOffline => 'You now appear offline';

  @override
  String get uiTurnOnNotifications => 'Turn on notifications';

  @override
  String get uiOpenSystemSettings => 'Open system settings';

  @override
  String get uiNoDevicesFound => 'No devices found';

  @override
  String get uiFriendRequestSent => 'Request sent';

  @override
  String get uiFriendRequestReceived => 'Request received';

  @override
  String get uiNoPendingRequests => 'No pending requests';

  @override
  String get uiNoPendingRequestsBody => 'New requests will show up here.';

  @override
  String get uiAddFirstFriend => 'Add your first friend';

  @override
  String get uiAddFirstFriendBody =>
      'Share files over the internet with people you trust.';

  @override
  String uiIncomingRequestFrom(String p0) {
    return 'Incoming request • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => 'Remove saved device?';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return 'Remove “$p0” from your device list? It will appear again if you open Zap on that device.\n\nLast active: $p1';
  }

  @override
  String get uiSavedDeviceRemoved => 'Saved device removed';

  @override
  String get uiRemoveDeviceFailed =>
      'Could not remove device. Please try again.';

  @override
  String uiSentToPeer(String p0) {
    return 'Sent to $p0';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return 'Received from $p0';
  }

  @override
  String get uiDismissPreview => 'Dismiss preview';

  @override
  String get uiCategoryMusicAudio => 'Music & Audio';

  @override
  String get uiCategoryDocuments => 'Documents';

  @override
  String get uiCategoryArchives => 'Archives';

  @override
  String get uiTransferWasCancelled => 'Transfer was cancelled.';

  @override
  String get uiTransferFailedToComplete => 'Transfer failed to complete.';

  @override
  String get uiInvalidQrCode => 'Invalid QR code';

  @override
  String get uiFileSendFailed => 'File send failed';

  @override
  String get uiNoNotificationsYet => 'No notifications yet';

  @override
  String get uiNoNotificationsBody =>
      'Transfer updates and friend requests will appear here.';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0 on';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0 off';
  }

  @override
  String get uiGreetingAnonymous => 'Hey there';

  @override
  String uiGreetingNamed(String p0) {
    return 'Hey, $p0';
  }

  @override
  String get uiKeychainError =>
      'Zap could not access secure Keychain storage. Install the latest Mac build and approve macOS Keychain access if prompted.';

  @override
  String get uiDesktopUpdateTitle => 'App updates';

  @override
  String get uiDesktopUpdatePreference => 'Update preference';

  @override
  String get uiDesktopUpdateManual => 'Manual checks only';

  @override
  String get uiDesktopUpdateNotify => 'Notify me at startup';

  @override
  String get uiDesktopUpdateAutomatic => 'Install automatically at startup';

  @override
  String get uiDesktopUpdateCheck => 'Check for updates';

  @override
  String get uiDesktopUpdateInstall => 'Install and restart';

  @override
  String get uiDesktopUpdateCancel => 'Cancel pending update';

  @override
  String get uiDesktopUpdateDescription =>
      'Startup checks repeat every 6 hours while Zap is running. Updates wait for active transfers to finish.';

  @override
  String get uiDesktopUpdateManualDescription =>
      'Zap checks only when you choose Check for updates. Installation waits for active transfers to finish.';

  @override
  String get uiDesktopUpdateUnconfigured =>
      'Updates are unavailable in this build. Install an official release.';

  @override
  String get uiDesktopUpdateAvailableTitle => 'A Zap update is available';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'Zap $p0 is ready. Open Settings → App updates to install.';
  }

  @override
  String get uiDesktopUpdateIdle => 'Check when you are ready.';

  @override
  String get uiDesktopUpdateChecking => 'Checking for updates…';

  @override
  String get uiDesktopUpdateCurrent => 'You have the latest version.';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return 'Version $p0 is available.';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return 'Downloading update… $p0%';
  }

  @override
  String get uiDesktopUpdateWaiting =>
      'Update downloaded. Waiting for transfers to finish before restarting.';

  @override
  String get uiDesktopUpdateInstalling => 'Installing update. Zap will reopen…';

  @override
  String get uiDesktopUpdateReadOnly =>
      'Move Zap to a writable Applications folder, then try the update again.';

  @override
  String get uiDesktopUpdateFailed =>
      'The update could not be completed. Check your connection and try again.';

  @override
  String get uiChecklistGetStarted => 'Let\'s get you set up!';

  @override
  String get uiThemeMatchDevice => 'Match device';

  @override
  String get uiThemeMatchDeviceHint => 'Light or dark, following your device';

  @override
  String get uiLanguageMatchDevice => 'Device language';

  @override
  String get uiRiskyFilesWarning =>
      'Some files can run code on your device (for example .apk or .exe). Only accept them if you trust the sender.';

  @override
  String uiTransferFromSender(String p0) {
    return 'From $p0';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return 'Always accept from $p0';
  }

  @override
  String get uiSomeone => 'Someone';

  @override
  String get uiThisFriend => 'this friend';

  @override
  String get uiDeclineFailed => 'Couldn\'t decline the request';

  @override
  String get uiShareUsageDataTitle => 'Share usage data?';

  @override
  String get uiShareUsageDataBody =>
      'Anonymous crash reports and usage stats help us fix bugs. Your files are never included. You can change this anytime in Settings.';

  @override
  String get uiNotNow => 'Not now';

  @override
  String get uiAllow => 'Allow';

  @override
  String get uiOpenWithDefaultApp => 'Open with the default app';

  @override
  String get uiSendWithAnotherApp => 'Send with another app';

  @override
  String get uiSendRequest => 'Send request';

  @override
  String get uiResendMessageCopied => 'Message copied. Paste it to the sender.';

  @override
  String get uiCopyResendRequest => 'Copy resend request';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0, \"$p1\" did not finish arriving on my side. Could you send it again? Zap continues from where it stopped.';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return '\"$p0\" did not finish arriving on my side. Could you send it again? Zap continues from where it stopped.';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return 'Ask $p0 to send it again.';
  }

  @override
  String get uiConnectionDroppedBeforeFinish =>
      'The connection dropped before this file finished.';

  @override
  String get uiStalled => 'Stalled';

  @override
  String get uiCalculating => 'Calculating…';

  @override
  String get uiBulkRemovedOne => '1 removed from history';

  @override
  String uiBulkRemovedOther(String p0) {
    return '$p0 removed from history';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return '$p0 removed, $p1 failed';
  }

  @override
  String get uiBulkSkippedOne => '1 skipped: file no longer on this device';

  @override
  String uiBulkSkippedOther(String p0) {
    return '$p0 skipped: files no longer on this device';
  }

  @override
  String get uiSearchHistory => 'Search history';

  @override
  String get uiSharedStat => 'Shared';

  @override
  String get uiFileKindImage => 'Image';

  @override
  String get uiFileKindVideo => 'Video';

  @override
  String get uiFileKindDocument => 'Document';

  @override
  String get uiFileKindArchive => 'Archive';

  @override
  String get uiFileKindFile => 'File';

  @override
  String get uiSelect => 'Select';

  @override
  String get uiReview => 'Review';

  @override
  String get uiWaitingForYourDecision => 'Waiting for your decision';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      'Local connection unavailable. Choose a nearby device on the same Wi-Fi or use Internet.';

  @override
  String get uiCouldNotSignOut => 'Could not sign out. Try again.';

  @override
  String get uiAddFriendCodeOnlyId =>
      'This code only has an ID. Ask them to share their @handle, then search for it here.';

  @override
  String get uiAddFriendScanMismatch =>
      'This person does not match the scanned code. No request was sent.';

  @override
  String uiAddPersonTitle(String p0) {
    return 'Add $p0?';
  }

  @override
  String get uiAddPersonBody =>
      'Zap will send them a friend request. Check that this is the right person.';

  @override
  String get uiFriendCodeScanHint =>
      'This is a friend code. Use Find people to add friends.';

  @override
  String get uiTorchOff => 'Turn flashlight off';

  @override
  String get uiTorchOn => 'Turn flashlight on';

  @override
  String get uiShareConnectionLink => 'Share connection link';

  @override
  String get uiQrConnectLabel => 'QR code to connect with this device';

  @override
  String uiInternetLimitBanner(String p0) {
    return 'Over $p0: send over Wi-Fi or nearby, or it will fail on the internet route.';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return 'Not enough space in $p0: choose another folder.';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return 'Cannot save to $p0: choose another folder.';
  }

  @override
  String get uiYou => 'You';

  @override
  String get uiAdd => 'Add';

  @override
  String get uiYourEmail => 'your email';

  @override
  String get uiAboutLegalese => '© 2026 Zap Authors';

  @override
  String get uiDeleteConfirmPhrase => 'DELETE';

  @override
  String uiTypePhrase(String p0) {
    return 'Type $p0';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return 'This permanently deletes your account, profile, and transfer metadata. Type $p0 to unlock the final action.';
  }
}
