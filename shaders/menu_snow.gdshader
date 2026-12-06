shader_type canvas_item;
render_mode blend_mix, unshaded;












uniform float density : hint_range(0.0, 2.0) = 1.0;

uniform float speed : hint_range(0.0, 3.0) = 1.0;

uniform float flake_size : hint_range(0.25, 3.0) = 1.0;

uniform float alpha : hint_range(0.0, 1.0) = 0.9;

uniform float drift : hint_range(-1.5, 1.5) = 0.42;

uniform vec3 tint : source_color = vec3(0.97, 0.98, 1.0);

uniform float aspect = 1.7777778;


uniform float clock = 0.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec2 hash22(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}







float layer(vec2 uv, float t, float cols, float radius_px, float fall, float fill, float wander, float seed) {
	vec2 p = uv * cols;
	p.x -= drift * fall * t * cols;
	float col = floor(p.x);
	float hc = hash12(vec2(col, seed));
	p.y -= fall * mix(0.75, 1.3, hc) * t * cols + hc * 41.0;
	vec2 cell = vec2(col, floor(p.y));
	vec2 f = fract(p);
	float h = hash12(cell + seed);
	if (h > fill * density) {
		return 0.0;
	}
	vec2 o = hash22(cell + seed * 1.37);
	vec2 c = vec2(0.5, 0.3 + 0.4 * o.y);
	c.x += (0.6 * sin(t * (0.25 + 0.45 * o.x) + h * 40.0) + 0.4 * sin(t * (0.7 + 0.6 * o.y) + o.x * 23.0)) * wander;
	c.y += 0.45 * sin(t * (0.3 + 0.4 * o.y) + o.x * 17.0) * wander;
	float r = radius_px * flake_size * cols / 1080.0 * (0.55 + 0.45 * fract(h * 17.31));
	float d = length(f - c);

	return (1.0 - smoothstep(r * 0.35, r, d)) * (0.6 + 0.4 * fract(h * 7.13));
}

void fragment() {
	vec2 uv = vec2(UV.x * aspect, UV.y);
	float t = clock * speed;
	float a = 0.0;

	a = max(a, layer(uv, t, 48.0, 1.4, 0.013, 0.35, 0.22, 11.0) * 0.45);
	a = max(a, layer(uv, t, 28.0, 2.2, 0.018, 0.35, 0.24, 23.0) * 0.65);


	a = max(a, layer(uv, t, 16.0, 3.6, 0.024, 0.35, 0.26, 37.0) * 0.85);
	a = max(a, layer(uv, t, 9.0, 6.0, 0.030, 0.30, 0.26, 51.0) * 0.92);
	COLOR = vec4(tint, a * alpha) * COLOR;
}
