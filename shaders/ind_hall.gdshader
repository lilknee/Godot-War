

















shader_type spatial;
render_mode cull_back;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/ind_pane.gdshaderinc"

uniform sampler2DArray tiles : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray tiles_n : filter_linear_mipmap, repeat_enable;


uniform sampler2DArray props : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D piece_state : filter_nearest, repeat_disable;




uniform vec2 tile_m[32];
uniform float tile_ribs[32];
uniform float tile_phase[32];
uniform float tile_tin[32];


uniform int tall_layer = 21;
instance uniform float hall_row = 0.0;

instance uniform vec4 hall_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);

instance uniform vec4 hall_dado : source_color = vec4(0.30, 0.40, 0.38, 1.0);

group_uniforms look;
uniform float relief : hint_range(0.0, 3.0) = 1.15;
uniform float grime : hint_range(0.0, 1.0) = 0.6;
uniform float streaks : hint_range(0.0, 1.0) = 0.55;
uniform float soot : hint_range(0.0, 1.5) = 1.0;
uniform float indoors : hint_range(0.2, 1.5) = 0.95;
uniform float floor_lift : hint_range(0.5, 3.0) = 1.5;
uniform vec3 soot_col : source_color = vec3(0.05, 0.045, 0.04);
uniform vec3 glass_col : source_color = vec3(0.09, 0.11, 0.13);

uniform vec3 bar_col : source_color = vec3(0.30, 0.27, 0.24);
uniform float dado_h = 1.55;

uniform int style = 2;
uniform vec3 dust_col : source_color = vec3(0.66, 0.55, 0.42);
uniform float dust : hint_range(0.0, 1.0) = 0.0;

group_uniforms snow;
uniform float snow_lie : hint_range(0.0, 1.0) = 0.0;

uniform float roof_snow : hint_range(0.0, 1.0) = 0.0;
uniform float roof_snow_flat : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_tint : source_color = vec3(0.82, 0.85, 0.90);
uniform vec3 snow_shade : source_color = vec3(0.70, 0.78, 0.94);
uniform float snow_cling : hint_range(0.0, 1.0) = 0.42;
uniform float snow_soft : hint_range(0.02, 0.8) = 0.34;
uniform float snow_scale : hint_range(0.2, 20.0) = 0.9;
uniform float snow_break : hint_range(0.0, 1.0) = 0.42;
uniform float snow_rough : hint_range(0.0, 1.0) = 0.60;
group_uniforms;

varying flat float v_layer;
varying flat float v_kind;
varying float v_hurt;
varying flat float v_down;
varying float v_shade;
varying vec3 v_world;
varying vec3 v_wnormal;


void vertex() {
	int pid = int(COLOR.r * 255.0 + 0.5) + int(COLOR.g * 255.0 + 0.5) * 256;
	float st = 0.0;
	if (pid > 0) {
		st = texelFetch(piece_state, ivec2(pid, int(hall_row + 0.5)), 0).r;
	}
	bool down = st > 0.995;
	float mode = COLOR.b;

	if ((mode > 0.25 && mode < 0.75 && down) || (mode > 0.75 && !down)) {
		VERTEX = vec3(0.0);
	}
	v_hurt = down ? 0.0 : st;
	v_down = down ? 1.0 : 0.0;
	v_layer = UV2.x;
	v_kind = UV2.y;


	int vk = int(UV2.y + 0.5) % 32;
	if (down && mode < 0.25 && (vk == 14 || vk == 15)) {
		VERTEX.y *= vk == 14 ? 0.93 : 0.2;
	}
	v_shade = COLOR.a;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnormal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}


void fragment() {

	vec2 f = fract(UV * 0.5) * 2.0;
	vec2 fold = step(vec2(1.0), f);
	vec2 m = mix(f, 2.0 - f, fold);
	vec2 flip = 1.0 - 2.0 * fold;

	vec2 uv_dx = dFdx(UV);
	vec2 uv_dy = dFdy(UV);
	float uv_w = fwidth(UV.x);
	int kind = int(v_kind + 0.5);

	bool sheltered = kind >= 32;
	kind = kind % 32;
	int li = clamp(int(v_layer + 0.5), 0, 31);



	if (kind == 16) {
		float pane_in;
		pane_at(UV, li == tall_layer, vec2(uv_w, fwidth(UV.y)), pane_in);
		if (pane_in >= 0.0) {
			discard;
		}
	}


	float tin_n = kind == 2 ? tile_tin[li] : 0.0;
	bool tin = tin_n > 0.25;

	float sheet_row = floor(1.0 - UV.y);
	float sheet_u = UV.x + hash12(vec2(sheet_row, hall_row * 3.0 + v_layer)) * 0.75;
	if (tin) {
		m = vec2(fract(sheet_u), 1.0 - fract(1.0 - UV.y));
		flip = vec2(1.0);
	}
	vec3 col;
	float rough;
	vec2 nrm;
	if (kind == 14 || kind == 15) {

		col = texture(props, vec3(UV, v_layer)).rgb;
		rough = 0.8;
		nrm = vec2(0.0);
	} else {


		vec4 alb = textureGrad(tiles, vec3(m, v_layer), uv_dx * flip, uv_dy * flip);
		vec3 nt = textureGrad(tiles_n, vec3(m, v_layer), uv_dx * flip, uv_dy * flip).rgb;
		col = alb.rgb;
		rough = nt.b;
		nrm = (nt.rg * 2.0 - 1.0) * flip;
	}
	vec3 w = v_world;
	vec3 n = normalize(v_wnormal);



	bool burnt = (kind == 14 || kind == 15) && v_down > 0.5;
	if (burnt) {

		float lum = dot(col, vec3(0.3, 0.5, 0.2));
		float ash = fbm2(vec2(w.x + w.z, w.y) * 1.3) * 0.5 + 0.5;
		vec3 scale_col = vec3(0.26, 0.15, 0.09) * (0.45 + lum * 1.1);
		col = mix(vec3(0.045, 0.04, 0.036), scale_col, smoothstep(0.3, 0.85, ash) * 0.75);
		rough = 0.96;
	}
	if (kind == 0 || kind == 2) {
		col *= hall_tint.rgb;
	}



	float trough = 0.5;

	float dusting = 0.0;
	float sheet_dice = 0.5;
	float tile_lum = dot(col, vec3(0.3, 0.5, 0.2));
	if (kind == 2) {
		float ribs = tile_ribs[li];
		if (ribs > 0.5) {

			float fine = 1.0 - smoothstep(0.2, 0.5, uv_w * ribs);
			float raw = 0.5 - 0.5 * cos(6.2831853 * ribs * m.x - tile_phase[li]);
			trough = mix(0.5, raw, fine);
			dusting = mix(0.3, smoothstep(0.6, 0.95, raw), fine);
		}
		if (tin_n > 1.0) {
			vec2 cell = vec2(floor(sheet_u * tin_n), sheet_row);
			sheet_dice = hash12(cell + vec2(v_layer * 7.0, hall_row * 13.0));
			float odd = hash12(cell * 1.7 + vec2(31.0, hall_row * 5.0));
			col *= mix(0.86, 1.1, sheet_dice);
			col = mix(col, col * vec3(0.95, 0.66, 0.5), step(odd, 0.07) * 0.5);
			col = mix(col, vec3(tile_lum) * vec3(0.96, 1.0, 1.05) + 0.04, step(0.95, odd) * 0.5);
		}
		vec2 um = UV * tile_m[li];
		float runs = fbm2(vec2(um.x * 2.6 + hall_row * 3.0, um.y * 0.14));
		col = mix(col, col * vec3(0.8, 0.62, 0.5), smoothstep(0.15, 0.6, runs) * 0.28);
	}
	if (kind == 1) {

		float lum = dot(col, vec3(0.3, 0.5, 0.2));
		vec3 wash = mix(col, vec3(lum) * vec3(1.06, 1.04, 0.98) + 0.10, 0.62);
		float patch = fbm2(vec2(w.x + w.z, w.y) * 0.55);
		wash = mix(wash, col, smoothstep(0.1, 0.5, patch) * 0.55);
		float d = smoothstep(dado_h + 0.02, dado_h - 0.02, w.y);
		vec3 paint = hall_dado.rgb * (0.72 + 0.6 * lum);
		paint = mix(paint, col * 0.8, smoothstep(0.25, 0.6, fbm2(vec2(w.x + w.z, w.y) * 1.7)) * 0.5);
		col = mix(wash, paint, d);
		col *= 1.0 - 0.35 * smoothstep(0.03, 0.0, abs(w.y - dado_h));
		col *= indoors;
		rough = mix(rough, 0.55, d * 0.5);
	} else if (kind == 5) {

		vec2 g = abs(fract(w.xz / 6.0 + 0.5) - 0.5) * 6.0;
		float joint = smoothstep(0.035, 0.0, min(g.x, g.y));
		float stain = fbm2(w.xz * 0.21);
		float oil = smoothstep(0.28, 0.62, fbm2(w.xz * 0.9 + 17.0));
		col *= floor_lift;
		col *= mix(1.0, 0.72, smoothstep(0.0, 0.55, stain) * 0.7);
		col = mix(col, col * vec3(0.5, 0.48, 0.45), oil * 0.5);
		col *= 1.0 - joint * 0.5;
		rough = mix(rough, 0.35, oil * 0.6);
	} else if (kind == 6) {

		float out_k = v_shade;
		float edge = out_k + (fbm2(w.xz * 0.8) * 0.5 + 0.5) * 0.55 + (hash12(floor(w.xz * 7.0)) - 0.5) * 0.16;
		if (edge > 0.98) {
			discard;
		}
		col *= mix(0.62, 0.92, clamp(out_k, 0.0, 1.0));
		col *= mix(1.0, 0.7, smoothstep(0.2, 0.7, fbm2(w.xz * 0.35 + 5.0)));
	} else if (kind == 4) {

		float lum = dot(col, vec3(0.3, 0.5, 0.2));
		col = mix(glass_col, col, 0.55 + 0.3 * lum);
		rough = mix(0.22, rough, smoothstep(0.25, 0.6, lum));
	} else if (kind == 16) {


		float lum = dot(col, vec3(0.3, 0.5, 0.2));
		col = mix(col, bar_col * (0.55 + lum), 0.55);
		rough = 0.72;
	} else if (kind == 9 || kind == 10) {

		float lum = dot(col, vec3(0.3, 0.5, 0.2));
		vec3 band = kind == 9 ? vec3(0.52, 0.10, 0.07) : vec3(0.80, 0.78, 0.72);
		float worn = smoothstep(0.35, 0.7, fbm2(vec2(w.x + w.z, w.y) * 1.3));
		col = mix(band * (0.55 + lum * 1.4), col, worn * 0.6);
	} else if (kind == 11) {

		float sleeper = smoothstep(0.34, 0.28, abs(fract(UV.x / 0.62) - 0.5)) * smoothstep(0.08, 0.14, UV.y)
			* smoothstep(0.92, 0.86, UV.y);
		float stone = hash12(floor(w.xz * 9.0)) * 0.5 + fbm2(w.xz * 2.1) * 0.25 + 0.4;
		col = mix(vec3(0.27, 0.25, 0.23) * stone, vec3(0.16, 0.13, 0.11), sleeper * 0.85);
		float edge = abs(UV.y - 0.5) * 2.0 + (fbm2(w.xz * 0.9) * 0.5 + 0.5) * 0.3;
		if (edge > 1.12) {
			discard;
		}
		rough = 0.95;
		nrm = vec2(0.0);
	} else if (kind == 12) {

		vec2 g = fract(UV * vec2(4.0, 3.0)) - 0.5;
		float d = abs(g.x) + abs(g.y);
		float inside = smoothstep(0.46, 0.4, d);
		nrm += vec2(sign(g.x), -sign(g.y)) * 0.45 * inside * step(0.06, UV.y) * step(UV.y, 0.94);
		col *= 0.9 + 0.1 * inside;
	} else if (kind == 13) {

		float lum = dot(col, vec3(0.3, 0.5, 0.2));
		float ash = fbm2(vec2(w.x + w.z, w.y) * 1.1) * 0.5 + 0.5;
		col = mix(vec3(0.05, 0.045, 0.04), vec3(0.30, 0.19, 0.12) * (0.5 + lum), smoothstep(0.35, 0.8, ash) * 0.7);
		rough = 0.96;
	} else if (kind == 7) {

		col = mix(col, vec3(dot(col, vec3(0.33))) * 1.05, 0.35) * (0.72 + 0.5 * hash12(floor(w.xz * 3.0)));
		rough = 0.96;
	}

	if (kind == 0 || kind == 3 || kind == 8 || kind == 9 || kind == 10 || kind == 12 || ((kind == 14 || kind == 15) && !sheltered && !burnt)) {


		float along = w.x + w.z;
		float foot = smoothstep(1.5, 0.0, w.y) * (0.55 + 0.45 * fbm2(vec2(along * 0.7, w.y * 2.0)));
		col *= 1.0 - foot * grime * 0.5;
		float run = fbm2(vec2(along * 1.3, w.y * 0.12 + 3.0));
		col *= 1.0 - smoothstep(0.1, 0.6, run) * streaks * 0.28;
	}


	if (v_hurt > 0.01) {
		float pock = fbm2(vec2(w.x + w.z, w.y) * 1.9 + 31.0) * 0.5 + 0.5;
		float s = clamp(v_hurt * soot * (0.45 + pock), 0.0, 1.0);
		col = mix(col, soot_col, s * 0.72);
		rough = mix(rough, 0.95, s);
	}

	if (kind != 6) {
		col *= v_shade;
	}

	float lying = 0.0;
	if (kind != 1 && kind != 5 && kind != 4 && kind != 16 && kind != 13 && kind != 7 && !sheltered && !burnt) {
		if (snow_lie > 0.0) {

			float up = smoothstep(snow_cling, min(snow_cling + snow_soft, 1.0), n.y);
			if (kind == 2) {




				float drift = fbm2(w.xz * 0.11 + 5.0) * 0.5 + 0.5;
				float ragged = fbm2(w.xz * 1.25 + 3.0) * 0.5 + 0.5;
				float crumb = fbm2(w.xz * 4.5 + 7.0) * 0.5 + 0.5;


				float cover = drift * 0.6 + ragged * 0.3 + crumb * 0.1 + (tin_n > 1.0 ? (sheet_dice - 0.5) * 0.14 : 0.0)
					+ (tile_lum - 0.4) * 0.12;
				float want = mix(roof_snow, roof_snow_flat, smoothstep(0.988, 0.9995, n.y)) * up;
				float edge = cover - (1.0 - want);
				float aa = fwidth(edge) * 1.2;
				lying = smoothstep(-0.006 - aa, 0.014 + aa, edge + (trough - 0.5) * 0.07);

				lying = max(lying, smoothstep(-0.13, -0.01, edge) * dusting * 0.75);
				lying *= step(0.001, want);

				float thin = 1.0 - smoothstep(0.0, 0.14, edge);
				vec3 lay = mix(snow_shade, snow_tint, 0.5 + 0.5 * ragged) * (1.0 - thin * 0.12 * (1.0 - trough))
					* (0.965 + 0.07 * crumb);
				col = mix(col, lay, lying);
				rough = mix(rough, snow_rough, lying);
			} else {
				float patch = mix(1.0, fbm2(w.xz * snow_scale + vec2(w.y * snow_scale * 0.5)) * 0.5 + 0.75, snow_break);
				lying = clamp(snow_lie * up * patch, 0.0, 1.0);
				if (kind == 6) {
					lying *= 0.55;
				}
				vec3 lay = mix(snow_shade, snow_tint, smoothstep(0.25, 0.85, lying));
				col = mix(col, lay, lying);
				rough = mix(rough, snow_rough, lying);
			}
		} else if (dust > 0.0) {

			float up = smoothstep(0.5, 0.95, n.y);
			float d = dust * up * (0.45 + 0.55 * (fbm2(w.xz * 0.6) * 0.5 + 0.5));
			col = mix(col, dust_col, d * 0.7);
			rough = mix(rough, 0.95, d);
		}
	}

	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.08, 1.0);
	METALLIC = kind == 3 ? 0.18 * (1.0 - lying) : 0.0;
	SPECULAR = kind == 4 ? 0.7 : 0.4;
	NORMAL_MAP = vec3(nrm * 0.5 + 0.5, 1.0);
	NORMAL_MAP_DEPTH = relief * (1.0 - lying * 0.8);
}
