"""Clear-span sorting hall, dock openings, rack aisles and service stairs."""
from kit import X,Y,Z,V,ROT,math,np
from architecture import door, frame, railing

def shutter(s,x,z,number,open_height):
    for side in [-1,1]:
        lt=x+2.65*side
        s.box((lt,2.57,z),(0.19,5.14,.34),'frame','metal',d=6)
        s.box((lt,2.51,z+.17),(.09,5,.058),'yellow')
        s.pipe((lt,.22,z-.19),(lt,4.92,z-.19),.055,'zinc')
        s.prop('Bollard',(lt+.24*side,-.12,z+1.11),0,1.08,0,proxy=(.225,1.16,.225),surface='metal')
    s.box((x,5.04,z-.29),(5.66,.53,.54),'steel','metal',d=7)
    height=4.93-open_height
    if height>.02:
        s.box((x,open_height+height*.5,z),(5.20,height,.103),'shutter','metal',d=11)
        for y in np.arange(open_height+.07,4.92,.167):
            for dz in [-.059,.059]:s.box((x,y,z+dz),(5.2,.026,.023),'zinc')
        s.box((x,open_height+.04,z),(5.2,.08,.148),'rubber')
    for side in [-1,1]:
        s.sign((x,5.904,z+.15*side),2.75,.79,'BAY   0'+str(number),'dock',0 if side==1 else 180)
    for side in [-1,1]:
        x1=x+2.28*side
        s.box((x1,.004,9.57),(.091,.008,2.82),'yellow',shade=False)
    s.sign((x, .011,7.45),2.46,1.09,"KEEP CLEAR","floor",180,flat=True,bare=True)

def portal(s,z):
    for x in [2.46,43.54]:
        s.box((x,3.79,z),(.203,7.58,.261),'structural','metal',d=5)
        for k in [-1,1]:s.box((x+k*.122,3.79,z),(.052,7.58,.47),'steel')
        s.box((x,.142,z),(.632,.284,.737),'cement',d=6)
        s.box((x,1.06,z),(.341,1.21,.502),'yellow')
        for y in [.76,1.27]:s.box((x,y,z),(.36,.137,.516),'rubber')
    s.box((23,6.93,z),(41.4,.158,.176),'steel',d=4)
    s.box((23,8.13,z),(41.4,.226,.24),'structural',d=4)
    for i in range(24):
        a=2.46+i*41.08/24
        b=a+41.08/24
        lo,hi=(6.97,8.079) if i%2==0 else (8.079,6.97)
        s.beam((a,lo,z),(b,hi,z),.094,.109,'truss')
        if i%2==0:s.box((a,7.51,z),(.067,1.16,.085),'zinc')
    for x in [6,15,23,31,40]:
        s.box((x,7.536,z),(.155,1.116,.107),'truss')
        s.pipe((x,6.76,z),(x,6.97,z),.021,'steel',6)

def warehouse(s):
    s.area('Freight_Shell')
    for i in range(3):
        for j in range(3):
            x,z=9+i*14,-14+j*10
            s.box((x,-.13,z),(14,.26,10),'industrial_floor','concrete',d=12,omit="yxXzZ")
            s.box((x+6.989,.002,z),(.019,.004,10),'joint',shade=False,omit='XxZzy')
            s.box((x,.002,z+4.986),(14,.004,.028),'joint',shade=False,omit='XxZzy')
    def wall(x,z,w,h,axis=0,bot=0,m='industrial_wall'):
        s.box((x,bot+h*.5,z),[w,h,.237] if axis==0 else [.237,h,w],m,"concrete",d=9,occlude=w>1.59)
    for x in [2,44]:
        if x==2:
            wall(x,-10.3,17.4,5.58,1)
            wall(x,6.3,9.4,5.58,1)
            wall(x,0,3.2,2.8,1,2.78)
            frame(s,x,0,0,90,3.2,2.78,depth=.32)
            s.sign((x+.186,3.13,0),2.55,.43,'01   /   ADMIN   ‹','exit',90)
        else:
            wall(x,-10.43,17.14,5.58,1)
            wall(x,5.43,11.14,5.58,1)
            wall(x,-1,1.72,3.27,1,2.31)
            door(s,x,-1,0,90,1.72,key="East exit",leaf='steel',sign=False)
            s.sign((x-.162,2.62,-1),1.24,.307,'EXIT   ›','exit',270)
        wall(x,-4,30,.918,1,7.458,'siding')
        for zz in np.arange(-16,11,6):
            s.box((x,6.52,zz),(.027,1.88,6),'glass','concrete',daylight_pane=True,shade=False,omit="ZzYyx")
            for h in [5.61,6.52,7.44]:s.box((x,h,zz),(.212,.073,6),'frame')
            for step in range(5):s.box((x,6.52,zz-3+step*1.2),(.17,1.88,.069),'frame')
    wall(23,-19,42,8.37)
    wall(23,11,42,3.43,0,4.94,'siding')
    cursor=2
    for i,x in enumerate([9,23,37]):
        wall((cursor+x-2.7)/2,11,x-2.7-cursor,4.94)
        shutter(s,x,11,i+1,[4.11,2.98,0][i])
        cursor=x+2.7
    wall((cursor+44)/2,11,44-cursor,4.94)
    s.box((23,8.42,11.11),(42.58,.294,.303),'frame')
    s.box((23,8.42,-19.11),(42.58,.294,.303),'frame')
    for za,zb in [(-19.21,-13.73),(-11.13,-3.45),(-.73,6.89),(9.02,11.21)]:
        s.box((23,8.339,(za+zb)*.5),(42.42,.176,zb-za),'roof','metal',d=6,occlude=True)
    for za,zb in [(-13.73,-11.13),(-3.45,-.73),(6.89,9.02)]:
        s.box((23,8.35,(za+zb)*.5),(42.42,.04,zb-za),'skylight','metal',shade=False,omit="XxZzy")
        for x in np.arange(2,44.1,2.0):
            s.box((x,8.242,(za+zb)*.5),(.113,.18,zb-za),'frame')
    for x in np.arange(2.95,44,2.87):
        s.box((x,8.187,-4),(.13,.09,30.02),'truss')
    s.area('Freight_Trusses')
    for z in [-18.69,-13.58,-7.37,-1.64,4.33,10.68]:portal(s,z)
    for x in [4.83,19.45,26.55,41.17]:
        s.pipe((x,6.48,-18.87),(x,6.48,10.86),.079,'sprinkler',12)
        for z in np.arange(-18,10,3.49):
            s.pipe((x,6.48,z),(x,6.264,z),.024,'zinc',7)
            s.pipe((x,6.264,z),(x,6.243,z),.068,'sprinkler',8)
    for x in [7.8,16.65,23.,29.85,38.2]:
        for z in [-14.17,-4.58,5.81]:
            s.pipe((x,6.209,z),(x,8.15,z),.014,'rubber',6)
            s.light('High bay',(x,6.04,z),9.21,4.46,3800,True,0,x==23,'pendant')
    for x in [5.9,40.1]:
        s.pipe((x,7.495,-18.92),(x,7.495,10.87),.368,'duct',16)
        for j in range(13):
            z=-18.04+j*2.36
            s.pipe((x,7.495,z),(x,7.495,z+.063),.391,'steel',16)
    for z in [-16.23,2.86]:
        for dz in [-.34,.34]:
            s.box((23,6.03,z+dz),(41.15,.147,.051),'zinc')
        for x in np.arange(2.75,44,1.2):s.box((x,6.004,z),(.092,.031,.679),'steel')
        for i in range(3):s.pipe((2.4,6.056,z+i*.073),(43.6,6.056,z+i*.073),.035,'rubber',6)
    s.switch('High bay',(2.165,1.26,2.096),90,'High bay lights')
    s.switch('High bay',(12.31,1.26,10.825),180,'High bay lights')
    s.probe('Freight',(23,3.72,-4),(42,9,30))
    s.probe('Dock',(23,2.67,16.32),(42,6.65,10.81),False)
    s.marker('Freight west',4,0,0)
    s.marker('Freight center',23,0,0)
    s.marker('Freight east',42.21,0,-1)
    s.sound('hall',(22,4.3,-9.16),40,-14)
    s.sound('ping',(38.12,6,5),26,-15)
    s.sound('drip',(15.74,1.23,10),9,-11)
    stacks(s)
    docks(s)

def stacks(s):
    """Leave the east-west route open at z=0 and the north-south route clear at x=23."""
    for i,x in enumerate([9.0,15.14,30.86,37]):
        s.area('Storage_Row_%02d'%(i+1))
        for start,count in [(-15.57,4),(2.37,2)]:
            for k in range(count):
                z=start+k*2.56
                s.prop('Rack',(x,0,z),90,1,0,proxy=(2.55,4.91,1.23),surface='metal')
                for level in range(4):
                    for side in [-1,1]:
                        if s.rng.random()<(.21+level*.065):continue
                        pos=V((x,.133+level*1.32,z+side*.609))
                        key=s.rng.choice(['PalletA','PalletB','BinStack','Wrap','PalletA'])
                        s.prop(key,pos,90+s.rng.uniform(-2.4,2.4),.96,65)
            z=start-.98
            s.sign((x,4.45,z-.376),.91,.54,'R 0'+str(i+1),'dock',180)
            end=start+(count-1)*2.56+1.331
            s.sign((x,4.45,end),.98,.54,'R 0'+str(i+1),'dock')
            for dz in [z-.51,end+.11]:
                s.box((x,.225,dz),(1.71,.45,.12),'yellow','metal',d=5)
                for dx in [-.71,0,.71]:s.box((x+dx,.244,dz),(.14,.318,.139),'rubber')
            for side in [-1,1]:
                s.box((x+side*1.168,.006,(z+end)/2),(.072,.008,end-z+.56),'yellow',shade=False,omit='XxZzy')
    s.area('Sortation')
    for x in [20.62,25.38]:
        s.box((x,.007,-4.28),(.143,.006,28.55),'yellow',shade=False,omit='XxZzy')
        for z in [-14.5,-8.3,-2.1,4.1]:s.box((x,.011,z),(.295,.004,.297),'paintwhite',shade=False,omit='XxZzy')
    for z in [-8.56,-1.5,6.8]:
        s.sign((23,.014,z),1.63,1.864,"↑","road",180,flat=True,bare=True)
    for x in [8,18,29,38]:
        s.sign((x,4.695,-18.85),4.08,1.42,"0%d   /   INBOUND"%(1+int((x-6)/10)),'blue')
    for x,z in [(4.29,-12.5),(41.77,4.32),(19.06,-14.56),(33.11,-16.21),(5.41,6.27),(26.98,1.11)]:
        s.prop('PalletB',(x,0,z),s.rng.randrange(-13,13),1,0,proxy=(1.21,1.11,.96),surface='wood')
    for i in range(4):
        s.prop('Pallet',(5.1,.144*i,-5.51),s.rng.uniform(-6,6),1,38)
    s.collision((5.1,.29,-5.51),(1.24,.58,.94),'wood')
    s.prop('industrial_storage_cart',(12.83,0,6.95),-18,1,52,proxy=(1.52,1.32,1.01))
    s.prop('cardboard_box_01',(13.68,0,6.05),17,1,28,proxy=(.387,.345,.516))
    for x in [39.5,41.7]:
        s.prop('Bench',(x,0,-18.21),0,1,0,proxy=(2.09,.911,.78))
    s.prop('metal_toolbox',(39.8,.916,-18.11),3,1,24)
    s.prop('portable_generator',(41.86,0,-16.64),-12,1,35,proxy=(.82,.57,.52))
    s.prop('wooden_crate_01',(40.4,0,-16.11),-14,1.28,30,proxy=(1.04,.445,.5),surface="wood")
    s.prop('Barrel_02',(42.9,0,-14.6),0,1,34,proxy=(.46,.87,.46))
    s.light('Bench',(41.11,2.32,-18.24),3.421,2.73,3200,True,90,True)
    s.switch('Bench',(38.11,1.18,-18.83),0,'Workbench')
    s.switch('meter',(41.2,1.17,-18.81),0,'Service tag','inspect','COLD STORE  /  04    •    Supply isolated for inspection.')
    for z in [-10,5]:
        s.sign((43.849,2.312,z),2.27,.53,"FREIGHT   /   02","navy",270)
        s.prop('korean_fire_extinguisher_01',(43.57,0,z),-90,1,24)
    for x in [7,19,32]:
        s.prop('AirHandler',(x,.0,-17.63),0,1.26,56,proxy=(2.42,1.851,1.36),surface='metal')
    s.prop('FireHose',(2.27,1.17,-2.59),90,1,24)

def docks(s):
    s.area('Loading_Apron')
    s.box((23,5.223,13.024),(41.98,.154,4.243),'sill','metal',d=8,occlude=True)
    for x in [2.52,15.94,30.04,43.49]:
        s.box((x,2.54,14.93),(.161,5.337,.162),'structural','metal',d=5)
        s.beam((x,3.46,14.93),(x,5.18,12.37),.121,.156,'frame')
        s.box((x,.503,14.93),(.213,1.194,.214),'yellow')
        s.pipe((x-.189,.21,14.928),(x-.189,5.31,14.928),.069,'zinc')
        s.pool(x-.24,15.62,1.29,.59)
    s.box((23,5.223,15.131),(42.011,.341,.142),'frame')
    s.box((38.39,.431,13.08),(9.25,1.088,4.17),'cement','concrete',d=9)
    railing(s,(42.93,.992,11.1),(42.93,.992,15.06),1.0,'yellow')
    for x in [34.41,36.02,37.61,39.21,40.81,42.36]:
        s.box((x,.448,15.209),(.32,.873,.19),'rubber','concrete')
    stair_x=32.72
    from architecture import stair_run
    stair_run(s,stair_x,15.34,-1,.28,6,1.095,-.12,1.63,'sill')
    s.box((stair_x,.427,12.35),(1.67,1.096,2.62),'cement','concrete',d=9)
    s.box((33.69,.427,12.35),(.338,1.096,2.62),'cement','concrete',d=9)
    for x in [9,23]:
        s.box((x,-.067,12.02),(5.77,.127,2.091),'sill','metal',d=10)
        s.pool(x+1.57,16.2,1.97,1.03)
        s.marker('Bay %d'%x,x,-.12,17.11)
        for side in [-1,1]:
            s.box((x+side*2.52,-.115,21.483),(.144,.005,15.8),'yellow',shade=False,omit="XxZzy")
        s.sign((x,-.108,19.63),3.61,1.71,'0'+str(1 if x==9 else 2),'road',0,flat=True,bare=True)
    s.prop('industrial_storage_cart',(28.64,-.12,13.02),-9,1,48,proxy=(1.53,1.34,1.03))
    s.prop('PalletA',(39.82,.975,13.728),-7,1,55,proxy=(1.2,.97,.96))
    s.sound('drip',(30.01,.86,15.189),9,-10)
