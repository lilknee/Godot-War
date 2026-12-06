


shader_type canvas_item;


uniform vec2 candle = vec2(0.5, 0.5);
uniform float flicker = 1.0;
uniform float smoke = 0.55;
uniform float glow_r = 2.6;
uniform float vignette = 0.62;
uniform float grain = 0.045;
uniform float fringe = 0.0016;
uniform vec2 aspect = vec2(1.7778, 1.0);
uniform vec3 smoke_warm : source_color = vec3(1.0, 0.60, 0.30);
uniform vec3 smoke_cold : source_color = vec3(0.32, 0.36, 0.42);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		s += vnoise(p) * a;
		p = p * 2.03 + vec2(17.3, 9.1);
		a *= 0.5;
	}
	return s;
}

void fragment() {
	vec2 d = UV - 0.5;
	vec2 da = d * aspect;
	float r2 = dot(da, da);
	vec3 c = texture(TEXTURE, UV).rgb;
	float f = fringe * r2 * 4.0;
	c.r = texture(TEXTURE, UV + d * f).r;
	c.b = texture(TEXTURE, UV - d * f).b;

	vec2 p = UV * aspect * 2.2;
	float t = TIME;
	float w = fbm(p * 0.7 + vec2(0.0, -t * 0.018));
	float n = fbm(p + vec2(w * 1.6, -t * 0.035));
	n = smoothstep(0.30, 0.85, n);
	float dc = length((UV - candle) * aspect);
	float lit = exp(-dc * glow_r) * flicker;
	c += smoke_warm * n * lit * smoke * 0.42;
	c += smoke_warm * lit * smoke * 0.10;
	c = mix(c, c + smoke_cold * 0.05, n * smoke * (1.0 - lit) * 0.35);

	float v = 1.0 - smoothstep(0.18, 0.95, sqrt(r2));
	c *= mix(1.0 - vignette, 1.0, v);

	float g = hash(UV * vec2(1931.0, 1087.0) + fract(t * 7.13) * 91.0) - 0.5;
	c += g * grain * (0.35 + 0.65 * (1.0 - dot(c, vec3(0.33))));
	COLOR = vec4(max(c, vec3(0.0)), 1.0);
}
