shader_type spatial;















render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, world_vertex_coords;

#include "res://shaders/desert_noise.gdshaderinc"

uniform vec3 stripe_col : source_color = vec3(0.86, 0.82, 0.72);
uniform float stripe_metres = 0.42;
uniform float rough : hint_range(0.0, 1.0) = 0.93;
uniform float wind_amp = 0.07;
uniform float wind_speed = 2.1;
uniform float wind_metres = 1.5;
uniform vec2 wind_dir = vec2(0.82, 0.57);
uniform float gust = 0.55;
uniform float gust_period = 7.3;
uniform float weave : hint_range(0.0, 1.0) = 0.12;
uniform float bleach : hint_range(0.0, 1.0) = 0.14;
uniform float stain : hint_range(0.0, 1.0) = 0.25;
uniform float translucency : hint_range(0.0, 1.0) = 0.40;





uniform float far_aa : hint_range(0.0, 1.0) = 1.0;



float stripe_box(float x, float w) {
	float a = x - 0.5 * w;
	float b = x + 0.5 * w;
	float fa = floor(a) * 0.5 + max(fract(a) - 0.5, 0.0);
	float fb = floor(b) * 0.5 + max(fract(b) - 0.5, 0.0);
	return clamp((fb - fa) / max(w, 1e-5), 0.0, 1.0);
}

uniform sampler2D destr_map : hint_default_black, filter_nearest, repeat_disable;
uniform float destr_half = 21.0;
uniform float destr_active = 0.0;
uniform float destr_core = 1.0;
uniform float destr_rollover = 3600.0;
#include "res://shaders/destr_field.gdshaderinc"


uniform float tear_at = 0.30;

varying vec3 v_world;
varying float v_torn;

varying vec3 v_anchor;

float destr_age(float stamped, float now) {
	float age = now - stamped;
	return age + ((age < -0.5 * destr_rollover) ? destr_rollover : 0.0);
}

void vertex() {
	float slack = COLOR.a;
	vec2 anchor = CUSTOM0.xy;


	float g = 1.0 + gust * sin(TIME * TAU / gust_period + anchor.x * 0.07);
	float ph = dot(VERTEX.xz, wind_dir) / wind_metres - TIME * wind_speed
		+ anchor.y * 0.13;
	float lift = sin(ph) * wind_amp * g * slack;
	VERTEX.y += lift;
	vec2 slope = wind_dir * cos(ph) * wind_amp * g * slack / wind_metres;
	NORMAL = normalize(NORMAL - vec3(slope.x, 0.0, slope.y) * sign(NORMAL.y + 0.0001));
	v_torn = 0.0;
	if (destr_active > 0.5) {
		vec4 d = destr_read(anchor / (destr_half * 2.0) + 0.5);
		if (d.g > tear_at) {
			float age = destr_age(d.r, TIME);
			float k = clamp(age / 0.9, 0.0, 1.0);
			k = k * k;


			float heap = 0.05 + 0.25 * vnoise(VERTEX.xz * 1.7);
			VERTEX.y = mix(VERTEX.y, heap, k);
			VERTEX.xz += (VERTEX.xz - anchor) * 0.12 * k;
			NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), k));
			v_torn = k;
		}
	}
	v_world = VERTEX;
	v_anchor = CUSTOM0.xyz;
}

void fragment() {



	vec3 base = pow(COLOR.rgb, vec3(2.2));

	if (v_anchor.z > 0.5) {
		float sx = UV.y / stripe_metres;
		float st = far_aa > 0.5 ? stripe_box(sx, fwidth(sx)) : step(0.5, fract(sx));
		base = mix(base, stripe_col, st);
	}
	vec2 wuv = UV / 0.04 * vec2(1.0, 0.35);
	float wv = fbm2(wuv);
	if (far_aa > 0.5) {

		float wf = max(fwidth(wuv.x), fwidth(wuv.y));
		wv *= clamp(1.5 - wf, 0.0, 1.0);
	}
	float blot = fbm2(UV * 0.55 + v_anchor.xy * 0.1) * 0.5 + 0.5;
	vec3 col = base * (1.0 + wv * weave);

	col = mix(col, base * 0.64, stain * smoothstep(0.62, 0.15, blot));
	vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float up = clamp(abs(wn.y), 0.0, 1.0);
	col = mix(col, mix(col, pow(vec3(0.93, 0.90, 0.84), vec3(2.2)), 0.5), bleach * up);

	col = mix(col, pow(vec3(0.70, 0.60, 0.46), vec3(2.2)), v_torn * 0.55);
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.2;
	BACKLIGHT = col * translucency;
}
