shader_type spatial;















render_mode blend_mix, depth_draw_never, cull_back;

global uniform float veh_clock;

uniform vec3 seat = vec3(0.0);

uniform float seat_reach = 3.2;
uniform float born = 0.0;
uniform float burn_time = 120.0;
uniform vec3 soot : source_color = vec3(0.040, 0.036, 0.033);
uniform vec3 char_col : source_color = vec3(0.085, 0.070, 0.060);
uniform vec3 blister : source_color = vec3(0.22, 0.16, 0.11);
uniform vec3 ash : source_color = vec3(0.36, 0.34, 0.32);
uniform vec3 steel : source_color = vec3(0.30, 0.29, 0.28);
uniform vec3 glow_col : source_color = vec3(1.0, 0.38, 0.08);
uniform float glow_energy : hint_range(0.0, 8.0) = 2.4;

uniform float cover_far : hint_range(0.0, 1.0) = 0.85;
uniform float cover_near : hint_range(0.0, 1.0) = 1.0;

varying vec3 m_pos;
varying vec3 w_pos;
varying vec3 w_nrm;

void vertex() {

	m_pos = mat3(MODEL_MATRIX) * VERTEX;
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float vnoise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash3(i), hash3(i + vec3(1.0, 0.0, 0.0)), f.x),
			mix(hash3(i + vec3(0.0, 1.0, 0.0)), hash3(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(hash3(i + vec3(0.0, 0.0, 1.0)), hash3(i + vec3(1.0, 0.0, 1.0)), f.x),
			mix(hash3(i + vec3(0.0, 1.0, 1.0)), hash3(i + vec3(1.0, 1.0, 1.0)), f.x), f.y),
		f.z);
}

void fragment() {
	float n1 = vnoise(m_pos * 1.6);
	float n2 = vnoise(m_pos * 5.3 + 17.0);
	float n3 = vnoise(m_pos * 14.0 + 3.0);

	float near = 1.0 - smoothstep(0.0, seat_reach * (0.8 + 0.4 * n1), distance(w_pos, seat));


	float stand = 1.0 - abs(w_nrm.y);
	float runs = vnoise(vec3(m_pos.x * 3.0, w_pos.y * 0.35, m_pos.z * 3.0) + 9.0);
	float streak = stand * smoothstep(0.5, 0.8, runs) * (0.4 + 0.6 * near);


	vec3 c = mix(blister, char_col, smoothstep(0.35, 0.75, n1 * 0.6 + n2 * 0.4));
	c = mix(c, soot, clamp(near * 1.2 + streak, 0.0, 1.0));
	float flake = smoothstep(0.68, 0.86, n2) * (1.0 - near);
	c = mix(c, ash, flake * 0.55);
	c = mix(c, steel, smoothstep(0.82, 0.95, n3) * (1.0 - near) * 0.5);
	float a = mix(cover_far, cover_near, clamp(near + streak * 0.5, 0.0, 1.0));
	a *= mix(0.86, 1.0, n1);

	float burnt = clamp((veh_clock - born) / max(burn_time, 1.0), 0.0, 1.0);
	float heat = (1.0 - smoothstep(0.0, 0.65, burnt)) * smoothstep(0.55, 0.95, near);
	float t = veh_clock * 3.0 + n1 * 7.0;
	float breathe = 0.7 + 0.3 * sin(t) * sin(t * 1.7 + 2.0);
	float speck = smoothstep(0.72, 0.9, n3) * smoothstep(0.4, 0.7, n2);
	ALBEDO = c;
	ALPHA = clamp(a, 0.0, 1.0);
	ROUGHNESS = mix(0.95, 0.7, flake * 0.4);
	METALLIC = 0.0;
	EMISSION = glow_col * (speck * heat * breathe * glow_energy);
}
