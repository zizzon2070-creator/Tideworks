shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 albedo_tint : source_color = vec4(0.5, 0.5, 0.5, 1.0);
uniform vec4 bounce_tint : source_color = vec4(0.4, 0.5, 0.6, 1.0);
uniform float bounce_strength : hint_range(0.0, 0.5) = 0.1;
uniform vec4 rim_color : source_color = vec4(0.7, 0.75, 0.8, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.05;
uniform float rim_power : hint_range(1.0, 8.0) = 3.5;
uniform float roughness_val : hint_range(0.0, 1.0) = 0.85;
uniform float metallic_val : hint_range(0.0, 1.0) = 0.0;
uniform float bounce_height : hint_range(-8.0, 8.0) = 0.0;

varying float v_world_y;

void vertex() {
	v_world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	ALBEDO = albedo_tint.rgb;
	ROUGHNESS = roughness_val;
	METALLIC = metallic_val;

	// Giả bounce light từ mặt nước/mặt sàn: rẻ hơn GI thật, giữ được value structure.
	float h = clamp((bounce_height - v_world_y) * 0.35 + 0.5, 0.0, 1.0);
	ALBEDO = mix(ALBEDO, ALBEDO * bounce_tint.rgb * 2.0, h * bounce_strength);

	// Rim: tách silhouette khỏi nền trên màn 6 inch. Cường độ thấp, có chủ đích.
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	EMISSION = rim_color.rgb * rim * rim_strength;
}
