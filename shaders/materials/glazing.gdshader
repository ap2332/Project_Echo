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
    // The four stair lights face north. Use the horizontal pane coordinate
    // instead of the constant depth of the facade. The transom is at 5.67 m.
    if (!roof && abs(world.z+11.) < .04 && abs(world.x+23.) < 2.2
            && world.y > 4.07 && world.y < 6.13) {
        float v = world.y < 5.67 ? (world.y-4.08)/1.59 : 1.+(world.y-5.67)/.45;
        vec3 pane = vec3(world.x,6.52+.92*v,1.2*(world.x+25.2)/1.1-19.);
        streak = glass_soil(residue,pane,false,0.);
        // Diffuse backlight in the dirt film falls away below the skyline.
        vec3 sight = normalize(world-CAMERA_POSITION_WORLD);
        float sky = smoothstep(-.025,.25,sight.y)*smoothstep(.10,.55,-sight.z);
        EMISSION = vec3(.84,.94,1.)*sky*(.93+1.54*streak);
    }
    float edge = pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.7);
    ALBEDO=mix(vec3(.061,.115,.166),vec3(.36,.295,.20),streak);
    ROUGHNESS=.09+.54*streak;
    METALLIC=.06;
    SPECULAR=.64;
    ALPHA=clamp((roof?.11:.045)+streak*.48+.56*edge,.033,.86);
}
