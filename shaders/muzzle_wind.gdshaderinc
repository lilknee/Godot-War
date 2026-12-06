

























uniform float wind_vary : hint_range(0.0, 1.0) = 1.0;
uniform float wind_onset : hint_range(0.0, 3.0) = 0.25;

float mw_hash(float a, float b) {
	return fract(sin(a * 12.9898 + b * 78.233) * 43758.5453);
}



vec3 muzzle_wind(vec3 drift_v, float birth, float seed, float now) {
	float age = max(now - birth, 0.0);
	if (wind_vary <= 0.0 || dot(drift_v.xz, drift_v.xz) < 1e-8) {
		return drift_v * age;
	}


	float b = mod(birth, 997.0);
	float h1 = mw_hash(b, seed);
	float h2 = mw_hash(seed * 1.37 + 0.5, b * 0.61);
	float h3 = mw_hash(b * 1.91 + 2.3, seed * 0.77);
	float h4 = mw_hash(seed * 2.13 + 7.1, b * 1.13);
	float k = h1 < 0.11 ? 0.2 : mix(0.45, 1.3, (h1 - 0.11) / 0.89);
	k = mix(1.0, k, wind_vary);
	float head = (h2 - 0.5) * 0.56 * wind_vary;
	float w_g = mix(3.1, 6.9, h3);
	float w_s = mix(1.9, 5.0, h4);
	float ph_g = h3 * 6.2831853;
	float ph_s = h4 * 6.2831853;
	vec2 fwd = normalize(drift_v.xz);
	vec2 dir = vec2(fwd.x * cos(head) - fwd.y * sin(head), fwd.x * sin(head) + fwd.y * cos(head));
	vec2 side = vec2(-dir.y, dir.x);
	float u = length(drift_v.xz) * k;









	float base = 0.0;
	float dt = age / 12.0;
	for (int i = 0; i < 12; i++) {
		float tau = (float(i) + 0.5) * dt;
		float t = birth + tau;
		float on = smoothstep(0.0, max(wind_onset, 1e-3), tau);
		float surge = 1.0 - 0.14 * (1.0 - sin(t * 0.37) * sin(t * 0.113 + 1.7));
		base += on * surge * dt;
	}
	float sbar = age > 1e-4 ? base / age : 1.0;
	float on_now = smoothstep(0.0, max(wind_onset, 1e-3), age);
	float g = 0.4 * wind_vary;
	float c = 0.16 * wind_vary;

	float i_g = (cos(ph_g) - cos(w_g * age + ph_g)) / w_g;
	float i_s = (cos(ph_s) - cos(w_s * age + ph_s)) / w_s;
	float dw = w_g - w_s;
	float dp = ph_g - ph_s;
	float i_d = abs(dw) > 1e-3 ? (sin(dw * age + dp) - sin(dp)) / dw : age * cos(dp);
	float i_gs = 0.5 * (i_d - (sin((w_g + w_s) * age + ph_g + ph_s) - sin(ph_g + ph_s)) / (w_g + w_s));
	float along = base + sbar * on_now * g * i_g;
	float across = sbar * on_now * c * (i_s + g * i_gs);
	vec2 d = (dir * along + side * across) * u;
	return vec3(d.x, drift_v.y * age, d.y);
}
