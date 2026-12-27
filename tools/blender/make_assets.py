"""blender -b --factory-startup -t 2 -P tools/blender/make_assets.py"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from library import *
from furniture import furniture
furniture()
from industrial import industrial
industrial()
from components import components,vegetation
components()
vegetation()
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'source_assets/calder.blend'),compress=True)
