shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap;
uniform sampler2D fibres : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 pos;

void vertex() {
    pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment() {
    vec3 dust = texture(wear,UV*.86).rgb;
    vec3 grain = texture(fibres,UV*vec2(1.1,2.2)).rgb;
    float scuff = smoothstep(.51,.72,.63*dust.g+.37*grain.g);
    float stain = smoothstep(.43,.74,dust.r+.1*grain.b);
    vec3 tint = pow(COLOR.rgb,vec3(2.2));
    float paper = smoothstep(.16,.28,COLOR.r-COLOR.b);
    float height = mod(pos.y-.133,1.32);
    float occlusion = mix(.56,1.,smoothstep(.14,.41,height));
    vec3 base = tint*(.69+.51*grain.g+.42*dust.b);
    base *= 1.-.48*paper*stain;
    base = mix(base,vec3(.45,.30,.17),scuff*paper*.39);
    ALBEDO = base * (FRONT_FACING ? 1. : .47);
    AO = occlusion;
    AO_LIGHT_AFFECT = .2;
    SPECULAR = .18;
    ROUGHNESS = .72+.21*dust.g;
}
