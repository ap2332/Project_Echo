shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float distortion=.55;
uniform float vignette=.4;
uniform float aberration=.3;
uniform float grain=.30;
uniform float blur=.55;
uniform float spin=0.;
uniform vec2 sweep=vec2(0.0);

void fragment(){
    vec2 p=SCREEN_UV*2.-1.;
    float r=dot(p,p);
    // A circular housing on a rectangular sensor. Preserve centre resolution.
    float radius=length(p*vec2(1.0,.64));
    float rim=smoothstep(.62,1.12,radius);
    vec2 u=.5+.5*p*(1.+distortion*(.201*r+.023*r*r-.494));
    float lod=clamp(1.18*rim*rim*distortion*1.72+log2(float(textureSize(frame,0).x)/1920.)*rim,0.,4.);
    vec2 offset=p*vec2(.0085,.012)*rim*aberration;
    float aspect=SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x;
    vec2 trail=(sweep+spin*vec2(-p.y/aspect,p.x*aspect))*blur;
    vec3 c=vec3(textureLod(frame,u+offset,lod).r,textureLod(frame,u,lod).g,textureLod(frame,u-offset,lod).b);
    if(dot(trail,trail)>0.00000001){
        c=.36*c+.16*(textureLod(frame,u+trail,lod).rgb+textureLod(frame,u-trail,lod).rgb+
            textureLod(frame,u+.5*trail,lod).rgb+textureLod(frame,u-.5*trail,lod).rgb);
    }
    // Veiling glare picks up only bright surroundings, with a warmer rim.
    vec3 halo=textureLod(frame,u,4.2).rgb;
    float y=dot(c,vec3(.299,.587,.114));
    float bright=smoothstep(.54,.96,dot(halo,vec3(.299,.587,.114)));
    // Scatter into darker neighbours. The core already contains the source.
    float spill=bright*(1.-smoothstep(.39,.88,y));
    c+=halo*spill*(.065+.14*rim)*vec3(1.12,.98,.87);
    c*=mix(vec3(.96,.991,1.048),vec3(1.018,1.,.978),smoothstep(.13,.76,y));
    // Short optical roll-off through the midtones. Preserve backlit highlights.
    c*=mix(vec3(.81,.80,.795),vec3(1.03,1.018,1.),smoothstep(.25,.79,y));
    // Keep RGB ratios through the shoulder. Do not clip channels separately.
    float peak=max(max(c.r,c.g),c.b);
    float excess=max(peak-.88,0.);
    c*=(peak-excess+excess/(1.+excess*1.25))/max(peak,.0001);
    // Leave room for small, bright cloud openings and their specular images.
    c*=1.+.063*smoothstep(.885,1.01,peak);
    float shade=.31*r+.92*smoothstep(.865,1.19,radius)+.75*smoothstep(1.03,1.18,radius);
    c*=max(.022,1.-vignette*shade);
    float n=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))+fract(TIME*19.319)));
    c+=grain*(n-.5)*(.116-.061*y)*vec3(1.,.93,1.06);
    COLOR=vec4(c,1.);
}
