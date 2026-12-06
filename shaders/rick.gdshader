shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;













uniform sampler2D rick_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rick_normal : filter_linear_mipmap_anisotropic, repeat_enable;
#include "res://shaders/rick.gdshaderinc"

varying vec3 v_wpos;

void vertex() {
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 a1 = texture(rick_albedo, UV);
	vec4 n1 = texture(rick_normal, UV);
	vec2 uv2 = vec2(-UV.x, UV.y) + vec2(0.37, 0.61);
	vec4 a2 = texture(rick_albedo, uv2);
	vec4 n2 = texture(rick_normal, uv2);

	n2.x = 1.0 - n2.x;
	float pick = rk_noise(v_wpos.xz * 1.1 + vec2(0.0, v_wpos.y * 0.9));
	float w2 = smoothstep(-0.06, 0.06, n2.a - n1.a + (pick - 0.5) * 1.3);
	vec4 al = mix(a1, a2, w2);
	vec4 nm = mix(n1, n2, w2);
	vec3 alb;
	float rough;
	float spec;
	float snow;
	rk_surface(al.rgb, al.a, nm.a, COLOR, v_wpos, UV, alb, rough, spec, snow);
	ALBEDO = alb;
	ROUGHNESS = rough;
	SPECULAR = spec;

	NORMAL = rk_lift(normalize(NORMAL), VERTEX, UV, nm.rgb, normal_depth * (1.0 - snow * 0.85));

	NORMAL = rk_bump(NORMAL, VERTEX, rk_snow_height(v_wpos) * snow);
}
