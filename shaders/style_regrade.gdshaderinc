
























uniform float regrade : hint_range(0.0, 1.0) = 0.0;
uniform vec3 regrade_gain = vec3(1.0);
uniform vec3 regrade_lift = vec3(0.0);
uniform float regrade_keep : hint_range(0.0, 1.0) = 1.0;





vec3 style_regrade(vec3 c, float a, float w) {
	if (w <= 0.0) {
		return c;
	}
	float mx = max(max(c.r, c.g), c.b);
	float sat = (mx - min(min(c.r, c.g), c.b)) / max(mx, 1e-5);
	float k = w * (1.0 - smoothstep(regrade_keep, regrade_keep + 0.3, sat));
	return mix(c, min(c * regrade_gain + regrade_lift * a, vec3(a)), k);
}
