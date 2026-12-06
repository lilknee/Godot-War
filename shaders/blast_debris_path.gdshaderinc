















const float BD_G = 9.8;

vec3 bd_path(vec3 p0, vec3 v0, float k, float tl, float bnc, float keep, float skid,
		float t, out vec3 vel, out float ts) {
	vec3 vt = vec3(0.0, -BD_G / k, 0.0);
	float tf = clamp(t, 0.0, tl);
	float e = exp(-k * tf);
	vec3 pos = p0 + vt * tf + (v0 - vt) * ((1.0 - e) / k);
	vel = vt + (v0 - vt) * e;

	float vy1 = max(-vel.y, 0.0) * bnc;
	float h1 = 2.0 * vy1 / BD_G;
	if (h1 <= 0.05) {
		h1 = 0.0;
		vy1 = 0.0;
	}
	float vy2 = vy1 * bnc;
	float h2 = 2.0 * vy2 / BD_G;
	if (h2 <= 0.05) {
		h2 = 0.0;
		vy2 = 0.0;
	}
	ts = tl + h1 + h2;
	if (t <= tl) {
		return pos;
	}
	float s = t - tl;
	vec2 vh = vel.xz * keep;
	if (s < h1) {
		vel = vec3(vh.x, vy1 - BD_G * s, vh.y);
		return pos + vec3(vh.x * s, vy1 * s - 0.5 * BD_G * s * s, vh.y * s);
	}
	pos.xz += vh * h1;
	s -= h1;
	if (h1 > 0.0) {
		vh *= keep;
	}
	if (s < h2) {
		vel = vec3(vh.x, vy2 - BD_G * s, vh.y);
		return pos + vec3(vh.x * s, vy2 * s - 0.5 * BD_G * s * s, vh.y * s);
	}
	pos.xz += vh * h2;
	s -= h2;
	if (h2 > 0.0) {
		vh *= keep;
	}
	float ek = exp(-skid * s);
	vel = vec3(vh.x, 0.0, vh.y) * ek;
	return pos + vec3(vh.x, 0.0, vh.y) * ((1.0 - ek) / skid);
}
