















uniform vec4 tint : source_color = vec4(0.45, 1.0, 0.55, 1.0);

uniform float ink : hint_range(0.0, 1.0) = 0.42;
uniform float fill_alpha : hint_range(0.0, 1.0) = 0.40;
uniform float rim_alpha : hint_range(0.0, 1.0) = 0.70;
uniform float rim_power : hint_range(0.5, 8.0) = 2.6;

uniform float scan_density : hint_range(0.2, 12.0) = 1.6;
uniform float scan_strength : hint_range(0.0, 1.0) = 0.12;

uniform float sweep_speed : hint_range(0.0, 2.0) = 0.32;
uniform float sweep_strength : hint_range(0.0, 2.0) = 0.40;

uniform float appear : hint_range(0.0, 1.0) = 1.0;


uniform vec3 start = vec3(0.0);
uniform vec3 axis = vec3(0.0, 0.0, -1.0);
uniform float reach : hint_range(1.0, 120.0) = 54.0;

varying float v_s;

void vertex() {
	v_s = dot((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - start, axis);
}

vec4 ghost(vec3 normal, vec3 view, float time) {
	float nv = clamp(abs(dot(normalize(normal), view)), 0.0, 1.0);
	float rim = pow(1.0 - nv, rim_power);
	float scan = 0.5 + 0.5 * sin(v_s * scan_density * 6.2831853 - time * 3.0);
	float band = fract(v_s / reach - time * sweep_speed);
	float sweep = smoothstep(0.05, 0.0, abs(band - 0.5)) * sweep_strength;
	float top = appear * (reach + 1.5);
	float built = smoothstep(top, top - 1.5, v_s);

	float seam = smoothstep(1.5, 0.0, abs(v_s - top)) * step(appear, 0.999);
	vec3 core = tint.rgb * (1.0 - ink);
	vec3 col = mix(core, tint.rgb, clamp(rim + sweep * 0.5, 0.0, 1.0)) + tint.rgb * seam;
	float a = fill_alpha * (1.0 + scan_strength * (scan - 0.5) * 2.0)
		+ rim_alpha * rim + sweep * 0.22 + seam * 0.8;
	return vec4(col, clamp(a, 0.0, 1.0) * built);
}
