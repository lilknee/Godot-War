shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, depth_draw_opaque;







#define CANVAS_GHOST
#define CANVAS_NET
#include "res://shaders/tent_canvas.gdshaderinc"
