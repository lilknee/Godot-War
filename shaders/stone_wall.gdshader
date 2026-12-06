shader_type spatial;



















render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/snow.gdshaderinc"

uniform float stone_rough : hint_range(0.0, 1.0) = 0.9;


uniform float grain_metres = 0.06;
uniform float grain_relief : hint_range(0.0, 4.0) = 1.1;
uniform float grain_bite : hint_range(0.0, 1.0) = 0.16;
uniform float blotch_metres = 0.21;
uniform float blotch_bite : hint_range(0.0, 1.0) = 0.34;


uniform float joint_dark : hint_range(0.0, 1.0) = 0.42;

uniform vec3 lichen_colour : source_color = vec3(0.62, 0.64, 0.55);
uniform vec3 lichen_warm : source_color = vec3(0.74, 0.52, 0.22);
uniform float lichen_scale = 0.085;
uniform vec3 moss_colour : source_color = vec3(0.20, 0.24, 0.12);


uniform vec3 catch_colour : source_color = vec3(0.90, 0.92, 0.96);
uniform float catch_face : hint_range(0.0, 1.0) = 0.46;
uniform float catch_amount : hint_range(0.0, 1.0) = 0.92;

varying vec3 w_pos;
varying vec3 w_nrm;
varying vec4 v_tint;
varying vec4 v_custom;


void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;


	mat3 m = mat3(MODEL_MATRIX);
	w_nrm = normalize(inverse(transpose(m)) * NORMAL);
	v_tint = COLOR;
	v_custom = INSTANCE_CUSTOM;
}


float grain_at(vec2 uv, float metres, out vec2 slope) {
	float inv = 1.0 / max(metres, 0.004);
	float e = metres * 0.5;
	float g0 = fbm2(uv * inv);
	slope = vec2(fbm2((uv + vec2(e, 0.0)) * inv) - g0,
		fbm2((uv + vec2(0.0, e)) * inv) - g0) / max(e, 0.001);
	return g0;
}


void fragment() {
	vec3 wn = normalize(w_nrm);

	float px = length(fwidth(w_pos));
	float fine = 1.0 - smoothstep(grain_metres * 0.35, grain_metres * 1.2, px);
	vec3 an = abs(wn);
	vec2 uv;
	vec3 ax;
	vec3 ay;
	if (an.y >= an.x && an.y >= an.z) {
		uv = w_pos.xz;
		ax = vec3(1.0, 0.0, 0.0);
		ay = vec3(0.0, 0.0, 1.0);
	} else if (an.x >= an.z) {
		uv = w_pos.zy;
		ax = vec3(0.0, 0.0, 1.0);
		ay = vec3(0.0, 1.0, 0.0);
	} else {
		uv = w_pos.xy;
		ax = vec3(1.0, 0.0, 0.0);
		ay = vec3(0.0, 1.0, 0.0);
	}
	float seed = v_custom.r * 37.0;
	vec2 gs;
	float g = grain_at(uv + seed, grain_metres, gs);
	vec3 col;
	vec3 n;
	float rough;
	if (v_custom.a > 0.5) {

		n = normalize(wn - (ax * gs.x + ay * gs.y) * 0.25 * grain_metres * fine);
		col = catch_colour * (0.975 + g * 0.025);
		col = snow_albedo(col, 1.0, clamp(n.y, 0.0, 1.0), w_pos);
		rough = mix(0.9, snow_gloss, snow_amount);
	} else {
		vec2 bs;
		float b = grain_at(uv + seed * 1.7, blotch_metres, bs);
		float bt = clamp(b * 0.5 + 0.5, 0.0, 1.0);
		col = v_tint.rgb * mix(1.0 - blotch_bite * 0.5, 1.0 + blotch_bite * 0.45, bt);
		col *= 1.0 + g * grain_bite * fine;
		n = normalize(wn - (ax * gs.x + ay * gs.y) * grain_relief * grain_metres * fine
			- (ax * bs.x + ay * bs.y) * 0.35 * blotch_metres);

		float lk = fbm2(uv / max(lichen_scale, 0.01) + seed) * 0.5 + 0.5;
		float lich = smoothstep(0.60, 0.70, lk) * v_custom.g;
		vec3 lc = mix(lichen_colour, lichen_warm,
			step(0.86, hash12(floor(uv * 2.3) + seed)));
		col = mix(col, lc * mix(0.92, 1.05, g * 0.5 + 0.5), lich * 0.85);

		float mz = (1.0 - smoothstep(0.08, 0.55, w_pos.y)) * v_custom.b
			* smoothstep(0.48, 0.66, fbm2(uv / 0.11 + seed + 5.3) * 0.5 + 0.5);
		col = mix(col, moss_colour, clamp(mz, 0.0, 1.0) * 0.8);

		col *= mix(1.0, 1.0 - joint_dark, clamp(-n.y * 1.4, 0.0, 1.0));
		rough = stone_rough;

		float up = clamp(n.y, 0.0, 1.0);
		float lie = smoothstep(1.0 - catch_face - 0.22, 1.0 - catch_face * 0.25, up);
		float patch = smoothstep(0.3, 0.62, fbm2(w_pos.xz / 0.16 + seed) * 0.5 + 0.5);
		float lay = clamp(catch_amount * lie * patch * v_tint.a, 0.0, 1.0);
		vec3 lying = snow_albedo(catch_colour, 1.0, up, w_pos);
		col = mix(col, lying, lay);
		rough = mix(rough, mix(0.95, snow_gloss, snow_amount), lay);
	}
	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.04, 1.0);
	METALLIC = 0.0;
	SPECULAR = 0.4;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
