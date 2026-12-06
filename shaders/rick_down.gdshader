shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;













uniform sampler2D rick_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rick_normal : filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec3 hay_ref = vec3(0.60, 0.46, 0.24);

uniform float tile_m = 0.5;
#include "res://shaders/rick.gdshaderinc"

varying vec3 v_wpos;
varying vec3 v_wnrm;

void vertex() {
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(v_wnrm);
	vec3 w = pow(abs(wn), vec3(4.0));
	w /= (w.x + w.y + w.z + 1e-4);
	vec2 uvx = vec2(v_wpos.z, -v_wpos.y) / tile_m;
	vec2 uvz = vec2(v_wpos.x, -v_wpos.y) / tile_m;
	float ang = rk_noise(v_wpos.xz * 0.9) * 6.2832;
	vec2 uvy = mat2(vec2(cos(ang), sin(ang)), vec2(-sin(ang), cos(ang))) * v_wpos.xz / tile_m;
	vec4 al = texture(rick_albedo, uvx) * w.x + texture(rick_albedo, uvy) * w.y
		+ texture(rick_albedo, uvz) * w.z;
	float ht = texture(rick_normal, uvx).a * w.x + texture(rick_normal, uvy).a * w.y
		+ texture(rick_normal, uvz).a * w.z;
	vec3 base = COLOR.rgb;
	float lum = dot(base, vec3(0.299, 0.587, 0.114));
	float sat = max(base.r, max(base.g, base.b)) - min(base.r, min(base.g, base.b));

	float snow = smoothstep(0.55, 0.72, lum) * (1.0 - smoothstep(0.10, 0.22, sat));
	vec3 hay = al.rgb * hay_tint * clamp(base / hay_ref, vec3(0.0), vec3(1.6));
	vec3 sc = snow_col * mix(snow_hollow, vec3(1.0), 0.55 + 0.45 * ht);
	ALBEDO = mix(hay, sc, snow);
	ROUGHNESS = mix(hay_rough, snow_rough, snow);
	SPECULAR = mix(hay_spec, 0.5, snow);


	NORMAL = rk_bump(normalize(NORMAL), VERTEX, ht * 0.006 * (1.0 - snow)
		+ rk_snow_height(v_wpos) * snow);
}
