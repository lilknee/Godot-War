shader_type spatial;






































render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/snow.gdshaderinc"


uniform vec3 earth_tint : source_color = vec3(0.62, 0.52, 0.38);

group_uniforms hesco;
uniform vec3 wire_colour : source_color = vec3(0.60, 0.60, 0.56);
uniform float wire_per_metre = 13.0;
uniform float wire_width : hint_range(0.0, 0.3) = 0.032;
uniform float wire_strength : hint_range(0.0, 1.0) = 0.62;

uniform float joint_width = 0.04;
uniform float joint_dark : hint_range(0.0, 1.0) = 0.55;
uniform float liner_grain_metres = 0.045;
uniform float liner_relief : hint_range(0.0, 3.0) = 0.7;
uniform float stain : hint_range(0.0, 1.0) = 0.3;
uniform float mud_height = 0.55;
uniform float mud : hint_range(0.0, 1.0) = 0.45;
uniform vec3 mud_colour : source_color = vec3(0.34, 0.28, 0.21);

group_uniforms bags;
uniform float bag_grain_metres = 0.03;
uniform float bag_relief : hint_range(0.0, 3.0) = 0.6;
uniform float neck_dark : hint_range(0.0, 1.0) = 0.3;

uniform float weave_poly = 0.0034;
uniform float weave_jute = 0.0062;
uniform float weave_strength : hint_range(0.0, 1.0) = 0.16;


uniform float bag_dent : hint_range(0.0, 0.1) = 0.034;
uniform float crease : hint_range(0.0, 1.0) = 0.45;
uniform float bleach : hint_range(0.0, 0.6) = 0.2;
uniform vec3 print_colour : source_color = vec3(0.24, 0.33, 0.52);

group_uniforms shade;

uniform float under_dark : hint_range(0.0, 1.0) = 0.38;

group_uniforms lying;
uniform vec3 catch_colour : source_color = vec3(0.90, 0.92, 0.96);
uniform float catch_face : hint_range(0.0, 1.0) = 0.46;
uniform float catch_amount : hint_range(0.0, 1.0) = 0.0;

uniform float lump_relief : hint_range(0.0, 0.6) = 0.22;
group_uniforms;

varying vec3 w_pos;
varying vec3 w_nrm;
varying vec4 v_tint;
varying vec4 v_custom;
varying vec3 v_local;
varying vec2 v_face;
varying vec2 v_part;
varying float v_len;
varying vec2 v_bag;


void vertex() {
	v_custom = INSTANCE_CUSTOM;
	v_tint = COLOR;
	v_local = VERTEX;
	v_part = UV2;
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	float sz = length(MODEL_MATRIX[2].xyz);


	v_len = UV2.y > 0.5 ? sz : sx;
	v_face = vec2(UV.x * v_len, UV.y * sy);



	v_bag = vec2(sx, 1.85 * (sy + sz));
	if (INSTANCE_CUSTOM.g > 0.25 && INSTANCE_CUSTOM.g < 0.56) {
		float dn = fbm2(VERTEX.xz * 3.1 + vec2(VERTEX.y * 2.3 + INSTANCE_CUSTOM.r * 23.0));
		VERTEX += NORMAL * dn * bag_dent * smoothstep(-0.36, -0.1, VERTEX.y);
	}
	if (INSTANCE_CUSTOM.g > 0.56) {



		vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float nz = fbm2(wp.xz * 3.7 + vec2(INSTANCE_CUSTOM.r * 13.0));
		VERTEX += NORMAL * nz * lump_relief * smoothstep(-0.1, 0.4, VERTEX.y);
	}
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;


	mat3 m = mat3(MODEL_MATRIX);
	w_nrm = normalize(inverse(transpose(m)) * NORMAL);
}


float grain_at(vec2 uv, float metres, out vec2 slope) {
	float inv = 1.0 / max(metres, 0.004);
	float e = metres * 0.5;
	float g0 = fbm2(uv * inv);
	slope = vec2(fbm2((uv + vec2(e, 0.0)) * inv) - g0,
		fbm2((uv + vec2(0.0, e)) * inv) - g0) / max(e, 0.001);
	return g0;
}


void fragment() {
	vec3 wn = normalize(w_nrm);


	float px = length(fwidth(w_pos));
	vec2 grid = v_face * wire_per_metre;
	vec2 grid_w = fwidth(grid);
	vec3 an = abs(wn);
	vec2 uv;
	vec3 ax;
	vec3 ay;
	if (an.y >= an.x && an.y >= an.z) {
		uv = w_pos.xz;
		ax = vec3(1.0, 0.0, 0.0);
		ay = vec3(0.0, 0.0, 1.0);
	} else if (an.x >= an.z) {
		uv = w_pos.zy;
		ax = vec3(0.0, 0.0, 1.0);
		ay = vec3(0.0, 1.0, 0.0);
	} else {
		uv = w_pos.xy;
		ax = vec3(1.0, 0.0, 0.0);
		ay = vec3(0.0, 1.0, 0.0);
	}
	float seed = v_custom.r * 37.0;
	float kind = v_custom.g;
	vec3 col;
	vec3 n = wn;
	float rough = 0.92;
	float catch_ok = v_tint.a;

	if (kind > 0.75) {

		vec2 gs;
		float g = grain_at(uv + seed, 0.09, gs);
		n = normalize(wn - (ax * gs.x + ay * gs.y) * 0.018);
		col = catch_colour * (0.975 + g * 0.025);
		col = snow_albedo(col, 1.0, clamp(n.y, 0.0, 1.0), w_pos);

		col *= mix(vec3(0.78, 0.85, 0.99), vec3(1.0), smoothstep(-0.35, 0.75, n.y));
		rough = mix(0.9, snow_gloss, snow_amount);
		catch_ok = 0.0;
	} else if (kind > 0.56) {

		vec2 gs;
		float g = grain_at(uv + seed, 0.05, gs);
		n = normalize(wn - (ax * gs.x + ay * gs.y) * 0.05);
		col = earth_tint * mix(0.92, 1.12, g * 0.5 + 0.5);
		rough = 0.98;
		catch_ok = 0.4;
	} else if (kind > 0.25) {

		float fabric = v_custom.b;
		bool jute = fabric > 0.25 && fabric < 0.75;
		vec2 bm = vec2(UV.x * v_bag.x, UV.y * v_bag.y);


		vec2 wv = bm / (jute ? weave_jute : weave_poly);
		vec2 ww = fwidth(wv);
		float vis = 1.0 - smoothstep(0.3, 0.75, max(ww.x, ww.y));
		float over = mod(floor(wv.x) + floor(wv.y), 2.0);
		vec2 fw = abs(fract(wv) - 0.5) * 2.0;
		float thread = mix(1.0 - fw.y, 1.0 - fw.x, over);
		float weave = (thread - 0.5) * vis * (jute ? 1.6 : 1.0);

		vec2 gs;
		float g = grain_at(uv + seed, jute ? 0.012 : bag_grain_metres, gs);


		float neck = smoothstep(0.72, 0.98, UV.x);
		float sewn = 1.0 - smoothstep(0.0, 0.07, UV.x);
		float cr = fbm2(vec2(UV.y * mix(7.0, 22.0, neck) + seed, UV.x * 2.6 - seed));
		float crd = fbm2(vec2(UV.y * mix(7.0, 22.0, neck) + seed + 0.02, UV.x * 2.6 - seed));
		float crease_k = crease * mix(0.35, 1.0, max(neck, sewn * 0.6));
		vec2 bs;
		float b = grain_at(uv * 0.8 + seed * 1.7, 0.16, bs);
		n = normalize(wn - (ax * gs.x + ay * gs.y) * bag_relief * bag_grain_metres * (0.4 + 0.6 * vis)
			- (ax * bs.x + ay * bs.y) * 0.04
			+ cross(wn, ay) * (crd - cr) * 18.0 * crease_k * 0.02);
		col = v_tint.rgb * mix(0.9, 1.06, b * 0.5 + 0.5) * (1.0 + weave * weave_strength + g * 0.05);
		col *= 1.0 - 0.18 * crease_k * smoothstep(0.1, 0.5, cr);

		col *= 1.0 - neck_dark * neck * (0.55 + 0.45 * sin(UV.y * 75.0 + seed));

		float seam = 1.0 - smoothstep(0.012, 0.03, abs(UV.x - 0.03));
		float stitch = step(0.45, fract(bm.y / 0.011));
		col *= 1.0 - 0.32 * seam * (0.5 + 0.5 * stitch * vis);

		if (fabric > 0.75) {
			float band = smoothstep(0.30, 0.33, UV.x) * (1.0 - smoothstep(0.58, 0.61, UV.x))
				* step(0.15, UV.y) * (1.0 - step(0.55, UV.y));
			vec2 lc = floor(vec2(bm.x * 38.0, bm.y * 16.0));
			float letters = step(0.45, hash12(lc + seed)) * step(0.36, UV.x) * (1.0 - step(0.54, UV.x));
			col = mix(col, print_colour, (band * 0.22 + letters * 0.45) * (0.6 + 0.4 * b));
		}

		if (v_custom.a > 0.5) {
			float hole = fbm2(bm * 9.0 + vec2(seed * 2.3)) * 0.5 + 0.5;
			float side = smoothstep(0.08, 0.0, abs(UV.y - 0.62)) * smoothstep(0.25, 0.35, UV.x)
				* (1.0 - smoothstep(0.62, 0.72, UV.x));
			float cut = smoothstep(0.55, 0.6, hole) * side;
			col = mix(col, earth_tint * 0.55, cut);
			col *= 1.0 - 0.3 * (smoothstep(0.45, 0.55, hole) - cut) * side;

			float run = smoothstep(0.1, 0.0, abs(UV.y - 0.66 - 0.04 * sin(UV.x * 40.0)))
				* smoothstep(0.3, 0.4, UV.x) * (1.0 - smoothstep(0.6, 0.7, UV.x));
			col = mix(col, earth_tint * 1.05, run * 0.5);
		}

		float sun = smoothstep(0.35, 0.9, n.y);
		float lum = dot(col, vec3(0.3, 0.59, 0.11));
		col = mix(col, vec3(lum) * 1.12 + vec3(0.02), bleach * sun);

		col *= mix(0.78, 1.0, smoothstep(-0.45, 0.15, v_local.y));
		float foot = 1.0 - smoothstep(0.0, 0.42, w_pos.y + 0.1 * fbm2(uv * 3.0 + seed));
		col = mix(col, mud_colour * 0.95, foot * mud * 0.7);
		rough = jute ? 0.98 : mix(0.88, 0.95, vis);
	} else if (v_part.x > 0.5) {

		vec2 gs;
		float g = grain_at(uv + seed, 0.12, gs);
		n = normalize(wn - (ax * gs.x + ay * gs.y) * 0.06);

		col = earth_tint * 0.86 * mix(0.8, 1.04, g * 0.5 + 0.5);
		float pebble = step(0.975, hash12(floor(uv * 14.0) + seed));
		col = mix(col, earth_tint * 1.15, pebble * 0.35);
		rough = 0.97;
	} else {

		float fine = 1.0 - smoothstep(liner_grain_metres * 0.35, liner_grain_metres * 1.3, px);
		vec2 gs;
		float g = grain_at(uv + seed, liner_grain_metres, gs);
		n = normalize(wn - (ax * gs.x + ay * gs.y) * liner_relief * liner_grain_metres * fine);
		col = v_tint.rgb * (1.0 + g * 0.08 * fine);

		float streak = fbm2(vec2(v_face.x * 6.5 + seed, v_face.y * 0.8)) * 0.5 + 0.5;
		col *= 1.0 - stain * smoothstep(0.55, 0.85, streak) * smoothstep(0.05, 0.95, UV.y);

		float foot = 1.0 - smoothstep(0.0, mud_height, w_pos.y + 0.12 * fbm2(uv * 3.0 + seed));
		col = mix(col, mud_colour * (0.9 + g * 0.1), foot * mud);

		float wear = v_custom.b;
		if (wear > 0.0) {
			float hole = fbm2(v_face * 2.1 + vec2(seed * 3.1)) * 0.5 + 0.5;
			float at = 1.0 - wear * 0.32;
			float mid = step(0.18, UV.y) * (1.0 - step(0.86, UV.y));
			float cut = smoothstep(at, at + 0.025, hole) * mid;
			float fray = (smoothstep(at - 0.05, at, hole) - cut) * mid;
			col = mix(col, earth_tint * 0.62, cut);
			col *= 1.0 - 0.35 * fray;
		}


		vec2 d = 0.5 - abs(fract(grid) - 0.5);
		float wire = max(1.0 - smoothstep(wire_width, wire_width + grid_w.x * 1.2, d.x),
			1.0 - smoothstep(wire_width, wire_width + grid_w.y * 1.2, d.y));
		float vis = 1.0 - smoothstep(0.16, 0.38, max(grid_w.x, grid_w.y));

		vec2 ds = 0.5 - abs(fract(grid + vec2(0.0, 0.09)) - 0.5);
		float shade = 1.0 - smoothstep(wire_width, wire_width + grid_w.y * 1.5, ds.y);
		col *= 1.0 - 0.18 * shade * vis;
		col = mix(col, wire_colour, wire * vis * wire_strength);
		col = mix(col, mix(col, wire_colour, 0.07), 1.0 - vis);

		float edge = min(v_face.x, v_len - v_face.x);
		col *= mix(1.0 - joint_dark, 1.0, smoothstep(joint_width * 0.4, joint_width * 1.5, edge));
		rough = 0.93;
	}


	col *= mix(1.0, 1.0 - under_dark, clamp(-n.y * 1.4, 0.0, 1.0));


	float up = clamp(n.y, 0.0, 1.0);
	float lie = smoothstep(1.0 - catch_face - 0.22, 1.0 - catch_face * 0.25, up);
	float patch = smoothstep(0.3, 0.62, fbm2(w_pos.xz / 0.16 + seed) * 0.5 + 0.5);
	float l = clamp(catch_amount * lie * patch * catch_ok, 0.0, 1.0);
	col = mix(col, snow_albedo(catch_colour, 1.0, up, w_pos), l);
	rough = mix(rough, mix(0.95, snow_gloss, snow_amount), l);

	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.04, 1.0);
	METALLIC = 0.0;
	SPECULAR = 0.4;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
