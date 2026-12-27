shader_type spatial;
render_mode cull_disabled;
uniform sampler2D ink : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D weather : filter_linear_mipmap, repeat_enable;
uniform float glow = 0.0;
uniform float distress = 0.0;
varying vec3 w;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
    vec4 texel=texture(ink,UV);
    vec3 aged=texture(weather,vec2(w.x+w.z*.63,w.y-w.z)*.357).rgb;
    ALBEDO=texel.rgb*(.79+.21*aged.r);
    ROUGHNESS=.57;
    EMISSION=texel.rgb*glow;
    ALPHA=texel.a*(1.-distress*smoothstep(.48,.74,aged.b*.57+aged.r*.43));
    ALPHA_SCISSOR_THRESHOLD=.51;
}
