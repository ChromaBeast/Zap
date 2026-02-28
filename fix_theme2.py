import os
import re

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    if 'context.themeExtension.' not in content:
        return

    # Check if we are in app_theme.dart
    if filepath.endswith('app_theme.dart'):
        return

    new_content = content
    
    # Replace context.themeExtension constants with context extensions
    new_content = new_content.replace('context.themeExtension.', 'context.')
    
    if new_content != content:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Updated {filepath}")

for root, dirs, files in os.walk('lib'):
    for file in files:
        if file.endswith('.dart'):
            process_file(os.path.join(root, file))
