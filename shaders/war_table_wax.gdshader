


shader_type spatial;
render_mode cull_back, diffuse_lambert_wrap, specular_schlick_ggx;

uniform vec3 wax : source_color = vec3(0.80, 0.74, 0.62);
uniform vec3 glow : source_color = vec3(1.0, 0.50, 0.18);

uniform vec3 wick = vec3(0.0, 0.25, 0.0);
uniform float lit = 1.0;
uniform float flicker = 1.0;
uniform float glow_k = 0.38;

varying vec3 lp;

float hash(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y);
	float b = mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y);
	return mix(a, b, f.z);
}

void vertex() {
	lp = VERTEX;
}

void fragment() {
	float m = vnoise(lp * 260.0) * 0.6 + vnoise(lp * 900.0) * 0.4;
	ALBEDO = wax * (0.93 + 0.09 * m);
	ROUGHNESS = 0.42 + 0.12 * m;
	SPECULAR = 0.38;
	float d = distance(lp, wick);

	float inside = exp(-d * 45.0) + exp(-d * 140.0) * 0.8;

	float side = exp(-d * 11.0) * smoothstep(-0.16, -0.01, lp.y - wick.y);
	EMISSION = (glow * inside * glow_k + vec3(1.0, 0.62, 0.32) * side * 0.10) * lit * flicker;
	BACKLIGHT = vec3(0.55, 0.40, 0.26) * 0.28;
}
