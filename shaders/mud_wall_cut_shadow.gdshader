shader_type spatial;






render_mode diffuse_burley, specular_schlick_ggx, cull_back, world_vertex_coords;

#define MUD_CUT
#define MUD_SHADOW
#include "res://shaders/mud_wall.gdshaderinc"
