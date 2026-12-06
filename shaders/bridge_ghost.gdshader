
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, fog_disabled;

#include "res://shaders/bridge_ghost.gdshaderinc"

void fragment() {
	vec4 g = ghost(NORMAL, VIEW, TIME);
	ALBEDO = g.rgb;
	ALPHA = g.a;
}
