














shader_type spatial;


render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled;

uniform sampler2D piece_state : filter_nearest, repeat_disable;
instance uniform float parl_row = 0.0;

instance uniform float cut_y = 100000.0;

group_uniforms look;

uniform float clear_a : hint_range(0.0, 1.0) = 0.16;
uniform float lead_a : hint_range(0.0, 1.0) = 0.78;
uniform vec3 glass_tint : source_color = vec3(0.10, 0.12, 0.13);
uniform vec3 lead_col : source_color = vec3(0.035, 0.035, 0.04);


uniform vec3 sky_col : source_color = vec3(0.62, 0.70, 0.80);
uniform float shine : hint_range(0.0, 1.0) = 0.26;

uniform float gone_share : hint_range(0.0, 1.0) = 0.06;
uniform float crazed_share : hint_range(0.0, 1.0) = 0.08;

uniform float tooth_reach : hint_range(0.0, 1.0) = 0.30;
group_uniforms;

varying flat float v_broken;
varying flat float v_seed;
varying float v_edge;
varying vec3 v_world;


float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}


void vertex() {
	int pid = int(COLOR.r * 255.0 + 0.5) + int(COLOR.g * 255.0 + 0.5) * 256;
	float st = texelFetch(piece_state, ivec2(pid, int(parl_row + 0.5)), 0).r * 255.0;

	if (st > 247.5) {
		VERTEX = vec3(0.0);
	}
	v_broken = st > 0.5 ? 1.0 : 0.0;
	v_seed = UV2.x;
	v_edge = COLOR.b;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}


void fragment() {
	if (v_world.y > cut_y) {
		discard;
	}

	vec2 q = vec2(UV.x + UV.y, UV.x - UV.y) / 0.22;
	vec2 g = abs(fract(q) - 0.5);
	float aa = max(fwidth(q.x), fwidth(q.y));
	float lead = smoothstep(0.43 - aa, 0.46 + aa, max(g.x, g.y));
	vec2 cell = floor(q);
	float h = hash12(cell + vec2(v_seed * 7.13, 3.1));
	if (v_broken > 0.5) {

		float reach = tooth_reach * (0.35 + 0.65 * hash12(cell + vec2(v_seed, 11.7)));
		if (v_edge < 1.0 - reach) {
			discard;
		}
	} else if (h < gone_share && lead < 0.5) {

		discard;
	}

	float glance = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	vec3 glass = glass_tint * (0.85 + 0.3 * h) + sky_col * shine * (0.55 + 0.6 * glance);
	float crazed = step(1.0 - crazed_share, h);
	glass = mix(glass, vec3(0.42, 0.44, 0.44), crazed * 0.5);
	ALBEDO = mix(glass, lead_col, lead);
	ALPHA = mix(clear_a + crazed * 0.25, lead_a, lead);
	ROUGHNESS = mix(0.15, 0.7, lead);
}
