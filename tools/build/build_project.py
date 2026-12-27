"""Rebuild only generated files. Use a working tree with a clean backup."""
from pathlib import Path
import argparse
import os
import subprocess
import sys
ROOT=Path(__file__).resolve().parents[2]
os.chdir(ROOT)
def run(*cmd):
    print(*cmd,flush=True)
    subprocess.run(cmd,check=True)

parser=argparse.ArgumentParser()
parser.add_argument('--godot',default='godot')
parser.add_argument('--models',action='store_true')
parser.add_argument('--seed',default='4803')
parser.add_argument('--rays',default='48')
a=parser.parse_args()
if '4.8.stable' not in subprocess.check_output([a.godot,'--version'],text=True):
    raise SystemExit('Select Godot 4.8 stable with --godot')
if a.models:
    run(sys.executable,'tools/blender/equipment_print.py')
    for script in ['make_assets','equipment']:
        run('blender','-b','--factory-startup','-t','2','--python-exit-code','1','-P','tools/blender/'+script+'.py')
run(sys.executable,'tools/build/compile_site.py','--seed',a.seed,'--rays',a.rays)
run(a.godot,'--headless','--script','tools/build/set_inputs.gd')
run(a.godot,'--headless','--import')
run(a.godot,'--audio-driver','Dummy','--disable-render-loop','--resolution','320x180','--script','tools/build/assemble.gd')
run(a.godot,'--headless','--fixed-fps','60','--script','tests/player_routes.gd')
