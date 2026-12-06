shader_type canvas_item;
render_mode blend_disabled, unshaded;


















































uniform sampler2D screen_tex : hint_screen_texture, repeat_disable,
		filter_linear_mipmap;






uniform float film_amount : hint_range(0.0, 1.0) = 0.0;


uniform float film_zoom : hint_range(0.0, 1.0) = 0.0;

uniform float film_punch : hint_range(1.0, 4.0) = 1.9;



uniform float exposure : hint_range(0.2, 2.5) = 1.0;
uniform float contrast : hint_range(0.4, 2.2) = 1.0;



uniform float pivot : hint_range(0.1, 0.8) = 0.38;
uniform float film_gamma : hint_range(0.5, 2.0) = 1.0;
uniform float saturation : hint_range(0.0, 2.0) = 1.0;





uniform vec3 lift_col : source_color = vec3(0.5);
uniform float lift_amt : hint_range(0.0, 1.0) = 0.0;
uniform vec3 mid_col : source_color = vec3(0.5);
uniform float mid_amt : hint_range(0.0, 1.0) = 0.0;
uniform vec3 gain_col : source_color = vec3(0.5);
uniform float gain_amt : hint_range(0.0, 1.0) = 0.0;





uniform float bleach : hint_range(0.0, 1.0) = 0.0;



uniform float crush : hint_range(0.0, 0.35) = 0.0;
uniform float fade : hint_range(0.0, 0.6) = 0.0;
uniform vec3 fade_col : source_color = vec3(0.34, 0.31, 0.27);
















uniform float halation : hint_range(0.0, 2.5) = 0.0;
uniform vec3 halation_tint : source_color = vec3(1.0, 0.62, 0.36);
uniform float halation_at : hint_range(0.0, 1.0) = 0.30;
uniform float halation_lod : hint_range(2.0, 7.0) = 4.6;






uniform float streak : hint_range(0.0, 2.5) = 0.0;
uniform vec3 streak_tint : source_color = vec3(0.62, 0.78, 1.0);
uniform float streak_at : hint_range(0.0, 1.0) = 0.74;
uniform float streak_len : hint_range(0.0, 0.25) = 0.075;
uniform float streak_angle : hint_range(-1.6, 1.6) = 0.0;





uniform float veil : hint_range(0.0, 0.6) = 0.0;
uniform float veil_lod : hint_range(3.0, 8.0) = 6.5;



uniform float grain : hint_range(0.0, 1.0) = 0.0;



uniform float grain_size : hint_range(0.7, 6.0) = 1.6;




uniform float grain_shadow : hint_range(0.0, 3.0) = 1.4;
uniform float grain_chroma : hint_range(0.0, 1.0) = 0.22;




uniform float grain_hz : hint_range(6.0, 60.0) = 24.0;


uniform float dust : hint_range(0.0, 1.0) = 0.0;



uniform float vignette : hint_range(0.0, 2.0) = 0.0;
uniform float vignette_soft : hint_range(0.2, 1.6) = 0.85;


uniform float aberration : hint_range(0.0, 6.0) = 0.0;



uniform float weave : hint_range(0.0, 4.0) = 0.0;


uniform float edge_soft : hint_range(0.0, 3.0) = 0.0;


uniform float sharpen : hint_range(0.0, 2.0) = 0.0;







uniform float scan : hint_range(0.0, 1.0) = 0.0;
uniform float scan_lines : hint_range(120.0, 1200.0) = 480.0;
uniform float smear : hint_range(0.0, 1.0) = 0.0;

const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);


float lum(vec3 c) {
	return dot(c, LUMA);
}




float hash21(vec2 p) {
	p = fract(p * vec2(443.897, 441.423));
	p += dot(p, p.yx + 19.19);
	return fract((p.x + p.y) * p.x);
}


float hash11(float x) {
	return fract(sin(x * 91.3458) * 47453.5453);
}




float vnoise1(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(hash11(i), hash11(i + 1.0), f);
}




vec3 grade(vec3 c) {
	c *= exposure;




	float l = lum(c);
	if (lift_amt > 0.001) {
		float w = 1.0 - smoothstep(0.0, 0.55, l);
		c += (lift_col - 0.5) * (lift_amt * 0.9 * w);
	}
	if (mid_amt > 0.001) {
		float w = 1.0 - abs(clamp(l, 0.0, 1.0) * 2.0 - 1.0);
		c *= mix(vec3(1.0), mid_col * 2.0, mid_amt * w);
	}
	if (gain_amt > 0.001) {
		float w = smoothstep(0.24, 1.0, l);
		c *= mix(vec3(1.0), gain_col * 2.0, gain_amt * w);
	}

	c = (c - pivot) * contrast + pivot;




	c = max(c, vec3(0.0));
	if (abs(film_gamma - 1.0) > 0.001) {
		c = pow(c, vec3(1.0 / film_gamma));
	}
	c = mix(vec3(lum(c)), c, saturation);

	if (bleach > 0.001) {



		vec3 g = vec3(lum(c));
		vec3 ov = mix(2.0 * c * g, 1.0 - 2.0 * (1.0 - c) * (1.0 - g),
				step(0.5, g));
		c = mix(c, ov, bleach);
	}

	if (fade > 0.001) {
		c = mix(c, fade_col, fade * (1.0 - smoothstep(0.35, 0.95, lum(c))));
	}
	if (crush > 0.001) {
		c = max(c - crush, vec3(0.0)) / max(1.0 - crush, 0.0001);
	}
	return c;
}


void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;

	float punch = mix(1.0, film_punch, film_zoom);






	if (weave > 0.001) {
		float t = TIME * 7.3;
		vec2 w = vec2(vnoise1(t) - 0.5, vnoise1(t + 31.7) - 0.5);
		uv += w * px * weave * punch * 2.0;
	}
	vec2 centred = uv - 0.5;
	float r2 = dot(centred, centred);


	vec3 col;






	float soft = min(edge_soft * 0.42 * punch * smoothstep(0.10, 0.44, r2), 1.5);
	if (aberration > 0.001) {



		vec2 d = centred * (aberration * punch) * px.y * 2.4;
		col.r = textureLod(screen_tex, clamp(uv + d, vec2(0.0), vec2(1.0)),
				soft).r;
		col.g = textureLod(screen_tex, uv, soft).g;
		col.b = textureLod(screen_tex, clamp(uv - d, vec2(0.0), vec2(1.0)),
				soft).b;
	} else {
		col = textureLod(screen_tex, uv, soft).rgb;
	}
	vec3 raw = col;

	if (sharpen > 0.001) {



		vec3 blur = textureLod(screen_tex, uv, 1.35).rgb;
		col += (col - blur) * sharpen;
	}


	if (halation > 0.001) {
		vec3 mid = textureLod(screen_tex, uv, max(halation_lod - 2.6, 0.5)).rgb;
		vec3 wide = textureLod(screen_tex, uv, halation_lod).rgb;
		vec3 hi = max(mid - wide, vec3(0.0));




		float hot = smoothstep(halation_at, halation_at + 0.30, lum(mid));
		col += hi * halation_tint * (hot * halation * punch * 3.2);
	}
	if (streak > 0.001) {





		vec2 dir = vec2(cos(streak_angle), sin(streak_angle)) * streak_len;
		vec3 s = vec3(0.0);
		vec2 a1 = clamp(uv + dir * 0.32, vec2(0.0), vec2(1.0));
		vec2 a2 = clamp(uv - dir * 0.32, vec2(0.0), vec2(1.0));
		vec2 b1 = clamp(uv + dir, vec2(0.0), vec2(1.0));
		vec2 b2 = clamp(uv - dir, vec2(0.0), vec2(1.0));
		s += max(textureLod(screen_tex, a1, 2.6).rgb
				- textureLod(screen_tex, a1, 5.2).rgb, vec3(0.0));
		s += max(textureLod(screen_tex, a2, 2.6).rgb
				- textureLod(screen_tex, a2, 5.2).rgb, vec3(0.0));
		s += max(textureLod(screen_tex, b1, 3.4).rgb
				- textureLod(screen_tex, b1, 5.6).rgb, vec3(0.0)) * 0.6;
		s += max(textureLod(screen_tex, b2, 3.4).rgb
				- textureLod(screen_tex, b2, 5.6).rgb, vec3(0.0)) * 0.6;
		s /= 3.2;






		float white = smoothstep(streak_at, streak_at + 0.15,
				lum(textureLod(screen_tex, uv, 1.0).rgb));
		float hot = smoothstep(0.05, 0.24, lum(s));
		col += s * streak_tint * (hot * white * streak * punch * 2.6);
	}
	if (veil > 0.001) {



		vec3 all = textureLod(screen_tex, uv, veil_lod).rgb;
		col += all * (veil * punch * 0.30);
	}


	col = grade(col);


	if (scan > 0.001) {


		float line = 0.5 + 0.5 * cos(uv.y * scan_lines * 6.2831853);
		float roll = 0.5 + 0.5 * cos((uv.y - fract(TIME * 0.11)) * 6.2831853);
		col *= 1.0 - scan * (line * 0.16 + roll * 0.05);



		float band = smoothstep(0.965, 1.0, uv.y);
		if (band > 0.0) {
			float j = (hash21(vec2(floor(TIME * 24.0), floor(uv.y * 480.0)))
					- 0.5) * 0.03;
			vec3 torn = textureLod(screen_tex,
					clamp(uv + vec2(j, 0.0), vec2(0.0), vec2(1.0)), 0.0).rgb;
			col = mix(col, grade(torn) * 0.86, band * scan);
		}
	}
	if (smear > 0.001) {


		vec3 late = textureLod(screen_tex,
				clamp(uv - vec2(px.x * 9.0, 0.0), vec2(0.0), vec2(1.0)), 2.0).rgb;
		vec3 lag = grade(late);
		col = mix(col, vec3(lum(col)) + (lag - vec3(lum(lag))), smear * 0.75);
	}


	if (vignette > 0.001) {







		float v = 1.0 - min(smoothstep(0.06, vignette_soft, r2)
				* vignette * punch, 0.82);
		col *= v;
	}


	if (grain > 0.001) {


		vec2 gp = uv / max(px * max(grain_size, 1.0), vec2(0.0001));
		float t = floor(TIME * grain_hz);
		float g = hash21(gp + t * 17.31) - 0.5;



		float dark = mix(1.0, 1.0 - clamp(lum(col), 0.0, 1.0), grain_shadow / 3.0);
		vec3 gv = vec3(g);
		if (grain_chroma > 0.001) {
			gv = mix(vec3(g), vec3(g,
					hash21(gp.yx + t * 5.77) - 0.5,
					hash21(gp + t * 29.13 + 7.0) - 0.5), grain_chroma);
		}
		col += gv * (grain * punch * 0.34 * dark);
	}

	if (dust > 0.001) {
		float t = floor(TIME * 14.0);












		float pick = hash11(t * 1.37);
		if (pick < dust * 0.22) {
			float hx = hash11(t * 7.31);
			float y0 = hash11(t * 3.17) * 0.62;
			float y1 = y0 + 0.16 + hash11(t * 11.9) * 0.46;
			float wob = (vnoise1(uv.y * 11.0 + t * 3.0) - 0.5) * 0.014;
			float d = abs(uv.x - (hx + wob));
			float on = smoothstep(px.x * 2.4, px.x * 0.7, d)
					* smoothstep(y0, y0 + 0.03, uv.y)
					* smoothstep(y1, y1 - 0.03, uv.y);
			col = mix(col, vec3(0.90), on * 0.55);
		}


		float sp = hash21(floor(uv / max(px * 3.0, vec2(0.0001))) + t * 3.77);
		float speck = step(1.0 - dust * 0.0016, sp);
		col = mix(col, vec3(sp > 0.9993 ? 0.06 : 0.94), speck);
	}

	COLOR = vec4(mix(raw, col, film_amount), 1.0);
}
