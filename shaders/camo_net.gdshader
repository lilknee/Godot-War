shader_type spatial;








render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, alpha_to_coverage;



stencil_mode write, compare_always, 3;










#define CANVAS_NET
#include "res://shaders/tent_canvas.gdshaderinc"
