shader_type spatial;






























render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;



uniform float now = 0.0;

uniform vec3 wind = vec3(0.0);

uniform vec3 sun_dir = vec3(0.35, 0.80, 0.45);

uniform float grow_max = 8.0;
uniform float drag_max = 16.0;
uniform float rise_max = 2.0;



uniform sampler2D billow_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D detail_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;





uniform vec3 lit_col = vec3(0.88, 0.87, 0.86);
uniform vec3 shade_col = vec3(0.46, 0.47, 0.50);

uniform vec3 tint = vec3(1.0);
uniform float density : hint_range(0.0, 3.0) = 1.45;


uniform float erode_end : hint_range(0.0, 1.0) = 0.58;
uniform float edge : hint_range(0.01, 1.0) = 0.45;

uniform float lump : hint_range(0.0, 1.5) = 0.62;


uniform float tear : hint_range(0.0, 1.0) = 0.42;
uniform float lobe_spread : hint_range(0.0, 0.6) = 0.26;
uniform float flash_warmth : hint_range(0.0, 4.0) = 1.4;
uniform float flash_time : hint_range(0.0, 0.3) = 0.05;

uniform float soft_dist : hint_range(0.0, 2.0) = 0.16;

varying float v_age;
varying float v_t;
varying float v_seed;
varying float v_alpha;
varying float v_roll;
varying float v_life;
varying vec3 v_light;


void vertex() {
	float life = max(INSTANCE_CUSTOM.y, 0.01);
	float t = now - INSTANCE_CUSTOM.x;
	float age = t / life;
	if (t < 0.0 || age >= 1.0 || COLOR.r <= 0.0) {

		VERTEX = vec3(0.0, 0.0, 10.0);
		v_age = 1.0;
		v_t = 0.0;
		v_seed = 0.0;
		v_alpha = 0.0;
		v_roll = 0.0;
		v_life = 1.0;
		v_light = vec3(0.0, 1.0, 0.0);
	} else {
		float k = max(COLOR.b * drag_max, 0.05);
		float grow = max(COLOR.g * grow_max, 1.0);
		float rise = COLOR.a * rise_max;
		vec3 p0 = MODEL_MATRIX[3].xyz;
		vec3 v0 = MODEL_MATRIX[0].xyz;
		float slowed = (1.0 - exp(-k * t)) / k;
		vec3 pos = p0 + v0 * slowed + (wind + vec3(0.0, rise, 0.0)) * t;

		float open = 1.0 - exp(-(k * 0.6 + 2.0) * t);
		float s = INSTANCE_CUSTOM.w * mix(1.0, grow, open) * (1.0 + 0.12 * age);
		float seed = INSTANCE_CUSTOM.z;
		float roll = seed * 6.2831853 + (seed - 0.5) * 1.2 * t;
		vec2 c = VERTEX.xy;
		vec2 rc = vec2(c.x * cos(roll) - c.y * sin(roll), c.x * sin(roll) + c.y * cos(roll));
		VERTEX = (VIEW_MATRIX * vec4(pos, 1.0)).xyz + vec3(rc * s, 0.0);
		v_age = age;
		v_t = t;
		v_seed = seed;
		v_alpha = COLOR.r;
		v_roll = roll;
		v_life = life;
		v_light = normalize((VIEW_MATRIX * vec4(sun_dir, 0.0)).xyz);
	}
}



global uniform float night_k;

void fragment() {
	if (v_alpha <= 0.0) {
		discard;
	}
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (r >= 1.0) {
		discard;
	}
	float age = v_age;
	vec2 off = vec2(fract(v_seed * 17.31), fract(v_seed * 29.17));


	float wamp = mix(0.10, tear, smoothstep(0.0, 0.9, age));
	vec2 warp = vec2(
		texture(detail_tex, p * 0.55 + off + vec2(0.0, v_t * 0.09)).r,
		texture(detail_tex, p * 0.55 + off.yx + vec2(0.37, 0.61) - vec2(v_t * 0.07, 0.0)).r) - 0.5;
	vec2 q = p + warp * wamp * 2.0;


	float body = 0.0;
	for (int i = 0; i < 3; i++) {
		float ang = v_seed * 6.2831853 + float(i) * 2.0943951;
		vec2 c = vec2(cos(ang), sin(ang)) * lobe_spread;
		float rr = 0.60 - 0.09 * float(i);
		body = max(body, 1.0 - smoothstep(rr * 0.30, rr, length(q - c)));
	}

	body *= 1.0 - smoothstep(0.72, 1.0, r);

	float n1 = texture(billow_tex, q * (0.38 - 0.10 * age) + off).r;
	float n2 = texture(detail_tex, q * 0.5 + off * 1.7 + vec2(0.05, 0.11) * v_t).r;
	float n = smoothstep(0.15, 0.85, n1 * 0.65 + n2 * 0.35);

	float erode = mix(0.03, erode_end + 0.12 * smoothstep(0.8, 2.2, v_life),
		smoothstep(0.06, 1.0, age));

	float d = smoothstep(erode, erode + edge, body * (0.55 + n * 0.6)) * mix(0.55, 1.0, n);




	vec2 pv = vec2(p.x * cos(v_roll) - p.y * sin(v_roll), p.x * sin(v_roll) + p.y * cos(v_roll));
	vec3 nrm = normalize(vec3(pv * 0.9 + (warp + vec2(n1 - 0.5, n2 - 0.5)) * 0.8,
		sqrt(max(1.0 - r * r, 0.04))));
	vec3 L = normalize(vec3(v_light.xy, v_light.z * 0.35));
	float lit = clamp(dot(nrm, L) * 0.75 + 0.40, 0.0, 1.0);
	vec3 col = mix(shade_col, lit_col, lit) * tint * night_k;

	col *= 1.0 - 0.18 * d;

	col += vec3(1.0, 0.56, 0.24) * flash_warmth * (1.0 - smoothstep(0.0, flash_time, v_t))
		* (1.0 - r);


	float fade = smoothstep(0.0, 0.035, age) * (1.0 - smoothstep(0.40, 1.0, age));
	float a = clamp(d * density * v_alpha * fade, 0.0, 1.0);





	float depth = texture(depth_tex, SCREEN_UV).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 view = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, depth) * 2.0 - 1.0, 1.0);
#else
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
#endif
	view.xyz /= view.w;
	float soft = smoothstep(0.0, 1.0, clamp((-view.z + VERTEX.z) / max(soft_dist, 1e-3), 0.0, 1.0));

	ALBEDO = col;
	ALPHA = a * soft;
}
