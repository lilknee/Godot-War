





shader_type spatial;
render_mode diffuse_burley, specular_disabled, cull_back;

uniform vec3 tint : source_color = vec3(0.855, 0.824, 0.733);
uniform float map_half = 84.0;

uniform vec3 far_haze : source_color = vec3(0.780, 0.812, 0.855);
uniform float far_haze_most : hint_range(0.0, 1.0) = 0.5;
uniform float far_haze_len = 650.0;
uniform vec3 far_war_col : source_color = vec3(0.015, 0.02, 0.03);
uniform float far_war : hint_range(0.0, 1.0) = 0.45;
uniform float far_war_in = 60.0;
uniform float far_shroud_on = 0.0;
uniform sampler2D far_explored : filter_linear, repeat_disable;
uniform vec2 far_shroud_origin = vec2(-130.0, -130.0);
uniform float far_shroud_size = 260.0;
uniform float far_floor_l = 0.25;
uniform float far_darkness = 0.8;
uniform float far_fade = 1.0;
uniform float far_water_on = 0.0;
uniform float far_water_level = -2.27;
uniform float far_mud = 0.9;
uniform vec3 far_water_shallow : source_color = vec3(0.098, 0.310, 0.408);
uniform vec3 far_water_deep : source_color = vec3(0.030, 0.126, 0.216);
uniform float far_water_reach = 2.2;

varying vec3 world_pos;

varying float far_depth;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	far_depth = UV.x;
}

void fragment() {
	float out_d = max(max(abs(world_pos.x), abs(world_pos.z)) - map_half, 0.0);
	float above = world_pos.y - far_water_level;
	float wet = far_water_on * (1.0 - smoothstep(0.0, 0.04, above))
			* smoothstep(0.0, 0.15, far_depth);
	float mud = far_water_on * (1.0 - smoothstep(0.0, far_mud, above)) * (1.0 - wet);
	vec3 alb = mix(tint * (1.0 - 0.45 * mud), mix(far_water_shallow, far_water_deep,
			clamp(far_depth / far_water_reach, 0.0, 1.0)), wet);
	float fog = far_haze_most * (1.0 - exp(-out_d / far_haze_len));
	float in_w = smoothstep(0.0, far_war_in, out_d);
	float edge_dark = 0.0;
	float war_at = far_war;
	if (far_shroud_on > 0.5) {
		war_at = max(far_war, far_darkness * far_fade);
		vec2 mu = (world_pos.xz + map_half) / (2.0 * map_half);
		mu = 1.0 - abs(mod(mu, 2.0) - 1.0);
		vec2 ms = mu * 2.0 * map_half - map_half;
		float l = textureLod(far_explored, (ms - far_shroud_origin) / far_shroud_size, 0.0).r;
		float seen = clamp((l - far_floor_l) / max(1.0 - far_floor_l, 0.001), 0.0, 1.0);
		edge_dark = (1.0 - smoothstep(0.08, 0.92, seen)) * far_darkness * far_fade;
	}
	float want = mix(edge_dark, war_at, in_w);
	float laid = edge_dark * (1.0 - in_w);
	float dark = clamp(1.0 - (1.0 - want) / max(1.0 - laid, 0.001), 0.0, 1.0);
	ALBEDO = alb * (1.0 - fog) * (1.0 - dark);
	EMISSION = far_haze * fog * (1.0 - dark) + far_war_col * dark;
	ROUGHNESS = 1.0;
}
