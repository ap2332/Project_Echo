"""Run with Blender's Python. Build reusable, bevelled assets with metre-based UVs."""
import bpy, bmesh, math, random
from mathutils import Vector, Matrix, Euler
from math import pi, sin, cos
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
V=Vector
rng=random.Random(4388)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
swizzle=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
def vec(a):
    return swizzle@V(a)
def mat(name):
    if name not in bpy.data.materials:
        m=bpy.data.materials.new(name)
        m.use_nodes=True
        m.diffuse_color=tuple(.18+.24*rng.random() for _ in range(3))+(1.,)
    return bpy.data.materials[name]
colors={}
def start(label, bevel=.009,segments=2):
    global mesh,slots,name,radius,cuts
    mesh=bmesh.new()
    slots=[]
    name=label
    radius=bevel
    cuts=segments
def assign(faces,material,smooth=False):
    if material not in slots:slots.append(material)
    for f in faces:
        f.material_index=slots.index(material)
        f.smooth=smooth
def transform(p,d,r):
    rot=swizzle@Euler(tuple(math.radians(k) for k in r),'XYZ').to_matrix()@swizzle.transposed()
    return Matrix.Translation(vec(p))@rot.to_4x4()@Matrix.Diagonal((d[0],d[2],d[1],1.))
def add_cloud(verts,material,smooth=False):
    assign(set(f for v in verts for f in v.link_faces),material,smooth)
def box(p,d,material,r=(0,0,0)):
    geo=bmesh.ops.create_cube(mesh,size=1,matrix=transform(p,d,r))
    add_cloud(geo['verts'],material)
def rod(a,b,r,material,n=12,r2=None,oval=1.0):
    e=vec(b)-vec(a)
    t=Matrix.Translation((vec(a)+vec(b))*.5)@e.to_track_quat('Z','Y').to_matrix().to_4x4()@Matrix.Diagonal((1.,oval,1.,1.))
    out=bmesh.ops.create_cone(mesh,cap_ends=True,cap_tris=False,segments=n,radius1=r,radius2=r if r2 is None else r2,depth=e.length,matrix=t)
    faces=set(f for v in out['verts'] for f in v.link_faces)
    assign(faces,material)
    for f in faces:
        if len(f.verts)==4:f.smooth=True
def ball(p,d,material,r=(0,0,0),n=12):
    out=bmesh.ops.create_uvsphere(mesh,u_segments=n,v_segments=max(6,n//2),radius=.5,matrix=transform(p,d,r))
    add_cloud(out['verts'],material,True)
def torus(p,r,t,material,axis=1,N=20,L=6,oval=1.0):
    rings=[]
    for i in range(N):
        a=2*pi*i/N
        ring=[]
        for j in range(L):
            b=2*pi*j/L
            v=V(p)
            v[axis]+=t*sin(b)
            v[(axis+1)%3]+=(r+t*cos(b))*cos(a)*oval
            v[(axis+2)%3]+=(r+t*cos(b))*sin(a)
            ring.append(mesh.verts.new(vec(v)))
        rings.append(ring)
    for i in range(N):
        for j in range(L):
            f=mesh.faces.new([rings[i-1][j-1],rings[i][j-1],rings[i][j],rings[i-1][j]])
            assign([f],material,True)
def leaf(p,u,v,material):
    p,u,v=vec(p),vec(u),vec(v)
    f=mesh.faces.new([mesh.verts.new(p+u*i+v*j) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]])
    assign([f],material)
def finish():
    mesh.normal_update()
    if radius:
        # Separate long and small edges so tiny hardware does not flatten the bevel.
        edges=[e for e in mesh.edges if e.is_manifold and e.calc_face_angle(0.)>.68 and e.calc_length()>radius*2.4 and not any(f.smooth for f in e.link_faces)]
        if edges:
            bmesh.ops.bevel(mesh,geom=edges,offset=radius,segments=cuts,affect='EDGES',clamp_overlap=True,profile=.5)
    mesh.normal_update()
    uv_layer=mesh.loops.layers.uv.new('UVMap')
    for face in mesh.faces:
        n=face.normal
        if slots[face.material_index]=='canopy':
            for loop,uv in zip(face.loops,((0,0),(1,0),(1,1),(0,1))):
                loop[uv_layer].uv=uv
            continue
        a=max(range(3),key=lambda i:abs(n[i]))
        for loop in face.loops:
            x,y,z=loop.vert.co
            uv=[(-y,z),(x,z),(x,y)][a]
            loop[uv_layer].uv=uv
    geom=bpy.data.meshes.new(name)
    for slot in slots:geom.materials.append(mat(slot))
    bmesh.ops.triangulate(mesh,faces=list(mesh.faces))
    mesh.to_mesh(geom)
    mesh.free()
    geom.validate()
    geom.update()
    ob=bpy.data.objects.new(name,geom)
    bpy.context.collection.objects.link(ob)
    if radius:
        bpy.context.view_layer.objects.active=ob
        mod=ob.modifiers.new('Face weighted normals','WEIGHTED_NORMAL')
        mod.keep_sharp=True
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return ob

def save(group,items):
    out=ROOT/'assets/models'/group
    out.mkdir(parents=True,exist_ok=True)
    for obj in bpy.data.objects:obj.select_set(obj in items)
    bpy.ops.export_scene.gltf(filepath=str(out/(group+'.glb')),use_selection=True,export_format='GLB',
         export_texcoords=True,export_normals=True,export_tangents=True,export_animations=False,
         export_yup=True,export_cameras=False,export_lights=False,export_materials='EXPORT')
    print('Exported',group,len(items),'objects',sum(len(o.data.polygons) for o in items),'polygons',flush=True)
