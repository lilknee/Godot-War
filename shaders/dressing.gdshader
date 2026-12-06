







shader_type spatial;
render_mode cull_back, depth_draw_opaque;

global uniform float veh_clock;

instance uniform float reveal = 1.0;
instance uniform float seep_t0 = 0.0;
instance uniform float seed = 0.0;

uniform vec3 cloth : source_color = vec3(0.86, 0.84, 0.78);
uniform float weave = 1.0;
uniform float seep_on = 1.0;
uniform vec3 grime : source_color = vec3(0.42, 0.37, 0.30);
uniform vec3 seep_wet : source_color = vec3(0.30, 0.03, 0.025);
uniform vec3 seep_dry : source_color = vec3(0.30, 0.13, 0.09);

uniform float seep_grow_s = 70.0;
uniform float seep_max = 0.42;

uniform float ring_widths = 5.0;

varying vec2 v_ring;
varying vec3 v_obj;


float aid_hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}


float aid_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(aid_hash(i), aid_hash(i + vec3(1, 0, 0)), u.x),
		mix(aid_hash(i + vec3(0, 1, 0)), aid_hash(i + vec3(1, 1, 0)), u.x), u.y);
	float b = mix(mix(aid_hash(i + vec3(0, 0, 1)), aid_hash(i + vec3(1, 0, 1)), u.x),
		mix(aid_hash(i + vec3(0, 1, 1)), aid_hash(i + vec3(1, 1, 1)), u.x), u.y);
	return mix(a, b, u.z);
}


void vertex() {
	v_ring = UV2;
	v_obj = VERTEX;
}


void fragment() {
	if (UV.x > reveal + 0.0005) {
		discard;
	}
	vec3 col = cloth;


	float thr = aid_noise(v_obj * 420.0 + seed * 17.0);
	float lumpy = aid_noise(v_obj * 60.0 + seed * 5.0);
	col *= mix(1.0, 0.90 + 0.10 * thr, weave) * mix(1.0, 0.94 + 0.08 * lumpy, weave);

	float edge = smoothstep(0.0, 0.10, UV.y) * smoothstep(1.0, 0.90, UV.y);
	col *= mix(0.74, 1.0, edge);

	float g = smoothstep(0.52, 0.86, aid_noise(v_obj * 32.0 + seed * 11.0));
	col = mix(col, grime * (0.8 + 0.4 * lumpy), g * 0.30 * weave);
	float rough = 0.95;

	if (seep_on > 0.5 && seep_t0 > 0.0 && v_ring.x < 1.5) {
		float age = max(veh_clock - seep_t0, 0.0);
		float size = seep_max * (0.18 + 0.82 * (1.0 - exp(-age / max(seep_grow_s, 1.0))));
		vec2 q = vec2(v_ring.x * ring_widths, v_ring.y);

		float d = length(q * vec2(1.0, 0.8)) + (aid_noise(v_obj * 140.0 + seed * 3.0) - 0.5) * 0.16;
		float cov = 1.0 - smoothstep(size * 0.72, size, d);
		float core = 1.0 - smoothstep(0.0, size * 0.7, d);
		float wet = 1.0 - smoothstep(0.3, 1.0, age / 240.0);
		vec3 stain = mix(seep_dry, seep_wet, max(wet, core * 0.6));
		stain = mix(stain, stain * 0.55, core * 0.5);
		col = mix(col, stain, cov * 0.92);
		rough = mix(rough, 0.55, cov * wet);
	}
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.25;
}
