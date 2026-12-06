shader_type spatial;





render_mode diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/barn_boards.gdshaderinc"

uniform sampler2D earth_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D earth_nrm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D straw_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D straw_nrm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float earth_m = 1.3;
uniform float straw_m = 1.4;

uniform vec3 earth_tint : source_color = vec3(0.62, 0.56, 0.50);
uniform vec3 straw_tint : source_color = vec3(1.05, 0.96, 0.78);
uniform float straw_cover : hint_range(0.0, 1.0) = 0.5;

uniform vec4 room = vec4(-5.0, -3.0, 5.0, 3.0);


uniform float floor_axis = 0.0;
uniform float floor_mid = 0.0;
uniform float floor_half = 2.2;
uniform vec3 plank_tint : source_color = vec3(0.92, 0.88, 0.82);

uniform float snow_in : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_col : source_color = vec3(0.78, 0.80, 0.845);

uniform float sand_in : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sand_col : source_color = vec3(0.70, 0.60, 0.46);

uniform vec4 heaps[4];
uniform int heap_n = 0;

varying vec3 v_world;
varying vec3 v_wn;


void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}


void fragment() {
	vec2 p = v_world.xz;
	vec3 wn = normalize(v_wn);

	vec2 eu = p / earth_m;
	vec4 ea = texture(earth_albedo, eu);
	vec4 en = texture(earth_nrm, eu);
	vec3 alb = ea.rgb * earth_tint;
	vec2 nxy = en.rg * 2.0 - 1.0;
	float rough = en.b;
	float ao = en.a;
	vec3 tx = vec3(1.0, 0.0, 0.0);
	vec3 tz = vec3(0.0, 0.0, -1.0);

	float dw = min(min(p.x - room.x, room.z - p.x), min(p.y - room.y, room.w - p.y));

	float along = floor_axis < 0.5 ? p.x : p.y;
	float across = floor_axis < 0.5 ? p.y : p.x;
	float band = 1.0 - smoothstep(floor_half - 0.015, floor_half + 0.015, abs(along - floor_mid));
	if (band > 0.0) {
		vec4 pa;
		vec4 pn;
		float rnd;
		float lf;
		float bw;
		board_read(along, across, 3.0, pa, pn, rnd, lf, bw);
		vec3 pl = pa.rgb * plank_tint * (0.86 + 0.28 * rnd);
		pl *= 0.88 + 0.22 * smoothstep(floor_half * 0.9, 0.0, abs(along - floor_mid));
		alb = mix(alb, pl, band);
		vec2 pnx = pn.rg * 2.0 - 1.0;

		vec2 axy = floor_axis < 0.5 ? vec2(pnx.x, -pnx.y) : vec2(pnx.y, -pnx.x);
		nxy = mix(nxy, axy, band);
		rough = mix(rough, pn.b, band);
		ao = mix(ao, pn.a, band);
	}

	vec2 su = p / straw_m;
	vec4 sa = texture(straw_albedo, su);
	vec4 sb = texture(straw_albedo, vec2(su.y, -su.x) * 0.87 + 0.31);
	float mixw = smoothstep(0.35, 0.65, vnoise(p * 0.9 + 3.7));
	vec3 straw = mix(sa.rgb, sb.rgb, mixw) * straw_tint;
	float fibre = mix(sa.a, sb.a, mixw);
	float lie = vnoise(p * 0.55 + 11.1) * 0.6 + vnoise(p * 2.1 + 4.3) * 0.25 + 0.15 * (1.0 - smoothstep(0.0, 1.2, dw));
	for (int i = 0; i < 4; i++) {
		if (i < heap_n) {
			float d = length(p - heaps[i].xy);
			lie += 0.55 * (1.0 - smoothstep(heaps[i].z * 0.6, heaps[i].z * 1.6, d));
		}
	}
	lie -= band * 0.35;
	float cover = smoothstep(1.0 - straw_cover - 0.04, 1.0 - straw_cover + 0.04, lie + (fibre - 0.5) * 0.18);
	alb = mix(alb, straw, cover);
	vec4 sn = texture(straw_nrm, su);
	nxy = mix(nxy, sn.rg * 2.0 - 1.0, cover);
	rough = mix(rough, 0.95, cover);

	float c0 = floor_axis < 0.5 ? room.y : room.x;
	float c1 = floor_axis < 0.5 ? room.w : room.z;
	float in_door = 1.0 - smoothstep(floor_half - 0.4, floor_half + 0.6, abs(along - floor_mid));
	float from_door = min(across - c0, c1 - across);
	float drift = in_door * (1.0 - smoothstep(0.0, 1.3, from_door + (vnoise(p * 1.7) - 0.5) * 0.7));
	if (snow_in > 0.0) {
		float s = clamp(drift * snow_in * 0.95, 0.0, 1.0);
		alb = mix(alb, snow_col, s);
		rough = mix(rough, 0.8, s);
		nxy *= 1.0 - s * 0.8;
	}
	if (sand_in > 0.0) {
		float d2 = clamp(drift * sand_in * 1.2 + (1.0 - smoothstep(0.0, 0.5, dw)) * sand_in * 0.4, 0.0, 1.0);
		alb = mix(alb, sand_col, d2 * 0.85);
	}

	float corner = smoothstep(0.0, 0.9, dw);
	ao *= mix(0.72, 1.0, corner);

	ALBEDO = alb;
	ROUGHNESS = clamp(max(rough, 0.7), 0.0, 1.0);
	SPECULAR = 0.2;
	vec3 n = normalize(wn + tx * nxy.x + tz * nxy.y);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	AO = clamp(ao, 0.2, 1.0);
	AO_LIGHT_AFFECT = 0.35;
}
