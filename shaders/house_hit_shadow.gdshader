shader_type spatial;




























render_mode blend_mul, cull_front, depth_draw_never, depth_test_disabled, ambient_light_disabled,
		specular_disabled, fog_disabled;

global uniform float veh_clock;

global uniform vec3 canopy_sun;

global uniform float night_k;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;


uniform sampler2D sheet_in : filter_linear, repeat_disable;
uniform sampler2D sheet_out : filter_linear, repeat_disable;
uniform vec2 grid_in = vec2(12.0, 15.0);
uniform vec2 grid_out = vec2(12.0, 15.0);
uniform float frames_in = 44.0;
uniform float frames_out = 44.0;
uniform float times_in[64];
uniform float times_out[64];

uniform vec4 rect_in[4];
uniform vec4 rect_out[4];

uniform vec4 take_in[4];
uniform vec4 take_out[4];


uniform sampler2D fbox_in : filter_nearest, repeat_disable;
uniform sampler2D fbox_out : filter_nearest, repeat_disable;


uniform vec3 shade : source_color = vec3(0.552, 0.566, 0.622);


uniform vec2 turn_cs = vec2(1.0, 0.0);
uniform vec2 axis = vec2(1.0, 0.0);
uniform float inv_stretch = 1.0;

uniform float reach_up = 6.0;
uniform float end_from : hint_range(0.0, 1.0) = 0.85;
uniform float end_to : hint_range(0.05, 1.0) = 1.0;
uniform float fade_out : hint_range(0.01, 2.0) = 0.5;
uniform float night_floor : hint_range(0.0, 1.0) = 0.3;

uniform vec3 drift = vec3(0.0);
#include "res://shaders/muzzle_wind.gdshaderinc"


instance uniform vec4 hh_in;
instance uniform vec4 hh_out;

instance uniform vec4 hh_clk_in;
instance uniform vec4 hh_clk_out;

instance uniform vec4 hh_misc;

varying flat vec4 v_cin;
varying flat vec4 v_cout;
varying flat vec4 v_blend;
varying flat vec4 v_pin;
varying flat vec4 v_pout;
varying flat float v_k;

varying flat vec4 v_gin;
varying flat vec4 v_gout;




void lay(vec3 foot, float size, float drop, vec4 ycs, vec4 rect, vec4 b, inout vec2 lo, inout vec2 hi) {
	if (b.z <= b.x || b.w <= b.y) {
		return;
	}
	vec2 slide = canopy_sun.xz * (drop / max(canopy_sun.y, 0.05));
	float st = 1.0 / max(inv_stretch, 1e-3);
	for (int i = 0; i < 4; i++) {
		vec2 uv = vec2((i & 1) == 0 ? b.x : b.z, (i & 2) == 0 ? b.y : b.w);
		vec2 q = (rect.xy + uv * (rect.zw - rect.xy)) * size;
		vec2 v = vec2(q.x * ycs.x + q.y * ycs.y, -q.x * ycs.y + q.y * ycs.x);
		v += axis * (max(dot(v, axis), 0.0) * (st - 1.0));
		v = vec2(v.x * turn_cs.x + v.y * turn_cs.y, -v.x * turn_cs.y + v.y * turn_cs.x) + foot.xz;
		lo = min(lo, min(v, v - slide));
		hi = max(hi, max(v, v - slide));
	}
}

void vertex() {

	POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	int ti = clamp(int(hh_misc.x + 0.5), 0, 3);
	bool has_out = hh_out.w > 0.0;

	float age_in = (veh_clock - hh_clk_in.x) * hh_clk_in.y;
	float t = max(age_in, 0.0);
	int e0 = 0;
	for (int k = 1; k < 64; k++) {
		if (float(k) < frames_in && t >= times_in[k]) {
			e0 = k;
		}
	}
	int e1 = min(e0 + 1, int(frames_in) - 1);
	float span = max(times_in[e1] - times_in[e0], 1e-4);
	float bl_in = e1 == e0 || t < times_in[0] ? 0.0 : clamp((t - times_in[e0]) / span, 0.0, 1.0);
	float a = float(ti) * frames_in + float(e0);
	float b = float(ti) * frames_in + float(e1);
	v_cin = vec4(mod(a, grid_in.x), floor(a / grid_in.x), mod(b, grid_in.x), floor(b / grid_in.x));

	float age_out = (veh_clock - hh_clk_out.x) * hh_clk_out.y;
	t = max(age_out, 0.0);
	int x0 = 0;
	for (int k = 1; k < 64; k++) {
		if (float(k) < frames_out && t >= times_out[k]) {
			x0 = k;
		}
	}
	int x1 = min(x0 + 1, int(frames_out) - 1);
	span = max(times_out[x1] - times_out[x0], 1e-4);
	float bl_out = x1 == x0 || t < times_out[0] ? 0.0 : clamp((t - times_out[x0]) / span, 0.0, 1.0);
	a = float(ti) * frames_out + float(x0);
	b = float(ti) * frames_out + float(x1);
	v_cout = vec4(mod(a, grid_out.x), floor(a / grid_out.x), mod(b, grid_out.x), floor(b / grid_out.x));

	float u_in = age_in / max(take_in[ti].z, 1e-3);
	float u_out = age_out / max(take_out[ti].z, 1e-3);

	v_blend = vec4(bl_in, bl_out, 1.0 - smoothstep(end_from, max(end_to, end_from + 1e-3), u_in),
			has_out ? 1.0 - smoothstep(end_from, max(end_to, end_from + 1e-3), u_out) : 0.0);
	float fo = hh_misc.z > 0.0 ? 1.0 - smoothstep(hh_misc.z, hh_misc.z + fade_out, veh_clock) : 1.0;
	float night = mix(night_floor, 1.0, clamp((night_k - 0.13) / 0.87, 0.0, 1.0));
	float kk = fo * night * hh_misc.y;
	v_k = kk;


	vec3 foot_in = hh_in.xyz + muzzle_wind(drift, hh_clk_in.x, hh_clk_in.z, veh_clock);
	vec3 foot_out = hh_out.xyz + muzzle_wind(drift, hh_clk_out.x, hh_clk_out.z, veh_clock);

	float drop_in = max(hh_in.y - hh_clk_in.w, 0.0) + 2.5;
	float drop_out = max(hh_out.y - hh_clk_out.w, 0.0) + 2.5;
	v_pin = vec4(foot_in, drop_in);
	v_pout = vec4(foot_out, drop_out);
	bool gone_in = age_in < -0.1 || u_in > end_to;
	bool gone_out = !has_out || age_out < -0.1 || u_out > end_to;


	vec2 lo_in = vec2(1e9);
	vec2 hi_in = vec2(-1e9);
	vec2 lo_out = vec2(1e9);
	vec2 hi_out = vec2(-1e9);
	if (!gone_in) {
		lay(foot_in, hh_in.w, drop_in, take_in[ti], rect_in[ti], texelFetch(fbox_in, ivec2(e0, ti), 0), lo_in, hi_in);
		lay(foot_in, hh_in.w, drop_in, take_in[ti], rect_in[ti], texelFetch(fbox_in, ivec2(e1, ti), 0), lo_in, hi_in);
	}
	if (!gone_out) {
		lay(foot_out, hh_out.w, drop_out, take_out[ti], rect_out[ti], texelFetch(fbox_out, ivec2(x0, ti), 0), lo_out, hi_out);
		lay(foot_out, hh_out.w, drop_out, take_out[ti], rect_out[ti], texelFetch(fbox_out, ivec2(x1, ti), 0), lo_out, hi_out);
	}
	v_gin = vec4(lo_in - 1.0, hi_in + 1.0);
	v_gout = vec4(lo_out - 1.0, hi_out + 1.0);
	vec2 lo = min(lo_in, lo_out);
	vec2 hi = max(hi_in, hi_out);
	float y0 = min(hh_clk_in.w, has_out ? hh_clk_out.w : hh_clk_in.w) - 4.0;
	float y1 = max(hh_in.y, has_out ? hh_out.y : hh_in.y) + reach_up + 1.0;
	bool empty = !(hi.x > lo.x && hi.y > lo.y);
	if (!empty) {
		vec3 wp = vec3(mix(lo.x - 1.0, hi.x + 1.0, VERTEX.x + 0.5), mix(y0, y1, VERTEX.y + 0.5),
				mix(lo.y - 1.0, hi.y + 1.0, VERTEX.z + 0.5));
		POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
	}
	if (empty || (gone_in && gone_out) || kk <= 0.0 || canopy_sun.y < 0.05) {
		POSITION = vec4(4.0, 4.0, 0.5, 1.0);
	}
}

vec2 cell_uv(vec2 uv, vec2 cell, vec2 grid) {
	return (clamp(uv, vec2(0.004), vec2(0.996)) + cell) / grid;
}



float plume(vec3 w, vec4 foot, float size, vec4 ycs, vec4 rect, sampler2D sheet, vec2 grid, vec4 cells, float blend) {
	vec2 p = w.xz - foot.xz;
	float dy = w.y - foot.y;
	float reach;
	if (dy < 0.0) {

		p += canopy_sun.xz * (-dy / max(canopy_sun.y, 0.05));
		reach = 1.0 - smoothstep(foot.w * 0.7, foot.w, -dy);
	} else {
		reach = 1.0 - smoothstep(reach_up * 0.6, reach_up, dy);
	}

	p = vec2(p.x * turn_cs.x - p.y * turn_cs.y, p.x * turn_cs.y + p.y * turn_cs.x);
	p += axis * (max(dot(p, axis), 0.0) * (inv_stretch - 1.0));

	vec2 q = vec2(p.x * ycs.x - p.y * ycs.y, p.x * ycs.y + p.y * ycs.x) / max(size, 1e-3);
	vec2 uv = (q - rect.xy) / max(rect.zw - rect.xy, vec2(1e-3));
	if (reach <= 0.0 || uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		return 0.0;
	}
	float s = mix(texture(sheet, cell_uv(uv, cells.xy, grid)).r, texture(sheet, cell_uv(uv, cells.zw, grid)).r, blend);

	vec2 e = min(uv, 1.0 - uv);
	return s * smoothstep(0.0, 0.04, min(e.x, e.y)) * reach;
}

void fragment() {
	float d = texture(depth_tex, SCREEN_UV).x;
	vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	vec3 view = vp.xyz / vp.w;
	vec3 w = (INV_VIEW_MATRIX * vec4(view, 1.0)).xyz;

	vec3 cr = cross(dFdx(view), dFdy(view));
	float cl = length(cr);
	vec3 n = cl > 1e-10 ? cr / cl : vec3(0.0, 0.0, 1.0);
	int ti = clamp(int(hh_misc.x + 0.5), 0, 3);

	bool on_in = v_blend.z > 0.0 && w.x >= v_gin.x && w.x <= v_gin.z && w.z >= v_gin.y && w.z <= v_gin.w;
	bool on_out = v_blend.w > 0.0 && w.x >= v_gout.x && w.x <= v_gout.z && w.z >= v_gout.y && w.z <= v_gout.w;
	if (!on_in && !on_out) {
		discard;
	}
	float s_in = on_in ? plume(w, v_pin, hh_in.w, take_in[ti], rect_in[ti], sheet_in, grid_in, v_cin,
			v_blend.x) * v_blend.z : 0.0;
	float s_out = on_out ? plume(w, v_pout, hh_out.w, take_out[ti], rect_out[ti], sheet_out, grid_out, v_cout,
			v_blend.y) * v_blend.w : 0.0;

	float k = (1.0 - (1.0 - clamp(s_in, 0.0, 1.0)) * (1.0 - clamp(s_out, 0.0, 1.0))) * v_k;

	if (!(k >= 0.008)) {
		discard;
	}
	ALBEDO = vec3(k);
	EMISSION = vec3(1.0);
	METALLIC = 0.0;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;

	LIGHT_VERTEX = view;
	NORMAL = dot(n, view) > 0.0 ? -n : n;
}

void light() {


	vec3 sv = normalize((VIEW_MATRIX * vec4(canopy_sun, 0.0)).xyz);
	if (LIGHT_IS_DIRECTIONAL && dot(LIGHT, sv) > 0.999) {
		float nl = max(dot(NORMAL, LIGHT), 0.0);
		vec3 rho = shade / max(vec3(1.0) - shade, vec3(1e-3));
		vec3 share = nl / max(nl + rho * max(canopy_sun.y, 0.05), vec3(1e-4));
		DIFFUSE_LIGHT -= share * ATTENUATION;
	}
}
