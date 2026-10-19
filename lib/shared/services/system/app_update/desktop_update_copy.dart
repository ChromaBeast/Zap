import 'package:zap/l10n/app_copy.dart';
import 'desktop_update_service.dart';

/// Desktop updater copy, including messages used before localization is mounted.
class DesktopUpdateCopy {
  static String _text(String en, String hi) =>
      AppCopy.language.startsWith('hi') ? hi : en;
  static String get title => _text('App updates', 'ऐप अपडेट');
  static String get preference => _text('Update preference', 'अपडेट की पसंद');
  static String mode(DesktopUpdateMode mode) => switch (mode) {
        DesktopUpdateMode.manual =>
          _text('Manual checks only', 'केवल मैन्युअल जाँच'),
        DesktopUpdateMode.notify =>
          _text('Notify me at startup', 'शुरू होने पर बताएँ'),
        DesktopUpdateMode.automatic => _text('Install automatically at startup',
            'शुरू होने पर अपने आप इंस्टॉल करें'),
      };
  static String get check => _text('Check for updates', 'अपडेट जाँचें');
  static String get install =>
      _text('Install and restart', 'इंस्टॉल करें और फिर खोलें');
  static String get cancel =>
      _text('Cancel pending update', 'लंबित अपडेट रद्द करें');
  static String get description => _text(
      'Startup checks repeat every 6 hours while Zap is running. '
          'Updates wait for active transfers to finish.',
      'ज़ैप चलने पर हर 6 घंटे में फिर जाँच होगी। '
          'अपडेट चालू ट्रांसफर पूरे होने तक इंतज़ार करेंगे।');
  static String get manualDescription => _text(
      'Zap checks only when you choose Check for updates. '
          'Installation waits for active transfers to finish.',
      'ज़ैप केवल आपके अपडेट जाँचें चुनने पर जाँच करता है। '
          'इंस्टॉल करने से पहले चालू ट्रांसफर पूरे होने का इंतज़ार होगा।');
  static String get unconfigured => _text(
      'Updates are unavailable in this build. Install an official release.',
      'इस बिल्ड में अपडेट उपलब्ध नहीं हैं। आधिकारिक रिलीज़ इंस्टॉल करें।');
  static String get availableTitle =>
      _text('A Zap update is available', 'ज़ैप का अपडेट उपलब्ध है');
  static String availableBody(String version) => _text(
      'Zap $version is ready. Open Settings → App updates to install.',
      'ज़ैप $version उपलब्ध है। सेटिंग्स → ऐप अपडेट से इंस्टॉल करें।');
  static String status(DesktopUpdateService service) {
    final version = service.release?.version.toString() ?? '';
    return switch (service.status) {
      DesktopUpdateStatus.idle =>
        _text('Check when you are ready.', 'जब चाहें अपडेट जाँचें।'),
      DesktopUpdateStatus.checking =>
        _text('Checking for updates…', 'अपडेट जाँचे जा रहे हैं…'),
      DesktopUpdateStatus.current =>
        _text('You have the latest version.', 'आपके पास नया संस्करण है।'),
      DesktopUpdateStatus.available =>
        _text('Version $version is available.', 'संस्करण $version उपलब्ध है।'),
      DesktopUpdateStatus.downloading => _text(
          'Downloading update… ${(service.progress * 100).round()}%',
          'अपडेट डाउनलोड हो रहा है… ${(service.progress * 100).round()}%'),
      DesktopUpdateStatus.waiting => _text(
          'Update downloaded. Waiting for transfers to finish before restarting.',
          'अपडेट डाउनलोड हो गया। फिर खोलने से पहले ट्रांसफर पूरे होने का इंतज़ार है।'),
      DesktopUpdateStatus.installing => _text(
          'Installing update. Zap will reopen…',
          'अपडेट इंस्टॉल हो रहा है। ज़ैप फिर खुलेगा…'),
      DesktopUpdateStatus.failed
          when service.error?.contains('read_only_installation') ?? false =>
        _text(
            'Move Zap to a writable Applications folder, then try the update again.',
            'ज़ैप को लिखने योग्य Applications फ़ोल्डर में ले जाएँ, फिर अपडेट करें।'),
      DesktopUpdateStatus.failed => _text(
          'The update could not be completed. Check your connection and try again.',
          'अपडेट पूरा नहीं हो सका। कनेक्शन जाँचें और फिर कोशिश करें।'),
    };
  }
}
