


shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_back, fog_disabled;

#include "res://shaders/bridge_ghost.gdshaderinc"

uniform float xray : hint_range(0.0, 1.0) = 0.28;

void fragment() {
	vec4 g = ghost(NORMAL, VIEW, TIME);
	ALBEDO = g.rgb;
	ALPHA = g.a * xray;
}
