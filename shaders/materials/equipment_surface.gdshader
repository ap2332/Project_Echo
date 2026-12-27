shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;

// The Blender builder stores short-range ambient visibility in R and curvature in G.
// Material UVs are metres. Printed surfaces instead have explicit atlas coordinates.
uniform vec4 pigment : source_color;
uniform sampler2D colour_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float density = 2.0;
uniform float metal_base = 0.0;
uniform float rough_base = 0.5;
uniform float relief = 0.35;
uniform float fade = 0.0;
uniform float mean_luminance = 0.08;
uniform int finish = 0;
uniform bool woven = false;
instance uniform float sky_fill = 1.0;

void fragment() {
    // Camera-facing surfaces receive less sky under a roof. Keep a narrow
    // highlight on grazing edges and leave the display and reticle emissive.
    float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
    // Cloth scatters more light back toward the lens than the coated housing.
    float fill = mix(woven ? 0.50 : 0.23, 1.0, sky_fill);
    float diffuse = mix(fill, 1.0, 0.62 * rim);
    if (finish == 1 || finish == 2) {
        vec3 badge = texture(colour_map, UV).rgb;
        ALBEDO = badge * diffuse;
        ROUGHNESS = rough_base;
        METALLIC = 0.02;
        if (finish == 2) {
            EMISSION = badge * 0.76;
        }
    } else if (finish == 3) {
        ALBEDO = pigment.rgb;
        EMISSION = pigment.rgb * 2.8;
    } else {
        vec2 tiled = UV * density;
        vec3 surface = texture(arm_map, tiled).rgb;
        vec3 colour = texture(colour_map, tiled).rgb;
        float luma = dot(colour, vec3(0.2126, 0.7152, 0.0722));
        float grain = clamp(luma / mean_luminance, 0.48, 1.8);
        float wear = smoothstep(0.12, 0.72, COLOR.g) * fade * smoothstep(0.49, 1.37, grain);
        vec3 coating = pigment.rgb * mix(1.0, grain, 0.50);
        if (woven) {
            // Resolve the finer yarn only at close range. Use the authored UVs
            // so the fibers stay attached during recoil and inspection.
            vec2 yarn = tiled * vec2(2.7, 3.1);
            float thread = texture(colour_map, yarn).g / mean_luminance;
            coating *= clamp(.83 + .17 * thread, .81, 1.20);
            coating *= mix(1.0, 1.22, rim);
        }
        ALBEDO = mix(coating, vec3(0.24, 0.24, 0.22), wear) * mix(0.55, 1.0, COLOR.r) * diffuse;
        NORMAL_MAP = texture(normal_map, tiled).rgb;
        NORMAL_MAP_DEPTH = relief;
        // Preserve the baked folds. Do not apply the sky mask twice to cloth.
        AO = mix(0.24, 1.0, COLOR.r) * surface.r * (woven ? 1.0 : mix(0.46, 1.0, diffuse));
        SPECULAR = mix(0.18, 0.5, diffuse);
        AO_LIGHT_AFFECT = 0.62;
        ROUGHNESS = clamp(rough_base + 0.38*(surface.g - 0.64) - wear * 0.22, 0.16, 0.98);
        METALLIC = mix(metal_base, 0.74, wear);
    }
}
