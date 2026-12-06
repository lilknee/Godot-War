shader_type canvas_item;
render_mode blend_disabled, unshaded;











































uniform sampler2D screen_tex : hint_screen_texture, repeat_disable,
		filter_linear_mipmap;



uniform float amount : hint_range(0.0, 1.0) = 0.0;


uniform float px_per_cm : hint_range(10.0, 400.0) = 100.0;





uniform float band_cm : hint_range(0.0, 6.0) = 2.0;

uniform float band_top : hint_range(0.0, 2.0) = 1.0;
uniform float band_bottom : hint_range(0.0, 2.0) = 1.0;


uniform float band_max : hint_range(0.02, 0.4) = 0.14;


uniform float recede : hint_range(0.0, 1.0) = 0.6;


uniform float ramp : hint_range(0.5, 4.0) = 1.4;




uniform float radius_cm : hint_range(0.0, 0.6) = 0.14;

uniform int taps : hint_range(8, 64) = 28;

uniform float bloom : hint_range(0.0, 16.0) = 5.0;

uniform float bloom_at : hint_range(0.0, 1.0) = 0.42;

uniform float cats_eye : hint_range(0.0, 1.0) = 0.4;

uniform float fringe : hint_range(0.0, 1.5) = 0.35;

uniform float shade : hint_range(0.0, 0.5) = 0.06;

uniform float lod_bias : hint_range(-2.0, 2.0) = 0.0;

const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);
const float GOLDEN = 2.39996323;


void fragment() {




	vec2 duv = vec2(dFdx(UV.x), dFdy(UV.y));
	vec2 dsuv = vec2(dFdx(SCREEN_UV.x), dFdy(SCREEN_UV.y));
	duv = sign(duv) * max(abs(duv), vec2(1e-7));
	vec2 rect_px = 1.0 / abs(duv);
	vec2 per_uv = dsuv / duv;
	vec2 s0 = SCREEN_UV - UV * per_uv;
	vec2 smin = min(s0, s0 + per_uv);
	vec2 smax = max(s0, s0 + per_uv);

	float a = clamp(amount, 0.0, 1.0);
	float depth = band_cm * mix(1.0, a, recede) * px_per_cm;
	depth = clamp(depth, 1.0, max(band_max * min(rect_px.x, rect_px.y), 1.0));


	vec2 p = UV * rect_px;
	float dx = min(p.x, rect_px.x - p.x) / depth;
	float dy = min(p.y / max(depth * band_top, 0.001),
			(rect_px.y - p.y) / max(depth * band_bottom, 0.001));


	vec2 q = max(vec2(1.0) - vec2(dx, dy), vec2(0.0));
	float e = min(length(q), 1.0);
	e = e * e * (3.0 - 2.0 * e);
	float w = pow(e, ramp) * a;
	float rad = w * radius_cm * px_per_cm;
	if (rad < 0.35) {
		discard;
	}

	vec2 centre = p - rect_px * 0.5;
	vec2 radial = centre / max(length(rect_px * 0.5), 1.0);
	float edge = length(radial);



	float n = float(max(taps, 1));
	float spacing = rad * sqrt(PI / n);
	float lod = clamp(log2(max(spacing, 1.0)) - 0.6 + lod_bias, 0.0, 6.0);




	vec2 barrel = -radial * cats_eye * rad;
	vec2 recentre = barrel * 0.5;

	vec3 acc = vec3(0.0);
	float wsum = 0.0;
	for (int i = 0; i < taps; i++) {
		float fi = float(i) + 0.5;
		float ang = fi * GOLDEN;
		vec2 o = vec2(cos(ang), sin(ang)) * sqrt(fi / n) * rad;
		if (length(o - barrel) > rad) {
			continue;
		}
		vec2 suv = SCREEN_UV + (o - recentre) * SCREEN_PIXEL_SIZE;
		if (any(lessThan(suv, smin)) || any(greaterThan(suv, smax))) {
			continue;
		}
		vec3 c = textureLod(screen_tex, suv, lod).rgb;
		c *= c;
		float hi = smoothstep(bloom_at, 1.0, dot(c, LUMA));
		float wt = 1.0 + bloom * hi * hi;
		acc += c * wt;
		wsum += wt;
	}
	vec3 col;
	if (wsum > 0.0) {
		col = acc / wsum;
	} else {
		col = textureLod(screen_tex, SCREEN_UV, 0.0).rgb;
		col *= col;
	}

	if (fringe > 0.001) {




		vec2 d = normalize(centre + vec2(0.001)) * fringe * rad * edge
				* SCREEN_PIXEL_SIZE;
		float lod_f = clamp(log2(max(rad, 1.0)) - 0.4 + lod_bias, 0.0, 6.0);
		vec3 m = textureLod(screen_tex, SCREEN_UV, lod_f).rgb;
		vec3 r = textureLod(screen_tex, clamp(SCREEN_UV + d, smin, smax), lod_f).rgb;
		vec3 b = textureLod(screen_tex, clamp(SCREEN_UV - d, smin, smax), lod_f).rgb;
		col.r = max(col.r + (r.r * r.r - m.r * m.r), 0.0);
		col.b = max(col.b + (b.b * b.b - m.b * m.b), 0.0);
	}

	col *= 1.0 - shade * w * w * edge;
	COLOR = vec4(sqrt(max(col, vec3(0.0))), 1.0);
}
