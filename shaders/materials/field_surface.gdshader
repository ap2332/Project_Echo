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
uniform bool bridge_deck = false;
uniform vec3 to_sun = vec3(0.0);
uniform int family = 0;
varying vec3 world;
varying vec3 axis;

void vertex() {
    world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
    axis = abs(normalize(MODEL_NORMAL_MATRIX * NORMAL));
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
        gloss = mix(gloss,0.067+0.071*age.r,pool);
        gloss = mix(gloss,0.185,oil);
        normal_weight *= 1.0-pool*0.979;
        ao = mix(ao,1.0,pool);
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
    NORMAL_MAP = detail_normal;
    // Suppress broad sky reflections on porous interior finishes.
    SPECULAR = family == 7 ? .29 : ((family >= 3 && family <= 5) ? .26 : .50);
    NORMAL_MAP_DEPTH = normal_weight;
}
