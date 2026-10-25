import os
from datetime import datetime
root = os.path.join(os.path.dirname(__file__), '..')
libdir = os.path.join(root, 'lib')
entries = []
for dirpath, dirnames, filenames in os.walk(libdir):
    rel_dir = os.path.relpath(dirpath, libdir)
    files = sorted(filenames)
    if files:
        entries.append((rel_dir.replace('\\', '/'), files))


def describe(path, fname):
    full = os.path.join(path, fname).replace('\\', '/')
    if fname.endswith('.g.dart'):
        return 'Generated file (build artifacts)'
    if fname.endswith('.arb'):
        return 'File'
    if '/widgets/' in full or full.startswith('widgets/') or '/widgets_' in full:
        return 'UI Widget(s)'
    if '/screens/' in full:
        return 'Screen / Page UI'
    if '/controllers/' in full:
        return 'Controller: manages feature state and actions'
    if '/models/' in full:
        return 'Data model (plain data structures)'
    if '/services/' in full:
        return 'Service: business logic or system integration'
    if '/bindings/' in full:
        return 'Binding / DI registration'
    if '/providers/' in full:
        return 'Provider / dependency provider'
    if '/routes/' in full:
        return 'Routing / navigation setup'
    if '/theme/' in full:
        return 'Theme / styling definitions'
    if '/database/' in full or '/tables/' in full or '/connection/' in full:
        return 'Database layer / table definitions'
    if fname.endswith('.dart'):
        return 'Implementation file (Dart)'
    return ''


lines = []
lines.append('# Lib Mind Map\n')
lines.append('Auto-generated per-file mind map for the `lib/` folder. Descriptions are inferred from filenames and directory context; verify by opening the file for details.\n')
lines.append(
    f'Regenerated: {datetime.utcnow().strftime("%Y-%m-%d %H:%M:%SZ")}')
# count files
count = 0
for _, files in entries:
    count += len(files)
lines.append(f'Scanned: {count} files under `lib/`\n')

# group by top-level directory
grouped = {}
for rel_dir, files in entries:
    parts = rel_dir.split('/') if rel_dir != '.' else ['.']
    top = parts[0]
    grouped.setdefault(top, []).append((rel_dir, files))

# sort keys, but keep '.' first
keys = sorted(k for k in grouped.keys() if k != '.')
if '.' in grouped:
    lines.append('\n## **(root)/**\n')
    root_files = []
    for rel_dir, files in grouped['.']:
        for f in files:
            root_files.append(f)
    for f in sorted(root_files):
        desc = describe('', f)
        lines.append(f"- `lib/{f}` — {desc}")

for top in keys:
    top_escaped = top.replace("/", "\\/")
    lines.append(f'\n## **{top_escaped}/**\n')
    # collect subdirs under this top
    items = []
    for rel_dir, files in grouped[top]:
        prefix = '' if rel_dir == top else rel_dir[len(top)+1:]
        # compose a section per subdir
        subpath = 'lib/' + rel_dir if rel_dir != '.' else 'lib/'
        for f in files:
            p = f"lib/{rel_dir}/{f}" if rel_dir != '.' else f"lib/{f}"
            desc = describe(rel_dir, f)
            lines.append(f"- `{p}` — {desc}")

out = '\n'.join(lines) + '\n'
with open(os.path.join(root, 'LIB_MINDMAP.md'), 'w', encoding='utf-8') as fh:
    fh.write(out)
print(f'Wrote LIB_MINDMAP.md with {count} files')
