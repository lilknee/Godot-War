shader_type spatial;


render_mode diffuse_burley, specular_schlick_ggx, blend_mix, depth_draw_never, cull_back;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/overgrowth.gdshaderinc"
#include "res://shaders/barn_boards.gdshaderinc"
#include "res://shaders/barn_wood.gdshaderinc"


void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 g = COLOR.a > 0.75 ? vec3(0.0, 1.0, 0.0) : (COLOR.a > 0.25 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 0.0, 1.0));
	v_grain = normalize((MODEL_MATRIX * vec4(g, 0.0)).xyz);
	v_tint = COLOR.rgb;
}


void fragment() {
	vec3 alb;
	float rough;
	vec3 n;
	float ao;
	wood_surface(v_world, v_wn, v_grain, v_tint, base_y, alb, rough, n, ao);
	ALBEDO = alb;
	ROUGHNESS = rough;
	SPECULAR = 0.25;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	AO = ao;
	AO_LIGHT_AFFECT = 0.0;
	ALPHA = ghost;
}
