

shader_type spatial;
render_mode cull_back, diffuse_burley, specular_disabled;

uniform vec4 col_a : source_color = vec4(0.2, 0.16, 0.12, 1.0);
uniform vec4 col_b : source_color = vec4(0.3, 0.24, 0.18, 1.0);
uniform vec4 col_c : source_color = vec4(0.4, 0.34, 0.27, 1.0);
uniform vec4 ground : source_color = vec4(0.8, 0.8, 0.8, 1.0);
uniform float snow = 0.0;

varying vec3 v_world;
varying vec3 v_nrm;
varying float v_up;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.71, 0.113, 0.419));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_nrm = normalize(mat3(MODEL_MATRIX) * NORMAL);
	v_up = VERTEX.y;
}

void fragment() {
	float n = vnoise(v_world * 2.6) * 0.6 + vnoise(v_world * 7.5) * 0.4;
	float m = vnoise(v_world * 1.1 + vec3(5.0));
	vec3 c = mix(mix(col_a.rgb, col_b.rgb, smoothstep(0.3, 0.7, n)), col_c.rgb, smoothstep(0.55, 0.85, m) * 0.7);

	c *= 0.82 + 0.36 * vnoise(v_world * 19.0);

	c = mix(ground.rgb, c, smoothstep(0.015, 0.16, v_up));
	if (snow > 0.0) {
		float s = smoothstep(0.62, 0.92, v_nrm.y + (vnoise(v_world * 3.3) - 0.5) * 0.55);
		c = mix(c, ground.rgb, s * 0.55 * snow);
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
