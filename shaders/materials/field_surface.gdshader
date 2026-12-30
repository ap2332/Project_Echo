shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D base_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D height_map : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D weather : filter_linear_mipmap, repeat_enable;
uniform sampler2D basins : filter_linear_mipmap, repeat_disable;
uniform vec3 pigment : source_color = vec3(0.5);
uniform vec3 average : source_color = vec3(0.5);
uniform float tile_m = 2.0;
uniform float rough = 0.6;
uniform float metal = 0.0;
uniform float relief = 0.6;
uniform float day_scale = 1.0;
uniform bool sorting_floor = false;
uniform bool kraft = false;
varying flat float stock;
varying vec3 pallet_pos;
uniform bool bridge_deck = false;
uniform vec3 to_sun = vec3(0.0);
uniform int family = 0;
varying vec3 world;
varying vec3 axis;

#include "glass_soil.gdshaderinc"

void vertex() {
    pallet_pos = VERTEX;
    stock = fract(dot(MODEL_MATRIX[3].xyz, vec3(.723,.417,.314)));
    world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
    axis = abs(normalize(MODEL_NORMAL_MATRIX * NORMAL));
}

// Distance to the nearest two fracture nuclei in warped wall coordinates.
// Local cell sizes follow damp patches. No screen-space noise or moving seed.
float fracture_gap(vec2 q) {
    vec2 cell = floor(q);
    vec2 uv = fract(q);
    vec2 nearest = vec2(9.);
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            vec2 shift = vec2(float(x),float(y));
            vec3 key = fract((cell + shift).xyx * vec3(.1031,.1030,.0973));
            key += dot(key,key.yzx + 33.33);
            vec2 seed = fract((key.xx + key.yz) * key.zy);
            vec2 delta = shift + .09 + .82*seed - uv;
            float d = dot(delta,delta);
            nearest = vec2(min(nearest.x,d), min(nearest.y,max(nearest.x,d)));
        }
    }
    nearest = sqrt(nearest);
    return nearest.y - nearest.x;
}

void fragment() {
    // Primary UVs are in metres. A separate low-frequency layer crosses UV islands.
    vec2 p = UV / tile_m;
    vec2 plane = (axis.y > 0.6) ? world.xz : vec2(world.x + world.z, -world.y);
    vec3 age = texture(weather, plane * 0.133 + 0.147).rgb;
    vec3 grit = texture(weather, plane * 0.479).rgb;
    vec3 orm = texture(orm_map, p).rgb;
    vec3 base = texture(base_map,p).rgb;
    float normal_weight = relief;
    float gloss = clamp(rough + (orm.g-0.68)*0.39 + (grit.r - 0.5)*0.16, 0.075, 0.99);
    vec3 ratio = clamp(base / max(average,vec3(0.007)),vec3(0.09),vec3(3.4));
    vec3 paint = pigment * mix(vec3(1.0),ratio,0.78);
    paint *= 0.87 + 0.24 * age.r + 0.065 * (grit.b - 0.5);
    float metal_amount = metal;
    float ao = orm.r;
    float coat = 0.;
    float coat_height = 0.;
    bool stair_plaster = false;

    if (family == 1 || family == 2) {
        // Drainage field stores hydrography, oil and wheel marks, and fracture traces.
        vec2 campus = world.xz / vec2(120.0,100.0) + 0.5;
        vec3 basin = texture(basins,campus).rgb;
        float height = texture(height_map,p).r;
        float depth = basin.r + (age.r-0.5)*0.18 + (grit.b-0.5)*0.092 - (height-0.5)*0.17;
        float damp = smoothstep(0.01,0.43,depth + 0.09);
        float edge = smoothstep(0.37,0.49,depth);
        float pool = smoothstep(0.469,0.56,depth) * smoothstep(0.65,0.99,axis.y);
        float oil = basin.g * smoothstep(0.12,0.60,age.r);
        paint = mix(paint,paint*vec3(0.50,0.525,0.564),damp);
        paint *= (1.0-0.66*oil)*(1.0-basin.b*0.86)*(1.0-edge*0.13);
        paint = mix(paint,vec3(0.019,0.025,0.027)+paint*0.18,pool);
        gloss = mix(gloss,0.285+grit.r*0.133,damp);
        // Smooth water reflects the sky. The ragged wet edge keeps the grain of the slab.
        coat = pool * (.72 + .28 * grit.b);
        gloss = mix(gloss,.042 + .056*age.r,pool);
        paint *= mix(vec3(1.),vec3(.64,.81,1.02),damp);
        gloss = mix(gloss,0.185,oil);
        normal_weight *= 1.0-pool*0.979;
        ao = mix(ao,1.0,pool);
        if (family == 1) {
            // Broken aggregate above the waterline. Keep the deep water smooth.
            float stone = .44*grit.b + .34*age.b + .22*height;
            float exposed = (1.-pool)*smoothstep(.34,.62,stone);
            float runoff = smoothstep(.28,.47,depth+.11*(grit.r-.46));
            float margin = runoff*(1.-pool);
            // Tyre polish persists on high stones. Rain breaks up the tracks.
            float tread = smoothstep(.35,.64,.43*age.r+.36*grit.r+.21*height);
            float ruts = smoothstep(.025,.32,basin.g)*(.18+.82*tread);
            float tar = clamp(.66*margin+.71*ruts+.57*grit.g*damp,0.,1.)*(1.-pool);
            float fleck = clamp((base.g-average.g)*1.36,-.18,.18);
            paint *= 1.+((stone-.47)*1.38+fleck)*(1.-pool);
            paint *= mix(vec3(1.),vec3(.36,.46,.58),tar);
            paint *= mix(vec3(1.),vec3(1.26,1.13,.93),exposed*(1.-runoff));
            gloss = mix(gloss,.17+.16*grit.r,tar);
            gloss += .21*exposed*(1.-tar)-.125*margin;
            normal_weight *= 1.+.82*exposed-.38*tar;
        }
        if (pool>0.02) {
            // Millimetric movement. Leave the pavement itself stationary.
            vec2 r = 0.0019*sin(world.zx*vec2(21.0,14.3)+vec2(0.71,0.49)*TIME);
            r += (texture(weather,world.xz*0.09+vec2(0.007,0.004)*TIME).rg-0.5)*0.009;
            NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(r.x,0.0,r.y,0.0)).xyz*pool);
        }
    } else if (family == 3 || family == 4 || family == 5) {
        float h = family==4 ? world.y : mod(world.y+0.005,3.4);
        float dirt = exp(-max(h,0.0)*3.8) * (0.19+0.54*grit.r);
        float stain = age.g * (0.28+age.r*0.59) + max(grit.g-0.45,0.0)*0.5;
        float chips = smoothstep(0.7,0.82,grit.b+age.g*0.23);
        if (family==3 || family==4) {
            float border = family==3 ? 1.12 : 1.76;
            vec3 wainscot = family==3 ? vec3(0.264,0.391,0.369) : vec3(0.13,0.28,0.372);
            float band = 1.0-smoothstep(border-.004,border+.004,h+grit.b*.009);
            paint *= mix(vec3(1.0),wainscot,band * (1.0 - chips*.61));
            if (abs(h-border-0.065)<0.027) { paint *= vec3(.115,.18,.191); }
            gloss -= band*0.16;
        }
        paint = mix(paint,paint*vec3(0.54,0.476,0.412),min(dirt+stain,0.94));
        normal_weight *= 0.88+chips*.52;
    } else if (family==6) {
        float wear = smoothstep(.687,.851,grit.b+age.r*.18);
        paint = mix(paint,vec3(.158,.065,.026),wear*.67);
        gloss += wear*.21;
        metal_amount*=1.0-.71*wear;
    } else if (family==7) {
        paint *= 0.965+(age.r-.5)*.56;
        gloss = clamp(gloss-(.29*grit.r),.21,.9);
    } else if (family==8) {
        // A dry film on the racking and paint flakes on the traffic stripes.
        float opacity = smoothstep(.29,.535,age.r*.36+grit.b*.64);
        paint *= .32 + .66*opacity;
        // Only the horizontal bay lines are 144 mm wide at this elevation.
        if (axis.y > .98 && abs(world.y+.1125)<.0006) {
            float centre = world.x < 16. ? 9. : 23.;
            float across = abs(abs(world.x-centre)-2.52);
            float edge_wear = smoothstep(.038,.072,across);
            vec3 chip = texture(weather,plane*vec2(2.19,1.78)).rgb;
            float abrasion = .37*grit.r+.28*age.b+.35*chip.b+.11*chip.g;
            float loss = smoothstep(.555,.69,abrasion+.115*edge_wear);
            paint = mix(paint,vec3(.038,.042,.048)*(.46+chip.r),loss);
            metal_amount = 0.;
            gloss = mix(.42+.18*chip.r,.31+.30*age.b,loss);
            normal_weight += .42*loss;
        }
    }
    if (family >= 3 && family <= 7) {
        float scuff = smoothstep(.46,.79,age.g*.48+grit.b*.52);
        gloss += (grit.g-.5)*.19 + scuff*.08;
        paint *= .97 + .2*(age.b-.5) - .14*scuff;
    }
    // Mineral bloom along damp courses and vertical streaks from the roof line.
    if (family>=3 && family<=5 && axis.y<.4) {
        vec3 run=texture(weather,plane*vec2(.82,.116)+.13*age.r).rgb;
        float water=smoothstep(.46,.76,run.g*.62+age.r*.38);
        float loss=smoothstep(.58,.69,.44*grit.b+.31*run.b+.25*age.g);
        paint*=1.-water*vec3(.29,.33,.34);
        paint=mix(paint,vec3(.136,.119,.097)*(.51+grit.g),loss*.78);
        gloss=mix(gloss,.86,loss);
        normal_weight+=.31*loss;
    }
    // Moisture wicks along the slab joint, then follows narrow vertical channels.
    if (family==3 || family==4 || family==5) {
        float top=family==4 ? 8.25-world.y : 3.16-mod(world.y+.001,3.4);
        vec2 drip=texture(weather,plane*vec2(2.3,.18)+age.gb*.038).rb;
        float fingers=smoothstep(.39,.81,drip.x*.62+age.g*.38);
        float band=1.-smoothstep(.015,.12+fingers*.92+grit.b*.12,abs(top));
        float bloom=smoothstep(.47,.77,grit.b*.35+age.g*.43+drip.y*.22);
        paint*=1.-band*(.19+.65*fingers)*vec3(.97,1.,.98);
        paint=mix(paint,vec3(.18,.138,.097)*(.54+grit.b),bloom*.72);
        gloss+=.10*bloom;
    }
    // The underside of the administrative slab is plaster, not polished terrazzo.
    if (family==7 && world.x < -6. && axis.y>.85 && abs(world.y-3.16)<.025) {
        float damp=smoothstep(.46,.72,age.g*.54+grit.b*.46);
        paint=vec3(.48,.405,.321)*(.75+.42*grit.g)*(1.-.68*damp);
        gloss=.89;
        normal_weight=.67;
    }
    // Reception slab. Project the reflected view ray onto the south glazing.
    // The wet polish blurs the frame edges more than the floor texture.
    if (family==7 && axis.y>.96 && abs(world.y)<.01 && world.z>-.8 &&
            world.z<11. && abs(world.x+22.)<5.) {
        float lateral_m = abs(world.x+22.);
        float hall = smoothstep(-.8,1.8,world.z) *
            (1.-smoothstep(4.45,5.,lateral_m));
        float portal = mix(1.-smoothstep(2.1,2.54,lateral_m),1.,smoothstep(1.7,2.,world.z));
        float fade = hall*portal;
        float polish = smoothstep(.29,.73,.57*age.b+.43*grit.g);
        paint *= mix(vec3(1.),vec3(.42,.52,.64),fade);
        gloss += fade*(.11-.24*polish);
        vec3 ray = world-CAMERA_POSITION_WORLD;
        if (ray.z>.05) {
            float travel = (11.-world.z)/ray.z;
            vec2 glass_uv = vec2(world.x+22.,world.y)+travel*vec2(ray.x,-ray.y);
            glass_uv += (grit.rg-.5)*.32;
            float u = abs(glass_uv.x);
            float spread = .18+.56*(1.-polish)+.035*(11.-world.z);
            float entry = min(1.51-u,min(glass_uv.y,2.56-glass_uv.y));
            float bay = abs(u-3.35);
            float ribbon = min(1.19-bay,min(glass_uv.y-.68,2.72-glass_uv.y));
            float glazing = smoothstep(-spread,spread,max(entry,ribbon));
            float bar = max(.0,1.-bay/spread)*smoothstep(1.7,2.25,u);
            float sky = smoothstep(.45,1.92,glass_uv.y);
            vec3 yard = mix(vec3(.56,.34,.151),vec3(.108,.245,.456),sky);
            EMISSION += yard*ao*fade*glazing*(1.-.26*bar)*(.23+.77*polish);
        }
        // Fixed DiffuseSun direction from Calder. Grazing strips below the
        // two high sills reach the slab beside the recessed entrance mat.
        float run = 11.-world.z;
        float across = abs(abs(world.x+22.+run*.5095)-3.35);
        float height = run*1.545;
        float gap = min(min(height-.68,2.72-height),1.19-across);
        gap = min(gap,min(abs(height-2.27)-.022,across-.027));
        EMISSION += paint*ao*vec3(3.4,2.68,1.89)*smoothstep(-.056,.056,gap)*fade;
    }
    // Forklift arcs, concentrated near the loading doors and broken by old concrete.
    if(family==7 && world.x>2. && world.x<44. && world.z<11. && axis.y>.9){
        vec2 q=world.xz-vec2(18.68,4.4);
        float radius=length(q)+.024*(grit.g-.5);
        float tread=abs(abs(radius-4.31)-.64);
        float mark=(1.-smoothstep(.05,.135,tread))*smoothstep(-.3,.4,q.x);
        mark*=smoothstep(.22,.73,grit.r+.24*age.b);
        paint*=1.-.62*mark;
        gloss+=.22*mark;
    }
    // Water trails at panel joints. Fork scrapes break the lower paint locally.
    if (family == 4 && axis.y < .4) {
        float span = axis.x > .7 ? world.z+19. : world.x-2.;
        float joint = abs(fract(span/3.5+.5)-.5)*3.5;
        float seam = 1.-smoothstep(.008,.012+fwidth(span),joint);
        float leak = (1.-smoothstep(.02,.12+.51*age.b,joint)) *
                     smoothstep(.31,.74,age.r*.4+grit.g*.6);
        float depth = min(abs(world.y-.39),abs(world.y-.83));
        float scrape = (1.-smoothstep(.012,.025+.103*grit.r,depth)) *
                       smoothstep(.43,.62,age.b*.57+grit.b*.43);
        paint *= (1.-.52*seam)*(1.-leak*vec3(.34,.39,.43));
        paint = mix(paint,vec3(.25,.19,.13)*(.45+grit.r),scrape);
        gloss = mix(gloss,.42,leak);
        gloss = mix(gloss,.92,scrape);
        normal_weight += scrape*.35;
        ao *= 1.-.43*seam;
    }
    // Four-metre precast panels. Rain collects under the cap and at the posts.
    if (family==5 && axis.y<.3 && (abs(world.z)>49.72 || abs(world.x)>59.72)) {
        float along=axis.z>.7 ? world.x : world.z+2.;
        float id=floor(along*.25);
        float edge=abs(fract(along*.25)-.5)*4.;
        float batch=fract(id* .618+floor(id*.31)*.42);
        float run=texture(weather,vec2(along*.86,world.y*.092)+age.r*.1).r;
        float bleed=smoothstep(.39,.68,run)*smoothstep(1.06,2.54,world.y+grit.b*.55);
        float damp=1.-smoothstep(-.1,.63+grit.r*.33,world.y);
        paint*=mix(vec3(.78,.86,.97),vec3(1.29,1.13,.91),batch);
        paint*=1.-.46*bleed-.32*damp-.23*smoothstep(1.64,1.92,edge);
        // Mineral deposits and wet patches interrupt the colour of individual panels.
        float lime=smoothstep(.39,.65,.52*age.b+.32*grit.r+.16*run);
        float wetness=clamp(.61*bleed+.79*damp+.33*grit.g,0.,1.);
        paint*=mix(vec3(.67,.83,1.07),vec3(1.41,1.24,.88),lime);
        paint=mix(paint,vec3(.28,.236,.165),.59*lime*(1.-wetness));
        coat=clamp(wetness+.15*run,0.,1.);
        gloss=mix(gloss,.26,wetness);
        // Occluded inner faces receive cool sky fill and light from the yard.
        // Water below the cap interrupts the warmer deposits on dry concrete.
        float inside = 1.-step(.0,dot((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xz,world.xz));
        float scale = smoothstep(.34,.61,.42*run+.38*grit.r+.20*age.r);
        float salt = smoothstep(.32,.65,.53*lime+.24*batch+.23*scale);
        vec3 fill = mix(vec3(.030,.075,.128),vec3(.207,.134,.064),salt);
        float reach = smoothstep(-.18,.56,world.y)*(1.-.65*wetness);
        EMISSION = inside*reach*ao*paint*fill*(.37+.91*scale);
    }
    // Scuffed hazard paint faces the sorting hall at the three shutter jambs.
    if (family == 4 && axis.z > .95 && abs(world.z - 10.8815) < .01) {
        float jamb = abs(mod(world.x - 2.,14.) - 7.) - 2.7;
        float h = world.y;
        float aa = max(fwidth(h),.004);
        float edge = min(min(jamb-.04,.43-jamb),min(h-.08,2.43-h));
        // Flaking areas follow the slab. Smaller cuts reveal the mineral layer.
        vec3 grain=texture(weather,plane*vec2(2.37,1.79)).rgb;
        // Filter only the fine erosion pattern on the door wall.
        grain = .58*grain + vec3(.1974);
        vec3 erode=texture(weather,plane*vec2(.34,.47)+.13*age.rb).rgb;
        float apron=1.-smoothstep(1.53,1.91,h+.17*(grit.b-.45));
        float impact=1.-smoothstep(.05,1.8,jamb);
        float patch=.40*erode.b+.22*grit.r+.17*grain.r+.21*age.r;
        float failure=patch+.086*impact+.067*exp(-h*1.72)+.056*grain.g;
        float chip=smoothstep(.595,.638,failure)*apron;
        float lip=smoothstep(.56,.607,failure)*(1.-chip)*apron;
        vec3 cement=vec3(.45,.358,.24)*(.48+.79*grain.b)*(.71+.6*grit.b);
        paint*=mix(vec3(1.),vec3(1.68,1.48,1.29),apron);
        if (world.x<30.) {
            // Thin top coat near the slab and along old roller passes.
            float film = texture(weather,plane*vec2(.195,.36)+vec2(.24,.43)+.12*erode.rb).r;
            float lift = .47*film+.34*erode.g+.12*grit.b+.07*grain.g;
            float old = smoothstep(.435,.56,lift+.048*impact)*apron;
            float flakes2 = smoothstep(.571,.61,lift+.057*impact+.068*exp(-h*2.3))*apron;
            chip=max(chip,flakes2);
            lip=max(lip,.69*old*(1.-chip));
            paint=mix(paint,vec3(.115,.176,.213)*(.38+grit.g),old*.72);
            gloss=mix(gloss,.79,old);
            // Wide damp patches expose the ochre primer, then the aggregate.
            float damp_edge = .65*film+.24*age.b+.11*erode.r;
            float peel = damp_edge+.12*impact+.09*exp(-h*2.)+.07*(grain.r-.5);
            float primer = smoothstep(.572,.595,peel)*apron;
            float bare = smoothstep(.635,.661,peel)*apron;
            float curl = (smoothstep(.549,.573,peel)-smoothstep(.573,.591,peel))*apron;
            paint = mix(paint,vec3(.32,.204,.085)*(.52+.8*grain.b),primer);
            chip = max(chip,bare);
            lip = max(lip,curl);
            gloss = mix(gloss,.82,primer);
        }
        paint=mix(paint,cement,chip);
        paint*=1.-.37*lip;
        normal_weight+=chip*.47+lip*.84;
        gloss=mix(gloss,.88,chip);
        ao*=1.-.34*lip;
        float panel=smoothstep(-aa,aa,edge+.057*(grain.b-.5));
        float phase = (h - .8*jamb)/.53;
        float stripe = smoothstep(.22-aa,.26+aa,abs(fract(phase)-.5));
        float flakes = smoothstep(.28,.64,grit.b*.6+age.r*.4);
        float scrape = smoothstep(.075,.16,abs(h-.67)+.12*grit.g);
        float coverage=panel*mix(.37,.93,flakes)*(.29+.71*scrape);
        coverage*=1.-.96*smoothstep(.545,.65,failure+.082*grain.g);
        paint = mix(paint, mix(vec3(.014),vec3(.79,.39,.036),stripe),coverage);
        gloss = mix(gloss,.58,coverage);
        float enamel=(1.-chip)*apron*smoothstep(.26,.71,erode.b+.25*grain.g);
        gloss=mix(gloss,.33,enamel*.65);
        coat=enamel*.23;
        // Approximate light returned by the apron and the open sky on this wall.
        // Door 03 is closed. Restrict the fill to the interior face.
        if (world.x<30. && world.z<11.) {
            float reveal=(1.-smoothstep(.0,4.5,jamb))*(1.-smoothstep(2.4,4.7,h));
            vec3 bounce=mix(vec3(.063,.085,.115),vec3(.165,.13,.087),
                            reveal*(1.-smoothstep(.31,2.24,h)));
            float skylight = (1.-smoothstep(.05,5.1,jamb)) * smoothstep(0.,1.55,h);
            float floorlight = (1.-smoothstep(.16,1.7,h)) * reveal;
            bounce += vec3(.105,.16,.208)*(.32+1.9*skylight)
                    + vec3(.37,.238,.12)*floorlight;
            // Keep the fractured skim coat in world space. Moisture rises from
            // the slab with the highest tide marks at the shutter reveals.
            float tide = .37 + .64*reveal + 1.65*(age.b-.42) + .73*(erode.g-.45);
            float line = tide-h+.17*(grit.b-.45)+.075*(grain.g-.46);
            float rind = smoothstep(-.15,-.018,line)-smoothstep(.0,.09,line);
            float lost = smoothstep(-.03,.05,line)*smoothstep(.32,.57,erode.r+.17*grit.r);
            float keep = apron*(1.-coverage);
            float chalk = rind*keep*(1.-chip);
            paint=mix(paint,vec3(.32,.30,.24)*(.37+grain.g),.82*chalk);
            paint*=1.-.24*lost*keep;
            gloss=mix(gloss,.91,chalk);
            coat_height = keep*(.0032*chalk-.004*chip-.006*lost+.0013*lip);
            // A broken skin survives between the damp core and sound paint.
            if (h < 1.94) {
                vec2 q = world.xy*vec2(4.6,5.15) + .42*age.rg + .092*grit.rb + .053*grain.bg;
                q += .22*sin(q.yx*1.43) + .055*sin(q.yx*5.8+q.xy*2.);
                float gap = fracture_gap(q);
                float footprint = max(aa*5.15,.021);
                float skin = keep*(1.-chip)*smoothstep(.24,.47,erode.g+.25*grit.r)
                           * smoothstep(.04,.48,impact+.36*lip+.37*rind+.19*age.b);
                // Local pockets of detached render follow a damp seam by each opening.
                float reveal_id = floor((world.x-2.)/7.);
                float wear_seed = fract(.731*reveal_id + .407);
                vec2 centre = vec2(.67+1.13*wear_seed,.41+.84*fract(reveal_id*.553+.48));
                float pocket = length((vec2(jamb,h)-centre)*vec2(.85+.52*wear_seed,1.49));
                float blister = 1.-smoothstep(.37,.94,pocket+.42*(age.b-.5)+.22*(grit.b-.5));
                skin = max(skin,keep*blister*(1.-.75*chip));
                float joint = 1.-smoothstep(.018,.089+footprint,gap);
                float rim = (1.-smoothstep(.06,.235,gap))*(1.-joint);
                float fissure = joint*skin;
                coat_height += skin*(.005*rim-.007*joint);
                paint = mix(paint,vec3(.036,.022,.013)*(.6+grain.b),.83*fissure);
                paint *= 1.+.89*rim*skin;
                paint *= 1.-.17*blister*skin*(1.-joint);
                gloss = mix(gloss,.94,fissure);
                ao *= 1.-.48*fissure;
            }
            // Keep the cool return independent of the vertical drip pattern.
            normal_weight *= 1.-.36*keep*(1.-chip);
            // Sky return is strongest on intact blue paint above the splash zone.
            float wash = keep*(1.-chip)*smoothstep(.14,1.06,h)*(.38+.62*reveal);
            bounce += vec3(.072,.38,.86)*wash*(.59+.75*age.b);
            EMISSION=paint*bounce*ao*(.61+.86*reveal)*smoothstep(.0,.17,h);
        }
    }
    if (sorting_floor && axis.y > .9) {
        // Warehouse plan from freight.py. Distance to the nearest loaded row.
        float aisle = abs(world.x - 23.);
        float dx = min(abs(aisle - 14.), abs(aisle - 7.86)) - .62;
        float dz = min(abs(world.z + 11.73) - 5.12, abs(world.z - 3.65) - 2.56);
        float gap = length(max(vec2(dx,dz),vec2(0.)));
        float contact = 1. - smoothstep(0., .36, gap);
        float shelter = 1. - smoothstep(.05, 2.1, gap);
        // Project to each member at its own elevation (freight.py, DiffuseSun).
        // The Low shadow map misses thin steel at grazing angles.
        vec2 slope = vec2(.266849,.523721) / .809017;
        vec2 pane = world.xz + (8.35-world.y)*slope;
        float opening = min(abs(pane.y + 12.43) - 1.30,
                            min(abs(pane.y + 2.09) - 1.36, abs(pane.y - 7.955) - 1.065));
        float aperture = (1.-smoothstep(-.115,.115,opening)) *
                         smoothstep(0.,.15,min(pane.x-1.79,44.21-pane.x));
        float rib_x = world.x + (8.242-world.y)*slope.x;
        float rib = abs(mod(rib_x+1.,2.)-1.);
        float rail_x = world.x + (8.187-world.y)*slope.x - 2.95;
        float rail = abs(mod(rail_x+1.435,2.87)-1.435);
        float penumbra = clamp(.038+fwidth(pane.x),.038,.135);
        float steel = min(smoothstep(.086-penumbra,.086+penumbra,rib),
                          smoothstep(.080-penumbra,.080+penumbra,rail));
        // Scatter sunlight across residue at the roof intersection. Bias the
        // mip level to soften fine streaks over the 8.35 m light path.
        float soil = glass_soil(weather,vec3(pane.x,8.35,pane.y),true,1.65);
        float clean = 1.-smoothstep(.32,.89,soil);
        float clear = mix(.44,1.09,clean);
        // Sprinkler mains run below the roof at 6.48 m (freight.py).
        float sprinkler_x = abs(world.x+(6.48-world.y)*slope.x-23.);
        float pipe_gap = min(abs(sprinkler_x-3.55),abs(sprinkler_x-18.17));
        float pipe_shadow = smoothstep(.083-penumbra,.083+penumbra,pipe_gap);
        float sun = aperture*steel*clear*pipe_shadow;
        // Intersect the light ray with the two partly open shutters at z=11.
        vec2 hit = world.xy + (11.-world.z)*vec2(slope.x,1.)/slope.y;
        float door = min(max(abs(hit.x-9.)-2.555,hit.y-4.11),
                         max(abs(hit.x-23.)-2.555,hit.y-2.98));
        float dock = 1.-smoothstep(-.09,.09,door);
        float light = max(sun,dock);
        // Matte dust in sheltered areas, scuffed wheel paths in the central lane.
        float track = abs(abs(world.x - 23. + .15*sin(world.z*.7)) - .68);
        float rubber = (1. - smoothstep(.04,.15,track)) * smoothstep(.3,.68,grit.r + .21*age.g);
        ao *= (1. - .66*contact) * (1. - .54*shelter);
        paint *= mix(vec3(.35,.40,.51),vec3(1.45,1.22,.96),light);
        paint *= 1.-.27*aperture*(1.-steel*pipe_shadow);
        // Preserve the shadow map and contact falloff on the receiving floor.
        paint *= mix(vec3(1.),vec3(1.68,1.49,1.21),sun*clean*(1.-shelter));
        paint *= (1. - .42*rubber) * (1. - .45*shelter) * (.79 + .32*age.b);
        gloss = clamp(gloss + .19 + .12*shelter - .21*rubber,.37,.95);
        // Water carried in over the sill collects in the two wheel paths.
        float near_door = smoothstep(4.,10.9,world.z)*(1.-smoothstep(1.,2.55,aisle));
        float damp = near_door*smoothstep(.36,.63,.48*age.g+.27*grit.g+.25*rubber);
        paint *= mix(vec3(1.),mix(vec3(.52,.59,.66),vec3(.68,.60,.49),sun),damp);
        // Tyres turn as they cross the sill. Break the trails around dry islands.
        float bend=.09*(world.z-9.)*(world.z-9.);
        float rut=abs(abs(world.x-23.+bend*.48)-.78);
        float drag=texture(weather,world.xz*vec2(1.31,.14)+.09*grit.rb).r;
        float film=smoothstep(.39,.61,.41*age.r+.37*grit.b+.22*drag);
        float wet=near_door*film*(1.-smoothstep(.07,.57,rut));
        float flecks=texture(weather,world.xz*2.81).g;
        float residue=near_door*smoothstep(.57,.76,grit.b*.6+flecks*.4);
        paint*=1.-.40*wet;
        paint=mix(paint,vec3(.185,.133,.086),residue*.61);
        gloss=mix(gloss,.17+.12*grit.b,max(damp,wet));
        gloss=mix(gloss,.86,residue);
        normal_weight *= 1.32-.71*damp;
        // Reflect the opening across the wet slab. Trace only to the shutter
        // plane and soften its edges as the film becomes rougher.
        if (near_door > .0 && world.z < 11.) {
            vec3 ray = world - CAMERA_POSITION_WORLD;
            vec2 portal = world.xy + (11.-world.z)*vec2(ray.x,-ray.y)/max(ray.z,.01);
            float edge = max(abs(portal.x-23.)-2.55,portal.y-2.98);
            float blur = .13 + .91*gloss;
            float sky = (1.-smoothstep(-blur,blur,edge))*smoothstep(.0,.4,ray.z);
            float grazing = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
            float sheen = max(wet,damp*.42)*(.16+.84*grazing*grazing);
            EMISSION += vec3(.32,.47,.63)*sky*sheen*ao;
            EMISSION += vec3(.22,.145,.066)*dock*near_door*(.38+.62*grit.g)*ao;
        }
        // Loose dust lodged along the outer pallet rails.
        float dirt = shelter*smoothstep(.41,.65,.44*age.g+.56*grit.r);
        paint = mix(paint,vec3(.064,.046,.029)*(.5+grit.g),dirt*.72);
        gloss = mix(gloss,.96,dirt);
        ao *= 1.-.32*dirt;
    }
    if (kraft) {
        // Keep the tint fixed on the pallet as the camera moves.
        float batch = fract(stock + smoothstep(.43,.82,pallet_pos.y)*.27 + step(0.,pallet_pos.x)*.37 + step(0.,pallet_pos.z)*.23);
        vec2 edge = abs(abs(pallet_pos.xz) - vec2(.281,.212));
        float fold = smoothstep(.247,.273,edge.x) * smoothstep(.179,.204,edge.y);
        float wear = fold * smoothstep(.27,.66,grit.b);
        float shelf = mod(world.y - .133, 1.32);
        float occlusion = (1. - smoothstep(.12,.26,shelf)) + smoothstep(.77,1.21,shelf);
        paint *= mix(vec3(.46,.40,.36),vec3(1.,.96,.91),batch) * (.88 + .23*grit.g);
        paint = mix(paint,vec3(.54,.38,.22),wear*.52);
        ao *= 1. - .60*occlusion;
        gloss += .12*wear - .10*batch;
    }
    if (bridge_deck && axis.y > .9) {
        // Grit accumulates against the upstands. Cart traffic polishes two narrow tracks.
        float clearance = max(1.6375 - abs(world.z), 0.);
        float margin = exp(-clearance * 5.);
        float track = abs(abs(world.z + .13 * sin(world.x * .86)) - .42);
        float polish = (1. - smoothstep(.025, .12, track)) * smoothstep(.13, .7, grit.r);
        float joint = abs(fract((world.x + 5.84) / 1.28 + .5) - .5) * 1.28;
        float aa = max(fwidth(world.x), .002);
        float seam = 1. - smoothstep(.003, .003 + aa, joint);
        seam *= min(1., .012 / aa);
        paint *= (.52 + .29 * grit.b) * (1. - .56 * seam - .23 * polish);
        paint *= mix(vec3(1.), vec3(.54, .42, .33), margin * (.48 + age.g * .52));
        gloss += .12 * margin - .16 * polish;
        ao *= 1. - .82 * exp(-clearance * 13.);
        // Analytic transmission for the fixed afternoon sun. Project each deck
        // point back to the glass and account for the full depth of the fins.
        if (to_sun.z > .01 && to_sun.y > .0) {
            vec2 slope = to_sun.xy / to_sun.z;
            vec2 pane = world.xy + (1.72 - world.z) * slope;
            float penumbra = .027 + .018 * max(0., pane.y);
            float frame = min(min(pane.y - .95, 2.73 - pane.y), abs(pane.y - 2.48) - .036);
            frame = min(frame, min(pane.x + 5.84, 1.84 - pane.x));
            float fin_center = pane.x + .31 * slope.x;
            float dx = abs(mod(fin_center + 5.84 + .64, 1.28) - .64);
            float fin = dx - .052 - abs(slope.x) * .255;
            float aperture = smoothstep(-penumbra, penumbra, min(frame, fin));
            float dust = texture(weather, pane * vec2(.41, .62)).g;
            float transmission = aperture * (.68 + .32 * dust);
            EMISSION = paint * vec3(3.9, 3.34, 2.66) * transmission * ao;
        }
    }
    // Below the landing, water follows the wall joint near the exit.
    // Use metres along each wall to keep the paint edges stationary.
    bool pier = axis.z>.98 && abs(world.z+1.795)<.007
             && abs(world.x+23.)<2.93;
    bool flank = axis.x>.98 && abs(abs(world.x+23.)-2.925)<.007
              && world.z < -1.79 && world.z > -8.9;
    if (family == 3 && world.y<3.16 && (pier || flank)) {
        stair_plaster = true;
        float along = pier ? world.x+23. : world.z+1.795;
        // Water from the west landing joint fans out below the slab.
        // On the east wall, abrasion stays near the last few steps.
        bool west = world.x < -23.;
        vec2 wall_uv = vec2(along,world.y)+(west ? vec2(2.73,.41) : vec2(.0));
        vec3 scales = texture(weather,wall_uv*1.56+.18*grit.rb).rgb;
        vec3 leak = texture(weather,wall_uv*vec2(.54,.135)+.024*scales.rb).rgb;
        float low = 1.-smoothstep(.0,3.16,world.y);
        float seam = pier ? abs(along)-2.13 : along+1.86;
        float path = seam+.21*(leak.r-.5)+.12*(grit.b-.5)+low*.31;
        float fan = 1.-smoothstep(.045,.33+low*.76,abs(path));
        float drift = pier ? along-2.52 : along+.72;
        float abrasion = 1.-smoothstep(.18,1.17,length(vec2(drift*.77,
                       (world.y-.84+.17*drift+.36*(leak.b-.5))*1.65)));
        float spot = west ? fan*(.63+.37*smoothstep(.55,1.48,world.y)) : abrasion;
        float spread = .34*leak.r+.29*scales.b+.37*grit.r+.184*spot+.08*leak.g-.024;
        float missing = smoothstep(.588,.64,spread);
        float crust = smoothstep(.552,.59,spread)*(1.-missing);
        float damp = smoothstep(.51,.78,.71*leak.b+.29*scales.r);
        vec3 lime = vec3(.27,.226,.17)*(.37+scales.b+.49*scales.g);
        paint = mix(paint,lime,missing);
        paint *= (1.-.49*damp)*(1.+.37*crust);
        gloss = mix(gloss,.91,missing)-.31*damp;
        coat_height += .004*crust-.012*missing;
        ao *= 1.-.34*missing;
        float opening = pier ? .65 : 1.-smoothstep(.3,4.7,-along);
        float wash = smoothstep(.09,.77,world.y)*(1.-smoothstep(1.87,3.15,world.y));
        // The opening admits warm reflected light. Cool daylight from
        // the north window grazes the damp wall below the landing.
        float beam = 1.-smoothstep(.11,1.21,abs(world.y-1.67+.42*(along+1.7)));
        float skylight = west && flank ? beam*wash*(1.-.52*damp) : 0.;
        vec3 indirect = mix(vec3(.046,.123,.235),vec3(.20,.118,.052),opening);
        EMISSION += vec3(.065,.166,.294)*paint*skylight*(.26+.64*scales.b);
        EMISSION += indirect*wash*paint*(.19+.65*missing+.28*crust)*(1.-.53*damp);
    }
    // Main stair in architecture.py. The north ribbon admits diffuse sky.
    // Limit the return to the interior faces and fade under the upper slab.
    float lateral = abs(world.x+23.);
    if ((family == 3 || family == 6 || family == 7) &&
            world.z < -2.9 && world.z > -10.88 && lateral < 3. && world.y < 6.56) {
        float depth = world.z+11.;
        float reach = 1./(1.+.13*depth*depth);
        float rise = clamp((-world.z-3.)*(3.4/6.),0.,3.4);
        // Enamel and exposed zinc on the sloped rails and the landing.
        float height = world.y-rise;
        bool sloping = abs(lateral-1.4)<.065 && world.z > -9.04 &&
                       height > .06 && height < 1.19;
        bool landing = (abs(lateral-1.48)<.057 || abs(world.z+3.)<.057)
                       && lateral<1.54 && world.z > -9.06
                       && world.y>3.405 && world.y<4.53;
        if (family == 6 && (sloping || landing)) {
            float h = landing ? world.y-3.4 : height;
            vec2 run = vec2(world.x+world.z,world.y);
            vec3 spots = texture(weather,run*vec2(1.32,3.4)).rgb;
            float foot = 1.-smoothstep(.04,.36,h);
            float joint = 1.-smoothstep(.01,.092,abs(h-.58));
            float bare = smoothstep(.43,.69,spots.r*.56+.44*grit.b)
                       * smoothstep(.97,1.08,h)*axis.y;
            float rust = smoothstep(.53,.71,spots.b*.62+grit.r*.38+.18*foot+.08*joint);
            vec3 enamel = mix(vec3(.024,.036,.039),vec3(.091,.042,.016),rust);
            paint = mix(enamel*(.48+.85*spots.r),paint,bare*.88);
            gloss = mix(.69+.22*rust,.29,bare);
            metal_amount = mix(.13,.76,bare)*(1.-rust);
            ao *= 1.-.31*foot;
            // Glancing return on the window-facing arc, away from the feet.
            vec3 outward = mat3(INV_VIEW_MATRIX)*NORMAL;
            vec3 to_window = vec3((world.x+23.)*-.32,.48,-1.);
            float facing = max(dot(outward,normalize(to_window)),0.);
            // A broad window can reach both sides of the opening. Keep
            // the rust and the shoe at the bottom of each post in shade.
            float rim_light = facing*sqrt(reach)*(1.-.82*rust)*(1.-foot);
            EMISSION += vec3(.042,.069,.094)*rim_light*(.63+.7*spots.b);
        }
        if (family == 3 && axis.x > .98 && abs(lateral-2.925)<.006) {
            // The landing blocks the high part of the window on the lower wall.
            // Keep the bounced colour at mid height and let it fade at the slab.
            if (world.y < 3.16) {
                float inside = smoothstep(2.92,3.55,-world.z);
                float shade = inside*smoothstep(1.73,3.16,world.y);
                ao *= 1.-.62*shade;
                paint *= 1.-.66*shade;
                float bounce = inside*reach*smoothstep(.11,1.27,world.y)*(1.-shade);
                EMISSION += paint*vec3(.044,.16,.31)*bounce*(.6+grit.b);
            }
            float level = mod(world.y,3.4);
            float sky = reach*smoothstep(.0,1.58,level)*(1.-smoothstep(2.5,3.2,level));
            vec2 uv = world.zy;
            // Below the landing the leak and abrasion mask already
            // supplies the damaged paint. Sample the mineral coat only above it.
            if (world.y > 3.4) {
                vec3 powder = texture(weather,uv*2.85+.066*grit.gb).rgb;
                float edge = 1.-smoothstep(.0,.42,abs(level-1.15+.32*(age.b-.5)));
                float patch = .42*age.g+.28*grit.r+.30*powder.b+.15*edge;
                float flake = smoothstep(.639,.675,patch);
                float lip = smoothstep(.615,.642,patch)*(1.-flake);
                float core = smoothstep(.715,.763,patch);
                paint = mix(paint,vec3(.39,.335,.262)*(.58+powder.g),flake);
                paint *= 1.+.42*lip-.66*core;
                gloss = mix(gloss,.92,flake);
                normal_weight += .48*lip+.34*core;
                ao *= 1.-.43*core;
                vec2 patch_uv = uv * vec2(.63,.88) + .19*grit.br + .04*powder.rg;
                vec3 salt = texture(weather,patch_uv + world.x*.37).rgb;
                vec3 chips = texture(weather,uv*6.3 + salt.gb*.081).rgb;
                float seam = smoothstep(.02,.24,level)*smoothstep(2.94,3.45,-world.z);
                // The green weather channel holds long vertical runs. Use
                // the isotropic red channel for breaks across those runs.
                float bed = texture(weather,uv*.207+world.x*.41).r;
                float pores = texture(weather,uv*1.43+.027*salt.rb).r;
                // Water follows the rear window reveal and one ceiling joint.
                // Short runs widen where they meet porous patches. Leave a
                // dry span between the joint and the far side of the stair.
                stair_plaster = true;
                float vertical = smoothstep(.82,2.96,level+.52*(bed-.46));
                float drift = .54*(bed-.46)+.21*(salt.r-.46);
                float joint = abs(depth-(world.x < -23. ? 3.62 : 2.67)+drift);
                float run = 1.-smoothstep(.08,.43+.68*vertical,joint);
                float jamb = 1.-smoothstep(.18,1.46,depth+drift);
                float source = max(max(jamb,run*vertical),.74*smoothstep(2.49,3.07,level+drift));
                float field = smoothstep(.09,.68,source+.78*(bed-.46));
                float moisture = .42*salt.r+.31*bed+.27*pores;
                float wet = smoothstep(.413,.556,moisture)*seam*(.15+.85*field);
                float contour = moisture+.11*(chips.b-.48)+.073*(powder.r-.46);
                float ridge = 1.-smoothstep(.003,.034,abs(contour-.522));
                float crust = ridge*smoothstep(.32,.56,pores)*seam*(.21+.79*field);
                float shade = smoothstep(2.23,3.13,level+.24*(bed-.46))*seam;
                float upper = smoothstep(1.17,1.39,level+.12*(salt.r-.46))*seam;
                float pit = smoothstep(.526,.585,contour)*(.18+.82*field);
                float grain = smoothstep(.30,.62,.69*pores+.31*powder.r);
                float aggregate = texture(weather,uv*3.47+.026*powder.rb).r;
                float grit_light = smoothstep(.30,.61,aggregate);
                // Exposed aggregate is independent of the leak mask. Rotate
                // its coordinates so the pattern does not follow runoff.
                vec2 stone_uv = mat2(vec2(.8,.6),vec2(-.6,.8))*uv*1.09
                              + .036*salt.rb + world.x*.17;
                float stone = texture(weather,stone_uv).r;
                float binder = texture(weather,stone_uv,2.4).r;
                float fragments = smoothstep(-.098,.101,stone-binder+.16*(aggregate-.46));
                float exposure = smoothstep(.27,.65,bed+.29*(pores-.46));
                float relief_mask = upper*(.59+.41*exposure);
                float facet = (fragments-.5)*relief_mask;
                paint *= (1.-.49*shade)*(1.-.59*wet);
                paint *= mix(vec3(1.),vec3(.54,.63,.71)*(.69+.37*grain+.39*(grit_light-.5)),upper);
                paint *= 1.-.61*pit*upper;
                paint = mix(paint,vec3(.34,.32,.279)*(.46+chips.r),.67*crust);
                // Suppress subpixel facets at distance. Preserve the large
                // moisture pattern when the small grains disappear.
                float resolve = 1.-smoothstep(.009,.029,max(length(dFdx(uv)),length(dFdy(uv))));
                // Spalling spreads sideways below the leaking joint. Larger
                // islands bridge the run. Smaller losses expose the backing.
                vec2 span = vec2(depth-(world.x < -23. ? 3.62 : 2.67),level-1.96);
                span.y += .13*span.x + .26*(bed-.46);
                vec2 offset = span + vec2(.42*(salt.r-.46),.28*(pores-.46));
                float slab = max(abs(offset.x)*.79,abs(offset.y)*2.38);
                float tail = length((offset-vec2(1.05,-.32))*vec2(1.39,4.76));
                float loss = 1.-min(slab,tail)+1.31*(bed-.46)+.64*(pores-.46)
                             +.31*(chips.r-.46)+.16*(stone-binder);
                float breach = smoothstep(.18,.27,loss)*upper;
                float rim = smoothstep(.04,.16,loss)*(1.-smoothstep(.16,.26,loss))*upper;
                float pocket = smoothstep(.48,.68,loss+.72*(aggregate-.46))*breach;
                // Sheltered paint retains a smoother finish.
                facet *= resolve*(.64+.36*smoothstep(.32,.57,bed+.22*field));
                paint *= 1.+1.04*facet;
                gloss = mix(mix(gloss+.26*facet,.44,wet),.96,crust);
                normal_weight += .37*wet+.46*crust+.42*pit*upper;
                // Do not carry occlusion from the missing top coat into the base.
                ao *= 1.-(.24*wet+.22*pit*upper)*(1.-breach);
                // Height in metres, filtered with the material mip chain.
                coat_height = upper*(.0036*crust-.0054*pit+.0024*(grit_light-.5))+.0042*facet;
                // Dry lime collects on exposed ridges. The deeper cavities keep
                // their cool grey colour. Carry grain through the colour mix.
                float lime = smoothstep(.26,.68,pores+.27*(bed-.46)+.19*rim);
                vec3 mortar = mix(vec3(.255,.234,.207),vec3(.49,.34,.202),
                                  lime*(1.-.81*pocket));
                mortar *= (.57+.61*chips.r+.27*grit_light)*(1.+1.1*facet);
                paint = mix(paint,mortar,breach);
                paint *= (1.+.62*rim)*(1.-.33*pocket);
                gloss = mix(gloss,.86-.22*wet+.14*facet,breach);
                ao *= 1.-.23*pocket-.055*breach;
                coat_height += .003*rim-.009*breach-.005*pocket;
                // Broad sky return between the sill and lintel. Leave the
                // upper corner dark and vary the response across wet plaster.
                float aperture = smoothstep(.64,1.72,level+.29*(depth-1.))
                               *(1.-smoothstep(2.19,2.98,level+.13*depth));
                // Local diffuse return from the sunlit landing.
                float fill = breach*aperture*reach*(1.-.87*pocket)*(.36+.64*lime);
                EMISSION += paint*ao*vec3(.24,.104,.028)*fill;
                EMISSION += paint*ao*vec3(.038,.235,.61)*aperture*reach
                          *seam*(.48+.64*salt.b+.48*crust);
            }
            EMISSION += paint*ao*(vec3(.009,.014,.021)+vec3(.16,.265,.395)*sky*reach)
                      * smoothstep(.02,.37,level)*smoothstep(2.9,3.6,-world.z);
        }
        // The brass-coloured oxide remains at the sides of the metal nosing.
        // Use the tread index to break the alignment of the polished paths.
        if (lateral < 1.45 && world.z > -9.01 && world.y > .0 && world.y < 3.43
                && abs(world.y-rise)<.20 && (family == 6 || family == 7)) {
            float step_id = floor((world.y+.007)/.17);
            float lane = abs(world.x+23.+.16*sin(step_id*1.76));
            float traffic = 1.-smoothstep(.15,.98,lane+.39*(grit.b-.5));
            vec3 grain = texture(weather,world.xz*vec2(2.7,7.2)+step_id*.187).rgb;
            float stain = smoothstep(.33,.69,.54*grain.g+.46*grit.b);
            if (family == 6) {
                float oxide = smoothstep(.32,.68,stain+.36*(1.-traffic)-.39*traffic);
                paint *= mix(vec3(.64,.68,.72),vec3(.39,.22,.105),oxide);
                gloss = mix(.59,.93,oxide)-.17*traffic;
                metal_amount *= .64-.51*oxide;
            } else {
                float corner = 1.-smoothstep(.0,.082,.30-mod(-world.z,.30));
                float wear = traffic*stain;
                ao *= 1.-.55*corner*axis.y;
                paint *= 1.-.39*stain*(1.-traffic)-.36*corner*axis.y;
                gloss = mix(.79,.36,wear);
                // Dust and tracked water collect beside the stair stringers.
                // Vary the width of the dirty edge with each tread.
                if (axis.y>.96) {
                    vec3 soil = texture(weather,world.xz*vec2(1.08,2.66)+step_id*.131).rgb;
                    float border = smoothstep(.79,1.39,lateral+.23*(soil.b-.5));
                    float dirt = smoothstep(.36,.71,.32*grain.r+.35*soil.b+.33*soil.g);
                    float pocket = max(corner,border);
                    float silt = pocket*(.33+.67*dirt);
                    float damp = smoothstep(.47,.77,.52*soil.r+.48*grain.b)*(.24+.76*traffic);
                    paint *= mix(vec3(1.),vec3(.46,.34,.24),silt);
                    paint *= 1.-.39*damp;
                    gloss = mix(gloss,.28,damp);
                    gloss = mix(gloss,.92,silt);
                    normal_weight += .45*silt;
                    ao *= 1.-.49*border;
                }
                EMISSION += vec3(.42,.73,1.04)*paint*ao*reach*(.21+.79*axis.y);
            }
        }
    }
    ALBEDO = clamp(paint*day_scale,vec3(.003),vec3(.96));
    ROUGHNESS = clamp(gloss,.048,.99);
    METALLIC = clamp(metal_amount+0.027*orm.b,0.,1.);
    AO = clamp(ao,0.16,1.0);
    AO_LIGHT_AFFECT = .19;
    vec3 detail_normal = texture(normal_map,p).rgb;
    if (family >= 3 && family <= 5) {
        vec2 fine=texture(normal_map,p*5.17 + age.r*.05).xy-.5;
        detail_normal.xy += fine*.34*(1.-smoothstep(2.,7.,length(VERTEX)));
    }
    if (stair_plaster || (family == 4 && axis.z > .95 && abs(world.z - 10.8815) < .01)) {
        // Screen derivatives yield a view-space slope in metres per metre.
        vec3 dx_view = dFdx(VERTEX);
        vec3 dy_view = dFdy(VERTEX);
        vec3 dir_x = cross(dy_view,NORMAL);
        vec3 dir_y = cross(NORMAL,dx_view);
        float area = dot(dx_view,dir_x);
        vec3 slope_view = (dir_x*dFdx(coat_height)+dir_y*dFdy(coat_height))
                         * sign(area)/max(abs(area),.0000001);
        vec3 tilt = slope_view/max(1.,length(slope_view)*1.7);
        NORMAL = normalize(NORMAL - tilt);
        // The open door returns light from the side. A raised paint edge
        // catches the sky on one face and shades the exposed mineral below.
        vec3 tilt_world = mat3(INV_VIEW_MATRIX) * tilt;
        float side = mod(world.x-2.,14.) < 7. ? 1. : -1.;
        float rake = -dot(tilt_world.xy, vec2(.74*side,.65));
        // On the upper stair, grazing light arrives from the north ribbon.
        if (stair_plaster) {
            rake = dot(tilt_world.zy,vec2(.91,-.36));
        }
        EMISSION *= 1.+clamp(1.24*rake,-.63,.76);
    }
    NORMAL_MAP = detail_normal;
    // Suppress broad sky reflections on porous interior finishes.
    SPECULAR = family == 7 ? .29 : ((family >= 3 && family <= 5) ? .26 : .50);
    SPECULAR=mix(SPECULAR,.57,coat);
    NORMAL_MAP_DEPTH = normal_weight;
}
