"""Remove migration-only keys that are no longer referenced by Dart sources."""
import json
import re
from pathlib import Path
root = Path(__file__).resolve().parent.parent
used = set()
for file in (root / 'lib').rglob('*.dart'):
    if '/l10n/' not in file.as_posix() and not re.search(r'\.(g|freezed|mocks)\.dart$', file.name):
        used.update(re.findall(r'''AppCopy\.text\(['"](ui[0-9a-f]+)['"]''', file.read_text(encoding='utf-8')))
for locale in ['en', 'hi']:
    file = root / f'lib/l10n/app_{locale}.arb'
    catalog = json.loads(file.read_text(encoding='utf-8'))
    result = {key: value for key, value in catalog.items()
              if not key.lstrip('@').startswith('ui') or key.lstrip('@') in used}
    temporary = file.with_suffix('.arb.tmp')
    temporary.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    temporary.replace(file)
print(f'{len(used)} referenced UI messages retained.')
