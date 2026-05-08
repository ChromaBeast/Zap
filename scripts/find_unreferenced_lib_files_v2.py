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

# For each file, check if referenced by any import or part in contents
unreferenced = []
for full, rel in dart_files:
    pkg_path = 'package:zap/' + rel
    filename = os.path.basename(rel)
    found = False
    for other_rel, text in contents.items():
        if other_rel == rel:
            continue
        if pkg_path in text:
            found = True
            break
        # import by filename or relative path
        if re.search(r"import\s+['\"][^'\"]*%s['\"]" % re.escape(filename), text):
            found = True
            break
        # part directive
        if re.search(r"part\s+['\"][^'\"]*%s['\"]" % re.escape(filename), text):
            found = True
            break
        # part of (file itself may be part of a library, consider that referenced)
    if not found:
        # check if file contains 'part of' -> then it's included via part of, but still needs a parent. We'll not treat 'part of' files as root referenced.
        txt = contents.get(rel,'')
        if re.search(r"part of\s+", txt):
            # assume referenced by its library parent and skip marking unreferenced
            continue
        unreferenced.append(rel)

# Filter out generated files and obvious entrypoints
filtered = [p for p in unreferenced if not p.endswith('.g.dart') and not p.endswith('.freezed.dart') and 'bootstrap' not in p and 'main.dart' not in p]
filtered.sort()
out = {'total_dart_files': len(dart_files), 'unreferenced_count': len(filtered), 'unreferenced_samples': filtered[:300]}
print(json.dumps(out, indent=2))
