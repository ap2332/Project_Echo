"""Refresh only the CC0 scans named here. Shipped data is sufficient for offline play."""
import argparse
import concurrent.futures as futures
import datetime
import hashlib
import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[2]
BASE = "https://api.polyhaven.com/"
DATE = datetime.datetime.now(datetime.timezone.utc).date().isoformat()
HERO = "asphalt_04 concrete_floor_worn_001 concrete_wall_006 painted_plaster_wall concrete_floor_damaged_01".split()
OTHER = """concrete_slab_wall_02 peeling_painted_wall blue_plaster_weathered
rusty_painted_metal metal_plate_02 box_profile_metal_sheet wood_planks_dirt plywood
fine_grained_wood old_linoleum_flooring_01 grey_tiles denim_fabric_04
brown_leather sparse_grass gravel_ground_01 dark_wood rough_wood""".split()
MODELS = {
  'industrial': 'utility_box_01 cardboard_box_01 korean_fire_extinguisher_01 WetFloorSign_01 portable_generator Barrel_02 wooden_crate_01 industrial_storage_cart metal_toolbox fire_alarm',
  'furniture': 'metal_office_desk office_notepads',
  'vegetation': 'weed_plant_02 shrub_02',
}
SKY = 'kloofendal_overcast_puresky'
CACHE = None

def download(url, target, expected=None):
    target.parent.mkdir(parents=True, exist_ok=True)
    if not target.exists() or (expected and hashlib.md5(target.read_bytes()).hexdigest()!=expected):
        temp = target.with_name(target.name+'.partial')
        subprocess.run(['curl','-fsSL','--retry','2','--max-time','120','-A','Project-Echo/1.0 (offline art build)',url,'-o',str(temp)],check=True)
        if expected and hashlib.md5(temp.read_bytes()).hexdigest()!=expected:
            raise RuntimeError('Content differs from asset catalog at '+url)
        temp.replace(target)
    return hashlib.sha256(target.read_bytes()).hexdigest()

def catalog(path, name):
    file = CACHE / (name+'.json')
    download(BASE+path,file)
    return json.loads(file.read_bytes())

def scan(job):
    item, kind, where, size = job
    meta = data[kind][item]
    files = catalog('files/'+item,item)
    chosen = []
    if kind=='textures':
        dest = ROOT/'assets/textures'/item
        maps = ['Diffuse','nor_gl','arm']
        if item in ['asphalt_04','concrete_floor_worn_001','concrete_floor_damaged_01']:
            maps.append('Displacement')
        for m in maps:
            if m not in files: continue
            f=files[m][size]['jpg']
            chosen.append((f, dest/Path(f['url']).name))
    elif kind=='hdris':
        sky=files['hdri'][size]['hdr']
        chosen=[(sky,ROOT/'assets/hdri'/Path(sky['url']).name)]
    else:
        desc=files['gltf'][size]['gltf']
        dest = ROOT/'assets/models'/where/item
        chosen=[(desc,dest/(item+'.gltf'))]+[(f,dest/name) for name,f in desc['include'].items()]
    rows=[]
    for f,path in chosen:
        if not path.resolve().is_relative_to(ROOT/'assets') or not f['url'].startswith('https://dl.polyhaven.org/'):
            raise ValueError('Invalid catalog path')
        sha=download(f['url'],path,f['md5'])
        rows.append({'url':f['url'],'path':str(path.relative_to(ROOT)),'sha256':sha})
    print('Verified', item, size, len(rows),flush=True)
    return {'id':item, 'name':meta['name'], 'source':'https://polyhaven.com/a/'+item,
            'author':list(meta['authors'].keys()),'license':'CC0-1.0',
            'license_url':'https://polyhaven.com/license','downloaded_utc':DATE,
            'usage':where,'changes':'Original files. Instance scales and material parameters are set in Godot.',
            'dimensions_mm':meta.get('dimensions'), 'files':rows}

def main():
    global CACHE,data
    p=argparse.ArgumentParser()
    p.add_argument('--cache',type=Path)
    args=p.parse_args()
    with TemporaryDirectory(dir=ROOT/'source_assets') as temp:
        CACHE=args.cache or Path(temp)
        data={k:catalog('assets?t='+k,'ph-'+k) for k in ['models','textures','hdris']}
        jobs=[(k,'textures','Architectural and prop surfaces','2k' if k in HERO else '1k') for k in HERO+OTHER]
        jobs.append((SKY,'hdris','Overcast daylight and image-based reflections','4k'))
        for group,names in MODELS.items():
            jobs.extend((m,'models',group,'1k') for m in names.split())
        manifest=[]
        errors=[]
        with futures.ThreadPoolExecutor(4) as executor:
            for job,result in [(j,executor.submit(scan,j)) for j in jobs]:
                try: manifest.append(result.result())
                except Exception as e:
                    print('Unavailable',job,e,flush=True)
                    errors.append(job)
        if not errors:
            (ROOT/'source_assets/polyhaven.json').write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+'\n')
        else: raise SystemExit(errors)

if __name__=='__main__':
    main()
