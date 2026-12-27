"""Export indexed triangle batches, irradiance coordinates and scene instructions."""
from collections import defaultdict
import json
import argparse
import numpy as np
from kit import ROOT,CACHE,V,X,Y,Z
from daylight import SHEET,bake
from graphics import generate_graphics
from site_plan import create

class Surface:
    def __init__(self):
        self.indices=[]
        self.vertices=[]
        self.count=0
    def append(self,p,n,t,uv,uv2,tri=False):
        size=len(p)
        self.indices.extend(self.count+i for i in ([0,1,2] if tri else [0,1,2,0,2,3]))
        self.vertices.append(np.column_stack([p,np.broadcast_to(n,p.shape),np.broadcast_to(t,(size,4)),uv,uv2]))
        self.count+=size
    def write(self,file):
        start=file.tell()
        np.concatenate(self.vertices).astype('<f4').tofile(file)
        np.array(self.indices,'<i4').tofile(file)
        return [start,self.count,len(self.indices)]

def meshes(s,labels):
    buckets=defaultdict(lambda:defaultdict(Surface))
    corners=V([[0,0],[1,0],[1,1],[0,1]])
    for q in s.quads:
        w,h=np.linalg.norm(q.u),np.linalg.norm(q.v)
        uv=(corners-.5)*[w,h]+q.uv
        mat=q.material
        if mat in labels:
            left,top,wide,high,style=labels[mat]
            uv=corners*[wide,high]+[left,top]
            mat='road_sign' if style in ['road','floor'] else 'exit_sign' if style=='exit' else 'sign'
        page=-1
        if q.rect:
            page,x,y,w2,h2=q.rect
            uv2=(corners*[w2,h2]+[x,y])/SHEET
        else:uv2=np.zeros((4,2))
        tangent=[*(q.u/w),-1.]
        buckets[q.group,page][mat].append(q.vertices(),q.normal(),tangent,uv,uv2)
    for group,mat,pts,n,uv,_ in s.tris:
        vec=pts[1]-pts[0]
        tang=np.cross(vec,n)
        den=np.linalg.norm(tang,axis=1)
        tang[den<.00001]=X
        tang/=np.maximum(np.linalg.norm(tang,axis=1)[:,None],.000001)
        buckets[group,-1][mat].append(pts,n,np.column_stack((tang,-np.ones(3))),uv,np.zeros((3,2)),True)
    meta=[]
    with open(CACHE/'geometry.bin','wb') as f:
        for (name,page),materials in buckets.items():
            meta.append([name,page,{m:surface.write(f) for m,surface in materials.items()}])
    return meta

def serial(a):
    if isinstance(a,np.ndarray):return a.round(6).tolist()
    if isinstance(a,np.generic):return a.item()
    raise TypeError(type(a))

def build(args):
    s=create(args.seed)
    labels=generate_graphics(s)
    lighting=bake(s,args.passes,args.rays,args.scale)
    recipe={k:getattr(s,k) for k in ['seed','colliders','occluders','props','doors','interact','lights','markers','probes','ambience','pools']}
    recipe.update({'parts':meshes(s,labels),'daylight':lighting})
    manifest=json.loads((ROOT/'source_assets/polyhaven.json').read_text())
    assets={}
    for row in manifest:
        files=[f['path'] for f in row['files']]
        if files[0].endswith('.gltf'):
            assets[row['id']]='res://'+files[0]
        elif files[0].endswith('.jpg'):
            assets[row['id']]=['res://'+f for f in files]
    recipe["library"]=assets
    (CACHE/'layout.json').write_text(json.dumps(recipe,default=serial,separators=(',',':'),allow_nan=False))
    report={'seed':args.seed,'metres_per_unit':1,'bounds_xz_m':[[-60,-50],[60,50]],'floor_height_m':3.4,
        'rooms_and_waypoints':s.markers,'prop_counts':dict(s.counts),'placed_props':len(s.props),
        'batches':len(recipe['parts']),'dynamic_doors':len(s.doors),'switches_and_inspectables':len(s.interact),
        'fixtures':len(s.lights),'probes':len(s.probes),'zone_occluders':len(s.occluders),'static_shapes':len(s.colliders),'indirect_light':lighting}
    (ROOT/'reports/site_statistics.json').write_text(json.dumps(report,default=serial,indent=2)+'\n')
    print('Scene description compiled:',len(recipe['parts']),'batches',len(s.props),'prop placements.')
if __name__=='__main__':
    a=argparse.ArgumentParser()
    a.add_argument('--seed',type=int,default=4803)
    a.add_argument('--passes',type=int,default=3)
    a.add_argument('--rays',type=int,default=48)
    a.add_argument('--scale',type=float,default=1.)
    build(a.parse_args())
