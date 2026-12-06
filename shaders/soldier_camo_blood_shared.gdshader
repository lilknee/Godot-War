shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;



#define BLOOD
#define CAMO_SHARED
#include "res://shaders/blood_body.gdshaderinc"
#include "res://shaders/soldier_camo.gdshaderinc"
