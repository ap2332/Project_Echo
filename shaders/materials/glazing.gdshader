shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_schlick_ggx;
uniform sampler2D residue : repeat_enable, filter_linear_mipmap;
uniform bool roof = false;

void fragment(){
    vec3 v = texture(residue,UV/vec2(2.9,3.6)).rgb;
    float streak = v.g*0.64+smoothstep(0.52,0.94,v.r)*0.44;
    float edge = pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.7);
    ALBEDO=mix(vec3(0.087,0.128,0.126),vec3(0.385,0.395,0.36),streak);
    ROUGHNESS=.115+.25*streak;
    METALLIC=.06;
    SPECULAR=.64;
    ALPHA=clamp((roof?.17:.086)+streak*.27+.61*edge,.033,.77);
}
