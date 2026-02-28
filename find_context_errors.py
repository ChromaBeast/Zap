import os
import re

for root, dirs, files in os.walk('lib'):
    for file in files:
        if not file.endswith('.dart'): continue
        filepath = os.path.join(root, file)
        
        with open(filepath, 'r', encoding='utf-8') as f:
            lines = f.readlines()
            
        is_stateless_or_stateful = False
        in_build_method = False
        
        for i, line in enumerate(lines):
            line_str = line.strip()
            
            # Simple check if "context." is outside of a build method or something similar
            # that doesn't define context.
            if 'context.' in line_str and not 'BuildContext context' in line_str:
                print(f"{filepath}:{i+1} : {line_str}")
                
