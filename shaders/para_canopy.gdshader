












shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley;

uniform sampler2D sheet : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D seams : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float seam_depth = 0.9;
uniform float open = 1.0;
uniform float flare = 0.0;
uniform float lying = 0.0;

uniform float phase = 0.0;

uniform float half_span = 4.5;
uniform float half_chord = 2.39;
uniform float top = 7.13;
uniform float translucency = 0.45;

uniform float tone = 1.0;

varying float sheer;
varying float flat_k;

void vertex() {
	vec3 p = VERTEX;
	float mid = UV2.x;
	float sx = clamp(p.x / half_span, -1.0, 1.0);
	float sz = clamp(p.z / half_chord, -1.0, 1.0);

	float o = clamp(open * 1.7 - abs(sx) * 0.7, 0.0, 1.0);
	o = o * o * (3.0 - 2.0 * o);

	float swell = mix(0.3, 1.0, o);
	p.y = mid + (p.y - mid) * swell;
	p.x *= mix(0.07, 1.0, o);
	p.z *= mix(0.32, 1.0, o);
	p.y = mix(top - 0.5 + (p.y - mid) * 0.4, p.y, o);

	float tail = smoothstep(0.25, 1.0, sz);
	float flut = sin(TIME * 8.5 + p.x * 1.6 + phase * 40.0) * 0.07 + sin(TIME * 13.0 + p.x * 3.3 + phase * 17.0) * 0.035;
	p.y += flut * tail * o * (1.0 - lying);

	p.y -= flare * smoothstep(-0.2, 1.0, sz) * 1.15;
	sheer = (1.0 - lying) * o;
	flat_k = lying;
	if (lying > 0.0) {

		float fold = 0.5 + 0.5 * sin(p.x * 2.1 + phase * 9.0) * cos(p.z * 2.9 + phase * 5.0);

		float heap = 0.07 + 0.30 * fold * (1.0 - abs(sx) * 0.5) + (p.y - mid) * 0.45;
		vec3 down = vec3(VERTEX.x * (0.93 + 0.05 * sin(VERTEX.z * 3.0 + phase * 7.0)), heap,
			VERTEX.z * (0.86 + 0.08 * sin(VERTEX.x * 1.7 + phase * 3.0)));
		p = mix(p, down, lying);

		p.y = max(p.y, 0.02 * lying);
		NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), lying * 0.8));
	}
	VERTEX = p;
}

void fragment() {
	vec3 c = texture(sheet, UV).rgb * tone;

	if (!FRONT_FACING) {
		c *= 0.62;
	}

	c *= mix(1.0, 0.94, flat_k);
	ALBEDO = c;
	NORMAL_MAP = texture(seams, UV).rgb;
	NORMAL_MAP_DEPTH = seam_depth * (1.0 - flat_k * 0.5);
	ROUGHNESS = 0.66;
	SPECULAR = 0.32;
	BACKLIGHT = c * translucency * sheer;
}
