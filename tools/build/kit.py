"""Small, metre-based construction kit. Coordinates match Godot, +Y up, +Z south."""
from __future__ import annotations
from collections import Counter
from dataclasses import dataclass
from pathlib import Path
import math
import random
import numpy as np
from scipy.spatial.transform import Rotation

ROOT = Path(__file__).resolve().parents[2]
CACHE = ROOT / "source_assets/.build"
CACHE.mkdir(parents=True, exist_ok=True)
X,Y,Z = np.eye(3, dtype=np.float32)
V = lambda value: np.asarray(value, dtype=np.float32)
IDENTITY = np.eye(3,dtype=np.float32)
ROT = lambda a: Rotation.from_euler("y",a,degrees=True).as_matrix().astype('f')
def basis(rx=0,ry=0,rz=0):
    return Rotation.from_euler("xyz",[rx,ry,rz],degrees=True).as_matrix().astype('f')

@dataclass
class Quad:
    group:str
    material:str
    p:np.ndarray
    u:np.ndarray
    v:np.ndarray
    solid:bool
    density:float
    uv:tuple[float,float]
    tile:bool=True
    rect:tuple|None=None
    def normal(self):
        n=np.cross(self.v,self.u)
        return n/np.linalg.norm(n)
    def vertices(self):
        u,v=self.u*.5,self.v*.5
        return np.stack([self.p-u-v,self.p+u-v,self.p+u+v,self.p-u+v])

class Site:
    """Accumulate named spatial batches, collision proxies and editable scene instances."""
    def __init__(self,seed=4803):
        self.rng=random.Random(seed)
        self.seed=seed
        self.group="Ground"
        self.quads=[]
        self.tris=[]
        self.colliders=[]
        self.occluders=[]
        self.props=[]
        self.doors=[]
        self.interact=[]
        self.lights=[]
        self.markers=[]
        self.decals={}
        self.pools=[]
        self.ambience=[]
        self.probes=[]
        self.zones=[]
        self.counts=Counter()
        self.proxy=[]
        self.materials={}
    def area(self,name):
        self.group=name
    def quad(self,p,u,v,m,solid=True,d=0,fit=False,uv=None):
        p,u,v=map(V,(p,u,v))
        if uv is None:
            uv=[float(np.dot(p,a)/max(np.linalg.norm(a),.00001)) for a in (u,v)]
        self.quads.append(Quad(self.group,m,p,u,v,solid,d,uv,not fit))
    def collision(self,p,size,surface="concrete",r=IDENTITY):
        self.colliders.append([self.group,surface,V(p),V(size),r])
    def box(self,p,size,m,collide=None,*,r=IDENTITY,d=0,omit="",shade=True,occlude=False,uv=None,daylight_pane=False):
        """Omit faces by axis, lower-case for negative directions."""
        p=V(p)
        if min(size)<=0: raise ValueError((p,size,m))
        dx,dy,dz=(r*V(size)).T
        for code,n,u,v in [('Z',dz,dx,-dy),('z',-dz,-dx,-dy),('X',dx,-dz,-dy),
                           ('x',-dx,dz,-dy),('Y',dy,dx,dz),('y',-dy,dx,-dz)]:
            if code not in omit:
                self.quad(p+.5*n,u,v,m,shade,d,uv=uv)
        if collide:
            self.collision(p,size,collide,r)
            if daylight_pane:self.colliders[-1].append(True)
        if occlude:
            # Shrink the envelope so that faces coplanar with a wall remain visible.
            self.occluders.append([self.group,p,V(size)*.97,r])
    def beam(self,a,b,w,h,m,collide=None,d=0):
        a,b=V(a),V(b)
        vec=b-a
        length=np.linalg.norm(vec)
        direction=vec/length
        up=Z if abs(direction[1])>.99 else Y
        k=np.cross(direction,up)
        k/=np.linalg.norm(k)
        self.box((a+b)*.5,(length,h,w),m,collide,r=np.column_stack([direction,np.cross(k,direction),k]),d=d)
    def tri(self,m,verts,normals,uvs,solid=True):
        self.tris.append((self.group,m,V(verts),V(normals),V(uvs),solid))
    def pipe(self,a,b,r,m="zinc",n=10,caps=True,shadow=True):
        a,b=V(a),V(b)
        h=np.linalg.norm(b-a)
        axis=(b-a)/h
        u=np.cross(axis,X if abs(axis[0])<.95 else Z)
        u/=np.linalg.norm(u)
        v=np.cross(axis,u)
        angles=np.linspace(0,2*math.pi,n+1)
        unit=V([math.cos(t)*u+math.sin(t)*v for t in angles])
        ring=unit*r
        for i in range(n):
            j=i+1
            s,t=i*(math.tau*r/n),j*(math.tau*r/n)
            self.tri(m,[a+ring[i],b+ring[i],b+ring[j]],unit[[i,i,j]],[(s,h),(s,0),(t,0)],shadow)
            self.tri(m,[a+ring[i],b+ring[j],a+ring[j]],unit[[i,j,j]],[(s,h),(t,0),(t,h)],shadow)
            if caps:
                self.tri(m,[a,a+ring[i],a+ring[j]],[-axis]*3,[(0,0),(0,r),(r,r)],shadow)
                self.tri(m,[b,b+ring[j],b+ring[i]],[axis]*3,[(0,0),(r,r),(0,r)],shadow)
    def cable(self,a,b,dip,r=.012,m='rubber',parts=8):
        a,b=V(a),V(b)
        prev=a
        for i in range(1,parts+1):
            t=i/parts
            cur=(1-t)*a+t*b-4*dip*t*(1-t)*Y
            self.pipe(prev,cur,r,m,6,False,False)
            prev=cur
    def prop(self,key,p,angle=0,scale=1,dist=0,*,variant=-1,proxy=None,surface="concrete",collision=True):
        """All library items use a floor pivot. Supply simple collision hulls in metres."""
        if np.isscalar(scale):scale=[scale]*3
        self.props.append([self.group,key,V(p),float(angle),V(scale),dist,variant])
        self.counts[key]+=1
        if proxy:
            center=V(p)+Y*proxy[1]*.5
            R=ROT(angle)
            if collision:self.collision(center,proxy,surface,R)
            self.proxy.append((center,V(proxy),R))
    def sign(self,p,w,h,text,style="navy",yaw=0,*,flat=False,bare=False):
        """Label atlas is composed once by the art build. Text stays readable up close."""
        key=(text,style,round(w/h,2))
        if key not in self.decals:self.decals[key]='label_%03d'%len(self.decals)
        R=ROT(yaw)
        u=R@X
        v=R@Z if flat else -Y
        n=np.cross(v,u)
        if not bare:
            self.box(V(p)-n*.016,[w+.012,.03,h+.012] if flat else [w+.012,h+.012,.03],"trim",r=R,shade=False)
        self.quad(p,u*w,v*h,self.decals[key],False,fit=True)
    def light(self,key,p,radius,energy,kelvin=4300,on=True,angle=0,shadow=False,kind="panel"):
        self.lights.append([self.group,key,V(p),radius,energy,kelvin,on,angle,shadow,kind])
    def switch(self,key,p,yaw=0,title="Lights",kind="switch",message=""):
        self.interact.append([self.group,kind,key,V(p),yaw,title,message])
    def marker(self,name,x,y,z):
        self.markers.append([name,[x,y+.035,z]])
    def pool(self,x,z,rx,rz):
        self.pools.append((x,z,rx,rz))
    def sound(self,key,p,radius,db):
        self.ambience.append([self.group,key,V(p),radius,db])
    def probe(self,name,p,size,inside=True):
        self.probes.append([name,p,size,inside])
