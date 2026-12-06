






shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;

uniform vec3 tint : source_color = vec3(0.66, 0.65, 0.62);
uniform vec3 break_tint : source_color = vec3(0.20, 0.18, 0.16);
uniform float alpha : hint_range(0.0, 1.0) = 0.02;
uniform float rim : hint_range(0.0, 30.0) = 9.0;

void fragment() {
	float brk = clamp(1.0 - COLOR.r, 0.0, 1.0);
	ALBEDO = mix(tint, break_tint, brk);
	ROUGHNESS = 1.0;
	ALPHA = clamp(alpha * (1.0 + rim * brk), 0.0, 1.0);
}
