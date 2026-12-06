shader_type spatial;















render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;

uniform float now = 0.0;
uniform vec3 soot : source_color = vec3(0.075, 0.07, 0.065);
uniform vec3 aged : source_color = vec3(0.30, 0.29, 0.28);
uniform vec3 fire_col : source_color = vec3(1.0, 0.66, 0.30);
uniform float fire_glow : hint_range(0.0, 8.0) = 3.2;
uniform float density : hint_range(0.0, 2.0) = 0.92;

varying float v_t;
varying float v_age;
varying float v_seed;
varying float v_air;
varying float v_power;


float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}


float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}


void vertex() {
	float life = max(INSTANCE_CUSTOM.y, 0.01);
	float t = now - INSTANCE_CUSTOM.x;
	float age = t / life;
	if (t < 0.0 || age >= 1.0) {
		VERTEX = vec3(0.0, 0.0, 10.0);
		v_t = 0.0;
		v_age = 1.0;
		v_seed = 0.0;
		v_air = 0.0;
		v_power = 0.0;
	} else {
		vec3 p0 = MODEL_MATRIX[3].xyz;
		vec3 drift = MODEL_MATRIX[0].xyz;

		vec3 pos = p0 + drift * (1.0 - exp(-1.8 * t)) / 1.8 + vec3(0.0, 0.22 * t, 0.0);
		float s = INSTANCE_CUSTOM.w * (0.32 + 2.5 * (1.0 - exp(-3.0 * t)) + 0.18 * t);
		float seed = INSTANCE_CUSTOM.z;
		float roll = seed * 6.2831853 + (seed - 0.5) * 0.6 * t;
		vec2 c = VERTEX.xy;
		vec2 rc = vec2(c.x * cos(roll) - c.y * sin(roll), c.x * sin(roll) + c.y * cos(roll));
		VERTEX = (VIEW_MATRIX * vec4(pos, 1.0)).xyz + vec3(rc * s, 0.0);
		v_t = t;
		v_age = age;
		v_seed = seed;
		v_air = COLOR.r;
		v_power = COLOR.g;
	}
}


void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float r = length(q);
	vec2 np = UV * 3.1 + vec2(v_seed * 17.0, v_seed * 9.0);
	float n = vnoise(np) * 0.62 + vnoise(np * 2.3 + 4.1) * 0.38;

	float rim = 0.78 + (n - 0.5) * 0.42;
	float body = 1.0 - smoothstep(rim - 0.34, rim, r);
	float eaten = smoothstep(0.25 + 0.55 * v_age, 0.95, n + (1.0 - r) * 0.35);
	float a = body * mix(1.0, eaten, smoothstep(0.15, 0.9, v_age));
	a *= density * pow(1.0 - v_age, 1.25) * clamp(v_power, 0.3, 1.5);
	vec3 col = mix(soot, aged, smoothstep(0.0, 0.85, v_age)) * (0.85 + 0.3 * n);

	float flash_t = mix(0.07, 0.16, v_air);
	float f = 1.0 - smoothstep(0.0, flash_t, v_t);
	float fcore = exp(-r * r * mix(5.0, 2.6, v_air));
	float fire = f * fcore;

	fire += v_air * (1.0 - smoothstep(0.08, 0.45, v_t)) * exp(-r * r * 4.0) * (0.35 + 0.4 * n);
	col = mix(col, fire_col * fire_glow, clamp(fire, 0.0, 1.0));
	ALBEDO = col;
	ALPHA = clamp(max(a, fire), 0.0, 1.0);
}
