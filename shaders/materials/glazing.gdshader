shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_schlick_ggx;
uniform sampler2D residue : repeat_enable, filter_linear_mipmap;
uniform bool roof = false;
varying vec3 world;

#include "glass_soil.gdshaderinc"

void vertex() {
    world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment(){
    float streak = glass_soil(residue,world,roof,0.);
    float edge = pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.7);
    ALBEDO=mix(vec3(.061,.115,.166),vec3(.36,.295,.20),streak);
    ROUGHNESS=.09+.54*streak;
    METALLIC=.06;
    SPECULAR=.64;
    ALPHA=clamp((roof?.11:.045)+streak*.48+.56*edge,.033,.86);
}
