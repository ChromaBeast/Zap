import os
import re

import_stmt_pattern = re.compile(r"import 'package:unishare_app/core/theme/app_theme.dart';")

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # If AppTheme isn't used and Colors aren't used incorrectly, skip
    if 'AppTheme.' not in content and 'Colors.' not in content:
        return

    # Check if we are in app_theme.dart
    if filepath.endswith('app_theme.dart'):
        return

    new_content = content
    
    # Replace AppTheme constants with context extensions
    new_content = re.sub(r'AppTheme\.surfaceColor', r'context.themeExtension.surfaceColor', new_content)
    new_content = re.sub(r'AppTheme\.cardColor', r'context.themeExtension.cardColor', new_content)
    new_content = re.sub(r'AppTheme\.textPrimary', r'context.themeExtension.textPrimary', new_content)
    new_content = re.sub(r'AppTheme\.textSecondary', r'context.themeExtension.textSecondary', new_content)
    new_content = re.sub(r'AppTheme\.dividerColor', r'context.themeExtension.dividerColor', new_content)
    new_content = re.sub(r'AppTheme\.primaryColor', r'context.themeExtension.primaryColor', new_content)
    new_content = re.sub(r'AppTheme\.secondaryColor', r'context.themeExtension.secondaryColor', new_content)
    new_content = re.sub(r'AppTheme\.accentTeal', r'context.themeExtension.accentTeal', new_content)
    new_content = re.sub(r'AppTheme\.errorColor', r'context.themeExtension.errorColor', new_content)
    
    # Replace Colors.white where it's likely a background/card
    # Actually, replacing all Colors.white might be risky (like text on primary color is white).
    # Let's target specific typical bad usages, like container Colors.white.
    
    if new_content != content:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Updated {filepath}")

for root, dirs, files in os.walk('lib'):
    for file in files:
        if file.endswith('.dart'):
            process_file(os.path.join(root, file))
