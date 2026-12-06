shader_type spatial;
































render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"

uniform vec3 rock_colour : source_color = vec3(0.520, 0.463, 0.372);
uniform vec3 rock_shade : source_color = vec3(0.300, 0.262, 0.208);
uniform float rock_rough : hint_range(0.0, 1.0) = 0.92;








uniform float grain_metres = 0.085;
uniform float grain_relief : hint_range(0.0, 4.0) = 1.35;
uniform float grain_bite : hint_range(0.0, 1.0) = 0.16;
uniform float blotch_metres = 0.62;
uniform float blotch_bite : hint_range(0.0, 1.0) = 0.34;
uniform float blotch_relief : hint_range(0.0, 3.0) = 0.55;








uniform vec3 sand_colour : source_color = vec3(0.760, 0.672, 0.500);
uniform float sand_catch : hint_range(0.0, 1.0) = 0.46;
uniform float sand_face : hint_range(0.0, 1.0) = 0.30;
uniform float sand_patchy : hint_range(0.0, 1.0) = 0.62;
uniform float sand_scale = 0.34;


















uniform vec3 moss_colour : source_color = vec3(0.404, 0.478, 0.232);
uniform float moss_amount : hint_range(0.0, 1.0) = 0.0;
uniform float moss_face : hint_range(0.0, 1.0) = 0.38;
uniform float moss_patchy : hint_range(0.0, 1.0) = 0.78;
uniform float moss_scale = 0.30;

uniform float moss_run : hint_range(0.05, 6.0) = 1.35;









uniform float moss_wet : hint_range(0.0, 3.0) = 1.15;







uniform float wet_y = -0.32;
uniform float wet_run : hint_range(0.02, 2.0) = 0.34;
uniform float wet_amount : hint_range(0.0, 1.0) = 1.0;
uniform vec3 wet_mul : source_color = vec3(0.52, 0.47, 0.42);
uniform float wet_gloss : hint_range(0.0, 1.0) = 0.72;

varying vec3 w_pos;
varying vec3 w_nrm;


void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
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
	vec3 an = abs(w_nrm);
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

	vec2 gs;
	float g = grain_at(uv, grain_metres, gs);
	vec2 bs;
	float b = grain_at(uv, blotch_metres, bs);






	vec3 col = mix(rock_shade, rock_colour, clamp(b * 0.5 + 0.5, 0.0, 1.0));
	col *= 1.0 + (g - 0.0) * grain_bite;
	col = mix(col, col * mix(0.82, 1.18, clamp(b * 0.5 + 0.5, 0.0, 1.0)),
		blotch_bite);
	col *= COLOR.rgb;




	vec3 n = normalize(w_nrm
		- (ax * gs.x + ay * gs.y) * grain_relief * grain_metres
		- (ax * bs.x + ay * bs.y) * blotch_relief * blotch_metres);




	float up = clamp(n.y, 0.0, 1.0);
	float lie = smoothstep(1.0 - sand_face - 0.30, 1.0 - sand_face * 0.20, up);
	float patch = mix(1.0, clamp(fbm2(uv / max(sand_scale, 0.02)) * 0.5 + 0.72,
		0.0, 1.0), sand_patchy);
	float dust = clamp(sand_catch * lie * patch, 0.0, 1.0);





	float moss = 0.0;
	if (moss_amount > 0.0) {
		float lift = clamp((w_pos.y - wet_y) / max(moss_run, 0.02), 0.0, 1.0);
		float near_water = mix(moss_wet, 0.0, lift * lift);
		float m = fbm2(uv / max(moss_scale, 0.02) + 31.7) * 0.5 + 0.5;
		float grow = smoothstep(1.0 - moss_patchy * 0.9 - 0.05,
			1.0 - moss_patchy * 0.9 + 0.30, m);
		float up_m = smoothstep(1.0 - moss_face - 0.34, 1.0 - moss_face * 0.15,
			up);
		moss = clamp(moss_amount * near_water * grow * up_m, 0.0, 1.0);
		dust *= 1.0 - moss;



		col = mix(col, moss_colour * mix(1.0, 0.92, moss), moss);
	}

	col = mix(col, sand_colour, dust);

	float rough = mix(rock_rough, 0.98, dust);


	rough = mix(rough, 0.99, moss);







	if (wet_amount > 0.0) {
		float damp = (1.0 - smoothstep(wet_y, wet_y + wet_run, w_pos.y))
			* wet_amount;
		col *= mix(vec3(1.0), wet_mul * 2.0, damp);
		rough = mix(rough, rough * (1.0 - wet_gloss), damp);
	}

	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.04, 1.0);
	METALLIC = 0.0;
	SPECULAR = 0.42;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
