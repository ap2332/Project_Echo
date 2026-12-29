shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;
uniform sampler2D stone : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 pos;

void vertex() {
    pos = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment() {
    vec2 q = pos.zy*vec2(1.,-1.);
    vec3 grains = texture(weather,q*3.13).rgb;
    vec3 cement = texture(stone,q*.82).rgb;
    float edge = step(1.5,UV.x);
    float underside = step(2.5,UV.x);
    vec3 n = mat3(INV_VIEW_MATRIX)*NORMAL;
    float rake = max(dot(n,vec3(-.39,.28,-.87)),0.);
    float fleck = smoothstep(.28,.67,grains.r+.23*(grains.b-.5));
    vec3 primer = vec3(.125,.167,.196)*(.61+.71*fleck);
    vec3 colour = mix(primer,vec3(.32,.263,.18),edge)*(.45+cement);
    float shade = (.76+.24*smoothstep(.0,.008,UV.y))*(1.-.37*underside);
    ALBEDO = colour*shade;
    AO = shade;
    ROUGHNESS = .91-.16*fleck;
    SPECULAR = .19;
    EMISSION = colour*shade*vec3(.28,.42,.59)*(.43+1.05*rake);
}
