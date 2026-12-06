shader_type canvas_item;
render_mode unshaded;




















uniform sampler2D osd_tex : filter_linear, repeat_disable;

uniform vec2 raster = vec2(854.0, 480.0);

uniform float overscan = 1.0;



uniform float quality : hint_range(0.0, 1.0) = 1.0;

uniform float lost : hint_range(0.0, 1.0) = 0.0;


uniform float tear : hint_range(0.0, 1.0) = 1.0;

uniform float lock : hint_range(0.0, 1.0) = 0.0;

uniform float flash : hint_range(0.0, 1.0) = 0.0;



uniform float breakup : hint_range(0.0, 1.0) = 0.35;

uniform float mono : hint_range(0.0, 1.0) = 0.0;

uniform vec3 snow_tint : source_color = vec3(0.86, 0.86, 0.86);

uniform float snow_level : hint_range(0.0, 1.0) = 0.8;

uniform float snow_colour : hint_range(0.0, 1.0) = 0.0;





uniform float roll = 0.0;
uniform float barrel = 0.34;
uniform float barrel4 = 0.10;
uniform float crop = 0.76;


uniform float saturation = 0.62;
uniform vec3 cast : source_color = vec3(0.95, 1.0, 0.93);
uniform float lift = 0.035;
uniform float knee = 1.25;
uniform float grain = 0.035;
uniform float vignette = 0.92;

float h11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

float h21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec3 to_yiq(vec3 c) {
	return vec3(dot(c, vec3(0.299, 0.587, 0.114)),
		dot(c, vec3(0.596, -0.274, -0.322)),
		dot(c, vec3(0.211, -0.523, 0.312)));
}

vec3 to_rgb(vec3 y) {
	return vec3(y.x + 0.956 * y.y + 0.621 * y.z,
		y.x - 0.272 * y.y - 0.647 * y.z,
		y.x - 1.106 * y.y + 1.703 * y.z);
}



float snow(float x, float line, float fr) {
	float lx = x * raster.x / 6.0;
	float c = floor(lx);
	float f = fract(lx);
	float k = floor(line * 0.5) * 7.13 + fr * 131.7;
	float a = h21(vec2(c, k));
	float b = h21(vec2(c + 1.0, k));
	return mix(a, b, f * f * (3.0 - 2.0 * f));
}


vec3 confetti(float x, float line, float fr) {
	float c = floor(x * raster.x / 6.0);
	float hue = h21(vec2(c * 0.37, floor(line * 0.5) + fr * 17.0));
	return clamp(abs(fract(hue + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0,
		0.0, 1.0);
}

void fragment() {
	vec2 uv = UV;
	float aspect = raster.x / raster.y;


	float fr = floor(TIME * 30.0);
	float bad = clamp(1.0 - quality, 0.0, 1.0);

	float bt = floor(TIME * 8.0);
	bad = max(bad, step(1.0 - 0.18 * breakup, h11(bt + 11.3))
		* (0.3 + 0.35 * h11(bt + 4.7)));


	uv.y = fract(uv.y + lock * lock * 0.85);

	float jt = floor(TIME * 7.0);
	float jump = step(0.9, h11(jt + 0.37)) * smoothstep(0.5, 0.95, bad);
	uv.y = fract(uv.y + jump * (h11(jt + 5.1) - 0.5) * 0.3);

	float line = floor(uv.y * raster.y);


	float jit = (h21(vec2(line, fr)) - 0.5) * (0.0012 + bad * bad * 0.012);
	float band = step(0.993 - bad * 0.07, h21(vec2(floor(line / 9.0), fr * 1.7)));
	jit += band * (h11(line + fr * 3.1) - 0.5) * (0.012 + bad * 0.05);

	float trk = smoothstep(0.02, 0.0, abs(uv.y - (1.0 - fract(TIME * 0.045))));
	jit += trk * (0.3 + bad) * (h21(vec2(line, fr + 9.0)) - 0.5) * 0.018;

	jit += sin(uv.y * 37.0 + TIME * 2.3) * 0.0007 * breakup / 0.35;

	float head = smoothstep(0.972, 0.99, uv.y);
	jit += head * (0.01 + 0.02 * h11(fr));
	vec2 u = uv + vec2(jit, 0.0);




	vec2 c = (u - 0.5) * vec2(aspect, 1.0);
	float r2 = dot(c, c) / (0.25 * (aspect * aspect + 1.0));
	vec2 s = c * crop * (1.0 + barrel * r2 + barrel4 * r2 * r2);
	s = vec2(cos(roll) * s.x - sin(roll) * s.y, sin(roll) * s.x + cos(roll) * s.y);
	vec2 su = s / (vec2(aspect, 1.0) * overscan) + 0.5;
	vec2 over = max(max(-su, su - 1.0), vec2(0.0));
	float inside = 1.0 - smoothstep(0.0, 0.05, max(over.x, over.y));
	su = clamp(su, vec2(0.0), vec2(1.0));


	float px = 1.0 / (raster.x * overscan);
	vec3 t0 = texture(TEXTURE, su).rgb;
	vec3 tl = texture(TEXTURE, su - vec2(px * 1.5, 0.0)).rgb;
	vec3 tr = texture(TEXTURE, su + vec2(px * 1.5, 0.0)).rgb;
	vec3 c1 = texture(TEXTURE, su + vec2(px * 3.0, 0.0)).rgb;
	vec3 c2 = texture(TEXTURE, su + vec2(px * 6.0, 0.0)).rgb;
	float y = to_yiq(t0 * 0.5 + (tl + tr) * 0.25).x;
	vec2 iq = to_yiq(t0 * 0.25 + c1 * 0.45 + c2 * 0.3).yz;
	y *= inside;
	iq *= inside;


	y = lift + (1.0 - lift) * (1.0 - exp(-y * knee)) / (1.0 - exp(-knee));




	float vig = mix(1.0, 1.0 - smoothstep(0.40, 0.75, length(UV - 0.5)), vignette);
	y *= vig;
	iq *= vig;

	vec4 osd = texture(osd_tex, u);
	y = mix(y, to_yiq(osd.rgb).x, osd.a);
	iq *= 1.0 - osd.a;

	float sat = saturation * (1.0 - mono) * (1.0 - smoothstep(0.6, 0.97, bad) * 0.85);
	iq *= sat;


	float gx = floor(u.x * raster.x);
	float coarse = h21(vec2(floor(gx * 0.5), floor(line * 0.5) + fr * 57.0)) - 0.5;
	float fine = h21(vec2(gx, line + fr * 91.0)) - 0.5;
	y += (coarse * 0.65 + fine * 0.35) * (grain + bad * bad * 0.12);
	float cx = floor(u.x * raster.x / 4.0);
	iq += (vec2(h21(vec2(line, cx + fr)), h21(vec2(cx + fr, line))) - 0.5)
		* (0.005 + bad * bad * 0.08);
	vec3 col = to_rgb(vec3(y, iq)) * cast;



	float dens = smoothstep(0.18, 1.0, bad) * 0.085;
	float seg = floor(u.x * raster.x / (3.0 + 8.0 * h11(line + fr)));
	if (h21(vec2(seg + line * 17.0, fr)) > 1.0 - dens) {
		float hue = h11(seg * 1.7 + fr);
		vec3 sc = clamp(abs(fract(hue + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0,
			0.0, 1.0);
		sc = mix(sc, vec3(step(0.5, h11(seg * 3.1 + fr))), 0.6);
		col = mix(col, sc, 0.85);
	}

	float drop = smoothstep(0.3, 1.0, bad) * 0.045;
	if (h21(vec2(line, fr * 3.7)) > 1.0 - drop) {
		float dash = step(0.3, h21(vec2(floor(u.x * raster.x / 7.0), line + fr)));
		col = mix(col, vec3(0.96), dash * 0.9);
	}



	float sn = smoothstep(0.18, 0.82, snow(uv.x, line, fr));
	float bands = 0.55 + 0.45 * sin(uv.y * 19.0 + TIME * 11.0 + h11(fr) * 6.28);
	float level = mix(sn * sn * sn * 0.9, sn * 1.05, snow_level);
	vec3 tint = mix(snow_tint, confetti(uv.x, line, fr) * 1.15 + 0.12, snow_colour);
	vec3 snowc = tint * level * mix(1.0, bands * 1.3, 0.45);
	snowc = mix(snowc, vec3(1.0), step(0.975, h21(vec2(line, fr * 1.3))) * 0.85);
	float gone = max(lost, step(tear, uv.y));
	col = mix(col, snowc, gone);

	col = mix(col, vec3(1.0), flash);
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
