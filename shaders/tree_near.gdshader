shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, world_vertex_coords;

















global uniform float canopy_turn;

uniform float near_spin = 1.0;
#include "res://shaders/tree_sway.gdshaderinc"
#include "res://shaders/men_through_leaves.gdshaderinc"

uniform sampler2D near_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D near_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 near_col : source_color = vec4(1.0);
uniform float near_has_normal = 1.0;

uniform float near_cut = 0.0;
uniform float near_sat = 1.0;
uniform float near_val = 1.0;
uniform float near_rough : hint_range(0.0, 1.0) = 0.9;

uniform float near_flex = 0.0;
uniform float near_height = 12.0;

uniform float near_back : hint_range(0.0, 1.0) = 0.0;


uniform float near_up : hint_range(0.0, 1.0) = 0.0;
uniform float near_see_men : hint_range(0.0, 1.0) = 1.0;









uniform float near_plane = 0.0;
uniform float near_lead = 0.4;
instance uniform float near_plane_on = 1.0;



instance uniform vec4 near_tone = vec4(1.0);
global uniform vec3 canopy_sun;




instance uniform float fall_cut = -1.0e6;

void vertex() {
	vec3 base = MODEL_MATRIX[3].xyz;
	if (fall_cut > -1.0e5) {

		mat3 mb = mat3(MODEL_MATRIX);
		vec3 own = transpose(mb) * (VERTEX - base) / dot(mb[0], mb[0]);
		if (own.y < fall_cut) {
			VERTEX = base + mb * vec3(0.0, fall_cut, 0.0);
		}
	}
	float c = cos(canopy_turn * near_spin);
	float s = sin(canopy_turn * near_spin);
	mat2 r = mat2(vec2(c, -s), vec2(s, c));
	vec3 o = VERTEX - base;
	o.xz = r * o.xz;
	VERTEX = base + o;
	NORMAL.xz = r * NORMAL.xz;
	TANGENT.xz = r * TANGENT.xz;
	if (near_flex > 0.0 && veh_clock < tree_blast_live
			&& base.x > tree_blast_box.x && base.z > tree_blast_box.y
			&& base.x < tree_blast_box.z && base.z < tree_blast_box.w) {

		VERTEX += tree_sway_world(VERTEX, base, near_height * length(MODEL_MATRIX[0].xyz), near_flex);
	}

	if (tree_breeze.x > 0.0) {
		VERTEX += tree_breeze_world(VERTEX, base, near_height * length(MODEL_MATRIX[0].xyz), TIME);
	}
}

void fragment() {
	vec4 t = texture(near_albedo, UV);
	ALBEDO = t.rgb * near_col.rgb;

	ALBEDO = mix(vec3(dot(ALBEDO, vec3(0.2126, 0.7152, 0.0722))), ALBEDO, near_sat) * near_val * near_tone.rgb;
	if (near_cut > 0.0) {
		ALPHA = t.a;
		ALPHA_SCISSOR_THRESHOLD = near_cut;
		if (near_see_men > 0.0 && men_leaf_cut(SCREEN_UV, -VERTEX.z, FRAGCOORD.xy, near_see_men) > 0.5) {
			ALPHA = 0.0;
		}
	}
	ROUGHNESS = near_rough;
	SPECULAR = 0.25;
	if (near_has_normal > 0.5) {
		NORMAL_MAP = texture(near_normal, UV).rgb;
	}
	if (near_up > 0.0 && near_cut > 0.0) {
		NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, near_up));
	}
	BACKLIGHT = ALBEDO * near_back;
	if (near_plane > 0.0 && near_plane_on > 0.5) {
		vec3 sd = normalize(canopy_sun);
		vec3 base = MODEL_MATRIX[3].xyz;
		vec3 wp = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float push = near_height * length(MODEL_MATRIX[0].xyz) * near_lead + near_plane
				- dot(wp - base, sd);
		LIGHT_VERTEX = VERTEX + (VIEW_MATRIX * vec4(sd, 0.0)).xyz * push;
	}
}
