"""Reconcile downloaded scans against the bytes in the release tree."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parents[2]
def digest(path):
    return hashlib.sha256((ROOT/path).read_bytes()).hexdigest()
items=json.loads((ROOT/'source_assets/polyhaven.json').read_text())
for group in items:
    for file in group['files']:assert digest(file['path'])==file['sha256'],file['path']
for family,author,slug,filename,name in [('Barlow Condensed','The Barlow Project Authors','barlowcondensed','BarlowCondensed-SemiBold.ttf','barlow_condensed_semibold.ttf'),('IBM Plex Mono','IBM Corp.','ibmplexmono','IBMPlexMono-Medium.ttf','plex_mono_medium.ttf')]:
    files=[]
    for url,dst in [(filename,name),('OFL.txt',name.split('_')[0]+'_OFL.txt')]:
        path='assets/fonts/'+dst
        files.append(dict(url=f'https://raw.githubusercontent.com/google/fonts/main/ofl/{slug}/{url}',path=path,sha256=digest(path)))
    items.append(dict(name=family,author=author,license='OFL-1.1',downloaded_utc='2026-12-27',usage='Interface, signs and equipment labels',changes='Filenames only',files=files))
for name in ['Godot.txt','Godot-COPYRIGHT.txt']:
    path='docs/licenses/'+name
    original='LICENSE.txt' if name=='Godot.txt' else 'COPYRIGHT.txt'
    items.append(dict(name=original,author='Godot contributors',license='MIT and included notices',downloaded_utc='2026-12-27',usage='Redistribution notices',changes='Filename only',files=[dict(url='https://raw.githubusercontent.com/godotengine/godot/4.8-stable/'+original,path=path,sha256=digest(path))]))
audio=[]
for p in sorted((ROOT/'assets/audio').glob('*')):
    if p.suffix in ('.wav','.ogg'):
        path=str(p.relative_to(ROOT))
        audio.append(dict(path=path,sha256=digest(path)))
items.append(dict(name='Calder sound effects',author='Project Echo with OpenAI Sound',source='Generated locally stored original outputs, no download URL',license='Project terms to the extent permitted',downloaded_utc='2026-12-27',usage='Location beds, equipment, UI, contacts and interactions',changes='Trimming, level, filtering, loop crossfades and encoding. See tools/import/foley.py.',files=audio))
(ROOT/'reports/asset_manifest.json').write_text(json.dumps(items,indent=2,ensure_ascii=False)+'\n')
print(len(items),'groups verified',sum(len(r['files']) for r in items),'files')
