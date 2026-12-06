





















uniform sampler2D roof_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D roof_nrm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float tile_m = 2.5;
uniform float rows = 0.0;
uniform float cols = 0.0;
uniform float waves = 0.0;

uniform float sheet_w = 0.98;
uniform float sheet_l = 1.6;

uniform float eave_y = 0.0;
uniform float roof_seed = 0.0;
uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float bump : hint_range(0.0, 3.0) = 1.2;

uniform float vary : hint_range(0.0, 0.5) = 0.08;
uniform float renewed : hint_range(0.0, 0.5) = 0.06;
uniform float metal : hint_range(0.0, 1.0) = 0.0;
uniform float rough_min : hint_range(0.0, 1.0) = 0.35;

uniform float moss : hint_range(0.0, 1.0) = 0.3;
uniform vec3 moss_col : source_color = vec3(0.17, 0.19, 0.11);
uniform vec3 lichen_col : source_color = vec3(0.60, 0.58, 0.46);
uniform float grime : hint_range(0.0, 1.0) = 0.4;

uniform float roof_snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_tint : source_color = vec3(0.82, 0.85, 0.90);
uniform vec3 snow_shade : source_color = vec3(0.70, 0.78, 0.94);
uniform float snow_cling : hint_range(0.0, 1.0) = 0.42;
uniform float snow_soft : hint_range(0.02, 0.8) = 0.34;
uniform float snow_rough : hint_range(0.0, 1.0) = 0.60;

uniform float dust : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dust_col : source_color = vec3(0.72, 0.62, 0.48);

uniform float ghost : hint_range(0.0, 1.0) = 1.0;

varying vec3 v_local;
varying vec3 v_ln;
varying vec4 v_col;


float vroof_lum(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}




void vroof_surface(vec3 p, vec3 nl, vec4 vc, out vec3 alb, out float rough, out vec3 n_out, out float ao,
		out float metallic) {

	vec3 t = cross(vec3(0.0, 1.0, 0.0), nl);
	float tl = length(t);
	t = tl > 1e-3 ? t / tl : vec3(1.0, 0.0, 0.0);
	vec3 b = cross(nl, t);
	float under = 1.0 - smoothstep(-0.25, 0.05, nl.y);
	float sb = max(b.y, 0.06);
	float u_m = dot(p, t) + roof_seed * 0.173;
	float e_m = max(p.y - eave_y, 0.0) / sb;
	bool cap = vc.a < 0.5;
	vec2 seed2 = vec2(roof_seed * 0.0131, roof_seed * 0.0071);


	vec2 cu = vec2(u_m, -e_m) / tile_m;
	vec2 cdx = dFdx(cu);
	vec2 cdy = dFdy(cu);

	vec4 a;
	vec4 nr;
	float shade = 0.0;
	float lip = 0.0;
	float seam = 0.0;
	float newer = 0.0;
	float r_var = 0.5;
	float low = 1.0 - smoothstep(0.0, 3.2, e_m);
	if (cap) {

		vec3 cd = normalize(vc.rgb * 2.0 - 1.0);
		float s = dot(p, cd);
		float cap_l = waves > 0.0 ? 1.0 : 0.40;
		float ci = floor(s / cap_l);
		float fs = fract(s / cap_l);
		r_var = hash12(vec2(ci, 7.0) + seed2);
		a = textureLod(roof_albedo, vec2(s / tile_m + 0.37, 0.41 + r_var * 0.3), 5.5);
		nr = vec4(0.5, 0.5, textureLod(roof_nrm, vec2(s / tile_m, 0.4), 5.0).b, 1.0);
		shade = 1.0 - smoothstep(0.0, 0.05, fs * cap_l);
		lip = 1.0 - smoothstep(0.0, 0.015, (1.0 - fs) * cap_l);
		a.a = 0.65;
	} else if (waves > 0.0) {

		float course = floor(e_m / sheet_l);
		float fe = fract(e_m / sheet_l);
		float ua = u_m / sheet_w;
		float col = floor(ua);
		float fa = fract(ua);
		vec2 key = vec2(col, course * 1.7 + 3.0) + seed2;
		float r1 = hash12(key);
		float r3 = hash12(key + 23.9);
		r_var = hash12(key + 37.1);
		newer = step(1.0 - renewed, hash12(key + 51.7));
		vec2 uv = vec2(u_m / tile_m + floor(r1 * waves) / waves, -e_m / tile_m + r3);
		a = textureGrad(roof_albedo, uv, cdx, cdy);
		nr = textureGrad(roof_nrm, uv, cdx, cdy);


		float head_m = (1.0 - fe) * sheet_l;
		float foot_m = fe * sheet_l;
		shade = 1.0 - smoothstep(0.0, 0.07, head_m);
		lip = 1.0 - smoothstep(0.0, 0.012, foot_m);
		seam = 1.0 - smoothstep(0.0, 0.012, min(fa, 1.0 - fa) * sheet_w);
	} else {

		float band = floor(e_m / tile_m);
		float shift = cols > 0.0 ? floor(hash12(vec2(band, 3.3) + seed2) * cols) / cols : 0.0;
		vec2 uv = cu + vec2(rows > 0.0 ? shift : 0.0, 0.0);
		a = textureGrad(roof_albedo, uv, cdx, cdy);
		nr = textureGrad(roof_nrm, uv, cdx, cdy);
		float course = rows > 0.0 ? floor(e_m * rows / tile_m) : floor(e_m / 0.6);
		r_var = hash12(vec2(course, band * 1.3) + seed2);




		if (rows > 0.0) {
			float fc = fract(e_m * rows / tile_m);
			float c_m = tile_m / rows;

			float wob = (vnoise(vec2(u_m * 3.1, course * 7.3) + seed2 * 11.0) - 0.5) * 0.06;
			shade = smoothstep(1.0 - 0.22 + wob, 1.0, fc) * 0.8;
			lip = 1.0 - smoothstep(0.0, 0.012 / c_m, fc);
		}
	}
	float height = a.a;
	alb = a.rgb * tint;
	rough = nr.b;
	ao = mix(1.0, nr.a, 0.75);

	alb *= 1.0 + (r_var - 0.5) * 2.0 * vary;
	alb = mix(alb, alb * 1.14 + vec3(0.02), newer * 0.8);


	vec2 q = p.xz + seed2 * 97.0;
	float patchy = vnoise(q * 0.31) * 0.65 + vnoise(q * 1.1 + 4.0) * 0.35;
	alb *= 0.90 + 0.20 * patchy;
	float streak = vnoise(vec2(u_m * 2.3, e_m * 0.18) + seed2 * 31.0);
	alb *= 1.0 - grime * (0.10 + 0.18 * low) * smoothstep(0.35, 0.9, streak) * (1.0 - newer);

	float grow = moss * (0.25 + 0.75 * low) * (1.0 - newer * 0.85);
	float lap_low = 1.0 - smoothstep(0.25, 0.6, height);
	float bloom = smoothstep(0.45, 0.75, vnoise(q * 2.7 + 9.0));
	alb = mix(alb, moss_col * (0.8 + 0.4 * vroof_lum(a.rgb)), clamp(grow * (lap_low * 0.7 + shade * 0.5) * bloom, 0.0, 0.85));
	float spots = smoothstep(0.72, 0.78, vnoise(q * 9.0 + 2.0)) * smoothstep(0.4, 0.7, vnoise(q * 0.9));
	alb = mix(alb, lichen_col * (0.8 + 0.4 * vroof_lum(a.rgb)), spots * grow * 0.6);

	alb *= 1.0 - shade * 0.5;
	alb *= 1.0 + lip * 0.16;
	alb *= 1.0 - seam * 0.22;
	ao *= 1.0 - shade * 0.45;

	alb *= 1.0 - under * 0.55;


	float lying = 0.0;
	if (roof_snow > 0.0) {
		vec2 w = p.xz + seed2 * 53.0;
		float up = smoothstep(snow_cling, min(snow_cling + snow_soft, 1.0), nl.y);
		float drift = fbm2(w * 0.11 + 5.0) * 0.5 + 0.5;
		float ragged = fbm2(w * 1.25 + 3.0) * 0.5 + 0.5;
		float crumb = fbm2(w * 4.5 + 7.0) * 0.5 + 0.5;
		float steep = smoothstep(0.55, 0.85, nl.y);


		float cover = drift * 0.6 + ragged * 0.3 + crumb * 0.1 + (0.5 - height) * 0.16;
		float want = roof_snow * (0.35 + 0.65 * steep) * up;
		float edge = cover - (1.0 - want);
		float eaa = fwidth(edge) * 1.2;
		lying = smoothstep(-0.006 - eaa, 0.014 + eaa, edge) * step(0.001, want) * step(0.0, nl.y);
		vec3 lay = mix(snow_shade, snow_tint, 0.5 + 0.5 * ragged) * (0.965 + 0.07 * crumb);
		alb = mix(alb, lay, lying);
		rough = mix(rough, snow_rough, lying);
		ao = mix(ao, 1.0, lying * 0.85);
	}

	if (dust > 0.0) {
		float low_d = 1.0 - smoothstep(0.30, 0.70, height);
		alb = mix(alb, dust_col * (0.85 + 0.3 * patchy), dust * (0.2 + 0.5 * low_d) * (1.0 - under));
	}
	rough = clamp(max(rough, rough_min), 0.0, 1.0);
	metallic = metal * (1.0 - lying) * (1.0 - newer * 0.3);

	vec2 nxy = (nr.rg * 2.0 - 1.0) * bump * (1.0 - lying * 0.85);
	n_out = normalize(nl + t * nxy.x + b * nxy.y);
}
