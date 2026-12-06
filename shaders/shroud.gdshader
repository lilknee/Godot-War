














shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never,
	blend_mix, fog_disabled, shadows_disabled;

uniform sampler2D explored : filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;






uniform float gl_ndc : hint_range(0.0, 1.0) = 1.0;

uniform vec2 map_origin = vec2(-130.0, -130.0);
uniform float map_size = 260.0;
uniform float floor_l = 0.25;


uniform float darkness : hint_range(0.0, 1.0) = 0.8;
uniform vec3 shroud_col : source_color = vec3(0.015, 0.02, 0.03);

uniform float fade : hint_range(0.0, 1.0) = 1.0;






uniform float edge_half = 0.0;
uniform float edge_ramp = 0.0;





uniform float black_mode = 0.0;
uniform sampler2D sight_tex : filter_linear, repeat_disable;
uniform vec2 sight_origin = vec2(-130.0, -130.0);
uniform float sight_size = 260.0;
uniform float fog_dark : hint_range(0.0, 1.0) = 0.7;
uniform float far_black : hint_range(0.0, 1.0) = 1.0;
uniform vec3 black_col : source_color = vec3(0.0, 0.0, 0.0);


uniform float black_only = 0.0;

void vertex() {


	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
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


	vec2 at = world.xz;
	float keep = 1.0;
	if (edge_ramp > 0.0) {
		vec2 mu = (at + edge_half) / (2.0 * edge_half);
		mu = 1.0 - abs(mod(mu, 2.0) - 1.0);
		at = mu * 2.0 * edge_half - edge_half;
		float out_d = max(abs(world.x), abs(world.z)) - edge_half;
		keep = 1.0 - smoothstep(0.0, edge_ramp, out_d);
	}
	vec2 uv = (at - map_origin) / map_size;
	float l = texture(explored, uv).r;
	float seen = clamp((l - floor_l) / max(1.0 - floor_l, 0.001), 0.0, 1.0);
	if (black_mode > 0.5) {
		vec2 suv = (at - sight_origin) / sight_size;
		float s = texture(sight_tex, suv).r;
		bool off_map = uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0;
		if (edge_ramp <= 0.0 && off_map) {
			seen = 0.0;
			s = 0.0;
		}

		float found = smoothstep(0.08, 0.92, max(seen, s));
		float in_sight = smoothstep(0.1, 0.9, s);
		float a = black_only > 0.5 ? 1.0 - found : mix(1.0, fog_dark, found) * (1.0 - in_sight);
		float far_k = edge_ramp > 0.0 ? 1.0 - keep : 0.0;
		ALBEDO = mix(mix(black_col, shroud_col, found), black_col, far_k);
		ALPHA = mix(a, far_black, far_k) * fade;
	} else {


		if (edge_ramp <= 0.0 && (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0)) {
			seen = 0.0;
		}


		float dark = 1.0 - smoothstep(0.08, 0.92, seen);
		ALBEDO = shroud_col;
		ALPHA = dark * darkness * fade * keep;
	}
}
