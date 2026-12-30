shader_type spatial;
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;

void fragment() {
    vec3 grit = texture(weather,UV*5.2).rgb;
    vec3 n = mat3(INV_VIEW_MATRIX)*NORMAL;
    float up = max(n.y,0.);
    float cool = smoothstep(23.7,25.1,-UV.x);
    vec3 bounce = mix(vec3(.31,.245,.16),vec3(.21,.285,.37),cool);
    vec3 coat = COLOR.rgb*(.46+.79*grit.r);
    ALBEDO = coat;
    EMISSION = coat*bounce*(.21+.74*up);
    ROUGHNESS = .96-.23*grit.b;
    AO = .36+.64*up;
    SPECULAR = .16;
}
