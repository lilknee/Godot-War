shader_type spatial;















render_mode blend_premul_alpha, cull_front, depth_draw_never, depth_test_disabled,
		shadows_disabled, fog_disabled, diffuse_lambert, specular_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;


uniform sampler2D shadow_sheet : filter_linear, repeat_disable;
uniform vec2 grid = vec2(12.0, 8.0);
uniform float cell_pos = 0.0;
uniform vec4 rect = vec4(-10.0, -10.0, 10.0, 10.0);
uniform float ground_y = 0.0;
uniform float reach_y = 6.0;
uniform float fade : hint_range(0.0, 1.0) = 1.0;


uniform vec2 pivot = vec2(0.0);
uniform vec2 turn_cs = vec2(1.0, 0.0);
uniform vec2 axis = vec2(1.0, 0.0);
uniform float inv_stretch = 1.0;

uniform float ground_layers = 0.0;
uniform float contact_opacity : hint_range(0.0, 1.0) = 0.8;
uniform vec3 foot_color : source_color = vec3(0.8, 0.7, 0.54);
uniform float prelit_level : hint_range(0.0, 1.5) = 0.8;

varying float v_sun;

vec2 cell_uv(vec2 uv, float i) {
	float col = mod(i, grid.x);
	float row = floor(i / grid.x);
	return (clamp(uv, vec2(0.002), vec2(0.998)) + vec2(col, row)) / grid;
}

void fragment() {

	if (ground_layers < 0.5 || contact_opacity <= 0.0 || fade <= 0.0) {
		discard;
	}
	float d = texture(depth_tex, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;
	vec3 w = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	vec2 size = max(rect.zw - rect.xy, vec2(1e-3));
	vec2 uv = (w.xz - rect.xy) / size;
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0)
			* (1.0 - step(reach_y, abs(w.y - ground_y)));
	if (inside < 0.5) {
		discard;
	}
	vec2 v = w.xz - pivot;
	v = vec2(v.x * turn_cs.x - v.y * turn_cs.y, v.x * turn_cs.y + v.y * turn_cs.x);
	v += axis * (max(dot(v, axis), 0.0) * (inv_stretch - 1.0));
	vec2 uv_sun = (pivot + v - rect.xy) / size;
	float n = grid.x * grid.y;
	float k = clamp(cell_pos, 0.0, n - 1.0);
	float k0 = floor(k);
	float k1 = min(k0 + 1.0, n - 1.0);
	float b = mix(texture(shadow_sheet, cell_uv(uv, k0)).b,
			texture(shadow_sheet, cell_uv(uv, k1)).b, k - k0);
	v_sun = mix(texture(shadow_sheet, cell_uv(uv_sun, k0)).r,
			texture(shadow_sheet, cell_uv(uv_sun, k1)).r, k - k0);
	vec2 e = min(uv, 1.0 - uv);
	float feather = smoothstep(0.0, 0.03, min(e.x, e.y));
	float a = clamp(b * contact_opacity * fade * feather * inside * ground_layers, 0.0, 1.0);
	if (a < 0.002) {
		discard;
	}

	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ALBEDO = foot_color * a;
	ALPHA = a;
}

void light() {


	DIFFUSE_LIGHT += ALBEDO * prelit_level * LIGHT_COLOR * ATTENUATION * (1.0 - v_sun);
}
