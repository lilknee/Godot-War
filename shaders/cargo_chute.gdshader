






shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_disabled;


uniform float flutter = 0.055;

uniform float phase = 0.0;

uniform float lying = 0.0;



uniform float hem_floor = 6.0;
uniform float translucency = 0.55;

varying vec3 cloth;
varying float sheer;
varying float is_line;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}



float folds(vec2 xz) {
	vec2 q = xz * 0.55 + vec2(phase * 3.1, phase * 1.7);
	return (vnoise(q) * 2.0 - 1.0) * 4.2 + (vnoise(q * 2.3 + 7.0) * 2.0 - 1.0) * 2.0 + (vnoise(q * 5.1 + 3.0) * 2.0 - 1.0) * 0.8;
}

void vertex() {
	float line = step(1.5, UV.y);
	float hem = clamp(UV.y, 0.0, 1.0);
	float round_k = UV.x * 6.2831853;

	float wave = sin(TIME * 2.3 + phase + round_k * 5.0) * 0.5 + 0.5;
	float breath = sin(TIME * 1.1 + phase * 0.7) * 0.5 + 0.5;
	float air = (1.0 - line) * (1.0 - lying);
	float w = flutter * hem * hem * wave * air;
	VERTEX.xz *= 1.0 - w - 0.012 * breath * hem * air;
	VERTEX.y += w * 0.55 + 0.04 * breath * (1.0 - hem) * air;
	if (lying > 0.001 && line < 0.5) {

		float edge = 1.0 + lying * 0.24 * (vnoise(vec2(round_k * 1.6 + phase, 0.5)) * 2.0 - 1.0) * hem;
		VERTEX.xz *= edge;

		VERTEX.xz *= mix(1.0, smoothstep(0.0, 0.35, hem), lying);
		float e = 0.35;
		float h0 = folds(VERTEX.xz);
		float gx = (folds(VERTEX.xz + vec2(e, 0.0)) - h0) / e;
		float gz = (folds(VERTEX.xz + vec2(0.0, e)) - h0) / e;
		VERTEX.y += lying * h0;
		NORMAL = normalize(mix(NORMAL, normalize(vec3(-gx * lying, 1.0, -gz * lying)), lying));

		if (lying > 0.999 && VERTEX.y < hem_floor) {
			VERTEX.y = hem_floor;
			NORMAL = vec3(0.0, 1.0, 0.0);
		}
	}
	cloth = COLOR.rgb;
	sheer = air;
	is_line = line;
}

void fragment() {

	if (is_line > 0.5 && lying > 0.5) {
		discard;
	}
	vec3 c = cloth;

	if (!FRONT_FACING) {
		c *= 1.10;
	}
	ALBEDO = c * mix(1.0, 1.18, lying);
	ROUGHNESS = 0.96;
	BACKLIGHT = c * translucency * sheer;
}
