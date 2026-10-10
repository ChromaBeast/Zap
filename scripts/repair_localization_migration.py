"""Restore literal wire selectors and collapse accidental nested copy lookups."""
import json
import re
from pathlib import Path

root = Path(__file__).resolve().parent.parent
catalog = json.loads((root / 'lib/l10n/app_en.arb').read_text(encoding='utf-8'))
single = r"AppCopy\.text\('([^']+)'\)"


def original(key):
    value = catalog.get(key, key)
    while value in catalog and value.startswith('ui'):
        value = catalog[value]
    return value


def literal(key):
    # JSON double quotes are valid Dart string literals for these selectors.
    return json.dumps(original(key), ensure_ascii=False).replace('$', r'\$')


for file in (root / 'lib').rglob('*.dart'):
    if '/l10n/' in file.as_posix() or re.search(r'\.(g|freezed|mocks)\.dart$', file.name):
        continue
    text = file.read_text(encoding='utf-8')
    previous = text
    nested = r"AppCopy\.text\(AppCopy\.text\('([^']+)'\)\)"
    while re.search(nested, text):
        text = re.sub(nested, lambda m: 'AppCopy.text(' + json.dumps(catalog[m[1]]) + ')', text)
    # Restore patterns, map keys and comparisons. They are data, not UI copy.
    calls = r'''AppCopy\.text\(['"]([^'"]+)['"]\)'''
    text = re.sub(calls + r'(\s*(?:=>|:))', lambda m: literal(m[1]) + m[2], text)
    text = re.sub(r'(\bcase\s+)' + calls, lambda m: m[1] + literal(m[2]), text)
    text = re.sub(r'((?:==|!=)\s*)' + calls, lambda m: m[1] + literal(m[2]), text)
    text = re.sub(calls + r'(\s*(?:==|!=))', lambda m: literal(m[1]) + m[2], text)
    if text != previous:
        file.write_text(text, encoding='utf-8')
