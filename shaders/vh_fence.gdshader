shader_type spatial;







render_mode diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2D grey_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grey_nrm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D brown_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D brown_nrm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec3 grey_mean = vec3(0.273, 0.266, 0.247);
uniform vec3 brown_mean = vec3(0.381, 0.331, 0.276);
uniform float bump : hint_range(0.0, 3.0) = 1.3;
uniform float rough_flat : hint_range(0.0, 1.0) = 0.9;

uniform float foot_h = 0.5;
uniform float foot_dark : hint_range(0.0, 1.0) = 0.4;
uniform vec3 algae : source_color = vec3(0.20, 0.25, 0.13);
uniform float green : hint_range(0.0, 1.0) = 0.15;

uniform float ledge_snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_col : source_color = vec3(0.84, 0.87, 0.92);

varying vec3 v_world;
varying vec3 v_wn;
varying vec4 v_col;


void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_col = COLOR;
}


void fragment() {
	vec3 n = normalize(v_wn);

	vec3 dp1 = dFdx(v_world);
	vec3 dp2 = dFdy(v_world);
	vec2 du1 = dFdx(UV);
	vec2 du2 = dFdy(UV);
	vec4 ag = texture(grey_albedo, UV);
	vec4 ng = texture(grey_nrm, UV);
	vec4 ab = texture(brown_albedo, UV);
	vec4 nb = texture(brown_nrm, UV);
	float has_uv = step(1e-7, abs(du1.x) + abs(du1.y) + abs(du2.x) + abs(du2.y));
	float wood = (1.0 - step(0.5, v_col.a)) * has_uv;
	float brown = step(0.25, v_col.a);
	vec4 a = mix(ag, ab, brown);
	vec4 nr = mix(ng, nb, brown);
	vec3 mean = mix(grey_mean, brown_mean, brown);
	vec3 alb = mix(v_col.rgb, a.rgb * (v_col.rgb / mean), wood);
	float rough = mix(rough_flat, max(nr.b, 0.55), wood);
	float ao = mix(1.0, mix(1.0, nr.a, 0.7), wood);

	float edge = (vnoise(v_world.xz * 3.1 + v_world.y) - 0.5) * 0.16;
	float foot = (1.0 - smoothstep(0.0, foot_h, v_world.y + edge)) * wood;
	alb *= 1.0 - foot * foot_dark;
	float moss = smoothstep(0.45, 0.75, vnoise(v_world.xz * 4.7 + vec2(v_world.y * 2.3)));
	alb = mix(alb, algae, clamp(foot * green * moss * 1.4, 0.0, 0.7));

	float up = smoothstep(0.55, 0.85, n.y) * ledge_snow * wood;
	alb = mix(alb, snow_col, up);
	rough = mix(rough, 0.62, up);

	vec3 dp2perp = cross(dp2, n);
	vec3 dp1perp = cross(n, dp1);
	vec3 tng = dp2perp * du1.x + dp1perp * du2.x;
	vec3 bit = dp2perp * du1.y + dp1perp * du2.y;
	float inv = inversesqrt(max(max(dot(tng, tng), dot(bit, bit)), 1e-12));
	vec2 nxy = (nr.rg * 2.0 - 1.0) * bump * wood * (1.0 - up * 0.8);

	n = normalize(n + tng * inv * nxy.x - bit * inv * nxy.y);
	ALBEDO = alb;
	ROUGHNESS = clamp(rough, 0.0, 1.0);
	SPECULAR = 0.3;
	AO = clamp(ao, 0.25, 1.0);
	AO_LIGHT_AFFECT = 0.3;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
