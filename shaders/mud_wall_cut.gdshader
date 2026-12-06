shader_type spatial;




render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, world_vertex_coords;

#define MUD_CUT
#include "res://shaders/mud_wall.gdshaderinc"
