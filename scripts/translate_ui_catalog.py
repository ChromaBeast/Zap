"""Translate static UI catalog entries; never sends file/user content.

Uses the public Google Translate text endpoint. Existing approved translations
are retained. Review the resulting ARB diff before publishing.
"""
import concurrent.futures
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")
root = Path(__file__).resolve().parent.parent
inventory = json.loads((root / "scripts/ui_translation_inventory.json").read_text(encoding="utf-8"))
hindi_path = root / "lib/l10n/app_hi.arb"
hindi = json.loads(hindi_path.read_text(encoding="utf-8"))
english = json.loads((root / "lib/l10n/app_en.arb").read_text(encoding="utf-8"))


def translate(text):
    tokens = re.findall(r"\{p\d+\}", text)
    protected = text
    for index, token in enumerate(tokens):
        protected = protected.replace(token, f"ZAPARG{index:03}ZAP", 1)
    query = urllib.parse.urlencode({"client": "gtx", "sl": "en", "tl": "hi", "dt": "t", "q": protected})
    request = urllib.request.Request("https://translate.googleapis.com/translate_a/single?" + query,
                                     headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(request, timeout=30) as response:
        raw = json.load(response)
    result = "".join(item[0] for item in raw[0] if item[0])
    for index, token in enumerate(tokens):
        marker = f"ZAPARG{index:03}ZAP"
        if marker not in result:
            raise ValueError("translation did not preserve interpolation")
        result = result.replace(marker, token)
    if set(re.findall(r"\{p\d+\}", result)) != set(tokens):
        raise ValueError("placeholder mismatch")
    return result


def task(item):
    key, text = item
    for attempt in range(3):
        try:
            return key, translate(text)
        except Exception as error:
            if attempt == 2:
                return key, error


pending = [(key, text) for key, text in inventory.items() if key not in hindi]
failed = []
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
    for index, (key, translation) in enumerate(pool.map(task, pending), 1):
        if isinstance(translation, Exception):
            failed.append(key)
        else:
            hindi[key] = translation
            if "@" + key in english:
                hindi["@" + key] = english["@" + key]
        if index % 50 == 0:
            hindi_path.write_text(json.dumps(hindi, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            print(f"Translated {index}/{len(pending)} entries ({len(failed)} need review)", flush=True)
hindi_path.write_text(json.dumps(hindi, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"Finished. Entries requiring manual translation: {failed}", flush=True)
sys.exit(bool(failed))
