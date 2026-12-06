

















































uniform sampler2D crater_map : hint_default_white, filter_linear, repeat_disable;
uniform float crater_half = 21.0;
uniform float crater_q_max = 1.6;
uniform float crater_radius_max = 26.0;
uniform float crater_px = 512.0;



uniform float crater_active : hint_range(0.0, 1.0) = 0.0;









uniform float crater_wobble : hint_range(0.0, 1.0) = 0.500;







uniform float crater_wobble_scale : hint_range(0.005, 3.0) = 1.385;




uniform float crater_bite : hint_range(0.0, 0.6) = 0.300;





uniform float crater_rim_at : hint_range(0.4, 1.2) = 0.839;

uniform float crater_rim_w : hint_range(0.04, 0.6) = 0.231;










uniform float crater_depth : hint_range(0.0, 1.2) = 0.803;


uniform float crater_rim_h : hint_range(0.0, 0.5) = 0.2467;














uniform float crater_relief : hint_range(0.0, 6.0) = 3.73;









uniform float crater_slope_cap : hint_range(0.0, 3.0) = 0.0;



uniform float crater_flatten : hint_range(0.0, 1.0) = 0.837;








uniform vec3 crater_tint : source_color = vec3(0.74, 0.68, 0.60);
uniform vec3 crater_floor_tint : source_color = vec3(0.84, 0.80, 0.74);
uniform float crater_scorch : hint_range(0.0, 1.0) = 0.55;
uniform vec3 crater_scorch_tint : source_color = vec3(0.42, 0.38, 0.36);

uniform float crater_scorch_reach : hint_range(0.1, 1.2) = 0.853;





uniform float crater_lighten : hint_range(0.5, 1.5) = 1.10;






uniform float crater_close : hint_range(0.0, 1.0) = 0.0;


uniform float crater_grain : hint_range(0.0, 0.8) = 0.455;
uniform float crater_grain_scale : hint_range(0.05, 4.0) = 1.15;







uniform float crater_ejecta : hint_range(0.0, 1.2) = 0.62;
uniform vec3 crater_ejecta_tint : source_color = vec3(0.80, 0.73, 0.63);
uniform float crater_ejecta_amt : hint_range(0.0, 1.0) = 0.75;




uniform float crater_rays : hint_range(3.0, 40.0) = 24.0;
uniform float crater_ray_sharp : hint_range(0.5, 6.0) = 3.49;












uniform float crater_ray_break : hint_range(0.02, 4.0) = 2.442;


uniform float crater_ejecta_relief : hint_range(0.0, 3.0) = 1.943;








uniform float crater_ray_sweep : hint_range(0.0, 1.0) = 0.62;







uniform float crater_sweeps : hint_range(0.0, 1.0) = 0.88;











uniform float crater_fill : hint_range(0.0, 1.0) = 0.62;
uniform float crater_rim_sand : hint_range(0.0, 1.0) = 0.45;



uniform float crater_ao : hint_range(0.0, 1.0) = 0.464;
uniform float crater_rough : hint_range(0.0, 1.0) = 0.446;





















uniform float crater_clods : hint_range(0.0, 1.2) = 0.0;



uniform float crater_clod_amt : hint_range(0.0, 1.0) = 0.0;



uniform float crater_clod_scale : hint_range(0.5, 12.0) = 3.2;








uniform float crater_dust : hint_range(0.0, 1.0) = 0.0;
uniform vec3 crater_dust_tint = vec3(1.08, 1.0, 0.86);




uniform vec3 crater_shadow_tint = vec3(0.38, 0.40, 0.48);

















#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
uniform float crater_exact : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D crater_cells : hint_default_black, filter_nearest, repeat_disable;
uniform sampler2D crater_list : hint_default_black, filter_nearest, repeat_disable;
uniform sampler2DArray crater_plate : hint_default_black, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2DArray crater_relief_plate : hint_default_black, filter_linear, repeat_disable;
uniform float crater_cell_n = 128.0;
uniform float crater_plate_relief : hint_range(0.0, 3.0) = 1.0;

uniform float crater_plate_cap : hint_range(0.0, 3.0) = 0.75;

uniform float crater_plate_depth : hint_range(0.0, 1.5) = 0.72;


uniform vec3 crater_soil_dark : source_color = vec3(0.09, 0.07, 0.055);
uniform vec3 crater_soil_mid : source_color = vec3(0.31, 0.235, 0.17);
uniform vec3 crater_soil_dry : source_color = vec3(0.56, 0.47, 0.36);

uniform float crater_soil_grain : hint_range(0.0, 1.0) = 0.45;

uniform float crater_plate_film : hint_range(0.0, 3.0) = 1.0;















uniform float crater_edge_thin : hint_range(0.0, 1.0) = 0.0;
uniform float crater_edge_from : hint_range(0.3, 1.4) = 0.75;
uniform float crater_edge_to : hint_range(0.5, 1.55) = 1.3;
uniform float crater_edge_crumb : hint_range(0.0, 1.0) = 0.0;
uniform float crater_edge_halo : hint_range(0.0, 1.0) = 0.0;
uniform float crater_edge_halo_r : hint_range(0.8, 1.55) = 1.5;
uniform float crater_edge_dry : hint_range(0.0, 1.0) = 0.0;


uniform float crater_edge_scale : hint_range(0.3, 8.0) = 1.4;
uniform float crater_edge_sharp : hint_range(0.01, 0.3) = 0.06;





uniform float crater_shoot : hint_range(0.0, 1.0) = 0.0;

uniform float crater_shoot_reach : hint_range(0.1, 0.95) = 0.85;

uniform float crater_shoot_w : hint_range(0.04, 0.3) = 0.16;
const float CRATER_LAYERS = 6.0;


const float CRATER_RIM = 0.55;
const float CRATER_SHOOT_N = 9.0;
const float CRATER_CLUMP_K = 2.4;
const float CRATER_SLOPE_MAX = 2.0;


const float CRATER_RELIEF_LO = -0.60;
const float CRATER_RELIEF_HI = 0.30;
const float CRATER_RELIEF_REACH = 0.95;
const int CRATER_LIST_W = 256;
const int CRATER_MARCH_MAX = 14;
const int CRATER_SUN_STEPS = 4;


float crater_height(vec3 uvl, float dh) {
	return (textureLod(crater_relief_plate, uvl, 0.0).r * (CRATER_RELIEF_HI - CRATER_RELIEF_LO)
			+ CRATER_RELIEF_LO) * dh;
}

vec3 crater_plate_cut(inout vec3 alb, inout vec2 grad, inout vec3 orm, vec3 wp, vec3 eye, vec3 sun,
		inout float shade) {
	vec2 cells = (wp.xz / (crater_half * 2.0) + 0.5) * crater_cell_n;
	vec4 head = texelFetch(crater_cells, clamp(ivec2(cells), ivec2(0), ivec2(int(crater_cell_n) - 1)), 0);
	int n = int(head.b * 255.0 + 0.5);
	if (n == 0) {
		return vec3(0.0);
	}
	int off = int(head.r * 255.0 + 0.5) + int(head.g * 255.0 + 0.5) * 256;
	vec2 wdx = dFdx(wp.xz);
	vec2 wdy = dFdy(wp.xz);

	float m_px = max(length(wdx), length(wdy));
	vec2 eye_way = -eye.xz / max(eye.y, 0.05);
	vec2 sun_way = sun.xz / max(sun.y, 0.08);
	bool has_sun = sun.y > 0.05;
	float solid = 0.0;
	float film = 0.0;
	float tone = 0.0;
	float deep = 0.0;
	float thin = 0.0;
	vec2 slope = vec2(0.0);





	float cn = 0.5;
	float cf = 0.5;
	float craw = 0.5;
	float edge_w = 0.5;
	float fine_w = 0.5;
	bool clumped = false;
	bool edged = crater_edge_thin > 0.0 || crater_edge_crumb > 0.0 || crater_edge_halo > 0.0 || crater_edge_dry > 0.0;
	for (int i = n - 1; i >= 0; i--) {
		int e = off + i;
		vec4 c = texelFetch(crater_list, ivec2(e % CRATER_LIST_W, e / CRATER_LIST_W), 0);
		vec2 d = wp.xz - c.xy;
		float span = c.z * crater_q_max;
		if (dot(d, d) >= span * span) {
			continue;
		}
		float seed = fract(c.w);
		float dev = floor(c.w) / 7.0;

		float a = seed * 43.0;
		vec2 rc = vec2(cos(a), sin(a));
		mat2 rot = mat2(vec2(rc.x, rc.y), vec2(-rc.y, rc.x));
		float k = 0.5 / span;
		float layer = floor(fract(seed * 17.0) * CRATER_LAYERS);
		vec2 uv = rot * d * k + vec2(0.5);

		float scrape = 0.40 + 0.60 * dev;
		float dh = c.z * scrape * crater_plate_depth;
		float sun_off = 1.0;
		float bowl_px = c.z * 0.55 / max(m_px, 0.001);
		if (dh > 0.0 && bowl_px > 3.0 && dot(d, d) < c.z * c.z * CRATER_RELIEF_REACH * CRATER_RELIEF_REACH) {

			vec2 way = rot * eye_way * k;
			float t0 = -CRATER_RELIEF_HI * dh;
			float t1 = -CRATER_RELIEF_LO * dh;
			int steps = clamp(int(bowl_px / 6.0), 3, CRATER_MARCH_MAX);
			float dt = (t1 - t0) / float(steps);
			float pt = t0;
			float pgap = -t0 - crater_height(vec3(uv + way * t0, layer), dh);
			float hit = t1;
			for (int m = 1; m <= steps; m++) {
				float t = t0 + dt * float(m);
				float gap = -t - crater_height(vec3(uv + way * t, layer), dh);
				if (gap <= 0.0) {


					hit = pt + dt * pgap / max(pgap - gap, 0.0001);
					float g2 = -hit - crater_height(vec3(uv + way * hit, layer), dh);
					hit = g2 > 0.0 ? hit + (t - hit) * g2 / max(g2 - gap, 0.0001)
							: pt + (hit - pt) * pgap / max(pgap - g2, 0.0001);
					break;
				}
				pt = t;
				pgap = gap;
			}
			uv += way * hit;

			if (has_sun && hit > 0.0) {
				vec2 sway = rot * sun_way * k;
				float rise = hit + CRATER_RELIEF_HI * dh;
				float over = 0.0;
				for (int m = 1; m <= CRATER_SUN_STEPS; m++) {
					float r = rise * float(m) / float(CRATER_SUN_STEPS);
					over = max(over, crater_height(vec3(uv + sway * r, layer), dh) - (r - hit));
				}

				sun_off = 1.0 - smoothstep(0.0, 0.10 * dh, over);
			}
		}
		vec4 p = textureGrad(crater_plate, vec3(uv, layer), rot * wdx * k, rot * wdy * k);
		float sd = smoothstep(0.46, 0.54, p.b);
		float fb = min(p.b / 0.46, 1.0) * (0.45 + 0.55 * dev);
		if (!clumped && (edged || crater_shoot > 0.0)) {
			clumped = true;




			vec2 cp = wp.xz * crater_edge_scale;
			float cpp = m_px * crater_edge_scale;
			float v1 = 1.0 - smoothstep(0.3, 0.6, cpp);
			float vc = 1.0 - smoothstep(0.3, 0.6, cpp * 2.1);
			float v2 = 1.0 - smoothstep(0.3, 0.6, cpp * 4.3);
			float fine = (vnoise(cp * 4.3 + vec2(5.3, -2.9)) - 0.5) * v2;
			float clump = 0.5 + (vnoise(cp) - 0.5) * 0.62 * v1 + fine * 0.38;
			float crumb = 0.5 + (vnoise(cp * 2.1 + vec2(-8.1, 3.7)) - 0.5) * 0.6 * vc + fine * 0.4;
			edge_w = crater_edge_sharp + 0.5 * (1.0 - v1);
			fine_w = crater_edge_sharp + 0.5 * (1.0 - vc);


			cn = clamp(0.5 + (clump - 0.5) * CRATER_CLUMP_K, 0.0, 1.0);
			cf = clamp(0.5 + (crumb - 0.5) * CRATER_CLUMP_K, 0.0, 1.0);
			craw = clump;
		}
		float th = 0.0;

		vec2 pd = (uv - vec2(0.5)) / (k * c.z);
		float rr = length(pd);

		float lumpy = 0.0;
		if (edged && rr > crater_edge_from) {

			float dens = 1.0 - crater_edge_thin * smoothstep(crater_edge_from, crater_edge_to, rr);
			sd *= smoothstep(1.0 - dens - edge_w, 1.0 - dens + edge_w, cn);

			float far = 1.0 - smoothstep(crater_edge_from, crater_edge_halo_r, rr);
			float dens_out = crater_edge_crumb * min(p.b / 0.46, 1.0) * far;
			float crumbs = smoothstep(1.0 - dens_out - fine_w, 1.0 - dens_out + fine_w, cf);
			lumpy = crumbs * (1.0 - sd) * 0.5;
			sd = max(sd, crumbs);



			float lump = vnoise(pd * 2.2 + vec2(seed * 17.0, seed * 5.0));
			fb = max(fb, crater_edge_halo * far * clamp(0.7 + (craw - 0.5) * 1.6, 0.0, 1.0)
					* clamp(0.35 + lump, 0.0, 1.0));
		}
		if (edged) {
			th = smoothstep(CRATER_RIM, crater_edge_to, rr) * (1.0 - lumpy);
		}
		if (crater_shoot > 0.0) {

			float tr = rr - CRATER_RIM;
			if (tr > -0.05 && rr < 1.55) {
				float sec = (atan(pd.y, pd.x) * 0.15915494 + 0.5) * CRATER_SHOOT_N;
				float id = floor(sec);
				vec2 h = hash22(vec2(id * 7.13 + 1.7, seed * 311.0));
				float hz = hash12(vec2(seed * 97.0, id * 3.71 + 0.3));

				float len = crater_shoot_reach * (0.40 + 0.60 * h.y) * step(0.15, hz);
				float t = tr / max(len, 0.01);


				float across = abs(fract(sec) - (0.32 + 0.36 * h.x)) / max(crater_shoot_w * (0.65 + 0.7 * hz), 0.01);
				float body = (1.0 - smoothstep(0.3, 1.0, across)) * step(0.0, t) * (1.0 - smoothstep(0.85, 1.0, t))
						* (1.0 - smoothstep(1.35, 1.55, rr));


				float dens = body * (1.0 - smoothstep(0.3, 1.0, t)) * crater_shoot;
				float speck = smoothstep(1.0 - dens - fine_w, 1.0 - dens + fine_w, cf);
				th *= 1.0 - 0.75 * speck * (1.0 - sd);
				sd = max(sd, speck);
			}
		}


		float take = (1.0 - solid) * sd;
		vec2 s = (p.rg * 2.0 - 1.0) * CRATER_SLOPE_MAX;
		slope += (transpose(rot) * s) * (0.40 + 0.60 * dev) * take;
		tone += p.a * take;
		deep += (1.0 - smoothstep(0.08, 0.34, p.a)) * take;
		shade += (1.0 - sun_off) * take;
		thin += th * take;
		solid += take;
		film = 1.0 - (1.0 - film) * (1.0 - fb);
		if (solid > 0.995) {
			break;
		}
	}
	if (solid <= 0.0 && film <= 0.0) {
		return vec3(0.0);
	}
	float inv = 1.0 / max(solid, 0.001);
	tone *= inv;

	tone = mix(tone, max(tone, 0.95), thin * inv * crater_edge_dry);
	vec3 soil = tone < 0.5 ? mix(crater_soil_dark, crater_soil_mid, tone * 2.0)
			: mix(crater_soil_mid, crater_soil_dry, tone * 2.0 - 1.0);

	float pl = dot(alb, vec3(0.2126, 0.7152, 0.0722));
	soil *= mix(1.0, clamp(pl * 3.2, 0.55, 1.5), crater_soil_grain);
	alb = mix(alb, soil, solid);
	vec2 sl = -vec2(slope.x, -slope.y) * crater_plate_relief;
	if (crater_plate_cap > 0.0) {
		float m = length(sl) / crater_plate_cap;
		sl *= inversesqrt(1.0 + m * m);
	}
	grad = mix(grad, grad * 0.25, solid);
	grad += sl;
	orm.g = mix(orm.g, 0.95, solid);
	orm.r = mix(orm.r, orm.r * 0.55, deep);

	return vec3(solid, 0.0, min(film * crater_plate_film, 1.0) * crater_dust);
}
#endif











vec3 crater_cut(inout vec3 alb, inout vec2 grad, inout vec3 orm, vec3 wp, vec3 eye, vec3 sun,
		inout float shade) {
	if (crater_active <= 0.0) {
		return vec3(0.0);
	}
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	if (crater_exact > 0.0) {
		return crater_plate_cut(alb, grad, orm, wp, eye, sun, shade);
	}
#endif
	vec2 fuv = wp.xz / (crater_half * 2.0) + 0.5;
	vec4 f = texture(crater_map, fuv);



	if (f.r >= 0.998) {
		return vec3(0.0);
	}

	float rad = max(f.g * crater_radius_max, 0.3);
	float dev = f.b;
	float seed = f.a;
	float q = f.r * crater_q_max;

	float q_raw = q;







	float step_uv = 1.5 / crater_px;
	vec2 slope_q = vec2(
			texture(crater_map, fuv + vec2(step_uv, 0.0)).r - f.r,
			texture(crater_map, fuv + vec2(0.0, step_uv)).r - f.r);
	float slen = length(slope_q);
	vec2 out_dir = slen > 1e-6 ? slope_q / slen : vec2(1.0, 0.0);


	q += fbm2(wp.xz * crater_wobble_scale) * crater_wobble;
	q += fbm2(wp.xz * crater_wobble_scale * 4.1) * crater_bite;
	q = max(q, 0.0);

	float a = max(crater_rim_at, 0.05);
	float qa = q / a;


	float bowl = 1.0 - smoothstep(0.88, 1.02, qa);



	float sink = clamp(1.0 - qa * qa, 0.0, 1.0) * bowl;






	float depth = crater_depth * (0.35 + 0.65 * dev);
	float rim_h = crater_rim_h * (0.30 + 0.70 * dev);
	float dh = 2.0 * depth * clamp(qa, 0.0, 1.15) / a * bowl;
	float rim_w = max(crater_rim_w, 0.02) * (1.0 + 1.1 * crater_close);
	float e = (q - a) / rim_w;
	float lobe = exp(-e * e);
	dh += -2.0 * e / rim_w * rim_h * lobe;



























	vec2 slope = -dh * vec2(out_dir.x, -out_dir.y) * crater_relief
			* (1.0 - 0.45 * crater_close);
	if (crater_slope_cap > 0.0) {
		float sl = length(slope) / crater_slope_cap;
		slope *= inversesqrt(1.0 + sl * sl);
	}






	float sharp = smoothstep(1.2, 3.0, rad * crater_px / (crater_half * 2.0));
	slope *= sharp;
	float ang = atan(out_dir.y, out_dir.x);
	float nr = floor(crater_rays + 0.5);
	float rays = 0.5 + 0.5 * sin(ang * nr + seed * 41.0);
	rays = pow(rays, crater_ray_sharp);
	rays *= 0.30 + 0.70 * (fbm2(wp.xz * crater_ray_break) * 0.5 + 0.5);
	rays = mix(0.45, rays, sharp);




	float reach = a + crater_ejecta * (0.35 + 0.65 * dev);
	float spray = smoothstep(a * 0.86, a * 1.06, q)
			* (1.0 - smoothstep(reach * 0.55, reach, q));
	spray *= mix(0.10, 1.0, rays);


	float clod = 0.0;
	float dust = 0.0;
	if (crater_clods > 0.0) {


		float throw_r = max(crater_clods * (0.45 + 0.55 * dev), 0.02);
		float t = clamp((q - a * 0.90) / throw_r, 0.0, 1.0);


		float keep = 1.0 - smoothstep(crater_q_max * 0.78, crater_q_max * 0.97, q_raw);


		float lumps = fbm2(wp.xz * 0.55 + vec2(seed * 37.0, seed * 11.0)) * 0.5 + 0.5;
		float dens = (1.0 - t) * (1.0 - t) * mix(0.50, 1.30, lumps)
				* mix(0.75, 1.0, rays) * keep;


		float cn = vnoise(wp.xz * crater_clod_scale) * 0.62
				+ vnoise(wp.xz * crater_clod_scale * 2.37 + vec2(7.1, -3.3)) * 0.38;
		clod = smoothstep(1.0 - dens, 1.0 - dens + 0.16, cn) * (1.0 - bowl);

		dust = (1.0 - smoothstep(0.0, 1.0, t * 0.8)) * keep * (1.0 - bowl)
				* mix(0.55, 1.0, lumps) * crater_dust;
	}


	float grain = fbm2(wp.xz * crater_grain_scale);
	vec3 lum_w = vec3(0.2126, 0.7152, 0.0722);
	vec3 tint = mix(crater_tint, vec3(dot(crater_tint, lum_w)), 0.65 * crater_close);
	vec3 floor_tint = mix(crater_floor_tint, vec3(dot(crater_floor_tint, lum_w)),
			0.65 * crater_close);
	vec3 sub = alb * tint;


	alb = mix(alb, alb * floor_tint, bowl);
	alb = mix(alb, sub, bowl * smoothstep(0.10, 0.60, qa) * 0.85);
	alb *= 1.0 + grain * crater_grain * max(bowl, max(spray, clod));

	float burn = crater_scorch * dev
			* (1.0 - smoothstep(0.0, crater_scorch_reach, qa)) * bowl;
	alb *= mix(vec3(1.0), crater_scorch_tint, burn);
	alb = mix(alb, alb * crater_ejecta_tint, max(spray * crater_ejecta_amt, clod));
	alb = mix(alb, alb * crater_lighten, max(bowl, max(spray, clod)));







	grad = mix(grad, grad * crater_flatten, bowl);
	grad *= 1.0 + crater_ejecta_relief * spray * sharp;
	grad += slope;

	orm.g = mix(orm.g, 0.97, max(bowl, max(spray * 0.6, clod)) * crater_rough);
	orm.r = mix(orm.r, orm.r * (1.0 - crater_ao * (0.4 + 0.6 * dev)), sink);





	return vec3(min(1.0, bowl * (1.0 - crater_fill * sink)
			+ spray * crater_ray_sweep + clod * crater_clod_amt), lobe * dev, dust);
}
