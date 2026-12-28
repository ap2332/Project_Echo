"""Generate an atlas of site typography and continuous 3D surface masks."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
from scipy.ndimage import map_coordinates,gaussian_filter,zoom
import numpy as np
from kit import ROOT,CACHE

ART=ROOT/'assets/decals'
ART.mkdir(exist_ok=True)
def atlas(s):
    """Fit signs to fixed-width cells with transparent gutters."""
    side=4096
    sheet=Image.new('RGBA',(side,side),(0,0,0,0))
    styles={
        'navy':('#213337','#e4e2cf'),'blue':('#1d4d57','#e7e6d9'),
        'exit':('#285747','#e9f3df'),'dock':('#e3ac46','#272b2a'),
        'fire':('#9f352a','#e4ebdc'),'cream':(None,'#ebe7dc'),
        'floor':(None,'#c8943b'),'road':(None,'#dddcc3')}
    lookup={}
    x,y,row_h=0,0,0
    for (text,style,ratio),key in sorted(s.decals.items(),key=lambda t:t[0][2]):
        h=min(462,int(720/ratio))
        w=round(h*ratio)
        if x+w+16>side:
            y+=row_h+16
            x=0
            row_h=0
        if y+h+16>side:raise ValueError("Sign atlas full")
        row_h=max(row_h,h)
        bg,fg=styles[style]
        art=Image.new('RGBA',(w,h),bg or (0,0,0,0))
        d=ImageDraw.Draw(art)
        edge=max(2,int(min(w,h)*.034))
        if bg:
            if style=='navy':
                d.rectangle((0,0,edge*2,h),fill='#d18e3e')
            if style in ('fire','dock','exit','blue'):
                d.rectangle((edge,edge,w-edge-1,h-edge-1),outline=fg,width=max(2,edge//2))
            for i in [edge*2,w-2*edge]:
                if w>=2.0*h:
                    d.ellipse((i-edge*.47,h//2-edge*.47,i+edge*.47,h//2+edge*.47),fill='#88908b')
        if text=='↑':
            d.polygon([(w*.50,4),(w*.97,h*.45),(w*.63,h*.45),(w*.63,h*.96),(w*.37,h*.96),(w*.37,h*.45),(w*.03,h*.45)],fill=fg)
        else:
            fp=ROOT/'assets/fonts/barlow_condensed_semibold.ttf'
            text=text.upper()
            # Keep symbols in a second pass for fonts without up/down arrows.
            arrow='↑' if '↑' in text else '↓' if '↓' in text else ''
            text=text.replace(arrow,'').strip() if arrow else text
            font=ImageFont.truetype(str(fp),max(h,48))
            l,t,r,b=d.textbbox((0,0),text,font=font)
            amt=min((w*(.78 if arrow else .848))/max(1,r-l),h*.672/max(1,b-t))
            font=ImageFont.truetype(str(fp),max(8,round(max(h,48)*amt)))
            l,t,r,b=d.textbbox((0,0),text,font=font)
            d.text(((w-r-l)*.5-(w*.059 if arrow else 0),(h-b-t)*.5),text,font=font,fill=fg)
            if arrow:
                c=w*.895
                d.line((c,h*.27,c,h*.73),fill=fg,width=edge)
                a=h*.25 if arrow=='↑' else h*.75
                d.line([(c-h*.14,h*.50),(c,a),(c+h*.14,h*.50)],fill=fg,width=edge)
        sheet.paste(art,(x+8,y+8))
        lookup[key]=[(x+8.5)/side,(y+8.5)/side,(w-1)/side,(h-1)/side,style]
        x+=w+16
    sheet.save(ART/'site_atlas.png')
    return lookup

def noise(rng,size,fx,fy=None):
    fy=fy or fx
    values=rng.standard_normal((fy,fx)).astype('f')
    coords=np.indices((size,size),dtype='f')
    coords[0]*=fy/size
    coords[1]*=fx/size
    return map_coordinates(values,coords,order=3,mode='grid-wrap',prefilter=True)

def quantize(a):
    return np.uint8(np.clip(a*255,0,255))
def wear_field(seed):
    rng=np.random.default_rng(seed)
    res=1024
    mottled=sum(noise(rng,res,f)*amp for f,amp in [(4,.118),(11,.092),(33,.076),(63,.06),(122,.049),(491,.031)])+.5
    streak=np.maximum(0,sum(noise(rng,res,f,max(3,f//19))*amp for f,amp in [(28,.39),(95,.27),(210,.193),(609,.117)]))
    grit=noise(rng,res,265)*.117+noise(rng,res,1024)*.09+.47
    scratch=Image.new('L',(res,res),0)
    d=ImageDraw.Draw(scratch)
    for i in range(960):
        x,y=rng.integers(0,res,2)
        dx,dy=rng.normal(0,21,2)
        d.line((x,y,x+dx,y+dy),int(rng.uniform(39,219)),1)
    grit+=np.asarray(scratch)/474.
    Image.fromarray(quantize(np.dstack([mottled,streak,grit]))).save(ART/'weather.png')

def rain(s):
    """Use metre coordinates for both the surface and the footstep material query."""
    rng=np.random.default_rng(s.seed+4)
    res=2048
    pool=np.zeros((res,res),'f')
    rubber=Image.new('L',(res,res))
    d=ImageDraw.Draw(rubber)
    def px(x,z):return ((x/120+.5)*res,(z/100+.5)*res)
    for x,z,rx,rz in s.pools:
        mx,my=px(x,z)
        rx,rz=rx*res/120,rz*res/100
        x0,x1=max(0,int(mx-rx*1.7)),min(res,int(mx+rx*1.7))
        y0,y1=max(0,int(my-rz*1.7)),min(res,int(my+rz*1.7))
        y,x=np.mgrid[y0:y1,x0:x1]
        basin=1.-np.sqrt(((x-mx)/rx)**2+((y-my)/rz)**2)
        pool[y0:y1,x0:x1]=np.maximum(pool[y0:y1,x0:x1],basin+.33)
    pool+=sum(noise(rng,res,f)*amp for f,amp in [(42,.13),(96,.116),(167,.067),(411,.046),(900,.028)])
    # A pair of uneven wheel paths at each loading lip. Wider scuffs mark turns.
    for x in [9,23,37,-22,-32,-12]:
        for sign in [-1,1]:
            for j in range(3):
                x0=x+sign*.91+rng.uniform(-.27,.27)
                z0=11 if x>0 else 21
                points=[px(x0+(.0014 if x<0 else -.0091)*t*t,z0+t) for t in np.linspace(0,14+j*2,48)]
                d.line(points,fill=51+j*21,width=3)
    for _ in range(137):
        x,z=rng.choice([-31,-14,9,23,37])+rng.normal()*3,rng.uniform(12.7,36)
        cx,cy=px(x,z)
        a,b=rng.uniform(1,9,2)
        d.ellipse((cx-a,cy-b,cx+a,cy+b),fill=int(rng.uniform(42,181)))
    oil=gaussian_filter(np.asarray(rubber,dtype='f')/255.,.64)
    fractures=Image.new('L',(res,res))
    d=ImageDraw.Draw(fractures)
    for k in range(173):
        p=rng.random(2)*res
        direction=rng.standard_normal(2)*4
        for i in range(rng.integers(9,35)):
            q=p+direction+rng.normal(size=2)*2.54
            d.line(tuple(p)+tuple(q),int(rng.uniform(66,168)),width=1)
            p=q
    field=np.dstack([quantize(.2+.59*pool),quantize(oil),np.asarray(fractures)])
    Image.fromarray(field).save(ART/'catchment.png')

def canopy(s):
    """Small branch cards for the perimeter. Each twig carries individual leaves."""
    rng=np.random.default_rng(s.seed)
    image=Image.new('RGBA',(1024,1024),(0,0,0,0))
    d=ImageDraw.Draw(image)
    def twig(p,l,angle,depth):
        v=np.array([np.cos(angle),np.sin(angle)])
        b=p+v*l
        d.line(tuple(p)+tuple(b),fill=(60,56,44,255),width=max(1,3*depth))
        for sign in [-1,1]:
            if depth>0:
                for t in [rng.uniform(.31,.54),rng.uniform(.691,.95)]:
                    twig(p+l*v*t,l*rng.uniform(.45,.71),angle+sign*rng.uniform(.318,1.19),depth-1)
            else:
                for i in range(6):
                    c=p+(b-p)*rng.uniform(.06,1.14)
                    a=angle+sign*rng.uniform(.22,1.46)
                    v1=np.array([np.cos(a),np.sin(a)])*rng.uniform(10.,24.)
                    u1=np.array([v1[1],-v1[0]])*.325
                    color=tuple(np.uint8(np.clip(np.array([84,106,51])*rng.uniform(.45,1.46)+rng.uniform(-6,7,3),0,255)))+(255,)
                    d.polygon([tuple(c),tuple(c+v1*.39+u1),tuple(c+v1),tuple(c+v1*.39-u1)],fill=color)
    # Uneven fans leave windows between shoots when many cards overlap.
    for angle,length in [(-2.71,176),(-1.52,212),(-.43,163),(.68,184),(2.11,139)]:
        twig(np.array([496,538]),length,angle,3)
    image.save(ART/'alder.png')

def generate_graphics(s):
    wear_field(s.seed)
    rain(s)
    canopy(s)
    return atlas(s)
if __name__=='__main__':
    from site_plan import create
    print(len(generate_graphics(create())))
