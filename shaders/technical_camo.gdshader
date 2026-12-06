shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 camo_base : source_color = vec4(0.28, 0.31, 0.18, 1.0);
uniform vec4 camo_blotch : source_color = vec4(0.39, 0.28, 0.15, 1.0);
uniform vec4 camo_dark : source_color = vec4(0.11, 0.13, 0.08, 1.0);
uniform float camo_seed = 0.0;
uniform float camo_alpha : hint_range(0.0, 1.0) = 0.58;

varying vec3 object_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(cell);
	float b = hash21(cell + vec2(1.0, 0.0));
	float c = hash21(cell + vec2(0.0, 1.0));
	float d = hash21(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	object_pos = VERTEX;
}

void fragment() {


	vec3 w = pow(abs(NORMAL), vec3(4.0));
	w /= max(w.x + w.y + w.z, 0.001);
	vec2 seed = vec2(camo_seed * 7.31, camo_seed * 11.17);
	float nx = value_noise(object_pos.yz * 1.25 + seed);
	float ny = value_noise(object_pos.xz * 1.25 + seed + 13.7);
	float nz = value_noise(object_pos.xy * 1.25 + seed + 29.1);
	float broad = nx * w.x + ny * w.y + nz * w.z;
	float fine = value_noise(object_pos.xz * 2.9 + seed + 51.0);
	vec3 col = camo_base.rgb;
	col = mix(col, camo_blotch.rgb, smoothstep(0.48, 0.63, broad));
	col = mix(col, camo_dark.rgb, smoothstep(0.69, 0.82, broad * 0.78 + fine * 0.35));
	ALBEDO = col;
	ROUGHNESS = 0.94;
	METALLIC = 0.0;
	ALPHA = camo_alpha;
}
