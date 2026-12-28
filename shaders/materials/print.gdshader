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
    // Ground stencils pass under the same tyres that polish the asphalt.
    if (distress > .9 && abs(w.y+.108)<.001) {
        vec3 grain=texture(weather,w.xz*vec2(2.19,1.78)).rgb;
        vec3 grit=texture(weather,w.xz*.479).rgb;
        float along=w.z-11.;
        float x=w.x-(w.x<16.?9.:23.)+.0091*along*along;
        float track=1.-smoothstep(.10,.42,abs(abs(x)-.91));
        float rubbed=track*(.46+.54*grit.b);
        float wear=.34*grain.b+.33*grit.r+.21*aged.b+.12*grain.g+.10*rubbed;
        float chips=smoothstep(.51,.63,wear);
        ALPHA*=1.-chips;
        ALBEDO*=vec3(.94,.945,.96)*(.89+.22*grain.r-.22*rubbed-.21*chips);
        ROUGHNESS=.64-.28*rubbed+.12*grain.b;
    }
    ALPHA_SCISSOR_THRESHOLD=.51;
}
