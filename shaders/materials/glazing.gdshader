shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_schlick_ggx;
uniform sampler2D residue : repeat_enable, filter_linear_mipmap;
uniform bool roof = false;
varying vec3 world;

void vertex() {
    world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment(){
    // Separate drain paths for the clerestory and each strip of roof glass.
    vec2 grid = vec2((world.z+19.)/1.2, (world.y-6.52)/.92);
    if (roof) {
        grid = vec2(world.x*.5, world.z < -8. ? (world.z+13.73)/2.6 :
                    (world.z < 4. ? (world.z+3.45)/2.72+1. : (world.z-6.89)/2.13+2.));
    }
    vec2 cell = floor(grid);
    float batch = fract(dot(cell,vec2(.731,.421))+.311*cell.x*cell.y+step(23.,world.x)*.28);
    vec2 local = fract(grid);
    vec2 uv = grid+batch*vec2(3.17,1.49);
    vec3 v = texture(residue,uv*vec2(.62,.44)).rgb;
    float drip = texture(residue,uv*vec2(2.4,.145)+v.r*.04).g;
    float sill = 1.-smoothstep(.01,.09+.22*v.r,min(local.y,min(local.x,1.-local.x)));
    float streak = clamp(.24*v.g+.46*batch+.38*sill+.43*smoothstep(.42,.83,drip),0.,1.);
    float edge = pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.7);
    ALBEDO=mix(vec3(.061,.115,.166),vec3(.36,.295,.20),streak);
    ROUGHNESS=.09+.54*streak;
    METALLIC=.06;
    SPECULAR=.64;
    ALPHA=clamp((roof?.11:.045)+streak*.48+.56*edge,.033,.86);
}
