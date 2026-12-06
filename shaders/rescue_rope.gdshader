shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;





uniform vec3 rope_col : source_color = vec3(0.27, 0.27, 0.19);


uniform float lay_dark : hint_range(0.0, 1.0) = 0.38;
uniform float lay_per_m : hint_range(4.0, 80.0) = 30.0;
uniform float lay_slant : hint_range(0.0, 4.0) = 1.6;

uniform float round_shade : hint_range(0.0, 1.0) = 0.5;
uniform float roughness_v : hint_range(0.0, 1.0) = 0.88;

uniform float grime : hint_range(0.0, 1.0) = 0.25;

float hash1(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

void fragment() {
	float u = UV.x;
	float v = UV.y;
	float lay = fract(u * lay_per_m + v * lay_slant);
	float groove = smoothstep(0.0, 0.22, lay) * smoothstep(1.0, 0.78, lay);
	float across = v * 2.0 - 1.0;
	float shade = 1.0 - across * across * round_shade;
	float cell = floor(u * 1.7);
	float mottle = mix(hash1(cell), hash1(cell + 1.0), smoothstep(0.0, 1.0, fract(u * 1.7)));
	vec3 col = rope_col * mix(1.0 - lay_dark, 1.0, groove) * shade;
	col *= 1.0 - grime * mottle;
	ALBEDO = col;
	ROUGHNESS = roughness_v;
	SPECULAR = 0.25;
}
