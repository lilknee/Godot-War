





shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"
uniform sampler2DArray rooms_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float rooms_kitchen_h = 1.2;
#include "res://shaders/rooms_real.gdshaderinc"




uniform int h_look = 19;
uniform int h_look_hi = 0;
uniform vec3 h_paint = vec3(0.6);
uniform vec3 h_paint_hi = vec3(0.8);
uniform float h_dado = 1.2;
uniform bool h_is_floor = false;

uniform int h_level = 1;
uniform float h_rid = 0.5;

uniform vec4 h_room = vec4(-1000.0, -1000.0, 1000.0, 1000.0);
uniform float h_base_y = 0.0;

uniform float h_split_at = 1.0e6;
uniform int h_look_b = 19;
uniform int h_look_hi_b = 0;
uniform vec3 h_paint_b = vec3(0.6);
uniform vec3 h_paint_hi_b = vec3(0.8);
uniform int h_level_b = 1;
uniform float h_rid_b = 0.5;
uniform vec4 h_room_b = vec4(-1000.0, -1000.0, 1000.0, 1000.0);
uniform float h_cut_y = 1.0e6;
uniform float h_cut_soft = 0.0;
varying vec3 w_pos;
varying vec3 w_nrm;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	float h_edge = h_cut_y;
	if (h_cut_soft > 0.0) {
		h_edge -= h_cut_soft * (IN_SHADOW_PASS ? 0.5 : fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))));
	}
	if (w_pos.y > h_edge && (!IN_SHADOW_PASS || PROJECTION_MATRIX[3][3] > 0.5)) {
		discard;
	}
	vec3 n = normalize(w_nrm);

	vec2 p = abs(n.y) > 0.5 ? w_pos.xz : (abs(n.z) > abs(n.x) ? w_pos.xy : w_pos.zy);
	vec2 ux = dFdx(p);
	vec2 uy = dFdy(p);
	vec3 col;
	float rough = 0.9;
	float ao = 1.0;
	vec2 tn = vec2(0.0);
	bool bumped = true;
	float hy = w_pos.y - h_base_y;
	if (h_is_floor) {
		vec2 d2 = min(w_pos.xz - h_room.xy, h_room.zw - w_pos.xz);
		float dw = max(min(d2.x, d2.y), 0.0);
		col = room_floor_skin(p, ux, uy, h_look, float(h_level), h_paint, h_rid, dw, rough, tn, ao);
	} else if (abs(n.y) < 0.5) {
		float a = abs(n.z) > abs(n.x) ? w_pos.x : w_pos.z;
		bool far = a > h_split_at;
		vec4 rm = far ? h_room_b : h_room;
		int lk = far ? h_look_b : h_look;
		int lk_hi = far ? h_look_hi_b : h_look_hi;
		vec3 pt = far ? h_paint_b : h_paint;
		vec2 ends = abs(n.z) > abs(n.x) ? rm.xz : rm.yw;
		float dc = max(min(a - ends.x, ends.y - a), 0.0);
		bool high = lk_hi > 0 && hy > h_dado;
		int side = (high ? lk_hi : lk) | ((far ? h_level_b : h_level) << 7);
		vec2 q = vec2(p.x + (far ? h_rid_b : h_rid) * 9.0, p.y - h_base_y);
		col = room_wall_real(q, ux, uy, side, high ? (far ? h_paint_hi_b : h_paint_hi) : pt, hy, dc, rough, tn, ao);
		if (lk == 26) {

			float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
			col = mix(vec3(lum) * pt / max(dot(pt, vec3(0.2126, 0.7152, 0.0722)), 0.05), col, 0.22) * 1.35;
		}
		if (lk_hi > 0) {

			float line = 1.0 - smoothstep(0.010, 0.014, abs(hy - h_dado));
			col = mix(col, pt * 0.45, line * 0.8);
		}
	} else {
		col = h_paint * 0.6;
		bumped = false;
	}
	col *= ao;
	if (bumped) {
		vec3 d_px = dFdx(w_pos);
		vec3 d_py = dFdy(w_pos);
		vec3 dp2perp = cross(d_py, n);
		vec3 dp1perp = cross(n, d_px);
		vec3 t_ax = dp2perp * ux.x + dp1perp * uy.x;
		vec3 b_ax = dp2perp * ux.y + dp1perp * uy.y;
		float inv = inversesqrt(max(max(dot(t_ax, t_ax), dot(b_ax, b_ax)), 1e-20));
		vec3 wn = normalize(n + (t_ax * tn.x + b_ax * tn.y) * inv);
		NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	}
	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = 0.0;
	SPECULAR = 0.4;
}
