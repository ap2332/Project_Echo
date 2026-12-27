shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D leaves : source_color, filter_linear_mipmap, repeat_disable;
varying float height;
varying vec3 crown;
varying flat float batch;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    height=p.y;
    crown=p;
    batch=fract(dot(MODEL_MATRIX[3].xz,vec2(.143,.517)));
    VERTEX.x += sin(p.z*.57+p.x*.419+p.y*.58+TIME*.718)*.032;
}
void fragment(){
    vec4 c=texture(leaves,UV);
    ALBEDO=c.rgb*vec3(.64,.784,.83)*clamp(.62+height*.046,.63,1.21);
    // Broad groups of leaves alternate between sky fill and sun-facing tips.
    float phase=batch*6.28+crown.z*.61;
    float tuft=.48+.28*sin(crown.x*1.52+phase+sin(crown.y*2.8))*sin(crown.y*1.89-crown.z)
              +.19*sin(crown.y*3.43+phase+sin(crown.x*2.48))+.14*(c.g-.32);
    float tip=smoothstep(.22,.86,tuft*.62+height*.032+batch*.14);
    ALBEDO*=mix(vec3(.40,.55,.62),vec3(1.24,1.16,.89),tip);
    ALBEDO*=mix(vec3(.84,.94,1.),vec3(1.1,1.,.81),batch);
    vec3 up=(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz;
    NORMAL=normalize(mix(NORMAL,up,.52+.23*tip));
    ROUGHNESS=.88;
    SPECULAR=.16;
    ALPHA=c.a;
    ALPHA_SCISSOR_THRESHOLD=.393;
}
