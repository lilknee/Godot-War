


shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform float flicker = 1.0;
uniform float sway = 0.0;
uniform float seed = 0.0;
uniform float intensity = 2.5;

uniform float body_w = 0.36;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	float y = 1.0 - UV.y;
	float x = UV.x - 0.5;
	float t = TIME;
	float wob = (sin(t * 9.1 + seed) * 0.5 + sin(t * 13.7 + seed * 2.0) * 0.3 + sin(t * 5.3 + seed * 0.7) * 0.2) * 0.028;
	float xb = x - (sway + wob) * y * y;

	float r;
	if (y < 0.24) {
		float k = (0.24 - y) / 0.24;
		r = sqrt(max(0.0, 1.0 - k * k)) * body_w;
	} else {
		float u = clamp((y - 0.24) / 0.76, 0.0, 1.0);
		r = body_w * sqrt(max(0.0, 1.0 - u * u)) * (1.0 - 0.55 * u);
	}
	float d = abs(xb) / max(r, 1e-4);
	float body = 1.0 - smoothstep(0.45, 1.0, d);
	float heart = (1.0 - smoothstep(0.0, 0.45, d)) * smoothstep(0.08, 0.26, y) * (1.0 - smoothstep(0.26, 0.6, y));
	vec3 c = mix(vec3(1.0, 0.38, 0.08), vec3(1.0, 0.74, 0.36), 1.0 - smoothstep(0.1, 0.85, d));
	c = mix(c, vec3(1.0, 0.93, 0.80), heart);
	float foot = (1.0 - smoothstep(0.0, 0.17, y)) * (1.0 - smoothstep(0.35, 1.0, d));
	c = mix(c, vec3(0.22, 0.36, 1.0), foot * 0.65);
	float a = body * smoothstep(0.0, 0.04, y) * (1.0 - smoothstep(0.82, 1.0, y));

	a *= mix(1.0, 0.45, (1.0 - smoothstep(0.0, 0.12, y)) * (1.0 - smoothstep(0.0, 0.35, d)));
	vec3 col = c * a * intensity;

	float halo = exp(-length(vec2(xb * 1.25, (y - 0.32) * 0.8)) * 6.5);
	col += vec3(1.0, 0.52, 0.18) * halo * 0.16;
	ALBEDO = col * flicker;
}
