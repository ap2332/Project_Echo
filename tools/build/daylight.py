"""CPU diffuse light transport for Godot LightmapGIData.

A fixed seed, stratified cosine-weighted hemisphere rays and Embree triangle
queries make the bake independent of the display driver. UV2 islands use a
two-texel clamp gutter. Only skylight enters the transport equation. Switches
and the diffuse sun remain physical scene lights at runtime.
"""
import json,hashlib,time
from collections import defaultdict
import numpy as np
from scipy import ndimage
from kit import X,Y,Z,V,CACHE
from embreex import rtcore_scene
from embreex.mesh_construction import TriangleMesh
import OpenEXR

SHEET=2048
PAD=2
def pack(s,scale=1):
    allq=[]
    for i,q in enumerate(s.quads):
        if q.density:
            w,h=[max(2,int(np.ceil(np.linalg.norm(a)*scale*q.density))) for a in (q.u,q.v)]
            allq.append((h+2*PAD,w+2*PAD,i))
    shelves=[]
    pages=[]
    pixels=0
    for h,w,i in sorted(allq,reverse=True):
        # First-fit decreasing height. Use the shortest free row that fits.
        choice=min((a for a in shelves if a[0]>=h and a[1]+w<=SHEET),default=None)
        if not choice:
            page=next((j for j,height in enumerate(pages) if height+h<=SHEET),len(pages))
            if page==len(pages):pages.append(0)
            choice=[h,0,pages[page],page]
            shelves.append(choice)
            pages[page]+=h
        s.quads[i].rect=(choice[3],choice[1]+PAD,choice[2]+PAD,w-2*PAD,h-2*PAD)
        choice[1]+=w
        pixels+=(w-2*PAD)*(h-2*PAD)
    print('UV2',len(allq),'charts',pixels,'texels. Atlas heights',pages,flush=True)
    return len(pages)

def build_bvh(s):
    verts=[]; refs=[]; colors=[]
    tints={'office':(.53,.56,.55),'plaster':(.74,.71,.66),'industrial_wall':(.48,.49,.49),'cement':(.36,.32,.29),
           'walk':(.29,.28,.25),'terrazzo':(.31,.29,.25),'industrial_floor':(.24,.22,.19),'asphalt':(.09,.093,.099),
           'frame':(.08,.092,.104),'yellow':(.64,.37,.057),'roof':(.47,.48,.49),'grass':(.076,.121,.045)}
    for q in s.quads:
        if not q.solid:continue
        vertices=q.vertices()
        for t in [[0,1,2],[0,2,3]]:
            verts.append(vertices[t])
            refs.append(q.rect or (-1,0,0,0,0))
            colors.append(tints.get(q.material,(.26,.25,.23)))
    for g,m,v,_,_,solid in s.tris:
        if solid:verts.append(v)
    for p,size,r in s.proxy:
        # Closed proxy volumes for dense props. Chairs leave a floor gap.
        for axis in range(3):
            a=r[:,axis]*size[axis]*.489
            u=r[:,(axis+1)%3]*size[(axis+1)%3]*.475
            v=r[:,(axis+2)%3]*size[(axis+2)%3]*.475
            for sign in [-1,1]:
                c=p+sign*a
                verts.extend([[c-u-v,c+u-v,c+u+v],[c-u-v,c+u+v,c-u+v]])
    triangles=V(verts)
    scene=rtcore_scene.EmbreeScene()
    mesh=TriangleMesh(scene,triangles)
    return scene,mesh,triangles,np.array(refs,np.int32),V(colors)

def texel_blocks(s):
    p=[]; b=[]; idx=[]
    count=0
    for q in s.quads:
        if not q.rect:continue
        page,x,y,w,h=q.rect
        yy,xx=np.mgrid[:h,:w].reshape(2,-1)
        u=(xx+.5)/w-.5
        v=(yy+.5)/h-.5
        normal=q.normal()
        # Offset by a fraction of the local cell width to avoid precision issues.
        p.append(V(q.p+q.u*u[:,None]+q.v*v[:,None]+normal*.012))
        b.append(np.broadcast_to(V([q.u/np.linalg.norm(q.u),q.v/np.linalg.norm(q.v),normal]),(h*w,3,3)))
        idx.append((page*SHEET+y+yy)*SHEET+x+xx)
        count+=h*w
        if count>=32768:
            yield np.concatenate(p),np.concatenate(b),np.concatenate(idx)
            p=[];b=[];idx=[];count=0
    if p:yield np.concatenate(p),np.concatenate(b),np.concatenate(idx)

def filter_charts(s,tex,blur):
    for q in s.quads:
        if not q.rect:continue
        page,x,y,w,h=q.rect
        view=tex[page,y:y+h,x:x+w,:]
        if min(w,h)>2:
            view[:]=ndimage.gaussian_filter(view,(blur,blur,0),mode='nearest')
        tex[page,y-PAD:y+h+PAD,x-PAD:x+w+PAD]=np.pad(view,((PAD,PAD),(PAD,PAD),(0,0)),mode='edge')

def bounce(hit,refs,reflectance,field):
    ids=hit['primID']
    ok=np.where((ids>=0)&(ids<len(refs)))[0]
    ind=ids[ok]
    charts=refs[ind]
    ok2=np.where(charts[:,0]>=0)[0]
    ok=ok[ok2]
    ind=ind[ok2]
    page,x,y,w,h=charts[ok2].T
    u,v=hit['u'][ok],hit['v'][ok]
    # Two clockwise triangles per chart. Reconstruct that chart's local UV2.
    odd=ind%2
    px=x+((u+(1-odd)*v)*w).astype('i')
    py=y+((v+odd*u)*h).astype('i')
    return ok,field[page,py,px]*reflectance[ind]

def bake(s,passes=2,rays=40,scale=1,force=False):
    t=time.time()
    pages=pack(s,scale)
    scene,mesh,triangles,refs,colors=build_bvh(s)
    digest=hashlib.sha256(triangles.tobytes()+refs.tobytes()+colors.tobytes()+str((passes,rays,scale,s.seed)).encode()+open(__file__,'rb').read()).hexdigest()
    record=CACHE/'daylight.json'
    if not force and record.exists() and json.loads(record.read_text()).get('digest')==digest and all((CACHE/('sky_%d.exr'%j)).exists() for j in range(pages)):
        return json.loads(record.read_text())
    rng=np.random.default_rng(s.seed)
    previous=None
    total=None
    for order in range(passes):
        field=np.zeros((pages,SHEET,SHEET,3),dtype='f')
        samples=rays if order==0 else max(12,rays//2)
        print('Diffuse pass',order+1,'of',passes,'with',samples,'rays,',len(triangles),'triangles',flush=True)
        for j,(p,b,idx) in enumerate(texel_blocks(s)):
            intensity=np.zeros((len(p),3),'f')
            phase=rng.random(len(p),dtype='f')*np.float32(np.pi*2)
            phase2=rng.random(len(p),dtype='f')
            for k in range(samples):
                r2=(k+phase2)/samples
                r=np.sqrt(r2)
                theta=phase+np.float32(k*2.3999632)
                direction=np.cos(theta)[:,None]*r[:,None]*b[:,0]+np.sin(theta)[:,None]*r[:,None]*b[:,1]+np.sqrt(1-r2)[:,None]*b[:,2]
                if order==0:
                    hit=scene.run(p,direction)
                    # Soft cloud break aligned with the direct light. Limit diffuse fill in shade.
                    toward=np.clip(.267*direction[:,0]+.809*direction[:,1]+.524*direction[:,2],0.,1.)
                    sky=(hit<0)*(.21+.56*np.maximum(direction[:,1],0.0)+1.32*toward**10)
                    intensity+=sky[:,None]*V([1.27,1.39,1.505])
                else:
                    hit=scene.run(p,direction,output=1)
                    target,bounced=bounce(hit,refs,colors,previous)
                    intensity[target]+=bounced*.68
            field.reshape(-1,3)[idx]=intensity/samples
            if j%16==0:print('  batch',j,'elapsed %.1fs'%(time.time()-t),flush=True)
        filter_charts(s,field,.99 if order==0 else 1.19)
        previous=field
        total=field.copy() if total is None else total+field
    # Small residual energy represents further diffuse bounces after truncation.
    for j in range(pages):
        pixels=np.ascontiguousarray(np.clip(total[j]+V([.009,.010,.012]),.0,4.0),dtype='e')
        with OpenEXR.File({'compression':OpenEXR.ZIP_COMPRESSION},{'RGB':pixels}) as exr:
            exr.write(str(CACHE/('sky_%d.exr'%j)))
    result={'sheets':pages,'size':SHEET,'passes':passes,'rays':rays,'density_scale':scale,'scene_triangles':len(triangles),'digest':digest}
    record.write_text(json.dumps(result,indent=2)+'\n')
    print('Completed transport in %.2fs'%(time.time()-t),flush=True)
    return result

if __name__=='__main__':
    from site_plan import create
    import argparse
    p=argparse.ArgumentParser()
    p.add_argument('--rays',type=int,default=48)
    p.add_argument('--passes',type=int,default=3)
    p.add_argument('--scale',type=float,default=1.)
    args=p.parse_args()
    bake(create(),args.passes,args.rays,args.scale)
