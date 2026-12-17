shader_type spatial;

uniform vec4 base_tint : source_color = vec4(0.57, 0.60, 0.66, 1.0);
uniform sampler2D wear_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float wear_strength : hint_range(0.0, 1.0) = 0.35;
uniform float uv_scale : hint_range(0.5, 16.0) = 3.0;
uniform float roughness_base : hint_range(0.1, 1.0) = 0.52;
uniform float metallic_base : hint_range(0.0, 1.0) = 0.04;

void fragment() {
	vec3 detail = texture(wear_tex, UV * uv_scale).rgb;
	float grain = (detail.r - 0.58) * wear_strength;
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	vec3 edge_wear = vec3(0.06, 0.05, 0.03) * fresnel;
	ALBEDO = clamp(base_tint.rgb + vec3(grain) + edge_wear, vec3(0.0), vec3(1.0));
	ROUGHNESS = clamp(roughness_base - grain * 0.45, 0.2, 0.95);
	METALLIC = metallic_base;
}
