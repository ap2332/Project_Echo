"""Office layout and points of interest. No NPCs, objectives or combat objects."""
import math
from kit import V,X,Y,Z,ROT,basis,np
from architecture import H

def papers(s,p,yaw=0,n=3):
    for i in range(n):
        ofs=V((s.rng.uniform(-.095,.095),.002*i,s.rng.uniform(-.058,.058)))
        s.box(V(p)+ofs,(.208,.00154,.29),'paper' if i%2 else 'folder',r=ROT(yaw+s.rng.uniform(-18,18)),shade=False,omit='ZzXxy')

def station(s,x,z,yaw=0,y=0,desk='Desk',chair=True):
    r=ROT(yaw)
    p=V((x,y,z))
    metal=desk=='metal_office_desk'
    size=(1.974,.786,.938) if metal else (1.666,.752,.78)
    s.prop(desk,p,yaw,1,0,proxy=size,surface='wood')
    s.prop('Terminal',p+Y*(size[1]+.001)+r@Z*(-.027),yaw+s.rng.uniform(-4,4),1,28)
    if chair:s.prop('Chair',p+r@Z*s.rng.uniform(.73,.93),yaw+180+s.rng.uniform(-22,22),1,39,proxy=(.561,.931,.545))
    if s.rng.random()<.89:papers(s,p+Y*(size[1]+.002)+r@X*(-.537),yaw)
    if s.rng.random()<.61:s.prop('Mug',p+Y*(size[1]+.002)+r@X*.62+r@Z*.159,yaw,1,15)
    if s.rng.random()<.51:s.prop('Computer',p+r@X*.491+r@Z*(-.057),yaw,1,24)
    s.cable(p+r@Z*(-.398)+Y*.73,p+r@X*.42+r@Z*(-.37)+Y*.133,.26,.008,'rubber',6)
    s.cable(p+r@X*.477+r@Z*(-.37)+Y*.084,p+r@X*.653+r@Z*.007+Y*.036,.033,.006,'rubber',6)

def notice(s,p,yaw=0,title="SITE NOTICES"):
    R=ROT(yaw)
    p=V(p)
    s.box(p,(1.847,1.082,.052),'cardboard',r=R,d=8)
    for i in [-1,1]:
        s.box(p+Y*(.54*i),(1.91,.049,.083),'frame',r=R)
        s.box(p+R@X*(.927*i),(.051,1.098,.083),'frame',r=R)
    s.sign(p+Y*.397+R@Z*.031,1.585,.145,title,'navy',yaw,bare=True)
    for k in range(6):
        for j in range(2):
            c=p+Y*(.099-j*.334)+R@X*(-.706+k*.281)+R@Z*.033
            s.box(c,(.223,.276,.004),'paper' if k%3!=1 else 'folder',r=R@basis(rz=s.rng.uniform(-5,5)),shade=False)
            for i in range(s.rng.randint(3,7)):
                s.box(c+Y*(.064-i*.021)+R@Z*.003,(s.rng.uniform(.11,.171),.005,.0014),'print',r=R,shade=False,omit='XxYyz')
            s.box(c+Y*.127+R@Z*.007,(.014,.014,.009),'red',r=R)

def meeting(s,x,y,z,span,count,board=False):
    s.prop('Conference',(x,y,z),0,(span/4,1,1),0,proxy=(span,.762,1.432),surface='wood')
    for i in [-1,1]:
        for j in range(count):
            u=x+(j-(count-1)/2)*(span-.45)/count
            s.prop('Chair',(u,y,z+i*s.rng.uniform(1.036,1.226)),(180 if i==1 else 0)+s.rng.uniform(-11,11),.969,39,proxy=(.543,.917,.509))
            if s.rng.random()<.43:papers(s,(u,y+.765,z+.464*i))
    if board:
        for side in [-1,1]:
            s.prop('Chair',(x+side*(span/2+.503),y,z),-90*side,1,41,proxy=(.517,.951,.546))
        s.prop('office_notepads',(x-1.25,y+.767,z-.078),3,.922,19)
        s.prop('Mug',(x+.859,y+.764,z+.178),13,1,14)
        s.box((-28.832,y+1.753,z),(.13,1.663,3.534),'frame','metal')
        s.box((-28.754,y+1.753,z),(.031,1.533,3.4),'screen')
        s.box((-28.59,y+.341,z),(.623,.683,3.646),'walnut','wood',d=7)
        s.sign((-15.10,y+1.733,6.053),3.998,.656,'C A L D E R    /    0 3','navy',270)
        s.prop('Clock',(-28.846,y+2.34,3.27),90,1,32)
    else:
        s.box((x,y+1.748,-1.833),(2.814,1.372,.071),'frame',d=6)
        s.box((x,y+1.748,-1.879),(2.709,1.279,.029),'white',d=8)

def files(s,x,y,z,angle=0,n=1,tall=False):
    for k in range(n):
        p=V([x,y,z])+(ROT(angle)@X)*k*(.836 if tall else .546)
        s.prop('Locker' if tall else 'Files',p,angle,1,0,proxy=(.789,1.921,.487) if tall else (.511,1.291,.641),surface='metal')
        if not tall and k%3==0:papers(s,p+Y*1.299,angle,4)

def bathroom(s,x,y,width,sign):
    # Recessed stall and duct chase leave an open lane from the door.
    s.box((x,y+.0036,-6.304),(width-.164,.008,9.047),'tile','tile',d=12,omit="XxZzy")
    for side in [-1,1]:
        s.box((x+side*(width*.5-.092),y+1.04,-6.31),(.018,2.08,9.028),'tile',d=9)
    s.prop('Sink',(x-.5*width+.37,y+.01,-4.73),90,1,36,proxy=(.694,.834,.574))
    s.box((x-.5*width+.12,y+1.58,-4.73),(.041,.85,.69),'mirror')
    s.prop('Toilet',(x+.11,y+.01,-9.7),0,1,30,proxy=(.549,.812,.712))
    s.box((x+width*.5-.405,y+1.01,-7.68),(.63,1.796,.054),'blinds','concrete',d=7)
    s.prop('Bin',(x+.5*width-.37,y+.01,-3.41),0,1,25,proxy=(.315,.489,.318))
    s.prop('AirVent',(x,y+3.13,-9.71),0,1,22)

def common_room(s,x,y,z,width):
    for k in range(2):
        s.prop('Sofa',(x+(width*.5-.809)*(-1 if k==0 else 1),y,z),90 if k==0 else -90,1,40,proxy=(2.05,.879,.842))
    s.prop('Coffee',(x,y,z),90,1,38,proxy=(1.25,.45,.62),surface='wood')
    papers(s,(x,y+.452,z+.163))
    s.prop('Mug',(x-.107,y+.451,z-.445),48,1,12)

def kitchen(s,x,y,z):
    s.prop('Kitchen',(x,y,z),0,1,0,proxy=(2.69,.931,.657))
    s.prop('Mug',(x+.752,y+.932,z+.021),34,1,17)
    s.prop('Water',(x+1.829,y,z),0,1,40,proxy=(.412,1.28,.428))
    s.prop('Bin',(x-1.744,y,z+.01),0,1,22,proxy=(.317,.494,.32))
    s.prop('Clock',(x-1.157,y+2.39,z-.323),0,1,28)

def furnish(s):
    s.area('Front_Desk')
    s.prop('Reception',(-19.327,0,5.912),-90,1,0,proxy=(4.184,1.107,1.15),surface='wood')
    s.prop('Terminal',(-19.11,.811,6.12),90,.82,24)
    s.prop('Chair',(-18.098,0,5.946),-82,1,36,proxy=(.57,.93,.51))
    s.prop('Mug',(-19.377,.814,7.109),82,1,18)
    s.prop('Sofa',(-26.245,0,5.578),90,1.075,40,proxy=(2.204,.945,.903))
    s.prop('Coffee',(-25.073,0,5.562),90,.972,37,proxy=(1.211,.439,.611),surface='wood')
    papers(s,(-25.095,.442,5.785))
    s.prop('Water',(-26.351,0,3.225),90,1,40,proxy=(.424,1.293,.409))
    s.prop('Bin',(-18.634,0,8.362),0,1,24,proxy=(.326,.493,.314))
    s.prop('Clock',(-17.15,2.29,5.909),-90,1.31,38)
    s.sign((-17.139,1.62,5.91),2.93,.52,'CALDER    /    03','navy',270)
    s.sign((-19.923,.694,5.92),2.822,.33,'R E C E P T I O N','cream',270,bare=True)
    notice(s,(-26.864,1.717,8.405),90,'TERMINAL   /   03')
    s.switch('notices',(-26.795,1.545,8.402),90,'Read notice','inspect','LIFT OUT OF SERVICE    /    Use the stairs opposite reception.')
    s.box((-22,.006,9.521),(3.966,.012,1.799),'mat','concrete',d=12)
    s.sign((-22,.015,9.521),2.38,.48,'C A L D E R','cream',0,flat=True,bare=True)
    for p in [(-24.98,.009,7.5),(-21.181,.009,3.23),(-20.28,.009,3.43),(-27.03,.007,-.697)]:
        papers(s,p,s.rng.randrange(93),s.rng.randint(1,3))
    s.area('Staff_Furniture')
    for x in [-35.783,-32.949,-29.571]:
        for z,yaw in [(5.29,180),(6.122,0)]:station(s,x,z,yaw)
        s.box((x,1.017,5.702),(1.679,.544,.032),'fabric',d=7)
    files(s,-36.364,0,10.49,180,2)
    files(s,-27.65,0,8.56,-90,3,True)
    notice(s,(-27.139,1.476,4.503),270,'ROSTER   /   WEEK  41')
    s.prop('Bin',(-36.77,0,4.011),0,1,21,proxy=(.32,.49,.31))
    station(s,-15.563,7.359,90,0,'metal_office_desk')
    station(s,-11.17,9.689,180,0,'metal_office_desk')
    files(s,-11.983,0,3.828,-90,2)
    s.prop('cardboard_box_01',(-15.241,0,4.984),22,.94,22,proxy=(.37,.322,.49))
    for i in range(3):
        s.prop('Barrel_02',(-9.168+i*.86,.005,4.757),33*i,.74,27,proxy=(.352,.661,.35))
    s.prop('Locker',(-6.604,0,3.457),-90,1,0,proxy=(.789,1.921,.487))
    s.prop('WetFloorSign_01',(-9.031,0,3.795),-22,1,25)
    meeting(s,-34.557,0,-6.411,3.21,3)
    station(s,-28.425,-7.873,0,0,'metal_office_desk')
    files(s,-30.43,0,-5.418,90,3)
    kitchen(s,-17.653,0,-10.398)
    s.prop('Coffee',(-16.718,0,-6.147),90,1.21,34,proxy=(1.51,.546,.74))
    for i in [0,1]:
        bathroom(s,[-13.75,-11.25][i],0,2.5,i)
        bathroom(s,[-11.25,-7.75][i],H,3.5,i)
    files(s,-9.53,0,-4.547,90,6,True)
    for x in [-8.39,-7.452,-6.687]:
        s.prop('utility_box_01',(x,.0,-9.895),0,1.36,31,proxy=(.706,1.519,.57))
        s.pipe((x,1.454,-9.851),(x,3.151,-9.851),.046,'conduit')
    s.prop('portable_generator',(-6.885,0,-6.973),-90,1,30,proxy=(.811,.569,.56))
    s.switch('mains',(-6.237,1.377,-4.775),270,'Building power','power')
    s.sign((-6.198,1.883,-4.775),1.37,.337,'MAIN   /   400 V','dock',270)
    s.sound('hum',(-7.861,1.288,-9.1),9,-9)
    s.sound('drain',(-12.54,.588,-6.846),5,-22)
    upstairs(s)

def upstairs(s):
    s.area('Upper_Furniture')
    meeting(s,-22,H,6.48,7.411,6,True)
    station(s,-33.45,7.604,180,H,'metal_office_desk')
    s.prop('Sofa',(-37.167,H,5.673),90,1,39,proxy=(2.05,.875,.844))
    files(s,-29.469,H,5.667,-90,5)
    common_room(s,-10.454,H,6.13,7.623)
    s.prop('Water',(-13.918,H,2.583),0,1,33,proxy=(.416,1.291,.417))
    s.prop('Clock',(-6.151,H+2.237,4.845),-90,1,24)
    common_room(s,-16.55,H,-5.632,6.62)
    kitchen(s,-16.591,H,-10.429)
    for x in [-37.47,-34.04,-31.45]:
        files(s,x,H,-4.416 if x<-34.5 else -9.49,90 if x<-34.5 else -90,7,True)
    for k in range(3):
        s.prop('cardboard_box_01',(-32.517,H,-7.538+k*.694),k*11,.891,24,proxy=(.35,.31,.471))
    files(s,-26.385,H,-9.118,-90,5,True)
    s.prop('Bench',(-28.374,H,-10.239),0,1,0,proxy=(2.09,.911,.779))
    s.prop('metal_toolbox',(-28.872,H+.917,-10.271),10,1,24)
    s.prop('Barrel_02',(-30.171,H,-6.666),0,1,26,proxy=(.463,.877,.461))
    s.switch('register',(-31.12,H+1.28,-2.96),-90,'Read index','inspect','ARCHIVE    /    Container manifests, racks 01 – 04.')
    for y in (0,H):
        for x,z in [(-27.41,.336),(-12.232,-.523),(-37.124,.217)]:
            papers(s,(x,y+.006,z),s.rng.randint(0,90),2)
        for x in [-35.7,-29.174,-19.022,-12.86,-7.74]:
            for z in [-6.991,5.991]:
                s.prop('AirVent',(x,y+3.137,z),0,1,31)
