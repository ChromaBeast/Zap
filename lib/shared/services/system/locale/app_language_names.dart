/// Native display names for the languages Zap ships, in picker order.
///
/// Names stay in their own script so people can find their language
/// whatever the current UI language is. Keep in sync with lib/l10n/*.arb.
const appLanguageNames = <String, String>{
  'en': 'English',
  'es': 'Español',
  'pt': 'Português',
  'fr': 'Français',
  'de': 'Deutsch',
  'id': 'Bahasa Indonesia',
  'tr': 'Türkçe',
  'ru': 'Русский',
  'ar': 'العربية',
  'hi': 'हिंदी',
  'bn': 'বাংলা',
  'zh': '简体中文',
  'ja': '日本語',
};

/// The native name for [code], falling back to English.
String appLanguageName(String code) =>
    appLanguageNames[code] ?? appLanguageNames['en']!;
