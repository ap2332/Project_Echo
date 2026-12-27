shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D leaves : source_color, filter_linear_mipmap, repeat_disable;
varying float height;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    height=p.y;
    VERTEX.x += sin(p.z*.57+p.x*.419+p.y*.58+TIME*.718)*.032;
}
void fragment(){
    vec4 c=texture(leaves,UV);
    ALBEDO=c.rgb*vec3(.64,.784,.83)*clamp(.62+height*.046,.63,1.21);
    NORMAL=normalize(mix(NORMAL,VIEW_MATRIX[1].xyz,.62));
    ROUGHNESS=.88;
    SPECULAR=.16;
    ALPHA=c.a;
    ALPHA_SCISSOR_THRESHOLD=.393;
}
