"""Build both inert view models, including arms, in Blender 4.3+.

Run with blender --background --factory-startup --python-exit-code 1
--python tools/blender/equipment.py. Dimensions and UV units are metres.
The optic axis is local -Z in Godot. The model origin is the sight centre.
"""
from pathlib import Path
from math import cos, sin, pi, tau
import random
import bmesh
import bpy
from mathutils import Vector, Matrix, Euler
from mathutils.bvhtree import BVHTree

ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / "assets/models/viewmodels"
OUTPUT.mkdir(exist_ok=True, parents=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
V = Vector
CONVERT = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
X, Y, Z = V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))
rng = random.Random(731)
# Wrap the cast bodies, elastomer inserts and sewn pieces in separate surfaces.
FINISHES = {
    'Shell': ('444843', .54, .06),
    'Frame': ('252b2b', .42, .65),
    'Anodized': ('373e3d', .36, .8),
    'Rubber': ('222527', .78, .0),
    'Steel': ('757a74', .38, .93),
    'Orange': ('d65e21', .46, .07),
    'Sleeve': ('51564b', .89, .0),
    'Seam': ('30362d', .81, .0),
    'Glove': ('383b34', .75, .0),
    'Patch': ('202321', .63, .0),
    'Pipe': ('797867', .85, .0),
    'Screen': ('9accad', .34, .04),
    'Mark': ('dbd7c7', .56, .03),
    'Lens': ('6fa9aa', .18, .0),
    'Pin': ('f95e2b', .38, .01),
}
MATS = {}
for key, (html, roughness, metal) in FINISHES.items():
    m = bpy.data.materials.new('Echo_' + key)
    m.use_nodes = True
    rgb = [pow(int(html[i:i+2], 16) / 255., 2.2) for i in range(0,6,2)]
    m.diffuse_color = (*rgb, 1.)
    bsdf = m.node_tree.nodes.get('Principled BSDF')
    bsdf.inputs['Base Color'].default_value = m.diffuse_color
    bsdf.inputs['Roughness'].default_value = roughness
    bsdf.inputs['Metallic'].default_value = metal
    MATS[key] = m

def start(name):
    global bm, slots, object_name, maps, normal_maps
    bm = bmesh.new()
    slots = []
    object_name = name
    maps = {}
    normal_maps = {}

def slot(k):
    if k not in slots:
        slots.append(k)
    return slots.index(k)

def paint(faces, k, smooth=False):
    idx = slot(k)
    for f in faces:
        f.material_index = idx
        f.smooth = smooth

def new_vertex(p):
    return bm.verts.new(CONVERT @ V(p))

def face(vs, k, smooth=False, uv=None):
    f = bm.faces.new(vs)
    paint([f], k, smooth)
    if uv:
        maps[f] = uv
    return f

def block(p, size, key, bevel=.001, rot=(0,0,0), segments=2):
    R = CONVERT @ Euler(tuple(a*pi/180 for a in rot), 'XYZ').to_matrix() @ CONVERT.transposed()
    matrix = Matrix.Translation(CONVERT @ V(p)) @ R.to_4x4() @ Matrix.Diagonal((size[0],size[2],size[1],1.))
    points = bmesh.ops.create_cube(bm, size=1., matrix=matrix)['verts']
    edges = set(e for v in points for e in v.link_edges)
    paint(set(f for v in points for f in v.link_faces), key)
    if bevel:
        out = bmesh.ops.bevel(bm, geom=list(edges), offset=min(min(size)*.435,bevel), segments=segments, profile=.5,
                              affect='EDGES', clamp_overlap=True, material=slot(key))
        paint(out['faces'], key, True)

def tube(a, b, radius, key, n=16, top=None):
    a,b = CONVERT @ V(a), CONVERT @ V(b)
    axis = b-a
    matrix = Matrix.Translation((a+b)*.5) @ axis.to_track_quat('Z','Y').to_matrix().to_4x4()
    points = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=n,
                                    radius1=radius, radius2=radius if top is None else top, depth=axis.length,
                                    matrix=matrix)['verts']
    faces = set(f for p in points for f in p.link_faces)
    paint(faces,key)
    for f in faces:
        if len(f.verts) == 4 and n > 8:
            f.smooth=True

def ellipsoid(p,size,key,rot=(0,0,0),n=14):
    R = CONVERT @ Euler(tuple(a*pi/180 for a in rot),'XYZ').to_matrix() @ CONVERT.transposed()
    T = Matrix.Translation(CONVERT @ V(p)) @ R.to_4x4() @ Matrix.Diagonal((size[0],size[2],size[1],1.))
    pts = bmesh.ops.create_uvsphere(bm,u_segments=n,v_segments=max(6,n//2),radius=.5,matrix=T)['verts']
    paint(set(f for v in pts for f in v.link_faces),key,True)

def panel(p,u,v,key,rect):
    # u is the right direction and v points to the top of the printed label.
    c,u,v = V(p), V(u)*.5, V(v)*.5
    x1,y1,x2,y2=rect
    vs=[new_vertex(c+u*x+v*y) for x,y in ((-1,-1),(1,-1),(1,1),(-1,1))]
    face(vs,key,False,[(x/1024,1-y/1024) for x,y in ((x1,y2),(x2,y2),(x2,y1),(x1,y1))])

def signed(x,power):
    return (1 if x>=0 else -1)*abs(x)**power

def sweep(points, radii, key, n=14, axis=X, power=1., perturb=None, closed=False):
    """Parallel transport keeps wrist, cuff and fingers continuous through bends."""
    points=list(map(V,points))
    along=0.
    rings=[]
    uv_rings=[]
    width=axis.copy()
    for i,p in enumerate(points):
        previous=points[i-1] if i or closed else points[0]
        following=points[(i+1)%len(points)] if i<len(points)-1 or closed else points[-1]
        tangent=(following-previous).normalized()
        if abs(tangent.dot(width))>.982:
            width=Z if abs(tangent.z)<.92 else Y
        across=(width-tangent*tangent.dot(width)).normalized()
        height=tangent.cross(across).normalized()
        width=across
        r=radii[i] if isinstance(radii,list) else radii
        rx,ry=r if isinstance(r,tuple) else (r,r)
        ring=[]
        if i:along+=(p-previous).length
        for k in range(n):
            a=tau*k/n
            factor=1.0 if not perturb else perturb(i,a)
            q=p+factor*(across*(rx*signed(cos(a),power))+height*(ry*signed(sin(a),power)))
            ring.append(new_vertex(q))
        rings.append(ring)
        uv_rings.append((along,pi*(rx+ry)))
    for i in range(len(rings) if closed else len(rings)-1):
        j=(i+1)%len(rings)
        for k in range(n):
            l=(k+1)%n
            uv=[(uv_rings[a][0],uv_rings[a][1]*b/n) for a,b in ((i,k),(i,k+1),(j,k+1),(j,k))]
            face([rings[i][k],rings[i][l],rings[j][l],rings[j][k]],key,True,uv)
    if not closed:
        face(list(reversed(rings[0])),key)
        face(rings[-1],key)
    return [[CONVERT.transposed()@v.co for v in ring] for ring in rings]

def ring(p,r1,r2,depth,key,n=32,axis=2,vertical=1.0):
    """A turned component with a short chamfer at each rim."""
    sections=[(r2,-depth/2),(r2,depth/2),(r1,depth/2),(r1,-depth/2)]
    if r2-r1>.0028 and depth>.0028:
        sections=[(r2-.0008,-depth/2),(r2,-depth/2+.0008),(r2,depth/2-.0008),
                  (r2-.0008,depth/2),(r1+.0008,depth/2),(r1,depth/2-.0008),
                  (r1,-depth/2+.0008),(r1+.0008,-depth/2)]
    loops=[]
    for radius,offset in sections:
        verts=[]
        for i in range(n):
            q=V(p)
            q[axis]+=offset
            q[(axis+1)%3]+=cos(tau*i/n)*radius
            q[(axis+2)%3]+=sin(tau*i/n)*radius*vertical
            verts.append(new_vertex(q))
        loops.append(verts)
    for a in range(len(loops)):
        b=(a+1)%len(loops)
        for i in range(n):
            j=(i+1)%n
            face([loops[a][i],loops[a][j],loops[b][j],loops[b][i]],key,sections[a][1]!=sections[b][1])

def bolt(p,axis=0,sign=-1,r=.0034):
    v=(X,Y,Z)[axis]*sign
    c=V(p)
    tube(c,c+v*.0011,r*1.26,'Rubber',16)
    tube(c+v*.0011,c+v*.0017,r,'Steel',14)
    tube(c+v*.0017,c+v*.00187,r*.54,'Frame',6)

def finalise():
    bm.normal_update()
    uv_layer=bm.loops.layers.uv.new('UVMap')
    for f in bm.faces:
        n=f.normal
        a=max(range(3),key=lambda i:abs(n[i]))
        for i,loop in enumerate(f.loops):
            x,y,z=loop.vert.co
            if f in maps:
                uv=maps[f][i]
            else:
                uv=[(-y,z),(x,z),(x,y)][a]
            loop[uv_layer].uv=uv
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.normal_update()
    bm.verts.ensure_lookup_table()
    # Short diffuse-visibility rays give contact detail where the sleeve overlaps the glove.
    # Vertex channels are independent of view and never contain directional lighting.
    bvh=BVHTree.FromBMesh(bm)
    tint=bm.loops.layers.float_color.new('Wear')
    samples=12
    unit=[]
    for j in range(samples):
        y=(j+.5)/samples
        radius=(1-y*y)**.5
        unit.append(V((radius*cos(2.39996*j),radius*sin(2.39996*j),y)))
    for v in bm.verts:
        n=v.normal
        angle=n.to_track_quat('Z','Y')
        occlusion=0.
        for d in unit:
            hit=bvh.ray_cast(v.co+n*.00016,angle@d,.035)
            if hit[0] is not None:
                occlusion+=1.-min(1.,hit[3]/.035)
        illumination=max(.24,1.-occlusion/samples*.92)
        edge=max((1-n.dot(f.normal) for f in v.link_faces),default=0.)
        # Keep the optical glass and the status pixel free from inherited dirt.
        grain=.45+rng.random()*.1
        for loop in v.link_loops:
            loop[tint]=(illumination,min(1.,edge*2.4),grain,1.)
    geo=bpy.data.meshes.new(object_name)
    for k in slots:geo.materials.append(MATS[k])
    bm.to_mesh(geo)
    bm.free()
    geo.validate()
    geo.update()
    geo.color_attributes.active_color_index=0
    geo.color_attributes.render_color_index=0
    obj=bpy.data.objects.new(object_name,geo)
    bpy.context.collection.objects.link(obj)
    print("Created",object_name,len(geo.vertices),"vertices",len(geo.polygons),"triangles",flush=True)
    return obj

def optical_trainer():
    """EC-7 is a sealed industrial training prop. There is no working action."""
    start('EC7_Housing')
    # Pressure shell with the seams and over-mould of a moulded training unit.
    block((0,-.069,-.012),(.055,.069,.218),'Shell',.009,segments=4)
    block((0,-.081,-.016),(.059,.037,.195),'Rubber',.005,segments=3)
    block((0,-.063,.093),(.056,.054,.038),'Frame',.007,segments=3)
    block((0,-.061,.128),(.046,.043,.04),'Anodized',.006)
    block((0,-.089,.186),(.047,.064,.114),'Shell',.008,(-6,0,0),3)
    block((0,-.093,.246),(.055,.082,.022),'Rubber',.008,(-6,0,0),3)
    for side in (-1,1):
        for i in range(6):
            block((side*.023,-.089,.157+i*.012),(.004,.021,.005),'Rubber',.001,(-14,0,0))
    # A blunt orange boot closes the front. The short cylinder has no bore.
    tube((0,-.066,-.430),(0,-.066,-.288),.0184,'Anodized',24)
    tube((0,-.066,-.459),(0,-.066,-.405),.022,'Orange',24)
    tube((0,-.066,-.46),(0,-.066,-.457),.021,'Rubber',24)
    for z in (-.403,-.396,-.388,-.344):
        ring((0,-.066,z),.017,.0205,.0046,'Frame',24)
    # Long polymer fore-end with vent insets, gasket and an orange index stripe.
    block((0,-.068,-.224),(.053,.064,.232),'Frame',.011,segments=4)
    block((0,-.067,-.227),(.057,.059,.218),'Shell',.011,segments=4)
    block((0,-.067,-.319),(.0575,.061,.016),'Orange',.007,segments=3)
    block((0,-.067,-.334),(.058,.061,.014),'Rubber',.005,segments=3)
    block((0,-.044,-.213),(.033,.018,.197),'Anodized',.003,segments=2)
    for side in (-1,1):
        for i in range(8):
            z=-.141-i*.0213
            block((.02845*side,-.062,z),(.0014,.013,.0151),'Frame',.00061,(14,0,0))
            block((.02913*side,-.063,z),(.0014,.0093,.0114),'Rubber',.00044,(14,0,0))
            block((.028*side,-.08,z),(.0028,.0063,.0142),'Anodized',.00059)
        for i in range(4):
            block((.0258*side,-.049,-.069-i*.009),(.0038,.016,.0047),'Frame',.00076,(18,0,0))
        block((side*.028,-.061,.004),(.0043,.041,.101),'Frame',.00205)
        block((side*.030,-.061,.004),(.002,.035,.096),'Anodized',.00089)
        block((side*.0296,-.086,.001),(.0026,.0084,.119),'Shell',.001)
        for z in (-.098,.067,.095):
            bolt((side*.0261,-.063,z),0,side,.00315)
        bolt((side*.0287,-.092,-.081),0,side,.0028)
        bolt((side*.0291,-.092,.052),0,side,.0028)
        # High contrast ID plate on both sides, with the warning just below.
        panel((side*.03108,-.057,.004),(.0,.0,-side*.085),(.0,.01725,0),'Mark',(3,4,1020,203))
        panel((side*.03108,-.072,.004),(.0,.0,-side*.072),(.0,.0095,0),'Mark',(4,211,1018,350))
    block((0,-.118,-.033),(.042,.049,.067),'Frame',.007,(7,0,0),3)
    block((0,-.155,-.038),(.037,.061,.061),'Shell',.004,(7,0,0),3)
    block((0,-.186,-.041),(.041,.015,.067),'Orange',.003,(7,0,0))
    # Rounded grip without a trigger.
    block((0,-.145,.074),(.036,.121,.048),'Rubber',.009,(-14,0,0),3)
    block((0,-.204,.088),(.044,.011,.052),'Frame',.004,(-14,0,0))
    for side in (-1,1):
        for z in (.06,.072,.084,.096):
            block((side*.0184,-.149,z),(.003,.073,.0024),'Shell',.0008,(-14,0,0))
    # Optical alignment rail. The distant orange tab is a passive witness mark.
    block((0,-.034,-.115),(.029,.009,.401),'Frame',.002)
    for i in range(39):
        block((0,-.028,.074-i*.010),(.034,.0067,.0064),'Anodized',.0011)
    block((0,-.021,-.321),(.033,.017,.022),'Frame',.0031)
    for side in (-1,1):
        block((.013*side,-.009,-.32),(.0041,.027,.013),'Frame',.001,(0,0,-side*13))
    block((0,-.008,-.318),(.003,.014,.004),'Orange',.00054)
    # Open reflex sight with clamped feet, reflective objective and captive dials.
    block((0,-.029,-.003),(.052,.017,.077),'Anodized',.004)
    block((0,-.024,-.003),(.057,.015,.067),'Frame',.002)
    for dz in (-.015,.023):
        bolt((-.027,-.026,dz),0,-1,.0038)
        bolt((.027,-.026,dz),0,1,.0038)
    ring((0,0,-.002),.021,.029,.059,'Frame',48)
    ring((0,0,-.023),.0288,.031,.019,'Anodized',48)
    ring((0,0,.0265),.0228,.032,.0108,'Anodized',48)
    ring((0,0,.03179),.021,.027,.001,'Rubber',48)
    ring((0,0,.0324),.0232,.02385,.00055,'Steel',48)
    for i in range(24):
        a=i*pi/12
        block((.0307*cos(a),.0307*sin(a),.0263),(.004,.0027,.009),'Rubber',.00073,(0,0,15*i))
    # Recessed ocular liner, retaining lips and enamel registration marks.
    for z in (.011,.016,.021,.026):
        ring((0,0,z),.0203,.0214,.0011,'Rubber',48)
    ring((0,0,.03265),.025,.027,.0009,'Frame',64)
    for i in range(19):
        a=pi*(.14+.04*i)
        block((.029*cos(a),.029*sin(a),.0321),(.0028 if i%3==0 else .0013,.00082,.0006),
              'Orange' if i==9 else 'Steel',.00017,(0,0,a*180/pi))
    # Cast shoulders, wrist strap anchor, rubber pads and recessed fasteners.
    for side in (-1,1):
        block((side*.023,-.046,.078),(.012,.023,.054),'Frame',.004,segments=3)
        block((side*.025,-.046,.105),(.007,.014,.002),'Rubber',.0008)
        bolt((side*.024,-.046,.106),2,1,.0026)
        for i in range(5):
            block((side*.028,-.047,.061+.008*i),(.004,.016,.003),'Anodized',.001,(12,0,0))
        for z in (-.124,-.283):
            block((side*.025,-.048,z),(.01,.016,.016),'Anodized',.003)
            bolt((side*.030,-.048,z),0,side,.0038)
        for i in range(5):
            block((side*.018,-.135-i*.009,-.036),(.004,.004,.047),'Rubber',.001,(7,0,0))
    ring((-.032,-.076,.084),.009,.012,.005,'Steel',24,0,.72)
    block((-.028,-.076,.084),(.01,.013,.028),'Frame',.003)
    # Small printed stencil on a raised, weather-sealed housing.
    block((0,.0291,-.0125),(.034,.009,.033),'Frame',.003)
    block((0,.034,-.012),(.031,.002,.019),'Anodized',.0009)
    panel((0,.03517,-.011),(.028,0,0),(0,0,-.00436),'Mark',(2,354,1020,508))
    for side in (-1,1):
        tube((side*.024,0,-.004),(side*.035,0,-.004),.012,'Anodized',20)
        tube((side*.035,0,-.004),(side*.039,0,-.004),.013,'Rubber',20)
        tube((side*.039,0,-.004),(side*.0398,0,-.004),.0096,'Frame',20)
        for j in range(14):
            a=j*tau/14
            block((side*.036,.0128*cos(a),-.004+.0128*sin(a)),(.0055,.0022,.0026),'Anodized',.0004,(j*360/14,0,0))
        bolt((side*.0399,0,-.004),0,side,.0026)
    # Knurled cap on the raised enclosure.
    tube((0,.035,-.017),(0,.041,-.017),.0118,'Frame',36)
    tube((0,.041,-.017),(0,.0417,-.017),.0098,'Anodized',36)
    for i in range(28):
        a=tau*i/28
        block((.01185*cos(a),.038,-.017+.01185*sin(a)),(.0014,.005,.0011),'Rubber',.00028,(0,-360*i/28,0))
    block((0,.0419,-.011),(.001,.0005,.006),'Orange',.0002)
    for y in (-.049,-.086):
        bolt((.015,y,.1121),2,1,.0027)
        bolt((-.015,y,.1121),2,1,.0027)
    finalise()
    start('EC7_Optics')
    tube((0,0,-.024),(0,0,-.0237),.02094,'Lens',32)
    tube((0,0,-.018),(0,0,-.0178),.00082,'Pin',12)
    finalise()

def scanner():
    """A sealed inspection reader with its own upright grip and LCD."""
    start('CX3_Reader')
    block((0,-.044,.003),(.11,.106,.152),'Shell',.016,(0,0,0),4)
    block((0,-.044,-.041),(.114,.109,.021),'Orange',.008,segments=3)
    block((0,-.044,-.073),(.115,.111,.032),'Rubber',.011,segments=3)
    block((0,-.044,.047),(.116,.111,.039),'Frame',.011,segments=3)
    block((0,-.04,.079),(.112,.102,.022),'Rubber',.008,segments=4)
    block((0,-.038,.089),(.086,.084,.004),'Anodized',.0017)
    panel((0,-.038,.09112),(.0785,0,0),(0,.076,0),'Screen',(1,513,511,1022))
    block((0,-.136,.074),(.039,.124,.052),'Rubber',.009,(-14,0,0),3)
    block((0,-.196,.089),(.044,.016,.055),'Orange',.004,(-14,0,0))
    for side in (-1,1):
        block((side*.0554,-.041,.003),(.0026,.063,.07),'Frame',.00097)
        panel((side*.057,-.041,.003),(0,0,-side*.059),(0,.029,0),'Mark',(515,779,1021,1020))
        for y in (-.076,-.002):
            bolt((.048*side,y,.0898),2,1,.00238)
        for j in range(4):
            block((side*.0581,-.069,.021-.0102*j),(.0038,.012,.0051),'Anodized',.0012)
        block((side*.048,-.021,-.098),(.012,.04,.031),'Frame',.004)
    tube((0,-.041,-.072),(0,-.041,-.139),.044,'Anodized',32,.039)
    ring((0,-.041,-.133),.033,.044,.029,'Rubber',32)
    for i in range(4):
        ring((0,-.041,-.112+.006*i),.039,.044,.003,'Frame',32)
    block((0,.011,-.005),(.069,.008,.042),'Rubber',.003)
    panel((0,.0151,-.005),(.057,0,0),(0,0,-.029),'Mark',(515,516,1022,773))
    for k in range(3):
        tube((-.017+.017*k,.011,.04),(-.017+.017*k,.015,.04),.0058,'Orange' if k==2 else 'Anodized',16)
    finalise()

def seam(points, key='Seam', radius=.00078, stitches=False):
    if not stitches:
        sweep(points,radius,key,n=6)
        return
    for i in range(len(points)-1):
        a,b=V(points[i]),V(points[i+1])
        count=max(1,int((a-b).length/.0054))
        for j in range(count):
            tube(a.lerp(b,(j+.08)/count),a.lerp(b,(j+.65)/count),radius,key,5)

def forearm(wrist,elbow,end,left):
    """Tailored sleeve with an elastic cuff, stitched side panel and compressed folds."""
    wrist,elbow,end=map(V,(wrist,elbow,end))
    arm=(elbow-wrist).normalized()
    orth=(Y-Y.dot(arm)*arm).normalized()
    side=arm.cross(orth).normalized()
    t=[0,.012,.018,.043,.048,.055,.063,.074,.084,.092,.105,.116,.133,.147,.166,.185,
       .199,.222,.237,.258,.276,.295,.320,.344,.375]
    widths=[.037,.040,.047,.047,.044,.051,.054,.056,.052,.055,.061,.058,
            .054,.064,.061,.069,.063,.065,.062,.071,.068,.072,.074,.072,.068]
    scale=[(w*.899,w*1.065) for w in widths]
    p=[wrist+arm*i for i in t]
    p.extend([elbow.lerp(end,t) for t in (.58,.84,1.)])
    scale.extend([(.069,.074),(.071,.078),(.072,.079)])
    def rumple(i,a):
        if i<5:return 1.+.023*cos(5*a+.4*i)
        return (1.+.056*cos(5*a+i*.51)+.036*sin(3*a-.57*i)+.04*cos(8*a+i*.234)
                +.021*sin(2.31*i+3.*a))
    rings=sweep(p,scale,'Sleeve',n=30,axis=orth,perturb=rumple)
    sweep([wrist+arm*t for t in (.005,.01,.018,.044,.047,.052)],
          [(.039,.045),(.042,.048),(.044,.052),(.045,.052),(.044,.05),(.042,.046)],
          'Seam',n=30,axis=orth,power=.85)
    for d in [.011,.044]:
        sweep([wrist+arm*(d+offset) for offset in (0,.002)],(.045,.053),'Patch',n=30,axis=orth,power=.85)
    # Welded pull tab, stitched to the fastening strap.
    c=wrist+arm*.027+orth*.044
    sweep([c+arm*i for i in (-.014,-.012,.012,.014)],[(.003,.018),(.005,.02),(.005,.02),(.003,.018)],
          'Patch',n=14,axis=orth,power=.31)
    seam([c+orth*.005+side*y for y in [-.015,.015]],'Pipe',.00045,True)
    for k in (3,9 if left else 23):
        rail=[r[k]*1.003 for r in rings[6:22]]
        seam(rail,'Seam',.0012)
        seam(rail,'Pipe',.00034,True)
    for j in [8,12,18]:
        seam([rings[j][i] for i in range(26,30)]+[rings[j][i] for i in range(0,5)],'Seam',.00061)

def finger(path,width,up=Y):
    path=[V(p) for p in path]
    segments=[]
    for j in range(len(path)-1):
        a,b=path[j],path[j+1]
        prev=path[max(0,j-1)]
        nxt=path[min(j+2,len(path)-1)]
        for t in [0.,.34,.66]:
            # Catmull-Rom interpolation smooths the flexion of each knuckle.
            points=((2*a)+(-prev+b)*t+(2*prev-5*a+4*b-nxt)*t*t+(-prev+3*a-3*b+nxt)*t*t*t)*.5
            segments.append(points)
    segments.append(path[-1])
    axis=(path[-1]-path[-2]).normalized()
    sizes=[width*(1.-.236*i/(len(segments)-1))*(1.+.051*cos(i*2.094)) for i in range(len(segments))]
    segments.extend([path[-1]+axis*width*.43,path[-1]+axis*width*.667])
    sizes.extend([width*.582,width*.189])
    result=sweep(segments,[(w,w*.929) for w in sizes],'Glove',n=12,axis=up,power=.855)
    for joint in (3,6):
        if len(result)<=joint+2:continue
        seam(result[joint][:7],'Patch',.00068)
    seam([r[2] for r in result[:-1]],'Pipe',.00036)
    for i in (2,5):
        if i+1>=len(result)-1:continue
        a=result[i][0]; b=result[i+1][0]
        tube(a,b,width*.294,'Patch',8)

def arms():
    # The primary grip is shared by the two instruments. The index finger rests along the housing.
    start('Right_Grip')
    forearm((.068,-.153,.125),(.28,-.338,.361),(.296,-.443,.343),False)
    sweep([(.074,-.155,.133),(.063,-.154,.121),(.046,-.144,.097),(.036,-.139,.072),
           (.033,-.139,.058),(.03,-.141,.05)],
          [(.028,.033),(.036,.041),(.044,.032),(.049,.024),(.046,.021),(.031,.017)],
          'Glove',n=22,axis=Y,power=.77)
    for i in range(4):
        y=-.11-i*.0219
        block((.057-i*.001,y,.079+i*.0025),(.014,.018,.032),'Patch',.006,(5,-11,0),3)
    finger([(.039,-.108,.076),(.034,-.097,.046),(.037,-.1,.017),(.032,-.098,-.008),
            (.028,-.102,-.021)],.0121)
    for i in range(3):
        y=-.127-.0224*i
        z=.043+.0051*i
        finger([(.035,y,.073+i*.005),(.026,y,z),(.006,y,z-.009),(-.014,y,z-.004),
                (-.022,y,z+.009)],.0121-.00066*i,up=X)
    finger([(.031,-.126,.112),(.002,-.111,.11),(-.021,-.103,.089),(-.028,-.098,.059),
            (-.027,-.094,.041)],.0159)
    ellipsoid((.038,-.138,.114),(.046,.074,.019),'Patch',(-24,14,0))
    seam([(.068,-.125,.117),(.058,-.109,.094),(.046,-.101,.068)],'Pipe',.00056,True)
    finalise()
    # Support hand cups the forward grip, with four fingers wrapped underneath.
    start('Left_Support')
    forearm((-.072,-.122,-.162),(-.315,-.292,.043),(-.352,-.47,.144),True)
    sweep([(-.076,-.123,-.16),(-.063,-.118,-.179),(-.047,-.112,-.197),
           (-.033,-.108,-.219),(-.016,-.108,-.231),(-.004,-.107,-.233)],
           [(.029,.032),(.035,.035),(.04,.028),(.047,.023),(.047,.021),(.041,.016)],
           'Glove',n=24,axis=Z,power=.729)
    for i in range(4):
        z=-.267+.022*i
        d=.0119-.00052*i
        finger([(-.024,-.104,z),(-.001,-.111,z),(.021,-.105,z+.002),
                (.035,-.091,z+.001),(.037,-.069+i*.002,z+.001)],d,up=Y)
    # The thumb is above the fingers and follows the side of the fore-end.
    finger([(-.061,-.095,-.182),(-.049,-.079,-.195),(-.042,-.061,-.214),
            (-.038,-.052,-.24),(-.036,-.05,-.258)],.0161,up=X)
    ellipsoid((-.054,-.101,-.207),(.033,.044,.065),'Patch',(29,-3,-11))
    for i in range(3):
        z=-.218+.009*i
        block((-.056,-.079-.003*i,z),(.009,.007,.0046),'Glove',.0018,(23,10,0))
    seam([(-.067,-.113,-.177),(-.067,-.09,-.196),(-.055,-.073,-.204),
          (-.047,-.059,-.228)],'Pipe',.00048,True)
    finalise()

def build():
    optical_trainer()
    scanner()
    arms()
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'source_assets/equipment.blend'),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(OUTPUT/'equipment.glb'),export_format='GLB',export_yup=True,
                              export_texcoords=True,export_normals=True,export_tangents=True,
                              export_animations=False,export_materials='EXPORT',export_vertex_color='ACTIVE',export_all_vertex_colors=False,
                              export_cameras=False,export_lights=False)
if __name__=='__main__':
    build()
