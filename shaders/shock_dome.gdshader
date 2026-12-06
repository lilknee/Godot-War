shader_type spatial;














render_mode blend_mix, unshaded, cull_back, depth_draw_never, shadows_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
#include "res://shaders/over_water.gdshaderinc"
uniform float progress : hint_range(0.0, 1.0) = 1.0;
uniform float strength : hint_range(0.0, 3.0) = 1.0;
uniform float seed = 0.0;

uniform vec2 centre_uv = vec2(0.5, 0.5);

varying vec3 v_normal;
varying vec3 v_view;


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


void vertex() {
	v_normal = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_view = normalize(-(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}


void fragment() {


	float facing = abs(dot(normalize(v_normal), vec3(0.0, 0.0, 1.0)));
	float rim = pow(max(1.0 - facing, 0.0), 3.2);



	float ang = atan(UV.y - 0.5, UV.x - 0.5);
	float lobes = vnoise(vec2(ang * 3.2 + seed, progress * 2.0 + seed * 0.7));
	rim *= mix(0.72, 1.0, lobes);



	float birth = smoothstep(0.0, 0.05, progress);
	float fade = 1.0 - smoothstep(0.35, 1.0, progress);
	float film = (1.0 - smoothstep(0.08, 0.55, progress)) * birth;
	float lens = rim * birth * fade * strength;




	vec2 away = SCREEN_UV - centre_uv;
	float al = max(length(away), 0.0005);
	vec2 push = (away / al) * lens * 0.016;
	vec2 at = clamp(SCREEN_UV + push, vec2(0.0), vec2(1.0));
	float sampled_depth = texture(depth_tex, at).x;
	vec4 sampled_view = INV_PROJECTION_MATRIX * vec4(at * 2.0 - 1.0, sampled_depth, 1.0);
	sampled_view.xyz /= sampled_view.w;
	if (-sampled_view.z < -VERTEX.z) {
		at = SCREEN_UV;
	}


	if (over_dry(depth_tex, at, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX) < 0.5) {
		at = SCREEN_UV;
	}
	vec3 refracted = texture(screen_tex, at).rgb;

	vec3 col = mix(refracted, vec3(0.92, 0.93, 0.95), rim * film * 0.55);
	ALBEDO = col;
	ALPHA = clamp(lens * 0.85 + rim * film * 0.35, 0.0, 0.9) * over_dry(depth_tex, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
}
