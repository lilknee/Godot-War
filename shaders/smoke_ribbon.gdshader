




















shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, world_vertex_coords,
	specular_disabled, shadows_disabled;



uniform float clock = 0.0;

uniform vec3 wind = vec3(0.55, 0.0, 0.22);



uniform vec3 tint : source_color = vec3(0.93, 0.93, 0.94);

uniform vec3 heat_col : source_color = vec3(1.0, 0.55, 0.20);












const float LIFT[6] = { 0.10, -0.25, 0.55, 1.4, 0.9, 0.42 };
const float GROW_LIN[6] = { 0.045, 0.22, 0.30, 0.9, 0.7, 0.38 };
const float KINK[6] = { 0.85, 0.55, 0.30, 1.6, 3.2, 1.0 };
const float FRAY[6] = { 0.055, 0.16, 0.20, 0.05, 0.035, 0.04 };
const float NOISE_K[6] = { 0.55, 0.85, 0.70, 0.28, 0.34, 0.42 };


const float HEAT[6] = { 1.0, 0.7, 0.35, 2.6, 0.8, 0.9 };
const float HEAT_FADE[6] = { 7.5, 7.5, 7.5, 5.0, 4.5, 5.0 };


const float DARK[6] = { 0.0, 0.0, 0.0, 0.9, 0.0, 0.0 };
const float THRU[6] = { 0.18, 0.18, 0.18, 0.03, 0.12, 0.14 };
const float DENSE[6] = { 1.0, 1.0, 1.0, 1.7, 2.1, 2.4 };


const float BILLOW_LO[6] = { 0.62, 0.62, 0.62, 0.62, 0.28, 0.4 };
const float BILLOW_K[6] = { 0.62, 0.62, 0.62, 0.62, 1.3, 1.05 };


const float WHITEN[6] = { 0.0, 0.0, 0.0, 0.0, 0.75, 0.6 };

varying float v_age;
varying float v_side;
varying float v_dens;
varying float v_heat;
varying float v_w;
varying float v_w0;
varying float v_fade;
varying vec3 v_seed;
varying vec3 v_across;
varying flat int v_kind;

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(hash13(i), hash13(i + vec3(1.0, 0.0, 0.0)), f.x);
	float b = mix(hash13(i + vec3(0.0, 1.0, 0.0)), hash13(i + vec3(1.0, 1.0, 0.0)), f.x);
	float c = mix(hash13(i + vec3(0.0, 0.0, 1.0)), hash13(i + vec3(1.0, 0.0, 1.0)), f.x);
	float d = mix(hash13(i + vec3(0.0, 1.0, 1.0)), hash13(i + vec3(1.0, 1.0, 1.0)), f.x);
	return mix(mix(a, b, f.y), mix(c, d, f.y), f.z);
}

void vertex() {




	float birth = CUSTOM0.x;
	float side = CUSTOM0.y;
	float u = CUSTOM0.z;
	int kind = clamp(int(CUSTOM1.w + 0.5), 0, 5);
	float age = max(clock - birth, 0.0);

	vec3 c = VERTEX;

	c += wind * age;
	c.y += LIFT[kind] * age;



	float kink = KINK[kind] * (1.0 - exp(-age * 0.22));
	float ph = u * 0.11;
	c += vec3(sin(ph + 1.3) + 0.5 * sin(ph * 2.7 + 4.1),
		0.45 * sin(ph * 1.9 + 2.2),
		cos(ph * 1.1 + 0.4) + 0.5 * sin(ph * 3.1)) * kink;



	float w = CUSTOM1.x + CUSTOM1.y * sqrt(age) + GROW_LIN[kind] * age;


	vec3 view = PROJECTION_MATRIX[3][3] > 0.5 ? INV_VIEW_MATRIX[2].xyz
		: normalize(INV_VIEW_MATRIX[3].xyz - c);
	vec3 t = NORMAL;
	vec3 s = cross(t, view);
	float sl = length(s);
	s = sl > 0.03 ? s / sl : normalize(cross(vec3(0.0, 1.0, 0.0), view) + vec3(1e-4, 0.0, 0.0));
	VERTEX = c + s * (side * w * 0.5);

	v_age = age;
	v_side = side;
	v_dens = CUSTOM0.w;
	v_heat = HEAT[kind];
	v_w = w;
	v_w0 = max(CUSTOM1.x, 0.02);
	v_fade = max(CUSTOM1.z, 0.1);
	v_kind = kind;


	v_seed = (c - wind * age) * NOISE_K[kind] + vec3(0.0, 0.0, u * 0.35);
	v_across = s;
}

void fragment() {
	float v = clamp(v_side, -1.0, 1.0);
	float across = 1.0 - v * v;


	float prof = exp(-v * v * 3.4);


	float spread = pow(v_w0 / v_w, 0.72);
	float dens = v_dens * spread * exp(-v_age / v_fade);




	float n = 0.58 * vnoise(v_seed + vec3(0.0, clock * 0.08, 0.0))
		+ 0.28 * vnoise(v_seed * 2.31 + vec3(7.1, -clock * 0.13, 3.3))
		+ 0.14 * vnoise(v_seed * 5.7 + vec3(-2.3, clock * 0.21, 1.9));
	float fray = clamp(v_age * FRAY[v_kind], 0.0, 0.85);
	float billow = mix(BILLOW_LO[v_kind] + BILLOW_K[v_kind] * n, 1.9 * n * n, fray);

	float edge = smoothstep(fray * 0.55, fray * 0.55 + 0.35, prof * (0.45 + 0.9 * n));


	float a = dens * prof * billow * edge * smoothstep(0.0, 0.035, v_age) * DENSE[v_kind];
	ALPHA = clamp(a * 0.95, 0.0, 1.0);
	if (ALPHA < 0.004) {
		discard;
	}

	vec3 sd = normalize((VIEW_MATRIX * vec4(v_across, 0.0)).xyz);
	NORMAL = normalize(sd * v + vec3(0.0, 0.0, 1.0) * sqrt(max(across, 0.0)));
	ALBEDO = mix(tint, vec3(0.92, 0.92, 0.93), WHITEN[v_kind]) * (0.74 + 0.26 * n)
		* (1.0 - DARK[v_kind]);
	ROUGHNESS = 1.0;

	BACKLIGHT = vec3(THRU[v_kind]);

	EMISSION = heat_col * (v_heat * 3.2 * exp(-v_age * HEAT_FADE[v_kind]) * prof);
}
