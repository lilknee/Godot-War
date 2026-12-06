shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;










#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2D piece_state : filter_nearest, repeat_disable;
uniform float parl_row = 0.0;

uniform float cut_y = 100000.0;

group_uniforms beams;
uniform vec3 beam_col : source_color = vec3(1.0, 0.9, 0.72);
uniform float strength : hint_range(0.0, 1.0) = 0.055;

uniform float fade_in : hint_range(0.0, 0.5) = 0.18;
uniform float fade_out : hint_range(0.0, 0.8) = 0.45;

uniform float edge_soft : hint_range(0.0, 0.5) = 0.5;

uniform float edge_on : hint_range(0.0, 1.0) = 0.12;

uniform float cut_fade : hint_range(0.0, 3.0) = 0.9;
uniform float motes : hint_range(0.0, 2.0) = 0.9;
uniform float mote_drift : hint_range(0.0, 0.5) = 0.06;
group_uniforms;

varying vec3 v_world;
varying float v_gone;
varying vec3 v_n;

void vertex() {
	int pid = int(COLOR.r * 255.0 + 0.5) + int(COLOR.g * 255.0 + 0.5) * 256;
	v_gone = 0.0;
	if (pid > 0) {
		float st = texelFetch(piece_state, ivec2(pid, int(parl_row + 0.5)), 0).r * 255.0;

		if (st > 247.5) {
			v_gone = 1.0;
			VERTEX = vec3(0.0);
		}
	}
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (v_gone > 0.5 || v_world.y > cut_y) {
		discard;
	}
	float along = UV.x;
	float across = UV.y;
	float k = smoothstep(0.0, fade_in, along) * (1.0 - smoothstep(1.0 - fade_out, 1.0, along));
	k *= smoothstep(0.0, edge_soft, across) * smoothstep(0.0, edge_soft, 1.0 - across);

	k *= mix(edge_on, 1.0, abs(dot(normalize(v_n), normalize(VIEW))));
	k *= 1.0 - smoothstep(cut_y - cut_fade, cut_y, v_world.y);

	float swirl = fbm2(v_world.xz * 0.35 + v_world.y * 0.2 + vec2(TIME * mote_drift, -TIME * mote_drift * 0.6)) * 0.5 + 0.5;
	float speck = smoothstep(0.78, 0.95, fbm2(v_world.xz * 5.0 + v_world.y * 3.1 + vec2(TIME * mote_drift * 3.0)) * 0.5 + 0.5);
	float m = mix(1.0, 0.65 + 0.7 * swirl + 1.4 * speck, motes * 0.5);
	ALBEDO = beam_col * strength * k * m;
}
