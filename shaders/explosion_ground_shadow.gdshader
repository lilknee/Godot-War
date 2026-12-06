shader_type spatial;















render_mode blend_mul, unshaded, cull_front, depth_draw_never, depth_test_disabled,
		shadows_disabled, fog_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

uniform sampler2D shadow_sheet : filter_linear, repeat_disable;
uniform vec2 grid = vec2(12.0, 8.0);


uniform float cell_pos = 0.0;

uniform vec4 rect = vec4(-10.0, -10.0, 10.0, 10.0);



uniform float ground_y = 0.0;
uniform float reach_y = 6.0;






uniform float reach_fade = 0.0;


uniform vec3 shade : source_color = vec3(0.55, 0.58, 0.66);
uniform float fade : hint_range(0.0, 1.0) = 1.0;










uniform vec2 pivot = vec2(0.0);
uniform vec2 turn_cs = vec2(1.0, 0.0);
uniform vec2 axis = vec2(1.0, 0.0);
uniform float inv_stretch = 1.0;







uniform float ground_layers = 0.0;
uniform float ao_strength : hint_range(0.0, 1.0) = 0.0;

vec2 cell_uv(vec2 uv, float i) {
	float col = mod(i, grid.x);
	float row = floor(i / grid.x);
	return (clamp(uv, vec2(0.002), vec2(0.998)) + vec2(col, row)) / grid;
}

void fragment() {
	float d = texture(depth_tex, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;
	vec3 w = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	vec2 v = w.xz - pivot;
	v = vec2(v.x * turn_cs.x - v.y * turn_cs.y, v.x * turn_cs.y + v.y * turn_cs.x);
	v += axis * (max(dot(v, axis), 0.0) * (inv_stretch - 1.0));
	vec2 uv = (pivot + v - rect.xy) / max(rect.zw - rect.xy, vec2(1e-3));

	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0)
			* (1.0 - step(reach_y, abs(w.y - ground_y)));
	if (reach_fade > 0.0) {
		inside *= 1.0 - smoothstep(reach_fade * 0.3, reach_fade, w.y - ground_y);
	}


	vec2 uv_r = (w.xz - rect.xy) / max(rect.zw - rect.xy, vec2(1e-3));
	bool in_r = uv_r.x >= 0.0 && uv_r.x <= 1.0 && uv_r.y >= 0.0 && uv_r.y <= 1.0
			&& ground_layers > 0.5 && ao_strength > 0.001;
	if (inside < 0.5 && !in_r) {
		discard;
	}
	float n = grid.x * grid.y;
	float k = clamp(cell_pos, 0.0, n - 1.0);
	float k0 = floor(k);
	float k1 = min(k0 + 1.0, n - 1.0);
	float s = mix(texture(shadow_sheet, cell_uv(uv, k0)).r,
			texture(shadow_sheet, cell_uv(uv, k1)).r, k - k0);


	vec2 edge = min(uv, 1.0 - uv);
	float feather = smoothstep(0.0, 0.03, min(edge.x, edge.y));
	float a = clamp(s * fade * feather * inside, 0.0, 1.0);
	vec3 mul = mix(vec3(1.0), shade, a);
	if (ground_layers > 0.5 && ao_strength > 0.001) {
		vec2 uv_g = (w.xz - rect.xy) / max(rect.zw - rect.xy, vec2(1e-3));
		float in_g = step(0.0, uv_g.x) * step(uv_g.x, 1.0) * step(0.0, uv_g.y) * step(uv_g.y, 1.0)
				* (1.0 - step(reach_y, abs(w.y - ground_y)));
		float g = mix(texture(shadow_sheet, cell_uv(uv_g, k0)).g,
				texture(shadow_sheet, cell_uv(uv_g, k1)).g, k - k0);
		vec2 e_g = min(uv_g, 1.0 - uv_g);
		float f_g = smoothstep(0.0, 0.03, min(e_g.x, e_g.y));
		mul *= 1.0 - clamp(g * ao_strength * fade * f_g * in_g, 0.0, 1.0) * 0.6;
	}

	if (mul.r >= 0.999 && mul.g >= 0.999 && mul.b >= 0.999) {
		discard;
	}
	ALBEDO = mul;
}
