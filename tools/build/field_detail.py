"""Scatter at work stations, keeping the marked pedestrian lanes clear."""
import random
from kit import X,Y,Z,V,ROT
from architecture import H

def dress(s,seed):
    rng=random.Random(seed+120)
    s.area('Returns')
    # Partly dismantled freight at the edge of the centre aisle.
    for x,z,angle in [(18.68,-4.8,24),(27.42,-6.6,-17),(17.47,3.87,8),(28.56,5.92,23)]:
        p=V((x,0,z))
        a=ROT(angle)
        s.prop('Pallet',p,angle,1,48,proxy=(1.2,.144,.91),surface='wood')
        for i in range(rng.randint(1,3)):
            s.prop('cardboard_box_01',p+Y*.144+a@(X*(i-1)*.394),angle+rng.uniform(-5,5),.88,34,proxy=(.335,.303,.446))
        # Rear slats, diagonal brace and bent nails of a broken shipping crate.
        for i in range(6):
            h=rng.uniform(.44,.79)
            c=p+a@(X*(i-2.5)*.168-Z*.414)+Y*(.144+h*.5)
            s.box(c,(.162,h,.023),'agedwood',r=a)
            s.pipe(c+a@Z*.011+Y*.115,c+a@Z*.016+Y*.115,.007,'iron',6)
        s.beam(p+a@V((-.49,.22,-.394)),p+a@V((.49,.55,-.394)),.032,.082,'wood')
        for i in range(32):
            q=p+a@V((rng.uniform(-1.03,1.03),0,rng.uniform(.59,1.69)))
            thick=rng.uniform(.002,.009)
            s.box(q+Y*(.001+thick/2),(rng.uniform(.021,.25),thick,rng.uniform(.012,.079)),
                  rng.choice(['wood','agedwood','cardboard','paper','rubber']),r=ROT(rng.randrange(180)),shade=False)
    for x,z in [(18,-9.7),(28,2.9),(34,-12)]:
        for i in range(3):
            s.prop('Pallet',(x,i*.144,z),rng.randrange(-8,8),1,44)
        s.collision((x,.216,z),(1.2,.432,.94),'wood')
        s.prop('wooden_crate_01',(x,.432,z),-12,1,38,proxy=(.81,.35,.4),surface='wood')
    s.area('Service_Runs')
    for floor in [0,H]:
        for side in [-1,1]:
            for k in range(20):
                x=-37.06+k*1.56
                s.box((x,floor+2.946,side*1.5),(.041,.082,.079),'steel')
                s.pipe((x,floor+2.984,side*1.5),(x,floor+3.09,side*1.5),.008,'zinc',6)
            for k in range(3):
                s.pipe((-37.72,floor+3.037,side*(1.18+k*.065)),(-6.21,floor+3.037,side*(1.18+k*.065)),.019,'conduit',7)
        for x in range(-37,-6,2):
            s.box((x,floor+3.147,0),(.019,.024,2.86),'conduit')
    s.area('South_Approach')
    for x,z in [(-33.4,16.53),(-15.2,16.57),(-8.8,16.37)]:
        s.prop('Alder1',(x,-.128,z),rng.randrange(360),rng.uniform(.66,.95),0,proxy=(.29,3,.29),surface='wood')
        for i in range(10):
            s.prop('GrassTuft',(x+rng.uniform(-.48,.48),-.121,z+rng.uniform(-.42,.42)),rng.randrange(360),rng.uniform(.64,1.6),30)
        for i in range(85):
            s.box((x+rng.gauss(0,1.35),-.116+rng.random()*.003,z+rng.random()*3),
                  (rng.uniform(.042,.112),.003,rng.uniform(.022,.055)),rng.choice(['straw','olive','bark']),r=ROT(rng.randrange(180)),shade=False)
    # Two packing bays. Open counter faces the central aisle.
    s.area('Repack')
    for x,z,side in [(18.75,-10.95,1),(27.3,-11.52,-1)]:
        def panel(px,pz,yaw,w,h,base=0):
            m=ROT(yaw)
            c=V((px,base+h*.5,pz))
            s.box(c,(w,h,.034),'ply','wood',r=m,d=10)
            for i in (-1,1):
                s.box(c+m@V(((w/2-.028)*i,0,.047)),(.055,h,.064),'wood',r=m)
                s.box(c+m@V((0,(h/2-.03)*i,.05)),(w-.11,.055,.064),'wood',r=m)
                for dy in [-.36,0,.36]:
                    a=c+m@V(((w/2-.028)*i,h*dy,.079))
                    s.pipe(a,a+m@Z*.004,.005,'steel',6)
        for i in range(3):
            panel(x+1.2*(i-1),z,0,1.196,2.61)
        for i in range(2):
            panel(x-side*1.78,z+.62+1.2*i,side*90,1.195,2.61)
        panel(x-side*1.18,z+2.43,0,1.2,2.61)
        panel(x+side*1.14,z+2.43,0,1.27,1.05)
        panel(x+side*1.14,z+2.43,0,1.27,.43,2.18)
        for h in [1.08,2.14]:
            s.box((x+side*1.14,h,z+2.43),(1.34,.065,.224),'wood','wood',d=8)
        s.box((x,2.65,z+2.43),(3.67,.085,.12),'wood','wood',d=8)
        s.prop('Bench',(x,.0,z+.51),0,1,38,proxy=(2.09,.911,.78))
        s.prop('metal_toolbox',(x-.52,.918,z+.53),7,1,25)
        s.prop('cardboard_box_01',(x+.51,.914,z+.57),-4,.93,30)
        s.cable((x-1.72,2.59,z+.06),(x+1.68,2.59,z+.06),.38,.009,'rubber',12)
