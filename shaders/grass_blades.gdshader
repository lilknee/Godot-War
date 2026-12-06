shader_type spatial;


















render_mode skip_vertex_transform, cull_disabled, diffuse_lambert_wrap;

#include "res://shaders/desert_noise.gdshaderinc"


uniform float tuft_z0 = 8.0;

uniform float tuft_zk = 40.0;
uniform vec2 tuft_fade = vec2(100.0, 140.0);

uniform float tuft_band = 1.22;

uniform float blade_px_min = 1.1;


uniform float tuft_spread = 0.045;
uniform float blade_lean = 0.22;

uniform float blade_root_dark = 0.42;
uniform float blade_tip_light = 1.75;
uniform vec3 blade_tip_tint : source_color = vec3(1.16, 1.08, 0.78);


uniform vec3 blade_lush_root : source_color = vec3(0.20, 0.25, 0.09);
uniform vec3 blade_lush_tip : source_color = vec3(0.60, 0.60, 0.30);
uniform vec3 blade_dry_root : source_color = vec3(0.33, 0.27, 0.15);
uniform vec3 blade_dry_tip : source_color = vec3(0.86, 0.76, 0.50);
uniform float blade_own = 0.6;
uniform float blade_vary = 0.26;


uniform float blade_breeze = 0.32;
uniform float blade_gust_m = 12.0;
uniform float blade_gust_speed = 4.0;
uniform vec2 wind_dir = vec2(0.82, -0.57);
uniform float wind_amount = 0.0;

uniform float blade_flat_light = 0.45;
uniform float blade_on = 1.0;

uniform float blade_debug = 0.0;


uniform vec3 deck_tint : source_color = vec3(1.0);
uniform float deck_brightness = 1.0;
uniform float deck_warmth = 0.0;
uniform float deck_saturation = 1.0;
uniform float deck_contrast = 1.0;
uniform float deck_pivot = 0.5;
uniform float deck_gamma = 1.0;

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

varying vec3 v_col;
varying vec3 v_root;
varying vec3 v_tip;
varying float v_t;
varying float v_force;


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

	vec3 root = MODEL_MATRIX[3].xyz;
	vec3 ax = MODEL_MATRIX[0].xyz;
	float wid0 = length(ax);
	float hgt0 = MODEL_MATRIX[1].y;
	vec4 cu = INSTANCE_CUSTOM;


	float zoom = 2.0 / max(abs(PROJECTION_MATRIX[1][1]), 1e-5);
	float share = zoom >= tuft_zk ? (tuft_z0 * tuft_z0) / (zoom * zoom)
			: (tuft_z0 * tuft_z0) / (tuft_zk * tuft_zk) * (tuft_zk / max(zoom, 1e-3));
	share = min(share, 1.0);
	float g = smoothstep(cu.x, cu.x * tuft_band, share) * (1.0 - smoothstep(tuft_fade.x, tuft_fade.y, zoom));
	float live = g * cu.z * blade_on;




	if (live < 0.015 || hgt0 < 0.01) {
		VERTEX = vec3(0.0, 0.0, 1.0e6);
	} else {




		vec4 vroot = VIEW_MATRIX * vec4(root, 1.0);
		vec4 clip = PROJECTION_MATRIX * vroot;
		vec4 ctop = PROJECTION_MATRIX * (vroot + VIEW_MATRIX[1] * (hgt0 * 1.3));
		vec2 n0 = clip.xy / max(abs(clip.w), 1e-5);
		vec2 n1 = ctop.xy / max(abs(ctop.w), 1e-5);
		float lm = 1.6 / max(zoom, 1.0);
		bool off = max(n0.x, n1.x) < -1.0 - lm || min(n0.x, n1.x) > 1.0 + lm
				|| max(n0.y, n1.y) < -1.0 - lm || min(n0.y, n1.y) > 1.0 + lm;
		if (off) {
			VERTEX = vec3(0.0, 0.0, 1.0e6);
		} else {


			float b = floor(VERTEX.z + 0.5);
			float side = VERTEX.x;
			float t = clamp(VERTEX.y, 0.0, 1.0);
			vec4 hb = vec4(hash22(root.xz * 3.17 + vec2(b * 7.13, cu.y * 91.0)), hash22(root.xz * 1.91 + vec2(cu.y * 37.0, b * 3.7)));
			float turn = atan(ax.z, ax.x);
			float ang = turn + b * 2.0944 + (hb.x - 0.5) * 1.3;
			vec2 out_dir = vec2(cos(ang), sin(ang));
			vec2 foot = root.xz + out_dir * tuft_spread * (0.25 + 0.75 * hb.y);
			float k = sqrt(clamp(live, 0.0, 1.0));
			float tall = hgt0 * mix(0.72, 1.12, hb.z) * k * cu.w;
			float px_m = zoom / max(VIEWPORT_SIZE.y, 1.0);
			float wid = max(wid0 * (0.75 + 0.5 * hb.w), blade_px_min * px_m) * k;



			float fa = ang + 1.5708 + (hb.w - 0.5) * 0.8;
			float ca = cos(fa);
			float sa = sin(fa);
			float sidew = side * wid * (1.0 - pow(t, 1.35));
			vec3 p = vec3(ca * sidew, t * tall, sa * sidew);

			vec2 lean = out_dir * blade_lean * (0.35 + 0.65 * hb.y);

			vec2 wdir = length(wind_dir) > 0.001 ? normalize(wind_dir) : vec2(0.82, -0.57);

			float along = dot(foot, wdir) - TIME * blade_gust_speed + (cu.y - 0.5) * 2.5;
			float across = dot(foot, vec2(-wdir.y, wdir.x));
			float gust = vnoise(vec2(along, across * 0.45) / blade_gust_m) * 0.75 + vnoise(vec2(along, across) / (blade_gust_m * 0.4)) * 0.25;
			gust = smoothstep(0.32, 0.78, gust);
			float breeze = max(blade_breeze, wind_amount);
			float force = breeze * (0.15 + 1.0 * gust);
			float flut = sin(TIME * (2.3 + 1.4 * hb.z) + hb.x * 37.0 + b * 1.9) * 0.10 * (0.4 + gust);
			vec2 push = wdir * force + vec2(-wdir.y, wdir.x) * flut + blast_shove(foot);
			vec2 bend = (lean + push) * tall * t * t * (0.6 + 0.4 * t);
			p.xz += bend;

			p.y *= inversesqrt(1.0 + dot(bend, bend) / max(tall * tall, 1e-4));

			if (men_mask_on > 0.0) {
				vec2 suv = clip.xy / max(abs(clip.w), 1e-5) * 0.5 + 0.5;
				float men = texture(men_mask, suv).g;
				p.y *= 1.0 - 0.85 * men;
			}
			vec3 world = vec3(foot.x, root.y, foot.y) + p;
			VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;


			vec3 face = normalize(vec3(-sa, 0.25, ca));
			NORMAL = normalize((VIEW_MATRIX * vec4(normalize(mix(face, vec3(0.0, 1.0, 0.0), blade_flat_light)), 0.0)).xyz);



			float w_dry = COLOR.a;
			vec3 vary = vec3(1.0) + (vec3(hb.z, hb.w, cu.y) - 0.5) * blade_vary * vec3(1.0, 0.75, 0.6);
			v_col = blade_debug > 1.5 ? COLOR.rgb : (blade_debug > 0.5 ? vec3(1.0, 0.0, 1.0) : deck_grade(COLOR.rgb * vary));
			v_root = deck_grade(mix(blade_lush_root, blade_dry_root, w_dry) * vary);
			v_tip = deck_grade(mix(blade_lush_tip, blade_dry_tip, w_dry) * vary);
			v_t = t;
			v_force = force * t;
		}
	}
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
	if (blade_debug > 0.5) {
		ALBEDO = v_col;
	}

	float sheen = clamp(v_force * 1.4, 0.0, 1.0);
	ROUGHNESS = mix(0.92, 0.6, sheen);
	SPECULAR = mix(0.12, 0.3, sheen);
	AO = mix(0.5, 1.0, tt);
	AO_LIGHT_AFFECT = 0.35;

	BACKLIGHT = v_col * 0.7 * tt;
}
