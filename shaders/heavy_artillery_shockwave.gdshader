shader_type spatial;






render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
#include "res://shaders/over_water.gdshaderinc"
uniform float progress : hint_range(0.0, 1.0) = 1.0;
uniform float strength : hint_range(0.0, 2.0) = 1.0;
uniform float seed = 0.0;
uniform vec3 dust_color : source_color = vec3(0.30, 0.265, 0.215);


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
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = p * 2.03 + vec2(7.17, 3.41);
		a *= 0.5;
	}
	return v;
}


void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (r > 1.02) {
		discard;
	}





	float travel = 1.0 - pow(max(1.0 - progress, 0.0), 2.25);
	float front_r = mix(0.055, 0.93, travel);
	float ang = atan(p.y, p.x);
	vec2 around = vec2(cos(ang), sin(ang));
	float coarse = fbm(around * 2.35 + vec2(seed * 1.71, seed * -0.93));
	float fine = fbm(around * 7.8 + vec2(seed * -2.31, seed * 1.27));
	float warp = ((coarse - 0.5) * 0.072 + (fine - 0.5) * 0.022)
			* mix(1.0, 0.42, progress);
	float d = r - (front_r + warp);



	float width = mix(0.070, 0.018, travel);
	float pressure = exp(-pow(d / max(width, 0.004), 2.0));
	float dust_band = exp(-pow((d + 0.062) / (width * 2.45 + 0.018), 2.0));
	float torn = smoothstep(0.18, 0.78,
			fbm(around * 5.1 + vec2(seed * 3.07, seed * 0.61)
					+ vec2(front_r * 3.4, -front_r * 2.2)));
	dust_band *= mix(0.28, 1.0, torn);

	float birth = smoothstep(0.0, 0.045, progress);
	float pressure_fade = 1.0 - smoothstep(0.48, 0.94, progress);
	float dust_fade = 1.0 - smoothstep(0.34, 1.0, progress);
	float lens = pressure * birth * pressure_fade * strength;
	float dust = dust_band * birth * dust_fade * strength;




	vec2 radial = p / max(r, 0.001);
	vec2 tangent = vec2(-radial.y, radial.x);
	float ripple = vnoise(around * 13.0 + vec2(seed, -seed)) - 0.5;
	float view_dist = max(-VERTEX.z, 0.1);
	vec2 push = (radial + tangent * ripple * 0.42) * lens * 0.010
			/ (1.0 + view_dist / 18.0);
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


	vec3 col = mix(refracted, vec3(0.82, 0.80, 0.75), lens * 0.22);
	col = mix(col, dust_color, clamp(dust * 0.82, 0.0, 0.76));
	ALBEDO = col;

	ALPHA = clamp(max(lens * 0.62, dust * 0.48), 0.0, 0.78) * over_dry(depth_tex, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
}
