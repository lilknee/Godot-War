shader_type spatial;




























render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley,
	specular_schlick_ggx;










uniform vec3 shallow_tint : source_color = vec3(0.362, 0.905, 0.870);
uniform vec3 mid_tint : source_color = vec3(0.045, 0.735, 0.706);
uniform vec3 deep_tint : source_color = vec3(0.006, 0.132, 0.286);





uniform vec3 absorb = vec3(0.85, 0.24, 0.07);



uniform float clarity = 1.25;


uniform float film : hint_range(0.0, 0.6) = 0.342;



uniform float band_shallow = 0.893;
uniform float band_deep = 0.673;









uniform float mottle : hint_range(0.0, 1.0) = 0.407;
uniform float mottle_scale = 49.5;
uniform float mottle_drift = 0.71;








uniform float rough_base : hint_range(0.0, 1.0) = 0.269;








uniform vec3 sun_dir = vec3(0.62, 0.62, 0.48);
uniform vec3 sun_col : source_color = vec3(1.0, 0.96, 0.88);
uniform float sheen : hint_range(0.0, 4.0) = 1.287;
uniform float sheen_tight : hint_range(2.0, 400.0) = 238.0;
uniform float glint : hint_range(0.0, 8.0) = 3.76;
uniform vec3 sky_col : source_color = vec3(0.20, 0.26, 0.31);




uniform vec3 shade_left = vec3(1.0);
uniform float sky_amount : hint_range(0.0, 1.0) = 0.547;

















































uniform float sea_height : hint_range(0.0, 2.0) = 0.324;
uniform float sea_choppy : hint_range(0.0, 10.0) = 1.48;
uniform float sea_speed : hint_range(0.0, 5.0) = 1.4;
uniform float sea_freq : hint_range(0.0, 1.0) = 0.318;

















uniform float sea_warp_f : hint_range(0.05, 2.0) = 0.309;





uniform float sea_warp_a : hint_range(0.0, 2.0) = 1.507;



uniform int iter_geometry = 3;
uniform int iter_fragment : hint_range(1, 6) = 4;
const mat2 octave_m = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6));










uniform float normal_epsilon : hint_range(0.001, 1.0) = 0.228;
uniform float normal_lod : hint_range(0.0, 8.0) = 1.35;















uniform float chop : hint_range(0.0, 8.0) = 2.99;















uniform float wave_shade : hint_range(0.0, 3.0) = 0.986;















uniform float spark_size = 0.0;
uniform float spark_share : hint_range(0.0, 1.0) = 0.234;
uniform float spark_sharp : hint_range(8.0, 2000.0) = 370.0;
uniform float spark_rate = 2.57;
uniform float detail : hint_range(0.0, 1.0) = 1.0;

uniform float flow_speed = 0.466;
























uniform vec3 foam_color : source_color = vec3(0.985, 0.995, 0.995);
uniform vec3 foam_edge_color : source_color = vec3(0.128, 0.300, 0.352);
uniform float foam_depth_start : hint_range(0.0, 5.0) = 0.30;
uniform float foam_depth_end : hint_range(0.0, 5.0) = 0.04;
uniform float foam_noise_scale : hint_range(0.0, 10.0) = 1.13;
uniform float foam_noise_speed : hint_range(0.0, 2.0) = 0.487;
uniform float foam_cutoff : hint_range(0.0, 1.0) = 0.955;
uniform float foam_crest_threshold : hint_range(0.0, 1.0) = 0.371;
uniform float foam_crest_amount : hint_range(0.0, 10.0) = 0.96;
uniform vec2 foam_edge_offset = vec2(0.16, 0.16);
uniform float voronoi_scale : hint_range(0.0, 50.0) = 6.0;
uniform float voronoi_strength : hint_range(0.0, 8.0) = 0.77;


uniform float shore_wander = 2.6;
uniform float shore_wander_fine = 0.85;












uniform float caustics : hint_range(0.0, 3.0) = 0.721;
uniform float caustics_scale = 0.609;
uniform float caustics_speed : hint_range(0.0, 1.0) = 0.54;
uniform float caustics_fade : hint_range(0.0, 2.0) = 0.886;
uniform float caustics_sharp : hint_range(1.0, 24.0) = 2.69;

uniform sampler2D water_dep : hint_default_black, filter_linear;
uniform float water_half = 130.0;
uniform float water_range = 6.0;

uniform float body_gain : hint_range(0.0, 2.0) = 1.134;
uniform float debug = 0.0;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
































#ifndef WATER_FLAT
uniform sampler2D scene_col : hint_screen_texture, repeat_disable, filter_linear_mipmap;
#endif






uniform float sun_share : hint_range(0.0, 1.0) = 0.488;
uniform float refl_on : hint_range(0.0, 1.0) = 1.0;
uniform float refl_amount : hint_range(0.0, 2.0) = 0.397;
uniform float refl_fresnel : hint_range(0.0, 1.0) = 0.0;


uniform float refl_dist : hint_range(1.0, 160.0) = 80.0;
uniform int refl_steps : hint_range(8, 200) = 100;


uniform float refl_thick : hint_range(0.02, 8.0) = 0.2;

uniform float refl_wobble : hint_range(0.0, 1.0) = 0.547;
uniform float refl_dark : hint_range(0.0, 1.0) = 0.488;




uniform float refl_under : hint_range(0.0, 1.0) = 0.433;



uniform float refl_under_fall : hint_range(0.0, 2.0) = 0.35;

uniform float refl_tall : hint_range(1.0, 60.0) = 30.0;











uniform float refl_mirror : hint_range(0.0, 1.0) = 1.0;

uniform float refl_tint : hint_range(0.0, 1.0) = 0.0;


uniform float refl_smear : hint_range(0.0, 0.03) = 0.0;


uniform float refl_broken : hint_range(0.0, 1.0) = 0.0;








uniform float refl_px : hint_range(0.5, 8.0) = 2.0;
uniform float refl_px_grow : hint_range(1.0, 1.4) = 1.12;
uniform float refl_px_max : hint_range(2.0, 96.0) = 48.0;
uniform float refl_fine_px : hint_range(0.25, 4.0) = 1.0;



uniform float refl_jitter : hint_range(0.0, 1.0) = 1.0;



uniform float refl_thin : hint_range(0.0, 4.0) = 0.5;






uniform float refl_skip : hint_range(0.0, 1.0) = 1.0;
uniform float refl_skip_rise : hint_range(0.0, 30.0) = 6.0;
uniform float refl_skip_grow : hint_range(0.0, 1.0) = 1.0;


uniform vec4 live_span_a[8];
uniform vec4 live_span_b[8];
uniform int live_spans = 0;
uniform float refl_span_pad = 7.0;






uniform int refl_octaves : hint_range(1, 4) = 2;



uniform float white_amount : hint_range(0.0, 2.0) = 1.3;


uniform vec2 white_scale = vec2(1.7, 0.95);
uniform float white_len : hint_range(0.1, 4.0) = 0.80;
uniform float white_width : hint_range(0.02, 0.6) = 0.10;
uniform float white_speed : hint_range(0.0, 6.0) = 1.6;
uniform float white_cut : hint_range(0.0, 1.0) = 0.80;
uniform float white_zone : hint_range(0.0, 1.0) = 0.55;
uniform float white_zone_scale = 0.022;
uniform float white_shallow : hint_range(0.0, 3.0) = 0.95;
uniform float white_flow_stretch : hint_range(0.2, 1.5) = 0.62;

uniform float contact_depth : hint_range(0.0, 1.5) = 0.30;
uniform float contact_foam : hint_range(0.0, 2.0) = 0.95;














#ifdef WATER_TEX
uniform sampler2D wave_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D detail_tex : filter_linear_mipmap, repeat_enable;


uniform vec2 wave_tile = vec2(21.0, 34.0);
uniform vec2 wave_mix = vec2(0.58, 0.42);
uniform vec2 wave_slide = vec2(0.42, -0.31);
uniform float wave_cross : hint_range(0.0, 1.0) = 0.12;

uniform float wave_slope : hint_range(0.0, 4.0) = 0.45;
uniform float wave_swell_bias : hint_range(0.0, 6.0) = 2.5;





uniform float wave_calm : hint_range(0.0, 1.0) = 0.55;
uniform float calm_tile = 46.0;



uniform float foam_tile = 8.5;
uniform float caustics_tile = 13.0;


uniform float white_tile = 14.0;
uniform float white_far : hint_range(0.0, 1.0) = 0.06;

uniform float white_from : hint_range(0.0, 1.0) = 0.55;



uniform float white_calm : hint_range(0.9, 1.5) = 1.22;

uniform float refl_soft : hint_range(0.0, 2.0) = 0.0;


const float WAVE_SD = 0.35;
const float WAVE_H_RANGE = 3.2;
const float WAVE_S_RANGE = 240.0;
const mat2 WAVE_RA = mat2(vec2(0.9563, 0.2924), vec2(-0.2924, 0.9563));
const mat2 WAVE_RB = mat2(vec2(0.7547, -0.6561), vec2(0.6561, 0.7547));

const mat2 WAVE_RAT = mat2(vec2(0.9563, -0.2924), vec2(0.2924, 0.9563));
const mat2 WAVE_RBT = mat2(vec2(0.7547, 0.6561), vec2(-0.6561, 0.7547));















const float FLOW_FRAMES = 16.0;

uniform float zone_tile = 110.0;

vec2 frame_dir(float k) {
	float a = k * (6.2831853 / FLOW_FRAMES);
	return vec2(cos(a), sin(a));
}



vec2 in_frame(vec2 p, vec2 d) {
	return vec2(dot(p, d), dot(p, vec2(-d.y, d.x)));
}

vec2 frame_shift(float k) {
	return k * vec2(7.0, 5.0) / FLOW_FRAMES;
}


vec2 wave_uv(vec2 pf, float k, float slide, float across, mat2 turn, float tile) {
	vec2 q = vec2((pf.x - TIME * (flow_speed + slide)) * white_flow_stretch, pf.y - TIME * across);
	return (turn * q) / tile + frame_shift(k);
}


vec2 frame_out(vec2 g, vec2 d) {
	return g.x * white_flow_stretch * d + g.y * vec2(-d.y, d.x);
}
#endif

varying vec3 world_pos;
varying float sheet;
varying vec2 flow_dir;
varying float openness;
varying float ocean;
varying float shelve;
varying vec3 vert_normal_world;
varying vec3 v_sun;




float hash12(vec2 p) {
	uvec2 q = uvec2(ivec2(p)) * uvec2(1597334677u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334677u;
	return float(n) * (1.0 / 4294967295.0);
}





float ign(vec2 p) {
	return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}


vec2 hash22(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.xx + q.yz) * q.zy);
}



float snoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return -1.0 + 2.0 * mix(
		mix(hash12(i + vec2(0.0, 0.0)), hash12(i + vec2(1.0, 0.0)), u.x),
		mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), u.x), u.y);
}



float vnoise(vec2 p) {
	return snoise(p) * 0.5 + 0.5;
}







float sea_octave(vec2 uv, float choppy) {


	uv += snoise(uv * sea_warp_f) * sea_warp_a;
	vec2 wv = 1.0 - abs(sin(uv));
	vec2 swv = abs(cos(uv));
	wv = mix(wv, swv, wv);
	return pow(1.0 - pow(wv.x * wv.y, 0.65), choppy);
}









float sea_map(vec2 p, float t, int iters) {
	float freq = sea_freq;
	float amp = sea_height;
	float choppy = sea_choppy;
	vec2 uv = p;
	uv.x *= 0.75;
	float h = 0.0;
	float total = 0.0;
	for (int i = 0; i < iters; i++) {
		float d = sea_octave((uv + t * sea_speed) * freq, choppy);
		d += sea_octave((uv - t * sea_speed) * freq, choppy);
		h += d * amp;
		total += amp;
		uv *= octave_m;
		freq *= 1.9;
		amp *= 0.22;
		choppy = mix(choppy, 1.0, 0.2);
	}
	return h - total;
}





float sea_map_split(vec2 p, float t, int iters, int split, out float low) {
	float freq = sea_freq;
	float amp = sea_height;
	float choppy = sea_choppy;
	vec2 uv = p;
	uv.x *= 0.75;
	float h = 0.0;
	float total = 0.0;
	low = 0.0;
	for (int i = 0; i < iters; i++) {
		float d = sea_octave((uv + t * sea_speed) * freq, choppy);
		d += sea_octave((uv - t * sea_speed) * freq, choppy);
		h += d * amp;
		total += amp;
		if (i < split) {
			low = h;
		}
		uv *= octave_m;
		freq *= 1.9;
		amp *= 0.22;
		choppy = mix(choppy, 1.0, 0.2);
	}
	return h - total;
}




vec3 sea_normal(vec2 p, float eps, float t, out float height) {
	float h = sea_map(p, t, iter_fragment);
	height = h;
	float hx = sea_map(p + vec2(eps, 0.0), t, iter_fragment);
	float hz = sea_map(p + vec2(0.0, eps), t, iter_fragment);
	return normalize(vec3((h - hx) * chop, eps, (h - hz) * chop));
}






float voronoi(vec2 uv, float t) {
	vec2 n = floor(uv);
	vec2 f = fract(uv);
	float m = 1.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = hash22(n + g);
			o = 0.5 + 0.5 * sin(t + 6.2831 * o);
			vec2 r = g - f + o;
			m = min(m, dot(r, r));
		}
	}
	return m;
}


float fbm_voronoi(vec2 uv, float t) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.878, 0.479), vec2(-0.479, 0.878));
	for (int i = 0; i < 3; i++) {
		float val = 1.0 - voronoi(uv, t);
		v += a * val * val;
		uv = rot * uv * 2.0 + vec2(100.0);
		a *= 0.5;
	}
	return v;
}




float vis(float len, float px) {
	return 1.0 - smoothstep(len * 0.17, len * 0.52, px);
}



float sparkle(vec2 p, float t, float sharp) {
	vec2 i = floor(p);
	vec2 f = p - i;
	float best = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 rnd = hash22(i + g);
			float tw = sin(t * (0.6 + rnd.x * 1.8) + rnd.y * 43.0);
			tw = smoothstep(1.0 - spark_share * 2.0, 1.0, tw);
			vec2 d = g + rnd - f;
			best = max(best, exp(-dot(d, d) * sharp) * tw);
		}
	}
	return best;
}








float whitecaps(vec2 p, vec2 cell, float len, float wid, float share, float t,
		float px) {
	vec2 g = p / cell;
	vec2 i = floor(g);
	vec2 f = g - i;
	float best = 0.0;
	float w = max(wid, px * 1.2);
	float dim = wid / w;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 o = vec2(float(x), float(y));
			vec2 h = hash22(i + o);
			float pick = hash12(i + o + vec2(37.0, 11.0));
			if (pick > share) {
				continue;
			}
			vec2 d = (o + h - f) * cell;
			float a = (h.x - 0.5) * 1.1;
			float ca = cos(a);
			float sa = sin(a);
			d = vec2(ca * d.x - sa * d.y, sa * d.x + ca * d.y);
			float l = len * mix(0.35, 1.45, h.y * h.y);

			d.y += (pick / max(share, 1e-3) - 0.5) * 0.9 * d.x * d.x / max(l, 0.1);
			float life = sin(t * (0.6 + h.x * 1.1) + h.y * 41.0) * 0.5 + 0.5;
			life = smoothstep(0.30, 0.95, life);
			float e = (d.x * d.x) / (l * l) + (d.y * d.y) / (w * w);


			vec2 d2 = d - vec2(l * 0.85, w * (h.x - 0.5) * 3.0);
			float l2 = l * 0.55;
			float e2 = (d2.x * d2.x) / (l2 * l2) + (d2.y * d2.y) / (w * w * 0.6);
			e = min(e, e2 + 0.15);
			float lum = mix(0.38, 1.0, fract(h.y * 13.7) * fract(h.x * 7.9 + 0.3));
			best = max(best, (1.0 - smoothstep(0.30, 1.0, e)) * life * dim * lum);
		}
	}
	return best;
}




float scene_z(sampler2D dtex, vec2 uv, mat4 inv_proj) {
	float d = texture(dtex, uv).r;
#ifdef WATER_TEX



#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	d = d * 2.0 - 1.0;
#endif
	return (inv_proj[2][2] * d + inv_proj[3][2]) / (inv_proj[2][3] * d + inv_proj[3][3]);
#else
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 v = inv_proj * vec4(vec3(uv, d) * 2.0 - 1.0, 1.0);
#else
	vec4 v = inv_proj * vec4(uv * 2.0 - 1.0, d, 1.0);
#endif
	return v.z / v.w;
#endif
}



vec3 scene_pos(sampler2D dtex, vec2 uv, mat4 inv_proj) {
	float d = texture(dtex, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 v = inv_proj * vec4(vec3(uv, d) * 2.0 - 1.0, 1.0);
#else
	vec4 v = inv_proj * vec4(uv * 2.0 - 1.0, d, 1.0);
#endif
	return v.xyz / v.w;
}













bool faces_ray(sampler2D dtex, vec2 uv, vec2 px_uv, vec3 rd, mat4 inv_proj) {
	vec3 p0 = scene_pos(dtex, uv, inv_proj);
	vec3 xa = scene_pos(dtex, uv + vec2(px_uv.x, 0.0), inv_proj) - p0;
	vec3 xb = p0 - scene_pos(dtex, uv - vec2(px_uv.x, 0.0), inv_proj);
	vec3 ya = scene_pos(dtex, uv + vec2(0.0, px_uv.y), inv_proj) - p0;
	vec3 yb = p0 - scene_pos(dtex, uv - vec2(0.0, px_uv.y), inv_proj);
	vec3 dx = abs(xa.z) < abs(xb.z) ? xa : xb;
	vec3 dy = abs(ya.z) < abs(yb.z) ? ya : yb;
	vec3 nn = normalize(cross(dx, dy));

	nn *= sign(nn.z + 1e-6);
	return dot(nn, rd) < 0.08;
}


void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;




	sheet = clamp(UV.x, 0.0, 1.0);
	flow_dir = COLOR.rg * 2.0 - 1.0;
	openness = COLOR.b;
	ocean = COLOR.a;







	vec2 dv = clamp((world_pos.xz / (water_half * 2.0)) + vec2(0.5), vec2(0.0), vec2(1.0));
	float here = texture(water_dep, dv).r * water_range;
	shelve = smoothstep(0.0, 0.85, here);




	float amp_f = openness * shelve * mix(0.60, 1.35, ocean);
#ifdef WATER_TEX



	float h = (textureLod(wave_tex, (world_pos.xz - vec2(0.83, 0.56) * (TIME * flow_speed)) / wave_tile.y, 5.0).a - 0.5)
		* (2.0 * WAVE_H_RANGE * WAVE_SD * 0.8) * sea_height * amp_f;
	VERTEX.y += h;
	world_pos.y += h;
	vert_normal_world = vec3(0.0, 1.0, 0.0);
#else
	vec2 q = world_pos.xz - flow_dir * (TIME * flow_speed);
	float h = sea_map(q, TIME, iter_geometry) * amp_f;
	VERTEX.y += h;
	world_pos.y += h;


	float e = 0.6;
	float hx = sea_map(q + vec2(e, 0.0), TIME, iter_geometry) * amp_f;
	float hz = sea_map(q + vec2(0.0, e), TIME, iter_geometry) * amp_f;
	vert_normal_world = normalize(vec3((h - hx) * chop, e, (h - hz) * chop));
#endif
}


void fragment() {



	float px = fwidth(world_pos.x) + fwidth(world_pos.z);




	vec2 fuv = clamp((world_pos.xz / (water_half * 2.0)) + vec2(0.5), vec2(0.0), vec2(1.0));
	vec2 dep_here = texture(water_dep, fuv).rg;
	float raw = max(dep_here.r * water_range, 0.0);
	mat2 srot = mat2(vec2(0.766, 0.643), vec2(-0.643, 0.766));
	vec2 sp = srot * world_pos.xz;
	vec2 sw = (vec2(vnoise(sp * 0.21), vnoise(sp * 0.19 + vec2(31.7, 8.3)))
			- vec2(0.5)) * shore_wander
		+ (vec2(vnoise(world_pos.xz * 0.93 + vec2(5.1, 0.0)),
			vnoise(world_pos.xz * 1.07 + vec2(0.0, 12.9))) - vec2(0.5))
		* shore_wander_fine;
	sw *= 1.0 - smoothstep(0.45, 2.0, raw);
	vec2 suv = clamp(((world_pos.xz + sw) / (water_half * 2.0)) + vec2(0.5), vec2(0.0), vec2(1.0));
	float thick = max(texture(water_dep, suv).r * water_range, 0.0);
	float shelf = smoothstep(0.0, 0.85, thick);





	vec3 vw = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float sz = scene_z(scene_depth, SCREEN_UV, INV_PROJECTION_MATRIX);
	float behind = max(VERTEX.z - sz, 0.0);
	float vdepth = min(behind * max(vw.y, 0.2), thick + 0.6);



	vec2 fl = flow_dir;
	float fll = length(fl);
	fl = fll > 0.01 ? fl / fll : vec2(1.0, 0.0);
	vec2 fp = vec2(-fl.y, fl.x);
	vec2 fq = vec2(dot(world_pos.xz, fl), dot(world_pos.xz, fp));

	float amp_f = openness * mix(0.60, 1.35, ocean) * mix(0.45, 1.0, shelf);
	vec2 q = vec2((fq.x - TIME * flow_speed) * white_flow_stretch, fq.y);




	float lod_eps = max(normal_epsilon, px * normal_lod);

#ifdef WATER_TEX


	float fa = atan(fl.y, fl.x) * (FLOW_FRAMES / 6.2831853);
	float k_a = floor(fa);
	float f_a = fa - k_a;
	float par_a = mod(k_a, 2.0);


	float ka_e = mod(k_a + par_a, FLOW_FRAMES);
	float ka_o = mod(k_a + 1.0 - par_a, FLOW_FRAMES);
	float wa_e = mix(1.0 - f_a, f_a, par_a);
	float wa_o = 1.0 - wa_e;
	float k_b = floor(fa - 0.5);
	float f_b = fa - 0.5 - k_b;
	float par_b = mod(k_b, 2.0);
	float kb_e = mod(k_b + par_b + 0.5, FLOW_FRAMES);
	float kb_o = mod(k_b + 1.5 - par_b, FLOW_FRAMES);
	float wb_e = mix(1.0 - f_b, f_b, par_b);
	float wb_o = 1.0 - wb_e;
	vec2 da_e = frame_dir(ka_e);
	vec2 da_o = frame_dir(ka_o);
	vec2 db_e = frame_dir(kb_e);
	vec2 db_o = frame_dir(kb_o);
	vec2 pa_e = in_frame(world_pos.xz, da_e);
	vec2 pa_o = in_frame(world_pos.xz, da_o);
	vec2 pb_e = in_frame(world_pos.xz, db_e);
	vec2 pb_o = in_frame(world_pos.xz, db_o);

	float na = inversesqrt(wa_e * wa_e + wa_o * wa_o);
	float nb = inversesqrt(wb_e * wb_e + wb_o * wb_o);
	vec2 ua_e = wave_uv(pa_e, ka_e, wave_slide.x, wave_cross, WAVE_RA, wave_tile.x);
	vec2 ua_o = wave_uv(pa_o, ka_o, wave_slide.x, wave_cross, WAVE_RA, wave_tile.x);
	vec2 ub_e = wave_uv(pb_e, kb_e, wave_slide.y, -wave_cross * 0.7, WAVE_RB, wave_tile.y);
	vec2 ub_o = wave_uv(pb_o, kb_o, wave_slide.y, -wave_cross * 0.7, WAVE_RB, wave_tile.y);
	vec4 ta_e = texture(wave_tex, ua_e);
	vec4 ta_o = texture(wave_tex, ua_o);
	vec4 tb_e = texture(wave_tex, ub_e);
	vec4 tb_o = texture(wave_tex, ub_o);

	float ruffle = mix(1.0 - wave_calm, 1.0 + wave_calm * 0.4,
		smoothstep(0.38, 0.62, texture(detail_tex, world_pos.xz / calm_tile + vec2(TIME * 0.004, -TIME * 0.003)).r));
	float w_sd = sea_height * WAVE_SD * ruffle;
	float wave_h = (((ta_e.r - 0.5) * wa_e + (ta_o.r - 0.5) * wa_o) * (na * wave_mix.x)
		+ ((tb_e.r - 0.5) * wb_e + (tb_o.r - 0.5) * wb_o) * (nb * wave_mix.y)) * 2.0 * WAVE_H_RANGE * w_sd;

	vec2 w_k = wave_mix / wave_tile * (2.0 * WAVE_S_RANGE * w_sd * wave_slope);
	vec2 gw_tex = (frame_out(WAVE_RAT * (ta_e.gb - 0.5), da_e) * wa_e
			+ frame_out(WAVE_RAT * (ta_o.gb - 0.5), da_o) * wa_o) * (na * w_k.x)
		+ (frame_out(WAVE_RBT * (tb_e.gb - 0.5), db_e) * wb_e
			+ frame_out(WAVE_RBT * (tb_o.gb - 0.5), db_o) * wb_o) * (nb * w_k.y);

#else
	float sw0;
	float swx;
	float swz;
	float wave_h = sea_map_split(q, TIME, iter_fragment, refl_octaves, sw0);
	float hx = sea_map_split(q + vec2(lod_eps, 0.0), TIME, iter_fragment, refl_octaves, swx);
	float hz = sea_map_split(q + vec2(0.0, lod_eps), TIME, iter_fragment, refl_octaves, swz);
	vec2 gq = vec2(hx - wave_h, hz - wave_h) / lod_eps;
	vec2 swell_g = vec2(swx - sw0, swz - sw0) / lod_eps;
#endif
#ifdef WATER_TEX
	vec2 gw = gw_tex;
#else
	vec2 gw = gq.x * white_flow_stretch * fl + gq.y * fp;
#endif
	vec3 nw = normalize(vec3(-gw.x * chop * lod_eps, lod_eps, -gw.y * chop * lod_eps));
	nw = normalize(mix(vec3(0.0, 1.0, 0.0), nw, clamp(amp_f, 0.0, 1.0)));
	float flat_f = clamp((px - lod_eps * 2.0) / (lod_eps * 6.0), 0.0, 1.0);
	vec3 n = normalize(mix(nw, vert_normal_world, flat_f));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);

	float sparkle_f = vis(spark_size, px) * detail;






	float g1 = 1.0 - exp(-vdepth * max(absorb.r, 0.02) / max(band_shallow, 0.02));
	float g2 = 1.0 - exp(-vdepth * max(absorb.g, 0.02) / max(band_deep, 0.02));
	vec3 body = mix(shallow_tint, mid_tint, g1);
	body = mix(body, deep_tint, g2);

	vec2 mq = world_pos.xz / max(mottle_scale, 1.0)
		+ vec2(TIME * mottle_drift, TIME * mottle_drift * 0.6) * 0.04;
	mat2 rot = mat2(vec2(0.800, 0.600), vec2(-0.600, 0.800));
	float mn = vnoise(mq) * 0.52
		+ vnoise(rot * mq * 2.13 + vec2(11.3, 4.1)) * 0.31
		+ vnoise(rot * rot * mq * 4.61 + vec2(3.7, 19.4)) * 0.17;
	float patch = (mn - 0.5) * mottle * smoothstep(0.15, 1.4, vdepth)
		* vis(mottle_scale * 0.5, px);
	body = mix(body, deep_tint, clamp(patch, 0.0, 1.0));
	body = mix(body, mid_tint, clamp(-patch * 0.85, 0.0, 1.0));

	float opacity = clamp(1.0 - exp(-vdepth / max(clarity, 0.05)), 0.0, 1.0);
	opacity = clamp(opacity + patch * 0.30, 0.0, 1.0);
	float wetf = smoothstep(0.0, 0.10, thick);
	opacity = max(opacity, film * wetf * smoothstep(0.0, 0.06, vdepth));


	float caus = 0.0;
	if (caustics > 0.001 && vdepth < 2.5) {
#ifdef WATER_TEX

		vec2 cq = world_pos.xz / caustics_tile;
		float c1 = texture(detail_tex, cq + vec2(TIME * caustics_speed * 0.05, 0.0)).b;
		float c2 = texture(detail_tex, cq * 0.73 + vec2(0.31, 0.57) - vec2(0.0, TIME * caustics_speed * 0.04)).b;
		caus = pow(clamp(sqrt(c1 * c2) * 1.7, 0.0, 1.0), caustics_sharp) * caustics
#else
		vec2 cq = world_pos.xz * caustics_scale;
		float c1 = 1.0 - abs(snoise(cq + vec2(TIME * caustics_speed, 0.0)));
		float c2 = 1.0 - abs(snoise(cq * 0.73 + vec2(0.0, -TIME
			* caustics_speed * 0.8) + vec2(31.7, 5.2)));
		caus = pow(max(c1 * c2, 0.0), caustics_sharp) * caustics
#endif
			* exp(-vdepth * caustics_fade * 2.0)
			* vis(1.0 / max(caustics_scale, 0.05), px);
	}







	float depth_foam = smoothstep(foam_depth_start, foam_depth_end, vdepth)
		* 0.62 * smoothstep(0.0, 0.035, vdepth);
	float contact = (1.0 - smoothstep(0.0, contact_depth, vdepth))
		* smoothstep(0.0, 0.02, vdepth) * contact_foam * shelf;


	float shore_brk = smoothstep(0.30, 0.75, vnoise(world_pos.xz * 0.21
		+ vec2(TIME * 0.05, 0.0)) * 0.7 + vnoise(world_pos.xz * 0.9) * 0.3);
	contact *= shore_brk;
	float crest_foam = smoothstep(foam_crest_threshold,
		foam_crest_threshold - 0.1, n.y) * foam_crest_amount * openness;


#ifdef WATER_TEX

	float zone = smoothstep(1.0 - white_zone, 1.0,
		texture(detail_tex, world_pos.xz / zone_tile + vec2(0.13, 0.71)).r * 0.8 + 0.25);
#else
	float zone = smoothstep(1.0 - white_zone, 1.0,
		vnoise(vec2(fq.x * white_zone_scale, fq.y * white_zone_scale * 2.5)
			+ vec2(13.0, 2.0)) * 0.8 + 0.25);
#endif
	float shoal = (1.0 - smoothstep(0.12, white_shallow, thick)) * shelf;
	float broken = clamp(zone + shoal * 0.75 + contact * 0.9, 0.0, 1.0);


	float near_f = 1.0 - smoothstep(0.22, 0.40, px);
	float foam_level = clamp(max(depth_foam, contact) + crest_foam
		+ broken * white_amount * 0.55 * near_f, 0.0, 1.0);

	float foam_mask = 0.0;
	float foam_shadow = 0.0;
	if (foam_level > 0.18) {
		float ft = TIME * foam_noise_speed;
		float emergence = vnoise(world_pos.xz * 0.5 + vec2(TIME * 0.2
			* foam_noise_speed));
		emergence = smoothstep(0.0, 1.0, emergence);
		float eff = mix(emergence, 1.0, foam_level);
		float lo = foam_cutoff + 0.5;
		float hi = foam_cutoff + 0.6;
#ifdef WATER_TEX





		float f_sl = TIME * 0.35 * foam_noise_speed;
		vec2 l_e = vec2(pa_e.x - f_sl, pa_e.y) / foam_tile + frame_shift(ka_e);
		vec2 l_o = vec2(pa_o.x - f_sl, pa_o.y) / foam_tile + frame_shift(ka_o);
		float lace_f = texture(detail_tex, world_pos.xz * (2.03 / foam_tile) + vec2(0.37, 0.11)
			+ vec2(ft * 0.013, -ft * 0.009)).g;
		float m_e = smoothstep(lo, hi, (0.35 + 0.55 * mix(texture(detail_tex, l_e).g, lace_f, 0.35)) * eff + foam_level);
		float m_o = smoothstep(lo, hi, (0.35 + 0.55 * mix(texture(detail_tex, l_o).g, lace_f, 0.35)) * eff + foam_level);
		float s_e = smoothstep(lo, hi, (0.35 + 0.55 * mix(texture(detail_tex,
			l_e + in_frame(foam_edge_offset, da_e) / foam_tile).g, lace_f, 0.35)) * eff + foam_level);
		float s_o = smoothstep(lo, hi, (0.35 + 0.55 * mix(texture(detail_tex,
			l_o + in_frame(foam_edge_offset, da_o) / foam_tile).g, lace_f, 0.35)) * eff + foam_level);
		foam_mask = m_e * wa_e + m_o * wa_o;
		foam_shadow = clamp(s_e - m_e, 0.0, 1.0) * wa_e + clamp(s_o - m_o, 0.0, 1.0) * wa_o;
#else
		vec2 flow_uv = world_pos.xz * 0.5 - fl * (TIME * 0.35 * foam_noise_speed);
		vec2 warp = vec2(snoise(flow_uv), snoise(flow_uv + vec2(5.2, 1.3))) * 0.5;
		vec2 fuv2 = world_pos.xz * foam_noise_scale + warp;
		float fv = fbm_voronoi(fuv2, ft) * eff;
		float fs = fbm_voronoi((world_pos.xz + foam_edge_offset)
			* foam_noise_scale + warp, ft) * eff;
		foam_mask = smoothstep(lo, hi, fv + foam_level);
		foam_shadow = clamp(smoothstep(lo, hi, fs + foam_level) - foam_mask,
			0.0, 1.0);
#endif
		float fvis = vis(1.0 / max(foam_noise_scale, 0.05), px);
		foam_mask *= fvis;
		foam_shadow *= fvis;
	}
	float bubble = 1.0;
#ifndef WATER_TEX

	if (foam_mask > 0.002) {
		float vv = 1.0 - sqrt(voronoi(world_pos.xz * voronoi_scale,
			TIME * foam_noise_speed));
		vv = smoothstep(0.2, 0.8, vv);
		bubble = 1.0 - clamp((1.0 - vv) * voronoi_strength, 0.0, 1.0)
			* vis(1.0 / max(voronoi_scale, 0.05), px);
	}
#endif
	float foam = clamp(foam_mask * bubble, 0.0, 1.0);









	float white = 0.0;
#ifdef WATER_TEX





	if (white_amount > 0.001) {
		float wt = TIME * white_speed;

		float life = texture(detail_tex, world_pos.xz / (white_tile * 3.1) + vec2(TIME * 0.011, -TIME * 0.007)).r;
		float lit = 0.55 + 0.9 * life;


		float wb = smoothstep(white_from, 1.0, broken);
		float thr = mix(white_calm, 0.44, clamp(wb * white_amount * 0.75, 0.0, 1.0));

		if (lit > thr) {


			vec2 w_e = vec2(pa_e.x - wt, pa_e.y) / white_tile + frame_shift(ka_e);
			vec2 w_o = vec2(pa_o.x - wt, pa_o.y) / white_tile + frame_shift(ka_o);
			white = smoothstep(thr, thr + 0.24, texture(detail_tex, w_e).a * lit) * wa_e
				+ smoothstep(thr, thr + 0.24, texture(detail_tex, w_o).a * lit) * wa_o;
			if (wb > 0.001) {

				vec2 v_e = vec2(pb_e.x - wt, pb_e.y) / white_tile * 0.47 + vec2(0.19, 0.63) + frame_shift(kb_e);
				vec2 v_o = vec2(pb_o.x - wt, pb_o.y) / white_tile * 0.47 + vec2(0.19, 0.63) + frame_shift(kb_o);
				white = max(white, (smoothstep(thr + 0.08, thr + 0.32, texture(detail_tex, v_e).a * lit) * wb_e
					+ smoothstep(thr + 0.08, thr + 0.32, texture(detail_tex, v_o).a * lit) * wb_o) * 0.85 * wb);
			}
		}



		float w_seen = vis(white_tile * 0.028, px);
		white = max(white * w_seen, wb * white_far * (1.0 - w_seen));
		white *= smoothstep(0.04, 0.25, vdepth) * (1.0 - near_f * 0.85);
	}
#else
	if (white_amount > 0.001) {
		float wt = TIME * white_speed;

		float share = mix(0.05, white_cut, broken) * white_amount
			* (0.35 + 1.3 * vnoise(vec2(fq.x * 0.11, fq.y * 0.25) + vec2(2.1, 9.7)));
		vec2 wp = vec2(fq.x - wt, fq.y);
		white = whitecaps(wp, white_scale, white_len, white_width, share,
			TIME * white_speed * 1.7, px);


		white = max(white, whitecaps(wp * 0.5 + vec2(17.0, 5.0), white_scale,
			white_len, white_width * 1.6, share * broken * 0.8,
			TIME * white_speed * 1.1, px * 0.5) * 0.85);
		white *= smoothstep(0.04, 0.25, vdepth) * (1.0 - near_f * 0.85);
	}
#endif


	vec3 hv = normalize(normalize(sun_dir) + vw);
	float ndh = max(dot(n, hv), 0.0);
	float fres = pow(1.0 - clamp(dot(n, vw), 0.0, 1.0), 5.0);
	float band = smoothstep(-0.62, 0.42, wave_h / max(sea_height, 0.001));
	float broad = pow(ndh, sheen_tight) * sheen * (0.10 + 0.90 * band);
	float sharp = min(spark_sharp, (spark_size / max(px * 0.62, 0.003))
		* (spark_size / max(px * 0.62, 0.003)));
#ifdef WATER_TEX

	float hard = 0.0;
	if (sparkle_f > 0.001) {
		hard = sparkle(world_pos.xz / max(spark_size, 0.05), TIME * spark_rate, sharp) * glint * sparkle_f
			* (0.02 + 0.98 * band * band);
	}
#else
	float hard = sparkle(world_pos.xz / max(spark_size, 0.05),
		TIME * spark_rate, sharp) * glint * sparkle_f
		* (0.02 + 0.98 * band * band);
#endif
	float spec = (broad + hard) * (0.55 + 0.85 * fres);
	spec = min(spec, 1.6);

	vec3 sd = normalize(sun_dir);
	float lam = (dot(n, sd) - sd.y) * wave_shade;
	body *= clamp(1.0 + lam, 0.30, 1.95);
































	vec3 refl = sky_col * sky_amount * shade_left;
	vec3 seen = refl;
	float hit_f = 0.0;


	vec2 hit_dbg = vec2(0.0);
	float gap_dbg = 0.0;

	float skip_dbg = 0.0;
#ifndef WATER_FLAT
	if (refl_on > 0.5 && sheet > 0.01 && max(foam, white) < 0.99) {
#ifdef WATER_TEX


		vec2 rgw = (frame_out(WAVE_RAT * (texture(wave_tex, ua_e, wave_swell_bias).gb - 0.5), da_e) * wa_e
			+ frame_out(WAVE_RAT * (texture(wave_tex, ua_o, wave_swell_bias).gb - 0.5), da_o) * wa_o)
			* (na * w_k.x * 1.096);
#else

		vec2 rgw = swell_g.x * white_flow_stretch * fl + swell_g.y * fp;
#endif
		vec3 rn = normalize(vec3(-rgw.x * chop, 1.0, -rgw.y * chop));
		rn = normalize(mix(vec3(0.0, 1.0, 0.0), rn,
			clamp(amp_f, 0.0, 1.0) * refl_wobble));
		vec3 rd = reflect(-VIEW, normalize((VIEW_MATRIX * vec4(rn, 0.0)).xyz));





		float t_end = refl_dist;
		if (PROJECTION_MATRIX[3][3] < 0.5 && rd.z > 0.0) {
			t_end = min(t_end, max((-0.1 - VERTEX.z) / rd.z, 0.01));
		}
		vec4 ca = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
		vec4 cb = PROJECTION_MATRIX * vec4(VERTEX + rd * t_end, 1.0);
		float ka = 1.0 / ca.w;
		float kb = 1.0 / cb.w;
		vec2 sa = ca.xy * ka * 0.5 + 0.5;
		vec2 sb = cb.xy * kb * 0.5 + 0.5;
		float za = VERTEX.z * ka;
		float zb = (VERTEX.z + rd.z * t_end) * kb;
		vec2 sd = sb - sa;
		float lpx = max(length(sd * VIEWPORT_SIZE), 1.0);
		float inv_l = 1.0 / lpx;
		vec2 room = mix(-sa, vec2(1.0) - sa, step(vec2(0.0), sd));
		float u_out = min(1.0, min(abs(sd.x) > 1e-7 ? room.x / sd.x : 1e9,
			abs(sd.y) > 1e-7 ? room.y / sd.y : 1e9));
		float thin_u = refl_thin / max(t_end, 0.01);


		vec3 rdw = (INV_VIEW_MATRIX * vec4(rd, 0.0)).xyz;
		float rise = rdw.y * t_end;
		if (rise > 0.01) {
			u_out = min(u_out, refl_tall / rise);
		}

		float stp = refl_px;


		float u_from = 0.0;
		float free_m = dep_here.g;
		for (int ls = 0; ls < live_spans; ls++) {
			vec2 lq = world_pos.xz - live_span_a[ls].xy;
			vec2 la = live_span_a[ls].zw;
			float ldx = max(abs(dot(lq, la)) - live_span_b[ls].x, 0.0);
			float ldz = max(abs(dot(lq, vec2(-la.y, la.x))) - live_span_b[ls].y, 0.0);
			free_m = min(free_m, max(length(vec2(ldx, ldz)) - refl_span_pad, 0.0));
		}
		if (refl_skip > 0.5 && free_m > 0.0) {
			u_from = min(free_m / max(length(rdw.xz), 0.05), refl_skip_rise / max(rdw.y, 0.01)) / t_end;




			stp = mix(stp, min(refl_px + u_from * lpx * (refl_px_grow - 1.0), refl_px_max), refl_skip_grow);
		}
		skip_dbg = u_from * t_end;
		float u = u_from + stp * inv_l * (1.0 + (ign(FRAGCOORD.xy) - 0.5) * refl_jitter);
		float u0 = u_from;
		float u_in = -1.0;
		float gap_in = 0.0;
		int kind = 0;
		float uk = 0.0;
		float gap_k = 0.0;
		for (int i = 0; i < refl_steps; i++) {
			if (u > u_out) {
				break;
			}
			float rz = mix(za, zb, u) / mix(ka, kb, u);
			if (rz < scene_z(scene_depth, mix(sa, sb, u), INV_PROJECTION_MATRIX)) {
				if (u_in < 0.0) {



					float lo = u0;
					float hi = u;
					float fu = max(refl_fine_px, stp * 0.125) * inv_l;
					for (int k = 0; k < 10; k++) {
						float v = lo + fu;
						if (v >= hi) {
							break;
						}
						float vz = mix(za, zb, v) / mix(ka, kb, v);
						if (vz < scene_z(scene_depth, mix(sa, sb, v), INV_PROJECTION_MATRIX)) {
							hi = v;
							break;
						}
						lo = v;
					}
					for (int k = 0; k < 5; k++) {
						float m = (lo + hi) * 0.5;
						float mz = mix(za, zb, m) / mix(ka, kb, m);
						if (mz < scene_z(scene_depth, mix(sa, sb, m), INV_PROJECTION_MATRIX)) {
							hi = m;
						} else {
							lo = m;
						}
					}



					float gap = scene_z(scene_depth, mix(sa, sb, hi), INV_PROJECTION_MATRIX)
						- mix(za, zb, hi) / mix(ka, kb, hi);
					if (gap < refl_thick) {
						kind = faces_ray(scene_depth, mix(sa, sb, hi), 1.0 / VIEWPORT_SIZE,
							rd, INV_PROJECTION_MATRIX) ? 1 : 2;
						uk = hi;
						gap_k = gap;






						if (kind == 1) {
							vec2 uh0 = mix(sa, sb, hi);
							float tuck = scene_z(scene_depth, uh0 + sd * inv_l * 2.5,
								INV_PROJECTION_MATRIX)
								- scene_z(scene_depth, uh0, INV_PROJECTION_MATRIX);
							if (tuck > 0.5) {
								kind = 2;
								gap_k = tuck;
							}
						}
						break;
					}
					u_in = hi;
					gap_in = gap;
				} else if (u - u_in > thin_u) {
					kind = 2;
					uk = u_in;
					gap_k = gap_in;
					break;
				}
			} else {
				u_in = -1.0;
				u0 = u;
			}
			stp = min(stp * refl_px_grow, refl_px_max);
			u += stp * inv_l;
		}
		if (kind == 0 && u_in >= 0.0) {

			kind = 2;
			uk = u_in;
			gap_k = gap_in;
		}
		if (kind > 0) {












			float w_u = kind == 1 ? smoothstep(refl_thick * 0.3, refl_thick, gap_k) : 1.0;
			vec2 du1 = sd * inv_l;
			vec2 dp1 = vec2(-du1.y * VIEWPORT_SIZE.y, du1.x * VIEWPORT_SIZE.x)
				/ VIEWPORT_SIZE;
			vec2 uk0 = mix(sa, sb, uk);
			vec2 uh = uk0 + du1 * (w_u < 0.5 ? 0.5 : 1.5);
			vec3 face_c = vec3(0.0);
			if (w_u < 1.0) {
				vec2 uf = uk0 + du1 * 0.5;
#ifdef WATER_TEX


				face_c = textureLod(scene_col, uf, refl_soft * log2(1.0 + uk * lpx / 32.0)).rgb;
#else
				face_c = textureLod(scene_col, uf, 0.0).rgb;
#endif
				if (refl_smear > 0.0) {
					vec2 sm = vec2(0.0, refl_smear);
					face_c = face_c * 0.5
						+ textureLod(scene_col, clamp(uf + sm, 0.0, 1.0), 0.0).rgb * 0.25
						+ textureLod(scene_col, clamp(uf - sm, 0.0, 1.0), 0.0).rgb * 0.25;
				}
			}
			vec3 under_c = vec3(0.0);
			if (w_u > 0.0) {
				float sp = clamp(0.35 * lpx / t_end, 4.0, 40.0);
				float lod = log2(sp * 0.5);
				vec2 uc = uk0 + du1 * (1.5 + sp * 0.25);
				under_c = (textureLod(scene_col, uc - dp1 * (sp * 0.5), lod).rgb
					+ textureLod(scene_col, uc, lod).rgb
					+ textureLod(scene_col, uc + dp1 * (sp * 0.5), lod).rgb) / 3.0
					* refl_under * exp(-gap_k * refl_under_fall);
			}
			float edge = smoothstep(0.0, 0.04, uh.x) * smoothstep(1.0, 0.96, uh.x)
				* smoothstep(0.0, 0.04, uh.y) * smoothstep(1.0, 0.96, uh.y);
			float fade = 1.0 - smoothstep(0.6, 1.0, uk);




			vec3 hw_pos = (INV_VIEW_MATRIX
				* vec4(scene_pos(scene_depth, uh, INV_PROJECTION_MATRIX), 1.0)).xyz;
			float over = hw_pos.y - world_pos.y;
			fade *= 1.0 - smoothstep(refl_tall * 0.6, refl_tall, over);
			hit_f = edge * fade;
			hit_dbg = vec2(over / 10.0, 1.0 - w_u);
			gap_dbg = gap_k;
			seen = mix(face_c, under_c, w_u) * refl_dark;
		}
	}
#endif
	float F = clamp(refl_fresnel + fres * 0.7 + broad * 0.15, 0.0, 1.0)
		* refl_amount;
	F = clamp(F, 0.0, 1.0);


	F *= 1.0 - hit_f;






	float froth = clamp(max(foam, white), 0.0, 1.0);
	vec3 water_amb = body * body_gain * (1.0 - sun_share) * shade_left;
	vec3 water_sun = body * body_gain * sun_share;
	vec3 emit = mix(water_amb, refl, F) + sun_col * caus * (1.0 - opacity * 0.5) * 0.25;
	v_sun = (water_sun * (1.0 - F) + sun_col * (spec + caus * 0.75
		* (1.0 - opacity * 0.5))) * (1.0 - froth);
	ALBEDO = foam_color * froth;
	EMISSION = mix(emit, foam_edge_color, foam_shadow * (1.0 - white)) * (1.0 - froth);
	float a0w = clamp(max(max(opacity, froth), foam_shadow * 0.85)
		+ min(spec, 1.0) * 0.14 + caus * 0.25, 0.0, 1.0) * sheet;






	float R = refl_mirror * hit_f * (1.0 - froth) * (1.0 - foam_shadow * 0.6)
		* (1.0 - broken * refl_broken) * sheet;
	vec3 img = mix(seen, body * body_gain, refl_tint);
	float a1w = 1.0 - (1.0 - R) * (1.0 - a0w);
	float keep = (1.0 - R) * a0w / max(a1w, 1e-3);
	EMISSION = EMISSION * keep + img * (R / max(a1w, 1e-3));
	ALBEDO *= keep;
	v_sun *= keep;
	ALPHA = a1w;
	METALLIC = 0.0;
	SPECULAR = froth * 0.5;
	ROUGHNESS = mix(rough_base, 0.82, froth + foam_shadow);
	AO = 1.0;

	if (debug > 7.5) {



		ALBEDO = vec3(0.0);
		ALPHA = 1.0; ROUGHNESS = 1.0; SPECULAR = 0.0; METALLIC = 0.0;
		v_sun = vec3(0.0);
		EMISSION = debug > 9.5 ? vec3(hit_f, skip_dbg / 10.0, skip_dbg / 10.0)
			: (debug < 8.5 ? seen * hit_f : vec3(gap_dbg / 5.0));
	} else if (debug > 6.5) {



		ALBEDO = vec3(0.0);
		ALPHA = 1.0; ROUGHNESS = 1.0; SPECULAR = 0.0; METALLIC = 0.0;
		v_sun = vec3(0.0);
		EMISSION = vec3(hit_f, hit_dbg.x, hit_dbg.y) * 2.0;
	} else if (debug > 5.5) {
		ALBEDO = vec3(0.0);
		ALPHA = 1.0; ROUGHNESS = 1.0; SPECULAR = 0.0; METALLIC = 0.0;
		v_sun = vec3(0.0);
		EMISSION = vec3(step(2.0, behind), step(3.5, behind), step(6.0, behind)) * 4.0;
	} else if (debug > 1.5) {
		ALBEDO = vec3(0.0);
		v_sun = vec3(0.0);
		ALPHA = 1.0; ROUGHNESS = 1.0; SPECULAR = 0.0; METALLIC = 0.0;
		if (debug < 2.5) {
			EMISSION = vec3(band, foam_level, white);
		} else if (debug < 3.5) {
			EMISSION = vec3(openness, ocean, shelf);
		} else if (debug < 4.5) {
			EMISSION = body;
		} else {
			EMISSION = vec3(hit_f, F, froth);
		}
	} else if (debug > 0.5) {
		ALBEDO = vec3(0.0);
		v_sun = vec3(0.0);
		EMISSION = vec3(clamp(vdepth / 3.0, 0.0, 1.0), opacity, 0.0);
		ALPHA = 1.0;
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
		METALLIC = 0.0;
	}
}




void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		SPECULAR_LIGHT += v_sun * ATTENUATION;
	}
	DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION
		* LIGHT_COLOR / PI;
}
