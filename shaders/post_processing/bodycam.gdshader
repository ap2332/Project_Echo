shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, filter_linear,repeat_disable;
uniform float distortion=.55;
uniform float vignette=.4;
uniform float aberration=.3;
uniform float grain=.35;
void fragment(){
 vec2 p=SCREEN_UV*2.-1.;
 float r=dot(p,p);
 vec2 u=.5+.5*p*(1.+distortion*.161*(r-1.))* (1.-distortion*.143);
 vec2 offset=SCREEN_PIXEL_SIZE*p*r*aberration*1.65;
 vec3 c=vec3(texture(frame,u+offset).r,texture(frame,u).g,texture(frame,u-offset).b);
 float n=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))+fract(TIME*19.319)));
 float y=dot(c,vec3(.299,.587,.114));
 c=c*(1.-vignette*.39*r)+grain*(n-.5)*(.110-.09*y)*vec3(1.,.93,1.06);
 COLOR=vec4(c,1.);
}
