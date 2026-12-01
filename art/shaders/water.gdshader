shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 deep_color : source_color = vec4(0.05, 0.09, 0.14, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.25, 0.42, 0.48, 1.0);
uniform vec4 sky_color : source_color = vec4(0.6, 0.7, 0.8, 1.0);
uniform float shore_level = 0.0;
uniform float wave_height : hint_range(0.0, 0.5) = 0.055;
uniform float wave_scale : hint_range(0.05, 2.0) = 0.45;
uniform float wave_speed : hint_range(0.0, 2.0) = 0.35;

varying vec3 v_world;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * wave_speed;
	float a = sin(w.x * wave_scale + t) * wave_height;
	float b = sin(w.z * wave_scale * 1.37 - t * 0.83) * wave_height * 0.7;
	VERTEX.y += a + b;

	// Normal tính giải tích từ đạo hàm 2 sóng — không cần texture normal.
	float dx = cos(w.x * wave_scale + t) * wave_height * wave_scale;
	float dz = cos(w.z * wave_scale * 1.37 - t * 0.83) * wave_height * 0.7 * wave_scale * 1.37;
	NORMAL = normalize(vec3(-dx, 1.0, -dz));
	v_world = w;
}

void fragment() {
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	float depth_mix = clamp((shore_level - v_world.y) * 0.6 + 0.5, 0.0, 1.0);
	vec3 body = mix(shallow_color.rgb, deep_color.rgb, depth_mix);
	ALBEDO = mix(body, sky_color.rgb, fres * 0.55);
	ROUGHNESS = mix(0.08, 0.25, fres);
	ALPHA = 0.92;
}
