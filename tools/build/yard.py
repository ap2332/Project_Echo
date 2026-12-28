"""Exterior circulation, weather-driven material masks and boundary dressing."""
from kit import X,Y,Z,V,math,np,ROT,basis
from architecture import facade,railing

def slope(s,x,z,width,depth,low,high,mat='walk',axis=0):
    length=math.hypot(depth,high-low)
    R=basis(rx=math.degrees(math.atan2(high-low,depth)),ry=axis)
    p=V([x,(low+high)/2,z])-R@Y*.089
    s.box(p,(width,.178,length),mat,'metal' if mat=='sill' else 'concrete',r=R,d=8,omit='y')

def pavement(s):
    # The campus center is a level apron. The edge tracks fall toward the open rills.
    for i in range(6):
        for j in range(5):
            s.area('Asphalt_%d_%d'%(i,j))
            x,z=-50+i*20,-40+j*20
            material='asphalt'
            if i in [0,5] and j in [0,4]:material='soil'
            s.quad([x,-.12,z],20*X,20*Z,material,True,d=6)
            s.collision((x,-.22,z),(20,.20,20),'soil' if material=='soil' else 'asphalt')
    s.area('Pavements')
    # Drivable loading lips, hand truck ramp and the emergency egress.
    for x in [9,23]:
        slope(s,x,13.815,5.78,1.5,-.118,-.002,'sill')
    for x,z in [(-22,13.38),(-22,-12.36)]:
        w=34.63
        depth=4.53 if z>0 else 2.35
        s.box((x,-.093,z),(w,.186,depth),'walk','concrete',d=11,omit="y")
        for at in np.arange(x-w*.5+.96,x+w*.5,.956):
            s.box((at,.001,z),(.009,.003,depth),'joint',omit="XxZzy",shade=False)
    s.box((-39.65,-.091,0),(3.36,.182,22.7),'walk','concrete',d=9,omit='y')
    s.box((-4.82,-.091,6.55),(2.209,.182,9.16),'walk','concrete',d=8,omit='y')
    s.box((-4.82,-.091,-6.55),(2.209,.182,9.16),'walk','concrete',d=8,omit='y')
    slope(s,-22,16.409,6.48,1.54,-.12,.0)
    slope(s,-40.35,12.075,1.89,1.47,-.12,0)
    slope(s,-42.05,-.01,2.58,1.49,-.12,0,'walk',-90)
    slope(s,44.705,-1,2.44,1.415,-.12,.0,'walk',90)
    for x in np.arange(-38.77,-4.97,1.012):
        if abs(x+22)<3.6:continue
        s.box((x,-.041,15.738),(.998,.179,.169),'curb','concrete',d=7)
    for z in [-13.76,15.93,30.12]:
        for x in [-36,-28,-13,-7]:
            s.prop('Drain',(x,-.119,z),0,1,38)
            s.pool(x,z+.75,1.87,.89)
    s.pool(-25.18,14.63,1.56,.37)
    s.pool(-20.51,12.19,1.23,.32)
    s.pool(-20.15,18.5,2.493,1.39)
    s.pool(-17.56,20.76,3.39,1.33)
    s.pool(-23.81,22.31,1.693,.96)
    for _ in range(38):
        x,z=s.rng.uniform(-44,48),s.rng.uniform(18,40)
        s.pool(x,z,s.rng.uniform(1.25,4.21),s.rng.uniform(.48,1.71))
    for x in [-48.37,47.62]:
        s.box((x,-.117,1),(.326,.004,76),'joint',shade=False,omit="XxZzy")
        for i in range(38):
            s.prop('Drain',(x,-.116,-36.01+i*2),90,[2.14,1,1],28)
            if i%4==0:s.pool(x+.2,-36+i*2,1.27,3.08)
    s.area("Parking")
    for z in [21.69,32.63]:
        for l,count in [(-39.57,5),(-15.98,5)]:
            for i in range(count+1):
                x=l+2.659*i
                s.box((x,-.116,z),(.092,.005,5.23),'paintwhite',shade=False,omit="XxZzy")
                if i==count:continue
                s.box((x+1.329,-.116,z-2.579),(2.656,.005,.094),'paintwhite',shade=False,omit="XxZzy")
                if s.rng.random()<.87:
                    s.prop('Stop',(x+1.32,-.12,z-1.92),s.rng.uniform(-1.6,1.6),1,51,proxy=(1.53,.101,.2))
    for k in range(7):
        s.box((-22,-.115,26.22+k*.62),(4.04,.006,.33),'paintwhite',shade=False,omit='XxZzy')
    for z in [19.92,34.5,40.54]:s.sign((-22,-.105,z),1.82,2.43,'↑','road',0,flat=True,bare=True)
    s.sign((-22,-.100,37.75),5.657,1.457,'S T O P','road',180,flat=True,bare=True)
    for x in [-25.21,-18.79]:
        s.box((x,-.116,29.14),(.092,.006,25.04),'yellow',shade=False,omit='XxZzy')
    for x in [-29.821,-26.16,-17.67,-14.29,-7.35]:
        s.prop('Bollard',(x,.01,15.24),0,1,57,proxy=(.21,1.062,.21),surface='metal')
    for x,z in [(-40.95,16),(-1.2,16.08),(-38.7,37.68),(-4.19,37.95),(20,33.29),(48,18.46),(49,-18),(-46,-14),(-5,-32)]:
        s.prop('LightMast',(x,-.12,z),90 if x<-22 else -90,1,0,proxy=(.36,6,.36),surface='metal')
        s.prop('utility_box_01',(x+.827,-.12,z+.19),-15,1,41,proxy=(.52,1.12,.432),surface='metal')
    for x,z in [(-13.87,18.04),(-34.93,18.06)]:
        railing(s,(x-3.32,-.115,z),(x+3.32,-.115,z),.79,'zinc')
    for x in [-26.67,-17.35]:
        s.prop('Bollard',(x,-.12,28.2),0,1.1,65,proxy=(.23,1.17,.23),surface='metal')
    s.marker('Parking',-22,-.12,23.61)
    s.marker('Entrance',-22,-.12,47)
    s.sound('drip',(-26.51,.18,15.71),9,-13)
    s.sound('drain',(-13,-.05,30.15),8,-14)

def gate(s):
    s.area("Guard_Station")
    x,z=-13.73,42.44
    s.box((x,-.11,z),(5.43,.22,4.69),'walk','concrete',d=10)
    for k,angle in [(-1,180),(1,0)]:facade(s,x-2.51,x+2.51,z+k*2.15,0,angle,[(x,3.64,'window')])
    facade(s,z-2.15,z+2.15,x-2.51,0,270,[(z-1.1,1.29,'exit'),(z+.81,1.69,'window')])
    facade(s,z-2.15,z+2.15,x+2.51,0,90,[(z,2.79,'window')])
    s.box((x,3.252,z),(5.972,.21,5.381),'frame','metal',d=7)
    s.box((x,3.396,z),(5.89,.094,5.27),'zinc','metal',d=6)
    s.sign((x,2.912,z+2.31),3.68,.372,'SECURITY    /    03','navy')
    s.light('Security',(x,2.94,z),3.83,2.000,3540,False,90,True)
    s.switch('Security',(-16.39,1.25,42.19),-90,'Gatehouse lights')
    s.prop('Desk',(x,.005,z+.985),0,1,45,proxy=(1.67,.751,.784))
    s.prop('Chair',(x,0,z+.07),-31,1,29,proxy=(.51,.91,.54))
    s.prop('Terminal',(x,.773,z+1.09),180,1,26)
    s.marker("Gatehouse",x-.86,0,z-1.1)
    slope(s,-17.02,z-1.1,1.638,1.16,-.12,.0,'walk',-90)
    for side in [-1,1]:
        post=-22+side*4.48
        s.box((post,1.61,45.74),(.488,3.46,.488),'foundation','concrete',d=9)
        s.box((post,3.382,45.74),(.58,.109,.58),'zinc')
        s.prop('Bollard',(post-side*.576,-.12,46.47),0,1.28,0,proxy=(.239,1.35,.239))
        for j in range(23):
            s.box((post+side*(.33+j*.178),1.187,45.65),(.045,2.436,.041),'steel')
        for h in [.17,1.05,2.28]:
            s.box((post+side*2.29,h,45.65),(4.34,.091,.064),'frame','metal')
    s.sign((-29.18,1.71,45.85),3.73,.871,'CALDER    /    03','dock')
    s.sign((-22,-.105,43.65),5.37,.89,'ENTRY','road',0,flat=True,bare=True)
    s.box((-17.97,.548,42.94),(.34,1.34,.397),'yellow','metal')
    arm_center=V([-18.006,1.037,42.944])
    for i in range(11):
        s.box(arm_center+V((-.14,.372,0))*(i+.5),(.13,.41,.11),'paintwhite' if i%2==0 else 'red',r=basis(rz=20.6))
    s.sound('hum',(-13.22,2.08,42.01),6,-16)

def utilities(s):
    s.area("Service_Yard")
    for i,(x,z,ang) in enumerate([(-33,-28,0),(-26.24,-28,0),(33,37,-3),(38.9,36.72,4),(49,-5,90),(45,-30,90),(-50.9,8.96,90),(-50.94,12.21,90)]):
        s.prop("Boxcar_Red" if i%3 else 'Boxcar_Blue',(x,-.12,z),ang,1,0,proxy=(6.02,2.59,2.41),surface='metal')
        if i in (0,4,6):
            s.prop("Boxcar_Blue",(x,2.47,z),ang,1,0,proxy=(6.02,2.59,2.41),surface='metal')
        for k in range(s.rng.randint(1,3)):
            s.prop('Pallet',(x,.144*k-.12,z+3.65),s.rng.uniform(-10,10),1,37)
        s.collision((x,-.12+.072*(k+1),z+3.65),(1.19,.144*(k+1),.93),'wood')
    for i in range(5):
        x=4.46+3.84*i
        s.box((x,.061,-26.81),(3.15,.358,3.184),'cement','concrete',d=7)
        s.prop('AirHandler',(x,.242,-26.81),180,1.5,0,proxy=(2.88,2.211,1.615),surface='metal')
        for j in [-.46,.46]:
            s.pipe((x+j,1.604,-26.1),(x+j,1.604,-24.17),.171,'duct',14)
            s.pipe((x+j,1.604,-24.23),(x+j,3.86,-24.23),.176,'duct',14)
            s.pipe((x+j,3.85,-24.23),(x+j,3.85,-19.09),.174,'duct',14)
            s.collision((x+j,.851,-25.22),(.38,1.92,2),'metal')
        s.sound('hum',(x,1.26,-27),8,-16)
    for x in [-2.74,-1.14,.45]:
        s.prop('utility_box_01',(x,-.12,-26.76),-90,1.2,43,proxy=(.61,1.32,.5))
    for x in [-34.18,-20.92,23.81,45.61]:
        s.prop('PalletA',(x,-.12,-22.13),6,1,50,proxy=(1.21,.966,.93),surface='wood')
    s.marker('Equipment',-2.2,-.12,-22.7)
    s.sound('ping',(-34,3,-27),25,-17)

def south_grove(x, z):
    # Young regrowth below a gap between two mature stands.
    if 4 < x < 10:
        return (x - 1.25, .51 if z > 60 else .38)
    if 10 <= x < 14:
        return (x + 1.7, 1.19)
    if 14 <= x < 17:
        return (x + 2.45, .66)
    if 19 < x < 22:
        return (x - 1.4, 1.28) if z > 64 else (x + .85, .64)
    if 26 < x < 29:
        return (x + 1.1, .77)
    return (x, 1.0)


def perimeter(s):
    for name,out,length,center in [('East',90,100,[60,0,0]),('South',0,120,[0,0,50]),('West',-90,100,[-60,0,0]),('North',180,120,[0,0,-50])]:
        s.area("Fence_"+name)
        rot=ROT(out)
        u=rot@X
        n=rot@Z
        center=V(center)
        for i in range(int(length/4)):
            pos=center+u*(i*4-length/2+2)
            s.box(pos+Y*1.045,(4.0,2.93,.25),'fence','concrete',r=rot,d=5,occlude=True)
            s.box(pos+u*1.958+Y*1.128,(.29,3.126,.41),'foundation','concrete',r=rot,d=5)
            s.box(pos+Y*2.55,(4.01,.102,.31),'cement',r=rot)
            if i%4==0:
                s.box(pos+Y*2.93,(.042,1.06,.044),'steel',r=rot)
            if i%3!=2:
                p=pos-n*s.rng.uniform(.91,1.93)
                s.prop('shrub_02',(p[0],-.17,p[2]),s.rng.randrange(360),s.rng.uniform(.68,1.45),57,variant=i%4)
            for k in range(s.rng.randint(0,3)):
                p=pos+n*s.rng.uniform(3.5,17.5)+u*s.rng.uniform(-3,3)
                size=s.rng.uniform(.65,1.34)
                if name == 'South':
                    p[0], growth = south_grove(p[0], p[2])
                    size *= growth
                s.prop('Alder'+str(k%2),(p[0],-.41,p[2]),s.rng.randrange(359),size)
            if i%5==0:
                p=pos+n*s.rng.uniform(24,43)
                h=s.rng.uniform(6.22,16.5)
                s.box(p+Y*h*.46,(18,h,15),'far',r=rot,shade=False)
                s.box(p+Y*h*.96,(18.14,.42,15.31),'frame',r=rot,shade=False)
                if i%10==0:
                    s.pipe(p,p+Y*(h+9),.71,'rust',12)
                    s.pipe(p+Y*(h+8),p+Y*(h+9),.74,'white',12)
        for h in [2.72,2.96,3.19]:
            s.pipe(center-u*length/2+Y*h,center+u*length/2+Y*h,.009,'rubber',5,False,False)
    s.area('Verge')
    for x,z in [(-46,31),(-48,-23),(26,44),(53,-1.41),(-34,-36)]:
        s.box((x,-.067,z),(4.54,.159,8.86),'grass','soil',d=5,omit='y')
        for k in [-1,1]:
            s.box((x+k*2.28,-.025,z),(.127,.214,8.92),'curb','concrete')
            s.box((x,-.025,z+k*4.45),(4.54,.214,.12),'curb','concrete')
        for k in range(4):
            s.prop('shrub_02',(x+s.rng.uniform(-1.2,1.2),0,z+s.rng.uniform(-3.3,3.3)),s.rng.randrange(359),s.rng.uniform(.685,1.12),52,variant=k)
        s.prop('Alder0',(x,-.01,z),s.rng.randrange(359),.71,0,proxy=(.41,3.51,.41),surface='wood')
    for _ in range(486):
        pick=s.rng.choice([[-22,15.942,17,.12],[-25,-13.794,16,.25],[23,-19.4,21,.24],[44.51,-7.41,.39,7],[-40.58,36.9,.3,5],[-49.72,0,.86,47],[52,1,1.33,46],[7,-42,40,2],[-1,22,1,9],[-34.11,18.21,3,.27],[0,48,53,1.4]])
        x,z=pick[0]+s.rng.uniform(-pick[2],pick[2]),pick[1]+s.rng.uniform(-pick[3],pick[3])
        if abs(x+22)<3:continue
        yaw=s.rng.randrange(360)
        size=s.rng.uniform(.43,1.52)
        s.prop('GrassTuft',(x,-.121,z),yaw,size,39)
        if s.rng.random()<.21:s.prop('weed_plant_02',(x,-.12,z),yaw,size*1.93,23,variant=s.rng.randrange(4))
    # Distant poles and sagging power lines against the sky.
    for i in range(7):
        x=-59.24+i*19.217
        s.pipe((x,-.5,-52),(x,11,-52),.139,'agedwood')
        s.box((x,10.186,-52),(.135,.221,3.45),'steel')
        for j in [-1.376,0,1.376]:
            s.pipe((x,10.2,-52+j),(x,10.51,-52+j),.098,'white')
            if i:s.cable((x-19.217,10.5,-52+j),(x,10.5,-52+j),1.024,.021)
def yard(s):
    pavement(s)
    gate(s)
    utilities(s)
    perimeter(s)
