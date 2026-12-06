













































shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "vehicle_coat.gdshaderinc"


instance uniform vec4 gear_motion : instance_index(4) = vec4(0.0);




instance uniform float gear_steer : instance_index(6) = 0.0;
uniform float steer_hub = 1.0;
const float STEER_SECOND = 0.62;

uniform vec4 albedo_color : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool use_albedo_tex = false;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool use_normal = false;
uniform float normal_scale = 1.0;
uniform float roughness = 0.8;
uniform float metallic = 0.0;
uniform sampler2D rough_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool use_rough_tex = false;
uniform int rough_ch = 1;
uniform sampler2D metal_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool use_metal_tex = false;
uniform int metal_ch = 2;
uniform sampler2D loop_tex : filter_nearest, repeat_disable;
uniform vec2 loop_len = vec2(1.0);
uniform int loop_n = 256;

vec4 loop_at(int side, float s) {
	float len = side == 0 ? loop_len.x : loop_len.y;
	float f = mod(s, len) / len * float(loop_n);
	int i0 = int(floor(f));
	int i1 = (i0 + 1) % loop_n;
	i0 = i0 % loop_n;
	return mix(texelFetch(loop_tex, ivec2(i0, side), 0),
		texelFetch(loop_tex, ivec2(i1, side), 0), fract(f));
}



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


vec2 rot(vec2 p, float c, float s) {
	return vec2(p.x * c - p.y * s, p.x * s + p.y * c);
}

varying vec3 v_lpos;
varying vec3 v_wnrm;
varying vec3 v_wpos;



void flatten(inout vec3 v, vec4 f, int side, vec4 wheel) {
	if (f.z <= 0.0 || int(f.x + 0.5) != side || abs(wheel.z - f.y) > 0.35) {
		return;
	}
	float ay = wheel.y;
	float r = 1.0 / max(wheel.w, 0.01);
	if (v.y < ay) {
		v.y = ay + (v.y - ay) * (1.0 - 0.38 * f.z);
	}
	v.y -= r * 0.22 * f.z;
}

void vertex() {
	int kind = int(CUSTOM0.x + 0.5);
	if (kind > 0) {
		int side = VERTEX.x < 0.0 ? 0 : 1;
		float gone = side == 0 ? gear_cut.x : gear_cut.y;
		if ((kind == 2 || kind == 3) && gone > 0.5) {


			VERTEX = vec3(0.0, -60.0, 0.0);
			kind = 0;
		}
		float travel = side == 0
			? gear_motion.x + gear_motion.z * veh_clock
			: gear_motion.y + gear_motion.w * veh_clock;
		if (kind == 1 || kind >= 4) {


			float a = -travel * CUSTOM0.w;
			float c = cos(a);
			float s = sin(a);
			VERTEX.yz = CUSTOM0.yz + rot(VERTEX.yz - CUSTOM0.yz, c, s);
			NORMAL.yz = rot(NORMAL.yz, c, s);
			TANGENT.yz = rot(TANGENT.yz, c, s);
			flatten(VERTEX, flat_a, side, CUSTOM0);
			flatten(VERTEX, flat_b, side, CUSTOM0);
			if (kind >= 4) {
				float g = gear_steer * (kind == 4 ? 1.0 : STEER_SECOND);
				float cg = cos(g);
				float sg = sin(g);
				vec2 hub = vec2(side == 0 ? -steer_hub : steer_hub, CUSTOM0.z);
				VERTEX.xz = hub + rot(VERTEX.xz - hub, cg, sg);
				NORMAL.xz = rot(NORMAL.xz, cg, sg);
				TANGENT.xz = rot(TANGENT.xz, cg, sg);
			}
		} else if (kind == 2) {


			vec4 a0 = loop_at(side, CUSTOM0.y);
			vec4 a1 = loop_at(side, CUSTOM0.y + travel);
			vec2 t0 = normalize(a0.zw);
			vec2 t1 = normalize(a1.zw);
			float c = dot(t0, t1);
			float s = t0.x * t1.y - t0.y * t1.x;
			VERTEX.yz = a1.xy + rot(VERTEX.yz - a0.xy, c, s);
			NORMAL.yz = rot(NORMAL.yz, c, s);
			TANGENT.yz = rot(TANGENT.yz, c, s);
		} else if (kind == 3) {
			UV += CUSTOM0.yz * travel;
		}
	}
	v_lpos = VERTEX;
	v_wnrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 a = albedo_color;
	if (use_albedo_tex) {
		a *= texture(albedo_tex, UV);
	}
	vec3 alb = a.rgb;
	float r = roughness;
	float m = metallic;
	if (use_rough_tex) {
		r *= channel(texture(rough_tex, UV), rough_ch);
	}
	if (use_metal_tex) {
		m *= channel(texture(metal_tex, UV), metal_ch);
	}
	vec3 bump;
	float coat = coat_fragment(v_lpos, v_wpos, normalize(v_wnrm), alb, r, bump);
	ALBEDO = alb;
	ROUGHNESS = r;
	METALLIC = m * (1.0 - coat);
	NORMAL = normalize(NORMAL - (VIEW_MATRIX * vec4(bump, 0.0)).xyz);
	if (use_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = normal_scale * (1.0 - coat);
	}
}
