shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform sampler2D leaves : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 leaf_light;
varying float exposure_to_sky;
varying flat float gaps;

void vertex(){
    // Vary the crown above the branches. The trunk and its base stay fixed.
    vec3 origin = MODEL_MATRIX[3].xyz;
    vec3 seed = fract(vec3(.173,.572,.346)*origin.x+vec3(.325,.253,.691)*origin.z);
    float top = smoothstep(3.2,11.6,VERTEX.y);
    // Differentiate the windward and sheltered sides of each tree.
    float side = dot(VERTEX.xz,vec2(cos(seed.z*6.28),sin(seed.z*6.28)));
    float reach = smoothstep(-3.,3.,side);
    // A low branch bends under its own weight. Keep the crown centre anchored.
    float limb = smoothstep(.45,3.3,length(VERTEX.xz));
    float skirt = limb*(1.-smoothstep(5.4,10.,VERTEX.y));
    float drop = smoothstep(.22,.81,seed.z);
    VERTEX.y -= skirt*mix(-.76,1.13+1.22*reach,drop);
    VERTEX.xz *= 1.+.085*skirt*drop;
    VERTEX.y += top*(reach-.5)*(seed.x*3.1-1.1);
    VERTEX.xz *= 1.+top*(reach-.5)*.39;
    VERTEX.xz *= mix(vec2(1.),vec2(.79,.86)+.44*seed.xy,top);
    VERTEX.xz += top*(seed.yz-.5)*1.9;
    VERTEX.y += top*(seed.x-.5)*1.66;
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float patch=.5+.5*sin(p.x*1.07+p.z*.73+seed.z*6.28)*sin(p.y*1.51-p.z*.96);
    exposure_to_sky=clamp(.056*p.y+.51*patch-.18,.02,1.);
    leaf_light=mix(vec3(.27,.66,1.35),vec3(1.72,1.29,.55),exposure_to_sky);
    leaf_light*=mix(vec3(.38,.83,.94),vec3(1.18,.77,.39),seed.y);
    // Vary sky and sun tint across each crown. Open gaps in drooping trees.
    leaf_light *= mix(vec3(.69,.89,1.28),vec3(1.28,1.03,.62),smoothstep(.21,.78,patch));
    gaps=mix(.18,.38,seed.z)+.09*drop;
    VERTEX.x += sin(p.z*.57+p.x*.419+p.y*.58+TIME*.718)*.032;
}

void fragment(){
    // Retain fine breaks in the silhouette at the edge of the yard.
    vec4 c=texture(leaves,UV,-.65);
    // Dark veins catch less sky. Exposed tips have a narrower specular lobe.
    float tip=clamp(exposure_to_sky+.62*(c.g-.21),0.,1.);
    ALBEDO=c.rgb*leaf_light*(.58+.98*tip);
    // Thin leaf edges transmit warmer light, shaded clusters get diffuse sky.
    float thin=smoothstep(.15,.62,c.g+.38*tip-.22*c.a);
    ALBEDO*=mix(vec3(.66,.88,1.23),vec3(1.19,1.06,.77),thin);
    EMISSION=c.rgb*mix(vec3(.018,.032,.11),vec3(.32,.106,.015),smoothstep(.39,.83,tip))*(.41+tip);
    vec3 up=VIEW_MATRIX[1].xyz;
    NORMAL=normalize(mix(NORMAL,up,.48+.33*tip));
    ROUGHNESS=.90-.31*tip;
    SPECULAR=.13+.14*tip;
    ALPHA=c.a;
    ALPHA_SCISSOR_THRESHOLD=gaps;
}
