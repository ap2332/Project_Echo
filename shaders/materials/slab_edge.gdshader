shader_type spatial;
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;
uniform sampler2D stone : source_color, repeat_enable, filter_linear_mipmap;

void fragment() {
    vec3 mineral = texture(stone,UV*.73).rgb;
    vec3 pits = texture(weather,UV*3.17).rgb;
    vec3 leaks = texture(weather,UV*vec2(1.46,.36)).rgb;
    // Rail posts sit at 1.5 m intervals. Their oxide washes down in narrow runs.
    float post = abs(mod(UV.x+.75+.023*(pits.g-.5),1.5)-.75);
    float trail = (1.-smoothstep(.008,.087,post))*(.18+.82*leaks.b);
    float wash = smoothstep(.43,.76,leaks.g*.7+pits.r*.3+trail*.16);
    float chip = smoothstep(.48,.65,.38*leaks.r+.28*pits.b+.34*smoothstep(.10,.28,UV.y));
    chip = max(chip,(1.-smoothstep(.009,.026,UV2.x))*smoothstep(.09,.21,UV.y));
    vec3 coat = vec3(.31,.33,.32)*(.62+mineral);
    vec3 grit = vec3(.10,.075,.053)+mineral*.44;
    vec3 base = mix(coat,grit,chip)*(.63+.72*pits.g);
    base *= mix(vec3(1.),vec3(.68,.39,.22),trail);
    // Surviving lime paint borders concentrated areas of coarse aggregate.
    float fault = .48*leaks.r+.23*pits.r+.29*mineral.g+.16*chip;
    float peel = smoothstep(.52,.59,fault);
    float rim = smoothstep(.49,.53,fault)*(1.-peel);
    base *= mix(vec3(1.),vec3(.54,.47,.38),peel)+.32*rim;
    float edge = smoothstep(.216,.295,UV.y);
    float occlusion = 1.-.35*edge-.21*wash;
    ALBEDO = base*occlusion;
    ROUGHNESS = mix(.66,.95,chip)-.23*wash;
    SPECULAR = .24;
    AO = occlusion;
    float reach = 1./(1.+.047*(UV2.y+11.)*(UV2.y+11.));
    vec3 n = mat3(INV_VIEW_MATRIX)*NORMAL;
    float facing = clamp(.56+.44*n.y-.21*n.z,0.,1.);
    EMISSION = vec3(.32,.54,.77)*base*occlusion*reach*facing;
}
