"""Assess fixed-view exports. Reproduce with Pillow and numpy from the project root."""
from pathlib import Path
import json
from PIL import Image
import numpy as np

folder=Path('screenshots/optics')
rows=[]
for baseline in sorted(folder.glob('*_Baseline.png')):
    station=baseline.stem.removesuffix('_Baseline')
    stats={}
    for mode in ['Baseline','Clean','Bodycam']:
        path=folder/f'{station}_{mode}.png'
        if not path.exists():
            break
        with Image.open(path) as im:
            assert im.size==(960,540)
            y=np.asarray(im.convert('L'),dtype=float)
        p5,p95=np.percentile(y,[5,95])
        stats[mode]=dict(p5=p5,p95=p95,span=p95-p5,black_pct=round(100*np.mean(y<=3),2),
                         white_pct=round(100*np.mean(y>=252),2),median=float(np.median(y)))
    if len(stats)==3:
        rows.append(dict(station=station,**stats))
        print(station,*(f"{s['p5']:.0f}–{s['p95']:.0f}" for s in stats.values()))
if len(rows)!=22:
    raise SystemExit('Incomplete review')
Path('reports/optics.json').write_text(json.dumps(rows,indent=2)+'\n')
