shader_type spatial;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap;

void fragment() {
    vec3 grain = texture(wear,UV*1.85).rgb;
    vec3 stains = texture(wear,UV*vec2(.55,.31)).rgb;
    // Water collects under the two old fittings. The west cover is newer.
    float joint = min(abs(UV2.x+25.22),abs(UV2.x+20.98));
    float drip = (1.-smoothstep(.035,.24,joint))*(1.-smoothstep(2.22,2.65,UV2.y));
    float age = .53*grain.b+.47*stains.r+.12*drip+.08*stains.g;
    // The diffuser uses a dedicated vertex tint in the shared mesh.
    if (COLOR.r > .9) {
        float rib = .87+.13*cos(UV.y*158.);
        EMISSION = vec3(5.6,3.22,1.28)*rib*(.72+.46*grain.r);
        ALBEDO = vec3(.75,.58,.32);
        ROUGHNESS = .37;
    } else {
        float metal = smoothstep(.05,.09,COLOR.r);
        float rust = smoothstep(.48,.64,age)*metal;
        float intact = metal-rust;
        vec3 coat = mix(COLOR.rgb,vec3(.104,.038,.014),rust)*(.38+.36*grain.g);
        vec3 n = mat3(INV_VIEW_MATRIX)*NORMAL;
        float sky = clamp(.36+.64*n.y-.21*n.z,0.,1.);
        float shelter = smoothstep(1.25,2.90,abs(UV2.x+23.));
        float occlusion = (1.-.48*shelter)*(1.-.32*drip);
        // The lightmap excludes the fittings. Approximate diffuse return from
        // the painted piers and floor on shaded metal. Leave the cable dark.
        float pier = smoothstep(1.42,1.91,abs(UV2.x+23.));
        float side = clamp(.45-.38*n.z+.17*n.y,0.,1.);
        float bounce = pier*metal*(.32+.68*side);
        occlusion = mix(occlusion,sqrt(occlusion),bounce);
        ALBEDO = coat*occlusion;
        AO = occlusion;
        METALLIC = intact*.29;
        ROUGHNESS = mix(.92,.61-.25*stains.g,intact);
        SPECULAR = .21+.19*intact;
        EMISSION = coat*occlusion*(vec3(.112,.20,.30)*sky+vec3(.053,.034,.018)*max(-n.y,0.));
        vec3 return_color = mix(vec3(.18,.126,.078),vec3(.084,.156,.21),sky);
        EMISSION += return_color*coat*bounce*(1.-.32*rust);
    }
}
