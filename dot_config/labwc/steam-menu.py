#!/usr/bin/env python3
"""Generate a labwc pipe menu from Steam library manifests."""
import re
from pathlib import Path
from xml.etree import ElementTree as ET

steamapps = Path.home() / '.steam/steam/steamapps'
libraries = {steamapps}
try:
    vdf = (steamapps / 'libraryfolders.vdf').read_text(encoding='utf-8')
    for path in re.findall(r'"path"\s*"((?:\\.|[^"\\])*)"', vdf):
        libraries.add(Path(path.replace('\\\\', '\\').replace('\\"', '"')) / 'steamapps')
except OSError:
    pass

games = {}
for library in libraries:
    for manifest in library.glob('appmanifest_*.acf'):
        try:
            text = manifest.read_text(encoding='utf-8')
            fields = dict(re.findall(r'^\s*"(appid|name|StateFlags)"\s*"((?:\\.|[^"\\])*)"', text, re.M))
            appid, name = fields['appid'], fields['name']
            name = name.replace('\\"', '"').replace('\\\\', '\\')
            if not appid.isdigit() or not (int(fields.get('StateFlags', '0')) & 4):
                continue
            if appid == '228980' or name.startswith(('Proton ', 'Steam Linux Runtime')):
                continue
            games[appid] = name
        except (OSError, KeyError, ValueError):
            continue

root = ET.Element('openbox_pipe_menu')
for appid, name in sorted(games.items(), key=lambda game: game[1].casefold()):
    item = ET.SubElement(root, 'item', label=name.replace('_', '__'))
    ET.SubElement(item, 'action', name='Execute', command=f'flatpak run com.valvesoftware.Steam steam://rungameid/{appid}')
if not games:
    ET.SubElement(root, 'separator', label='No installed Steam games found')
print(ET.tostring(root, encoding='unicode'))
