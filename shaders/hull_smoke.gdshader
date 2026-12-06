shader_type spatial;












































render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never,
		shadows_disabled, skip_vertex_transform;

global uniform float veh_clock;

global uniform float night_k;

#include "res://shaders/style_regrade.gdshaderinc"

uniform sampler2D sheet : source_color, filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec2 grid = vec2(15.0, 10.0);
uniform float frames = 150.0;


uniform float deck = 0.0848;
uniform float bury = 0.04;

uniform vec3 anchor = vec3(0.0);



uniform vec4 kinds[6];


uniform vec4 kinds_b[6];





uniform vec4 kinds_c[6];


uniform vec2 puff_win = vec2(0.2, 0.6);

uniform float cell_aspect = 0.42969;

uniform vec3 lean = vec3(0.0);

uniform float bend : hint_range(0.0, 2.0) = 0.9;

uniform vec3 wind = vec3(0.0);

uniform float drag_tau : hint_range(0.05, 3.0) = 0.55;
uniform float fire_energy : hint_range(0.0, 4.0) = 1.7;
uniform float fire_lo : hint_range(0.0, 1.0) = 0.14;
uniform float fire_hi : hint_range(0.0, 1.0) = 0.40;
uniform float soft_dist : hint_range(0.0, 4.0) = 0.7;

uniform float aa_from : hint_range(1.0, 8.0) = 2.0;



uniform float pm_srgb : hint_range(0.0, 1.0) = 0.0;

varying flat vec4 v_cells;
varying flat float v_blend;
varying flat float v_alpha;
varying flat float v_heat;
varying flat float v_value;
varying flat float v_mirror;
varying flat float v_puff;
varying flat float v_seed;
varying flat vec4 v_win;
varying float v_view_z;

float hsh(float n) {
	return fract(sin(n * 12.9898 + 4.1414) * 43758.5453);
}

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	float age = veh_clock - c.x;
	int k = clamp(int(floor(c.w)), 0, 5);
	float opacity = fract(c.w) * 2.0;
	vec4 K = kinds[k];
	vec4 KB = kinds_b[k];
	vec4 KC = kinds_c[k];
	vec3 at = MODEL_MATRIX[3].xyz - anchor;
	vec3 bx = MODEL_MATRIX[0].xyz;
	vec3 by = MODEL_MATRIX[1].xyz;
	vec3 bz = MODEL_MATRIX[2].xyz;
	bool puff = k <= 2;
	v_puff = puff ? 1.0 : 0.0;
	float start = floor(c.z);
	float seed = puff ? bz.y : by.z;
	v_seed = seed;
	v_heat = K.w;
	v_value = KB.w;
	v_mirror = step(0.5, hsh(seed * 31.0 + start));
	vec3 world;
	float f;
	if (puff) {
		float life = max(by.z, 0.1);
		float t = clamp(age / life, 0.0, 1.0);


		vec3 thrown = bx * drag_tau * (1.0 - exp(-max(age, 0.0) / drag_tau));
		float rise = bz.z * (1.6 * (1.0 - exp(-max(age, 0.0) / 1.6)) + 0.35 * max(age, 0.0));
		vec3 centre = at + thrown + vec3(0.0, rise, 0.0) + wind * max(age, 0.0);

		float size = mix(by.x, by.y, 1.0 - (1.0 - t) * (1.0 - t));



		float wide = puff_win.y / max(KC.y, 0.05) * cell_aspect;
		float ang = (seed - 0.5) * 0.3 + sin(age * 0.6 + seed * 6.28) * 0.06;
		vec3 up = vec3(0.0, 1.0, 0.0);
		vec3 cr = cross(up, INV_VIEW_MATRIX[2].xyz);
		cr = length(cr) > 1e-3 ? normalize(cr) : INV_VIEW_MATRIX[0].xyz;
		vec2 q = VERTEX.xy * vec2(size * wide, size);
		vec2 qr = vec2(q.x * cos(ang) - q.y * sin(ang), q.x * sin(ang) + q.y * cos(ang));
		world = centre + cr * qr.x + up * qr.y;

		f = start + max(age, 0.0) * K.y;
		float fin = smoothstep(0.0, max(KB.y, 0.01), age);
		float fout = 1.0 - smoothstep(1.0 - KC.z, 1.0, t);
		float gone = 1.0 - smoothstep(c.y - max(KB.z, 0.01), c.y, veh_clock);
		v_alpha = fin * fout * gone * opacity;

		v_win = vec4(puff_win.x, clamp(bz.x, 0.0, 1.0 - KC.y), puff_win.y, KC.y);
		if (age > life) {
			v_alpha = 0.0;
		}
	} else {
		float phase = fract(c.z);
		float rate = K.y * mix(0.86, 1.14, hsh(seed * 13.0));
		float pass_s = max(K.x / max(rate, 0.01), 0.05);
		float u = fract(max(age, 0.0) / pass_s + phase);
		float walk = K.z * clamp(age / max(KB.x, 0.01), 0.0, 1.0);
		f = start + walk + u * K.x;
		float w = sin(PI * u);
		float fin = smoothstep(0.0, max(KB.y, 0.01), age);
		float fout = 1.0 - smoothstep(c.y - max(KB.z, 0.01), c.y, veh_clock);
		v_alpha = w * w * fin * fout * opacity;

		if (k == 5) {
			v_alpha *= 1.0 - 0.6 * clamp(age / max(KB.x, 0.01), 0.0, 1.0);
		}

		float crop = clamp(KC.x, 0.05, 1.0);
		v_win = vec4(0.0, 1.0 - crop, 1.0, crop);
		vec3 up = vec3(0.0, 1.0, 0.0);
		vec3 r = cross(up, INV_VIEW_MATRIX[2].xyz);
		if (length(r) < 1e-3) {
			r = cross(up, INV_VIEW_MATRIX[1].xyz);
		}
		r = normalize(r);
		float sx2 = by.x;
		float sy = by.y * crop;


		float dk = deck / crop;
		float y = (VERTEX.y + 0.5 - dk - bury - KC.w / crop) * sy;
		float hy = max(y, 0.0);
		vec3 drift = lean * hy * (1.0 + bend * hy / max(by.y, 0.1));
		world = at + r * (VERTEX.x * sx2) + up * y + drift;
	}
	f = clamp(f, 0.0, frames - 1.001);
	float i0 = floor(f);
	float i1 = min(i0 + 1.0, frames - 1.0);
	v_blend = f - i0;
	v_cells = vec4(mod(i0, grid.x), floor(i0 / grid.x), mod(i1, grid.x), floor(i1 / grid.x));
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_view_z = VERTEX.z;
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	if (v_alpha <= 0.0005 || age < 0.0) {
		POSITION = vec4(4.0, 4.0, 0.5, 1.0);
	}
}

vec4 cell(vec2 cl, vec2 uv) {
	return texture(sheet, (cl + clamp(uv, 0.002, 0.998)) / grid);
}

vec4 frame_at(vec2 cl, vec2 uv, vec2 ox, vec2 oy, bool aa) {
	if (!aa) {
		return cell(cl, uv);
	}
	return (cell(cl, uv + ox + oy) + cell(cl, uv - ox + oy)
		+ cell(cl, uv + ox - oy) + cell(cl, uv - ox - oy)) * 0.25;
}

vec3 pm_srgb_encode(vec3 c) {
	c = clamp(c, 0.0, 1.0);
	return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
}

vec3 pm_srgb_decode(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(i + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(i + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 q = UV;
	if (v_mirror > 0.5) {
		q.x = 1.0 - q.x;
	}

	vec2 uv = vec2(v_win.x + q.x * v_win.z, v_win.y + q.y * v_win.w);
	vec2 px = uv * vec2(textureSize(sheet, 0)) / grid;
	float squeeze = max(length(dFdx(px)), length(dFdy(px)));
	bool aa = squeeze > aa_from;
	vec2 ox = dFdx(uv) * 0.25;
	vec2 oy = dFdy(uv) * 0.25;
	vec4 tex = mix(frame_at(v_cells.xy, uv, ox, oy, aa), frame_at(v_cells.zw, uv, ox, oy, aa), v_blend);
	if (pm_srgb > 0.0) {
		vec3 straight = pm_srgb_decode(clamp(pm_srgb_encode(tex.rgb) / max(tex.a, 1e-4), 0.0, 1.0));
		tex.rgb = mix(tex.rgb, straight * tex.a, pm_srgb);
	}





	float mask = 1.0;
	if (v_puff > 0.5) {
		float tear = vn(vec2(UV.x * 5.0 + v_seed * 41.0, v_seed * 17.0)) - 0.5;
		float top = smoothstep(0.0, 0.38 + 0.12 * tear, UV.y);
		float foot = 1.0 - smoothstep(0.58 + 0.12 * tear, 1.0, UV.y);
		float sides = smoothstep(0.0, 0.16, UV.x) * (1.0 - smoothstep(0.84, 1.0, UV.x));
		mask = top * foot * sides;
	}



	float lum = max(max(tex.r, tex.g), tex.b);
	float mn = min(min(tex.r, tex.g), tex.b);
	float sat = (lum - mn) / max(lum, 1e-4);
	float fire = smoothstep(fire_lo, fire_hi, sat * lum);


	float grey = dot(style_regrade(tex.rgb, tex.a, regrade), vec3(0.299, 0.587, 0.114));
	vec3 smoke = vec3(min(grey * v_value, tex.a));
	float lit = fire * v_heat;
	vec3 col = tex.rgb * (lit * fire_energy) + smoke * (1.0 - fire) * night_k;

	float al = tex.a * (1.0 - fire * (1.0 - v_heat)) * mix(1.0, 0.7, lit);

	float dz = texture(depth_tex, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, dz, 1.0);
	view.xyz /= view.w;
	float soft = smoothstep(0.0, 1.0, clamp((v_view_z - view.z) / max(soft_dist, 1e-3), 0.0, 1.0));

	float kk = v_alpha * soft * mask;
	ALBEDO = col * kk;
	ALPHA = clamp(al * kk, 0.0, 1.0);
}
