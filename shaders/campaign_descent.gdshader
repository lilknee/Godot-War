shader_type canvas_item;
render_mode blend_disabled, unshaded;
















































uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
global uniform float campaign_night;




uniform vec2 centre = vec2(0.5, 0.5);

uniform vec2 uv_mx = vec2(560.0, 0.0);
uniform vec2 uv_my = vec2(0.0, 560.0);

uniform float m_px = 0.4;

uniform float alt = 200.0;

uniform float stream = 0.0;
uniform float stream_v = 1.0;

uniform float zoom_v = 0.0;

uniform float veil = 0.0;

uniform float since = -2.0;
uniform float until = 100000.0;

uniform float wall_m = -1000.0;
uniform float wall_d = -1.0;
uniform float wall_k = 0.85;

uniform vec2 drift = vec2(0.0);
uniform vec2 drift_v = vec2(0.0);


uniform float cover = 0.6;
uniform float haze = 0.22;
uniform float snow = 0.0;
uniform float shade = 0.2;

uniform vec3 lit_col : source_color = vec3(0.97, 0.975, 0.98);
uniform vec3 shade_col : source_color = vec3(0.70, 0.74, 0.80);
uniform vec3 air_col : source_color = vec3(0.80, 0.84, 0.89);
uniform vec3 flake_col : source_color = vec3(0.97, 0.98, 1.0);


uniform vec4 card_box = vec4(0.5, 0.78, 0.16, 0.05);
uniform float card_a = 0.0;

uniform vec3 card_tone = vec3(1.0);




uniform int layers : hint_range(2, 7) = 5;

uniform int taps : hint_range(1, 32) = 14;

uniform float shutter : hint_range(0.0, 0.12) = 0.03;

uniform float blur_max : hint_range(0.0, 0.2) = 0.05;

uniform float air_soft : hint_range(0.0, 5.0) = 1.8;

uniform float tile_m : hint_range(100.0, 4000.0) = 480.0;

uniform float edge : hint_range(0.01, 0.4) = 0.07;

uniform float light_k : hint_range(0.0, 12.0) = 7.0;

uniform float light_m : hint_range(1.0, 200.0) = 26.0;


uniform vec2 sun = vec2(-0.958, 0.286);

uniform float sun_cot : hint_range(0.2, 4.0) = 1.83;

uniform vec3 shadow_col : source_color = vec3(0.70, 0.76, 0.88);

uniform float opacity : hint_range(0.0, 1.0) = 0.9;

uniform float come_in : hint_range(0.5, 1.0) = 0.8;

uniform float passing : hint_range(0.05, 0.6) = 0.3;
uniform float gone : hint_range(0.0, 0.2) = 0.05;

uniform float fog_k : hint_range(0.0, 1.0) = 0.65;
uniform float fog_blur : hint_range(0.0, 6.0) = 3.0;

uniform float flake_m : hint_range(1.0, 40.0) = 8.0;
uniform float flake_r : hint_range(0.02, 2.0) = 0.24;

uniform float bokeh_px : hint_range(1.0, 20.0) = 3.5;

uniform float vignette : hint_range(0.0, 1.0) = 0.22;

uniform float card_dark : hint_range(0.0, 1.0) = 0.22;


vec3 hash32(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yxz + 33.33);
	return fract((p3.xxy + p3.yzz) * p3.zyx);
}



float ign(vec2 p) {
	return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}


mat2 turn(float a) {
	return mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
}





float cloud(vec2 q, float bias, float wispy) {
	vec2 uv = q / tile_m;
	vec4 a = texture(clouds, uv, bias);
	vec4 b = texture(clouds, turn(1.1) * uv * 2.37 + vec2(0.31, 0.77), bias);
	float body = mix(a.r, a.b, wispy);
	return body * 0.55 + a.g * 0.21 + b.r * 0.14 + a.a * 0.06 + b.a * 0.04;
}




float bank(float n, float f, float soft) {
	float t = 0.74 - clamp(f, 0.0, 1.0) * 0.42;
	return smoothstep(t - soft, t + soft, n);
}



float seg(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;
	float h = clamp(dot(p - a, ab) / max(dot(ab, ab), 1e-6), 0.0, 1.0);
	return length(p - a - ab * h);
}


void fragment() {
	vec2 duv = SCREEN_UV - centre;

	vec2 g = uv_mx * duv.x + uv_my * duv.y;
	float night2 = campaign_night * campaign_night;


	vec2 px = 1.0 / SCREEN_PIXEL_SIZE;
	float blur = clamp(abs(zoom_v) * shutter, 0.0, blur_max);
	float span = length(duv * px) * blur;
	int n_taps = int(clamp(ceil(span / 1.5), 1.0, float(taps)));
	float jit = ign(FRAGCOORD.xy);
	float lod = log2(max(span / float(n_taps), 1.0));
	vec3 acc = vec3(0.0);
	for (int k = 0; k < 32; k++) {
		if (k >= n_taps) {
			break;
		}
		float s = (float(k) + jit) / float(n_taps);
		vec3 c = textureLod(screen_tex, centre + duv * (1.0 - blur * s), lod).rgb;
		acc += c * c;
	}
	vec3 col = sqrt(acc / float(n_taps));


	vec3 soft = textureLod(screen_tex, SCREEN_UV, air_soft * veil).rgb;
	col = mix(col, soft, clamp(veil * 0.5, 0.0, 1.0));

	float n = float(layers);
	float w0 = floor(stream);
	float wf = fract(stream);
	vec3 moon = vec3(0.30, 0.36, 0.52);
	vec3 lit = mix(lit_col, lit_col * moon, night2);
	vec3 dark = mix(shade_col, shade_col * moon * 0.8, night2);
	vec3 air = mix(air_col, air_col * moon, night2);
	float dusk = smoothstep(0.0, 0.35, campaign_night) * (1.0 - smoothstep(0.5, 1.0, campaign_night));
	vec3 lilac = mix(vec3(1.0), vec3(0.97, 0.94, 0.98), dusk);
	lit *= lilac;
	dark *= lilac;
	air *= lilac;


	float sh = 1.0;
	for (int j = 0; j < 8; j++) {
		if (j >= layers) {
			break;
		}
		float m = w0 - float(j);
		float d = 1.0 - (wf + float(j)) / n;
		if (m < since || m > until || abs(m - wall_m) < 0.5) {
			continue;
		}
		vec3 r = hash32(vec2(m, 7.13));
		mat2 rot = turn(r.x * TAU);
		float env = smoothstep(1.0, come_in, d) * smoothstep(gone, passing, d);


		vec2 q = rot * (g + sun * alt * (1.0 - d) * sun_cot + drift * 0.25) + r.yz * 4096.0;
		float cov = cover * 0.42 * mix(0.6, 1.4, r.y);
		float b = bank(cloud(q, 1.5, step(0.72, r.z)), cov, edge * 1.6);
		sh *= 1.0 - shade * b * env * veil * smoothstep(0.2, 0.55, d);
	}
	if (wall_d > 0.0) {
		vec3 r = hash32(vec2(wall_m, 7.13));
		vec2 q = turn(r.x * TAU) * (g + sun * alt * (1.0 - wall_d) * sun_cot) + r.yz * 4096.0;
		float env = smoothstep(gone, passing, wall_d);
		sh *= 1.0 - shade * 0.5 * bank(cloud(q, 1.5, 0.0), min(cover * 0.42 + wall_k * 0.35, 0.85), edge * 1.6) * env;
	}
	col = mix(col * shadow_col, col, sh);
	col = mix(col, air, clamp(haze * veil, 0.0, 1.0));


	float dd = stream_v / n * shutter;
	for (int j = 0; j < 9; j++) {
		bool is_wall = j == 8;
		if (!is_wall && j >= layers) {
			continue;
		}
		float m = is_wall ? wall_m : w0 - float(j);
		float d = is_wall ? wall_d : 1.0 - (wf + float(j)) / n;
		if (is_wall) {
			if (wall_d <= 0.0) {
				continue;
			}
		} else if (m < since || m > until || abs(m - wall_m) < 0.5) {
			continue;
		}
		vec3 r = hash32(vec2(m, 7.13));
		mat2 rot = turn(r.x * TAU);
		vec2 off = r.yz * 4096.0;
		float env = is_wall ? smoothstep(gone, passing, d)
				: smoothstep(1.0, come_in, d) * smoothstep(gone, passing, d);
		if (env <= 0.0) {
			continue;
		}
		float near = smoothstep(passing + 0.12, gone, d);
		float bias = near * fog_blur;
		float soft_e = edge * (1.0 + near * 2.5);
		float cov = is_wall ? min(cover * 0.42 + wall_k * 0.35, 0.85) : cover * 0.42 * mix(0.6, 1.4, r.y);
		float wispy = is_wall ? 0.0 : step(0.72, r.z);


		vec2 q0 = rot * (g * d + drift * 0.25) + off;
		vec2 q1 = rot * (g * (d + dd) + (drift - drift_v * shutter) * 0.25) + off;
		float n0 = cloud(q0, bias, wispy);
		float n1 = cloud(q1, bias, wispy);
		float b = (bank(n0, cov, soft_e) + bank(n1, cov, soft_e)) * 0.5;


		float ns = cloud(q0 + rot * sun * light_m, bias, wispy);
		float l = clamp(0.62 + (n0 - ns) * light_k, 0.0, 1.0);
		vec3 c = mix(dark, lit, l);

		c = mix(c, lit, smoothstep(0.55, 1.0, b) * 0.35);

		c = mix(c, air, near * fog_k);
		float k = is_wall ? 0.97 : mix(0.62, 0.95, r.x);
		float a = b * env * k * opacity * (is_wall ? 1.0 : veil) * mix(1.0, 0.6, near);
		col = mix(col, c, clamp(a, 0.0, 1.0));


		if (snow > 0.0) {
			vec2 p0 = g * d + drift;
			vec2 p1 = g * (d + min(dd, d * 0.1)) + drift - drift_v * shutter;
			float trail = length(p1 - p0);
			vec2 cell = floor((p0 + p1) * 0.5 / flake_m);
			float best = 0.0;
			for (int cy = -1; cy <= 1; cy++) {
				for (int cx = -1; cx <= 1; cx++) {
					vec2 cc = cell + vec2(float(cx), float(cy));
					vec3 h = hash32(cc + vec2(m * 17.0, m * 3.0));
					if (h.z > snow * 0.09) {
						continue;
					}
					vec2 f = (cc + h.xy) * flake_m;
					float rr = flake_r * (0.55 + h.x * 0.9);

					float rp = rr / max(d * m_px, 1e-4);
					float aa = max(d * m_px, 1e-4);
					float big = max(rp / bokeh_px, 1.0);
					float soft_f = aa * (0.8 + big * 0.7);
					float cov_f = 1.0 - smoothstep(rr - soft_f, rr + soft_f, seg(f, p0, p1));


					float spread = pow(2.0 * rr / (2.0 * rr + trail), 0.6);
					best = max(best, cov_f / pow(big, 1.15) * smoothstep(0.6, 1.6, rp) * spread * (0.55 + h.y * 0.45));
				}
			}
			vec3 fc = mix(flake_col, flake_col * moon, night2) * lilac;
			col = mix(col, fc, clamp(best * env * (is_wall ? 1.0 : veil) * 0.7, 0.0, 1.0));
		}
	}


	vec2 vv = (SCREEN_UV - 0.5) * vec2(px.x / px.y, 1.0);
	col *= 1.0 - vignette * veil * smoothstep(0.25, 1.1, dot(vv, vv));
	vec2 cb = (SCREEN_UV - card_box.xy) / max(card_box.zw, vec2(1e-4));
	col = mix(col, card_tone, card_dark * card_a * (1.0 - smoothstep(0.0, 1.0, length(cb))));
	COLOR = vec4(col, 1.0);
}
