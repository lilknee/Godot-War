shader_type spatial;


render_mode diffuse_burley, specular_schlick_ggx, blend_mix, depth_draw_never, cull_back;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/barn_roof.gdshaderinc"


void vertex() {
	v_local = VERTEX;
	v_ln = NORMAL;
}


void fragment() {
	vec3 alb;
	float rough;
	vec3 n;
	float ao;
	roof_surface(v_local, normalize(v_ln), alb, rough, n, ao);
	ALBEDO = alb;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
	NORMAL = normalize((VIEW_MATRIX * (MODEL_MATRIX * vec4(n, 0.0))).xyz);
	AO = clamp(ao, 0.2, 1.0);
	AO_LIGHT_AFFECT = 0.25;
	ALPHA = ghost;
}
