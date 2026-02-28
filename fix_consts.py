import os

files_to_fix = {
    r'lib\core\theme\app_theme.dart': [113],
    r'lib\features\history\screens\history_screen.dart': [61, 92, 241],
    r'lib\features\profile\screens\profile_screen.dart': [75, 129, 238],
    r'lib\features\transfer\screens\file_selection_screen.dart': [18]
}

for path, lines in files_to_fix.items():
    if not os.path.exists(path):
        continue
    with open(path, 'r', encoding='utf-8') as f:
        content_lines = f.readlines()
        
    for l in lines:
        try:
            line_idx = l - 1
            if line_idx < len(content_lines):
                content_lines[line_idx] = content_lines[line_idx].replace('const ', '')
        except IndexError:
            pass
            
    with open(path, 'w', encoding='utf-8') as f:
        f.writelines(content_lines)

print("Fixed consts")
