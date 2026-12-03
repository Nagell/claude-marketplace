#!/usr/bin/env python3
import json
import subprocess
import shutil
import sys

workspace = sys.argv[1]
always_shown = int(sys.argv[2]) if len(sys.argv) > 2 else 3

def flashspace(*args):
    try:
        return subprocess.run([shutil.which('flashspace') or '/Applications/FlashSpace.app/Contents/Resources/flashspace', *args], capture_output=True,
                              text=True, timeout=3, check=True).stdout.strip()
    except (subprocess.SubprocessError, OSError):
        return None

active = flashspace('get-workspace')
apps = flashspace('list-apps', workspace, '--only-running', '--with-bundle-id')
icons = {'com.google.Chrome': '', 'com.mitchellh.ghostty': '',
         'dev.herdr.app': '', 'com.tinyspeck.slackmacgap': '',
         'com.apple.finder': '', 'com.anthropic.claudefordesktop': '✳',
         'com.spotify.client': ''}
symbols = []
for line in (apps or '').splitlines():
    bundle = line.rsplit(',', 1)[-1].strip()
    symbol = icons.get(bundle, '')
    if symbol not in symbols:
        symbols.append(symbol)
text = workspace + ('  ' + ' '.join(symbols) + '\u00a0' if symbols else '')
result = {'text': text, 'tooltip': 'FlashSpace workspace ' + workspace}
if int(workspace) > always_shown and not symbols and active != workspace and apps is not None:
    result['hidden'] = True
if active == workspace:
    result['style'] = {'foreground': '#ffffff', 'background': '#72716950',
                       'borderColor': '#72716999', 'borderWidth': 1}
print(json.dumps(result, ensure_ascii=False))
