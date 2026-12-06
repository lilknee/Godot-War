shader_type spatial;
















render_mode blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled,
		specular_disabled, diffuse_lambert;

#include "res://shaders/explosion_sheet.gdshaderinc"

#include "res://shaders/style_regrade.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

uniform sampler2D data_tex : filter_linear;
uniform bool has_data = false;

uniform float fire_energy : hint_range(0.0, 8.0) = 2.4;



uniform float temp_cool = 1100.0;
uniform float temp_hot = 3600.0;





uniform float blackbody_mix : hint_range(0.0, 1.0) = 0.6;



uniform float fire_gamma : hint_range(1.0, 4.0) = 1.15;




uniform float cool_to : hint_range(0.0, 1.0) = 0.18;
uniform float cool_bias : hint_range(0.1, 4.0) = 1.4;

uniform vec3 smoke_tint : source_color = vec3(0.86, 0.85, 0.83);
uniform float density : hint_range(0.0, 3.0) = 1.0;


uniform float fire_alpha : hint_range(0.0, 1.0) = 1.0;




















uniform float alpha_lift : hint_range(0.2, 1.0) = 0.55;
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;




uniform float dissolve_soft : hint_range(0.05, 1.0) = 0.55;
uniform float dissolve_noise : hint_range(0.0, 1.0) = 0.7;
uniform float dissolve_scale : hint_range(1.0, 40.0) = 7.0;


uniform float edge_noise : hint_range(0.0, 1.0) = 0.5;
uniform float edge_scale : hint_range(1.0, 80.0) = 26.0;



uniform float edge_tear : hint_range(0.0, 1.0) = 0.0;
uniform vec2 noise_seed = vec2(0.0);






uniform float top_mask : hint_range(0.0, 1.0) = 0.0;
uniform float top_content : hint_range(0.0, 0.5) = 0.254;
uniform float top_jag : hint_range(0.0, 0.2) = 0.072;
uniform float top_feather : hint_range(0.001, 0.15) = 0.036;
uniform float top_scale : hint_range(1.0, 40.0) = 7.0;
uniform float top_start : hint_range(0.0, 0.9) = 0.24;


uniform float shade_noise : hint_range(0.0, 1.0) = 0.22;
uniform float shade_scale : hint_range(1.0, 40.0) = 5.0;



uniform float handoff_mix : hint_range(0.0, 1.0) = 0.0;
uniform float handoff_start : hint_range(0.0, 0.99) = 0.60;
uniform vec3 handoff_tint : source_color = vec3(1.0);







uniform float dark_lift : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dark_lift_tint : source_color = vec3(0.60, 0.55, 0.49);
uniform float soft_dist : hint_range(0.0, 8.0) = 1.6;












uniform float contact : hint_range(0.0, 1.0) = 0.34;





















uniform float occlude_dist : hint_range(0.05, 8.0) = 1.2;















uniform float ground_feather : hint_range(0.05, 4.0) = 0.85;






uniform float edge_wrap : hint_range(0.0, 1.0) = 0.0;






uniform float prelit : hint_range(0.0, 1.0) = 0.0;
uniform float prelit_level : hint_range(0.0, 1.5) = 0.8;
uniform float edge_wrap_lod : hint_range(0.0, 6.0) = 2.5;





uniform vec3 ground_tint : source_color = vec3(0.80, 0.70, 0.54);
uniform float ground_tint_mix : hint_range(0.0, 1.0) = 0.0;
uniform float ground_tint_height : hint_range(0.01, 20.0) = 2.0;








uniform float gs_on = 0.0;
uniform sampler2D gs_sheet : filter_linear, repeat_disable;
uniform vec4 gs_rect = vec4(-10.0, -10.0, 10.0, 10.0);
uniform float gs_ground_y = 0.0;
uniform float gs_reach = 6.0;
uniform vec3 gs_shade : source_color = vec3(0.55, 0.58, 0.66);

uniform vec2 gs_pivot = vec2(0.0);
uniform vec2 gs_turn_cs = vec2(1.0, 0.0);
uniform vec2 gs_axis = vec2(1.0, 0.0);
uniform float gs_inv_stretch = 1.0;


uniform float gs_layers = 0.0;
uniform float gs_ao = 0.0;









uniform bool has_depth = false;
uniform sampler2D smoke_depth : filter_linear;
uniform vec2 depth_range = vec2(0.0, 1.0);
uniform float depth_scale = 0.0;






uniform float depth_bias = 0.0;
uniform vec3 burst_ground = vec3(0.0);





uniform float room_on = 0.0;
uniform vec3 room_c = vec3(0.0);
uniform vec2 room_half = vec2(1e4);
uniform vec2 room_u = vec2(1.0, 0.0);
uniform vec2 room_y = vec2(-1e4, 1e4);
uniform float room_feather = 0.32;
uniform vec4 room_gap[6];
uniform vec4 room_gap_n[6];
uniform int room_gaps = 0;

uniform float room_debug = 0.0;






uniform float room_lay = 0.0;
uniform float room_clip = 0.0;
uniform float room_rag = 0.0;
uniform vec4 keep_box[6];
uniform vec4 keep_y[6];
uniform int keep_n = 0;





uniform float contact_h = 0.0;
uniform float contact_ragged : hint_range(0.0, 1.0) = 0.0;
uniform float contact_noise = 1.0;










uniform float deck_veil : hint_range(0.0, 1.0) = 0.0;
uniform float deck_veil_h : hint_range(0.0, 4.0) = 1.2;




















uniform float pm_srgb : hint_range(0.0, 1.0) = 0.0;

uniform float opacity : hint_range(0.0, 1.0) = 1.0;




uniform float border_feather : hint_range(0.0, 0.2) = 0.0;






uniform sampler2D soft_sheet : source_color, filter_linear;
uniform bool has_soft = false;
uniform float soft_feather : hint_range(0.0, 1.0) = 0.0;
uniform float soft_body : hint_range(0.05, 1.0) = 0.7;









uniform float sheet_aa : hint_range(0.0, 1.0) = 0.0;





uniform float sheet_sharpen : hint_range(0.0, 2.0) = 0.0;





















uniform float plate_metres = 8.6;
uniform float detail_gain : hint_range(0.0, 2.0) = 0.85;

uniform float detail_cycles : hint_range(0.05, 4.0) = 0.62;




uniform float detail_relief : hint_range(0.0, 3.0) = 1.15;


uniform float detail_bite : hint_range(0.0, 1.0) = 0.28;



uniform float detail_rise : hint_range(0.0, 2.0) = 0.42;




uniform float normal_strength : hint_range(0.0, 2.0) = 0.85;



uniform float light_wrap : hint_range(0.0, 1.0) = 0.55;


uniform float scatter_gain : hint_range(0.0, 4.0) = 1.6;
uniform float scatter_sharp : hint_range(1.0, 16.0) = 4.0;










uniform float grow = 1.0;
uniform vec2 grow_at = vec2(0.5, 0.0);
uniform float grow_r = 0.0;
uniform float grow_edge : hint_range(0.05, 1.0) = 0.6;
uniform float grow_mask : hint_range(0.0, 1.0) = 1.0;





uniform float heat_scale : hint_range(0.0, 1.0) = 1.0;

varying float v_scatter;
varying float v_heat;

void vertex() {


	if (billboard) {
		MODELVIEW_MATRIX = billboard_mv(VIEW_MATRIX, INV_VIEW_MATRIX, MODEL_MATRIX, 1.0, upright);
	}













	if (room_on > 0.5 && room_lay > 0.5) {
		vec4 vp = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		float wy = (INV_VIEW_MATRIX * vp).y;
		bool whole = room_lay > 1.5 && PROJECTION_MATRIX[3][3] > 0.5;


		float lay_y = whole ? room_y.y - 0.05 : room_y.x + 0.25;
		if (wy < lay_y || whole) {
			if (PROJECTION_MATRIX[3][3] > 0.5) {

				vp.z += (lay_y - wy) / max(-(INV_VIEW_MATRIX * vec4(0.0, 0.0, -1.0, 0.0)).y, 0.05);
			} else {

				float cam_y = INV_VIEW_MATRIX[3].y;
				vp.xyz *= clamp((lay_y - cam_y) / min(wy - cam_y, -1e-4), 0.0, 1.0);
			}
			VERTEX = (inverse(MODELVIEW_MATRIX) * vp).xyz;
		}
	}
}




float room_mask(vec3 w) {
	vec2 d = w.xz - room_c.xz;
	vec2 q = vec2(dot(d, room_u), dot(d, vec2(-room_u.y, room_u.x)));
	vec2 e = room_half - abs(q);
	float f = max(room_feather, 0.02);

	if (room_rag > 0.001) {
		e -= vec2((fbm(vec2(w.x + w.z, w.y) * 1.3 + noise_seed) - 0.42) * 2.0 * room_rag);
	}
	float k = smoothstep(-0.25 * f, f, min(e.x, e.y));
	for (int i = 0; i < room_gaps; i++) {
		vec4 g = room_gap[i];
		vec4 gn = room_gap_n[i];
		vec2 r = w.xz - g.xy;
		vec2 n = gn.xy;
		float out_m = dot(r, n);
		float side = abs(dot(r, vec2(-n.y, n.x)));
		float wide = g.z + max(out_m, 0.0) * 0.45;
		float m = (1.0 - smoothstep(wide - 0.12, wide + 0.3, side))
				* (1.0 - smoothstep(0.15 * g.w, g.w, out_m))
				* smoothstep(gn.z - 0.25, gn.z + 0.15, w.y)
				* (1.0 - smoothstep(gn.w - 0.15, gn.w + 0.35, w.y))
				* smoothstep(-0.6, -0.1, out_m);
		k = max(k, m);
	}
	k *= smoothstep(room_y.x - 0.3, room_y.x + 0.05, w.y);
	k *= 1.0 - smoothstep(room_y.y - f, room_y.y + 0.05, w.y);
	return k;
}



vec2 room_span(vec3 p, vec3 d, float wider) {
	vec2 o2 = p.xz - room_c.xz;
	vec2 v2 = vec2(-room_u.y, room_u.x);
	vec3 o = vec3(dot(o2, room_u), p.y, dot(o2, v2));
	vec3 r = vec3(dot(d.xz, room_u), d.y, dot(d.xz, v2));
	vec3 lo = vec3(-room_half.x - wider, room_y.x - 0.35, -room_half.y - wider);
	vec3 hi = vec3(room_half.x + wider, room_y.y + 0.1, room_half.y + wider);
	r = mix(r, vec3(1e-5), lessThan(abs(r), vec3(1e-5)));
	vec3 a = (lo - o) / r;
	vec3 b = (hi - o) / r;
	vec3 n = min(a, b);
	vec3 x = max(a, b);
	return vec2(max(n.x, max(n.y, n.z)), min(x.x, min(x.y, x.z)));
}



float keep_mask(vec3 w) {
	float k = 1.0;
	for (int i = 0; i < keep_n; i++) {
		vec2 e = keep_box[i].zw - abs(w.xz - keep_box[i].xy);
		float in_h = smoothstep(-0.30, 0.10, min(e.x, e.y));
		float in_y = smoothstep(keep_y[i].x - 0.2, keep_y[i].x + 0.2, w.y)
				* (1.0 - smoothstep(keep_y[i].y - 0.4, keep_y[i].y + 0.4, w.y));
		k *= 1.0 - in_h * in_y;
	}
	return k;
}



float keep_look(vec3 s) {
	float k = 1.0;
	for (int i = 0; i < keep_n; i++) {
		vec2 e = keep_box[i].zw - abs(s.xz - keep_box[i].xy);
		float in_h = smoothstep(-0.10, 0.14, min(e.x, e.y));
		float in_y = smoothstep(keep_y[i].x, keep_y[i].x + 0.4, s.y)
				* (1.0 - smoothstep(keep_y[i].y - 0.2, keep_y[i].y + 0.4, s.y));
		k *= 1.0 - keep_y[i].z * in_h * in_y;
	}
	return k;
}





vec3 ground_shadow_at(vec3 w) {
	vec2 v = w.xz - gs_pivot;
	v = vec2(v.x * gs_turn_cs.x - v.y * gs_turn_cs.y, v.x * gs_turn_cs.y + v.y * gs_turn_cs.x);
	v += gs_axis * (max(dot(v, gs_axis), 0.0) * (gs_inv_stretch - 1.0));
	vec2 uv = (gs_pivot + v - gs_rect.xy) / max(gs_rect.zw - gs_rect.xy, vec2(1e-3));
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0)
			* (1.0 - step(gs_reach, abs(w.y - gs_ground_y)));
	float n = grid.x * grid.y;
	float pos = cell_pos >= 0.0 ? min(cell_pos, n - 1.0)
		: pow(clamp(progress, 0.0, 1.0), 1.0 / ease) * (n - 1.0);
	float k0 = floor(pos);
	float k1 = min(k0 + 1.0, n - 1.0);
	float s = mix(texture(gs_sheet, cell_uv(uv, k0)).r,
			texture(gs_sheet, cell_uv(uv, k1)).r, pos - k0);
	vec2 e = min(uv, 1.0 - uv);
	float feather = smoothstep(0.0, 0.03, min(e.x, e.y));
	vec3 m = mix(vec3(1.0), gs_shade,
			clamp(s * (1.0 - dissolve) * feather * inside, 0.0, 1.0));
	if (gs_layers > 0.5 && gs_ao > 0.001) {
		vec2 uv_g = (w.xz - gs_rect.xy) / max(gs_rect.zw - gs_rect.xy, vec2(1e-3));
		float in_g = step(0.0, uv_g.x) * step(uv_g.x, 1.0) * step(0.0, uv_g.y) * step(uv_g.y, 1.0)
				* (1.0 - step(gs_reach, abs(w.y - gs_ground_y)));
		float g = mix(texture(gs_sheet, cell_uv(uv_g, k0)).g,
				texture(gs_sheet, cell_uv(uv_g, k1)).g, pos - k0);
		vec2 e_g = min(uv_g, 1.0 - uv_g);
		float f_g = smoothstep(0.0, 0.03, min(e_g.x, e_g.y));
		m *= 1.0 - clamp(g * gs_ao * (1.0 - dissolve) * f_g * in_g, 0.0, 1.0) * 0.6;
	}
	return m;
}

vec3 srgb_encode(vec3 c) {
	c = clamp(c, 0.0, 1.0);
	return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
}

vec3 srgb_decode(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}




vec4 sheet_cell(vec2 c, vec2 dx, vec2 dy, bool aa, bool wide) {
	if (!aa) {
		return texture(sheet, c);
	}
	if (!wide) {
		return 0.25 * (textureLod(sheet, c - dx * 0.125 - dy * 0.375, 0.0)
				+ textureLod(sheet, c + dx * 0.375 - dy * 0.125, 0.0)
				+ textureLod(sheet, c + dx * 0.125 + dy * 0.375, 0.0)
				+ textureLod(sheet, c - dx * 0.375 + dy * 0.125, 0.0));
	}

	vec4 acc = vec4(0.0);
	for (int j = 0; j < 4; j++) {
		for (int i = 0; i < 4; i++) {
			vec2 o = vec2(float(i) - 1.5, float(j) - 1.5) * 0.25;
			acc += textureLod(sheet, c + dx * o.x + dy * o.y, 0.0);
		}
	}
	return acc * 0.0625;
}




vec4 sheet_pair(vec2 uv0, vec2 uv1, float u, vec2 dx, vec2 dy, bool aa, bool wide) {
	if (u <= 0.0) {
		return sheet_cell(uv0, dx, dy, aa, wide);
	}
	if (u >= 1.0) {
		return sheet_cell(uv1, dx, dy, aa, wide);
	}
	return mix(sheet_cell(uv0, dx, dy, aa, wide), sheet_cell(uv1, dx, dy, aa, wide), u);
}

vec4 soft_pair(vec2 uv0, vec2 uv1, float u) {
	if (u <= 0.0) {
		return texture(soft_sheet, uv0);
	}
	if (u >= 1.0) {
		return texture(soft_sheet, uv1);
	}
	return mix(texture(soft_sheet, uv0), texture(soft_sheet, uv1), u);
}

vec4 data_pair(vec2 uv0, vec2 uv1, float u) {
	if (u <= 0.0) {
		return texture(data_tex, uv0);
	}
	if (u >= 1.0) {
		return texture(data_tex, uv1);
	}
	return mix(texture(data_tex, uv0), texture(data_tex, uv1), u);
}

void fragment() {
	vec2 uv = rolled(UV);




	float grow_in = 1.0;
	if (grow < 0.999) {
		uv = grow_at + (uv - grow_at) / max(grow, 0.01);
		grow_in = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
		uv = clamp(uv, 0.0, 1.0);
	}


	vec2 nuv = aspect_uv(uv);
	vec2 uv0;
	vec2 uv1;
	float u;
	sheet_frames(uv, uv0, uv1, u);


	vec2 fdx = dFdx(uv) / grid;
	vec2 fdy = dFdy(uv) / grid;
	vec2 tsz = vec2(textureSize(sheet, 0));
	float fp = max(length(fdx * tsz), length(fdy * tsz));


	float room_front = -1e9;
	if (room_clip > 0.0) {
		vec3 rp = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		vec3 rd = PROJECTION_MATRIX[3][3] > 0.5 ? -INV_VIEW_MATRIX[2].xyz : normalize(rp - INV_VIEW_MATRIX[3].xyz);
		vec2 sp = room_span(rp, rd, room_clip);
		if (sp.x > sp.y) {
			discard;
		}
		vec2 si = room_span(rp, rd, 0.0);
		if (si.x <= si.y) {
			room_front = VERTEX.z + (VIEW_MATRIX * vec4(rd, 0.0)).z * si.x;
		}
	}
	vec4 tex = sheet_pair(uv0, uv1, u, fdx, fdy, sheet_aa > 0.0 && fp > 1.0, fp > 2.5);





	if (has_soft) {
		vec4 st = soft_pair(uv0, uv1, u);
		float w = soft_feather * (1.0 - smoothstep(0.0, soft_body, st.a));
		float sh = sheet_sharpen * smoothstep(0.9, 2.2, fp) * smoothstep(0.1, 0.5, tex.a);
		if (sh > 0.0) {
			vec3 s0 = tex.rgb / max(tex.a, 1e-4);
			vec3 s1 = st.rgb / max(st.a, 1e-4);
			tex.rgb = clamp(s0 + (s0 - s1) * sh, 0.0, 1.0) * tex.a;
		}
		tex = mix(tex, st, w);
	}




	if (tex.a <= 0.0) {
		discard;
	}
























	vec3 straight = clamp(tex.rgb / max(tex.a, 1e-4), 0.0, 1.0);


	if (pm_srgb > 0.0) {
		straight = mix(straight, srgb_decode(clamp(srgb_encode(tex.rgb) / max(tex.a, 1e-4),
				0.0, 1.0)), pm_srgb);
	}

	float heat;
	vec3 nrm = vec3(0.0, 0.0, 1.0);
	float scatter;
	if (has_data) {
		vec4 d = data_pair(uv0, uv1, u);
		heat = d.b;
		scatter = d.a;
		nrm.xy = (d.rg * 2.0 - 1.0) * normal_strength;
		nrm.z = sqrt(max(1.0 - dot(nrm.xy, nrm.xy), 1e-4));
	} else {





		float lum = max(max(straight.r, straight.g), straight.b);
		float sat = (lum - min(min(straight.r, straight.g), straight.b)) / max(lum, 1e-4);
		heat = max(smoothstep(0.72, 0.92, lum), smoothstep(0.10, 0.34, sat * lum) * 0.78);
		scatter = 1.0 - tex.a;
	}
	heat *= heat_scale;

	heat *= mix(1.0, cool_to, pow(clamp(progress, 0.0, 1.0), cool_bias));













	vec3 bb = blackbody(mix(temp_cool, temp_hot, heat));

	bb = pow(bb, vec3(2.2));
	float bright = max(max(straight.r, straight.g), straight.b);
	vec3 flame = mix(straight, bb * bright, blackbody_mix);
	flame *= fire_energy * pow(heat, fire_gamma);




	vec3 smoke = style_regrade(straight, 1.0, regrade) * smoke_tint;



	if (shade_noise > 0.001) {
		smoke *= 1.0 + (fbm(nuv * shade_scale + vec2(7.1, 2.3) + noise_seed)
				- 0.5) * 2.0 * shade_noise;
	}
	float handoff = smoothstep(handoff_start, 1.0, progress) * handoff_mix;
	smoke *= mix(vec3(1.0), handoff_tint, handoff);




	if (dark_lift > 0.001) {
		vec3 lum_w = vec3(0.2126, 0.7152, 0.0722);
		float lit = dot(smoke, lum_w);
		float grey = max(dot(dark_lift_tint, lum_w), 1e-3);
		smoke = mix(smoke, dark_lift_tint, dark_lift * (1.0 - smoothstep(0.0, grey, lit)));
	}






	float a = pow(clamp(tex.a, 0.0, 1.0), alpha_lift) * mix(density, fire_alpha, heat);


	if (border_feather > 0.0) {
		vec2 e = min(uv, 1.0 - uv) * vec2(cell_aspect, 1.0);
		a *= smoothstep(0.0, border_feather, e.x) * smoothstep(0.0, border_feather, e.y);
	}





	a *= grow_in;
	if (grow_r > 0.0) {
		vec2 gm = (uv - grow_at) * vec2(cell_aspect, 1.0) * plate_metres / grow_r;
		float gr = length(gm) * (1.0 + (fbm(gm * 2.3 + noise_seed * 0.61) - 0.5) * 0.9);
		a *= mix(1.0, 1.0 - smoothstep(1.0 - grow_edge, 1.0, gr), grow_mask);
	}








	float rim = (1.0 - smoothstep(0.06, 0.92, a)) * edge_noise;
	if (rim > 0.001) {
		a *= mix(1.0, 0.35 + 0.9 * fbm(nuv * edge_scale
				+ vec2(3.7, 1.9) + noise_seed), rim);
	}
	if (edge_tear > 0.001) {
		float coarse = fbm(nuv * edge_scale * 0.19 + noise_seed * 0.71);
		float grain = fbm(nuv * edge_scale * 0.83 + noise_seed * -1.37);
		float torn = smoothstep(0.22, 0.73, coarse * 0.68 + grain * 0.32);
		float fringe = (1.0 - smoothstep(0.14, 0.78, a)) * edge_tear;
		a *= mix(1.0, torn, fringe);
	}






	if (top_mask > 0.001) {
		float top_coarse = fbm(vec2(uv.x * top_scale + noise_seed.x * 0.37,
				noise_seed.y * 0.53));
		float top_fine = fbm(vec2(uv.x * top_scale * 3.7 - noise_seed.y * 0.61,
				uv.y * 2.1 + noise_seed.x * 0.29));
		float boundary = top_content
				+ (top_coarse - 0.5) * top_jag * 1.55
				+ (top_fine - 0.5) * top_jag * 0.45;
		float width_noise = fbm(vec2(uv.x * top_scale * 1.9 + noise_seed.y,
				noise_seed.x - 4.7));
		float feather = top_feather * mix(0.48, 1.65, width_noise);
		float signed_edge = uv.y - boundary;
		float top_shape = smoothstep(-feather, feather, signed_edge);
		float tear_zone = 1.0 - smoothstep(feather * 0.6, feather * 2.8,
				abs(signed_edge));
		float edge_grain = smoothstep(0.20, 0.74,
				fbm(uv * top_scale * 4.6 + noise_seed * -0.83));
		top_shape *= mix(1.0, edge_grain, tear_zone * 0.62);
		float late = smoothstep(top_start, min(top_start + 0.20, 0.99), progress);
		float smoke_only = (1.0 - smoothstep(0.08, 0.46, heat)) * late * top_mask;
		a *= mix(1.0, top_shape, smoke_only);
	}


	if (dissolve > 0.001) {


		float n = fbm(nuv * dissolve_scale + noise_seed * 0.43) * 0.72
				+ fbm(nuv * dissolve_scale * 3.1 + vec2(11.3, 5.1)
						- noise_seed * 0.91) * 0.28;


		float cut = dissolve * (1.0 + dissolve_soft + dissolve_noise)
				- n * dissolve_noise;
		a *= smoothstep(cut, cut + dissolve_soft, a);
	}

	if (detail_gain > 0.001) {


		vec2 duv = nuv * (plate_metres * detail_cycles);
		duv.y -= progress * detail_rise * plate_metres * detail_cycles * 0.22;
		float e = 0.55;
		float n0 = fbm(duv);



		float nx = fbm(duv + vec2(e, 0.0)) - n0;
		float ny = fbm(duv + vec2(0.0, e)) - n0;





		float px = max(fwidth(duv.x), fwidth(duv.y));
		float legible = 1.0 - smoothstep(0.35, 1.0, px);




		float body = smoothstep(0.10, 0.42, a) * (1.0 - smoothstep(0.10, 0.55, heat));
		float g = detail_gain * legible * body;

		nrm.xy += vec2(nx, ny) * (detail_relief * g * 5.5);
		nrm.z = sqrt(max(1.0 - dot(nrm.xy, nrm.xy), 1e-4));
		nrm = normalize(nrm);
		a *= 1.0 + (n0 - 0.5) * 2.0 * detail_bite * g;
		a = clamp(a, 0.0, 1.0);
	}

	float d = texture(depth_tex, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;


	float smoke_z = VERTEX.z;
	vec3 smoke_view = VERTEX;
	if (has_depth) {
		float dd = u <= 0.0 ? texture(smoke_depth, uv0).r
				: (u >= 1.0 ? texture(smoke_depth, uv1).r
				: mix(texture(smoke_depth, uv0).r, texture(smoke_depth, uv1).r, u));
		float d_sim = mix(depth_range.x, depth_range.y, dd);
		float plane_z = (VIEW_MATRIX * vec4(burst_ground, 1.0)).z;
		smoke_z = plane_z - d_sim * depth_scale + depth_bias;


		smoke_view = PROJECTION_MATRIX[3][3] > 0.5 ? vec3(VERTEX.xy, smoke_z)
				: VERTEX * (smoke_z / min(VERTEX.z, -1e-4));
	}




	if (room_clip > 0.0) {
		vec3 sw2 = (INV_VIEW_MATRIX * vec4(smoke_view, 1.0)).xyz;
		float y1 = clamp(sw2.y, room_y.x + 0.25, room_y.y - 0.12);
		if (PROJECTION_MATRIX[3][3] > 0.5) {
			smoke_view.z += (y1 - sw2.y) / max(INV_VIEW_MATRIX[2].y, 0.15);
		} else {
			float eye_y = INV_VIEW_MATRIX[3].y;
			smoke_view *= clamp((y1 - eye_y) / min(sw2.y - eye_y, -1e-4), 0.2, 3.0);
		}
		smoke_z = max(smoke_view.z, min(room_front - 0.6, smoke_view.z + 2.4));
	}












	float up = clamp(UV.y, 0.0, 1.0);



	float scene_d = -view.z;
	if (deck_veil > 0.0) {
		vec3 sw = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
		vec3 fw = normalize((INV_VIEW_MATRIX * vec4(0.0, 0.0, -1.0, 0.0)).xyz);
		float hs = sw.y - burst_ground.y;
		scene_d += deck_veil * (1.0 - smoothstep(deck_veil_h, deck_veil_h + 0.8, hs))
				* max(hs, 0.0) / max(-fw.y, 0.05);
	}
	float soft = proximity(scene_d, -smoke_z, soft_dist);










	float guard = pow(clamp(up, 0.0, 1.0), max(contact, 0.05) * 4.0);
	float inter = mix(1.0, soft, guard);



	float occl = smoothstep(-occlude_dist, 0.0, -view.z + smoke_z);





	float above = (has_depth ? (INV_VIEW_MATRIX * vec4(smoke_view, 1.0)).y
			: (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y) - burst_ground.y;
	float ground = smoothstep(0.0, max(ground_feather, 1e-3), above);
	float k = fade * inter * occl * ground;

	float rm = 1.0;
	if (room_on > 0.5) {
		rm = room_mask((INV_VIEW_MATRIX * vec4(smoke_view, 1.0)).xyz);
		if (room_debug < 0.5) {
			k *= rm;
		}
	}

	if (keep_n > 0) {
		k *= keep_mask((INV_VIEW_MATRIX * vec4(smoke_view, 1.0)).xyz);
		k *= keep_look((INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz);
	}



	if (contact_h > 0.001) {
		float gap = max(scene_d + smoke_z, 0.0);
		vec3 fwd = normalize((INV_VIEW_MATRIX * vec4(0.0, 0.0, -1.0, 0.0)).xyz);
		float h = gap * max(-fwd.y, 0.05);


		if (h < contact_h * (0.85 + contact_ragged)) {
			vec3 pw = (INV_VIEW_MATRIX * vec4(smoke_view, 1.0)).xyz;
			float nz = fbm(pw.xz / max(contact_noise, 0.05)) - 0.5;
			k *= smoothstep(0.15, 0.85, h / contact_h + nz * 2.0 * contact_ragged);
		}
	}

	if (ground_tint_mix > 0.001) {
		float low = 1.0 - smoothstep(0.0, max(ground_tint_height, 1e-3), above);
		smoke = mix(smoke, ground_tint, ground_tint_mix * low * low);
	}

	ALPHA = clamp(a, 0.0, 1.0) * k * opacity;









	ALBEDO = smoke * (1.0 - heat) * ALPHA;
	EMISSION = flame * ALPHA;







	float w = edge_wrap * (1.0 - clamp(ALPHA, 0.0, 1.0));
	if (edge_wrap > 0.001 && w * ALPHA > 0.0005) {
		vec3 behind = textureLod(screen_tex, SCREEN_UV, edge_wrap_lod).rgb;

		if (gs_on > 0.5) {
			behind *= ground_shadow_at((INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz);
		}
		ALBEDO *= 1.0 - w;
		EMISSION += behind * w * (1.0 - heat) * ALPHA;
	}
	NORMAL = normalize(TANGENT * nrm.x + BINORMAL * nrm.y + NORMAL * nrm.z);
	v_scatter = scatter;
	v_heat = heat;
	if (room_debug > 0.5 && room_on > 0.5) {
		ALBEDO = vec3(0.0);
		EMISSION = vec3(1.0 - rm, rm, 0.0) * ALPHA;
	}
}

void light() {
	vec3 n = normalize(NORMAL);
	vec3 l = normalize(LIGHT);

	float ndl = dot(n, l);
	float wrap = clamp((ndl + light_wrap) / (1.0 + light_wrap), 0.0, 1.0);
	wrap = mix(wrap, prelit_level, prelit);



	float phase = clamp(dot(l, -normalize(VIEW)), 0.0, 1.0);
	float through = pow(phase, scatter_sharp) * v_scatter * scatter_gain * (1.0 - prelit);


	DIFFUSE_LIGHT += ALBEDO * (wrap + through) * LIGHT_COLOR * ATTENUATION;
}
