
#include "res://shaders/desert_noise.gdshaderinc"


uniform sampler2DArray kit_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2DArray kit_normal : filter_linear_mipmap, repeat_enable;

uniform float kit_relief_far : hint_range(0.01, 0.2) = 0.034;
uniform float kit_bump : hint_range(0.0, 2.0) = 1.0;

uniform float kit_ao : hint_range(0.0, 1.0) = 0.85;

uniform float kit_dust : hint_range(0.0, 1.0) = 0.38;
uniform vec3 kit_dust_col : source_color = vec3(0.63, 0.61, 0.57);
uniform float kit_tone : hint_range(0.3, 1.5) = 1.0;
varying flat float v_layer;

varying flat vec4 v_tint;
varying float v_ao;
varying vec3 w_pos;
varying vec3 w_nrm;

void vertex() {
	v_layer = UV2.x;
	v_tint = vec4(COLOR.rgb * 1.25, COLOR.a);
	v_ao = UV2.y;
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec4 a = texture(kit_albedo, vec3(UV, v_layer));
#ifdef KIT_CUTOUT
	if (a.a < 0.5) {
		discard;
	}
#endif
	vec3 dpx = dFdx(w_pos);
	vec3 dpy = dFdy(w_pos);
	vec2 ux = dFdx(UV);
	vec2 uy = dFdy(UV);
	float near = 1.0 - smoothstep(kit_relief_far * 0.6, kit_relief_far, max(length(dpx), length(dpy)));
	vec4 m = vec4(0.5, 0.5, 0.72, 0.0);
	if (near > 0.0) {

		float lod = log2(max(max(length(ux), length(uy)) * float(textureSize(kit_normal, 0).x), 1.0e-6));
		m = mix(m, textureLod(kit_normal, vec3(UV, v_layer), lod), near);
	}
	vec3 wn = normalize(w_nrm);
#ifdef KIT_CUTOUT
	if (!FRONT_FACING) {
		wn = -wn;
	}
#endif
	vec3 p2 = cross(dpy, wn);
	vec3 p1 = cross(wn, dpx);
	vec3 t = p2 * ux.x + p1 * uy.x;
	vec3 b = p2 * ux.y + p1 * uy.y;
	float inv = inversesqrt(max(max(dot(t, t), dot(b, b)), 1.0e-20));
	vec2 xy = (m.rg * 2.0 - 1.0) * kit_bump;
	vec3 nn = normalize(wn * sqrt(max(1.0 - dot(xy, xy), 0.1)) + (t * xy.x - b * xy.y) * inv);
	vec3 col = a.rgb * v_tint.rgb * kit_tone;
	float rough = m.b;
	float metal = m.a;

	float up = smoothstep(0.55, 0.95, wn.y);
	float lie = 0.5;
	if (up > 0.0) {
		lie = vnoise(w_pos.xz * 2.3 + vec2(w_pos.y * 1.7)) * 0.65 + vnoise(w_pos.xz * 9.0) * 0.35;
		float dust = kit_dust * up * smoothstep(0.28, 0.75, lie);
		col = mix(col, kit_dust_col * (0.85 + 0.15 * lie), dust);
		rough = mix(rough, 1.0, dust);
		metal *= 1.0 - dust;
	}

	float burnt = v_tint.a;
	if (burnt > 0.003) {
		float g = dot(a.rgb, vec3(0.2126, 0.7152, 0.0722));
		vec3 ch = vec3(0.020, 0.018, 0.017) + vec3(0.05) * g + vec3(0.10, 0.095, 0.09) * up * smoothstep(0.5, 0.8, lie);
		col = mix(col, ch, burnt);
		rough = mix(rough, 0.95, burnt);
		metal *= 1.0 - burnt;
	}
	col *= mix(1.0, v_ao, kit_ao);
	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = 0.45;
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
}
