

shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform float amount = 1.0;
uniform float seed = 0.0;
uniform float flicker = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	float y = 1.0 - UV.y;
	float x = UV.x - 0.5;
	float t = TIME + seed;
	float c = sin(y * 8.0 - t * 1.6) * 0.09 * y + sin(y * 15.0 - t * 2.7 + 1.3) * 0.045 * y * y
		+ sin(t * 0.43) * 0.10 * y * y + (vnoise(vec2(y * 3.0 - t * 0.5, seed)) - 0.5) * 0.18 * y;
	float d = abs(x - c);
	float wid = mix(0.010, 0.085, y);
	float a = (1.0 - smoothstep(wid * 0.25, wid, d)) * smoothstep(0.0, 0.06, y) * (1.0 - smoothstep(0.4, 1.0, y));
	a *= mix(1.0, vnoise(vec2(x * 14.0, y * 7.0 - t * 1.1)) * 1.4, smoothstep(0.15, 0.6, y));
	vec3 warm = vec3(1.0, 0.66, 0.40) * (0.6 + 0.4 * flicker);
	ALBEDO = mix(warm, vec3(0.50, 0.50, 0.53), smoothstep(0.0, 0.45, y));
	ALPHA = clamp(a, 0.0, 1.0) * 0.13 * amount;
}
