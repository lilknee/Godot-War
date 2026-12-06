shader_type spatial;






























































render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled,
		skip_vertex_transform;

global uniform float veh_clock;

global uniform float night_k;
#include "res://shaders/blast_debris_path.gdshaderinc"

uniform sampler2D sheet : source_color, filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec2 grid = vec2(15.0, 10.0);
uniform float frames = 150.0;

uniform vec4 shape_a[16];
uniform vec4 shape_b[16];


uniform float puffs = 40.0;
uniform float fly_share : hint_range(0.3, 1.0) = 0.8;

uniform vec3 wind = vec3(0.4, 0.0, 0.15);

uniform float wake : hint_range(0.0, 1.0) = 0.3;

uniform float kink : hint_range(0.0, 2.0) = 0.5;




uniform vec3 smoke_shade[4];
uniform vec3 smoke_lit[4];
uniform vec2 grey_range = vec2(0.025, 0.135);



uniform vec2 win = vec2(0.62, 0.30);
uniform vec2 win_rows = vec2(0.12, 0.55);
uniform float col_share : hint_range(0.2, 1.0) = 0.52;

uniform float cell_aspect = 0.42969;


uniform vec2 smoke_cells = vec2(96.0, 114.0);
uniform float smoke_rate : hint_range(0.0, 24.0) = 6.0;



uniform float streak_max : hint_range(1.0, 16.0) = 9.0;


uniform vec3 flame_cells = vec3(46.0, 20.0, 15.0);
uniform vec4 flame_win = vec4(0.25, 0.42, 0.5, 0.5);

uniform float flame_len : hint_range(0.1, 4.0) = 1.15;
uniform float fire_energy : hint_range(0.0, 6.0) = 1.9;
uniform float fire_lo : hint_range(0.0, 1.0) = 0.14;
uniform float fire_hi : hint_range(0.0, 1.0) = 0.40;
uniform vec3 spark_col : source_color = vec3(1.0, 0.72, 0.32);

uniform float soft_dist : hint_range(0.0, 2.0) = 0.4;

uniform float aa_from : hint_range(1.0, 8.0) = 2.0;
uniform float opacity : hint_range(0.0, 2.0) = 1.0;

uniform float air_k[8];

uniform float fine = 1.0;

uniform float streak_fine : hint_range(1.0, 16.0) = 7.0;

uniform float glow_age : hint_range(0.02, 1.0) = 0.15;
uniform float glow_energy : hint_range(0.0, 8.0) = 3.0;

uniform float curl : hint_range(0.0, 1.0) = 0.14;

uniform float fray : hint_range(0.0, 1.0) = 0.62;

uniform float min_px : hint_range(0.0, 8.0) = 3.0;


uniform float flame_fine : hint_range(0.2, 1.0) = 0.62;

uniform vec2 plain_from = vec2(16.0, 34.0);

varying flat vec4 v_cells;
varying flat float v_blend;
varying flat float v_alpha;
varying flat float v_head;
varying flat float v_spark;
varying flat float v_mirror;
varying flat float v_seed;
varying flat vec4 v_win;
varying flat vec3 v_shade;
varying flat vec3 v_lit;
varying flat float v_glow;
varying flat float v_fray;
varying float v_view_z;

float hsh(float n) {
	return fract(sin(n * 12.9898 + 4.1414) * 43758.5453);
}



vec3 air(vec3 p, float seed) {
	return vec3(
		sin(p.z * 0.55 + p.y * 0.8 + seed * 9.0) + 0.4 * sin(p.x * 1.7 + p.y * 1.3 + 2.1),
		0.6 * sin(p.x * 0.7 + p.z * 0.6 + 1.0 + seed * 5.0),
		sin(p.x * 0.6 + p.y * 0.9 + 4.0 + seed * 7.0) + 0.4 * sin(p.z * 1.9 + p.y * 1.1));
}


vec3 smoke_pt(float tau, float t, vec3 p0, vec3 v0, float k, float tl, float bnc, float keep,
		float skid, float seed, float lift) {
	vec3 vel;
	float ts;
	vec3 p = bd_path(p0, v0, k, tl, bnc, keep, skid, tau, vel, ts);
	float age = max(t - tau, 0.0);

	p += vel * (wake * (1.0 - exp(-age * 4.0)) * 0.25);
	p += wind * age;
	p.y += lift * (1.0 - exp(-age * 0.7)) / 0.7;
	p += air(p, seed) * (kink * (1.0 - exp(-age * 0.55)));

	vec3 fine_bend = vec3(
		sin(p.z * 2.3 + p.y * 1.9 + seed * 17.0),
		0.5 * sin(p.x * 2.6 + p.z * 1.7 + seed * 11.0),
		sin(p.x * 2.1 + p.y * 2.4 + seed * 23.0));
	return p + fine_bend * (curl * fine * (1.0 - exp(-age * 1.4)));
}

void vertex() {
	vec4 C = INSTANCE_CUSTOM;
	float t = veh_clock - C.x;
	vec3 r1 = MODEL_MATRIX[1].xyz;
	vec3 r2 = MODEL_MATRIX[2].xyz;
	float hang = max(r1.z, 0.05);
	float stop = r2.x;


	int kc = int(floor(r2.y));




	float emerge = float(kc / 256) * 0.25;
	kc -= (kc / 256) * 256;
	int kind = clamp(kc - (kc / 8) * 8, 0, 4);
	int thin = clamp(kc / 8, 0, 5);
	float n_puffs = min(puffs, thin == 0 ? puffs : (thin == 1 ? 32.0 : (thin == 2 ? 24.0 : (thin == 3 ? 18.0 : (thin == 4 ? 13.0 : 9.0)))));
	if (fine > 0.5) {

		n_puffs = clamp(float(kc / 8) * 4.0, 4.0, puffs);
	}
	float seed = fract(r2.y);
	float j = floor(UV2.x + 0.5);
	bool head = j > puffs - 0.5;
	bool hide = t < 0.0;
	v_cells = vec4(0.0);
	v_blend = 0.0;
	v_alpha = 0.0;
	v_head = head ? 1.0 : 0.0;
	v_spark = -1.0;
	v_mirror = 0.0;
	v_seed = seed + j * 0.137;
	v_win = vec4(0.0, 0.0, 1.0, 1.0);
	v_shade = vec3(0.0);
	v_lit = vec3(0.0);
	v_glow = 0.0;
	v_fray = 0.0;
	v_view_z = 0.0;
	vec3 world = vec3(0.0);
	float f = 0.0;
	if (!hide) {
		int code = int(floor(C.z * 0.25));
		int shape = clamp(code - (code / 16) * 16, 0, 15);
		int air_class = clamp(code / 16, 0, 7);
		float sc = C.z - float(code) * 4.0;
		float pk = C.w;
		float heat = mod(pk, 64.0) / 63.0;
		pk = floor(pk / 64.0);
		float dens = mod(pk, 64.0) / 63.0;
		pk = floor(pk / 64.0);
		float lift = mod(pk, 64.0) / 63.0 * 2.0;
		float decay = floor(pk / 64.0) / 63.0 * 3.0;
		float live = C.y < 0.0 ? 0.0 : 1.0;
		float tl = abs(C.y);
		vec3 p0 = MODEL_MATRIX[3].xyz;
		vec3 v0 = MODEL_MATRIX[0].xyz;
		vec4 S = shape_a[shape];
		vec4 T = shape_b[shape];
		float k = max(S.x, 0.02) * max(air_k[air_class], 1.0);
		float bnc = S.z * live;
		float keep = S.w * live;
		float skid = max(T.x, 0.5);
		vec3 view = PROJECTION_MATRIX[3][3] > 0.5 ? INV_VIEW_MATRIX[2].xyz
			: normalize(INV_VIEW_MATRIX[3].xyz - p0);
		vec3 vel;
		float ts;
		if (!head) {


			float fly = min(stop, tl);
			float nf = stop > tl + 0.05 ? floor(n_puffs * fly_share) : n_puffs;
			float jit = hsh(seed * 91.0 + j * 1.618);
			float tau;
			float gap;
			if (j < nf && fine > 0.5) {



				jit = 0.25 + 0.5 * jit;
				float ue = 1.0 - exp(-k * fly);
				float u = (j + jit) / nf * ue;
				float left = max(1.0 - u, 1.0e-3);
				tau = -log(left) / k;
				gap = ue / (nf * k * left);
			} else if (j < nf) {
				gap = fly / nf;
				tau = (j + jit) * gap;
			} else {
				gap = (stop - fly) / max(n_puffs - nf, 1.0);
				tau = fly + (j - nf + jit) * gap;
			}
			float age = t - tau;



			float life_j = hang * (fine > 0.5 ? mix(0.66, 1.0, hsh(seed * 61.0 + j * 4.1)) : 1.0);
			if (kind == 4 || age < 0.0 || age > life_j || j > n_puffs - 0.5) {
				hide = true;
			} else {
				vec3 laid = bd_path(p0, v0, k, tl, bnc, keep, skid, tau, vel, ts);
				vec3 c = smoke_pt(tau, t, p0, v0, k, tl, bnc, keep, skid, seed, lift);
				float d = max(gap * 0.5, 0.01);
				vec3 tn = smoke_pt(tau + d, t, p0, v0, k, tl, bnc, keep, skid, seed, lift)
					- smoke_pt(tau - d, t, p0, v0, k, tl, bnc, keep, skid, seed, lift);


				float w = r1.x + r1.y * sqrt(max(age, 0.0)) + r2.z * age;
				float aside = 0.0;
				if (fine > 0.5) {
					w *= mix(0.78, 1.24, hsh(seed * 47.0 + j * 2.3));
					aside = (hsh(seed * 83.0 + j * 6.1) - 0.5) * w * 0.8 * (1.0 - exp(-age * 1.2));
				}
				float qw = w / col_share;
				float ql = qw * (win.y / win.x) / cell_aspect;

				float ql0 = ql;
				ql = clamp(length(vel) * gap * 1.7, ql, ql * (fine > 0.5 ? streak_fine : streak_max));


				float held = 1.0;
				if (fine > 0.5) {

					float ppm = abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y * 0.5;
					if (PROJECTION_MATRIX[3][3] < 0.5) {
						ppm /= max(-(VIEW_MATRIX * vec4(c, 1.0)).z, 0.1);
					}
					float fat = max(1.0, min_px / max(qw * ppm, 1.0e-3));
					qw *= fat;

					held = inversesqrt(fat);
				}


				vec3 al = tn - view * dot(tn, view);
				float all = length(al);
				al = all > 1.0e-4 ? al / all : INV_VIEW_MATRIX[1].xyz;
				vec3 ac = normalize(cross(view, al));


				float ang = (hsh(seed * 57.0 + j * 3.7) - 0.5) * 0.55 * (ql0 / max(ql, 1.0e-4));
				vec2 q = vec2((UV.x - 0.5) * qw, (UV.y - 0.5) * ql);
				q = vec2(q.x * cos(ang) - q.y * sin(ang), q.x * sin(ang) + q.y * cos(ang));
				world = c + ac * (q.x + aside) + al * q.y;

				float row = mix(win_rows.x, win_rows.y, hsh(seed * 29.0 + j * 5.3));
				v_win = vec4(0.5 - 0.5 * win.x, row, win.x, win.y);
				v_mirror = step(0.5, hsh(seed * 31.0 + j * 2.9));
				f = mix(smoke_cells.x, smoke_cells.y, hsh(seed * 13.0 + j * 7.3)) + age * smoke_rate;


				float o = clamp(age / life_j, 0.0, 1.0);
				v_alpha = smoothstep(0.0, 0.05, age) * (1.0 - smoothstep(0.5, 1.0, o)) * mix(1.0, 0.6, o)
					* clamp(dens * sqrt(max(puffs / n_puffs, 1.0)) * exp(-tau * decay) * 1.4, 0.0, 1.0);
				if (fine > 0.5) {



					v_alpha = smoothstep(0.0, 0.04, age) * (1.0 - smoothstep(0.72, 1.0, o))
						* clamp(dens * exp(-tau * decay) * 1.25, 0.0, 1.0) * held;
					v_fray = smoothstep(0.22, 0.95, o) * fray;


					float hot = kind == 2 ? 0.0 : heat * exp(-tau * (0.45 + decay));

					float left_g = 1.0 - clamp(age / (glow_age * (0.5 + hot)), 0.0, 1.0);
					v_glow = hot * left_g * left_g;


					v_alpha *= smoothstep(emerge * 0.7, emerge * 1.15 + 0.01, length(laid - p0));
				}
				v_shade = smoke_shade[min(kind, 3)];
				v_lit = smoke_lit[min(kind, 3)];
			}
		} else {
			vec3 pos = bd_path(p0, v0, k, tl, bnc, keep, skid, t, vel, ts);
			float speed = length(vel);
			if (kind == 4) {

				float life = max(stop, 0.05);
				if (t > life) {
					hide = true;
				} else {
					vec3 dir = speed > 0.2 ? -vel / speed : vec3(0.0, 1.0, 0.0);
					vec3 al = dir - view * dot(dir, view);
					float all = length(al);
					al = all > 1.0e-4 ? al / all : INV_VIEW_MATRIX[1].xyz;
					vec3 ac = normalize(cross(view, al));
					float len = clamp(speed * hang, 0.06, 2.6);
					world = pos + al * ((1.0 - UV.y) * len) + ac * ((UV.x - 0.5) * r1.x);
					v_spark = 1.0 - t / life;
					v_alpha = heat;
				}
			} else {

				float burn = heat * (1.0 - smoothstep(stop - 0.35, stop, t)) * smoothstep(0.0, 0.06, t);

				burn *= fine > 0.5 ? smoothstep(emerge * 0.7, emerge * 1.15 + 0.01, length(pos - p0)) : 1.0;
				if (burn < 0.04 || kind == 2) {
					hide = true;
				} else {

					vec3 dir = normalize(-vel * 0.22 + vec3(0.0, 1.0, 0.0));
					vec3 al = dir - view * dot(dir, view);
					float all = length(al);
					al = all > 1.0e-4 ? al / all : INV_VIEW_MATRIX[1].xyz;
					vec3 ac = normalize(cross(view, al));
					float flick = 0.85 + 0.3 * hsh(floor(t * 17.0) + seed * 71.0);

					float len = flame_len * (0.4 + 0.6 * burn) * sqrt(max(sc, 0.03)) * flick * mix(1.0, flame_fine, fine);
					float wd = len * (flame_win.z / flame_win.w) * cell_aspect;
					world = pos + al * ((1.0 - UV.y) * len - 0.1 * len) + ac * ((UV.x - 0.5) * wd);
					v_win = flame_win;
					v_mirror = step(0.5, hsh(seed * 31.0));

					float ph = fract(t * flame_cells.z / (2.0 * flame_cells.y) + seed * 3.7);
					f = flame_cells.x + flame_cells.y * abs(ph * 2.0 - 1.0);
					v_alpha = burn;
				}
			}
		}
	}
	f = clamp(f, 0.0, frames - 1.001);
	float i0 = floor(f);
	float i1 = min(i0 + 1.0, frames - 1.0);
	v_blend = f - i0;
	v_cells = vec4(mod(i0, grid.x), floor(i0 / grid.x), mod(i1, grid.x), floor(i1 / grid.x));
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_view_z = VERTEX.z;
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	if (hide || v_alpha <= 0.0005) {
		POSITION = vec4(4.0, 4.0, 0.5, 1.0);
	}
}

vec4 cell(vec2 cl, vec2 uv) {
	return texture(sheet, (cl + clamp(uv, 0.002, 0.998)) / grid);
}

vec4 frame_at(vec2 cl, vec2 uv, vec2 ox, vec2 oy, bool aa) {
	if (!aa) {
		return cell(cl, uv);
	}
	return (cell(cl, uv + ox + oy) + cell(cl, uv - ox + oy)
		+ cell(cl, uv + ox - oy) + cell(cl, uv - ox - oy)) * 0.25;
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(i + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(i + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	float dz = texture(depth_tex, SCREEN_UV).x;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, dz, 1.0);
	behind.xyz /= behind.w;
	float soft = smoothstep(0.0, 1.0, clamp((v_view_z - behind.z) / max(soft_dist, 1.0e-3), 0.0, 1.0));
	if (v_spark >= 0.0) {

		float across = 1.0 - smoothstep(0.0, 1.0, abs(UV.x - 0.5) * 2.0);
		float along = UV.y * UV.y;
		float a = across * along * v_spark * v_alpha * soft;
		ALBEDO = spark_col * (1.0 + 5.0 * v_spark) * a;
		ALPHA = clamp(a, 0.0, 1.0);
	} else {
		vec2 q = UV;
		if (v_mirror > 0.5) {
			q.x = 1.0 - q.x;
		}

		vec2 uv = vec2(v_win.x + q.x * v_win.z, v_win.y + q.y * v_win.w);
		vec2 px = uv * vec2(textureSize(sheet, 0)) / grid;
		float squeeze = max(length(dFdx(px)), length(dFdy(px)));
		bool aa = squeeze > aa_from;
		vec2 ox = dFdx(uv) * 0.25;
		vec2 oy = dFdy(uv) * 0.25;
		vec4 tex = mix(frame_at(v_cells.xy, uv, ox, oy, aa), frame_at(v_cells.zw, uv, ox, oy, aa), v_blend);


		float lum = max(max(tex.r, tex.g), tex.b);
		float mn = min(min(tex.r, tex.g), tex.b);
		float sat = (lum - mn) / max(lum, 1.0e-4);
		float fire = smoothstep(fire_lo, fire_hi, sat * lum);
		vec3 col;
		float al;
		float mask = 1.0;
		if (v_head > 0.5) {

			col = tex.rgb * (fire * fire_energy);
			al = tex.a * fire;
			mask = smoothstep(0.0, 0.3, UV.y) * smoothstep(0.0, 0.12, UV.x) * (1.0 - smoothstep(0.88, 1.0, UV.x));
		} else {



			float tear = vn(vec2(UV.x * 5.0 + v_seed * 41.0, v_seed * 17.0)) - 0.5;
			float top = smoothstep(0.0, 0.36 + 0.12 * tear, UV.y);
			float foot = 1.0 - smoothstep(0.62 + 0.12 * tear, 1.0, UV.y);
			float sides = smoothstep(0.0, 0.14, UV.x) * (1.0 - smoothstep(0.86, 1.0, UV.x));
			mask = top * foot * sides;


			float grey = dot(tex.rgb, vec3(0.299, 0.587, 0.114)) / max(tex.a, 1.0e-4);
			float lit = clamp((grey - grey_range.x) / max(grey_range.y - grey_range.x, 1.0e-4), 0.0, 1.0);
			col = mix(v_shade, v_lit, lit) * tex.a * (1.0 - fire) * night_k;
			al = tex.a * (1.0 - fire);
			if (fine > 0.5) {

				float plain = smoothstep(plain_from.x, plain_from.y, squeeze);
				float across = abs(UV.x - 0.5) * 2.0;
				float body = mix(al, (1.0 - smoothstep(0.26, 0.64, across)) * 0.82, plain);
				lit = mix(lit, 0.5, plain);


				float patch = mix(vn(UV * vec2(3.0, 5.0) + v_seed * 23.0), 0.5, plain);
				float keep = smoothstep(v_fray - 0.1, v_fray + 0.22, body * (0.5 + 0.8 * patch));
				al = body * keep;
				col = mix(v_shade, v_lit, lit) * al * night_k;



				float core = 1.0 - smoothstep(0.0, 0.42, across);
				float g = v_glow * core * core;
				vec3 lit_by = mix(vec3(0.85, 0.16, 0.02), vec3(1.0, 0.46, 0.10), smoothstep(0.08, 0.45, g));
				lit_by = mix(lit_by, vec3(1.0, 0.80, 0.46), smoothstep(0.5, 0.95, g));
				col = col * (1.0 - 0.75 * g) + lit_by * (g * glow_energy * max(al, 0.6 * core * v_glow));
			}
		}
		float kk = v_alpha * soft * mask * opacity;
		ALBEDO = col * kk;
		ALPHA = clamp(al * kk, 0.0, 1.0);
	}
}
