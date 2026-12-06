













uniform sampler2D sheet_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sheet_nrm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D iron_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D iron_nrm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float sheet_m = 1.8;
uniform float sheet_waves = 13.0;
uniform float iron_m = 2.0;

uniform float sheet_w = 0.97;
uniform float sheet_l = 1.55;

uniform float ridge_y = 5.0;
uniform float ridge_axis = 0.0;
uniform float long_span = 13.0;
uniform float slope_len = 6.0;
uniform float roof_seed = 0.0;
uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float bump : hint_range(0.0, 3.0) = 1.3;

uniform float vary : hint_range(0.0, 0.5) = 0.09;
uniform float iron_share : hint_range(0.0, 0.5) = 0.06;
uniform float lichen : hint_range(0.0, 1.0) = 0.5;
uniform vec3 lichen_pale : source_color = vec3(0.60, 0.58, 0.44);
uniform vec3 lichen_dark : source_color = vec3(0.15, 0.17, 0.11);

uniform float snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_col : source_color = vec3(0.88, 0.91, 0.96);
uniform vec3 snow_shade : source_color = vec3(0.66, 0.73, 0.85);


uniform sampler2D snow_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float snow_m = 0.45;

uniform float dust : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dust_col : source_color = vec3(0.72, 0.62, 0.48);

uniform float ghost : hint_range(0.0, 1.0) = 1.0;

varying vec3 v_local;
varying vec3 v_ln;


float roof_lum(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}




void roof_surface(vec3 p, vec3 nl, out vec3 alb, out float rough, out vec3 n_out, out float ao) {
	vec3 rd = ridge_axis < 0.5 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 0.0, 1.0);
	vec3 ad = ridge_axis < 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	float along = dot(p, rd);
	float acr = dot(p, ad);
	float side = acr >= 0.0 ? 1.0 : -1.0;

	float s = length(vec2(acr, ridge_y - p.y));
	float e = max(slope_len - s, 0.0);
	float course = floor(e / sheet_l);
	float fe = fract(e / sheet_l);

	float ua = (along + long_span * 0.5 + (side > 0.0 ? 0.0 : 0.41 * sheet_w)) / sheet_w;
	float col = floor(ua);
	float fa = fract(ua);
	vec2 key = vec2(col + side * 57.0, course * 1.7 + 3.0) + vec2(roof_seed * 0.013, roof_seed * 0.007);
	float r1 = hash12(key);
	float r2 = hash12(key + 11.3);
	float r3 = hash12(key + 23.9);
	float r4 = hash12(key + 37.1);
	float r5 = hash12(key + 51.7);
	bool iron = r2 < iron_share;

	vec2 cu = vec2(along, s) / sheet_m;
	vec2 dx = dFdx(cu);
	vec2 dy = dFdy(cu);
	vec2 uv = vec2(along / sheet_m + floor(r1 * sheet_waves) / sheet_waves, s / sheet_m + r3);
	vec4 a = textureGrad(sheet_albedo, uv, dx, dy);
	vec4 nr = textureGrad(sheet_nrm, uv, dx, dy);
	vec2 iuv = vec2(along / iron_m + r1, s / iron_m + r3);
	vec2 k_ir = vec2(sheet_m / iron_m);
	vec4 ia = textureGrad(iron_albedo, iuv, dx * k_ir, dy * k_ir);
	vec4 inr = textureGrad(iron_nrm, iuv, dx * k_ir, dy * k_ir);
	if (iron) {
		a = ia;
		nr = inr;
	}
	alb = a.rgb * (iron ? vec3(1.0) : tint);
	rough = nr.b;
	float height = a.a;

	alb *= 1.0 + (r4 - 0.5) * 2.0 * vary;
	float newer = step(0.90, r5) * (iron ? 0.0 : 1.0);
	alb = mix(alb, alb * 1.16 + vec3(0.02), newer * 0.8);

	float low = 1.0 - smoothstep(0.0, slope_len * 0.85, e);
	float grow = lichen * (0.35 + 0.65 * low) * (0.4 + 1.2 * r3) * (1.0 - newer * 0.8) * (iron ? 0.2 : 1.0);
	float spots = smoothstep(0.70, 0.76, vnoise(vec2(along, s) * 11.0 + key * 3.1))
			* smoothstep(0.35, 0.7, vnoise(vec2(along, s) * 1.3 + key));
	alb = mix(alb, lichen_pale * (0.8 + 0.4 * roof_lum(a.rgb)), spots * grow * 0.75);


	float head_m = (1.0 - fe) * sheet_l;
	float foot_m = fe * sheet_l;
	float shade = 1.0 - smoothstep(0.0, 0.07, head_m);
	float lip = 1.0 - smoothstep(0.0, 0.012, foot_m);
	alb *= 1.0 - shade * 0.55;
	alb = mix(alb, lichen_dark, shade * grow * 0.5 * smoothstep(0.4, 0.7, vnoise(vec2(along * 4.0, course))));
	alb *= 1.0 + lip * 0.18;
	float seam = 1.0 - smoothstep(0.0, 0.012, min(fa, 1.0 - fa) * sheet_w);
	alb *= 1.0 - seam * 0.25;
	ao = 1.0 - shade * 0.5;





	float lie = 0.0;
	if (snow > 0.0) {
		float courses = max(floor(slope_len / sheet_l), 1.0);

		float slid = smoothstep(0.60, 0.64, vnoise(vec2(col * 0.47 + side * 13.1, roof_seed * 0.013 + side * 3.7)))
				* step(0.25, snow);

		float stop = floor(courses * mix(0.35, 0.85, hash12(vec2(col + side * 57.0, 9.1) + roof_seed * 0.01)));
		float from_top = courses - 1.0 - course;
		float bare = slid * step(from_top, stop - 1.0) * step(0.5, course);

		float trough = 1.0 - smoothstep(0.30, 0.70, height);

		float in_trough = smoothstep(0.55, 0.85, trough) * (0.55 + 0.45 * (1.0 - fe)) * (0.6 + 0.4 * vnoise(vec2(along * 2.3, s * 0.9)));
		float foot_lip = (1.0 - smoothstep(0.03, 0.18, foot_m + (vnoise(vec2(along * 6.0, course)) - 0.5) * 0.08));
		float on_bare = clamp(max(in_trough, foot_lip * trough * 1.2), 0.0, 1.0);
		lie = mix(1.0, on_bare, bare);

		float above_bare = slid * step(from_top - 1.0, stop - 1.0) * step(0.5, from_top);
		float rim = (1.0 - bare) * above_bare * (1.0 - smoothstep(0.0, 0.06, head_m));



		float gn = vnoise(vec2(along, s) * 9.0 + key * 3.1) * 0.6 + vnoise(vec2(along, s) * 27.0 + key) * 0.4;
		vec3 grain = vec3(0.97 + 0.05 * gn);
		float streaks = 0.96 + 0.04 * vnoise(vec2(along * 1.7, s * 0.25) + key);
		vec3 white = mix(snow_shade, snow_col, 0.90 + 0.10 * smoothstep(0.2, 0.8, height)) * grain * streaks;
		alb = mix(alb, white, lie);
		alb = mix(alb, snow_col * 1.05, rim * 0.35);
		rough = mix(rough, 0.82, lie);

		ao = mix(ao, 1.0, lie * 0.85);
	}

	if (dust > 0.0) {
		float trough_d = 1.0 - smoothstep(0.30, 0.70, height);
		alb = mix(alb, dust_col * (0.85 + 0.3 * vnoise(vec2(along, s) * 2.0)), dust * (0.25 + 0.5 * trough_d));
	}
	rough = clamp(max(rough, 0.55), 0.0, 1.0);

	vec3 up_slope = normalize(vec3(0.0, 1.0, 0.0) - nl * nl.y + vec3(0.0, 1e-4, 0.0));
	vec2 nxy = (nr.rg * 2.0 - 1.0) * bump * (1.0 - lie * 0.88);
	n_out = normalize(nl + rd * nxy.x + up_slope * nxy.y);

	ao *= mix(1.0, nr.a, 0.8 * (1.0 - lie * 0.85));
}
