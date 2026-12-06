shader_type canvas_item;
render_mode blend_mix, unshaded;














uniform sampler2D near_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D far_tex : filter_linear_mipmap, repeat_enable;
uniform vec2 board_lo = vec2(-360.0);
uniform vec2 board_hi = vec2(13800.0, 9320.0);
uniform float tile_m = 11000.0;
uniform float focus_m : hint_range(50.0, 6000.0) = 1500.0;
uniform vec2 lamp = vec2(6720.0, 4480.0);
uniform float lamp_r = 12000.0;
uniform float room_k : hint_range(0.0, 1.0) = 0.82;
uniform vec2 shadow_off = vec2(190.0, -60.0);
uniform float shadow_soft = 260.0;
uniform float shadow_k : hint_range(0.0, 1.0) = 0.62;
global uniform float campaign_night;
uniform vec3 lamp_tint : source_color = vec3(1.06, 0.97, 0.86);

varying vec2 fp;

void vertex() {
	fp = VERTEX;
}




uniform float bokeh_k : hint_range(0.0, 1.0) = 0.34;
uniform float bokeh_cell = 2400.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float sd_box(vec2 p, vec2 lo, vec2 hi) {
	vec2 c = (lo + hi) * 0.5;
	vec2 h = (hi - lo) * 0.5;
	vec2 d = abs(p - c) - h;
	return length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0);
}

void fragment() {
	vec2 uv = fp / tile_m;
	float d = sd_box(fp, board_lo, board_hi);
	float blur = smoothstep(0.0, focus_m, d);
	vec3 c = mix(texture(near_tex, uv).rgb, texture(far_tex, uv).rgb, blur);
	float l = length(fp - lamp) / lamp_r;
	float light = mix(1.0, 1.0 - room_k, smoothstep(0.30, 1.30, l));
	c *= light * lamp_tint;
	float sd = sd_box(fp - shadow_off, board_lo, board_hi);
	float sh = 1.0 - smoothstep(-shadow_soft * 0.25, shadow_soft, sd);
	c *= 1.0 - sh * shadow_k;
	c *= mix(0.55, 1.0, smoothstep(0.0, 70.0, d));
	if (blur > 0.02 && bokeh_k > 0.0) {
		vec2 g = fp / bokeh_cell;
		vec2 gi = floor(g);
		vec3 add = vec3(0.0);
		for (int j = -1; j <= 1; j++) {
			for (int i = -1; i <= 1; i++) {
				vec2 id = gi + vec2(float(i), float(j));
				float h = hash(id);
				if (h > 0.24) continue;
				vec2 cc = (id + vec2(hash(id + 3.1), hash(id + 7.7))) * bokeh_cell;
				float coc = smoothstep(0.0, focus_m * 1.4, sd_box(cc, board_lo, board_hi));
				if (coc < 0.05) continue;
				float r = mix(90.0, 820.0, coc) * (0.75 + 0.5 * hash(id + 1.7));
				float q = length(fp - cc) / r;
				float coin = smoothstep(1.0, 0.965, q);
				float rim = smoothstep(0.86, 0.99, q) * coin;
				float e = (0.05 + 0.10 * hash(id + 5.3)) * coc;
				vec3 tint = mix(vec3(1.0, 0.82, 0.58), vec3(0.95, 0.90, 0.80), hash(id + 9.1));
				add += tint * e * (coin * 0.8 + rim * 0.3);
			}
		}
		float l2 = length(fp - lamp) / lamp_r;
		c += add * bokeh_k * mix(1.0, 0.35, smoothstep(0.4, 1.4, l2));
	}
	c = mix(c, c * vec3(0.42, 0.38, 0.36), campaign_night * campaign_night * 0.7);
	COLOR = vec4(c, 1.0) * COLOR;
}
