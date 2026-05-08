import os, re, json
root = r"c:\Projects\zap"
lib = os.path.join(root, 'lib')
# collect dart files
dart_files = []
for dirpath, dirs, files in os.walk(lib):
    for f in files:
        if f.endswith('.dart'):
            full = os.path.join(dirpath, f)
            rel = os.path.relpath(full, lib).replace('\\','/')
            dart_files.append((full, rel))

# read all dart file contents
contents = {}
for full, rel in dart_files:
    try:
        with open(full, 'r', encoding='utf-8') as fh:
            contents[rel] = fh.read()
    except Exception as e:
        contents[rel] = ''

# For each file, check if referenced by any import in contents
unreferenced = []
for full, rel in dart_files:
    pkg_path = 'package:zap/' + rel
    filename = os.path.basename(rel)
    found = False
    for other_rel, text in contents.items():
        # skip self
        if other_rel == rel:
            continue
        if pkg_path in text:
            found = True
            break
        # check relative import occurrences ending with filename
        if re.search(r"import\s+['\"]([^'\"]*%s)['\"]" % re.escape(filename), text):
            # crude check: assume this filename corresponds
            found = True
            break
    if not found:
        unreferenced.append(rel)

# Filter out generated files and obvious entrypoints
filtered = [p for p in unreferenced if not p.endswith('.g.dart') and not p.endswith('.freezed.dart') and 'bootstrap' not in p and 'main.dart' not in p]
filtered.sort()
out = {'total_dart_files': len(dart_files), 'unreferenced_count': len(filtered), 'unreferenced_samples': filtered[:200]}
print(json.dumps(out, indent=2))
