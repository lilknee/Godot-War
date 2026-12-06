shader_type spatial;






















render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
#include "res://shaders/over_water.gdshaderinc"



uniform float strength : hint_range(0.0, 1.0) = 1.0;

uniform float time = 0.0;


uniform float spin = 1.0;
uniform float seed = 0.0;






uniform vec2 drift = vec2(0.0);
uniform vec3 dust_color : source_color = vec3(0.34, 0.30, 0.24);




uniform float deck_half = 1.0e6;

























const float RING_R = 0.72;


float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}


float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}


float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 3; i++) {
		v += a * vnoise(p);
		p = p * 2.07 + vec2(5.13, 8.27);
		a *= 0.5;
	}
	return v;
}


void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (length(p) > 1.0 || strength < 0.005) {
		discard;
	}
	vec3 wpos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (max(abs(wpos.x), abs(wpos.z)) > deck_half) {
		discard;
	}








	vec2 q = p - drift * (0.18 + 0.42 * length(p));
	float r = length(q);
	float ang = atan(q.y, q.x);





	float swirl = ang * 2.2 + r * 5.6 - time * spin * 2.35;
	float along = r * 7.0 - time * 3.1;
	float streak = fbm(vec2(swirl * 1.35, along) + vec2(seed, -seed));
	streak = smoothstep(0.34, 0.80, streak);



















	vec2 around = vec2(cos(ang), sin(ang));
	float lobe = fbm(around * 1.9 + vec2(seed * 1.7, time * 0.11));
	float bite = fbm(around * 5.3 + vec2(time * 0.23, seed * -0.9));



	float wobble = (lobe - 0.5) * 0.13 + (bite - 0.5) * 0.055;
	float ring = exp(-pow((r - (RING_R + wobble)) / 0.26, 2.0));



	float inner = smoothstep(0.10, 0.52, r);



	float surge = 0.82 + 0.18 * sin(time * 4.3 + seed * 6.0)
			+ 0.10 * sin(time * 9.1 - seed * 3.0);





	float edge = 1.0 - smoothstep(0.96, 1.0, r);
	float dust = (ring * 1.05 + streak * 0.72 * smoothstep(0.24, 0.80, r))
			* inner * edge * surge * strength;



	vec2 radial = p / max(r, 0.001);
	vec2 tangent = vec2(-radial.y, radial.x) * spin;
	float gust = vnoise(vec2(swirl * 2.1, along * 0.7)) - 0.5;
	float lens = (ring * 1.0 + streak * 0.35) * inner * edge * surge * strength;
	float view_dist = max(-VERTEX.z, 0.1);
	vec2 push = (radial * 0.72 + tangent * (0.55 + gust * 0.5))
			* lens * 0.0125 / (1.0 + view_dist / 18.0);
	vec2 at = clamp(SCREEN_UV + push, vec2(0.0), vec2(1.0));





	float sampled_depth = texture(depth_tex, at).x;
	vec4 sampled_view = INV_PROJECTION_MATRIX
			* vec4(at * 2.0 - 1.0, sampled_depth, 1.0);
	sampled_view.xyz /= sampled_view.w;
	if (-sampled_view.z < -VERTEX.z) {
		at = SCREEN_UV;
	}


	if (over_dry(depth_tex, at, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX) < 0.5) {
		at = SCREEN_UV;
	}

	vec3 refracted = texture(screen_tex, at).rgb;

















	float opacity = clamp(max(lens * 0.50, dust * 1.15), 0.0, 0.88);
	vec3 col = mix(refracted, dust_color, clamp(dust * 2.0, 0.0, 1.0));
	ALBEDO = col;

	ALPHA = opacity * over_dry(depth_tex, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
}
