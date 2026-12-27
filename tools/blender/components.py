import library
from library import *

def components():
    old=set(bpy.data.objects)
    for kind,panel in [('Glazed','frame'),('Timber','walnut'),('Steel','blue')]:
        start('Door'+kind,.005)
        opening=.211 if kind=='Glazed' else .642
        for x in [-.451,.451]:
            box((x,1.101,0),(.098,2.202,.056),panel)
        box((0,opening*.5,0),(.811,opening,.056),panel)
        box((0,2.067,0),(.81,.27,.056),panel)
        if kind=='Glazed':
            box((0,1.075,0),(.808,1.74,.012),'glass')
            box((0,.955,0),(.805,.17,.061),'frame')
        elif kind=='Steel':
            box((0,1.289,0),(.81,1.301,.056),panel)
            for z in [-.03,.03]:
                for i in range(8):
                    box((0,.27+.034*i,z),(.574,.017,.023),'steel',(16,0,0))
        else:
            box((-.165,1.289,0),(.48,1.296,.056),'laminate')
            box((.242,1.292,0),(.334,1.299,.018),'glass')
            for z in [-.025,.025]:
                box((.246,1.27,z),(.335,.051,.038),'trim')
        for side in [-1,1]:
            box((0,.079,side*.031),(.966,.129,.011),'zinc')
            box((.372,.999,side*.034),(.067,.213,.022),'steel')
            rod((.372,1.016,side*.044),(.372,1.016,side*.092),.018,'chrome')
            rod((.381,1.016,side*.091),(.233,1.016,side*.091),.017,'chrome')
            rod((.372,.937,side*.042),(.372,.937,side*.048),.012,'joint')
            for y in [.273,1.143,1.981]:
                rod((-.492,y,side*.036),(-.492,y+.099,side*.036),.013,'steel')
        finish()
    start('StripLight',.004)
    box((0,.06,0),(1.286,.092,.317),'blinds')
    box((0,.036,0),(1.214,.029,.281),'trim')
    for k in [-1,1]:
        box((0,.027,k*.157),(1.242,.078,.022),'zinc')
        box((k*.611,.027,0),(.028,.078,.296),'white')
    for k in range(10):
        box((-.554+k*.123,.0,0),(.009,.021,.291),'zinc')
    finish()
    start('Pendant',.004)
    rod((0,.04,0),(0,.313,0),.403,'structural',24,.126)
    rod((0,.308,0),(0,.492,0),.119,'steel',20)
    torus((0,.035,0),.392,.019,'steel',1,24,6)
    finish()
    start('Switch',.005,2)
    box((0,0,0),(.106,.157,.038),'ceramic')
    box((0,0,.022),(.058,.083,.011),'frame')
    box((0,.004,.027),(.036,.055,.028),'blinds',(-13,0,0))
    for k in [-1,1]:rod((0,.062*k,.019),(0,.062*k,.021),.005,'steel')
    finish()
    start('Breaker',.01)
    box((0,0,0),(.511,.614,.274),'cabinet')
    box((0,0,.142),(.463,.558,.034),'zinc')
    box((0,0,.157),(.24,.298,.077),'rubber')
    rod((0,0,.179),(0,0,.237),.104,'yellow',14)
    box((0,0,.257),(.056,.219,.067),'red',(0,0,41))
    finish()
    save('architecture',[o for o in bpy.data.objects if o not in old])

def vegetation():
    old=set(bpy.data.objects)
    start('GrassTuft',0)
    for i in range(23):
        angle=rng.random()*math.tau
        a,b=rng.uniform(.032,.162),rng.uniform(.008,.019)
        d=V((cos(angle),0,sin(angle)))
        u=V((-sin(angle),0,cos(angle)))*b
        p=V((rng.uniform(-.183,.183),-.008,rng.uniform(-.171,.171)))
        h=rng.uniform(.109,.392)
        k=p+V((0,h*.653,0))+d*a*.25
        top=p+d*a+V((0,h,0))
        points=[library.mesh.verts.new(vec(t)) for t in [p-u,p+u,k+u*.597,k-u*.597,top]]
        m='olive' if i%3 else 'straw'
        assign([library.mesh.faces.new(points[:4]),library.mesh.faces.new([points[3],points[2],points[4]])],m)
    finish()
    for kind in range(2):
        start('Alder'+str(kind),0)
        height=8.689 if not kind else 11.952
        rod((0,0,0),(.38,height*.881,-.28),.261,'bark',8,.061)
        for i in range(17):
            a=i*2.399+.376
            d=V((cos(a),.0,sin(a)))
            l=rng.uniform(1.631,3.421)*(1-i*.031)
            p=V((.16,height*(.23+i*.032),-.12))
            q=p+l*d+V((0,2.911,0))
            rod(p,q,.091,'bark',5,.019)
            for j in range(6):
                center=q+V((rng.uniform(-1.26,1.26),rng.uniform(-.773,1.273),rng.uniform(-1.28,1.28)))
                angle=a+j*2.73
                direction=V((sin(angle),rng.uniform(-.44,.42),cos(angle)))
                up=V((-cos(angle)*rng.uniform(-.73,.67),rng.uniform(.78,1.51),sin(angle)*rng.uniform(-.81,.82)))
                leaf(center,direction*rng.uniform(1.879,2.296),up*1.603,'canopy')
        finish()
    save('vegetation',[o for o in bpy.data.objects if o not in old])
