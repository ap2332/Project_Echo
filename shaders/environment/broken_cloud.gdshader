shader_type sky;

uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D cloud_field : filter_linear_mipmap, repeat_enable;

void sky() {
    // Keep the old panorama orientation. The opening and its reflection use world directions.
    vec3 dir = EYEDIR;
    vec3 base = texture(panorama, SKY_COORDS - vec2(1.28 / TAU, 0.0)).rgb;
    vec2 layer = dir.xz / (max(dir.y, 0.0) + .32);
    vec2 uv = layer * vec2(.121,.179) + vec2(.245,.447);
    float bank = textureLod(cloud_field, uv, 2.8).r;
    float ribbon = textureLod(cloud_field, uv * 2.78 + .23, 3.2).r;
    float gap = smoothstep(.26,.69,bank*.76 + ribbon*.24);
    // Thick blue-grey cloud towards the horizon. Sunlight reaches only thin patches.
    vec3 cover = mix(vec3(.245,.34,.465),vec3(1.03,1.08,1.15),gap);
    float angle = max(0.,dot(dir,normalize(vec3(.43,.425,.86))));
    float shaft = pow(angle,15.) * smoothstep(.385,.66,.75*bank+.25*ribbon);
    vec3 radiance = base * cover + vec3(1.,.87,.66)*shaft*(4.0 + shaft*16.);
    COLOR = mix(base,radiance,smoothstep(-.04,.115,dir.y));
}
