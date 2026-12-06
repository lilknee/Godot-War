shader_type spatial;







render_mode blend_mix, unshaded, cull_back, depth_draw_never, shadows_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
#include "res://shaders/over_water.gdshaderinc"
uniform float progress : hint_range(0.0, 1.0) = 1.0;
uniform float seed = 0.0;
uniform float lens_strength : hint_range(0.0, 2.0) = 1.0;
uniform vec3 condensation_color : source_color = vec3(0.72, 0.71, 0.68);
uniform vec3 dust_color : source_color = vec3(0.34, 0.32, 0.28);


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
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 4; i++) {
		value += amplitude * vnoise(p);
		p = p * 2.07 + vec2(5.91, 3.17);
		amplitude *= 0.5;
	}
	return value;
}


void fragment() {



	float front = COLOR.r;
	float axial = UV.y;



	float angle = UV.x * 6.28318530718;
	vec2 around = vec2(cos(angle), sin(angle));



	float cap_radius = clamp((UV.y - 0.82) / 0.18, 0.0, 1.0);
	vec2 periodic = around * mix(1.0, cap_radius, front);
	vec2 field_uv = periodic * 3.15 + vec2(
			axial * 1.83 + seed * 0.071,
			axial * -2.27 - progress * 1.7 + seed * 0.037);
	float coarse = fbm(field_uv);
	float fine = vnoise(periodic * 11.4 + vec2(
			axial * 4.1 + seed * 0.13,
			axial * -3.7 - seed * 0.09));




	float torn = smoothstep(0.24, 0.76, coarse + (fine - 0.5) * 0.34);
	float muzzle_taper = smoothstep(0.03, 0.24, axial);
	float side_front = smoothstep(0.42, 0.94, axial);
	float envelope = mix(side_front * torn, mix(0.62, 1.0, torn), front);

	float birth = smoothstep(0.0, 0.045, progress);
	float pressure_fade = 1.0 - smoothstep(0.34, 0.78, progress);
	float vapour_fade = 1.0 - smoothstep(0.22, 0.96, progress);
	float grazing = pow(max(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0), 1.35);
	float pressure = envelope * muzzle_taper * birth * pressure_fade
			* lens_strength * mix(0.72, 1.34, grazing);




	float vapour_lobe = smoothstep(0.40, 0.79,
			coarse * 0.72 + fine * 0.28 + front * 0.08);
	float condensation = vapour_lobe * muzzle_taper * vapour_fade
			* mix(0.42, 0.74, front) * mix(0.62, 1.28, grazing);
	float front_mist = front * muzzle_taper * vapour_fade
			* mix(0.12, 0.42, grazing) * smoothstep(0.18, 0.82, torn);
	float dust = smoothstep(0.58, 0.86, fine + coarse * 0.18)
			* side_front * (1.0 - front) * vapour_fade;




	vec2 n = NORMAL.xy;
	float n_len = length(n);
	if (n_len > 0.0001) {
		n /= n_len;
	}
	vec2 tangent = vec2(-n.y, n.x);
	vec2 push = (n + tangent * (fine - 0.5) * 0.46)
			* pressure * 0.0135 / (1.0 + max(-VERTEX.z, 0.0) / 28.0);
	vec2 sample_uv = clamp(SCREEN_UV + push, vec2(0.0), vec2(1.0));


	float sampled_depth = texture(depth_tex, sample_uv).x;
	vec4 sampled_view = INV_PROJECTION_MATRIX
			* vec4(sample_uv * 2.0 - 1.0, sampled_depth, 1.0);
	sampled_view.xyz /= sampled_view.w;
	float clear_path = 1.0;
	if (-sampled_view.z < -VERTEX.z) {
		sample_uv = SCREEN_UV;
		clear_path = 0.0;
	}


	pressure *= clear_path;
	condensation *= clear_path;
	front_mist *= clear_path;
	dust *= clear_path;


	if (over_dry(depth_tex, sample_uv, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX) < 0.5) {
		sample_uv = SCREEN_UV;
	}

	vec3 refracted = texture(screen_tex, sample_uv).rgb;
	vec3 colour = mix(refracted, condensation_color,
			clamp(condensation * 0.27 + front_mist * 0.18, 0.0, 0.24));
	colour = mix(colour, dust_color, clamp(dust * 0.13, 0.0, 0.09));
	ALBEDO = colour;
	ALPHA = clamp(max(pressure * 0.68,
			condensation * 0.25 + front_mist * 0.16 + dust * 0.09), 0.0, 0.62)
			* over_dry(depth_tex, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
}
