




shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_lambert_wrap, specular_schlick_ggx;

uniform sampler2D paper_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paper_back : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D paper_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paper_orm : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D photo : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D overprint : hint_default_black, filter_linear_mipmap_anisotropic, repeat_disable;
uniform bool has_photo = false;
uniform bool has_over = false;
uniform bool has_grid = true;

uniform vec4 photo_rect = vec4(-0.4, -0.4, 0.8, 0.8);

uniform vec4 board_rect = vec4(-0.4, -0.4, 0.8, 0.8);
uniform vec2 grid_n = vec2(5.0, 5.0);

uniform vec4 over_rect = vec4(-0.6, -0.47, 1.2, 0.94);


uniform vec3 lvl_lo = vec3(0.0);
uniform vec3 lvl_hi = vec3(1.0);
uniform float wb : hint_range(0.0, 1.0) = 0.05;

uniform vec4 play_rect = vec4(-1.0, -1.0, 2.0, 2.0);
uniform float beyond : hint_range(0.0, 1.0) = 0.36;

uniform float keep_colour : hint_range(0.0, 1.0) = 1.0;
uniform float contrast : hint_range(0.5, 2.0) = 1.20;
uniform float gamma : hint_range(0.5, 2.0) = 1.03;
uniform float ink : hint_range(0.0, 1.0) = 1.0;
uniform float floor_ink : hint_range(0.0, 0.5) = 0.03;
uniform vec3 ink_tint : source_color = vec3(1.0, 0.99, 0.97);



uniform float paper_mean = 0.736;
uniform float paper_through : hint_range(0.0, 1.0) = 0.40;





uniform float true_print : hint_range(0.0, 1.0) = 0.0;


uniform float t_exposure = 1.05;
uniform vec4 t_awp = vec4(1.25, 0.534111561, 1.025, 4.1405);
uniform float t_contrast = 1.06;
uniform float t_sat = 1.08;

uniform float paper_in : hint_range(0.0, 1.0) = 0.15;

uniform vec2 lamp_xz = vec2(0.0);
uniform float pool : hint_range(0.0, 1.0) = 0.18;
uniform vec3 line_ink : source_color = vec3(0.13, 0.11, 0.10);
uniform float fibre : hint_range(0.0, 1.0) = 0.6;
uniform float fold_lift : hint_range(0.0, 1.0) = 0.35;

uniform bool print_by_uv = false;
uniform vec4 uv_rect = vec4(0.04, 0.04, 0.92, 0.92);
uniform float uv_turn = 0.0;


varying vec3 wpos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}


float line(float d, float w) {
	float aa = max(fwidth(d), 1e-6);
	return 1.0 - smoothstep(w * 0.5 - aa * 0.5, w * 0.5 + aa * 0.75, abs(d));
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}




vec3 tone(vec3 lin) {
	vec3 img = pow(max(lin, vec3(0.0)), vec3(1.0 / 2.2));
	vec3 lw = vec3(0.299, 0.587, 0.114);
	vec3 per = (img - lvl_lo) / max(lvl_hi - lvl_lo, vec3(0.05));
	float l0 = dot(lvl_lo, lw);
	float l1 = dot(lvl_hi, lw);
	vec3 lum = (img - l0) / max(l1 - l0, 0.05);
	img = clamp(mix(lum, per, wb), 0.0, 1.0);
	float l = dot(img, lw);
	img = mix(vec3(l), img, keep_colour);
	img = pow(max(img, vec3(0.0)), vec3(gamma));
	img = (img - 0.5) * contrast + 0.5;
	return mix(vec3(floor_ink), vec3(1.0), clamp(img, 0.0, 1.0));
}

vec3 to_linear(vec3 s) {
	return pow(max(s, vec3(0.0)), vec3(2.2));
}

vec3 srgb_encode(vec3 c) {
	c = max(c, vec3(0.0));
	return mix(1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, 12.92 * c, lessThan(c, vec3(0.0031308)));
}

vec3 srgb_decode(vec3 c) {
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}




vec3 undo_display(vec3 p) {
	p = clamp(p, vec3(0.0), vec3(0.995));
	float m = (p.r + p.g + p.b) / 3.0;
	p = vec3(m) + (p - vec3(m)) / t_sat;
	p = vec3(0.5) + (p - vec3(0.5)) / t_contrast;
	vec3 y = srgb_decode(clamp(p, vec3(0.0), vec3(0.995)));

	const mat3 OUTSET_INV = mat3(vec3(0.570774517853, 0.130619007037, 0.089066981198),
		vec3(0.377615922296, 0.842960636634, 0.187404665216), vec3(0.051609559851, 0.026420356329, 0.723528353586));
	vec3 z = clamp(OUTSET_INV * y, vec3(1e-5), vec3(0.995));

	float c = t_awp.x;
	float toe_a = t_awp.y;
	float slope = t_awp.z;
	float w = t_awp.w;
	vec3 toe = pow(toe_a * z / (vec3(1.0) - z), vec3(1.0 / c));
	vec3 Y = z - 0.18;
	vec3 b = slope * (vec3(1.0) - Y / 0.82);
	float a = slope / w;
	vec3 sh = (-b + sqrt(b * b + 4.0 * a * Y)) / (2.0 * a) + 0.18;
	vec3 x = mix(sh, toe, vec3(lessThan(z, vec3(0.18))));
	const mat3 INSET_INV = mat3(vec3(2.114473394686, -0.370504268474, -0.165931397826),
		vec3(-1.027378469988, 1.552926184371, -0.254715527962), vec3(-0.087094924698, -0.182421915897, 1.420646925788));
	return max(INSET_INV * x, vec3(0.0)) / t_exposure;
}

void fragment() {
	vec3 orm = texture(paper_orm, UV).rgb;
	vec3 col;
	vec3 glow = vec3(0.0);
	if (FRONT_FACING) {
		vec3 paper = texture(paper_albedo, UV).rgb;

		float fib = vnoise(wpos.xz * 1400.0) * 0.55 + vnoise(wpos.xz * 3600.0) * 0.45;
		paper *= 1.0 + (fib - 0.5) * 0.07 * fibre;
		col = paper;





		vec2 nxy = texture(paper_normal, UV).rg * 2.0 - 1.0;
		float nz = sqrt(max(1.0 - dot(nxy, nxy), 0.0));
		float crease = clamp((1.0 - nz) * 7.0, 0.0, 1.0);
		float worn = 1.0 - fold_lift * crease;
		if (has_photo) {
			vec2 puv;
			bool in_print;
			if (print_by_uv) {
				vec2 uv = UV;
				if (uv_turn > 0.5) {
					uv = vec2(uv.y, 1.0 - uv.x);
				}
				puv = (uv - uv_rect.xy) / uv_rect.zw;
			} else {
				puv = (wpos.xz - photo_rect.xy) / photo_rect.zw;
			}
			in_print = puv.x >= 0.0 && puv.y >= 0.0 && puv.x <= 1.0 && puv.y <= 1.0;
			if (in_print) {
				vec3 img = tone(texture(photo, puv).rgb) * ink_tint;
				float k = ink * worn;
				if (!print_by_uv) {
					vec2 pq = wpos.xz - play_rect.xy;
					float in_play = step(0.0, min(pq.x, pq.y)) * step(0.0, min(play_rect.z - pq.x, play_rect.w - pq.y));
					k *= mix(beyond, 1.0, in_play);
				}


				vec3 sheet = pow(max(paper, vec3(0.0)), vec3(1.0 / 2.2)) / paper_mean;
				vec3 printed = to_linear(img * mix(vec3(1.0), sheet, paper_through));
				col = mix(paper, printed, k);
				if (true_print > 0.0) {


					vec3 own = srgb_encode(texture(photo, puv).rgb);
					own *= mix(vec3(1.0), sheet, paper_in);
					own *= 1.0 + (fib - 0.5) * 0.05 * fibre;
					own *= 1.0 - pool * smoothstep(0.22, 0.70, length(wpos.xz - lamp_xz));
					float tk = true_print * k;
					glow = undo_display(own) * tk;
					col *= 1.0 - tk;
				}
			}
		}
		if (has_grid && !print_by_uv) {
			vec2 q = wpos.xz - board_rect.xy;
			vec2 sz = board_rect.zw;

			float inside = step(0.0, min(q.x, q.y)) * step(0.0, min(sz.x - q.x, sz.y - q.y));
			vec2 o = vec2(max(-q.x, q.x - sz.x), max(-q.y, q.y - sz.y));
			float outer = length(max(o, vec2(0.0))) + min(max(o.x, o.y), 0.0);
			float ink_l = line(outer, 0.0011) + line(outer - 0.0024, 0.0004);

			vec2 cell = sz / grid_n;
			vec2 g = q / cell;
			vec2 gd = (fract(g + 0.5) - 0.5) * cell;
			float grid = (line(gd.x, 0.00035) * step(0.5, g.x) * step(g.x, grid_n.x - 0.5)
				+ line(gd.y, 0.00035) * step(0.5, g.y) * step(g.y, grid_n.y - 0.5)) * inside * 0.55;
			float out_top = step(-0.0055, q.y) * step(q.y, 0.0);
			float out_bot = step(sz.y, q.y) * step(q.y, sz.y + 0.0055);
			float out_l = step(-0.0055, q.x) * step(q.x, 0.0);
			float out_r = step(sz.x, q.x) * step(q.x, sz.x + 0.0055);
			float within_x = step(0.0, q.x) * step(q.x, sz.x);
			float within_y = step(0.0, q.y) * step(q.y, sz.y);
			float ticks = line(gd.x, 0.0005) * (out_top + out_bot) * within_x
				+ line(gd.y, 0.0005) * (out_l + out_r) * within_y;
			vec2 pq = wpos.xz - play_rect.xy;
			vec2 po = vec2(max(-pq.x, pq.x - play_rect.z), max(-pq.y, pq.y - play_rect.w));
			float pd = length(max(po, vec2(0.0))) + min(max(po.x, po.y), 0.0);
			float edge_l = line(pd, 0.00035) * 0.7 * inside;
			float a = clamp(ink_l + grid + ticks * 0.8 + edge_l, 0.0, 1.0) * worn;
			col = mix(col, col * line_ink * 1.6, a * 0.92);
		}
		if (has_over && !print_by_uv) {
			vec2 ouv = (wpos.xz - over_rect.xy) / over_rect.zw;
			float a = texture(overprint, ouv).r * worn;
			col = mix(col, col * line_ink * 1.6, a * 0.94);
		}
	} else {
		col = texture(paper_back, UV).rgb * 0.92;
	}
	ALBEDO = col;
	EMISSION = glow;

	ROUGHNESS = clamp(orm.g + 0.3, 0.78, 1.0);
	SPECULAR = 0.2;
	NORMAL_MAP = texture(paper_normal, UV).rgb;
	NORMAL_MAP_DEPTH = 1.15;

	BACKLIGHT = vec3(0.22, 0.17, 0.12);
}
