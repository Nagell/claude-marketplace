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
icons = {
    'com.google.Chrome': '\uf268',
    'com.google.chrome.for.testing': '\uf268',
    'org.mozilla.firefox': '\uf269',
    'org.mozilla.firefoxdeveloperedition': '\uf269',
    'com.apple.Safari': '\uf0ac',
    'app.zen-browser.zen': '\U000f0e95',
    'com.brave.Browser': '\uf268',
    'com.microsoft.edgemac': '\uf268',
    'net.imput.helium': '\uf0ac',
    'com.mitchellh.ghostty': '\ueefe',
    'dev.herdr.app': '\uf489',
    'com.apple.Terminal': '\uf489',
    'com.googlecode.iterm2': '\uf489',
    'net.kovidgoyal.kitty': '\uf489',
    'io.alacritty': '\uf489',
    'org.wezfurlong.wezterm': '\uf489',
    'com.microsoft.VSCode': '\ue70c',
    'com.jetbrains.intellij': '\ue70c',
    'com.jetbrains.pycharm': '\ue70c',
    'com.apple.dt.Xcode': '\ue70c',
    'com.tinyspeck.slackmacgap': '\uf198',
    'com.hnc.Discord': '\uf1ff',
    'dev.vencord.vesktop': '\uf1ff',
    'dev.sakuracord.SakuraCord': '\uf1ff',
    'us.zoom.xos': '\uf03d',
    'com.apple.FaceTime': '\uf095',
    'com.apple.iChat': '\uf27a',
    'com.apple.mail': '\uf0e0',
    'com.apple.finder': '\uf413',
    'com.anthropic.claudefordesktop': '✳',
    'com.spotify.client': '\uf1bc',
    'com.apple.Music': '\uf001',
    'com.apple.systempreferences': '\uf013',
    'com.apple.SystemSettings': '\uf013',
    'com.apple.ActivityMonitor': '\uf080',
    'com.apple.Preview': '\uf03e',
    'com.apple.Photos': '\uf03e',
    'com.apple.Calculator': '\uf1ec',
    'com.apple.iCal': '\uf073',
    'com.apple.Notes': '\uf249',
    'com.apple.Reminders': '\uf1d8',
    'com.apple.Maps': '\uf279',
    'com.apple.TextEdit': '\uf15c',
    'com.apple.Stickies': '\uf249',
    'com.apple.FontBook': '\uf031',
    'com.apple.Shortcuts': '\uf0e7',
    'com.apple.Home': '\uf015',
    'com.apple.Books': '\uf02d',
    'md.obsidian': '\uf249',
    'com.todoist.mac.Todoist': '\uf058',
    'com.microsoft.Word': '\uf1c2',
    'com.microsoft.Excel': '\uf1c3',
    'com.microsoft.Powerpoint': '\uf1c4',
    'com.docker.docker': '\uf21f',
    'com.github.GitHubClient': '\uf09b',
    'com.umangsurana.idiot': '\uf155',
}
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
