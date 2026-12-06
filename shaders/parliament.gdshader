
























shader_type spatial;
render_mode cull_disabled;

#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2DArray tiles : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray tiles_n : filter_linear_mipmap, repeat_enable;
uniform sampler2D piece_state : filter_nearest, repeat_disable;
uniform sampler2D piece_fall : filter_nearest, repeat_disable;

uniform vec2 tile_m[16];
instance uniform float parl_row = 0.0;

instance uniform vec4 parl_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);

uniform float fall_now = 0.0;


uniform sampler2D piece_cells : filter_nearest, repeat_disable;
uniform sampler2D floor_map : filter_nearest, repeat_disable;

uniform vec2 stair_ramp = vec2(5.0, 16.2);


instance uniform float parl_cut_y = 100000.0;
uniform float cut_keeps_shadow = 1.0;

group_uniforms shatter;

uniform float chunk_kick : hint_range(0.0, 4.0) = 1.0;
uniform float chunk_spin : hint_range(0.0, 3.0) = 1.0;
uniform float chunk_slide : hint_range(0.0, 1.0) = 0.16;


uniform float crack_from : hint_range(0.5, 1.01) = 0.9;
uniform float crack_gap : hint_range(0.0, 0.2) = 0.07;
uniform float crack_sag : hint_range(0.0, 0.5) = 0.14;

uniform float crack_open_s : hint_range(0.1, 3.0) = 1.5;
group_uniforms;

group_uniforms look;
uniform float relief : hint_range(0.0, 3.0) = 1.1;




uniform float court_new : hint_range(0.0, 1.0) = 1.0;




uniform float court_photo = 0.0;
uniform sampler2D court_snow : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float court_snow_m = 80.0;

uniform float cobble_scale : hint_range(1.0, 4.0) = 2.0;



uniform float stone_contrast : hint_range(0.2, 1.5) = 1.0;
uniform vec3 stone_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float grime : hint_range(0.0, 1.0) = 0.62;
uniform float streaks : hint_range(0.0, 1.0) = 0.6;
uniform float soot : hint_range(0.0, 1.5) = 1.0;
uniform vec3 soot_col : source_color = vec3(0.05, 0.045, 0.04);
uniform vec3 core_col : source_color = vec3(0.075, 0.07, 0.065);
uniform vec3 glass_col : source_color = vec3(0.07, 0.085, 0.10);
uniform vec3 lead_col : source_color = vec3(0.04, 0.04, 0.045);

uniform float course_h = 0.56;
uniform float block_l = 1.15;
uniform float joint_w = 0.018;

uniform vec3 paint_pale : source_color = vec3(0.80, 0.76, 0.66);
uniform vec3 paint_red : source_color = vec3(0.45, 0.13, 0.10);
uniform vec3 paint_green : source_color = vec3(0.24, 0.33, 0.25);
uniform vec3 paint_blue : source_color = vec3(0.32, 0.38, 0.44);
uniform vec3 cloth_col : source_color = vec3(0.36, 0.07, 0.06);
uniform vec3 gilt_col : source_color = vec3(0.62, 0.48, 0.22);

uniform int style = 2;
uniform vec3 dust_col : source_color = vec3(0.66, 0.55, 0.42);
uniform float dust : hint_range(0.0, 1.0) = 0.0;

group_uniforms snow;
uniform float snow_lie : hint_range(0.0, 1.0) = 0.0;
uniform float roof_snow : hint_range(0.0, 1.0) = 0.0;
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

varying flat float v_inner;

const float G = 9.0;
const float Y2 = 5.6;






float how_of(vec4 f) {
	return f.z > 3.5 ? f.z - 4.0 : f.z;
}


float fall_end(vec4 hinge, vec4 f) {
	float h = max(hinge.w, 0.5);
	if (how_of(f) < 0.5) {
		float alpha = 1.6 * G / h;
		return sqrt(2.0 * 1.45 / alpha) + 0.35 + sqrt(2.0 * max(f.w, 0.1) / G);
	}
	return sqrt(2.0 * max(f.w, 0.2) / G) + 0.18;
}



mat3 turn(vec3 a, float ang) {
	float c = cos(ang);
	float s = sin(ang);
	float ic = 1.0 - c;
	return mat3(
		vec3(c + a.x * a.x * ic, a.y * a.x * ic + a.z * s, a.z * a.x * ic - a.y * s),
		vec3(a.x * a.y * ic - a.z * s, c + a.y * a.y * ic, a.z * a.y * ic + a.x * s),
		vec3(a.x * a.z * ic + a.y * s, a.y * a.z * ic - a.x * s, c + a.z * a.z * ic));
}



mat3 fall_turn(vec4 hinge, vec4 f, float t) {
	vec2 dir = vec2(cos(f.y), sin(f.y));
	vec3 axis = normalize(vec3(-dir.y, 0.0, dir.x));
	float h = max(hinge.w, 0.5);
	if (how_of(f) < 0.5) {
		float alpha = 1.6 * G / h;
		return turn(axis, min(0.5 * alpha * t * t, 1.45));
	}
	float t_land = sqrt(2.0 * max(f.w, 0.2) / G);
	float k = min(t / max(t_land, 0.05), 1.0);
	return turn(axis, 0.32 * k * k);
}



vec3 falling_at(vec3 p, vec4 hinge, vec4 f, float t) {
	vec2 dir = vec2(cos(f.y), sin(f.y));
	float h = max(hinge.w, 0.5);
	float drop_to = f.w;
	vec3 axis = normalize(vec3(-dir.y, 0.0, dir.x));
	if (how_of(f) < 0.5) {

		float alpha = 1.6 * G / h;
		float ang = min(0.5 * alpha * t * t, 1.45);
		vec3 rel = p - hinge.xyz;
		float c = cos(ang);
		float s = sin(ang);

		rel = rel * c + cross(axis, rel) * s + axis * dot(axis, rel) * (1.0 - c);
		float t_over = sqrt(2.0 * 1.45 / alpha);
		float tf = max(t - t_over * 0.55, 0.0);
		vec3 q = hinge.xyz + rel;
		q.y -= min(0.5 * G * tf * tf, drop_to + h * 0.25);
		return q;
	}

	float d = 0.5 * G * t * t;
	float t_land = sqrt(2.0 * max(drop_to, 0.2) / G);
	float k = min(t / max(t_land, 0.05), 1.0);
	vec3 rel = p - hinge.xyz;
	float tilt = 0.32 * k * k;
	rel = rel * cos(tilt) + cross(axis, rel) * sin(tilt) + axis * dot(axis, rel) * (1.0 - cos(tilt));
	vec3 q = hinge.xyz + rel;
	q.y -= min(d, drop_to);
	q.xz += dir * (how_of(f) > 1.5 ? 1.8 : 0.35) * k;
	if (how_of(f) > 1.5) {

		q.xz += (p.xz - hinge.xz) * 0.25 * k;
	}
	return q;
}



vec3 falling(vec3 p, vec4 hinge, vec4 f) {
	return falling_at(p, hinge, f, max(fall_now - f.x, 0.0));
}




float floor_under(vec2 xz, float from_y) {
	if (from_y < Y2 - 0.3) {
		return 0.0;
	}
	ivec2 q = ivec2(int(floor(xz.x + 48.0)), int(floor(xz.y + 30.0)));
	if (q.x < 0 || q.x >= 96 || q.y < 0 || q.y >= 48) {
		return 0.0;
	}
	int row = int(parl_row + 0.5);
	vec2 rg = texelFetch(floor_map, ivec2(q.x, row * 48 + q.y), 0).rg;
	int fp = int(rg.r * 255.0 + 0.5) + int(rg.g * 255.0 + 0.5) * 256;
	if (fp == 0) {
		return 0.0;
	}
	if (fp == 65535) {
		return Y2;
	}
	if (fp == 65534) {
		return Y2 * clamp((stair_ramp.y - xz.y) / max(stair_ramp.y - stair_ramp.x, 0.1), 0.0, 1.0);
	}
	ivec2 fc = ivec2(fp, row);
	float fst = texelFetch(piece_state, fc, 0).r * 255.0;
	if (fst < 247.5) {
		return Y2;
	}
	vec4 ff = texelFetch(piece_fall, fc, 0);
	if (ff.z < 3.5) {
		return 0.0;
	}
	float tf = max(fall_now - ff.x, 0.0);
	return max(Y2 - 0.5 * G * tf * tf, 0.0);
}








vec3 chunk(vec3 v, vec3 c, float cid, float lift, vec3 plate, vec4 hinge, vec4 f, float pid, out mat3 R,
		out vec3 c_now) {
	float t = max(fall_now - f.x, 0.0);
	vec3 h3 = _hash33(vec3(pid * 0.731 + 1.3, cid * 1.37 + 5.1, pid * 0.113 + cid * 0.071 + 2.9));
	float h4 = hash12(vec2(cid * 3.17 + 0.5, pid * 0.37 + 7.0));
	float hh = max(hinge.w, 0.5);
	bool slab = dot(plate, plate) > 0.5;
	float tb;
	float how = how_of(f);
	if (how < 0.5) {
		float alpha = 1.6 * G / hh;
		float t_over = sqrt(2.0 * 1.45 / alpha);
		float up = clamp((c.y - hinge.y) / hh, 0.0, 1.0);
		tb = t_over * mix(1.0, 0.42, up) * (0.82 + 0.36 * h3.x);
	} else if (how < 1.5) {
		float t_drop = sqrt(2.0 * max(f.w, 0.2) / G);
		tb = t_drop * (0.15 + 0.6 * h3.x);
	} else {
		tb = 0.02 + 0.1 * h3.x;
	}
	if (t <= tb) {
		R = fall_turn(hinge, f, t);
		c_now = falling_at(c, hinge, f, t);
		return c_now + R * (v - c);
	}
	mat3 rb = fall_turn(hinge, f, tb);
	vec3 cb = falling_at(c, hinge, f, tb);
	vec3 vel = (cb - falling_at(c, hinge, f, max(tb - 0.04, 0.0))) / 0.04;
	vec2 dir = vec2(cos(f.y), sin(f.y));
	vec3 rnd = normalize(h3 - 0.5 + vec3(0.0, 0.25, 0.0));
	bool burst = how > 1.5;
	vel += rnd * chunk_kick * (burst ? 2.4 : 1.0) * (0.35 + 1.1 * h3.z);
	vel += vec3(dir.x, 0.0, dir.y) * chunk_kick * (burst ? 1.6 : 0.35) * h3.y;
	float dt = t - tb;
	float est = (vel.y + sqrt(max(vel.y * vel.y + 2.0 * G * max(cb.y, 0.0), 0.0))) / G;
	float rest_y = floor_under(cb.xz + vel.xz * est, cb.y) + lift;
	float y0 = max(cb.y - rest_y, 0.0);
	float t_land = (vel.y + sqrt(max(vel.y * vel.y + 2.0 * G * y0, 0.0))) / G;
	float tf = min(dt, t_land);
	c_now = cb + vel * tf;
	c_now.y -= 0.5 * G * tf * tf;
	float after = max(dt - t_land, 0.0);
	float settle = 1.0 - exp(-5.0 * after);
	c_now.xz += vel.xz * chunk_slide * settle;
	if (after > 0.0) {
		c_now.y = rest_y;
	}
	vec3 vd = normalize(vel + vec3(0.0, 0.001, 0.0));
	vec3 axis = normalize(cross(vec3(0.0, 1.0, 0.0), vd) + (vec3(h4, h3.y, h3.x) - 0.5) * 1.2 + vec3(0.001, 0.0, 0.0));
	float w = chunk_spin * (burst ? 6.0 : 3.6) * (0.3 + 0.7 * h4) * (slab ? 0.5 : 1.0);
	R = turn(axis, w * tf + w * 0.1 * settle) * rb;
	if (slab) {

		vec3 n = R * plate;
		vec3 to = vec3(0.0, n.y >= 0.0 ? 1.0 : -1.0, 0.0);
		vec3 ax = cross(n, to);
		float sl = length(ax);
		float k = smoothstep(0.0, 1.0, clamp(after / 0.3, 0.0, 1.0));
		if (sl > 0.0001) {
			R = turn(ax / sl, acos(clamp(dot(n, to), -1.0, 1.0)) * k) * R;
		}
	}
	return c_now + R * (v - c);
}


void vertex() {
	int pid = int(COLOR.r * 255.0 + 0.5) + int(COLOR.g * 255.0 + 0.5) * 256;
	float st = 0.0;
	ivec2 cell = ivec2(pid, int(parl_row + 0.5));
	if (pid > 0) {
		st = texelFetch(piece_state, cell, 0).r * 255.0;
	}
	bool down = st > 254.5;

	bool gone = !down && st > 250.5 && st < 253.5;
	bool fall = !down && !gone && st > 247.5;
	float mode = COLOR.b;
	bool whole_face = mode > 0.25 && mode < 0.75;
	bool broken_face = mode > 0.75;
	float hurt = (down || fall || gone) ? 0.0 : clamp(st / 240.0, 0.0, 1.0);



	vec4 hinge = vec4(CUSTOM0.xyz, abs(CUSTOM0.w));
	bool shattered = CUSTOM0.w < 0.0;
	float code = CUSTOM1.x;
	vec3 rest_v = VERTEX;
	vec3 rest_n = NORMAL;
	v_inner = code < 0.0 ? 1.0 : 0.0;



	bool cracking = shattered && !(fall || down || gone) && hurt >= crack_from;
	if (code != 0.0) {
		vec4 f = texelFetch(piece_fall, cell, 0);
		if (cracking && pid > 0) {
			int cid0 = int(abs(code) + 0.5) - 1;
			vec4 cm0 = texelFetch(piece_cells, ivec2(cid0 % 4096, int(parl_row + 0.5) * 8 + cid0 / 4096), 0);
			float up0 = clamp((cm0.y - hinge.y) / max(hinge.w, 0.5), 0.0, 1.0);
			float k0 = smoothstep(crack_from, 1.0, hurt);
			if (f.z > 0.25 && f.z < 0.75) {
				k0 *= smoothstep(0.0, crack_open_s, fall_now - f.x);
			}
			VERTEX = cm0.xyz + (VERTEX - cm0.xyz) * (1.0 - crack_gap * k0) - vec3(0.0, crack_sag * k0 * up0, 0.0);
			if (cm0.y > parl_cut_y && !(IN_SHADOW_PASS && cut_keeps_shadow > 0.5)) {
				VERTEX = vec3(0.0);
			}
		} else if (pid <= 0 || f.z < 3.5 || !(fall || down || gone)) {
			VERTEX = vec3(0.0);
		} else {
			int cid = int(abs(code) + 0.5) - 1;
			ivec2 ct = ivec2(cid % 4096, int(parl_row + 0.5) * 8 + cid / 4096);
			vec4 cm = texelFetch(piece_cells, ct, 0);
			vec3 plate = texelFetch(piece_cells, ct + ivec2(0, 4), 0).xyz;
			mat3 R;
			vec3 c_now;
			VERTEX = chunk(VERTEX, cm.xyz, float(cid), cm.w, plate, hinge, f, float(pid), R, c_now);
			NORMAL = normalize(R * NORMAL);
			TANGENT = normalize(R * TANGENT);
			BINORMAL = normalize(R * BINORMAL);
			if (c_now.y > parl_cut_y && !(IN_SHADOW_PASS && cut_keeps_shadow > 0.5)) {
				VERTEX = vec3(0.0);
			}
		}
		if (!cracking) {
			hurt = 0.0;
		}
	} else if (cracking && whole_face) {
		VERTEX = vec3(0.0);
	} else if (gone) {
		VERTEX = vec3(0.0);
	} else if (fall) {
		vec4 f = texelFetch(piece_fall, cell, 0);
		float t = max(fall_now - f.x, 0.0);
		float t_end = fall_end(hinge, f);
		if (whole_face) {


			VERTEX = (t > t_end || shattered) ? vec3(0.0) : falling(VERTEX, hinge, f);
		} else if (broken_face) {

			float k = clamp((t - t_end * 0.7) / 0.6, 0.0, 1.0);
			if (k <= 0.0) {
				VERTEX = vec3(0.0);
			} else {
				VERTEX.y -= (1.0 - k * k * (3.0 - 2.0 * k)) * 0.9;
			}
		}
	} else if ((whole_face && down) || (broken_face && !down)) {

		VERTEX = vec3(0.0);
	}
	v_hurt = hurt;
	v_down = down ? 1.0 : 0.0;
	v_layer = UV2.x;
	v_kind = UV2.y;
	v_shade = COLOR.a;

	v_world = (MODEL_MATRIX * vec4(rest_v, 1.0)).xyz;
	v_wnormal = normalize((MODEL_MATRIX * vec4(rest_n, 0.0)).xyz);
}




float ashlar(vec2 m, float aa, out vec3 blk) {
	float row = floor(m.y / course_h);
	float fy = fract(m.y / course_h);

	float len = block_l * (0.8 + 0.45 * hash12(vec2(row, 3.1)));
	float off = hash12(vec2(row, 9.7)) * len;
	float x = (m.x + off) / len;
	float col = floor(x);
	float fx = fract(x);
	float jy = min(fy, 1.0 - fy) * course_h;
	float jx = min(fx, 1.0 - fx) * len;
	float w = joint_w + aa;
	float joint = 1.0 - smoothstep(w * 0.5, w, min(jx, jy));
	blk = vec3(hash12(vec2(row, col)), hash12(vec2(col * 1.7 + 4.0, row * 0.3)), min(jx, jy));
	return joint;
}


void fragment() {
	int kind = int(v_kind + 0.5);
	bool sheltered = kind >= 32;
	kind = kind % 32;


	if (IN_SHADOW_PASS && kind == 14) {
		discard;
	}


	if (v_inner > 0.5 && !FRONT_FACING) {
		discard;
	}
	int li = clamp(int(v_layer + 0.5), 0, 15);
	vec3 w = v_world;
	vec3 n = normalize(v_wnormal);

	if (!FRONT_FACING) {


		float g = fbm2(w.xz * 2.3 + w.y) * 0.5 + 0.5;
		ALBEDO = core_col * (0.8 + 0.4 * g);
		ROUGHNESS = 1.0;
		SPECULAR = 0.1;
	} else {

		vec2 tuv = UV / tile_m[li];
		vec2 f = fract(tuv * 0.5) * 2.0;
		vec2 fold = step(vec2(1.0), f);
		vec2 mm = mix(f, 2.0 - f, fold);
		vec2 flip = 1.0 - 2.0 * fold;
		if (kind == 24) {

			tuv /= mix(1.0, cobble_scale, court_new);
			mm = fract(tuv);
			flip = vec2(1.0);
		}
		vec2 uv_dx = dFdx(tuv);
		vec2 uv_dy = dFdy(tuv);
		vec4 alb = textureGrad(tiles, vec3(mm, float(li)), uv_dx * flip, uv_dy * flip);
		vec3 nt = textureGrad(tiles_n, vec3(mm, float(li)), uv_dx * flip, uv_dy * flip).rgb;
		vec3 col = alb.rgb;
		float rough = nt.b;
		vec2 nrm = (nt.rg * 2.0 - 1.0) * flip;
		float aa = max(fwidth(UV.x), fwidth(UV.y));
		float lum = dot(col, vec3(0.3, 0.5, 0.2));




		if (kind == 0 || kind == 1) {
			col *= parl_tint.rgb;

			col = mix(vec3(0.46, 0.42, 0.34), col, stone_contrast) * stone_tint;
			if (kind == 0) {
				vec3 blk;
				float jfade = 1.0 - smoothstep(0.03, 0.09, aa);
				float joint = ashlar(UV, aa, blk) * jfade;

				col *= 0.9 + 0.2 * blk.x;
				col = mix(col, col * vec3(1.04, 1.0, 0.92), step(0.7, blk.y) * 0.4);

				float arris = (1.0 - smoothstep(0.0, 0.06, blk.z)) * jfade;
				col *= 1.0 - arris * 0.12;
				col = mix(col, col * vec3(0.55, 0.53, 0.5), joint * 0.85);
				rough = mix(rough, 0.95, joint);
			} else {

				col *= 1.06;
			}
		} else if (kind == 2) {

			col = mix(col, vec3(dot(col, vec3(0.33))), 0.45) * 1.22 * parl_tint.rgb * vec3(0.97, 0.98, 1.0);
		} else if (kind >= 3 && kind <= 6) {

			vec3 paint = kind == 3 ? paint_pale : (kind == 4 ? paint_red : (kind == 5 ? paint_green : paint_blue));
			float patch = fbm2(vec2(w.x + w.z, w.y) * 0.7) * 0.5 + 0.5;
			col = paint * (0.62 + 0.7 * lum) * (0.92 + 0.16 * patch);

			col *= 1.0 - 0.3 * (1.0 - smoothstep(0.0, 0.22, fract(w.y / 5.6) * 5.6));
			rough = 0.85;
		} else if (kind == 7) {
			col *= 0.82;
			rough = 0.6;
		} else if (kind == 8 || kind == 9 || kind == 21) {
			if (kind == 9) {


				col *= vec3(1.12, 1.03, 0.88);
				vec2 flag = floor(UV / 0.6);
				col *= 0.92 + 0.14 * hash12(flag + vec2(parl_row, 7.0));
				rough = 0.62;
			}

			float wear = fbm2(w.xz * 0.35 + 7.0) * 0.5 + 0.5;
			col *= 0.88 + 0.2 * wear;
			if (kind == 21) {

				float mud = smoothstep(0.35, 0.75, fbm2(w.xz * 0.18 + 3.0) * 0.5 + 0.5);
				col = mix(col, col * vec3(0.55, 0.5, 0.44), mud * 0.6);
			}
		} else if (kind == 10) {
			col *= 0.9;
			rough = 0.55;
		} else if (kind == 11 || kind == 12) {

			float lich = fbm2(w.xz * 0.6 + w.y) * 0.5 + 0.5;
			if (kind == 11) {
				col = mix(col, vec3(lum) * vec3(1.05, 0.95, 0.85), 0.28);
				col = mix(col, col * vec3(0.72, 0.74, 0.62), smoothstep(0.45, 0.8, lich) * 0.5);
			}
			float fade = 1.0 - smoothstep(0.02, 0.06, aa);
			col = mix(vec3(dot(col, vec3(0.33))) * vec3(1.02, 0.96, 0.9) * (kind == 11 ? 1.1 : 1.0), col, 0.5 + 0.5 * fade);
		} else if (kind == 13 || kind == 22) {

			float seam = abs(fract(UV.x / 0.55) - 0.5) * 0.55;
			float s = (1.0 - smoothstep(0.012 + aa, 0.03 + aa, seam)) * (1.0 - smoothstep(0.04, 0.1, aa));
			nrm.x += s * sign(fract(UV.x / 0.55) - 0.5) * 0.8;
			col *= 1.0 + s * 0.25;
			float run = fbm2(vec2(UV.x * 1.7, UV.y * 0.2) + 9.0) * 0.5 + 0.5;
			col = mix(col, col * vec3(0.8, 1.06, 1.04), smoothstep(0.4, 0.8, run) * 0.4);
			if (kind == 22) {
				col = gilt_col * (0.55 + lum) * (0.85 + 0.3 * run);
				rough = 0.35;
			}
		} else if (kind == 14) {

			vec2 q = vec2(UV.x + UV.y, UV.x - UV.y) / 0.22;
			vec2 g = abs(fract(q) - 0.5);
			float came = 1.0 - smoothstep(0.42 - aa * 4.0, 0.46, max(g.x, g.y));
			float pane = hash12(floor(q) + vec2(parl_row * 17.0, 3.0));
			vec3 glass = glass_col * (0.8 + 0.5 * pane);

			glass += vec3(0.05, 0.06, 0.07) * smoothstep(0.0, 1.0, fract(UV.y / 3.0)) * (0.6 + pane);
			glass = mix(glass, vec3(0.0), step(0.93, pane));
			glass = mix(glass, vec3(0.30, 0.31, 0.30), step(0.86, pane) * step(pane, 0.93) * 0.6);
			float cf = 1.0 - smoothstep(0.03, 0.08, aa);
			col = mix(glass, lead_col, (1.0 - came) * cf);
			rough = mix(0.12, 0.6, (1.0 - came) * cf);
			nrm = vec2(0.0);
		} else if (kind == 16) {
			rough = 0.6;
		} else if (kind == 17 || kind == 18) {

			col = mix(col, vec3(dot(col, vec3(0.33))) * vec3(1.04, 1.0, 0.94), 0.3);
			col *= 0.75 + 0.5 * hash12(floor(w.xz * 2.7));
			rough = 0.96;
		} else if (kind == 19) {
			float g = fbm2(vec2(w.x + w.z, w.y) * 2.1) * 0.5 + 0.5;
			col = mix(core_col * 2.2, col * 0.55, 0.45) * (0.75 + 0.5 * g);
			rough = 0.97;
		} else if (kind == 20) {
			col = cloth_col * (0.7 + 0.6 * lum);
			rough = 0.9;
			nrm *= 0.3;
		} else if (kind == 23) {
			col = paint_pale * (0.4 + 0.4 * lum);
			rough = 0.9;
		} else if (kind == 24) {


			float worn = fbm2(w.xz * 0.35 + 17.0) * 0.5 + 0.5;
			col *= (0.86 + 0.12 * worn) * vec3(0.97, 0.98, 1.0);

			col *= 1.0 - mix(0.38, 0.58, court_new) * (1.0 - smoothstep(0.10, 0.24, lum));
			rough = mix(rough, rough * 0.7, 0.4 + 0.4 * worn);

			nrm *= mix(1.0, 1.7, court_new);
		} else if (kind == 25) {



			float pitch = 2.7;
			float lw = 0.11;
			float inn = UV.x;
			float along = UV.y;
			float row = step(-0.06, along) * step(along, pitch * 15.0 + 0.06);
			float dl = abs(fract(along / pitch + 0.5) - 0.5) * pitch;
			float div = (1.0 - smoothstep(lw * 0.5 - aa, lw * 0.5 + aa, dl)) * step(0.45, inn) * step(inn, 4.7);
			float endl = (1.0 - smoothstep(lw * 0.5 - aa, lw * 0.5 + aa, abs(inn - 0.5)));
			float paint = max(div, endl) * row;
			float chip = smoothstep(0.2, 0.62, fbm2(w.xz * 3.3 + 21.0) * 0.5 + 0.5);
			col *= 0.82;
			col = mix(col, vec3(0.80, 0.80, 0.76), paint * (0.45 + 0.5 * chip));
			rough = mix(rough * 0.8, 0.55, paint);
		}

		if (!sheltered && (kind <= 2 || kind == 16 || kind == 15)) {


			float along = w.x + w.z;
			float foot = smoothstep(1.6, 0.0, w.y) * (0.55 + 0.45 * fbm2(vec2(along * 0.7, w.y * 2.0)));
			col *= 1.0 - foot * grime * 0.5;
			float run = fbm2(vec2(along * 1.4, w.y * 0.1 + 3.0));
			col *= 1.0 - smoothstep(0.05, 0.6, run) * streaks * 0.3;
			float grey = fbm2(vec2(along * 0.11, w.y * 0.05) + 11.0) * 0.5 + 0.5;
			col = mix(col, col * vec3(0.72, 0.72, 0.74), smoothstep(0.55, 0.9, grey) * 0.45);
		}


		if (v_hurt > 0.01) {
			float pock = fbm2(vec2(w.x + w.z, w.y) * 1.9 + 31.0) * 0.5 + 0.5;
			float s = clamp(v_hurt * soot * (0.45 + pock), 0.0, 1.0);
			col = mix(col, soot_col, s * 0.72);
			float crack = abs(fbm2(vec2(w.x + w.z, w.y) * 3.1 + 5.0));
			col *= 1.0 - (1.0 - smoothstep(0.0, 0.05, crack)) * v_hurt * 0.7;
			rough = mix(rough, 0.95, s);
		}

		col *= v_shade;

		float lying = 0.0;
		if (!sheltered && kind != 14 && kind != 19 && (kind < 23 || kind == 24 || kind == 25)) {
			if (snow_lie > 0.0) {
				float up = smoothstep(snow_cling, min(snow_cling + snow_soft, 1.0), n.y);
				if (kind == 11 || kind == 12 || kind == 13) {

					float drift = fbm2(w.xz * 0.11 + 5.0) * 0.5 + 0.5;
					float ragged = fbm2(w.xz * 1.25 + 3.0) * 0.5 + 0.5;
					float crumb = fbm2(w.xz * 4.5 + 7.0) * 0.5 + 0.5;
					float steep = smoothstep(0.55, 0.85, n.y);
					float cover = drift * 0.6 + ragged * 0.3 + crumb * 0.1 + (lum - 0.35) * 0.12;
					float want = roof_snow * (0.35 + 0.65 * steep) * up;
					float edge = cover - (1.0 - want);
					float eaa = fwidth(edge) * 1.2;
					lying = smoothstep(-0.006 - eaa, 0.014 + eaa, edge) * step(0.001, want);
					vec3 lay = mix(snow_shade, snow_tint, 0.5 + 0.5 * ragged) * (0.965 + 0.07 * crumb);
					col = mix(col, lay, lying);
					rough = mix(rough, snow_rough, lying);
				} else {
					float patch = mix(1.0, fbm2(w.xz * snow_scale + vec2(w.y * snow_scale * 0.5)) * 0.5 + 0.75,
						snow_break);
					lying = clamp(snow_lie * up * patch, 0.0, 1.0);
					if (kind >= 17 && kind <= 18) {
						lying *= 0.6;
					}
					if (kind == 24) {


						float joint = 1.0 - smoothstep(0.12, 0.22, lum);
						lying = clamp(snow_lie * up * (joint * mix(0.35, 0.62, court_new) + 0.03 * patch), 0.0, 1.0);
					}
					if (kind == 21 && court_new > 0.5) {



						lying = clamp(snow_lie * 1.35 * up * (0.9 + 0.16 * patch), 0.0, 1.0);
					}
					if (kind == 25) {

						float joint2 = 1.0 - smoothstep(0.12, 0.24, lum);
						float drift = 1.0 - smoothstep(0.0, 0.42, UV.x);
						lying = clamp(snow_lie * up * (joint2 * 0.22 + 0.05 * patch + drift * 0.9), 0.0, 1.0);
					}
					vec3 lay = mix(snow_shade, snow_tint, smoothstep(0.25, 0.85, lying));

					if (kind == 21 && court_new > 0.5 && court_photo > 0.5) {
						vec3 ph = texture(court_snow, w.xz / court_snow_m).rgb;
						float pl = dot(ph, vec3(0.299, 0.587, 0.114));
						vec3 trod = mix(snow_shade, ph, 0.4) * 0.94;
						lay = mix(trod, ph, smoothstep(0.30, 0.62, pl));
					}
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
		METALLIC = (kind == 13 ? 0.25 : (kind == 22 ? 0.7 : (kind == 16 ? 0.3 : 0.0))) * (1.0 - lying);
		SPECULAR = kind == 14 ? 0.8 : 0.4;
		NORMAL_MAP = vec3(nrm * 0.5 + 0.5, 1.0);
		NORMAL_MAP_DEPTH = relief * (1.0 - lying * 0.8);
	}
}
