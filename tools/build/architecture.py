"""Calder Freight, administration and transfer spine. Floor datum = 0 m."""
from kit import X,Y,Z,V,ROT,basis,np,math

H=3.4
CEIL=3.16
WEST,EAST=-38,-6
WING=1.72

def frame(s,x,z,y,yaw,width,height,m='frame',sill=False,depth=.23):
    R=ROT(yaw)
    for a in [-1,1]:
        s.box(V([x,y+height/2,z])+R@X*a*(width/2-.035),(.07,height,depth),m,r=R)
    s.box((x,y+height-.04,z),(width,.08,depth),m,r=R)
    if sill:s.box((x,y+.024,z),(width,.048,depth+.045),'zinc',r=R)

def door(s,x,z,y,yaw,width=1.29,height=2.31,key='Office',leaf='timber',start=0,sign=True):
    R=ROT(yaw)
    u=R@X
    face=R@Z
    frame(s,x,z,y,yaw,width,height,depth=.28)
    w=width-.14
    count=2 if w>1.85 else 1
    for i in range(count):
        # Local X is the leaf direction. Mirroring keeps the two meeting stiles together.
        side=1 if i==0 else -1
        pivot=V((x,y,z))-u*w*.5*side
        s.doors.append([s.group,key,leaf,pivot,yaw,w/count-.012,height-.092,side,start if i==0 else 0])
    if sign:
        s.sign(V((x,y+2.61,z))+face*.137,min(width+.15,1.65),.30,key,'navy',yaw)
    s.box((x,y+.005,z),(width,.01,.27),'sill',r=R,shade=False)
    if count>1:
        # The inactive leaf is operable from either side.
        for k in [-1,1]:
            s.pipe(V((x,y+height-.02,z))+u*.43*k+face*.15,
                   V((x,y+height-.02,z))+u*.73*k+face*.15,.028,'steel',8)

def partition(s,a,b,const,y,*,along_x=True,port=None,m='office',key=None,leaf='timber',south=True,initial=0,glass=None,switch=None):
    sign=1 if south else -1
    yaw=(0 if along_x else 90)+(0 if south else 180)
    def pt(x,h=0,offset=0):return (x,y+h,const+offset) if along_x else (const+offset,y+h,x)
    def dims(w,h,t):return (w,h,t) if along_x else (t,h,w)
    holes=[]
    if port:
        mid,width=port
        holes.append((mid-width*.5,mid+width*.5,'door'))
    if glass:holes.append((*glass,'glass'))
    def fill(l,r,lo,hi):
        if r-l<.002 or hi-lo<.002: return
        c,w=(l+r)*.5,r-l
        s.box(pt(c,(hi+lo)/2),dims(w,hi-lo,.15),m,"concrete",d=13,occlude=w>1.4)
        if lo==0:
            for side in [-1,1]:
                s.box(pt(c,.055,side*.083),dims(w,.11,.018),'baseboard')
    cursor=a
    for l,r,t in sorted(holes):
        assert l>=cursor-.001 and b>=r-.001,(s.group,l,r,a,b,cursor)
        fill(cursor,l,0,CEIL)
        if t=='door':
            fill(l,r,2.31,CEIL)
            if key:
                x,_,z=pt(mid)
                door(s,x,z,y,yaw,width,key=key,leaf=leaf,start=initial)
                if switch:
                    pos=r+.24 if r+.48<=b else l-.24
                    s.switch(switch,pt(pos,1.21,.104*sign),yaw,key+' lights')
        else:
            fill(l,r,0,.98)
            fill(l,r,2.59,CEIL)
            x,_,z=pt((l+r)/2)
            frame(s,x,z,y+.98,yaw,r-l,1.61,sill=True,depth=.185)
            for at in np.arange(l+1.3,r-.35,1.3):
                s.box(pt(at,1.78),dims(.045,1.55,.10),'frame')
            s.box(pt((l+r)/2,1.78),dims(r-l,1.57,.012),'glass','concrete',shade=False,omit="XxYyz" if along_x else "ZzYyx")
        cursor=r
    fill(cursor,b,0,CEIL)

def facade(s,start,end,const,y,normal,bays,material='cement'):
    """Bays list actual openings. Recessed lintels, projecting drip edges and glazing."""
    horizontal=normal in (0,180)
    out=1 if normal in (0,90) else -1
    def pt(a,h,dist=0):return (a,y+h,const+out*dist) if horizontal else (const+out*dist,y+h,a)
    def sz(w,h,t):return (w,h,t) if horizontal else (t,h,w)
    def solid(a,b,lo,hi,mat=None):
        if b-a<.005:return
        center=(a+b)/2
        s.box(pt(center,(lo+hi)/2),sz(b-a,hi-lo,.25),mat or material,'concrete',d=11,occlude=(hi-lo)>.6 and b-a>1.6)
        if lo==0:s.box(pt(center,.06,-.134),sz(b-a,.12,.019),'baseboard')
    cursor=start
    for c,w,kind in bays:
        a,b=c-w/2,c+w/2
        assert cursor<=a+.005 and b<=end+.005,(s.group,c,w,a,cursor,end)
        solid(cursor,a,0,CEIL)
        if kind in ('window','hatch','ribbon'):
            lo={'window':.90,'hatch':1.86,'ribbon':.68}[kind]
            hi=2.72
            solid(a,b,0,lo)
            solid(a,b,hi,CEIL)
            x,_,z=pt(c,lo)
            frame(s,x,z,y+lo,normal,w,hi-lo,m='frame',sill=True,depth=.168)
            s.box(pt(c,lo-.047,.056),sz(w+.16,.085,.403),'limestone',d=6)
            s.box(pt(c,hi+.017,.130),sz(w+.13,.045,.16),'zinc')
            n=max(1,round(w/1.18))
            for i in range(1,n):
                s.box(pt(a+i*w/n,(lo+hi)/2),sz(.053,hi-lo-.08,.126),'frame')
            if kind!='hatch':s.box(pt(c,hi-.45),sz(w-.1,.044,.13),'frame')
            s.box(pt(c,(lo+hi)/2,.013),sz(w,hi-lo,.015),'glass','concrete',daylight_pane=True,shade=False,omit='XxYyz' if horizontal else 'ZzYyx')
            if kind=='window' and s.rng.random()<.49:
                # Venetian blinds stop at a different height in each room.
                for k in range(s.rng.randint(4,20)):
                    s.box(pt(c,hi-.11-.061*k,-.168),sz(w-.09,.019,.069),'blinds',shade=True)
                for u in [a+.28,b-.28]:
                    s.box(pt(u,hi-.49,-.19),sz(.009,.82,.013),'paper',shade=False)
        elif kind=='link':
            solid(a,b,2.78,CEIL)
            x,_,z=pt(c,0)
            frame(s,x,z,y,normal,w,2.78,depth=.292)
            s.sign(pt(c,2.965,-.15),2.31,.28,'02  /  TRANSFER HALL    ›','navy',normal+180)
        else:
            ht=2.60 if kind=='entry' else 2.31
            solid(a,b,ht,CEIL)
            x,_,z=pt(c,0)
            door(s,x,z,y,normal,w,ht,'Reception' if kind=='entry' else 'Exit','glazed' if kind=='entry' else 'steel',99 if kind=='entry' else 0,False)
            s.sign(pt(c,ht+.203,-.154),1.05,.264,'EXIT   ›','exit',normal+180)
        cursor=b
    solid(cursor,end,0,CEIL)

def railing(s,a,b,h=1.03,mat='frame',offset=.0,collision=True):
    a,b=V(a),V(b)
    n=max(1,math.ceil(np.linalg.norm(b-a)/1.55))
    for j in range(n+1):
        p=a+(b-a)*j/n
        s.pipe(p,p+Y*h,.024,'zinc',8)
        s.pipe(p,p+Y*.05,.052,'steel',10)
    for height in [.21,.58,h]:
        s.pipe(a+Y*height,b+Y*height,.032 if height==h else .014,mat,10)
    if collision:
        f=b-a
        yaw=math.degrees(math.atan2(-f[2],f[0]))
        s.collision((a+b)/2+Y*h/2,(np.linalg.norm(f[[0,2]]),h,.086),"metal",ROT(yaw))

def stair_run(s,x,z,span,tread,count,rise,base,width,mat='terrazzo',ext=False):
    """Top tread and smooth collision meet the upper landing at the same elevation."""
    dy=rise/count
    for i in range(count):
        mid=z+span*tread*(i+.5)
        high=base+(i+1)*dy
        s.box((x,high-dy*.5,mid),(width,dy,tread),mat,d=12)
        s.box((x,high-.006,mid-span*(tread*.5-.019)),(width+.012,.019,.044),'sill')
        if i in (0,count-1):
            s.box((x,high+.001,mid),(width-.03,.003,.045),'yellow',shade=False)
    run=tread*count
    rot=basis(rx=-span*math.degrees(math.atan2(rise,run)))
    thick=.19
    center=V((x,base+rise/2,z+span*run/2))
    s.collision(center-rot@Y*.11,(width,.22,math.hypot(run,rise)),'metal' if ext else 'concrete',rot)
    s.box(center-rot@Y*thick*.56,(width-.02,thick,math.hypot(run,rise)),mat,r=rot,d=7)
    for side in [-1,1]:
        edge=x+side*(width*.5-.035)
        a,b=V([edge,base,z]),V([edge,base+rise,z+span*run])
        s.beam(a,b,.068,.245,'steel')
        railing(s,a,b,1.11,'yellow' if ext else 'steel',collision=False)
        for j in range(count):
            pos=a+(b-a)*(j+.5)/count+Y*.55
            s.collision(pos,(.079,1.28,tread),'metal')

def admin(s):
    for floor in range(2):
        y=floor*H
        s.area('Admin_%d_Shell'%(floor+1))
        def slab(l,r,a,b,mat,level):
            s.box(((l+r)/2,level-.12,(a+b)/2),(r-l,.24,b-a),mat,'tile' if mat in ('terrazzo','tile','lino') else 'concrete',d=12,occlude=True)
        if floor==0:
            slab(-38.13,-5.87,-11.13,11.13,'terrazzo',y)
        else:
            slab(-38.13,-24.5,-11.13,11.13,'terrazzo',H)
            slab(-21.5,-5.87,-11.13,11.13,'terrazzo',H)
            slab(-24.5,-21.5,-3,11.13,'terrazzo',H)
            slab(-24.5,-21.5,-11.13,-9,'terrazzo',H)
        facade(s,WEST,EAST,11,y,0,[(-35,4,'window'),(-29.8,4.2,'window'),(-25.35,2.5,'ribbon'),(-22,3.15,'entry' if floor==0 else 'ribbon'),(-18.65,2.5,'ribbon'),(-14.2,4.2,'window'),(-9,4,'window')])
        facade(s,WEST,EAST,-11,y,180,[(-34.5,4.6,'window'),(-28.5,3.45,'window'),(-23,4.4,'ribbon'),(-17.5,3,'window'),(-13.75,1.63,'hatch'),(-11.25,1.63,'hatch'),(-8.05,2.6,'hatch')])
        facade(s,-11,11,WEST,y,270,[(-7.8,3.88,'window'),(-3.93,2.08,'window'),(0,1.69,'exit'),(4.67,3.47,'window'),(8.68,2.70,'window')])
        facade(s,-11,11,EAST,y,90,[(-7.87,3.72,'hatch'),(0,3.14,'link' if floor==0 else 'window'),(7.74,3.89,'window')])
        for z in [-11.17,11.17]:
            s.box((-22,y+CEIL-.082,z),(32.5,.17,.13),'trim')
            s.box((-22,y+.16,z),(32.42,.315,.076),'foundation',d=7) if y else None
            for x in [-37.88,-32.46,-27.17,-16.93,-11.68,-6.12]:
                s.box((x,y+1.55,z),(.19,3.1,.13),'limestone',d=6)
        for x in [-38.17,-5.83]:
            s.box((x,y+CEIL-.082,0),(.13,.17,22.42),'trim')
        s.area('Admin_%d_Interior'%(floor+1))
        for x in [-31,-26,-20]+([-15,-12.5,-10] if floor==0 else [-13,-9.5]):
            partition(s,-10.88,-WING,x,y,along_x=False)
        nrooms=[(-37.88,-31,-34.6,'Meeting  A'),(-31,-26,-28.2,'Office  01'),(-26,-20,-23,''),(-20,-15,-17.7,'Kitchen'),(-15,-12.5,-13.76,'WC  /  W'),(-12.5,-10,-11.24,'WC  /  M'),(-10,-6.12,-8.2,'Power')]
        if floor:nrooms=[(-37.88,-31,-34.6,'Files'),(-31,-26,-28.2,'Service'),(-26,-20,-23,''),(-20,-13,-16.55,'Studio'),(-13,-9.5,-11.2,'WC  /  W'),(-9.5,-6.12,-7.75,'WC  /  M')]
        for l,r,mid,title in nrooms:
            circuit=str(floor+1)+'_'+title.replace(' / ','')
            partition(s,l,r,-WING,y,port=(mid,1.31 if title else 3.2),key=title,leaf='steel' if title in ('Files','Power','Service') else 'timber',switch=circuit if title else None,initial=93 if title in ('Meeting  A','Studio','Kitchen') else 0)
            if title:
                s.marker('L%d %s'%(floor+1,title),mid,y,-2.72)
                active=title in ['Kitchen','Office  01','WC  /  W','Studio']
                for i,z in enumerate([-4.33,-8.2]):
                    s.light(circuit,((l+r)/2,y+3.02,z),4.8 if r-l>4 else 3.24,2.12 if r-l>4 else 1.45,4390,active,0,i==0)
        if floor==0:
            for x in [-27,-17]:partition(s,WING,10.88,x,y,along_x=False)
            partition(s,WEST+.12,-27,WING,y,port=(-31.15,1.55),key='Office floor',south=False,initial=98,glass=(-37.42,-32.42),switch='Staff')
            partition(s,-27,-17,WING,y,port=(-22,5.02),south=False)
            partition(s,-17,-10,WING,y,port=(-14.88,1.47),key="Dispatch",south=False,glass=(-13.6,-10.44),switch='Dispatch')
            partition(s,-10,-6.12,WING,y,port=(-8.27,1.26),key='Janitor',south=False,leaf='steel',switch='Closet')
            partition(s,WING,5.37,-10,y,along_x=False)
            partition(s,-10,-6.12,5.37,y)
            s.light('Closet',(-8.03,3.02,3.39),3.15,1.9,4100,False)
            s.marker('Janitor',-8.27,y,2.67)
            s.marker('Reception',-22,y,8.8)
            rooms=[('Staff',-35.27,-29.67,True),('Lobby',-24.65,-19.35,True),('Dispatch',-14.6,-9.12,False)]
            s.switch('Lobby',(-17.103,1.21,9.55),-90,'Reception lights')
        else:
            for x in [-29,-15]:partition(s,WING,10.88,x,y,along_x=False)
            partition(s,-37.88,-29,WING,y,port=(-31.13,1.39),key='Director',south=False,glass=(-37.4,-32.41),switch='Director')
            partition(s,-29,-15,WING,y,port=(-22,2.88),key='Conference',south=False,glass=(-28.55,-24),switch='Board',initial=100,leaf='glazed')
            partition(s,-15,-6.12,WING,y,port=(-11.8,1.52),key='Lounge',south=False,initial=93,switch='Lounge')
            rooms=[('Director',-35.2,-31.4,False),('Board',-25.75,-18.25,True),('Lounge',-12.73,-8.06,True)]
        for key,l,r,enabled in rooms:
            entry={'Staff':-31.15,'Dispatch':-14.88,'Director':-31.13,'Lounge':-11.8}.get(key,-22)
            s.marker(key,entry,y,2.59)
            for x in [l,r]:
                for z in [4.11,8.5]:
                    if key=='Dispatch' and z<5 and x>-10:continue
                    s.light(key,(x,y+3.02,z),5.75,2.15,4200 if key!='Lobby' else 3880,enabled,90,(x==l and z<5))
        corridor='Spine %d'%(floor+1)
        s.switch(corridor,(-25.25,y+1.21,-1.61),0,'Corridor lights')
        for i,x in enumerate(np.arange(-36,-6,4)):
            s.light(corridor,(x,y+3.02,0),4.6,1.82,4300,True,90,i%4==0)
        s.sign((-23,y+2.76,-1.60),2.52,.32,'STAIRS    /    02  ↑' if not floor else 'STAIRS    /    01  ↓','navy')
        for x in [-35.8,-16.1]:
            s.prop('korean_fire_extinguisher_01',(x,y,-1.44),-8,1,26)
            s.sign((x,y+1.6,-1.613),.29,.38,'FIRE','fire')
        s.prop('fire_alarm',(-37.825,y+1.38,1.23),90,1,20)
        s.sign((-37.84,y+1.62,-1.185),.55,.59,'0'+str(floor+1),'blue',90)
        s.marker('L%d corridor west'%(floor+1),-36,y,0)
        s.marker('L%d corridor east'%(floor+1),-7.3,y,0)
        s.sound('hum',(-30,y+2.85,0),5,-26)
        for z in [-1.5,1.5]:
            s.box((-22,y+3.089,z),(31.72,.11,.18),'plaster')
            s.pipe((-37.7,y+2.948,z),(-6.2,y+2.948,z),.029,'conduit',8)
        for x in np.arange(-36,-6,5):
            s.prop('AirVent',(x,y+3.138,1.0),0,1,26)
        for x in [-36,-31,-25,-19,-12,-8]:
            s.prop('Outlet',(x,y+.29,10.84),180,1,12)
    s.area("Main_Stair")
    stair_run(s,-23,-3,-1,.30,20,H,0,2.87)
    for x in [-24.48,-21.52]:
        railing(s,(x,H,-9),(x,H,-3),1.09)
    railing(s,(-24.48,H,-3),(-21.52,H,-3),1.09)
    s.sign((-25.895,3.27,-6.43),1.21,1.28,'02','blue',90)
    s.sign((-20.105,3.12,-6.2),1.16,.32,'↑    02','navy',-90)
    s.light('Stair',(-23,6.41,-6.87),6.12,2.43,4800,True,90,True)
    s.marker('Stair base',-23,0,-2.62)
    s.marker('Stair top',-23,H,-9.85)
    s.area("Admin_Roof")
    s.box((-22,H*2-.12,0),(32.58,.24,22.57),'plaster','concrete',d=10,occlude=True)
    for z in [-11.23,11.23]:
        s.box((-22,6.91,z),(32.6,.37,.179),'cement',d=5)
        s.box((-22,7.11,z),(32.7,.065,.316),'zinc')
    for x in [-38.19,-5.81]:
        s.box((x,6.91,0),(.194,.37,22.39),'cement',d=5)
        s.box((x,7.11,0),(.29,.065,22.49),'zinc')
    for x in [-34,-31.5,-10]:
        s.prop('AirHandler',(x,6.8,-2.5),90,1.3)
    for x in [-37.45,-27.24,-16.78,-6.58]:
        for z in [-11.36,11.36]:
            s.pipe((x,-.12,z),(x,7.06,z),.068,'zinc',14)
            for y in [.29,1.85,3.67,5.83]:
                s.pipe((x,y,z),(x,y+.081,z),.079,'steel')
    s.area('Arrival_Canopy')
    s.box((-22,3.069,12.88),(10.72,.221,3.72),'cement','concrete',d=11,occlude=True)
    s.box((-22,3.115,14.737),(10.79,.371,.117),'frame',d=8)
    for x in [-26.95,-17.05]:
        s.box((x,1.39,14.21),(.269,3.16,.263),'frame','metal',d=8)
        s.box((x,.241,14.21),(.404,.482,.41),'foundation',d=8)
    s.sign((-22,3.107,14.81),4.73,.303,'C A L D E R    /    F R E I G H T','cream',0,bare=True)
    s.sign((-19.23,1.56,11.185),1.57,.435,'01    /    ADMIN','navy')
    s.prop('WetFloorSign_01',(-24.36,0,12.32),29,1,32)
    s.box((-39.52,H-.108,0),(2.97,.216,3.03),'sill','metal',d=8)
    stair_run(s,-39.75,7.5,-1,.3,20,H,0,1.97,'sill',True)
    railing(s,(-40.9,H,-1.44),(-40.9,H,1.45),1.05,'yellow')
    railing(s,(-40.9,H,-1.44),(-38.16,H,-1.44),1.05,'yellow')
    for x in [-40.8,-38.4]:
        for z in [-1.33,1.33]:
            s.box((x,1.525,z),(.133,3.43,.133),'frame','metal')
    s.probe('Lobby',(-22,1.65,6.22),(9.93,3.24,9.4))
    s.probe('Office',(-32.23,1.53,6.19),(10.96,3.27,9.35))
    s.probe('Conference',(-22,4.91,6.19),(14,3.25,9.4))
    s.probe('Gallery',(-22,4.95,0),(32,3.4,3.45))
    s.probe('Spine',(-22,1.53,0),(32,3.4,3.45))

def bridge(s):
    s.area("Transfer_Bridge")
    s.box((-2,-.126,0),(7.75,.252,3.69),'sill','metal',d=13)
    s.box((-2,2.92,0),(7.8,.24,3.95),'cement','concrete',d=10,occlude=True)
    for z in (-1.72,1.72):
        s.box((-2,.45,z),(7.75,.9,.165),'foundation','concrete',d=12)
        s.box((-2,1.824,z),(7.76,1.95,.018),'glass','concrete',daylight_pane=True,shade=False,omit='XxYyz')
        for x in np.linspace(-5.84,1.84,7):
            s.box((x,1.837,z),(.076,1.91,.134),'steel')
        for y in [.91,2.48,2.77]:
            s.box((-2,y,z),(7.78,.067,.15),'steel')
        s.pipe((-5.84,1.035,z*.901),(1.84,1.035,z*.901),.033,'yellow')
    s.marker("Transfer",-2,0,0)
    s.sound('drip',(-4,2.1,1.89),8,-12)
