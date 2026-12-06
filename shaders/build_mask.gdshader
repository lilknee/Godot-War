











shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never,
	blend_mix, fog_disabled, shadows_disabled;

uniform sampler2D mask : filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;






uniform float gl_ndc : hint_range(0.0, 1.0) = 1.0;


uniform vec2 map_origin = vec2(-130.0, -130.0);
uniform float map_size = 260.0;
uniform float texel = 0.0077;

uniform vec4 region = vec4(0.0);


uniform float ground_band : hint_range(0.0, 2.0) = 0.6;


uniform float storey = 0.0;
uniform vec3 tint : source_color = vec3(0.30, 1.0, 0.42);


uniform float fill_alpha : hint_range(0.0, 1.0) = 0.13;
uniform float edge_alpha : hint_range(0.0, 1.0) = 0.72;
uniform float glow_alpha : hint_range(0.0, 1.0) = 0.16;

uniform float edge_px : hint_range(0.5, 4.0) = 1.5;

uniform float fade : hint_range(0.0, 1.0) = 0.0;



uniform int men_n = -1;
uniform vec2 men[64];
uniform float stake_r = 46.0;

uniform float cell_m = 2.0;

void vertex() {


	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float mask_at(vec2 uv) {


	vec2 o = vec2(0.5 * texel);
	return 0.25 * (texture(mask, uv + vec2(-o.x, -o.y)).r
		+ texture(mask, uv + vec2(o.x, -o.y)).r
		+ texture(mask, uv + vec2(-o.x, o.y)).r
		+ texture(mask, uv + vec2(o.x, o.y)).r);
}

void fragment() {
	float depth = texture(depth_tex, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	if (gl_ndc > 0.5) {
		ndc.z = depth * 2.0 - 1.0;
	}
#endif
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view.xyz /= view.w;
	vec3 world = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	vec2 uv = (world.xz - map_origin) / map_size;
	float m = mask_at(uv);
	if (men_n >= 0) {
		float d2 = 1e12;
		for (int i = 0; i < men_n; i++) {
			vec2 dd = world.xz - men[i];
			d2 = min(d2, dot(dd, dd));
		}

		float near = clamp(0.5 + (stake_r - sqrt(d2)) / (2.0 * cell_m), 0.0, 1.0);
		m = min(m, near);
	}




	float w = clamp(fwidth(m) * edge_px, 1e-4, 0.35);
	float inside = smoothstep(0.5 - w * 0.5, 0.5 + w * 0.5, m);
	float edge = 1.0 - smoothstep(0.0, w, abs(m - 0.5));
	float glow = smoothstep(0.06, 0.5, m) * (1.0 - inside);
	float a = fill_alpha * inside + edge_alpha * edge + glow_alpha * glow;

	float lift = storey > 0.0 ? clamp(floor(world.y / storey + 0.5), 0.0, 2.0) * storey : 0.0;
	bool off = abs(world.y - lift) > ground_band
		|| world.x < region.x || world.z < region.y
		|| world.x > region.z || world.z > region.w;
	if (off || a <= 0.002) {
		discard;
	}
	ALBEDO = tint;
	ALPHA = clamp(a, 0.0, 1.0) * fade;
}
