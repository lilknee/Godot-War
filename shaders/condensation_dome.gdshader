shader_type spatial;





































render_mode blend_mix, depth_draw_never, cull_back, shadows_disabled, specular_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

uniform sampler3D noise_tex : filter_linear, repeat_enable;


uniform float far_half = 0.0;

uniform vec3 centre = vec3(0.0);

















uniform vec4 pose_a = vec4(1.0, 0.4, 0.06, 0.0);
uniform vec4 pose_b = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec3 pose_c = vec3(0.0, 0.0, 1.0);


uniform float fray = 0.85;

uniform float seed = 0.0;

uniform vec3 glow_color : source_color = vec3(1.0, 0.6, 0.24);
uniform float fire_r = 2.0;
uniform vec3 flash_color : source_color = vec3(1.0, 0.9, 0.76);

uniform vec3 cloud_color : source_color = vec3(0.96, 0.96, 0.95);
uniform vec3 thin_tint : source_color = vec3(0.82, 0.88, 0.97);

uniform vec3 sun_toward = vec3(0.3, 0.8, 0.2);


uniform float sun_stop = 0.55;


uniform float bounce = 0.32;


uniform float sun_gain = 1.0;
uniform float fire_gain = 1.0;

uniform int max_steps = 10;

varying float v_thick;
varying float v_sun;
varying float v_relief;


float noise3(vec3 p) {
	return textureLod(noise_tex, p, 0.0).r;
}


void fragment() {
	float front = pose_a.x;
	float edge = pose_a.y;
	float lump = pose_a.z;
	float hollow = pose_a.w;
	float density = pose_b.x;
	float breakup = pose_b.y;
	float boil = pose_b.z;
	float whole = pose_b.w;
	float flash = pose_c.x;
	float glow = pose_c.y;
	float ik = 1.0 / max(pose_c.z, 0.2);
	bool ortho = PROJECTION_MATRIX[3][3] > 0.5;
	vec3 rd_view = ortho ? vec3(0.0, 0.0, -1.0) : normalize(VERTEX);
	vec3 ro = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 rd = normalize((INV_VIEW_MATRIX * vec4(rd_view, 0.0)).xyz);
	vec3 o = ro - centre;

	vec3 os = vec3(o.x, o.y * ik, o.z);
	vec3 rs = vec3(rd.x, rd.y * ik, rd.z);
	float ra = dot(rs, rs);


	float rmax = front * (1.0 + lump) + edge;
	float b = dot(os, rs);
	float h = b * b - ra * (dot(os, os) - rmax * rmax);
	if (h <= 0.0) {
		discard;
	}
	h = sqrt(h);
	float s0 = max((-b - h) / ra, 0.0);
	float s1 = (-b + h) / ra;


	if (rd.y < -1e-4) {
		s1 = min(s1, -o.y / rd.y);
	}


	float depth = textureLod(depth_tex, SCREEN_UV, 0.0).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 scene = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, depth) * 2.0 - 1.0, 1.0);
#else
	vec4 scene = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
#endif
	scene.xyz /= scene.w;
	float s_scene = ortho ? (VERTEX.z - scene.z) : (length(scene.xyz) - length(VERTEX));
	s1 = min(s1, s_scene);


	float s_mid = -dot(o, rd);
	if (far_half < 0.5) {
		s1 = min(s1, s_mid);
	} else {
		s0 = max(s0, s_mid);
	}


	float rin = front * (1.0 - lump) * hollow - edge;
	if (rin > 0.0) {
		float hi = b * b - ra * (dot(os, os) - rin * rin);
		if (hi > 0.0) {
			hi = sqrt(hi);
			if (far_half < 0.5) {
				s1 = min(s1, (-b - hi) / ra);
			} else {
				s0 = max(s0, (-b + hi) / ra);
			}
		}
	}
	float len = s1 - s0;
	if (len <= 0.0) {
		discard;
	}



	int steps = int(clamp(ceil(len / max(front * 0.09, 0.25)), 3.0, float(max_steps)));
	float ds = len / float(steps);
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	vec3 so = vec3(seed * 0.137, seed * 0.071, seed * 0.113);

	float inv_front = 1.0 / max(front, 0.1);
	vec3 sun_l = normalize(sun_toward);
	vec3 sun_n = sun_l * 0.09;
	vec3 sun_s = vec3(sun_l.x, sun_l.y * ik, sun_l.z);
	float sun_a = dot(sun_s, sun_s);
	float rin_soft = max(front * 0.14, edge * 2.0);

	float deep = front * (1.0 - lump * 1.1) - edge * 2.5;
	float thr = breakup * 0.42;

	vec3 fire_p = vec3(0.0, fire_r * 0.2, 0.0);
	float inv_fire2 = 1.0 / max(fire_r * fire_r, 0.01);

	float trans = 1.0;
	float w_acc = 0.0;
	float sun_acc = 0.0;
	float relief_acc = 0.0;
	float lit = 0.0;
	for (int i = 0; i < steps; i++) {
		float s = s0 + (float(i) + jitter) * ds;
		vec3 q = o + rd * s;
		vec3 qs = vec3(q.x, q.y * ik, q.z);
		float r = length(qs);
		vec3 dir = qs / max(r, 1e-3);



		float prof = 1.0;
		float rim = 0.0;
		if (r > deep) {
			float nl = noise3(dir * 0.42 + so);
			float nm = noise3(dir * 1.3 + so.yzx);
			float rf = front * (1.0 + lump * ((nl * 2.0 - 1.0) * 0.65 + (nm * 2.0 - 1.0) * 0.45));
			prof = 1.0 - smoothstep(rf - edge, rf + edge * 0.25, r);

			rim = smoothstep(rf - edge * 2.5, rf, r);
		}
		prof *= smoothstep(rin, rin + rin_soft, r);


		vec3 fq = q - fire_p;
		prof *= smoothstep(0.55, 1.15, length(fq) / max(fire_r, 0.1));
		if (prof <= 0.002) {
			continue;
		}

		vec3 pn = q * inv_front;
		float n1 = noise3(pn * 0.55 + so.zxy + vec3(0.0, boil, 0.0));
		float n2 = noise3(pn * 1.45 + so.yzx - vec3(boil * 1.6, 0.0, boil * 0.7));
		float damp = n1 * 0.62 + n2 * 0.38;


		float body = mix(0.55 + damp * 0.9, smoothstep(thr, thr + 0.28, damp) * 1.4, breakup);
		body *= mix(1.0, smoothstep(0.28, 0.68, damp) * 1.35, rim * fray);
		float sigma = density * prof * body;
		if (sigma <= 0.0) {
			continue;
		}
		float a = 1.0 - exp(-sigma * ds);
		float w = trans * a;
		w_acc += w;


		float bs = dot(qs, sun_s);
		float hs = bs * bs - sun_a * (r * r - front * front);
		float path = hs > 0.0 ? max((-bs + sqrt(hs)) / sun_a, 0.0) : 0.0;
		if (rin > 0.0) {
			float hi2 = bs * bs - sun_a * (r * r - rin * rin);
			if (hi2 > 0.0) {
				hi2 = sqrt(hi2);
				float e0 = max((-bs - hi2) / sun_a, 0.0);
				float e1 = min((-bs + hi2) / sun_a, path);
				path -= max(e1 - e0, 0.0);
			}
		}
		sun_acc += w * exp(-density * path * sun_stop);


		float n_sun = noise3((q + sun_n * front) * inv_front * 0.55 + so.zxy + vec3(0.0, boil, 0.0));
		relief_acc += w * clamp(0.5 + (n1 - n_sun) * 4.5, 0.0, 1.0);


		lit += w / (1.0 + dot(fq, fq) * inv_fire2);
		trans *= 1.0 - a;
		if (trans < 0.015) {
			break;
		}
	}
	float alpha = 1.0 - trans;
	if (alpha < 0.003) {
		discard;
	}
	float inv_w = 1.0 / max(w_acc, 1e-5);
	v_sun = sun_acc * inv_w;
	v_relief = relief_acc * inv_w;
	v_thick = max(whole, smoothstep(0.35, 0.95, alpha));



	float core = 0.0;
	if (far_half < 0.5) {
		vec3 fo = o - fire_p;
		float fb = dot(fo, rd);
		vec3 miss = fo - rd * fb;
		core = exp(-dot(miss, miss) * inv_fire2 * 0.4);
	}



	float fire_k = clamp(core * glow * 0.3, 0.0, 0.9);
	ALBEDO = cloud_color * mix(thin_tint, vec3(1.0), smoothstep(0.15, 0.75, alpha))
		* (1.0 - fire_k);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	EMISSION = glow_color * glow * (lit * inv_w * 0.35 + core * 0.75)
		+ flash_color * flash * (1.0 - fire_k);
	ALPHA = clamp(alpha, 0.0, 0.985);
}


void light() {




	float mu = dot(-LIGHT, VIEW);
	float g = 0.5;
	float hg = (1.0 - g * g) / (4.0 * PI * pow(max(1.0 + g * g - 2.0 * g * mu, 1e-4), 1.5));
	float phase = mix(1.0 / (4.0 * PI), hg, 0.5);
	float k;
	if (LIGHT_IS_DIRECTIONAL) {





		float vis = mix(v_sun, 1.0, bounce * v_thick);
		k = mix(0.55 / PI + phase * 0.5, 1.0 / PI, v_thick) * vis * sun_gain;
	} else {

		k = phase * fire_gain;
	}

	k *= mix(0.62, 1.24, v_relief);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * k;
}
