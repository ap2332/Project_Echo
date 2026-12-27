from library import *

def pallet():
    for k in [-1,0,1]:
        box((.517*k,.021,0),(.128,.042,.912),'wood')
        for i in [-1,0,1]:
            box((.517*k,.071,.389*i),(.122,.067,.118),'agedwood')
    for i in range(7):
        z=-.407+.1358*i
        box((.007*sin(i*3.7),.122,z),(1.19+.012*sin(i),.039,.109),'agedwood' if i in [1,5] else 'wood')
        for x in (-.517,.517):
            rod((x,.14,z),(x,.143,z),.006,'iron',6)

def industrial():
    old=set(bpy.data.objects)
    start('Bollard',.005)
    rod((0,0,0),(0,.089,0),.141,'steel',12)
    rod((0,.089,0),(0,1.056,0),.093,'yellow',14)
    ball((0,1.05,0),(.181,.074,.181),'yellow')
    for h in [.513,.833]:rod((0,h,0),(0,h+.117,0),.094,'rubber',14)
    for x in [-.078,.078]:
        for z in [-.078,.078]:rod((x,.088,z),(x,.096,z),.014,'zinc',6)
    finish()
    start('Stop',.023)
    box((0,.067,0),(1.541,.134,.205),'cement')
    for i in [-1,1]:
        box((.475*i,.066,.103),(.241,.061,.008),'yellow')
        rod((.535*i,.12,0),(.535*i,.145,0),.016,'steel')
    finish()
    start('Drain',.002,1)
    box((0,.003,0),(.928,.006,.316),'joint')
    for x in [-.446,.0,.446]:box((x,.01,0),(.023,.015,.317),'iron')
    for z in [-.146,.146]:box((0,.01,z),(.933,.015,.028),'iron')
    for j in range(28):box((-.418+.031*j,.009,0),(.011,.012,.286),'iron')
    finish()
    start('LightMast',.006)
    box((0,.179,0),(.371,.36,.37),'foundation')
    rod((0,.364,0),(0,7.15,0),.123,'zinc',12,.069)
    rod((0,6.987,0),(0,7.412,1.213),.061,'zinc')
    box((0,7.399,1.362),(.48,.183,.819),'frame')
    box((0,7.307,1.37),(.411,.04,.732),'blinds')
    for h in [1.,1.089,1.43]:rod((0,h,0),(0,h+.044,0),.123,'yellow')
    finish()
    start('Rack',.0035,1)
    for x in [-1.226,1.226]:
        for z in [-.565,.565]:
            box((x,2.441,z),(.084,4.882,.094),'blue')
            box((x,.239,z),(.113,.475,.107),'yellow')
        for i in range(5):
            box((x,.515+i*.91,0),(.043,.047,1.407),'zinc',((39 if i%2 else -39),0,0))
    for i in range(4):
        y=.072+i*1.32
        for z in [-.555,.555]:
            box((0,y,z),(2.45,.121,.076),'rack')
            box((0,y,z+(.042 if z>0 else -.042)),(.33,.071,.01),'paper')
        box((0,y+.043,0),(2.37,.036,1.06),'steel')
    finish()
    for name in ['Pallet','PalletA','PalletB','BinStack','Wrap']:
        start(name,.005,2)
        pallet()
        if name in ['PalletA','PalletB']:
            for layer in range(2 if name=='PalletA' else 3):
                for i in range(2):
                    for j in range(2):
                        x,z=(i-.5)*.562,(j-.5)*.424
                        h=.438 if name=='PalletA' else .268
                        y=.141+(layer+.5)*h
                        x+=.004*sin(layer*9+i*3+j)
                        z+=.004*cos(layer*3+i*7+j)
                        box((x,y,z),(.551,h-.007,.412),'cardboard' if (i+j+layer)%3 else 'carton')
                        box((x,y+h*.5,z),(.051,.005,.409),'tape')
                        side=j*2-1
                        box((x+.114,y+.024,z+side*.207),(.152,.107,.006),'paper')
                        # Fold the sealing tape over the edge. Vary the shipping label.
                        box((x,y+h*.5-.037,z+side*.208),(.051,.076,.003),'tape')
                        for k in range(7):
                            box((x+.064+k*.013,y+.036,z+side*.211),(.004+.004*((i+j+layer+k)%2),.042,.001),'print')
                        box((x+.11,y-.001,z+side*.211),(.107,.008,.001),'print')
                        if (i+j+layer)%3:
                            box((x-.151,y+.019,z+side*.207),(.071,.036,.006),'red' if layer==0 else 'print')
        if name=='BinStack':
            for i in [-.266,.266]:
                for k in range(3):
                    y=.283+.295*k
                    box((i,y,0),(.516,.275,.713),'binblue')
                    box((i,y+.13,0),(.534,.041,.731),'frame')
                    for j in [-1,1]:
                        box((i,y+.039,j*.362),(.152,.034,.014),'joint')
        if name=='Wrap':
            box((0,.611,0),(1.095,.921,.816),'shrink')
            for y in [.23,.49,.74,.942]:
                box((0,y,0),(1.101,.019,.821),'blinds')
            for x in [-.29,.29]:
                box((x,.612,0),(.031,.938,.827),'trim')
        finish()
    for name,base in [('Boxcar_Red','oxide'),('Boxcar_Blue','cargo')]:
        start(name,.012,1)
        box((0,1.294,0),(5.963,2.542,2.286),base)
        for k in [-1,1]:
            z=1.154*k
            for y in [.053,2.529]:box((0,y,z),(6.044,.122,.111),'structural')
            for x in [-2.95,2.95]:
                box((x,1.29,z),(.118,2.589,.116),'structural')
            for j in range(29):
                box((-2.772+.197*j,1.293,z),(.104,2.381,.087),base)
            for x in [-.554,.554]:
                box((2.989*k,1.309,x),(.034,2.367,1.08),base)
                for off in [-.298,.298]:
                    rod((3.026*k,.185,x+off),(3.026*k,2.406,x+off),.029,'zinc',8)
                    box((3.04*k,1.019,x+off),(.074,.071,.245),'steel')
        box((1.863,1.71,1.219),(.809,.343,.012),'paper')
        finish()
    start('AirHandler',.009,1)
    box((0,.759,0),(1.923,1.327,1.07),'cabinet')
    for k in [-1,1]:
        box((k*.784,.077,0),(.133,.145,1.033),'steel')
        box((k*.493,1.42,0),(.882,.033,.944),'frame')
        rod((k*.493,1.437,0),(k*.493,1.459,0),.371,'joint',24)
        for j in range(3):
            torus((k*.493,1.463,0),.14+j*.108,.011,'steel',1,20,4)
        box((k*.466,.734,.549),(.865,1.123,.067),'frame')
        for i in range(19):box((k*.466,.228+.056*i,.591),(.832,.031,.055),'zinc',(20,0,0))
    box((0,1.306,.588),(.31,.116,.015),'yellow')
    finish()
    start('Bench',.005)
    box((0,.88,0),(2.095,.071,.788),'agedwood')
    for x in [-.961,.961]:
        for z in [-.332,.332]: box((x,.419,z),(.082,.838,.082),'blue')
    box((-.431,.498,0),(.95,.681,.621),'oxide')
    for i in range(4):
        box((-.434,.223+i*.164,.327),(.922,.15,.05),'red')
        box((-.434,.254+i*.164,.372),(.759,.037,.056),'zinc')
    box((0,1.407,-.352),(2.061,.914,.055),'steel')
    # Peg strip, empty hooks, drawer pulls and a shelf of loose sockets.
    for y in [1.025,1.724,1.841]:
        box((0,y,-.315),(2.03,.023,.025),'oxide')
    for i in range(4):
        box((-.79,.208+i*.164,.356),(.145,.042,.009),'steel')
        box((-.79,.208+i*.164,.362),(.123,.028,.006),'agedwood')
    box((.625,1.165,-.233),(.691,.027,.184),'blue')
    for i in range(6):
        x=.37+i*.088
        if i!=3:
            rod((x,1.178,-.222),(x,1.215+.013*i,-.222),.024+.002*i,'chrome',12)
    for i in range(10):
        x=-.858+i*.192
        rod((x,1.726,-.331),(x,1.726,-.267),.009,'oxide',8)
        if i in (2,7,9): continue
        l=.161+.064*((i+1)%4)
        rod((x,1.726,-.29),(x,1.726-l,-.29),.014,'chrome',8)
        torus((x,1.726,-.29),.029,.009,'chrome',2,12,4)
        rod((x,1.726-l,-.29),(x,1.632-l,-.29),.021,'yellow' if i%2 else 'red',8)
    finish()
    start('FireHose',.012)
    box((0,.35,0),(.72,.719,.231),'red')
    box((0,.35,.122),(.604,.605,.014),'oxide')
    for i in range(5):
        torus((0,.361,.155),.112+i*.034,.016,'red',2,24,6)
    rod((0,.357,.155),(0,.357,.204),.065,'chrome')
    finish()
    save('industrial',[o for o in bpy.data.objects if o not in old])
