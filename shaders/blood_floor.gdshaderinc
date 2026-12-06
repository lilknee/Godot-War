


















#ifndef BLOOD_FLOOR_INC
#define BLOOD_FLOOR_INC




varying flat float f_px;
#define fwidth(of_what) (f_px)
#include "res://shaders/blood_ground.gdshaderinc"
#undef fwidth

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;

uniform sampler2D floor_cuts : hint_default_black, filter_nearest, repeat_disable;

varying flat vec3 f_c;
varying flat vec3 f_nv;
varying flat vec2 f_cell;
varying flat float f_hd;

void vertex() {
	vec3 u = MODEL_MATRIX[0].xyz;
	vec3 v = MODEL_MATRIX[1].xyz;
	vec3 n = normalize(MODEL_MATRIX[2].xyz);
	vec3 c = MODEL_MATRIX[3].xyz;
	f_c = c;
	f_hd = COLOR.g;
	f_cell = floor(c.xz + blood_half);
	f_nv = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	float far = abs(PROJECTION_MATRIX[2][3]) < 1e-6 ? 1.0 : max(-(VIEW_MATRIX * vec4(c, 1.0)).z, 0.1);

	f_px = 3.0 * far / max(abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y, 1e-6);



	float more = 0.012 + 1.5 * f_px;
	vec3 at = c + u * VERTEX.x + v * VERTEX.y + (normalize(u) * sign(VERTEX.x) + normalize(v) * sign(VERTEX.y)) * more;
	VERTEX = (VIEW_MATRIX * vec4(at + n * (VERTEX.z * 2.0 * f_hd), 1.0)).xyz;
	NORMAL = f_nv;
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	if (COLOR.r < -0.5) {
		POSITION = vec4(4.0, 4.0, 0.5, 1.0);
	}
}


bool floor_blood(vec2 scr, vec3 at, mat4 ip, mat4 iv, out vec3 p, out float cov, out float thick, out float wet, out float halo, out vec2 tilt,
		out float tone) {
	float d = textureLod(depth_tex, scr, 0.0).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	d = d * 2.0 - 1.0;
#endif
	if (abs(ip[2][3]) < 1e-6) {
		p = vec3(at.xy, ip[2][2] * d + ip[3][2]);
	} else {
		vec4 vp = ip * vec4(scr * 2.0 - 1.0, d, 1.0);
		p = vp.xyz / vp.w;
	}
	cov = 0.0;
	thick = 0.0;
	wet = 0.0;
	halo = 0.0;
	tilt = vec2(0.0);
	tone = 0.0;
	vec3 gn = cross(dFdx(p), dFdy(p));
	gn /= max(length(gn), 1e-12);
	vec3 wp = (iv * vec4(p, 1.0)).xyz;
	float z = abs(wp.y - f_c.y) / max(f_hd, 1e-3);

	float here = (1.0 - smoothstep(0.75, 1.0, z)) * smoothstep(0.10, 0.30, abs(dot(gn, f_nv)));
	if (here <= 0.002 || blood_on < 0.5) {
		return false;
	}
	vec2 w = wp.xz + blood_half;
	vec2 gc = floor(w);
	if (gc.x != f_cell.x || gc.y != f_cell.y) {
		return false;
	}
	vec2 tc = w / blood_tile;
	float blk = texelFetch(blood_page, ivec2(tc), 0).r * 255.0;
	if (blk < 0.5) {
		return false;
	}
	int b = int(blk + 0.5) - 1;
	ivec2 ci = clamp(ivec2(fract(tc) * float(BLOOD_CELLS)), ivec2(0), ivec2(BLOOD_CELLS - 1));
	vec4 ids = texelFetch(blood_cells, ivec3(ci.x * 2, ci.y, b), 0);
	vec4 ids2 = texelFetch(blood_cells, ivec3(ci.x * 2 + 1, ci.y, b), 0);
	for (int k = 0; k < 8; k++) {
		float id = k < 4 ? ids[k] : ids2[k - 4];
		if (id < 0.5) {
			continue;
		}
		int idx = int(id + 0.5) - 1;
		vec4 r = texelFetch(floor_cuts, ivec2(idx - (idx / BLOOD_ROWS) * BLOOD_ROWS, idx / BLOOD_ROWS), 0);
		float m = smoothstep(-0.005, 0.012, min(min(wp.x - r.x, wp.z - r.y), min(r.z - wp.x, r.w - wp.z)));
		if (m <= 0.0) {
			continue;
		}
		float c1 = 0.0;
		float t1 = 0.0;
		float w1 = 0.0;
		float h1 = 0.0;
		float o1 = 0.0;
		vec2 l1 = vec2(0.0);
		blood_prim(idx, wp, c1, t1, w1, h1, l1, o1);
		cov = max(cov, c1 * m);
		thick = max(thick, t1 * m);
		wet = max(wet, w1 * m);
		halo = max(halo, h1 * m);
		tone = max(tone, o1 * m);
		tilt += l1 * m;
	}
	cov *= here;
	halo *= here;
	return cov + halo >= 0.002;
}

#endif
