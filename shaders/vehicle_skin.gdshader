
































shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "vehicle_coat.gdshaderinc"
#include "vehicle_camo.gdshaderinc"

uniform vec4 albedo_color : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool use_albedo_tex = false;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool use_normal = false;
uniform float normal_scale = 1.0;
uniform float roughness = 0.8;
uniform float metallic = 0.0;
uniform float specular = 0.5;
uniform sampler2D rough_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool use_rough_tex = false;
uniform int rough_ch = 1;
uniform sampler2D metal_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool use_metal_tex = false;
uniform int metal_ch = 2;
uniform vec3 emission : source_color = vec3(0.0);
uniform float emission_energy = 0.0;
uniform vec3 uv_scale = vec3(1.0);
uniform vec3 uv_offset = vec3(0.0);
uniform bool is_track = false;
uniform float track_x = 1.05;
uniform float track_y = 1.30;
uniform bool use_paint = false;
uniform vec2 paint_lum = vec2(1.0);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
uniform vec4 paint_a : source_color = vec4(0.0);
uniform vec4 paint_b : source_color = vec4(0.0);
#else
instance uniform vec4 paint_a : source_color, instance_index(6) = vec4(0.0);
instance uniform vec4 paint_b : source_color, instance_index(7) = vec4(0.0);
#endif




uniform bool use_rest = false;
uniform vec4 paint_dirt = vec4(0.0);

varying vec3 v_lpos;
varying vec3 v_wnrm;
varying vec3 v_wpos;

float channel(vec4 t, int c) {
	if (c == 0) {
		return t.r;
	} else if (c == 1) {
		return t.g;
	} else if (c == 2) {
		return t.b;
	} else if (c == 3) {
		return t.a;
	}
	return dot(t.rgb, vec3(0.3333));
}

void vertex() {
	v_lpos = use_rest ? CUSTOM0.xyz : VERTEX;
	v_wnrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (is_track) {
		float gone = VERTEX.x < 0.0 ? gear_cut.x : gear_cut.y;
		if (gone > 0.5 && abs(VERTEX.x) > track_x && VERTEX.y < track_y) {
			VERTEX = vec3(0.0, -60.0, 0.0);
		}
	}
	UV = UV * uv_scale.xy + uv_offset.xy;
}

void fragment() {
	vec4 a = albedo_color;
	if (use_albedo_tex) {
		a *= texture(albedo_tex, UV);
	}
	float r = roughness;
	float m = metallic;
	if (use_rough_tex) {
		r *= channel(texture(rough_tex, UV), rough_ch);
	}
	if (use_metal_tex) {
		m *= channel(texture(metal_tex, UV), metal_ch);
	}
	vec3 alb = a.rgb;
	if (use_paint) {
		float wa = clamp((a.a - 0.5) * 2.0, 0.0, 1.0);
		float wb = clamp((0.5 - a.a) * 2.0, 0.0, 1.0);
		float lum = dot(alb, vec3(0.299, 0.587, 0.114));
		alb = mix(alb, paint_a.rgb * clamp(lum / max(paint_lum.x, 1e-3), 0.0, 1.6), wa * paint_a.a);
		alb = mix(alb, paint_b.rgb * clamp(lum / max(paint_lum.y, 1e-3), 0.0, 1.6), wb * paint_b.a);
		if (paint_dirt.a > 0.0) {
			vec3 gf = coat_field(v_lpos * 1.4);
			float low = 1.0 - smoothstep(0.7, 3.6, v_lpos.y);
			float streak = coat_noise(vec3(v_lpos.x * 6.0, v_lpos.y * 0.8, v_lpos.z * 6.0));
			float d = paint_dirt.a * (0.32 + 0.60 * low)
				* smoothstep(0.22, 0.72, gf.x * 0.5 + gf.y * 0.2 + streak * 0.4);
			alb = mix(alb, paint_dirt.rgb * (0.72 + 0.56 * gf.z), clamp(d, 0.0, 0.88));
			r = mix(r, 0.9, d);
		}
	}


	vec3 lo = alb;
	float ref = camo_ref;
	if (use_albedo_tex && camo_style != 0 && camo_ok) {
		lo = albedo_color.rgb * texture(albedo_tex, UV, 3.0).rgb;
		ref = dot(albedo_color.rgb * textureLod(albedo_tex, vec2(0.5), 14.0).rgb,
			vec3(0.2126, 0.7152, 0.0722));
	}
	float painted = camo_paint(v_lpos * coat_unit, lo, ref, alb);
	r = mix(r, camo_rough, painted);
	m *= 1.0 - painted;
	vec3 bump;
	float coat = coat_fragment(v_lpos, v_wpos, normalize(v_wnrm), alb, r, bump);
	ALBEDO = alb;
	ROUGHNESS = r;
	METALLIC = m * (1.0 - coat);
	SPECULAR = specular;


	NORMAL = normalize(NORMAL - (VIEW_MATRIX * vec4(bump, 0.0)).xyz);
	if (use_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = normal_scale * (1.0 - coat);
	}
	EMISSION = emission * emission_energy;
}
