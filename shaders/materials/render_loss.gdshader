shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D mineral : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;
varying vec3 pos;

void vertex() {
    pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment() {
    vec2 q = vec2(pos.z,-pos.y);
    vec3 grit = texture(weather,q*3.13).rgb;
    vec3 stone = texture(mineral,q*.82).rgb;
    float depth = UV.x+.22*(grit.r-.5);
    float edge = UV.y;
    vec3 face = normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
    if (dot(face,NORMAL)<0.) face = -face;
    NORMAL = normalize(mix(NORMAL,face,.86));
    float rake = dot((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz,vec3(0.,.42,-.91));
    float shadow = smoothstep(.05,.28,depth)*(1.-smoothstep(.28,.53,depth));
    float bare = smoothstep(.10,.24,depth);
    vec3 primer = mix(vec3(.19,.28,.29),vec3(.55,.51,.43),smoothstep(1.10,1.14,mod(pos.y,3.4)));
    // Only dry, newly broken sections still show bright primer. The old
    // paint absorbs runoff from above and darkens under the enamel band.
    vec3 runoff = texture(weather,q*vec2(.94,.53)+.11*grit.gb).rgb;
    float dry = smoothstep(.32,.67,.57*runoff.b+.29*runoff.r+.14*grit.g);
    float fresh = edge*dry*smoothstep(-.18,.54,rake+.33*grit.r);
    vec3 worn = primer*mix(vec3(.24,.28,.31),vec3(.60,.63,.67),dry);
    vec3 plaster = mix(worn,vec3(.53,.46,.35),fresh);
    vec3 cement = (vec3(.064,.055,.044)+stone*vec3(.87,.83,.79))*(.65+grit.g);
    cement *= mix(vec3(.85,.92,.99),vec3(1.32,1.24,1.10),runoff.r);
    vec3 color = mix(plaster,cement,bare)*(.70+.59*grit.b);
    if (depth < -.095) discard;
    AO = 1.-.37*shadow;
    ALBEDO = color*AO;
    ROUGHNESS = mix(.55+.27*dry,.94,bare);
    SPECULAR = .23;
    float sky = 1./(1.+.32*(pos.z+11.)*(pos.z+11.));
    EMISSION = color*vec3(.34,.43,.51)*(.48+.65*sky)*AO*clamp(1.+.88*rake,.22,1.62);
}
