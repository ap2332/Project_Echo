"""Set repeatable import choices before loading the 3D world."""
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[2]
for img in (ROOT/'assets').rglob('*.jpg'):
    if not any(t in img.parts for t in ('models','textures')):continue
    imp=img.with_name(img.name+'.import')
    # Let Godot issue a UID. Never recycle a source's UID across another file.
    s=imp.read_text().split('[params]')[0] if imp.exists() else '[remap]\nimporter="texture"\ntype="CompressedTexture2D"\n'
    normal=1 if 'nor_gl' in img.name else 2
    s+='\n[params]\n\ncompress/mode=2\ncompress/high_quality=false\ncompress/normal_map='+str(normal)+'\nmipmaps/generate=true\ndetect_3d/compress_to=0\n'
    if not imp.exists():imp.write_text(s)
