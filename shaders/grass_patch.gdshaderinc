












uniform float canopy_dry : hint_range(0.0, 1.0) = 0.42;
uniform float canopy_dry_scale = 0.011;
uniform float canopy_dry_soft : hint_range(0.01, 0.5) = 0.09;

uniform float canopy_short : hint_range(0.0, 1.0) = 0.22;
uniform float canopy_short_scale = 0.026;
uniform float canopy_short_soft : hint_range(0.01, 0.5) = 0.10;









#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
uniform float canopy_aerial_on = 0.0;
uniform sampler2D canopy_aerial : hint_default_white, filter_linear, repeat_enable;
uniform float canopy_aerial_metres = 2000.0;
uniform vec2 canopy_aerial_offset = vec2(0.0);

uniform float canopy_aerial_dry = 1.0;
uniform float canopy_aerial_near = 0.3;
uniform float canopy_aerial_far = 0.85;

vec4 canopy_aerial_at(vec2 wxz) {
	return textureLod(canopy_aerial, (wxz + canopy_aerial_offset) / canopy_aerial_metres, 0.0);
}
#endif





vec2 canopy_patch(vec2 wxz) {


	if (canopy_short <= 0.0) {



		const mat2 R = mat2(vec2(0.89, 0.45), vec2(-0.45, 0.89));
		vec2 q = R * wxz * canopy_dry_scale * 1.6 + vec2(41.3, -7.9);
		float fa = vnoise(q) * 0.17 + vnoise(R * q * 2.3 + vec2(7.0, 3.0)) * 0.21
				+ vnoise(wxz * 0.0058 + vec2(3.3, 9.1)) * 0.62;
		float wd0 = smoothstep(1.0 - canopy_dry - canopy_dry_soft, 1.0 - canopy_dry + canopy_dry_soft, fa);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY

		if (canopy_aerial_on > 0.0) {
			wd0 = mix(wd0, canopy_aerial_at(wxz).a, canopy_aerial_on * canopy_aerial_dry);
		}
#endif
		return vec2(wd0, 0.0);
	}
	vec2 warp = vec2(vnoise(wxz * 0.045 + vec2(3.1, 7.7)),
			vnoise(wxz * 0.045 + vec2(-5.3, 1.9))) * 22.0 - 11.0;
	float rough = (vnoise(wxz * 0.31 + vec2(17.1, -4.2)) - 0.5) * 0.14;
	float fd = fbm2((wxz + warp) * canopy_dry_scale + vec2(41.3, -7.9)) * 0.5 + 0.5 + rough;
	float w_dry = smoothstep(1.0 - canopy_dry - canopy_dry_soft,
			1.0 - canopy_dry + canopy_dry_soft, fd);
	float fs = fbm2((wxz - warp) * canopy_short_scale + vec2(-13.7, 29.1)) * 0.5 + 0.5
			- rough;
	float w_short = smoothstep(1.0 - canopy_short - canopy_short_soft,
			1.0 - canopy_short + canopy_short_soft, fs);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	if (canopy_aerial_on > 0.0) {
		w_dry = mix(w_dry, canopy_aerial_at(wxz).a, canopy_aerial_on * canopy_aerial_dry);
	}
#endif
	return vec2(w_dry, w_short);
}
