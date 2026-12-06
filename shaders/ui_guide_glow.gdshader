shader_type canvas_item;
render_mode unshaded, blend_mix;





















uniform float halo = 16.0;
uniform float radius = 2.5;

uniform float corner_arm = 18.0;
uniform float bracket_arm = 7.0;

uniform float side_a : hint_range(0.0, 1.0) = 0.32;
uniform vec4 gold : source_color = vec4(0.91, 0.78, 0.52, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.94, 0.80, 1.0);

uniform float bloom_a : hint_range(0.0, 1.0) = 0.30;
uniform float rim_a : hint_range(0.0, 1.0) = 0.46;
uniform float inner_a : hint_range(0.0, 1.0) = 0.05;

uniform float lit_bloom : hint_range(0.0, 1.0) = 0.34;
uniform float lit_rim : hint_range(0.0, 1.0) = 0.50;
uniform float lit_inner : hint_range(0.0, 1.0) = 0.09;


uniform float shade_a : hint_range(0.0, 0.5) = 0.12;

uniform float dim_to : hint_range(0.0, 1.0) = 0.42;
uniform float time = 0.0;

uniform float sweep = -10000.0;
uniform float sweep_w : hint_range(20.0, 400.0) = 120.0;

uniform vec2 reveal_from = vec2(0.0);
uniform float reveal = 100000.0;

varying vec2 cpos;

void vertex() {
	cpos = VERTEX;
}

float sd_round_box(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + vec2(r);
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {

	vec2 du = max(abs(vec2(dFdx(UV.x), dFdy(UV.y))), vec2(1e-7));
	vec2 dc = abs(vec2(dFdx(cpos.x), dFdy(cpos.y)));
	vec2 size = dc / du;
	vec2 p = UV * size;
	vec2 hb = max(size * 0.5 - vec2(halo), vec2(0.5));

	float d = sd_round_box(p - size * 0.5, hb, radius);
	float aa = max(fwidth(d), 0.0005);
	float lit = COLOR.r;
	float rest = mix(1.0, dim_to, COLOR.g);
	float sub = 1.0 - step(0.25, COLOR.b);
	float big = step(0.75, COLOR.b);
	float reach = halo * mix(0.5, 1.0, big);

	vec2 te = hb - abs(p - size * 0.5);
	float along = max(te.x < te.y ? te.y : te.x, 0.0);
	float arm = mix(corner_arm, bracket_arm, sub);
	float corner = 1.0 - smoothstep(arm * 0.45, arm, along);
	float shape = mix(mix(side_a, 0.0, sub), 1.0, corner);
	shape = mix(shape, 1.0, lit);

	float o = max(d, 0.0);

	float bloom = smoothstep(-aa, aa, d) * exp(-o * 3.2 / reach)
		* (1.0 - smoothstep(reach * 0.62, reach, o));

	float rim = 1.0 - smoothstep(0.65 - aa, 0.65 + aa, abs(d - 0.75));
	float inner = d < 0.0 ? exp(d * 3.0 / 7.0) : 0.0;


	vec2 origin = cpos - p;
	float breathe = 0.88 + 0.12 * sin(time * 1.6 + origin.x * 0.011 + origin.y * 0.007);
	float band = exp(-pow((cpos.x + cpos.y * 0.6 - sweep) / sweep_w, 2.0));

	float ab = (bloom_a + lit_bloom * lit + 0.12 * band) * breathe * rest * bloom * mix(1.0, 0.3, sub);
	float ar = (rim_a + lit_rim * lit + 0.42 * band) * rest * rim * shape;
	float ai = (inner_a * (1.0 - sub) + lit_inner * lit) * rest * inner;
	vec3 rim_col = mix(gold.rgb, core.rgb, clamp(lit * 0.7 + band, 0.0, 1.0));
	float al = clamp(ab + ar + ai, 0.0, 1.0);


	vec3 bloom_col = mix(gold.rgb, vec3(1.0, 0.96, 0.88), 0.5);
	vec3 light = (bloom_col * (ab + ai) + rim_col * ar) / max(ab + ar + ai, 1e-4);

	float sh = smoothstep(0.0, reach * 0.3, o) * (1.0 - smoothstep(reach * 0.3, reach, o));
	float as_ = shade_a * sh * rest * (1.0 - sub);
	float a = al + as_ * (1.0 - al);
	vec3 col = light * al / max(a, 1e-4);
	float rv = 1.0 - smoothstep(reveal - 110.0, reveal, distance(cpos, reveal_from));
	COLOR = vec4(col, a * COLOR.a * rv);
}
