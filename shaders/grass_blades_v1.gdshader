
shader_type spatial;



























render_mode world_vertex_coords, cull_disabled, diffuse_lambert_wrap;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/grass_patch.gdshaderinc"


uniform float blade_spacing = 0.25;
uniform int blade_grid = 240;

uniform vec4 blade_zoom = vec4(0.0, 0.0, 30.0, 48.0);

uniform vec2 blade_height = vec2(0.22, 0.58);
uniform float blade_width = 0.07;

uniform float blade_px_min = 1.0;

uniform float blade_gaps = 0.35;
uniform float blade_gap_m = 2.6;

uniform float blade_root_dark = 0.36;
uniform float blade_tip_light = 1.6;
uniform vec3 blade_tip_tint : source_color = vec3(1.16, 1.08, 0.78);





uniform vec3 blade_lush_root : source_color = vec3(0.20, 0.25, 0.09);
uniform vec3 blade_lush_tip : source_color = vec3(0.60, 0.60, 0.30);
uniform vec3 blade_dry_root : source_color = vec3(0.33, 0.27, 0.15);
uniform vec3 blade_dry_tip : source_color = vec3(0.86, 0.76, 0.50);
uniform float blade_own = 0.6;

uniform float blade_vary = 0.26;





uniform float blade_breeze = 0.24;
uniform float blade_gust_m = 9.0;
uniform float blade_gust_speed = 3.2;
uniform vec2 wind_dir = vec2(0.82, -0.57);
uniform float wind_amount = 0.0;

uniform float blade_flat_light = 0.45;
uniform float blade_on = 1.0;

uniform float blade_debug = 0.0;


uniform sampler2DArray canopy_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform float canopy_metres = 16.0;
uniform vec3 canopy_lush_tint : source_color = vec3(1.0);
uniform vec3 canopy_dry_tint : source_color = vec3(1.0);
uniform sampler2D canopy_rank : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform float canopy_rank_half = 260.0;
uniform vec2 canopy_rank_band = vec2(0.45, 0.60);
global uniform float canopy_turn;
global uniform vec2 canopy_slide;


uniform vec3 deck_tint : source_color = vec3(1.0);
uniform float deck_brightness = 1.0;
uniform float deck_warmth = 0.0;
uniform float deck_saturation = 1.0;
uniform float deck_contrast = 1.0;
uniform float deck_pivot = 0.5;
uniform float deck_gamma = 1.0;


uniform float map_half = 84.0;
uniform sampler2D road_sdf : hint_default_white, filter_linear, repeat_disable;
uniform float road_range = 26.0;
uniform float road_half_w = 4.3;
uniform sampler2D trench_sdf : hint_default_white, filter_linear, repeat_disable;
uniform float trench_range = 9.0;
uniform float farm_active = 0.0;
uniform sampler2D farm_map : hint_default_black, filter_linear, repeat_disable;
uniform float farm_half = 736.0;
uniform float farm_px = 294.0;
uniform float farm_edge_bias = 0.0;
uniform float farm_headland = 7.0;
uniform float farm_fallow_cover = 0.85;
uniform float farm_plough_cover = 0.06;
uniform float farm_stubble_cover = 0.92;
uniform float farm_shoots_cover = 0.40;
uniform float farm_sunflower_cover = 0.22;
uniform float farm_scorch_cover = 0.10;
uniform float crater_exact = 0.0;
uniform sampler2D crater_cells : hint_default_black, filter_nearest, repeat_disable;
uniform sampler2D crater_list : hint_default_black, filter_nearest, repeat_disable;
uniform float crater_cell_n = 128.0;
uniform float crater_half = 21.0;
uniform float crater_q_max = 1.6;
uniform float track_active = 0.0;
uniform sampler2D track_map : hint_default_black, filter_linear, repeat_disable;
uniform float track_half = 84.0;

uniform sampler2D blade_keep : hint_default_black, filter_linear, repeat_disable;
uniform float blade_keep_half = 84.0;
global uniform sampler2D men_mask;
global uniform float men_mask_on;

global uniform float veh_clock;
global uniform mat4 tree_blast0;
global uniform mat4 tree_blast1;
global uniform mat4 tree_blast2;
global uniform float tree_blast_n;
global uniform mat4 tree_blast_c;
global uniform float tree_blast_live;
global uniform vec4 tree_blast_box;
uniform float canopy_shock = 1.0;

const int CRATER_LIST_W = 256;

varying vec3 v_col;
varying vec3 v_root;
varying vec3 v_tip;
varying float v_t;
varying float v_force;



vec2 grass_at(vec2 p) {
	float stand = 1.0;
	float tall = 1.0;
	vec2 muv = p / (map_half * 2.0) + 0.5;

	float road_d = texture(road_sdf, muv).r * road_range;
	stand *= smoothstep(road_half_w + 0.15, road_half_w + 0.9, road_d);
	tall *= mix(0.45, 1.0, smoothstep(road_half_w + 0.9, road_half_w + 3.5, road_d));

	float dug = texture(trench_sdf, muv).r * trench_range;
	stand *= smoothstep(1.1, 2.4, dug);



	if (farm_active > 0.0) {
		vec2 fuv = p / (farm_half * 2.0) + 0.5;
		int fpx = int(farm_px);
		vec4 fid = texelFetch(farm_map, clamp(ivec2(fuv * farm_px), ivec2(0), ivec2(fpx - 1)), 0);
		int kind = int(fid.r * 255.0 + 0.5);
		float fedge = texture(farm_map, fuv).a * 63.75 - farm_edge_bias;
		if (kind >= 1 && kind <= 6 && fedge > 0.0) {
			float fin = smoothstep(0.0, farm_headland * 0.5, fedge);
			float cover = kind == 1 ? farm_plough_cover : (kind == 2 ? farm_stubble_cover : (kind == 3 ? farm_fallow_cover
					: (kind == 4 ? farm_shoots_cover : (kind == 5 ? farm_sunflower_cover : farm_scorch_cover))));
			stand *= mix(1.0, smoothstep(0.15, 0.6, cover), fin);

			tall *= mix(1.0, kind == 3 ? 1.0 : (kind == 2 ? 0.85 : 0.6), fin);
		}
	}

	if (crater_exact > 0.0) {
		vec2 cells = (p / (crater_half * 2.0) + 0.5) * crater_cell_n;
		vec4 head = texelFetch(crater_cells, clamp(ivec2(cells), ivec2(0), ivec2(int(crater_cell_n) - 1)), 0);
		int n = min(int(head.b * 255.0 + 0.5), 24);
		int off = int(head.r * 255.0 + 0.5) + int(head.g * 255.0 + 0.5) * 256;
		for (int i = 0; i < n; i++) {
			int e = off + i;
			vec4 c = texelFetch(crater_list, ivec2(e % CRATER_LIST_W, e / CRATER_LIST_W), 0);
			float span = max(c.z * crater_q_max, 0.01);
			float q = length(p - c.xy) / span;
			stand *= smoothstep(0.42, 0.62, q);
			tall *= mix(0.35, 1.0, smoothstep(0.62, 1.0, q));
		}
	}

	stand *= 1.0 - smoothstep(0.25, 0.6, texture(blade_keep, p / (blade_keep_half * 2.0) + 0.5).r);



	if (track_active > 0.0) {
		vec4 tk = texture(track_map, p / (track_half * 2.0) + 0.5);
		float worn = tk.r * smoothstep(0.20, 0.80, tk.a);
		tall *= 1.0 - 0.8 * clamp(worn * 1.6, 0.0, 1.0);
	}
	return vec2(stand, tall);
}


vec2 blast_shove(vec2 p) {
	vec2 shove = vec2(0.0);
	if (canopy_shock > 0.0 && veh_clock < tree_blast_live && p.x > tree_blast_box.x && p.y > tree_blast_box.y
			&& p.x < tree_blast_box.z && p.y < tree_blast_box.w) {
		int n = min(int(tree_blast_n + 0.5), 12);
		for (int i = 0; i < n; i++) {
			vec4 sl = i < 4 ? tree_blast0[i] : (i < 8 ? tree_blast1[i - 4] : tree_blast2[i - 8]);
			vec2 d = p - sl.xy;
			float dist = length(d);
			if (dist >= sl.w) {
				continue;
			}
			float slow = tree_blast_c[i / 4][i - (i / 4) * 4];
			float ta = veh_clock - sl.z - dist * (slow > 0.0 ? slow : 1.0 / 340.0);
			if (ta <= 0.0 || ta > 3.5) {
				continue;
			}
			float q = 1.0 - dist / max(sl.w, 0.01);
			float ring = exp(-7.0 * ta) + 0.45 * exp(-1.9 * ta) * cos(ta * 6.8 + fract(sl.z * 7.31) * 0.8)
					* smoothstep(0.0, 0.12, ta);
			float amp = q * sqrt(q) * ring * (1.0 - smoothstep(2.5, 3.5, ta));
			vec2 u = dist > 0.01 ? d / dist : vec2(1.0, 0.0);
			shove += u * (amp * canopy_shock * 1.2);
		}
	}
	return shove;
}


vec3 deck_grade(vec3 a) {
	a *= deck_tint * deck_brightness;
	a *= vec3(1.0 + deck_warmth * 0.18, 1.0, 1.0 - deck_warmth * 0.18);
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722));
	a = mix(vec3(l), a, deck_saturation);
	a = (a - vec3(deck_pivot)) * deck_contrast + vec3(deck_pivot);
	return pow(max(a, vec3(0.0)), vec3(1.0 / deck_gamma));
}

void vertex() {

	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec3 fwd = -INV_VIEW_MATRIX[2].xyz;
	vec2 focus = cam.xz + fwd.xz * (cam.y / max(-fwd.y, 0.05));


	float zoom = 2.0 / max(abs(PROJECTION_MATRIX[1][1]), 1e-5);
	float on = blade_on * smoothstep(blade_zoom.x, max(blade_zoom.y, blade_zoom.x + 1e-3), zoom)
			* (1.0 - smoothstep(blade_zoom.z, blade_zoom.w, zoom));

	int g = max(blade_grid, 2);
	ivec2 ci = ivec2(INSTANCE_ID % g, INSTANCE_ID / g) - ivec2(g / 2);
	vec2 gc = floor(focus / blade_spacing) + vec2(ci);
	vec4 h = vec4(hash22(gc * 1.37 + vec2(11.3, 7.1)), hash22(gc * 0.71 + vec2(-3.9, 15.2)));
	vec2 root = (gc + 0.08 + 0.84 * h.xy) * blade_spacing;

	float edge = max(abs(float(ci.x)), abs(float(ci.y))) / float(g / 2);
	on *= 1.0 - smoothstep(0.7, 1.0, edge);

	vec2 gr = on > 0.001 ? grass_at(root) : vec2(0.0);

	float gap = vnoise(root / blade_gap_m + vec2(17.1, 3.7)) * 0.7 + vnoise(root / (blade_gap_m * 0.37) + vec2(4.4, 9.9)) * 0.3;
	float dense = smoothstep(blade_gaps - 0.12, blade_gaps + 0.12, gap);
	float stand = on * gr.x * smoothstep(0.0, 1.0, dense * 1.4 - h.z * 0.4);


	vec3 dbg = vec3(1.0 - gr.x, dense, on);
	if (blade_debug > 0.5) {
		stand = 1.0;
		gr = vec2(1.0);
	}


	vec2 pw = vec2(root.x, -root.y);
	float ct = cos(canopy_turn);
	float cs = sin(canopy_turn);
	vec2 cuv = (vec2(ct * pw.x + cs * pw.y, -cs * pw.x + ct * pw.y) + canopy_slide) / canopy_metres;
	float w_dry = canopy_patch(root).x;
	vec4 a_l = textureLod(canopy_albedo, vec3(cuv, 0.0), 3.0);
	vec4 a_d = textureLod(canopy_albedo, vec3(cuv + vec2(0.37, 0.61), 1.0), 3.0);
	vec3 ground = mix(a_l.rgb * canopy_lush_tint, a_d.rgb * canopy_dry_tint, w_dry);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY

	if (canopy_aerial_on > 0.0) {
		ground *= mix(vec3(1.0), canopy_aerial_at(root).rgb * 2.0, canopy_aerial_on * canopy_aerial_near);
	}
#endif
	float photo_h = mix(a_l.a, a_d.a, w_dry);

	float rank = smoothstep(canopy_rank_band.x, canopy_rank_band.y,
			textureLod(canopy_rank, root / (canopy_rank_half * 2.0) + 0.5, 0.0).r);


	float hh = mix(blade_height.x, blade_height.y,
			clamp(photo_h * 1.6 + rank * 0.35 + (h.w - 0.5) * 0.6, 0.0, 1.0)) * gr.y;
	float tall = hh * smoothstep(0.0, 0.3, stand);
	float px_m = zoom / max(VIEWPORT_SIZE.y, 1.0);
	float wid = max(blade_width * (0.75 + 0.5 * h.z), blade_px_min * px_m) * smoothstep(0.0, 0.3, stand);


	vec3 lv = VERTEX;
	float t = clamp(lv.y, 0.0, 1.0);
	float ang = h.x * 6.2831853 + h.y * 1.7;
	float ca = cos(ang);
	float sa = sin(ang);
	float side = lv.x * wid * (1.0 - pow(t, 1.35));
	vec3 p = vec3(ca * side, t * tall, sa * side);

	vec2 lean = vec2(-sa, ca) * (0.02 + 0.10 * h.w);

	vec2 wdir = length(wind_dir) > 0.001 ? normalize(wind_dir) : vec2(0.82, -0.57);
	float along = dot(root, wdir) - TIME * blade_gust_speed;
	float across = dot(root, vec2(-wdir.y, wdir.x));
	float gust = vnoise(vec2(along, across * 0.45) / blade_gust_m) * 0.75 + vnoise(vec2(along, across) / (blade_gust_m * 0.4)) * 0.25;
	gust = smoothstep(0.32, 0.78, gust);
	float breeze = max(blade_breeze, wind_amount);
	float force = breeze * (0.2 + 0.8 * gust);
	float flut = sin(TIME * (2.3 + 1.4 * h.z) + h.x * 37.0) * 0.07 * (0.4 + gust);
	vec2 push = wdir * force + vec2(-wdir.y, wdir.x) * flut + blast_shove(root);
	vec2 bend = (lean + push) * tall * t * t * t;
	p.xz += bend;

	p.y *= inversesqrt(1.0 + dot(bend, bend) / max(tall * tall, 1e-4));

	if (men_mask_on > 0.0 && stand > 0.0) {
		vec4 cp = PROJECTION_MATRIX * VIEW_MATRIX * vec4(root.x, 0.0, root.y, 1.0);
		vec2 suv = cp.xy / max(cp.w, 1e-5) * 0.5 + 0.5;
		float men = texture(men_mask, suv).g;
		p.y *= 1.0 - 0.85 * men;
	}

	if (stand <= 0.02 || tall < 0.02) {
		p = vec3(0.0, -1.0, 0.0);
	}
	VERTEX = vec3(root.x, 0.0, root.y) + p;


	vec3 face = normalize(vec3(-sa, 0.25, ca));
	NORMAL = normalize(mix(face, vec3(0.0, 1.0, 0.0), blade_flat_light));


	vec3 vary = vec3(1.0) + (vec3(h.z, h.w, hash12(gc * 2.3)) - 0.5) * blade_vary * vec3(1.0, 0.75, 0.6);
	v_col = blade_debug > 1.5 ? dbg : (blade_debug > 0.5 ? vec3(1.0, 0.0, 1.0) : deck_grade(ground * vary));
	v_root = deck_grade(mix(blade_lush_root, blade_dry_root, w_dry) * vary);
	v_tip = deck_grade(mix(blade_lush_tip, blade_dry_tip, w_dry) * vary);
	v_t = t;
	v_force = force * t;
}

void fragment() {

	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	float tt = smoothstep(0.0, 1.0, v_t);
	vec3 col = v_col * mix(blade_root_dark, blade_tip_light, tt);
	col = mix(col, col * blade_tip_tint, smoothstep(0.55, 1.0, v_t));

	if (blade_debug < 0.5) {
		col = mix(col, mix(v_root, v_tip, tt), blade_own);
	}
	ALBEDO = clamp(col, vec3(0.0), vec3(1.0));
	if (blade_debug > 1.5) {
		ALBEDO = v_col;
	}

	float sheen = clamp(v_force * 1.4, 0.0, 1.0);
	ROUGHNESS = mix(0.92, 0.6, sheen);
	SPECULAR = mix(0.12, 0.3, sheen);
	AO = mix(0.5, 1.0, tt);
	AO_LIGHT_AFFECT = 0.35;

	BACKLIGHT = v_col * 0.7 * tt;
}
