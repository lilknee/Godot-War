






















global uniform sampler2D men_mask;
global uniform float men_mask_on;
global uniform float men_mask_ref;




const float MEN_LEAF_MARGIN = 0.35;




float men_leaf_cut(vec2 screen_uv, float view_depth, vec2 frag_coord, float see) {
	if (men_mask_on <= 0.0) {
		return 0.0;
	}
	float cov = texture(men_mask, screen_uv).g;
	if (cov < 0.02) {
		return 0.0;
	}
	ivec2 ts = textureSize(men_mask, 0);
	vec2 t = texelFetch(men_mask, clamp(ivec2(screen_uv * vec2(ts)), ivec2(0), ts - 1), 0).rg;
	if (t.g < 0.1 || t.r < view_depth - men_mask_ref + MEN_LEAF_MARGIN) {
		return 0.0;
	}

	float n = fract(52.9829189 * fract(dot(frag_coord, vec2(0.06711056, 0.00583715))));
	return step(n, cov * men_mask_on * see);
}
