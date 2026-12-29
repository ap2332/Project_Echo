shader_type spatial;
// The south works are beyond the perimeter. Keep fine ribs below pixel contrast.
uniform sampler2D grime : repeat_enable,filter_linear_mipmap;
varying vec3 wall;
void vertex(){
    wall=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    float along=mix(wall.x,wall.z,step(.5,abs((INV_VIEW_MATRIX*vec4(NORMAL,0.)).x)));
    vec2 uv=vec2(along,wall.y);
    vec2 dirt=texture(grime,uv*vec2(.148,.057)).rg;
    float joint=abs(fract(uv.x/2.)-.5);
    float ripple=cos(uv.x*18.84956);
    float drip=smoothstep(.3,.83,dirt.x);
    vec3 paint=mix(vec3(.185,.229,.257),vec3(.44,.324,.204),drip);
    paint*=.84+.19*dirt.y+.092*ripple-.28*smoothstep(.44,.496,joint);
    float bay=floor((uv.x+1.)/2.);
    float pane=fract(sin(bay*71.4)*137.7);
    float strip=1.-smoothstep(.64,.75,abs(uv.y-6.85));
    float glass=strip*(1.-smoothstep(.414,.48,joint))*
        smoothstep(.017,.05,joint)*smoothstep(.022,.085,abs(uv.y-7.08));
    float skylight=smoothstep(.31,.93,pane)*(.33+.67*smoothstep(6.1,7.58,uv.y));
    ALBEDO=mix(paint*(1.-.79*strip),vec3(.04,.081,.124),glass);
    ROUGHNESS=mix(.68+.21*drip,.23+.28*dirt.y,glass);
    SPECULAR=.24+.22*glass;
    EMISSION=glass*mix(vec3(.012,.018,.035),vec3(.54,.63,.73),skylight)
        + (.015+.03*drip)*vec3(1.12,1.,.91);
}
