shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
















global uniform float canopy_turn;

uniform float foot_spin = 1.0;




#include "res://shaders/tree_sway.gdshaderinc"

uniform sampler2D foot_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D foot_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 foot_col : source_color = vec4(1.0);
uniform float foot_has_normal = 1.0;
uniform float foot_rough : hint_range(0.0, 1.0) = 0.92;


uniform float foot_value = 1.0;



instance uniform float fall_cut = -1.0e6;


uniform float foot_contact : hint_range(0.0, 1.0) = 0.0;
varying float v_fy;

void vertex() {
	v_fy = VERTEX.y;
	if (VERTEX.y < fall_cut) {
		VERTEX = vec3(0.0, fall_cut, 0.0);
	}
	float c = cos(canopy_turn * foot_spin);
	float s = sin(canopy_turn * foot_spin);
	mat2 r = mat2(vec2(c, -s), vec2(s, c));
	VERTEX.xz = r * VERTEX.xz;
	NORMAL.xz = r * NORMAL.xz;
	TANGENT.xz = r * TANGENT.xz;
	VERTEX += tree_sway_local(VERTEX, MODEL_MATRIX);
}

void fragment() {
	vec4 t = texture(foot_albedo, UV);
	ALBEDO = t.rgb * foot_col.rgb * foot_value;
	if (foot_contact > 0.0) {
		ALBEDO *= 1.0 - foot_contact * (1.0 - smoothstep(0.0, 0.5, v_fy));
	}
	ROUGHNESS = foot_rough;
	SPECULAR = 0.2;
	if (foot_has_normal > 0.5) {
		NORMAL_MAP = texture(foot_normal, UV).rgb;
	}
}
