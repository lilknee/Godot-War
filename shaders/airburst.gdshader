










shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, shadows_disabled,
	fog_disabled, skip_vertex_transform;

instance uniform float age = 0.0;

instance uniform float power = 1.0;
instance uniform float seed = 0.0;

uniform vec3 hot : source_color = vec3(1.0, 0.86, 0.55);
uniform vec3 fire : source_color = vec3(1.0, 0.42, 0.10);
uniform vec3 soot : source_color = vec3(0.10, 0.095, 0.09);

varying vec2 v_uv;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1.0, 0.0)), f.x),
		mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {

	float r = power * (1.2 + 3.4 * (1.0 - exp(-age * 5.0)) + 0.9 * age);
	vec3 centre = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	VERTEX = centre + vec3(VERTEX.x, VERTEX.y, 0.0) * r * 2.0;
	v_uv = UV;
}

void fragment() {
	vec2 p = v_uv * 2.0 - 1.0;
	float d = length(p);

	float ang = atan(p.y, p.x);
	float lump = 0.14 * vnoise(vec2(ang * 2.2 + seed * 17.0, age * 1.5))
		+ 0.08 * vnoise(p * 5.0 + vec2(seed * 9.0, -age * 2.0));
	float edge = 0.78 + lump;
	float body = smoothstep(edge, edge - 0.22, d);

	float n = vnoise(p * 3.1 + vec2(seed * 5.3, age * 0.9)) * 0.6
		+ vnoise(p * 7.3 - vec2(age * 1.4, seed * 3.7)) * 0.4;


	float burn = clamp(age / 0.42, 0.0, 1.0);
	float core = 1.0 - smoothstep(0.0, 0.75, d + burn * 0.9 - n * 0.35);
	vec3 flame = mix(hot, fire, smoothstep(0.02, 0.18, age + d * 0.08));
	float glow = (1.0 - smoothstep(0.1, 0.55, age)) * core;
	vec3 smoke = soot * (0.75 + 0.5 * n);
	ALBEDO = mix(smoke, flame * (1.0 + 6.0 * glow), glow);

	float fade = 1.0 - smoothstep(1.2, 4.2, age);
	ALPHA = clamp(body * mix(1.0, 0.72 + 0.28 * n, burn) * fade, 0.0, 1.0);
	if (ALPHA < 0.005) {
		discard;
	}
}
