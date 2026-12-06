




















uniform vec3 weathered_col : source_color = vec3(0.62, 0.55, 0.44);
uniform float weather_gain : hint_range(0.0, 2.0) = 1.0;

uniform vec3 hay_tint : source_color = vec3(1.04, 0.96, 0.84);



uniform float streak : hint_range(0.0, 1.0) = 0.5;

uniform float weather_patch : hint_range(0.0, 1.0) = 0.35;

uniform float damp_dark : hint_range(0.0, 1.0) = 0.45;
uniform float normal_depth : hint_range(0.0, 2.0) = 1.0;
uniform float hay_rough : hint_range(0.0, 1.0) = 0.8;
uniform float hay_spec : hint_range(0.0, 1.0) = 0.35;

uniform float shape_ao : hint_range(0.0, 1.0) = 1.0;
group_uniforms snow;
uniform vec3 snow_col : source_color = vec3(0.87, 0.90, 0.95);


uniform vec3 snow_hollow : source_color = vec3(0.74, 0.83, 1.0);

uniform float snow_break : hint_range(0.0, 1.0) = 0.6;

uniform float snow_fleck : hint_range(0.0, 2.0) = 1.1;
uniform float snow_rough : hint_range(0.0, 1.0) = 0.6;
group_uniforms;



const float RK_LUM = 0.19;



float rk_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float rk_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rk_hash(i), rk_hash(i + vec2(1.0, 0.0)), f.x),
		mix(rk_hash(i + vec2(0.0, 1.0)), rk_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}





void rk_surface(vec3 hay, float rnd, float top, vec4 vc, vec3 wpos, vec2 uv,
		out vec3 albedo, out float rough, out float spec, out float snow) {
	hay *= hay_tint;

	float st = rk_noise(vec2(uv.x * 19.0, uv.y * 1.3)) * 0.65
		+ rk_noise(vec2(uv.x * 47.0 + 13.0, uv.y * 3.1)) * 0.35;
	hay *= 1.0 + (st - 0.5) * 0.7 * streak;
	float patch = rk_noise(wpos.xz * 0.8 + vec2(wpos.y * 0.6, 3.1)) * 0.65
		+ rk_noise(wpos.xz * 2.3 - vec2(1.7, wpos.y * 1.7)) * 0.35;
	float w = vc.r * weather_gain + (patch - 0.5) * 2.0 * weather_patch
		+ (st - 0.5) * 0.5 * streak;


	float k = clamp(w * 1.4 - 0.45 + (top - 0.55) * 0.9 + (rnd - 0.5) * 0.8, 0.0, 1.0);
	float lum = dot(hay, vec3(0.2126, 0.7152, 0.0722));
	vec3 col = mix(hay, weathered_col * (lum / RK_LUM), k);
	col *= 1.0 - vc.g * damp_dark;
	col *= mix(1.0, vc.a, shape_ao);
	albedo = col;
	rough = hay_rough;
	spec = hay_spec;
	snow = 0.0;


	if (vc.b <= 0.001) {
		return;
	}



	float br = rk_noise(wpos.xz * 2.7 + vec2(wpos.y * 1.9, 0.0)) * 0.6
		+ rk_noise(wpos.xz * 8.0 - vec2(wpos.y * 5.0, 0.0)) * 0.4;
	float fleck = rk_noise(wpos.xz * 17.0 + vec2(wpos.y * 13.0, 0.0)) * 0.6
		+ rk_noise(wpos.xz * 37.0 - vec2(0.0, wpos.y * 29.0)) * 0.4;
	float thin = 1.0 - smoothstep(0.75, 0.95, vc.b);
	float s = vc.b * 1.25 - 0.25 + (br - 0.5) * snow_break * (1.0 - thin * 0.5)
		+ (fleck - 0.5) * snow_fleck * thin + (top - 0.5) * 0.25 * thin;
	snow = smoothstep(0.40, 0.60, s);


	float sky = vc.a * mix(1.0, 0.55 + top * 0.45, thin);
	vec3 sc = snow_col * mix(snow_hollow, vec3(1.0), clamp(sky, 0.0, 1.0))
		* (0.96 + 0.06 * br);
	albedo = mix(col, sc, snow);
	rough = mix(hay_rough, snow_rough, snow);
	spec = mix(hay_spec, 0.5, snow);
}




float rk_snow_height(vec3 wpos) {
	return rk_noise(wpos.xz * 6.0 + vec2(wpos.y * 4.0, 7.0)) * 0.02
		+ rk_noise(wpos.xz * 23.0 - vec2(0.0, wpos.y * 17.0)) * 0.005;
}

vec3 rk_bump(vec3 n, vec3 v, float h) {
	vec3 dpdx = dFdx(v);
	vec3 dpdy = dFdy(v);
	vec3 r1 = cross(dpdy, n);
	vec3 r2 = cross(n, dpdx);
	float det = dot(dpdx, r1);
	vec3 grad = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	return normalize(abs(det) * n - grad);
}






vec3 rk_lift(vec3 n, vec3 v, vec2 uv, vec3 enc, float depth) {
	vec3 nt = enc * 2.0 - 1.0;
	nt.xy *= depth;
	vec3 dp1 = dFdx(v);
	vec3 dp2 = dFdy(v);
	vec2 duv1 = dFdx(uv);
	vec2 duv2 = dFdy(uv);
	vec3 dp2perp = cross(dp2, n);
	vec3 dp1perp = cross(n, dp1);
	vec3 t = dp2perp * duv1.x + dp1perp * duv2.x;
	vec3 b = dp2perp * duv1.y + dp1perp * duv2.y;
	float s = dot(dp1, dp2perp) < 0.0 ? -1.0 : 1.0;
	float im = inversesqrt(max(max(dot(t, t), dot(b, b)), 1e-30)) * s;
	return normalize(t * (im * nt.x) - b * (im * nt.y) + n * nt.z);
}
