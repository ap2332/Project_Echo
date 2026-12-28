// Keep the visible glazing and its floor projection in the same coordinates.
float glass_soil(sampler2D dirt_map, vec3 pos, bool overhead, float bias) {
    // Separate drain paths for the clerestory and each strip of roof glass.
    vec2 grid = vec2((pos.z+19.)/1.2, (pos.y-6.52)/.92);
    if (overhead) {
        grid = vec2(pos.x*.5, pos.z < -8. ? (pos.z+13.73)/2.6 :
                    (pos.z < 4. ? (pos.z+3.45)/2.72+1. : (pos.z-6.89)/2.13+2.));
    }
    vec2 cell = floor(grid);
    float batch = fract(dot(cell,vec2(.731,.421))+.311*cell.x*cell.y+step(23.,pos.x)*.28);
    vec2 local = fract(grid);
    vec2 uv = grid+batch*vec2(3.17,1.49);
    vec3 v = texture(dirt_map,uv*vec2(.62,.44),bias).rgb;
    float drip = texture(dirt_map,uv*vec2(2.4,.145)+v.r*.04,bias).g;
    float sill = 1.-smoothstep(.01,.09+.22*v.r,min(local.y,min(local.x,1.-local.x)));
    float streak = clamp(.24*v.g+.46*batch+.38*sill+.43*smoothstep(.42,.83,drip),0.,1.);
    return streak;
}
