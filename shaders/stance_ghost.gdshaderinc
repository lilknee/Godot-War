















uniform vec4 tint : source_color = vec4(0.45, 1.0, 0.55, 1.0);

uniform float ink : hint_range(0.0, 1.0) = 0.42;
uniform float fill_alpha : hint_range(0.0, 1.0) = 0.46;
uniform float rim_alpha : hint_range(0.0, 1.0) = 0.70;
uniform float rim_power : hint_range(0.5, 8.0) = 2.6;

uniform float scan_density : hint_range(4.0, 80.0) = 18.0;
uniform float scan_strength : hint_range(0.0, 1.0) = 0.10;

uniform float sweep_speed : hint_range(0.0, 3.0) = 0.45;
uniform float sweep_strength : hint_range(0.0, 2.0) = 0.40;

uniform float appear : hint_range(0.0, 1.0) = 1.0;


uniform float height : hint_range(0.5, 6.0) = 1.9;

varying float v_h;
varying float v_fade;

void vertex() {
	v_h = VERTEX.y;
	v_fade = INSTANCE_CUSTOM.x;
}

vec4 ghost(vec3 normal, vec3 view, float time) {
	float nv = clamp(abs(dot(normalize(normal), view)), 0.0, 1.0);
	float rim = pow(1.0 - nv, rim_power);
	float scan = 0.5 + 0.5 * sin(v_h * scan_density * 6.2831853 - time * 3.0);
	float band = fract(v_h * 0.42 - time * sweep_speed);
	float sweep = smoothstep(0.10, 0.0, abs(band - 0.5)) * sweep_strength;
	float top = appear * height;
	float built = smoothstep(top, top - 0.14, v_h);

	float seam = smoothstep(0.14, 0.0, abs(v_h - top)) * step(appear, 0.999);
	vec3 core = tint.rgb * (1.0 - ink);
	vec3 col = mix(core, tint.rgb, clamp(rim + sweep * 0.5, 0.0, 1.0)) + tint.rgb * seam;
	float a = fill_alpha * (1.0 + scan_strength * (scan - 0.5) * 2.0)
		+ rim_alpha * rim + sweep * 0.22 + seam * 0.8;
	return vec4(col, clamp(a, 0.0, 1.0) * built * v_fade);
}
