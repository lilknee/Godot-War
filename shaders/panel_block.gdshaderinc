

























#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/overgrowth.gdshaderinc"

#include "res://shaders/rubble_scan.gdshaderinc"

uniform vec3 heap_tone : source_color = vec3(0.60, 0.59, 0.56);


uniform int style = 2;
uniform float pitch = 3.0;
uniform float storey_h = 2.8;
uniform float win_lo = 0.95;
uniform float win_hi = 2.35;
uniform float win_w = 1.45;


uniform float burnt_lo = 0.08;
uniform float burnt_hi = 0.30;

uniform float war_burnt = 0.16;



uniform bool facade_aa = true;

group_uniforms finishes;
uniform vec3 panel_white : source_color = vec3(0.80, 0.79, 0.76);
uniform vec3 panel_grey : source_color = vec3(0.66, 0.66, 0.64);
uniform vec3 panel_cream : source_color = vec3(0.79, 0.74, 0.63);
uniform vec3 brick_sand : source_color = vec3(0.74, 0.70, 0.62);
uniform vec3 brick_red : source_color = vec3(0.50, 0.30, 0.23);
uniform vec3 tile_col : source_color = vec3(0.70, 0.72, 0.72);
uniform vec3 joint_col : source_color = vec3(0.24, 0.24, 0.23);
uniform vec3 concrete : source_color = vec3(0.52, 0.51, 0.48);
uniform vec3 roof_col : source_color = vec3(0.17, 0.16, 0.155);
uniform vec3 soot_col : source_color = vec3(0.045, 0.040, 0.038);
uniform vec3 break_col : source_color = vec3(0.60, 0.58, 0.54);
uniform vec3 ceiling_col : source_color = vec3(0.70, 0.69, 0.66);
uniform vec3 whitewash : source_color = vec3(0.68, 0.67, 0.63);
uniform vec3 frame_col : source_color = vec3(0.16, 0.13, 0.10);
uniform vec3 glass_col : source_color = vec3(0.10, 0.12, 0.14);
uniform vec3 steel_col : source_color = vec3(0.26, 0.22, 0.19);
uniform vec3 rubble_col : source_color = vec3(0.47, 0.45, 0.42);


uniform vec3 render_a : source_color = vec3(0.86, 0.80, 0.68);
uniform vec3 render_b : source_color = vec3(0.79, 0.69, 0.54);
uniform vec3 render_c : source_color = vec3(0.89, 0.85, 0.76);
uniform vec3 render_d : source_color = vec3(0.75, 0.63, 0.47);
uniform vec3 block_col : source_color = vec3(0.60, 0.58, 0.54);
uniform vec3 bare_frame : source_color = vec3(0.70, 0.68, 0.63);
uniform float grime : hint_range(0.0, 1.0) = 0.55;


uniform float indoors : hint_range(0.2, 1.0) = 0.62;
uniform float streaks : hint_range(0.0, 1.0) = 0.6;
uniform float soot : hint_range(0.0, 1.5) = 1.0;
group_uniforms;

group_uniforms weather;
uniform vec3 snow_tint : source_color = vec3(0.86, 0.89, 0.93);
uniform vec3 snow_shade : source_color = vec3(0.66, 0.75, 0.90);
uniform float snow_cling : hint_range(0.0, 1.0) = 0.55;
uniform float snow_soft : hint_range(0.02, 0.8) = 0.25;
uniform float snow_lie : hint_range(0.0, 1.0) = 1.0;
uniform vec3 sand_tint : source_color = vec3(0.70, 0.58, 0.41);
uniform float sand_lie : hint_range(0.0, 1.0) = 0.6;






uniform float desert_roof = 0.0;
uniform sampler2D roof_plate : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 roof_plate_mean : source_color = vec3(0.661, 0.55, 0.439);
uniform vec3 roof_tile : source_color = vec3(0.60, 0.56, 0.50);
uniform vec3 roof_screed : source_color = vec3(0.58, 0.56, 0.52);
uniform vec3 roof_tar : source_color = vec3(0.15, 0.14, 0.13);
uniform float damp : hint_range(0.0, 1.0) = 0.3;
uniform vec3 moss_tint : source_color = vec3(0.22, 0.27, 0.13);
group_uniforms;







group_uniforms city_walls;
uniform float city_walls = 0.0;
uniform sampler2D wall_render : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_render_n : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_stain : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_concrete : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_concrete_n : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec3 wall_render_mean = vec3(0.4732, 0.34, 0.2327);
uniform vec3 wall_concrete_mean = vec3(0.2574, 0.2248, 0.1568);

uniform float wall_grain : hint_range(0.0, 1.5) = 0.85;
uniform float wall_hue : hint_range(0.0, 1.0) = 0.15;


uniform float wall_craze : hint_range(0.0, 1.0) = 0.55;
uniform float wall_stains : hint_range(0.0, 1.0) = 0.5;
uniform float wall_flake : hint_range(0.0, 1.0) = 0.6;
uniform float wall_cracks : hint_range(0.0, 1.0) = 0.6;
uniform float wall_bump : hint_range(0.0, 2.0) = 0.9;
group_uniforms;









group_uniforms panel_skin;
uniform float panel_skin = 0.0;
uniform sampler2DArray skin_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray skin_normal : filter_linear_mipmap, repeat_enable;

uniform vec3 skin_mean = vec3(0.2363, 0.2278, 0.2151);

uniform vec2 skin_win = vec2(0.0, 40.0);
uniform vec2 skin_plain = vec2(40.0, 12.0);
uniform vec2 skin_pair = vec2(52.0, 36.0);
uniform vec2 skin_plinth = vec2(88.0, 5.0);
uniform vec2 skin_parapet = vec2(93.0, 8.0);
uniform vec2 skin_sheet = vec2(101.0, 5.0);
uniform vec2 skin_glass = vec2(106.0, 4.0);

uniform vec2 skin_sheet_m[8];

uniform float skin_grain : hint_range(0.0, 1.5) = 1.0;
uniform float skin_hue : hint_range(0.0, 1.0) = 0.65;


uniform float skin_base : hint_range(0.3, 1.2) = 0.72;
uniform vec3 skin_warm : source_color = vec3(1.0, 0.975, 0.93);


uniform float skin_soft : hint_range(0.0, 1.0) = 0.45;
uniform float skin_pale : hint_range(1.0, 2.0) = 1.18;

uniform float skin_dirt : hint_range(0.0, 2.0) = 1.0;
uniform float skin_bump : hint_range(0.0, 2.0) = 1.0;

uniform float skin_relief_far : hint_range(0.01, 0.3) = 0.06;

uniform float skin_foot : hint_range(0.0, 1.0) = 0.85;
uniform float skin_drawn : hint_range(0.0, 1.0) = 0.4;

uniform float skin_masonry : hint_range(0.0, 1.0) = 0.6;
uniform float skin_glass_tone : hint_range(0.0, 1.5) = 0.6;










uniform vec2 skin_roof = vec2(0.0, 0.0);
uniform vec2 skin_roof_grid = vec2(2.0, 4.0);
uniform vec2 skin_roof_m = vec2(11.49, 26.4);
uniform vec2 skin_snow = vec2(0.0, 0.0);
uniform float skin_snow_m = 3.2;

uniform vec2 roof_section = vec2(15.0, 12.0);

uniform float roof_tone : hint_range(0.5, 3.0) = 1.15;

uniform float roof_hue : hint_range(0.0, 1.0) = 0.5;
uniform float roof_bump : hint_range(0.0, 2.0) = 1.0;
uniform float roof_joint : hint_range(0.0, 1.0) = 0.55;


uniform float roof_snow_depth : hint_range(0.0, 1.0) = 0.40;
uniform float roof_snow_bare : hint_range(0.0, 0.6) = 0.12;
uniform float roof_snow_grey : hint_range(0.0, 1.0) = 0.42;
uniform float roof_snow_bump : hint_range(0.0, 2.0) = 1.0;
group_uniforms;














group_uniforms stairs;
uniform vec3 step_paint : source_color = vec3(0.47, 0.22, 0.15);

uniform vec3 step_paint_b : source_color = vec3(0.41, 0.18, 0.14);

uniform vec3 step_patch : source_color = vec3(0.86, 0.98, 1.08);
uniform float step_patch_share : hint_range(0.0, 1.0) = 0.4;
uniform float step_paint_b_share : hint_range(0.0, 1.0) = 0.35;

uniform vec3 step_bare : source_color = vec3(0.63, 0.61, 0.57);


uniform vec3 step_stone : source_color = vec3(0.56, 0.31, 0.20);
uniform vec3 step_edge : source_color = vec3(0.86, 0.82, 0.73);
uniform vec3 step_grime : source_color = vec3(0.12, 0.10, 0.09);

uniform float step_shade : hint_range(0.0, 0.5) = 0.17;

uniform float step_nosing : hint_range(0.0, 0.4) = 0.16;
uniform float step_back : hint_range(0.0, 1.0) = 0.55;

uniform float step_riser : hint_range(0.3, 1.0) = 0.64;
uniform float step_wear : hint_range(0.0, 1.0) = 0.75;


uniform vec2 step_lane = vec2(0.52, 0.34);
group_uniforms;















#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#else
#define TOPS
#endif
group_uniforms tops;
#ifdef TOPS
uniform sampler2DArray tops_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray tops_normal : filter_linear_mipmap_anisotropic, repeat_enable;
#endif
uniform float tops_on = 0.0;

uniform vec3 tops_m = vec3(20.0, 1.8, 2.0);

uniform vec3 tops_felt_mean = vec3(0.0434, 0.0377, 0.035);
uniform vec3 tops_concrete_mean = vec3(0.3557, 0.3185, 0.2626);
uniform vec3 tops_snow_mean = vec3(0.3854, 0.3849, 0.3947);


uniform vec3 tops_felt_col : source_color = vec3(0.25, 0.245, 0.24);
uniform float tops_felt_hue : hint_range(0.0, 1.0) = 0.6;
uniform float tops_felt_bump : hint_range(0.0, 2.0) = 1.0;
uniform float tops_felt_damp : hint_range(0.0, 1.0) = 0.5;
uniform float tops_felt_moss : hint_range(0.0, 1.0) = 0.0;

uniform vec3 tops_concrete_col : source_color = vec3(0.62, 0.615, 0.60);
uniform float tops_concrete_hue : hint_range(0.0, 1.0) = 0.35;
uniform float tops_concrete_bump : hint_range(0.0, 2.0) = 1.0;
uniform float tops_runs : hint_range(0.0, 1.0) = 0.55;


uniform float tops_snow_bump : hint_range(0.0, 2.0) = 0.8;
uniform float tops_drift : hint_range(0.0, 1.0) = 0.85;
uniform float tops_drift_m = 2.4;
uniform float tops_thin_soft : hint_range(0.02, 0.5) = 0.30;




uniform float tops_swell : hint_range(0.0, 3.0) = 1.4;
uniform float tops_ridge : hint_range(0.0, 1.0) = 0.5;
uniform float tops_whole : hint_range(-0.5, 1.0) = 0.32;
uniform float tops_speckle : hint_range(0.0, 1.0) = 0.35;


uniform vec2 tops_wind = vec2(-0.54, 0.84);
group_uniforms;

#ifdef PANEL_CUT
uniform float cut_y = 1.5;
uniform vec3 cap_col : source_color = vec3(0.10, 0.10, 0.10);


uniform float cut_low_shadow = 0.0;
#endif










#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#else
#ifdef PANEL_CUT
#ifndef NO_ROOMS
#define ROOMS
#endif
#endif
#endif
#ifdef ROOMS
group_uniforms rooms;
uniform sampler2DArray rooms_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float rooms_on = 0.0;

uniform float rooms_m = 2.0;
uniform float rooms_mean = 0.5;

uniform float rooms_detail : hint_range(0.0, 1.5) = 1.0;


uniform float rooms_kitchen_h = 1.2;
uniform float rooms_tile_white : hint_range(0.0, 1.0) = 0.45;

uniform float rooms_skirt_h = 0.07;
uniform float rooms_skirt_dark : hint_range(0.0, 1.0) = 0.38;
group_uniforms;



vec4 room_grain(vec2 q, vec2 gx, vec2 gy, int look, bool upright) {
	vec2 f = upright ? vec2(1.0, -1.0) : vec2(1.0);
	vec4 t = textureGrad(rooms_albedo, vec3(q * f / rooms_m, float(look - 1)), gx * f / rooms_m, gy * f / rooms_m);
	return vec4(mix(vec3(1.0), t.rgb / rooms_mean, rooms_detail), t.a);
}



vec3 room_wall(vec3 base, vec2 q, vec2 gx, vec2 gy, int look, bool upright, float hy, inout float rough) {
	if (look == 17) {
		bool tiled = hy < rooms_kitchen_h;
		vec4 g = room_grain(q, gx, gy, tiled ? 14 : 13, upright);
		rough = g.a;
		vec3 c = tiled ? mix(base, vec3(0.86, 0.87, 0.85), rooms_tile_white) : base;
		float cap = 1.0 - 0.12 * (1.0 - smoothstep(0.004, 0.016, abs(hy - rooms_kitchen_h)));
		return c * g.rgb * cap;
	}
	vec4 g = room_grain(q, gx, gy, look, upright);
	rough = g.a;
	if (upright && look != 16 && hy < rooms_skirt_h) {
		rough = 0.6;
		return base * (1.0 - rooms_skirt_dark) * mix(1.0, g.r, 0.3);
	}
	return base * g.rgb;
}



vec3 room_floor_base(vec3 base, int look) {
	if (look < 6 || look > 8) {
		return base;
	}
	vec3 stone = look == 6 ? vec3(0.50, 0.48, 0.44) : (look == 7 ? vec3(0.50, 0.49, 0.46) : vec3(0.60, 0.50, 0.40));
	vec3 lw = vec3(0.2126, 0.7152, 0.0722);
	return stone * (dot(base, lw) / dot(stone, lw));
}










#include "res://shaders/rooms_real.gdshaderinc"


vec3 room_floor_real(vec2 p, vec2 gx, vec2 gy, int side, vec3 paint, float storey, int seed_v, inout float rough, out vec2 tn,
		out float ao) {
	int look = side & 31;
	int level = (side >> 7) & 3;
	bool walled = level < 3;
	float lv = walled ? float(level) : 1.0;

	vec2 l = (side & 32) != 0 ? p.yx : p.xy;
	if ((side & 64) != 0) {
		l.y = roof_section.y - l.y;
	}
	float sec = floor(l.x / roof_section.x);
	float su = l.x - sec * roof_section.x;
	int col = su < 6.0 ? 0 : (su < 9.0 ? 1 : 2);
	int band = l.y < 5.0 ? 0 : (l.y < 7.4 ? 1 : 2);
	float rid = hash12(vec2(walled ? sec * 7.0 + float(col) + float(band) * 3.0 : 1.0, float(seed_v & 255) + storey * 11.0));
	if (band == 1) {

		rid = hash12(vec2(3.1, float(seed_v & 255) + storey * 11.0));
	}

	float dw = 4.0;
	if (walled) {
		float door = min(min(abs(su - 3.0), abs(su - 12.0)) - 0.62, abs(su - 7.5) - 1.2);
		float dv;
		if (band == 0) {
			dv = min(l.y - 0.16, door < 0.0 ? 4.0 : 4.9 - l.y);
		} else if (band == 1) {
			dv = door < 0.0 ? 4.0 : min(l.y - 5.1, 7.3 - l.y);
		} else {
			dv = min(11.84 - l.y, (door < 0.0 && col != 1) ? 4.0 : l.y - 7.5);
		}
		float du = 4.0;
		if (band != 1) {
			bool bay_w = band == 2 && ((int(sec) + seed_v) & 1) == 0 && l.y > 7.95 && l.y < 11.45;
			bool bay_e = band == 2 && ((int(sec) + seed_v) & 1) == 1 && l.y > 7.95 && l.y < 11.45;
			if (col == 0) {
				du = min(su - 0.1, bay_w ? 4.0 : 5.9 - su);
			} else if (col == 1) {
				du = min(bay_w ? 4.0 : su - 6.1, bay_e ? 4.0 : 8.9 - su);
			} else {
				du = min(bay_e ? 4.0 : su - 9.1, 14.9 - su);
			}
		}
		dw = max(min(du, dv), 0.0);
	}
	return room_floor_skin(p, gx, gy, look, lv, paint, rid, dw, rough, tn, ao);
}
#endif

varying vec3 w_pos;
varying vec3 w_nrm;
varying vec4 tint;
varying vec2 plane;
varying flat int v_kind;
varying flat int v_side;
varying flat int v_finish;
varying flat int v_seed;
varying flat int v_war;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	tint = COLOR;
	plane = UV;
	int code = int(UV2.x + 0.5);
	v_kind = code % 16;
	v_side = code / 16;
#ifdef ROOMS

	if (rooms_kit > 0.5 && (v_side & 512) != 0) {
		VERTEX = vec3(0.0);
	}
#endif

	if (v_kind == 2 || v_kind == 6 || v_kind == 11 || v_kind == 12) {
		v_side = v_side & 511;
	}
	int fs = int(UV2.y + 0.5);
	v_finish = (fs / 65536) % 8;
	v_war = fs / 65536 / 8;
	v_seed = fs % 65536;
}


float win_hash(int seed_v, int side, int col, int k) {
	uint h = uint(seed_v & 0xFFFF) * 73856093u;
	h = h ^ (uint(side + 1) * 19349663u);
	h = h ^ (uint(col + 7) * 83492791u);
	h = h ^ (uint(k + 3) * 2654435761u);
	h = h ^ (h >> 13u);
	h = h * 0x5BD1E995u;
	h = h ^ (h >> 15u);
	return float(h & 0xFFFFu) / 65535.0;
}





float burnt_share(int seed_v, int war) {
	return mix(burnt_lo, burnt_hi, float((seed_v >> 10) & 63) / 63.0) + float(war) * war_burnt;
}

float line_aa(float d, float w) {
	float fw = max(fwidth(d), 1e-4);
	return 1.0 - smoothstep(w - fw, w + fw, abs(d));
}








float pattern_fade(vec2 fw, vec2 cell) {
	if (!facade_aa) {
		return 0.0;
	}
	vec2 n = fw / cell;
	return smoothstep(0.08, 0.3, max(n.x, n.y));
}


vec3 desert_roof_col(vec2 p, vec2 fw, int seed_v, float fine, inout float rough) {
	vec3 grain = texture(roof_plate, p / 1.9).rgb / max(roof_plate_mean, vec3(0.05));
	grain = mix(vec3(1.0), grain, 0.42);
	vec3 col;

	if (float((seed_v >> 3) & 15) < 11.0) {
		float ts = 0.6;
		vec2 cell = floor(p / ts);
		vec2 f = fract(p / ts);
		float h = hash12(cell + vec2(float(seed_v & 255), 3.0));
		col = roof_tile * (0.86 + 0.24 * h);

		col = mix(col, roof_tile * vec3(0.84, 0.78, 0.72), step(0.92, h));

		float fade = pattern_fade(fw, vec2(ts));
		vec2 dg = min(f, 1.0 - f) * ts;
		float grout = 1.0 - smoothstep(0.007, 0.02, min(dg.x, dg.y));
		col = mix(col, col * 0.6, grout * (1.0 - fade) * 0.85);
		col *= 1.0 - fade * 0.07;

		float crk = step(0.955, hash12(cell + 7.7));
		float dl = abs(f.x - f.y * (0.4 + 0.6 * hash12(cell + 3.1)) - 0.2);
		col *= 1.0 - crk * (1.0 - smoothstep(0.008, 0.03, dl)) * (1.0 - fade) * 0.5;

		col = mix(col, roof_screed * 0.45, step(0.985, hash12(cell + 11.3)) * 0.9);
		rough = 0.9;
	} else {
		col = roof_screed * (0.9 + 0.12 * fine);

		float lap = fract(p.x + 0.05 * vnoise(p * 0.7));
		float seam = 1.0 - smoothstep(0.0, 0.04, lap);
		col = mix(col, col * 0.66, seam * (1.0 - pattern_fade(fw, vec2(1.0))) * 0.8);

		float newer = smoothstep(0.55, 0.6, fbm2(p * 0.17 + vec2(float(seed_v & 63))) * 0.5 + 0.5);
		col = mix(col, col * 1.16, newer * 0.6);
		col *= 0.9 + 0.14 * vnoise(p * vec2(2.3, 0.5) + vec2(float(seed_v & 7)));
		rough = 0.75;
	}
	col *= grain;

	float tar = smoothstep(0.82, 0.86, fbm2(p * vec2(0.9, 0.12) + vec2(float(seed_v & 31))) * 0.5 + 0.5);
	col = mix(col, roof_tar * (0.9 + 0.2 * fine), tar * 0.85);

	float pud = fbm2(p * 0.35 + vec2(17.0)) * 0.5 + 0.5;
	col *= 1.0 - (1.0 - smoothstep(0.0, 0.025, abs(pud - 0.68))) * 0.18;
	col = mix(col, col * 0.86, smoothstep(0.68, 0.74, pud) * 0.5);

	float drift = smoothstep(0.55, 0.75, fbm2(p * 0.09 + vec2(float(seed_v & 15))) * 0.5 + 0.5);
	col = mix(col, sand_tint * (0.92 + 0.12 * fine), clamp(drift * 0.75 + 0.08, 0.0, 1.0));
	return col;
}




float corner_crack(vec2 q, vec2 dir, float len, float seed_v, float px) {
	float t = dot(q, dir);
	if (t < 0.0 || t > len) {
		return 0.0;
	}
	vec2 nrm = vec2(-dir.y, dir.x);

	float wig = (vnoise(vec2(t * 4.3, seed_v)) - 0.5) * 0.16 * smoothstep(0.0, 0.35, t)
			+ (vnoise(vec2(t * 21.0, seed_v + 5.3)) - 0.5) * 0.028;
	float d = abs(dot(q, nrm) - wig);
	float taper = 1.0 - t / len;
	float w = mix(0.0012, 0.0045, taper);
	float core = clamp(w * 2.0 / max(px, w * 2.0), 0.0, 1.0) * (1.0 - smoothstep(w, w + px, d));
	float halo = (1.0 - smoothstep(0.0, 0.055 * (0.5 + taper), d)) * 0.45;
	return max(core, halo) * (1.0 - smoothstep(len * 0.7, len, t));
}





vec3 city_wall(vec2 p, vec2 fw, int finish, int seed_v, vec3 c, inout float rough, out vec2 tn, out float st) {

	vec2 off = vec2(float(seed_v & 255), float((seed_v >> 8) & 255)) * 0.371;
	vec2 up = vec2(p.x, -p.y);
	float px = max(max(fw.x, fw.y), 1e-4);


	st = texture(wall_stain, up / 6.5 + off * 1.31).r;
	float run = texture(wall_stain, vec2(up.x / 5.2, up.y / 24.0) + off.yx).r;
	vec4 cc = texture(wall_concrete, up / 2.16 + off.yx * 0.77);
	vec4 cn = texture(wall_concrete_n, up / 2.16 + off.yx * 0.77);
	vec3 cdet = cc.rgb / wall_concrete_mean;
	cdet = mix(vec3(dot(cdet, vec3(0.3, 0.59, 0.11))), cdet, wall_hue);
	vec2 c_tn = cn.rg * 2.0 - 1.0;
	if (finish == 7) {

		c *= mix(vec3(1.0), cdet, wall_grain);
		tn = c_tn * wall_bump;
		rough = clamp(mix(0.88, 1.0, cn.b), 0.0, 1.0);
	} else {


		vec2 uv1 = up / 4.0 + off;
		vec2 uv2 = up / 4.7 + off.yx + vec2(0.31, 0.57);
		float pick = smoothstep(0.3, 0.7, vnoise(p * 0.19 + off));
		vec4 nr = mix(texture(wall_render_n, uv1), texture(wall_render_n, uv2), pick);
		float hold = nr.a;



		float sy = p.y - floor(p.y / storey_h) * storey_h;
		float wx = p.x - (floor(p.x / pitch) + 0.5) * pitch;
		vec2 wq = vec2(abs(wx) - win_w * 0.5, abs(sy - (win_lo + win_hi) * 0.5) - (win_hi - win_lo) * 0.5);
		float wd = length(max(wq, vec2(0.0)));
		float win_k = step(0.62, hash12(vec2(floor(p.x / pitch), floor(p.y / storey_h)) + off));
		float foot = 1.0 - smoothstep(0.2, 1.8, p.y);
		float slab = (1.0 - smoothstep(0.0, 0.35, abs(sy - 0.1))) * step(0.7, hash12(vec2(floor(p.x / 6.0), floor(p.y / storey_h)) + off.yx));
		float patch_ = smoothstep(0.6, 0.86, fbm2(p * 0.11 + off.yx) * 0.5 + 0.5);
		float age_raw = 0.8 * foot + 0.9 * (1.0 - smoothstep(0.05, 0.75, wd)) * win_k + 0.6 * slab + patch_;
		float age = smoothstep(0.4, 0.8, age_raw + (0.5 - hold) * 0.15) * wall_flake / 0.6;
		age = clamp(age, 0.0, 1.0);


		vec4 soft = mix(texture(wall_render, uv1, 3.0), texture(wall_render, uv2, 3.0), pick);
		vec4 al = mix(texture(wall_render, uv1), texture(wall_render, uv2), pick);
		al = mix(soft, al, mix(0.22, 1.0, age));
		vec3 det = al.rgb / wall_render_mean;
		det = mix(vec3(dot(det, vec3(0.3, 0.59, 0.11))), det, wall_hue);
		c *= mix(vec3(1.0), det, wall_grain);
		c *= mix(1.0, al.a * al.a / 0.87, wall_craze * age);
		tn = (nr.rg * 2.0 - 1.0) * wall_bump * mix(0.3, 1.0, age);
		rough = clamp(mix(0.86, 0.98, nr.b), 0.0, 1.0);

		float th = 0.32 * age;
		float gone = 1.0 - smoothstep(th - 0.035, th + 0.035, hold);


		float course = floor(p.y / 0.2);
		vec2 bf = vec2(fract(p.x / 0.4 + mod(course, 2.0) * 0.5), fract(p.y / 0.2));
		float bj = max(1.0 - smoothstep(0.0, 0.05, min(bf.x, 1.0 - bf.x)), 1.0 - smoothstep(0.0, 0.1, min(bf.y, 1.0 - bf.y)));
		bj *= (1.0 - pattern_fade(fw, vec2(0.4, 0.2))) * (1.0 - smoothstep(th * 0.2, th * 0.6 + 1e-3, hold));
		vec3 coat = mix(block_col * cdet, c * 0.66, 0.35) * (0.95 - 0.25 * bj);

		float lip = smoothstep(th - 0.035, th + 0.01, hold) * (1.0 - smoothstep(th + 0.01, th + 0.11, hold));
		c *= 1.0 - 0.32 * lip * step(0.01, th);
		c = mix(c, coat, gone);
		tn = mix(tn, c_tn * wall_bump, gone);
		rough = mix(rough, 0.97, gone);



		float cr = 0.0;
		float row = floor(p.y / storey_h);
		float col = floor(p.x / pitch);
		float crack_far = 1.0 - smoothstep(0.035, 0.06, px);
		for (int j = 0; j < 8; j++) {
			if (crack_far <= 0.0) {
				break;
			}
			int k = j & 3;
			float sx = (k & 1) == 0 ? -1.0 : 1.0;
			float sv = k < 2 ? 1.0 : -1.0;

			float dr = j < 4 ? 0.0 : -sv;
			vec2 corner = vec2(sx * win_w * 0.5, (sv > 0.0 ? win_hi : win_lo) + dr * storey_h);
			vec2 q = vec2(wx, sy) - corner;
			if (dot(q, q) > 1.69 || q.x * sx < -0.1 || q.y * sv < -0.1 || row + dr < 0.0) {
				continue;
			}
			float h = hash12(vec2(col * 3.1 + float(k), (row + dr) * 1.7) + off);
			if (h > 0.34 * wall_cracks / 0.6) {
				continue;
			}
			float a = mix(0.85, 1.35, hash12(vec2(h * 91.0, col)));
			vec2 dir = vec2(sx * cos(a), sv * sin(a));
			float len = mix(0.45, 1.25, fract(h * 37.0));
			cr = max(cr, corner_crack(q, dir, len, h * 113.0, px));
		}
		c *= 1.0 - 0.6 * cr * crack_far * (1.0 - gone);
	}


	c *= 1.0 - wall_stains * 0.55 * (1.0 - smoothstep(0.2, 0.46, st));
	c *= 1.0 + wall_stains * 0.3 * (st - 0.5);
	c *= 1.0 - wall_stains * 0.38 * (1.0 - smoothstep(0.22, 0.46, run));
	return c;
}




vec3 skin_det(vec3 a, out float tone) {
	vec3 det = a / skin_mean;
	float t = dot(det, vec3(0.3, 0.59, 0.11));
	tone = min(mix(t, sqrt(max(t, 0.0)), skin_soft), skin_pale);
	return det * (tone / max(t, 0.02));
}






vec3 skin_wall(vec2 p, vec2 gx, vec2 gy, int finish, int seed_v, int side, vec3 c, inout float rough,
		out vec2 tn, out float tone) {
	vec2 cell = vec2(p.x / pitch, p.y / storey_h);
	float col_i = floor(cell.x);
	float row_i = floor(cell.y);

	vec2 q = vec2(cell.x - col_i, 1.0 - (cell.y - row_i));
	float sd = float(seed_v & 255);
	float h = hash12(vec2(col_i * 7.31 + sd, row_i * 3.73 + float(side) * 17.0));
	float h2 = fract(h * 91.7);
	float layer = 0.0;
	float flip = 0.0;
	if (side <= 1) {


		float foul = clamp(float((seed_v >> 3) & 31) / 31.0 * skin_dirt, 0.0, 1.0);
		layer = skin_win.x + min(floor(pow(h, mix(2.6, 0.85, foul)) * skin_win.y), skin_win.y - 1.0);
		flip = step(0.5, h2);
	} else if (h2 < 0.22) {

		layer = skin_plain.x + min(floor(h * skin_plain.y), skin_plain.y - 1.0);
		flip = step(0.5, fract(h * 57.0));
	} else {

		float pc = floor(col_i * 0.5);
		float hp = hash12(vec2(pc * 5.17 + sd, row_i * 2.31 + float(side) * 13.0));
		float pairs = floor(skin_pair.y * 0.5);
		layer = skin_pair.x + min(floor(pow(hp, 1.5) * pairs), pairs - 1.0) * 2.0 + (col_i - pc * 2.0);
	}
	if (flip > 0.5) {
		q.x = 1.0 - q.x;
	}
	vec3 a = textureGrad(skin_albedo, vec3(q, layer), gx, gy).rgb;



	float px_m = max(length(gx), length(gy)) * pitch;
	float near = 1.0 - smoothstep(skin_relief_far * 0.5, skin_relief_far, px_m);
	vec3 nr = vec3(0.5, 0.5, 0.86);
	if (near > 0.0) {
		nr = mix(nr, textureGrad(skin_normal, vec3(q, layer), gx, gy).rgb, near);
	}
	vec3 det = skin_det(a, tone);
	tn = (nr.rg * 2.0 - 1.0) * skin_bump;
	tn.x *= 1.0 - 2.0 * flip;
	if (finish >= 3) {

		c *= mix(1.0, clamp(tone, 0.25, 1.15), skin_masonry * skin_grain);
		tn *= 0.35;
	} else {
		c *= skin_base * skin_warm * mix(vec3(1.0), mix(vec3(tone), det, skin_hue), skin_grain);
		rough = clamp(mix(0.72, 1.0, nr.b), 0.0, 1.0);
	}

	if (p.y < 1.0 && skin_plinth.y > 0.5 && skin_foot > 0.0) {
		float fl = skin_plinth.x + min(floor(hash12(vec2(col_i * 3.3 + sd, 9.1)) * skin_plinth.y), skin_plinth.y - 1.0);
		vec3 f = textureGrad(skin_albedo, vec3(q.x, 1.0 - p.y, fl), gx, gy * storey_h).rgb / skin_mean;
		c *= mix(vec3(1.0), mix(vec3(dot(f, vec3(0.3, 0.59, 0.11))), f, skin_hue), skin_foot * (1.0 - smoothstep(0.6, 1.0, p.y)));
	}
	return c;
}


vec3 facade(vec2 p, vec2 fw, int finish, int seed_v, int side, inout float rough, out float joint_k) {
	joint_k = 0.0;
	vec3 base = panel_white;
	if (finish == 1) {
		base = panel_grey;
	} else if (finish == 2) {
		base = panel_cream;
	}
	float col_i = floor(p.x / pitch);
	float row_i = floor(p.y / storey_h);

	float ph = hash12(vec2(col_i * 1.7 + float(seed_v & 255), row_i * 3.1 + float(side)));
	vec3 c = base * (0.93 + 0.10 * ph);
	c = mix(c, c * vec3(1.02, 0.99, 0.95), hash12(vec2(col_i, row_i + 9.0)) * 0.6);
	if (finish == 3 || finish == 4) {

		vec3 bc = finish == 3 ? brick_sand : brick_red;
		vec3 mc = vec3(0.62, 0.60, 0.56) * (finish == 3 ? 0.95 : 0.85);
		float course = floor(p.y / 0.077);
		float off = mod(course, 2.0) * 0.5;
		float bi = floor(p.x / 0.25 + off);
		float bv = hash12(vec2(bi, course));
		c = bc * (0.86 + 0.22 * bv);
		float mx = fract(p.x / 0.25 + off);
		float my = fract(p.y / 0.077);
		float mortar = max(1.0 - smoothstep(0.0, 0.05, mx) * smoothstep(1.0, 0.95, mx),
			1.0 - smoothstep(0.0, 0.12, my) * smoothstep(1.0, 0.88, my));
		c = mix(c, mc, mortar * 0.75);


		c = mix(c, mix(bc * 0.97, mc, 0.16 * 0.75), pattern_fade(fw, vec2(0.25, 0.077)));

		float sy = p.y - row_i * storey_h;
		float lintel = step(win_hi, sy) * step(sy, win_hi + 0.22);
		if (facade_aa) {
			lintel = clamp(min(sy - win_hi, win_hi + 0.22 - sy) / max(fw.y, 1e-4) + 0.5, 0.0, 1.0);
		}
		c = mix(c, concrete * 1.08, lintel * 0.85);
		rough = 0.92;
	} else if (finish == 5) {

		vec2 tc = floor(p / 0.15);
		vec2 tf = fract(p / 0.15);
		float tv = hash12(tc + float(seed_v & 63));
		c = tile_col * (0.92 + 0.12 * tv);
		float grout = max(1.0 - smoothstep(0.0, 0.08, tf.x) * smoothstep(1.0, 0.92, tf.x),
			1.0 - smoothstep(0.0, 0.08, tf.y) * smoothstep(1.0, 0.92, tf.y));
		c = mix(c, vec3(0.45, 0.45, 0.43), grout * 0.6);

		c = mix(c, mix(tile_col * 0.98, vec3(0.45, 0.45, 0.43), 0.16 * 0.6), pattern_fade(fw, vec2(0.15)));

		float off_p = smoothstep(0.58, 0.66, fbm2(p * 0.35 + float(seed_v & 31)) * 0.5 + 0.5);
		c = mix(c, concrete * 0.95, off_p);
		rough = mix(0.45, 0.9, off_p);
	} else if (finish == 6) {

		int pick = (seed_v / 7) % 4;
		vec3 rc = pick == 0 ? render_a : (pick == 1 ? render_b : (pick == 2 ? render_c : render_d));
		c = rc * (0.94 + 0.08 * fbm2(p * 0.42 + float(seed_v & 63)));
		float mend = smoothstep(0.55, 0.62, fbm2(p * 0.16 + vec2(float(seed_v & 31), 3.0)) * 0.5 + 0.5);
		c = mix(c, rc * vec3(1.05, 1.03, 1.0), mend * 0.6);
		rough = 0.95;
	} else if (finish == 7) {


		float course = floor(p.y / 0.2);
		float boff = mod(course, 2.0) * 0.5;
		c = block_col * (0.88 + 0.16 * hash12(vec2(floor(p.x / 0.4 + boff), course)));
		float bmx = fract(p.x / 0.4 + boff);
		float bmy = fract(p.y / 0.2);
		float bmortar = max(1.0 - smoothstep(0.0, 0.04, bmx) * smoothstep(1.0, 0.96, bmx),
			1.0 - smoothstep(0.0, 0.08, bmy) * smoothstep(1.0, 0.92, bmy));
		c = mix(c, block_col * 0.72, bmortar * 0.6);
		c = mix(c, block_col * 0.95, pattern_fade(fw, vec2(0.4, 0.2)));
		float bsy = p.y - row_i * storey_h;
		float beam = 1.0 - smoothstep(0.30, 0.34, bsy);
		float cx = abs(p.x - floor(p.x / (pitch * 2.0) + 0.5) * pitch * 2.0);
		float colm = 1.0 - smoothstep(0.18, 0.22, cx);
		c = mix(c, bare_frame * (0.92 + 0.1 * hash12(vec2(row_i, floor(p.x / (pitch * 2.0))))), max(beam, colm));
		rough = 0.96;
	} else {
		rough = 0.9;
	}
	if (finish <= 2 || finish == 5) {

		float jx = p.x - floor(p.x / pitch + 0.5) * pitch;
		float jy = p.y - floor(p.y / storey_h + 0.5) * storey_h;
		float j = max(line_aa(jx, 0.018), line_aa(jy, 0.020));
		joint_k = j;
		c = mix(c, joint_col, j * 0.85);
		c *= 1.0 + 0.05 * line_aa(jy - 0.04, 0.012);
	}
	return c;
}

void fragment() {


	vec2 p_fw = fwidth(plane);


	vec3 d_px = dFdx(w_pos);
	vec3 d_py = dFdy(w_pos);
	vec2 d_ux = dFdx(plane);
	vec2 d_uy = dFdy(plane);
#ifdef PANEL_CUT






	if (w_pos.y > cut_y && (!IN_SHADOW_PASS || cut_low_shadow > 0.5)) {
		discard;
	}
#endif
	int kind = v_kind;
	vec3 n = normalize(w_nrm);
	float outside = tint.a;
	vec3 col = vec3(0.5);
	float rough = 0.9;
	float metal = 0.0;
	float spec = 0.4;
	vec2 p = plane;
	float big = 0.0;
	float fine = 0.0;
	bool room_face = false;
	float room_ao = 1.0;
#ifdef ROOMS

	room_face = rooms_real > 0.5 && (((kind == 2 || kind == 3) && v_side > 0) || kind == 9 || (kind == 5 && outside < 0.15 && n.y > 0.5));
#endif
	if (!room_face) {
		big = fbm2(w_pos.xz * 0.11 + vec2(w_pos.y * 0.07));
		fine = fbm2(p * 3.7 + vec2(float(v_seed & 127)));
	}

	vec2 bump_tn = vec2(0.0);
	bool bumped = false;
	float wall_st = 0.5;


	float roof_cover = -1.0;
	float roof_thin = 0.0;
	float roof_crust = 0.5;
	vec2 roof_crust_n = vec2(0.0);

	vec3 rub_wn = n;
	bool rub_bumped = false;
	float rub_h = 0.5;

	if (kind == 0) {
		float jk;
		col = facade(p, p_fw, v_finish, v_seed, v_side, rough, jk);

		if (city_walls > 0.5 && v_finish >= 6) {
			col = city_wall(p, p_fw, v_finish, v_seed, col, rough, bump_tn, wall_st);
			bumped = true;
		}


		float drawn = 1.0;
		if (panel_skin > 0.5 && v_finish <= 5) {
			vec2 grid = vec2(pitch, storey_h);
			col = skin_wall(p, d_ux / grid, d_uy / grid, v_finish, v_seed, v_side, col, rough, bump_tn, wall_st);
			wall_st = clamp(wall_st * 0.5, 0.0, 1.0);
			bumped = true;
			drawn = skin_drawn;
		}
		float sy = p.y - floor(p.y / storey_h) * storey_h;
		float row = floor(p.y / storey_h);

		float foot = 1.0 - smoothstep(0.0, 1.6, p.y);
		col *= 1.0 - grime * drawn * (0.18 * foot + 0.10 * (big * 0.5 + 0.5));

		float wx = p.x - (floor(p.x / pitch) + 0.5) * pitch;
		float under = sy < win_lo ? 1.0 : 0.0;
		float streak_x = smoothstep(win_w * 0.5 + 0.10, win_w * 0.5 - 0.15, abs(wx))
			* (0.5 + 0.5 * vnoise(vec2(p.x * 9.0, 0.5)));
		float streak_y = under * (1.0 - smoothstep(0.0, win_lo, win_lo - sy));
		col *= 1.0 - streaks * drawn * 0.22 * streak_x * streak_y * outside;


		float run_n = vnoise(vec2(p.x * 2.6 + float(v_seed & 63), 0.37));
		float run_k = smoothstep(0.55, 0.92, run_n) * (0.45 + 0.55 * vnoise(vec2(p.x * 7.0, p.y * 0.15)));
		col *= 1.0 - streaks * drawn * 0.16 * run_k * outside;


		if (v_side <= 1) {
			float colw = floor(p.x / pitch);
			float share = burnt_share(v_seed, v_war);
			float plume = 0.0;
			for (int dk = 0; dk <= 1; dk++) {
				float k = row - float(dk);
				if (k < 0.0) {
					continue;
				}
				if (win_hash(v_seed, v_side, int(colw), int(k)) >= share) {
					continue;
				}
				float h = p.y - (k * storey_h + win_hi);
				if (h < -0.05 || h > 2.9) {
					continue;
				}
				float spread = win_w * 0.5 * (0.85 + 0.55 * clamp(h, 0.0, 2.2))
					* (0.9 + 0.25 * vnoise(vec2(p.y * 2.3, colw)));
				float across = 1.0 - smoothstep(spread * 0.55, spread, abs(wx));
				float up = pow(clamp(1.0 - h / 2.8, 0.0, 1.0), 1.25);
				plume = max(plume, across * up * (0.75 + 0.35 * fine));
			}

			plume *= bumped ? 0.72 + 0.56 * (1.0 - wall_st) : 1.0;
			col = mix(col, soot_col, clamp(plume * soot, 0.0, 0.92));
			rough = mix(rough, 0.95, plume);
		}


		float scorch = 1.0 - tint.r;
		if (scorch > 0.003) {
			float streak = vnoise(vec2(p.x * 3.3 + float(v_seed & 31), p.y * 0.45));
			float k_s = clamp(scorch * (0.7 + 0.55 * streak) * (0.85 + 0.3 * fine), 0.0, 0.97);
			col = mix(col, soot_col * (0.7 + 0.8 * fine), k_s);
			rough = mix(rough, 1.0, k_s);
		}
	} else if (kind == 2) {
#ifdef ROOMS


		if (room_face) {
			float rhy = fract(w_pos.y / storey_h) * storey_h;


			bool zb = (v_side & 32) != 0;
			bool along_u = zb ? abs(n.x) > 0.5 : abs(n.z) > 0.5;
			float dc;
			if (along_u) {
				float su = p.x - floor(p.x / roof_section.x) * roof_section.x;
				dc = min(min(abs(su), abs(su - 15.0)), min(abs(su - 6.0), abs(su - 9.0))) - 0.1;
			} else {
				float vv = (v_side & 64) != 0 ? roof_section.y - p.x : p.x;
				dc = min(min(abs(vv), abs(vv - 5.0)), min(abs(vv - 7.4), abs(vv - 12.0))) - 0.13;
			}
			if (abs(n.y) < 0.5) {
				col = room_wall_real(p, d_ux, d_uy, v_side, tint.rgb, rhy, max(dc, 0.0), rough, bump_tn, room_ao);
				bumped = true;
			} else {
				col = tint.rgb * 0.8;
			}
		} else if (rooms_on > 0.5 && v_side > 0) {
			float hy = fract(w_pos.y / storey_h) * storey_h;
			col = room_wall(tint.rgb, p, d_ux, d_uy, v_side & 31, abs(n.y) < 0.5, hy, rough);
			col *= 0.915 + 0.04 * fine;
			col *= 1.0 - 0.10 * (1.0 - smoothstep(rooms_skirt_h, 0.35, hy)) * step(abs(n.y), 0.5);
		} else
#endif
		{

		col = tint.rgb;
		float stripe = 0.5 + 0.5 * sin(p.x * 18.0);
		col *= 0.96 + 0.05 * stripe * step(0.4, hash12(vec2(float(v_seed & 15), floor(p.y * 0.0) + tint.r * 31.0)));
		col *= 0.92 + 0.08 * fine;
		col *= 1.0 - 0.18 * (1.0 - smoothstep(0.0, 0.35, fract(w_pos.y / storey_h) * storey_h));
		rough = 0.92;
		}
	} else if (kind == 3) {
#ifdef ROOMS


		if (room_face) {
			col = room_floor_real(p, d_ux, d_uy, v_side, tint.rgb, floor(w_pos.y / storey_h + 0.1), v_seed, rough, bump_tn, room_ao);
			bumped = true;
		} else if (rooms_on > 0.5 && v_side > 0) {
			vec4 g = room_grain(p, d_ux, d_uy, v_side & 31, false);
			col = room_floor_base(tint.rgb, v_side & 31) * g.rgb * (0.87 + 0.07 * fine);
			col = mix(col, vec3(0.55, 0.53, 0.50), 0.22 * smoothstep(0.1, 0.7, big * 0.5 + 0.5));
			rough = g.a;
		} else
#endif
		{

		col = tint.rgb * (0.85 + 0.15 * fine);
		float boards = step(0.5, fract(p.x * 4.0)) * 0.04;
		col *= 1.0 - boards;
		col = mix(col, vec3(0.55, 0.53, 0.50), 0.22 * smoothstep(0.1, 0.7, big * 0.5 + 0.5));
		rough = 0.85;
		}
	} else if (kind == 4) {

		col = ceiling_col * (0.93 + 0.07 * fine) * tint.rgb;
		rough = 0.95;
	} else if (kind == 5) {
		col = concrete * (0.88 + 0.14 * fine) * (0.95 + 0.08 * big);
		rough = 0.93;
		bool top_done = false;
#ifdef ROOMS
		if (room_face) {

			RoomTex ct = room_tex(p, d_ux, d_uy, 10, vec2(1.0));
			col = ct.rgb * 1.15;
			rough = ct.rough;
			bump_tn = vec2(ct.nxy.x, -ct.nxy.y) * rooms_bump;
			bumped = true;
			top_done = true;
		}
#endif
#ifdef TOPS



		if (tops_on > 0.5 && v_side == 1 && outside > 0.5) {
			top_done = true;
			vec2 cs = vec2(float(v_seed & 63) * 0.173, float((v_seed >> 6) & 63) * 0.291);
			vec2 cq = vec2(p.x, -p.y) / tops_m.y + cs;
			vec2 cgx = vec2(d_ux.x, -d_ux.y) / tops_m.y;
			vec2 cgy = vec2(d_uy.x, -d_uy.y) / tops_m.y;
			vec4 ca = textureGrad(tops_albedo, vec3(cq, 1.0), cgx, cgy);
			vec3 cd = ca.rgb / tops_concrete_mean;
			col = tops_concrete_col * mix(vec3(dot(cd, vec3(0.2126, 0.7152, 0.0722))), cd, tops_concrete_hue);


			col *= mix(0.74, 1.06, ca.a) * clamp(tint.r / 0.66, 0.78, 1.25);
			col *= 0.86 + 0.18 * big;
			if (abs(n.y) < 0.5) {



				float hrel = tint.b < 0.05 ? tint.g : 0.5;
				float rn = vnoise(vec2(p.x * 3.4 + float(v_seed & 31), 0.71));
				float rk = smoothstep(0.50, 0.84, rn) * (0.45 + 0.55 * vnoise(vec2(p.x * 9.0, p.y * 0.6)));
				col *= 1.0 - tops_runs * 0.42 * rk * mix(0.4, 1.0, hrel);
				col *= 1.0 - tops_runs * 0.34 * (1.0 - smoothstep(0.0, 0.3, hrel)) * (0.7 + 0.3 * fine);
			}
			vec4 cn = textureGrad(tops_normal, vec3(cq, 1.0), cgx, cgy);
			bump_tn = (cn.rg * 2.0 - 1.0) * tops_concrete_bump;
			bumped = true;
			rough = clamp(mix(0.78, 1.0, cn.b), 0.0, 1.0);
		}
#endif



		if (!top_done && panel_skin > 0.5 && skin_plain.y > 0.5 && skin_roof.y > 0.5 && outside > 0.5 && style != 1) {
			vec2 cgrid = vec2(pitch, storey_h);
			vec2 cq = p / cgrid;
			vec2 ci = floor(cq);
			float cl = skin_plain.x + min(floor(hash12(ci * vec2(7.31, 3.73) + float(v_seed & 255)) * skin_plain.y),
					skin_plain.y - 1.0);
			float ctone;
			vec3 cdet = skin_det(textureGrad(skin_albedo, vec3(cq - ci, cl), d_ux / cgrid, d_uy / cgrid).rgb, ctone);
			col *= mix(vec3(ctone), cdet, skin_hue);
		}

		if (!top_done && city_walls > 0.5 && style == 1 && outside > 0.5) {
			vec2 cu = vec2(p.x, -p.y) / 2.16 + vec2(float(v_seed & 63) * 0.29);
			vec3 cd = texture(wall_concrete, cu).rgb / wall_concrete_mean;
			col *= mix(vec3(1.0), mix(vec3(dot(cd, vec3(0.3, 0.59, 0.11))), cd, wall_hue), wall_grain);
			bump_tn = (texture(wall_concrete_n, cu).rg * 2.0 - 1.0) * wall_bump * 0.8;
			bumped = true;
		}
	} else if (kind == 6) {

		col = tint.rgb * (0.8 + 0.3 * fine);
		rough = 0.8;
#ifdef ROOMS

		if (rooms_on > 0.5 && v_side > 0) {
			vec4 g = room_grain(p, d_ux, d_uy, v_side & 31, abs(n.y) < 0.5);
			col = tint.rgb * g.rgb * (0.89 + 0.12 * fine);
			rough = g.a;
		}
#endif
	} else if (kind == 7 && style == 1 && desert_roof > 0.5) {

		col = desert_roof_col(p, p_fw, v_seed, fine, rough);
		col *= mix(vec3(1.0), tint.rgb, 0.75 + 0.25 * fine);
#ifdef TOPS


		if (tops_on > 0.5) {
			float dm = tops_m.y * 1.4;
			vec2 dq = vec2(p.x, -p.y) / dm + vec2(float(v_seed & 63) * 0.21);
			vec2 dgx = vec2(d_ux.x, -d_ux.y) / dm;
			vec2 dgy = vec2(d_uy.x, -d_uy.y) / dm;
			vec4 da = textureGrad(tops_albedo, vec3(dq, 1.0), dgx, dgy);
			float dl = dot(da.rgb / tops_concrete_mean, vec3(0.2126, 0.7152, 0.0722));

			col *= mix(1.0, clamp(dl, 0.65, 1.35), 0.95) * mix(0.78, 1.05, da.a);
			vec4 dnm = textureGrad(tops_normal, vec3(dq, 1.0), dgx, dgy);
			bump_tn = (dnm.rg * 2.0 - 1.0) * 1.2;
			bumped = true;
		}
#endif
#ifdef TOPS
	} else if (kind == 7 && tops_on > 0.5) {



		vec2 ub = (v_side & 1) == 1 ? p.yx : p.xy;
		vec2 ubx = (v_side & 1) == 1 ? d_ux.yx : d_ux.xy;
		vec2 uby = (v_side & 1) == 1 ? d_uy.yx : d_uy.xy;
		float sec = floor(ub.x / roof_section.x);
		float fu = ub.x / roof_section.x - sec;
		float sd = float(v_seed & 1023);
		vec2 fh = hash22(vec2(sec + 3.7, sd));
		float flip = fh.y < 0.5 ? 1.0 : -1.0;
		vec2 fq = vec2(ub.x * flip, ub.y) / tops_m.x + fh * 7.0;
		vec2 fgx = vec2(ubx.x * flip, ubx.y) / tops_m.x;
		vec2 fgy = vec2(uby.x * flip, uby.y) / tops_m.x;
		vec4 fa = textureGrad(tops_albedo, vec3(fq, 0.0), fgx, fgy);
		vec3 fd = fa.rgb / tops_felt_mean;
		col = tops_felt_col * mix(vec3(dot(fd, vec3(0.2126, 0.7152, 0.0722))), fd, tops_felt_hue);


		int nsec = v_side >> 2;
		bool yard_hi = ((v_side >> 1) & 1) == 1;
		float blen = float(max(nsec, 1)) * roof_section.x;
		float d_long = min(ub.y, roof_section.y - ub.y) - 0.16;
		float d_end = nsec > 0 ? min(ub.x, blen - ub.x) - 0.16 : 1.0e3;
		float su = ub.x - sec * roof_section.x;
		float vy = yard_hi ? roof_section.y - ub.y : ub.y;
		vec2 hc = vec2(su - 7.5, vy - 2.55);
		vec2 hq = abs(hc) - vec2(1.7, 2.75);
		float d_hut = length(max(hq, 0.0)) + min(max(hq.x, hq.y), 0.0);
		float d_wall = min(min(d_long, d_end), d_hut);
		vec2 g_wall = vec2(0.0, ub.y < roof_section.y * 0.5 ? 1.0 : -1.0);
		if (d_end < d_long) {
			g_wall = vec2(ub.x < blen * 0.5 ? 1.0 : -1.0, 0.0);
		}
		if (d_hut < min(d_long, d_end)) {
			vec2 gq = hq.x > hq.y ? vec2(sign(hc.x), 0.0) : vec2(0.0, sign(hc.y));
			if (hq.x > 0.0 && hq.y > 0.0) {
				gq = normalize(hq) * sign(hc);
			}
			g_wall = vec2(gq.x, yard_hi ? -gq.y : gq.y);
		}

		float low = (1.0 - smoothstep(0.16, 0.5, fa.a)) * smoothstep(0.30, 0.70, vnoise(w_pos.xz * 0.19 + sd * 0.013)
				* 0.7 + big * 0.3 + 0.12);

		low = max(low, (1.0 - smoothstep(0.0, 0.7, d_wall)) * 0.55 * step(0.0, d_wall));
		col *= 1.0 - 0.38 * tops_felt_damp * low;
		if (tops_felt_moss > 0.0) {
			float moss = low * smoothstep(0.35, 0.75, fbm2(w_pos.xz * 0.6 + vec2(sd * 0.01)) * 0.5 + 0.5);
			col = mix(col, col * moss_tint * 3.2, clamp(moss * tops_felt_moss, 0.0, 0.85));
		}

		float jd = min(fu, 1.0 - fu) * roof_section.x;
		col *= 1.0 - roof_joint * (1.0 - smoothstep(0.03, 0.07, jd));
		vec4 fnm = textureGrad(tops_normal, vec3(fq, 0.0), fgx, fgy);

		vec2 ft = vec2((fnm.r * 2.0 - 1.0) * flip, -(fnm.g * 2.0 - 1.0)) * tops_felt_bump * (1.0 - 0.6 * low);
		bump_tn = (v_side & 1) == 1 ? ft.yx : ft;
		bumped = true;
		rough = clamp(mix(0.55, 1.0, fnm.b) - 0.4 * low * tops_felt_damp, 0.08, 1.0);


		if (style == 2 && outside > 0.5) {
			vec2 wq = w_pos.xz;
			vec2 wd = normalize(tops_wind + vec2(1.0e-4));
			vec2 wx = vec2(-wd.y, wd.x);
			float mid = vnoise(wq * 0.29 + vec2(float(v_seed & 63))) - 0.5;

			float streak = vnoise(vec2(dot(wq, wx) * 0.75, dot(wq, wd) * 0.09) + 5.3) - 0.5;
			float depth = roof_snow_depth + tops_whole + 0.60 * big + 0.50 * mid + 0.25 * streak;


			vec2 gw = (v_side & 1) == 1 ? g_wall.yx : g_wall;
			float lee = smoothstep(-0.6, 0.6, dot(gw, wd));
			float reach = tops_drift_m * (0.55 + 0.9 * vnoise(wq * 0.31 + vec2(7.3, 1.1))) * mix(0.7, 1.25, lee);
			float bs = clamp(max(d_wall, 0.0) / reach, 0.0, 1.0);
			float bsm = bs * bs * (3.0 - 2.0 * bs);
			float bamp = tops_drift * mix(0.65, 1.15, lee);
			float bank = (1.0 - bsm) * (1.0 - bsm) * bamp;
			depth += 0.95 * bank;
			float c0 = smoothstep(roof_snow_bare, roof_snow_bare + 0.30, depth + 0.20 * (vnoise(wq * 1.1 + 2.7) - 0.5));
			vec2 sq = wq / tops_m.z;
			vec4 sa = texture(tops_albedo, vec3(sq, 2.0));



			float tk = tops_thin_soft;
			float grain = smoothstep((1.0 - sa.a) - tk, (1.0 - sa.a) + tk, c0 * (1.0 + 2.0 * tk) - tk);
			float edge = smoothstep(0.42, 0.58, c0 + (vnoise(wq * 3.3 + vec2(1.9, 8.2)) - 0.5) * 0.5);
			roof_cover = mix(edge, grain, tops_speckle);
			roof_thin = 1.0 - smoothstep(roof_snow_bare + 0.08, roof_snow_bare + 0.48, depth);


			vec4 sn = texture(tops_normal, vec3(sq, 2.0));
			vec2 sq2 = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * wq / (tops_m.z * 4.4) + vec2(0.31, 0.77);
			vec4 sa2 = texture(tops_albedo, vec3(sq2, 2.0));
			vec4 sn2 = texture(tops_normal, vec3(sq2, 2.0));
			float calm = 1.0 - 0.6 * clamp(bank, 0.0, 1.0);
			vec2 sg = vec2(sn.r * 2.0 - 1.0, -(sn.g * 2.0 - 1.0)) * tops_snow_bump * 0.6 * calm;
			vec2 sg2 = mat2(vec2(0.8, -0.6), vec2(0.6, 0.8)) * vec2(sn2.r * 2.0 - 1.0, -(sn2.g * 2.0 - 1.0)) * tops_swell * calm;

			vec2 rq = vec2(dot(wq, wd) * 0.32, dot(wq, wx) * 1.5) + vec2(float(v_seed & 31) * 0.7);
			float r_a = vnoise(rq + vec2(0.0, 0.12));
			float r_b = vnoise(rq - vec2(0.0, 0.12));
			vec2 sr = wx * ((r_a - r_b) * 1.5 * tops_ridge * calm);
			float dbank = -2.0 * (1.0 - bsm) * 6.0 * bs * (1.0 - bs) / max(reach, 0.1) * bamp;
			vec2 slope = g_wall * (0.34 * dbank);
			vec2 tilt = -((v_side & 1) == 1 ? slope.yx : slope);
			roof_crust_n = sg + sg2 + sr + tilt;

			float sl = dot(sa2.rgb / tops_snow_mean, vec3(0.2126, 0.7152, 0.0722));
			roof_crust = clamp(0.6 + (sl - 1.0) * 1.2 + (r_a + r_b - 1.0) * 0.35 * tops_ridge + 0.25 * bank, 0.0, 1.0);
		}

		col *= mix(vec3(1.0), tint.rgb, 0.75 + 0.25 * fine);
#endif
	} else if (kind == 7 && panel_skin > 0.5 && skin_roof.y > 0.5) {

		if (style == 2 && outside > 0.5 && skin_snow.y > 0.5) {
			vec2 wq = w_pos.xz;
			float mid = vnoise(wq * 0.29 + vec2(float(v_seed & 63))) - 0.5;

			float streak = vnoise(vec2(wq.x * 0.09, wq.y * 0.75) + 5.3) - 0.5;
			float depth = roof_snow_depth + 0.60 * big + 0.50 * mid + 0.25 * streak;
			float rag = vnoise(wq * 1.1 + 2.7) - 0.5;
			roof_cover = smoothstep(roof_snow_bare, roof_snow_bare + 0.08, depth + 0.32 * rag + 0.03 * fine);
			roof_thin = 1.0 - smoothstep(roof_snow_bare + 0.08, roof_snow_bare + 0.48, depth);



			vec2 su = wq / skin_snow_m;
			vec3 c1 = texture(skin_normal, vec3(su, skin_snow.x)).rgb;
			vec2 cn = (c1.rg * 2.0 - 1.0) * 0.75;
			roof_crust = c1.b;
			if (max(p_fw.x, p_fw.y) < 0.045) {
				vec3 c2 = texture(skin_normal, vec3(su * 2.7 + vec2(0.53, 0.19), skin_snow.x)).rgb;
				cn += (c2.rg * 2.0 - 1.0) * 0.45;
				roof_crust = 0.75 * roof_crust + 0.25 * c2.b;
			}

			roof_crust_n = cn * roof_snow_bump * clamp(0.65 + 0.9 * mid, 0.25, 1.0);
		}
		col = roof_col;
		rough = 0.85;
		if (roof_cover * snow_lie < 0.985) {

			vec2 ub = (v_side & 1) == 1 ? p.yx : p.xy;
			vec2 ubx = (v_side & 1) == 1 ? d_ux.yx : d_ux.xy;
			vec2 uby = (v_side & 1) == 1 ? d_uy.yx : d_uy.xy;
			float sec = floor(ub.x / roof_section.x);
			float fu = ub.x / roof_section.x - sec;
			float fv = clamp(ub.y / roof_section.y, 0.0, 0.9999);
			float sd = float(v_seed & 1023);
			float h1 = hash12(vec2(sec + 3.7, sd));
			float h2 = hash12(vec2(sec + 11.1, sd + 9.1));

			float span = min(roof_section.x / skin_roof_m.y, 1.0);
			float s_al = h2 < 0.5 ? 1.0 : -1.0;
			float s_ac = fract(h2 * 2.0) < 0.5 ? 1.0 : -1.0;
			float along = h1 * (1.0 - span) + (s_al > 0.0 ? fu : 1.0 - fu) * span;
			float across = s_ac > 0.0 ? fv : 1.0 - fv;
			vec2 sc = vec2(across, along) * skin_roof_grid;
			vec2 cell = min(floor(sc), skin_roof_grid - 1.0);

			vec2 f = (sc - cell) * (254.0 / 256.0) + 1.0 / 256.0;
			float layer = skin_roof.x + cell.y * skin_roof_grid.x + cell.x;
			vec2 gx = vec2(ubx.y / roof_section.y, ubx.x / skin_roof_m.y) * skin_roof_grid;
			vec2 gy = vec2(uby.y / roof_section.y, uby.x / skin_roof_m.y) * skin_roof_grid;
			vec3 tar = textureGrad(skin_albedo, vec3(f, layer), gx, gy).rgb;
			col = mix(vec3(dot(tar, vec3(0.3, 0.59, 0.11))), tar, roof_hue) * roof_tone;

			float jd = min(fu, 1.0 - fu) * roof_section.x;
			col *= 1.0 - roof_joint * (1.0 - smoothstep(0.03, 0.07, jd));
			if (max(p_fw.x, p_fw.y) < skin_relief_far * 1.5) {
				vec3 rn = textureGrad(skin_normal, vec3(f, layer), gx, gy).rgb;

				vec2 t2 = (rn.rg * 2.0 - 1.0) * vec2(s_ac, s_al) * roof_bump;
				bump_tn = (v_side & 1) == 1 ? t2 : t2.yx;
				bumped = true;
				rough = clamp(mix(0.6, 1.0, rn.b), 0.0, 1.0);
			}
		}

		col *= mix(vec3(1.0), tint.rgb, 0.75 + 0.25 * fine);
	} else if (kind == 7) {

		float strip = step(0.97, fract(p.x / 1.0 + 0.13 * vnoise(p * 0.5)));
		col = roof_col * (0.85 + 0.25 * fine + 0.1 * big);
		col = mix(col, roof_col * 0.6, strip * 0.6);
		float patch_ = smoothstep(0.55, 0.62, fbm2(p * 0.21 + float(v_seed & 31)) * 0.5 + 0.5);
		col = mix(col, roof_col * vec3(1.35, 1.30, 1.22), patch_ * 0.7);

		col *= mix(vec3(1.0), tint.rgb, 0.75 + 0.25 * fine);
		rough = 0.8;
	} else if (kind == 8 || (kind == 14 && rubble_scans < 0.5)) {

		col = break_col * (0.78 + 0.30 * fine);
		float rebar = step(0.86, vnoise(p * 7.0)) * 0.6;
		col = mix(col, vec3(0.30, 0.17, 0.10), rebar);
		col *= 0.85 + 0.15 * big;

		float stones = smoothstep(0.64, 0.8, vnoise(p * 29.0));
		col = mix(col, col * vec3(0.8, 0.79, 0.77), stones * 0.6);
		col *= 1.0 - 0.3 * smoothstep(0.72, 0.88, vnoise(p * 12.0 + 3.0));
		col *= tint.rgb;
		rough = 1.0;
	} else if (kind == 14) {


		float pao;
		vec2 ptn;
		col = rubble_plane_col(p * 2.0 + vec2(float(v_seed & 15) * 0.31, float(v_side) * 0.53), 1.0,
			heap_tone * tint.rgb * 1.08, pao, rough, ptn);
		col *= pao;
		bump_tn = ptn * 0.8;
		bumped = true;
	} else if (kind == 9) {
#ifdef ROOMS
		if (room_face) {

			float rhy = fract(w_pos.y / storey_h) * storey_h;
			int hs = v_side > 0 ? v_side : 20;
			bool high = rhy > 1.35;
			col = room_wall_real(p, d_ux, d_uy, high ? ((hs & ~31) | 22) : hs, tint.rgb, rhy, 4.0, rough, bump_tn, room_ao);
			col = mix(col, tint.rgb * 0.30, line_aa(rhy - 1.35, 0.016));
			bumped = true;
		} else
#endif
		{

		float sy = w_pos.y - floor(w_pos.y / storey_h * 2.0) * storey_h * 0.5;
		float dado = step(sy, 1.35);
		col = mix(whitewash, tint.rgb, dado) * (0.9 + 0.1 * fine);
		col = mix(col, tint.rgb * 0.55, line_aa(sy - 1.35, 0.012));
		rough = mix(0.9, 0.55, dado);
		spec = mix(0.35, 0.5, dado);
		}
	} else if (kind == 15) {



		bool is_riser = v_side == 1;
		float across = p.x;
		float bk = p.y;
		float aa = max(p_fw.y, 0.004);

		vec2 own_q = tint.rg * 37.0 + vec2(float(v_seed & 63) * 0.71, 0.0);
		float mott = vnoise(vec2(across * 6.0, bk * 1.7) + own_q);
		float rag = vnoise(vec2(across * 21.0, bk * 2.0) + own_q.yx) - 0.5;
		bool tiled = style == 1;
		vec3 base = tiled ? step_stone
				: (hash12(vec2(float(v_seed & 1023), 3.7)) < step_paint_b_share ? step_paint_b : step_paint);
		base *= (1.0 + step_shade * (tint.r * 2.0 - 1.0)) * (0.92 + 0.14 * mott);

		float patch_k = fract(tint.r * 5.31 + tint.g * 3.17);
		base *= mix(vec3(1.0), step_patch, smoothstep(1.0 - step_patch_share, 1.0, patch_k));


		vec3 bare = tiled ? base * 1.12 : step_bare * (0.9 + 0.16 * mott);
		vec3 edge = tiled ? step_edge * (0.94 + 0.1 * mott) : bare;

		float lane = 1.0 - smoothstep(step_lane.y * 0.4, step_lane.y, abs(across - step_lane.x) + 0.1 * rag);
		float walked = clamp(lane * (tint.g * step_wear * 1.6 - 0.25 + 0.6 * (mott - 0.5)), 0.0, 1.0);
		if (!is_riser) {

			float nose_d = step_nosing * (tiled ? 1.0 : 0.75 + 0.9 * (vnoise(vec2(across * 9.0, 0.5) + own_q) - 0.3));
			float nose = 1.0 - smoothstep(nose_d - aa, nose_d + aa, bk + (tiled ? 0.012 : 0.05) * rag);
			col = mix(mix(base, bare, walked * 0.85), edge, nose);

			float corner = smoothstep(0.72, 1.0, bk + 0.06 * rag);
			col = mix(col, step_grime, corner * step_back * (0.7 + 0.3 * lane));
			rough = mix(0.82, 0.92, max(nose, walked));
		} else {

			col = base * step_riser;
			float brow = smoothstep(0.86 - aa, 0.86 + aa, bk - 0.06 * rag);
			col = mix(col, edge * 0.85, brow);
			float toes = (1.0 - smoothstep(0.05, 0.4, bk + 0.15 * rag)) * lane;
			col = mix(col, step_grime, toes * 0.45 * (0.5 + tint.g));
			rough = 0.88;
		}
		if (tiled) {

			float cf = 1.0 - pattern_fade(p_fw, vec2(0.05, 0.18));
			float chip = vnoise(vec2(across * 55.0, bk * 15.0) + own_q * 3.0);
			col *= 1.0 - 0.25 * cf * smoothstep(0.74, 0.8, chip);
			col *= 1.0 + 0.10 * cf * (1.0 - smoothstep(0.2, 0.26, chip));
			rough = mix(0.7, 0.5, walked);
		}
		col *= tint.b;
	} else if (kind == 10) {
		col = glass_col;
		rough = 0.08;
		spec = 0.7;
		metal = 0.2;

		if (panel_skin > 0.5 && skin_glass.y > 0.5) {
			vec2 gq = p / vec2(0.73, 1.5);
			float gl = skin_glass.x + min(floor(hash12(floor(gq) + vec2(float(v_seed & 63))) * skin_glass.y), skin_glass.y - 1.0);
			vec3 g = textureGrad(skin_albedo, vec3(gq, gl), d_ux / vec2(0.73, 1.5), d_uy / vec2(0.73, 1.5)).rgb;
			col = g * skin_glass_tone;
			rough = mix(0.08, 0.5, clamp(dot(g, vec3(0.3, 0.59, 0.11)) * 9.0 - 0.15, 0.0, 1.0));
		}
	} else if (kind == 13) {


		col = steel_col * 1.6 * tint.rgb * (0.8 + 0.3 * fine);
		rough = 0.7;
		metal = 0.3;
		if (panel_skin > 0.5 && skin_sheet.y > 0.5) {
			int sv = clamp(v_side, 0, int(skin_sheet.y) - 1);
			vec3 sq = vec3(p / skin_sheet_m[sv], skin_sheet.x + float(sv));
			vec3 sn = texture(skin_normal, sq).rgb;
			col = texture(skin_albedo, sq).rgb * tint.rgb;
			if (sv >= 5) {


				vec3 base = v_finish == 0 ? panel_white : (v_finish == 1 ? panel_grey : (v_finish == 2 ? panel_cream : concrete * 1.35));
				float st;
				vec3 sd = skin_det(texture(skin_albedo, sq).rgb, st);
				col = base * skin_base * skin_warm * 0.9 * mix(vec3(st), sd, skin_hue) * tint.rgb;
			}
			bump_tn = (sn.rg * 2.0 - 1.0) * skin_bump;
			bumped = true;
			rough = clamp(mix(0.55, 1.0, sn.b), 0.0, 1.0);
			metal = sv <= 1 ? 0.3 : 0.0;
		}
	} else if (kind == 11) {
		col = steel_col * (0.7 + 0.5 * fine);
		rough = 0.65;
		metal = 0.45;
	} else if (kind == 12) {


		float lumps = vnoise(p * 2.7 + vec2(float(v_seed & 31)));
		float chips = step(0.86, vnoise(p * 9.0));
		col = rubble_col * (0.62 + 0.55 * lumps) * (0.88 + 0.18 * big);
		col = mix(col, vec3(0.30, 0.27, 0.24), step(0.78, fine) * 0.6);
		col = mix(col, vec3(0.55, 0.40, 0.32), chips * 0.35);
		col *= tint.rgb;
		col = mix(col, col * 1.12 + 0.03, smoothstep(0.5, 1.0, n.y) * 0.35);
		rough = 1.0;



		if (rubble_scans > 0.5) {
			bool brick = v_finish == 3 || v_finish == 4;
			float lb = brick ? 2.0 : 1.0;
			float mt = smoothstep(0.3, 0.7, vnoise(w_pos.xz * 0.21 + vec2(float(v_seed & 63) * 0.37, 3.1)));
			if (brick) {
				mt = 0.25 + 0.75 * mt;
			}
			vec3 tone_a = heap_tone * tint.rgb * (0.92 + 0.16 * big);
			vec3 tone_b = brick ? (v_finish == 3 ? brick_sand : brick_red) * 0.95 * tint.rgb : tone_a * 0.94;
			float rao;
			col = rubble_heap_col2(w_pos, n, 0.0, lb, mt, tone_a, tone_b, rao, rough, rub_h, rub_wn);
			col *= rao;
			col = mix(col, col * 1.06 + 0.02, smoothstep(0.5, 1.0, n.y) * 0.25);
			rub_bumped = true;
		}
	}



	if (outside < 0.15 && kind != 0 && kind != 10) {
		col *= indoors;
	}

	if (outside > 0.5 && kind != 10) {
		if (style == 2) {
			float up = smoothstep(snow_cling, min(snow_cling + snow_soft, 1.0), n.y);


			float scorched = (kind == 0 || kind == 7) ? tint.r * tint.r : 1.0;
			float lie = snow_lie * up * (0.80 + 0.20 * fine) * scorched;

			if (kind == 5 && v_side == 1 && tops_on > 0.5) {
				lie *= smoothstep(0.22, 0.5, vnoise(w_pos.xz * 1.9 + vec2(float(v_seed & 31))) * 0.75 + fine * 0.25);

				lie *= tint.b < 0.05 ? 1.0 : mix(0.2, 1.0, clamp(tint.g, 0.0, 1.0));
			}



			if (kind == 12) {
				lie *= smoothstep(0.26, 0.5, fbm2(w_pos.xz * 0.55 + vec2(float(v_seed & 63)))) * 0.92;


				if (rub_bumped) {
					lie = clamp(lie * (1.35 - 0.7 * rub_h), 0.0, 1.0);
					rub_wn = normalize(mix(rub_wn, n, clamp(lie, 0.0, 1.0)));
				}
			}
			vec3 snow_c = mix(snow_shade, snow_tint, smoothstep(0.6, 0.95, n.y));
			if (roof_cover >= 0.0) {


				lie = snow_lie * roof_cover * scorched;
				snow_c = mix(snow_shade, snow_tint, 0.30 + 0.70 * roof_crust) * (1.0 - roof_snow_grey * roof_thin)
						* (0.93 + 0.07 * big);
				bump_tn = mix(bump_tn, roof_crust_n, clamp(lie, 0.0, 1.0));
				bumped = true;
			}

			col = mix(col, snow_c, clamp(lie, 0.0, 1.0));
			rough = mix(rough, 0.6, lie);
		} else if (style == 1) {
			float flat_ = smoothstep(0.62, 0.92, n.y);

			float lie = sand_lie * flat_ * smoothstep(0.3, 0.7, big * 0.5 + 0.5)
				* ((kind == 7 && desert_roof > 0.5) ? 0.0 : 1.0);
			float foot = (1.0 - smoothstep(0.0, 0.9, w_pos.y)) * (1.0 - flat_);
			col = mix(col, sand_tint, clamp(max(lie, foot * 0.45), 0.0, 1.0));
		} else {
			float foot = 1.0 - smoothstep(0.0, 1.1, w_pos.y);
			col = mix(col, col * moss_tint * 3.0, foot * damp * 0.6);


			if (overgrowth > 0.0 && kind != 8 && kind != 12 && kind != 14) {
				float along = abs(n.x) > abs(n.z) ? w_pos.z + float(v_seed & 255) : w_pos.x + float(v_seed & 255);
				overgrow(col, rough, along, w_pos.y, n.y, w_pos.xz);
			}
		}
	}
	col *= room_ao;


	if (rub_bumped && FRONT_FACING) {
		NORMAL = normalize((VIEW_MATRIX * vec4(rub_wn, 0.0)).xyz);
	} else if (bumped && FRONT_FACING) {
		vec3 dp2perp = cross(d_py, n);
		vec3 dp1perp = cross(n, d_px);
		vec3 t_ax = dp2perp * d_ux.x + dp1perp * d_uy.x;
		vec3 b_ax = dp2perp * d_ux.y + dp1perp * d_uy.y;
		float inv = inversesqrt(max(max(dot(t_ax, t_ax), dot(b_ax, b_ax)), 1e-20));
		vec3 wn = normalize(n + (t_ax * bump_tn.x + b_ax * bump_tn.y) * inv);
		NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	}
#ifdef PANEL_CUT
	if (!FRONT_FACING) {
		col = cap_col;
		rough = 1.0;
		metal = 0.0;
		spec = 0.1;
	}
#endif
	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
}
