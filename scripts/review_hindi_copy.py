"""Apply reviewed terminology to the Hindi catalog without touching wire data."""
import json
from pathlib import Path

root = Path(__file__).resolve().parent.parent
english = json.loads((root / 'lib/l10n/app_en.arb').read_text(encoding='utf-8'))
file = root / 'lib/l10n/app_hi.arb'
hindi = json.loads(file.read_text(encoding='utf-8'))
reviewed = {
    'Zap': 'ज़ैप', 'Back': 'वापस', 'Close': 'बंद करें', 'Cancel': 'रद्द करें',
    'Send': 'भेजें', 'Copy': 'कॉपी करें', 'Open link': 'लिंक खोलें',
    'Username': 'यूज़रनेम', 'Choose your username': 'अपना यूज़रनेम चुनें',
    'Username saved': 'यूज़रनेम सेव हो गया', 'Username no longer available': 'यह यूज़रनेम अब उपलब्ध नहीं है',
    'Use 3–20 letters, numbers, or underscores': '3–20 अंग्रेज़ी अक्षर, अंक या अंडरस्कोर इस्तेमाल करें',
    'Choose an available username': 'कोई उपलब्ध यूज़रनेम चुनें',
    'A unique username lets friends find you in Zap.': 'आपका यूज़रनेम दोस्तों को ज़ैप में आपको खोजने में मदद करता है।',
    'Settings': 'सेटिंग्स', 'Friends': 'दोस्त', 'History': 'इतिहास', 'Continue': 'आगे बढ़ें',
    'Send text or link': 'टेक्स्ट या लिंक भेजें', 'Share notes and links': 'नोट और लिंक साझा करें',
    'Text': 'टेक्स्ट', 'Link': 'लिंक', 'Text or HTTP/HTTPS link': 'टेक्स्ट या HTTP/HTTPS लिंक',
    'Choose recipient': 'प्राप्तकर्ता चुनें', 'Enter some text or a link.': 'टेक्स्ट या लिंक डालें।',
    'Text must be 64 KiB or smaller.': 'टेक्स्ट का आकार 64 KiB या उससे कम होना चाहिए।',
    'Enter a valid HTTP or HTTPS link.': 'एक मान्य HTTP या HTTPS लिंक डालें।',
    'This content could not be previewed.': 'इस सामग्री का प्रीव्यू नहीं दिखाया जा सका।',
    'Desktop behavior': 'डेस्कटॉप व्यवहार', 'When closing Zap': 'ज़ैप की विंडो बंद करने पर',
    'Minimize to tray': 'सिस्टम ट्रे में रखें', 'Quit app': 'ऐप बंद करें',
    'Start with Windows': 'Windows के साथ शुरू करें',
    'Add Zap to Explorer’s Send to menu': 'Explorer के Send to मेनू में ज़ैप जोड़ें',
    'Connection options': 'कनेक्शन के विकल्प', 'Automatic (recommended)': 'अपने आप चुनें (अनुशंसित)',
    'Advanced connection settings': 'कनेक्शन की उन्नत सेटिंग्स',
    'Replace selected files?': 'चुनी गई फ़ाइलें बदलें?', 'Replace': 'बदलें',
    'Quit Zap?': 'ज़ैप बंद करें?', 'Quit': 'बंद करें',
    'Sharing is not ready. Please try again.': 'साझा करने की सुविधा अभी तैयार नहीं है। फिर से कोशिश करें।',
    'Send files': 'फ़ाइलें भेजें', 'Receive files': 'फ़ाइलें प्राप्त करें',
    'Copied to clipboard': 'क्लिपबोर्ड पर कॉपी हो गया',
    'Email': 'ईमेल', 'Password': 'पासवर्ड', 'Sign in': 'साइन इन करें',
    'Create account': 'खाता बनाएँ', 'Show password': 'पासवर्ड दिखाएँ', 'Hide password': 'पासवर्ड छिपाएँ',
    'English': 'English', 'Select language': 'भाषा चुनें',
    'Completed': 'पूरा हुआ', 'Cancelled': 'रद्द किया गया', 'Failed': 'असफल',
    'Preparing': 'तैयारी हो रही है', 'Waiting': 'इंतज़ार हो रहा है',
    'Transferring': 'ट्रांसफर चल रहा है', 'Verifying': 'जाँच हो रही है',
}
for key, text in english.items():
    if isinstance(text, str) and text in reviewed:
        hindi[key] = reviewed[text]
file.write_text(json.dumps(hindi, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
