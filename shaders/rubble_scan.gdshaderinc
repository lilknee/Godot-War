











uniform float rubble_scans = 0.0;
uniform sampler2DArray rubble_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray rubble_normal : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec3 rubble_mean_0 = vec3(0.3595, 0.2931, 0.2495);
uniform vec3 rubble_mean_1 = vec3(0.2910, 0.2411, 0.1914);
uniform vec3 rubble_mean_2 = vec3(0.1208, 0.0574, 0.0299);

uniform float rubble_scan_m = 2.0;
group_uniforms rubble_scan;


uniform float rubble_scan_hue : hint_range(0.0, 1.0) = 0.7;
uniform float rubble_scan_grain : hint_range(0.0, 1.5) = 1.0;
uniform float rubble_scan_bump : hint_range(0.0, 2.0) = 1.0;
uniform float rubble_scan_ao : hint_range(0.0, 1.0) = 0.8;
group_uniforms;

vec3 rubble_mean(float layer) {
	return layer < 0.5 ? rubble_mean_0 : (layer < 1.5 ? rubble_mean_1 : rubble_mean_2);
}


vec3 rubble_grain(vec3 scan, float layer, vec3 tone) {
	vec3 d = scan / max(rubble_mean(layer), vec3(0.02));
	float l = dot(d, vec3(0.3, 0.59, 0.11));
	vec3 g = mix(vec3(l), d, rubble_scan_hue);
	return tone * mix(vec3(1.0), g, rubble_scan_grain);
}





void rubble_tri(vec3 wp, vec3 n, float layer, out vec4 alb, out vec2 nr, out vec3 defl) {
	vec3 w = abs(n);
	w = w * w;
	w = w * w;
	w /= max(w.x + w.y + w.z, 1e-5);
	vec3 s = vec3(n.x < 0.0 ? -1.0 : 1.0, n.y < 0.0 ? -1.0 : 1.0, n.z < 0.0 ? -1.0 : 1.0);
	vec3 q = wp / rubble_scan_m;



	vec2 bx = vec2(-q.z, -q.y);
	vec2 by = vec2(q.x, q.z);
	vec2 bz = vec2(q.x, -q.y);
	vec2 fx = vec2(s.x, 1.0);
	vec2 fy = vec2(1.0, s.y);
	vec2 fz = vec2(s.z, 1.0);
	vec2 ux = bx * fx;
	vec2 uy = by * fy;
	vec2 uz = bz * fz;
	vec2 ux_dx = dFdx(bx) * fx, ux_dy = dFdy(bx) * fx;
	vec2 uy_dx = dFdx(by) * fy, uy_dy = dFdy(by) * fy;
	vec2 uz_dx = dFdx(bz) * fz, uz_dy = dFdy(bz) * fz;
	alb = vec4(0.0);
	nr = vec2(0.0);
	defl = vec3(0.0);
	float got = 0.0;
	if (w.x > 0.02) {
		vec4 a = textureGrad(rubble_albedo, vec3(ux, layer), ux_dx, ux_dy);
		vec4 t = textureGrad(rubble_normal, vec3(ux, layer), ux_dx, ux_dy);
		vec2 d = t.rg * 2.0 - 1.0;
		alb += a * w.x;
		nr += t.ba * w.x;
		defl += w.x * vec3(0.0, d.y, -d.x * s.x);
		got += w.x;
	}
	if (w.y > 0.02) {
		vec4 a = textureGrad(rubble_albedo, vec3(uy, layer), uy_dx, uy_dy);
		vec4 t = textureGrad(rubble_normal, vec3(uy, layer), uy_dx, uy_dy);
		vec2 d = t.rg * 2.0 - 1.0;
		alb += a * w.y;
		nr += t.ba * w.y;
		defl += w.y * vec3(d.x, 0.0, -d.y * s.y);
		got += w.y;
	}
	if (w.z > 0.02) {
		vec4 a = textureGrad(rubble_albedo, vec3(uz, layer), uz_dx, uz_dy);
		vec4 t = textureGrad(rubble_normal, vec3(uz, layer), uz_dx, uz_dy);
		vec2 d = t.rg * 2.0 - 1.0;
		alb += a * w.z;
		nr += t.ba * w.z;
		defl += w.z * vec3(d.x * s.z, d.y, 0.0);
		got += w.z;
	}
	alb /= max(got, 1e-4);
	nr /= max(got, 1e-4);
	defl /= max(got, 1e-4);
}





vec3 rubble_heap_col2(vec3 wp, vec3 n, float la, float lb, float mix_t, vec3 tone_a, vec3 tone_b,
		out float ao, out float rough, out float height, out vec3 wn) {
	vec4 a0 = vec4(0.0), a1 = vec4(0.0);
	vec2 r0 = vec2(0.0), r1 = vec2(0.0);
	vec3 d0 = vec3(0.0), d1 = vec3(0.0);
	float k = 0.0;
	if (mix_t < 0.98) {
		rubble_tri(wp, n, la, a0, r0, d0);
	}
	if (mix_t > 0.02) {
		rubble_tri(wp, n, lb, a1, r1, d1);
	}
	if (mix_t <= 0.02) {
		k = 0.0;
	} else if (mix_t >= 0.98) {
		k = 1.0;
	} else {

		float ha = r0.y + (1.0 - mix_t) * 1.2;
		float hb = r1.y + mix_t * 1.2;
		k = smoothstep(-0.08, 0.08, hb - ha);
	}
	vec3 col = mix(rubble_grain(a0.rgb, la, tone_a), rubble_grain(a1.rgb, lb, tone_b), k);
	ao = mix(1.0, mix(a0.a, a1.a, k), rubble_scan_ao);
	vec2 r = mix(r0, r1, k);
	rough = clamp(mix(0.75, 1.0, r.x), 0.0, 1.0);
	height = r.y;
	wn = normalize(n + mix(d0, d1, k) * rubble_scan_bump);
	return col;
}




vec3 rubble_plane_col(vec2 uv, float layer, vec3 tone, out float ao, out float rough, out vec2 tn) {
	vec2 u = uv / rubble_scan_m;
	vec4 a = texture(rubble_albedo, vec3(u, layer));
	vec4 t = texture(rubble_normal, vec3(u, layer));
	ao = mix(1.0, a.a, rubble_scan_ao);
	rough = clamp(mix(0.75, 1.0, t.b), 0.0, 1.0);

	tn = (t.rg * 2.0 - 1.0) * vec2(1.0, -1.0) * rubble_scan_bump;
	return rubble_grain(a.rgb, layer, tone);
}
