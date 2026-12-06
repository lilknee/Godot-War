shader_type spatial;





render_mode diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2D wood_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wood_nrm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float bump : hint_range(0.0, 3.0) = 1.3;

uniform float foot_h = 0.55;
uniform float foot_dark : hint_range(0.0, 1.0) = 0.45;
uniform float green : hint_range(0.0, 1.0) = 0.25;
uniform vec3 algae : source_color = vec3(0.20, 0.25, 0.13);

uniform float ledge_snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_col : source_color = vec3(0.84, 0.87, 0.92);

uniform float dust : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dust_col : source_color = vec3(0.70, 0.60, 0.46);

varying vec3 v_world;
varying vec3 v_wn;
varying vec4 v_col;


void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_col = COLOR;
}


void fragment() {
	vec4 a = texture(wood_albedo, UV);
	vec4 nr = texture(wood_nrm, UV);
	vec3 alb = a.rgb * v_col.rgb;
	float rough = nr.b;
	float ao = mix(1.0, nr.a, 0.7);
	vec3 n = normalize(v_wn);

	float edge = (vnoise(v_world.xz * 3.1 + v_world.y) - 0.5) * 0.18;
	float foot = 1.0 - smoothstep(0.0, foot_h, v_world.y + edge);
	alb *= 1.0 - foot * foot_dark;
	float moss = smoothstep(0.45, 0.75, vnoise(v_world.xz * 4.7 + vec2(v_world.y * 2.3)));
	alb = mix(alb, algae * (0.7 + 0.6 * dot(a.rgb, vec3(0.33))), clamp(foot * green * moss * 1.4, 0.0, 0.8));



	float up = smoothstep(0.55, 0.85, n.y) * ledge_snow * step(0.25, v_col.a);
	alb = mix(alb, snow_col * (0.95 + 0.08 * vnoise(v_world.xz * 9.0)), up);
	rough = mix(rough, 0.62, up);
	if (dust > 0.0) {
		alb = mix(alb, dust_col, dust * (0.15 + 0.5 * foot) * (1.0 - smoothstep(0.3, 0.7, a.a)));
	}

	vec3 dp1 = dFdx(v_world);
	vec3 dp2 = dFdy(v_world);
	vec2 du1 = dFdx(UV);
	vec2 du2 = dFdy(UV);
	vec3 dp2perp = cross(dp2, n);
	vec3 dp1perp = cross(n, dp1);
	vec3 tng = dp2perp * du1.x + dp1perp * du2.x;
	vec3 bit = dp2perp * du1.y + dp1perp * du2.y;
	float inv = inversesqrt(max(max(dot(tng, tng), dot(bit, bit)), 1e-12));
	vec2 nxy = (nr.rg * 2.0 - 1.0) * bump * (1.0 - up * 0.8);

	n = normalize(n + tng * inv * nxy.x - bit * inv * nxy.y);
	ALBEDO = alb;
	ROUGHNESS = clamp(max(rough, 0.55), 0.0, 1.0);
	SPECULAR = 0.3;
	AO = clamp(ao, 0.25, 1.0);
	AO_LIGHT_AFFECT = 0.3;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
