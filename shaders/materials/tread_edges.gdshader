shader_type spatial;
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;
varying vec3 pos;

void vertex(){
    pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment(){
    float step_id = floor(pos.y/.17+.5);
    float x = pos.x+23.;
    float z = -pos.z-3.-.30*(step_id-1.);
    float y = pos.y-.17*step_id;
    float along = z+min(0.,y);
    vec2 band = vec2(x,along);
    vec3 flake = texture(weather,band*vec2(2.26,6.35)+step_id*.313).rgb;
    vec3 wash = texture(weather,band*vec2(.63,1.15)+step_id*.151).rgb;
    float traffic = 1.-smoothstep(.17,1.25,abs(x+.18*sin(1.76*step_id))+.26*(wash.b-.5));
    float oxide = smoothstep(.42,.73,.43*wash.r+.33*flake.g+.24*wash.b+.16-.26*traffic);
    // Dark abrasive insert, worn through in the traffic lanes.
    float aa = clamp(fwidth(z),.0007,.016);
    float grip = 1.-smoothstep(.009-aa,.009+aa,abs(z-.024));
    grip *= 1.-smoothstep(.55,.84,traffic*.37+wash.b*.41+flake.b*.22);
    float lip = 1.-smoothstep(.002,.010+aa,abs(z));
    vec3 alloy = mix(vec3(.094,.105,.117),vec3(.34,.33,.31),traffic*.71+lip*.25);
    vec3 rust = mix(vec3(.047,.023,.015),vec3(.27,.106,.036),flake.r);
    vec3 base = mix(alloy,rust,oxide);
    base = mix(base,vec3(.024,.029,.032),grip)*(.68+.57*flake.b);
    // Recessed heads along the back of the strip. Fade subpixel details.
    float dist = length(vec2(mod(x+.23,.46)-.23,z-.036));
    float head = (1.-smoothstep(.003,.006,dist))*(1.-smoothstep(.003,.012,length(fwidth(band))));
    ALBEDO = mix(base,vec3(.036,.031,.025),head);
    float film = max(grip,oxide);
    ROUGHNESS = clamp(.53-.24*traffic+.18*(wash.b-.5)+film*.54,.22,.96);
    METALLIC = .75*(1.-film);
    AO = 1.-.45*head;
    float window = 1./(1.+.14*(pos.z+11.)*(pos.z+11.));
    float up = max(0.,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).y);
    EMISSION = ALBEDO*vec3(.40,.62,.82)*window*up*(.36+.64*lip);
}
