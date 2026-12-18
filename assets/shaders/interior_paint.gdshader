shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D plaster_color : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 paint : source_color = vec4(0.82, 0.78, 0.63, 1.0);
varying vec3 world_position;
varying vec3 world_normal;
void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
    vec3 weights = pow(abs(world_normal), vec3(4.0));
    weights /= max(dot(weights, vec3(1.0)), 0.001);
    vec3 detail = texture(plaster_color, world_position.yz * 0.5).rgb * weights.x
        + texture(plaster_color, world_position.xz * 0.5).rgb * weights.y
        + texture(plaster_color, world_position.xy * 0.5).rgb * weights.z;
    ALBEDO = paint.rgb * mix(vec3(1.0), detail, 0.16);
    ROUGHNESS = 0.9;
}
