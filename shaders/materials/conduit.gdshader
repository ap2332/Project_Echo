shader_type spatial;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap;

void fragment() {
    vec3 grain = texture(wear,UV*1.85).rgb;
    float rust = smoothstep(.52,.74,.63*grain.b+.37*texture(wear,UV*.44).r);
    float metal = smoothstep(.07,.24,COLOR.r);
    vec3 coat = mix(COLOR.rgb,vec3(.20,.072,.028),rust*metal)*(.56+.68*grain.g);
    vec3 n = mat3(INV_VIEW_MATRIX)*NORMAL;
    float sky = clamp(.36+.64*n.y-.21*n.z,0.,1.);
    ALBEDO = coat;
    METALLIC = metal*.42*(1.-rust);
    ROUGHNESS = mix(.86,.34,metal*(1.-rust));
    EMISSION = coat*(vec3(.112,.20,.30)*sky+vec3(.053,.034,.018)*max(-n.y,0.));
}
