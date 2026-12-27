shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, filter_linear, repeat_disable;
uniform float distortion=.55;
uniform float vignette=.4;
uniform float aberration=.3;
uniform float grain=.30;
uniform float blur=.55;
uniform vec2 sweep=vec2(0.0);
void fragment(){
 vec2 p=SCREEN_UV*2.-1.;
 float r=dot(p,p);
 float rim=smoothstep(.24,1.85,r);
 vec2 u=.5+.5*p*(1.+distortion*(.212*r+.019*r*r-.50));
 vec2 offset=SCREEN_PIXEL_SIZE*p*r*aberration*2.1;
 vec2 falloff=SCREEN_PIXEL_SIZE*(rim*distortion*3.2);
 vec2 trail=sweep*blur;
 vec3 c=vec3(texture(frame,u+offset).r,texture(frame,u).g,texture(frame,u-offset).b);
 // Symmetric shutter samples with radial loss of resolution.
 vec2 a=trail+falloff;
 vec2 b=.5*trail+vec2(falloff.x,-falloff.y);
 c=.36*c+.16*(texture(frame,u+a).rgb+texture(frame,u-a).rgb+
              texture(frame,u+b).rgb+texture(frame,u-b).rgb);
 float n=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))+fract(TIME*19.319)));
 float y=dot(c,vec3(.299,.587,.114));
 c=c*(1.-vignette*.46*r)+grain*(n-.5)*(.110-.09*y)*vec3(1.,.93,1.06);
 COLOR=vec4(c,1.);
}
