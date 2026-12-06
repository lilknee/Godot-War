














uniform sampler2D rock_cap_albedo : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_cap_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

group_uniforms rock_ground;

uniform float rock_m = 7.0;
uniform float scree_m = 2.4;


uniform vec3 rock_lit : source_color = vec3(0.80, 0.66, 0.50);
uniform vec3 rock_shade : source_color = vec3(0.45, 0.34, 0.24);
uniform float rock_palette : hint_range(0.0, 1.0) = 0.85;

uniform float rock_share : hint_range(0.0, 1.0) = 0.68;
uniform float rock_edge : hint_range(0.02, 0.6) = 0.1;
uniform float rock_lip : hint_range(0.0, 1.0) = 0.55;

uniform float scree_drift : hint_range(0.0, 1.0) = 0.55;

uniform float rock_rag : hint_range(0.0, 0.6) = 0.24;



uniform bool ruin_apron_on = false;
uniform sampler2D ruin_apron_map : hint_default_black, filter_linear, repeat_disable;
uniform float ruin_apron_bare : hint_range(0.0, 1.0) = 0.74;
uniform float ruin_apron_tread : hint_range(0.0, 1.0) = 0.6;
uniform float ruin_apron_grit : hint_range(0.0, 1.0) = 0.65;
group_uniforms;


vec3 rg_stone(vec3 tex) {
	float l = dot(tex, vec3(0.299, 0.587, 0.114));
	vec3 pal = mix(rock_shade, rock_lit, smoothstep(0.03, 0.42, l));
	return mix(tex, pal, rock_palette);
}

vec2 rg_turn(vec2 p, float a) {
	return vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a));
}






void rock_bed(vec3 wp, vec4 w, float track, inout vec3 alb, inout vec3 gnm, inout vec3 orm, out float sand_cap,
		out float rock_amt) {
	vec2 xz = wp.xz;

	float rag = (fbm2(xz / 3.7 + vec2(2.1, 7.7)) * 0.7 + fbm2(xz / 1.1 + vec2(5.3, 1.1)) * 0.3) * rock_rag;
	float lip = clamp(w.r * 1.3 + rag - 0.15, 0.0, 1.0);
	float top = smoothstep(0.25, 0.75, w.g + rag);
	float scree = smoothstep(0.2, 0.8, w.b + rag * 1.6);

	vec2 r1 = xz / rock_m;
	vec2 r2 = rg_turn(xz, -1.21) / (rock_m * 1.9) + vec2(0.61, 0.29);
	float rm = smoothstep(-0.25, 0.35, fbm2(xz / 23.0 + vec2(1.7, 9.4)));
	vec3 rock = rg_stone(mix(texture(rock_cap_albedo, r1).rgb, texture(rock_cap_albedo, r2).rgb, rm));
	vec3 rock_n = mix(texture(rock_cap_normal, r1).rgb, texture(rock_cap_normal, r2).rgb, rm) * 2.0 - 1.0;


	float n1 = fbm2(xz / 15.0) * 0.65 + fbm2(xz / 4.7 + vec2(3.7, 8.1)) * 0.35;
	float rk = max(smoothstep(rock_share - rock_edge, rock_share + rock_edge, n1 * 0.5 + 0.5 + lip * rock_lip), lip);
	rk *= 1.0 - track * 0.9;
	vec3 top_bed = mix(alb, rock, rk);
	vec3 top_n = mix(gnm, rock_n, rk);

	vec2 s1 = rg_turn(xz, 0.37) / scree_m;
	vec3 stones = rg_stone(texture(rock_cap_albedo, s1).rgb) * 0.92;
	vec3 stones_n = texture(rock_cap_normal, s1).rgb * 2.0 - 1.0;

	float t_w = max(top, lip);
	float s_w = scree * (1.0 - t_w) * (1.0 - track * 0.85);
	alb = mix(mix(alb, stones, s_w), top_bed, t_w);
	gnm = normalize(mix(mix(gnm, stones_n, s_w), top_n, t_w));
	orm.g = mix(orm.g, 0.86, max(t_w * rk, s_w * 0.7));

	sand_cap = mix(mix(1.0, scree_drift, s_w), 1.0 - rk, t_w);
	rock_amt = max(t_w, s_w);
}
