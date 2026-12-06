shader_type spatial;



render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;




































#include "res://shaders/desert_noise.gdshaderinc"

uniform vec3 albedo : source_color = vec3(0.40, 0.42, 0.34);
uniform vec3 albedo_2 : source_color = vec3(0.34, 0.36, 0.29);
uniform float rough : hint_range(0.0, 1.0) = 0.92;


uniform float wind_amp = 0.055;
uniform float wind_speed = 1.9;
uniform float wind_metres = 1.35;
uniform vec2 wind_dir = vec2(0.82, 0.57);


uniform float gust = 0.55;
uniform float gust_period = 7.3;






uniform float panel_metres = 0.92;
uniform float seam : hint_range(0.0, 1.0) = 0.35;
uniform float weave : hint_range(0.0, 1.0) = 0.16;
uniform float weave_metres = 0.035;



uniform float hem_height = 0.55;
uniform float hem_dirt : hint_range(0.0, 1.0) = 0.45;
uniform vec3 hem_tint : source_color = vec3(0.32, 0.28, 0.21);


uniform float bleach : hint_range(0.0, 1.0) = 0.28;
uniform float stain : hint_range(0.0, 1.0) = 0.22;

uniform float translucency : hint_range(0.0, 1.0) = 0.34;

varying vec3 w_pos;
varying vec3 w_nrm;
varying float v_slack;

void vertex() {
	v_slack = COLOR.r;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;

	vec2 dir = normalize(wind_dir);
	float k = TAU / max(wind_metres, 0.05);
	float ph = dot(wp.xz, dir) * k - TIME * wind_speed;


	float a = sin(ph) * 0.62 + sin(ph * 2.17 + 1.7) * 0.38;
	float swell = 1.0 + gust * sin(TIME * TAU / max(gust_period, 0.5) + wp.x * 0.11);
	float amp = wind_amp * v_slack * swell;

	VERTEX += NORMAL * a * amp;





	float da = (cos(ph) * 0.62 + 2.17 * cos(ph * 2.17 + 1.7) * 0.38) * k * amp;
	vec3 tang = vec3(dir.x, 0.0, dir.y);
	tang = normalize(tang - NORMAL * dot(tang, NORMAL));
	NORMAL = normalize(NORMAL - tang * da);

	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;




	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {



	float cell = UV.y / max(panel_metres, 0.05);
	float edge = abs(fract(cell) - 0.5);



	float stitch = smoothstep(0.44, 0.495, edge);
	float lap = smoothstep(0.28, 0.46, edge) * (1.0 - stitch);

	float wv = fbm2(UV / max(weave_metres, 0.004) * vec2(1.0, 0.35));
	float blot = fbm2(UV * 0.55) * 0.5 + 0.5;



	vec3 base = mix(albedo, albedo_2, step(0.5, fract(cell * 0.5)) * 0.6 + blot * 0.25);
	vec3 col = base * (1.0 + wv * weave);
	col *= 1.0 - seam * stitch * 0.55;
	col *= 1.0 + seam * lap * 0.16;


	col = mix(col, base * 0.62, stain * smoothstep(0.62, 0.15, blot));





	float up = clamp(abs(w_nrm.y), 0.0, 1.0);
	col = mix(col, col * 1.30 + vec3(0.05), bleach * smoothstep(0.25, 0.9, up));

	float hem = 1.0 - smoothstep(0.0, max(hem_height, 0.02), w_pos.y);
	col = mix(col, hem_tint, hem_dirt * hem * (0.5 + 0.7 * blot));

	ALBEDO = col;
	ROUGHNESS = clamp(rough - lap * 0.06, 0.0, 1.0);
	SPECULAR = 0.28;



	BACKLIGHT = col * translucency * (1.0 - stitch * 0.7) * (1.0 - lap * 0.35);
	RIM = 0.35;
	RIM_TINT = 0.6;
}
