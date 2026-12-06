shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;





























#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/snow.gdshaderinc"
#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/crater.gdshaderinc"
#include "res://shaders/bullet_pits.gdshaderinc"
#include "res://shaders/settle.gdshaderinc"
#ifdef ROCK_GROUND

#include "res://shaders/rock_ground.gdshaderinc"
#endif



















#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#define GL_LEAN
#endif







#ifdef EAST_GROUND

uniform float east_cov_mix : hint_range(0.0, 1.0) = 1.0;

uniform float east_cov_lo : hint_range(0.0, 1.0) = 0.26;
uniform float east_cov_hi : hint_range(0.0, 1.0) = 0.44;

uniform float east_cov_far : hint_range(0.0, 1.0) = 0.45;


uniform float east_cov_lod : hint_range(0.0, 8.0) = 4.5;
uniform float east_cov_fine : hint_range(0.0, 1.0) = 0.25;

uniform float east_snow_clean : hint_range(0.0, 1.0) = 0.0;

uniform float east_even : hint_range(0.0, 1.0) = 0.65;
uniform float east_even_scale = 0.0042;



#ifndef GL_LEAN
uniform sampler2D east_road_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D east_road_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
#endif


uniform float east_road_amt : hint_range(0.0, 1.0) = 0.92;
uniform float east_road_w = 4.0;
uniform float east_road_len = 16.0;
uniform float east_road_probe = 1.6;
uniform float east_road_slush : hint_range(0.0, 1.0) = 0.35;


uniform float east_road_wet : hint_range(0.0, 1.0) = 0.5;
uniform float east_road_dirt : hint_range(0.0, 1.0) = 0.45;

uniform float east_road_ice : hint_range(0.0, 1.0) = 0.45;

uniform float east_mud : hint_range(0.0, 1.0) = 0.55;
uniform float east_mud_reach = 3.2;


#ifndef GL_LEAN
uniform sampler2D east_path_sdf : hint_default_white, filter_linear, repeat_disable;
#endif
uniform float east_path_on = 0.0;
uniform float east_path_range = 4.0;
uniform float east_path_w = 0.5;
uniform float east_path_wear : hint_range(0.0, 1.0) = 0.78;

uniform float east_fence_drift : hint_range(0.0, 1.0) = 0.95;
uniform float east_fence_reach = 1.8;

uniform float east_fence_clean : hint_range(0.0, 1.0) = 0.85;

uniform float east_lee_clean : hint_range(0.0, 1.0) = 0.75;


uniform float east_lane : hint_range(0.0, 1.0) = 1.0;

uniform vec3 east_pack_col : source_color = vec3(0.50, 0.49, 0.50);


uniform float east_field_vary : hint_range(0.0, 1.0) = 0.5;


uniform float east_cross_min : hint_range(0.0, 1.0) = 1.0;





uniform float east_smooth : hint_range(0.0, 1.0) = 0.85;
uniform float east_smooth_lo : hint_range(0.3, 0.9) = 0.62;
uniform float east_smooth_soft : hint_range(0.01, 0.3) = 0.08;
uniform float east_smooth_cover : hint_range(0.0, 1.0) = 0.92;
uniform float east_smooth_clean : hint_range(0.0, 1.0) = 0.6;



uniform float east_plain : hint_range(0.0, 1.0) = 1.0;
uniform float east_plain_from : hint_range(0.0, 1.0) = 0.62;
uniform float east_plain_to : hint_range(0.0, 1.2) = 0.97;



uniform float east_plain_clean : hint_range(0.0, 1.0) = 0.85;


uniform vec2 east_town_c = vec2(0.0, 0.0);
uniform float east_town_r = 1.0e6;




#ifdef EAST_TOWNS
uniform vec4 east_towns[12];
uniform int east_towns_n = 0;




uniform float east_streak : hint_range(0.0, 1.0) = 0.0;
uniform float east_streak_w : hint_range(0.5, 10.0) = 2.6;
uniform float east_streak_len : hint_range(5.0, 120.0) = 38.0;
uniform float east_tram : hint_range(0.0, 1.0) = 0.0;
uniform vec2 east_tram_every = vec2(18.0, 28.0);
uniform float east_tram_gauge : hint_range(1.0, 3.0) = 1.8;
uniform float east_tram_w : hint_range(0.1, 1.5) = 0.55;
uniform float east_tram_share : hint_range(0.0, 1.0) = 0.7;
#endif
uniform float east_track_snow : hint_range(0.0, 1.0) = 0.5;
uniform float east_town_grime : hint_range(0.0, 1.0) = 0.8;
uniform vec3 east_snow_col : source_color = vec3(0.90, 0.91, 0.94);



uniform float east_alt : hint_range(0.0, 1.0) = 1.0;
uniform float east_alt_turn = 2.1;
uniform float east_alt_size = 1.13;
uniform float east_alt_scale = 0.011;
uniform float east_alt_soft : hint_range(0.01, 0.5) = 0.06;
vec2 east_turn(vec2 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}




float e_vn2(vec2 p) {
	return vnoise(p) * 0.62 + vnoise(mat2(vec2(0.86, 0.51), vec2(-0.51, 0.86)) * p * 2.03 + vec2(17.1, 3.3)) * 0.38;
}

#ifdef EAST_TOWNS



float east_town_k(vec2 p) {
	float k = distance(p, east_town_c) / max(east_town_r, 1.0);
	for (int i = 0; i < east_towns_n; i++) {
		k = min(k, distance(p, east_towns[i].xy) / max(east_towns[i].z, 1.0));
	}
	return k;
}
#endif
#endif









#ifdef REAL_ROAD
#ifndef GL_LEAN
uniform sampler2DArray real_road_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray real_road_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
#endif

uniform float real_road_amt : hint_range(0.0, 1.0) = 1.0;
uniform float real_road_m = 2.0;
uniform float real_road_probe = 1.6;

uniform float real_rut_mud : hint_range(0.0, 1.0) = 0.85;


uniform float real_puddle : hint_range(0.0, 1.0) = 0.85;
uniform float real_puddle_cut : hint_range(0.3, 0.95) = 0.74;
uniform vec3 real_puddle_col : source_color = vec3(0.40, 0.42, 0.43);
uniform float real_puddle_rough : hint_range(0.0, 1.0) = 0.05;

uniform float real_road_relief : hint_range(0.0, 3.0) = 0.6;


uniform float real_stones_edge : hint_range(0.0, 1.0) = 0.85;
uniform float real_stones_scatter : hint_range(0.0, 1.0) = 0.06;
uniform float real_stone_m = 0.22;


uniform float real_stone_dbg = 0.0;
#endif







#ifdef CANOPY_SKIRT
#ifndef GL_LEAN
#define CANOPY_SKIRT_ON
#endif
#endif












#ifdef DECK_LIP
uniform float lip_full = 0.40;
uniform float lip_rag = 1.20;
uniform float lip_crumb = 0.40;
uniform float lip_film = 0.55;
uniform float lip_track = 0.55;
uniform float lip_sward = 0.70;
uniform float lip_len = 2.30;
#endif




















#ifdef FAR_GROUND
uniform vec3 far_haze : source_color = vec3(0.780, 0.812, 0.855);
uniform float far_haze_most : hint_range(0.0, 1.0) = 0.5;
uniform float far_haze_len = 650.0;
uniform vec3 far_war_col : source_color = vec3(0.015, 0.02, 0.03);
uniform float far_war : hint_range(0.0, 1.0) = 0.45;
uniform float far_war_in = 60.0;
uniform float far_shroud_on = 0.0;


#ifndef GL_LEAN
uniform sampler2D far_explored : filter_linear, repeat_disable;
#endif
uniform vec2 far_shroud_origin = vec2(-130.0, -130.0);
uniform float far_shroud_size = 260.0;
uniform float far_floor_l = 0.25;
uniform float far_darkness = 0.8;
uniform float far_fade = 1.0;
uniform float far_water_on = 0.0;


uniform float far_water_level = -2.27;
uniform float far_mud = 0.9;
uniform vec3 far_water_shallow : source_color = vec3(0.098, 0.310, 0.408);
uniform vec3 far_water_deep : source_color = vec3(0.030, 0.126, 0.216);
uniform float far_water_reach = 2.2;
#endif





#include "res://shaders/grass_canopy.gdshaderinc"





#ifndef GL_LEAN
#include "res://shaders/blood_ground.gdshaderinc"
#endif

uniform sampler2D ground_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
#ifndef GL_LEAN
uniform sampler2D ground_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ground_orm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
#endif
uniform sampler2D sand_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
#ifndef GL_LEAN
uniform sampler2D sand_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
#endif

uniform float ground_metres = 3.2;
uniform float sand_metres = 30.0;
uniform int slabs = 1;
uniform float normal_scale = 1.0;
uniform float sand_normal_scale = 1.15;





uniform float sand_turn : hint_range(-3.1416, 3.1416) = 0.0;





















uniform float sand_vary : hint_range(0.0, 1.0) = 0.0;


uniform float sand_vary_scale : hint_range(0.002, 0.2) = 0.028;





uniform float sand_calm : hint_range(0.0, 1.0) = 0.43;
uniform float sand_coarse : hint_range(0.0, 1.0) = 0.55;
uniform float sand_vary_soft : hint_range(0.01, 0.5) = 0.08;






uniform float sand_coarse_size : hint_range(1.0, 6.0) = 2.6;
uniform float sand_coarse_soft : hint_range(0.0, 4.0) = 1.2;
uniform float sand_coarse_relief : hint_range(0.0, 2.0) = 0.8;
uniform float sand_coarse_turn : hint_range(-1.0, 1.0) = 0.15;



uniform float sand_slip_calm : hint_range(0.0, 1.0) = 0.85;
uniform float sand_stoss_sharp : hint_range(0.0, 1.0) = 0.5;




uniform float sand_cover : hint_range(0.0, 1.0) = 0.58;
uniform float sand_softness : hint_range(0.05, 1.0) = 0.38;







uniform float drift_scale = 0.017;
uniform float macro_strength : hint_range(0.0, 0.4) = 0.11;






uniform vec3 macro_tint : source_color = vec3(1.0, 0.94, 0.84);

















uniform float mid_strength : hint_range(0.0, 0.5) = 0.0;
uniform float mid_scale = 0.34;






uniform vec3 mid_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float mid_hue : hint_range(0.0, 1.0) = 0.0;















uniform sampler2D farm_map : hint_default_black, filter_linear, repeat_disable;
uniform float farm_active = 0.0;



uniform int farm_row_filter = 0;
uniform float farm_half = 736.0;
uniform float farm_px = 294.0;




uniform float farm_edge_bias = 0.0;

uniform float farm_hedge_soft : hint_range(0.2, 12.0) = 3.0;







uniform float farm_lee : hint_range(0.0, 1.0) = 0.0;
uniform float farm_lee_reach : hint_range(2.0, 80.0) = 24.0;
uniform float farm_lee_scour : hint_range(0.0, 1.0) = 0.0;


uniform float farm_headland : hint_range(0.5, 30.0) = 7.0;


uniform float farm_edge_warp : hint_range(0.0, 20.0) = 0.0;
uniform float farm_edge_patch : hint_range(0.0, 1.0) = 0.0;
uniform float farm_edge_patch_reach : hint_range(2.0, 80.0) = 24.0;


uniform float farm_vary : hint_range(0.0, 0.6) = 0.16;



uniform float farm_hues : hint_range(0.0, 1.0) = 0.0;
uniform vec3 farm_plough_a = vec3(1.0);
uniform vec3 farm_plough_b = vec3(1.0);
uniform vec3 farm_stubble_a = vec3(1.0);
uniform vec3 farm_stubble_b = vec3(1.0);
uniform vec3 farm_fallow_a = vec3(1.0);
uniform vec3 farm_fallow_b = vec3(1.0);
uniform vec3 farm_shoots_a = vec3(1.0);
uniform vec3 farm_shoots_b = vec3(1.0);
uniform float farm_streak : hint_range(0.0, 0.6) = 0.0;

uniform float farm_row_wobble : hint_range(0.0, 3.0) = 0.9;




uniform float farm_row_jitter : hint_range(0.0, 0.6) = 0.30;
uniform float farm_row_clod : hint_range(0.0, 1.0) = 0.55;
uniform float farm_row_break : hint_range(0.0, 0.8) = 0.22;
uniform float farm_row_patch : hint_range(0.0, 1.0) = 0.45;



uniform float farm_plough_cover : hint_range(0.0, 1.0) = 0.06;
uniform float farm_plough_rows : hint_range(0.1, 3.0) = 0.62;
uniform float farm_plough_relief : hint_range(0.0, 3.0) = 1.2;
uniform float farm_plough_drift : hint_range(0.0, 1.0) = 0.12;
uniform float farm_plough_crest : hint_range(0.0, 0.6) = 0.14;
uniform vec3 farm_plough_tint : source_color = vec3(1.0, 1.0, 1.0);





uniform float farm_plough_weeds : hint_range(0.0, 1.0) = 0.0;


uniform float farm_plough_mottle : hint_range(0.0, 1.0) = 0.0;
uniform vec3 farm_plough_damp : source_color = vec3(0.70, 0.63, 0.56);
uniform vec3 farm_plough_dry : source_color = vec3(1.30, 1.22, 1.10);


uniform float farm_plough_clods : hint_range(0.0, 2.0) = 0.0;


uniform float farm_edge_rag : hint_range(0.0, 1.5) = 0.0;


uniform float farm_stubble_cover : hint_range(0.0, 1.0) = 0.92;
uniform float farm_stubble_rows : hint_range(0.05, 2.0) = 0.22;
uniform float farm_stubble_dark : hint_range(0.0, 1.0) = 0.30;
uniform vec3 farm_stubble_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float farm_swath : hint_range(0.0, 1.0) = 0.18;
uniform float farm_swath_w : hint_range(1.0, 12.0) = 6.0;

uniform float farm_fallow_cover : hint_range(0.0, 1.0) = 0.85;
uniform vec3 farm_fallow_tint : source_color = vec3(1.0, 1.0, 1.0);

uniform float farm_shoots_cover : hint_range(0.0, 1.0) = 0.40;
uniform float farm_shoots_rows : hint_range(0.05, 1.0) = 0.16;
uniform vec3 farm_shoots_tint : source_color = vec3(1.0, 1.0, 1.0);

uniform float farm_sunflower_cover : hint_range(0.0, 1.0) = 0.22;
uniform float farm_sunflower_rows : hint_range(0.2, 2.0) = 0.70;
uniform float farm_sunflower_dark : hint_range(0.0, 1.0) = 0.50;
uniform vec3 farm_sunflower_tint : source_color = vec3(1.0, 1.0, 1.0);

uniform float farm_scorch_cover : hint_range(0.0, 1.0) = 0.10;
uniform vec3 farm_scorch_tint : source_color = vec3(1.0, 1.0, 1.0);

uniform float farm_hedge_cover : hint_range(0.0, 1.0) = 0.75;
uniform vec3 farm_hedge_tint : source_color = vec3(1.0, 1.0, 1.0);



uniform float farm_debug : hint_range(0.0, 1.0) = 0.0;






#ifndef GL_LEAN
uniform sampler2D farm_war : hint_default_black, filter_linear, repeat_disable;
#endif
uniform float farm_war_px = 1472.0;
uniform float farm_track_range = 3.2;
uniform float farm_scars = 0.0;



uniform float farm_bowl_depth : hint_range(0.0, 3.0) = 0.9;
uniform float farm_rim_height : hint_range(0.0, 1.5) = 0.28;
uniform float farm_crater_sweep : hint_range(0.0, 1.0) = 0.75;


uniform float farm_crater_edge : hint_range(0.0, 0.9) = 0.0;
uniform float farm_crater_tear : hint_range(0.0, 0.6) = 0.0;
uniform float farm_crater_dark : hint_range(0.0, 1.0) = 0.30;
uniform float farm_rim_drift : hint_range(0.0, 1.0) = 0.0;


uniform float farm_rut_at : hint_range(0.5, 2.0) = 1.15;
uniform float farm_rut_w : hint_range(0.05, 0.8) = 0.26;
uniform float farm_rut_sweep : hint_range(0.0, 1.0) = 0.70;
uniform float farm_rut_dark : hint_range(0.0, 1.0) = 0.22;

uniform float farm_burn : hint_range(0.0, 1.0) = 0.75;
uniform vec3 farm_burn_tint : source_color = vec3(0.55, 0.52, 0.50);
uniform vec3 sand_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 rim_colour : source_color = vec3(0.42, 0.36, 0.28);


























uniform float wet_amount : hint_range(0.0, 1.0) = 0.0;
uniform float wet_y = -0.32;
uniform float wet_run : hint_range(0.02, 3.0) = 0.30;
uniform vec3 wet_col : source_color = vec3(0.46, 0.40, 0.32);




uniform float bank_earth : hint_range(0.0, 1.0) = 0.0;
uniform vec3 bank_earth_col : source_color = vec3(0.30, 0.25, 0.19);


uniform float wet_gloss : hint_range(0.0, 1.0) = 0.55;






































uniform float dune_amount : hint_range(0.0, 1.0) = 0.0;









uniform vec2 dune_dir = vec2(0.82, -0.57);










uniform float dune_len : hint_range(6.0, 140.0) = 30.0;














uniform float dune_relief : hint_range(0.0, 8.0) = 2.6;



uniform float dune_skew : hint_range(0.0, 0.9) = 0.46;






uniform float dune_wander : hint_range(0.0, 1.2) = 0.62;
uniform float dune_wander_scale : hint_range(0.001, 0.3) = 0.020;



uniform float dune_second : hint_range(0.0, 1.0) = 0.62;
uniform float dune_second_len : hint_range(4.0, 80.0) = 15.5;
uniform float dune_second_ang : hint_range(0.0, 1.57) = 0.66;




uniform float dune_field_scale : hint_range(0.001, 0.05) = 0.0068;








uniform float dune_field_min : hint_range(0.0, 1.0) = 0.46;






uniform float dune_bare : hint_range(0.0, 1.0) = 0.55;




uniform vec3 dune_crest_tint : source_color = vec3(1.070, 1.040, 0.985);
uniform vec3 dune_trough_tint : source_color = vec3(0.855, 0.825, 0.800);
uniform float dune_tone : hint_range(0.0, 1.0) = 0.70;







uniform float dune_bed : hint_range(0.0, 1.0) = 0.42;














uniform float dune_vary : hint_range(0.0, 1.0) = 0.0;
uniform float dune_vary_scale : hint_range(0.005, 0.5) = 0.042;














uniform float ripple_amount : hint_range(0.0, 1.0) = 0.0;
uniform float ripple_len : hint_range(0.15, 4.0) = 0.72;


uniform float ripple_relief : hint_range(0.0, 0.25) = 0.022;
uniform float ripple_skew : hint_range(0.0, 0.9) = 0.50;
uniform float ripple_wander : hint_range(0.0, 1.2) = 0.34;
uniform float ripple_wander_scale : hint_range(0.001, 1.0) = 0.12;




uniform float ripple_stoss : hint_range(0.0, 1.0) = 0.72;
uniform float ripple_tone : hint_range(0.0, 0.4) = 0.055;



















uniform float ripple_break : hint_range(0.0, 1.0) = 0.0;


uniform float ripple_break_scale : hint_range(0.02, 2.0) = 0.22;











uniform float grit_amount : hint_range(0.0, 1.0) = 0.0;
uniform float grit_scale : hint_range(0.5, 12.0) = 2.9;
uniform float grit_cover : hint_range(0.0, 1.0) = 0.56;

uniform float grit_relief : hint_range(0.0, 0.15) = 0.018;
uniform vec3 grit_tint : source_color = vec3(0.775, 0.720, 0.645);




uniform vec3 grit_tint_b : source_color = vec3(1.0, 1.0, 1.0);
uniform float grit_mix : hint_range(0.0, 1.0) = 0.0;




uniform float grit_sand : hint_range(0.0, 1.0) = 1.0;


uniform float grit_patch_scale : hint_range(0.005, 0.6) = 0.075;
uniform float grit_patch_bite : hint_range(0.0, 1.0) = 0.45;



















uniform float hum_amount : hint_range(0.0, 1.0) = 0.0;
uniform float hum_len : hint_range(4.0, 120.0) = 26.0;

uniform float hum_height : hint_range(0.0, 4.0) = 0.9;
uniform float hum_tone : hint_range(0.0, 1.0) = 0.5;
uniform vec3 hum_hollow_tint : source_color = vec3(0.90, 0.83, 0.74);
uniform vec3 hum_crest_tint : source_color = vec3(1.05, 1.04, 1.02);
uniform float scour_amount : hint_range(0.0, 1.0) = 0.0;

uniform float scour_len : hint_range(0.2, 6.0) = 1.1;
uniform float scour_coarse : hint_range(1.0, 5.0) = 2.4;
uniform float scour_coarse_mix : hint_range(0.0, 1.0) = 0.6;

uniform float scour_depth : hint_range(0.0, 0.3) = 0.05;
uniform float scour_tone : hint_range(0.0, 0.5) = 0.10;

uniform float scour_stretch : hint_range(1.0, 3.0) = 1.5;

uniform float scour_patch_scale : hint_range(0.005, 0.5) = 0.045;
uniform float scour_patch_min : hint_range(0.0, 1.0) = 0.35;

uniform float scour_soft : hint_range(2.0, 40.0) = 9.0;

uniform float scour_warp : hint_range(0.0, 2.0) = 0.8;
























uniform vec3 deck_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float deck_brightness : hint_range(0.2, 2.0) = 1.0;



uniform float deck_contrast : hint_range(0.2, 2.5) = 1.0;
uniform float deck_pivot : hint_range(0.1, 0.9) = 0.5;



uniform float deck_saturation : hint_range(0.0, 2.0) = 1.0;


uniform float deck_gamma : hint_range(0.4, 2.5) = 1.0;



uniform float deck_warmth : hint_range(-1.0, 1.0) = 0.0;



uniform vec3 deck_shadow_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 deck_light_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float deck_split : hint_range(0.0, 1.0) = 0.0;














uniform sampler2D road_sdf : hint_default_white, filter_linear, repeat_disable;
uniform float road_range = 26.0;
uniform float map_half = 84.0;


uniform float road_half_w : hint_range(0.0, 12.0) = 4.3;


uniform float road_soft : hint_range(0.1, 8.0) = 2.6;



uniform float road_wobble : hint_range(0.0, 6.0) = 1.7;




uniform float road_wobble_scale = 0.13;




uniform vec3 road_tint : source_color = vec3(0.82, 0.76, 0.67);




uniform bool hill_roads_on = false;
uniform sampler2D hill_road_sdf : hint_default_white, filter_linear, repeat_disable;
uniform float hill_road_half_w : hint_range(0.0, 12.0) = 4.3;
uniform float hill_road_soft : hint_range(0.1, 8.0) = 2.6;
uniform float hill_road_wobble : hint_range(0.0, 6.0) = 1.7;
uniform vec3 hill_road_tint : source_color = vec3(0.89, 0.862, 0.815);

































uniform float mark_amount : hint_range(0.0, 1.0) = 0.0;


uniform vec3 mark_tint : source_color = vec3(0.90, 0.88, 0.81);





uniform float mark_w : hint_range(0.02, 1.0) = 0.17;


uniform float mark_dash : hint_range(0.5, 14.0) = 3.4;
uniform float mark_gap : hint_range(0.5, 16.0) = 4.8;



uniform float mark_edge : hint_range(0.0, 1.0) = 0.62;
uniform float mark_edge_in : hint_range(0.0, 3.0) = 0.70;




uniform float mark_wear : hint_range(0.0, 1.0) = 0.40;
uniform float mark_wear_scale = 0.42;









uniform float mark_snow : hint_range(0.0, 1.0) = 0.0;
uniform float mark_snow_scale = 0.085;


uniform float mark_rough : hint_range(0.0, 1.0) = 0.44;


















uniform float mark_junction_r : hint_range(1.0, 14.0) = 5.8;
uniform float mark_junction_at : hint_range(0.5, 8.0) = 3.4;
























uniform float pave_w : hint_range(0.0, 6.0) = 0.0;



uniform float pave_soft : hint_range(0.05, 3.0) = 0.55;






uniform float pave_kerb : hint_range(0.0, 0.45) = 0.135;



uniform float pave_kerb_soft : hint_range(0.02, 0.8) = 0.16;




uniform float pave_relief : hint_range(0.0, 6.0) = 2.6;
uniform vec3 pave_tint : source_color = vec3(0.88, 0.88, 0.89);



uniform float pave_slab : hint_range(0.3, 4.0) = 1.15;

uniform float pave_joint : hint_range(0.0, 0.25) = 0.055;
uniform float pave_joint_dark : hint_range(0.0, 1.0) = 0.42;






uniform float pave_vary : hint_range(0.0, 1.0) = 0.16;

uniform float pave_wear : hint_range(0.0, 1.0) = 0.30;
uniform float pave_rough : hint_range(0.0, 1.0) = 0.72;








uniform float pave_sweeps : hint_range(0.0, 1.0) = 0.42;

uniform float rut_at = 1.15;
uniform float rut_width = 0.40;
uniform float rut_depth : hint_range(0.0, 0.6) = 0.22;





uniform float rut_follow : hint_range(0.0, 1.0) = 1.0;



uniform float rut_many : hint_range(0.0, 1.0) = 0.0;
uniform float rut_step = 0.55;






uniform float road_sweeps : hint_range(0.0, 1.0) = 0.86;



uniform float road_crown : hint_range(0.0, 1.0) = 0.0;










uniform float rut_relief : hint_range(0.0, 4.0) = 0.0;




uniform float road_dust : hint_range(0.0, 1.0) = 0.0;
uniform vec3 road_dust_col : source_color = vec3(0.60, 0.53, 0.42);
uniform vec3 road_rut_col : source_color = vec3(0.33, 0.27, 0.21);
uniform float road_grass_edge : hint_range(0.0, 1.0) = 0.0;
uniform float rut_sink : hint_range(0.0, 1.0) = 0.35;
uniform float rut_lip : hint_range(0.0, 1.0) = 0.18;
uniform float rut_lip_at : hint_range(0.8, 3.0) = 1.55;
uniform float road_berm : hint_range(0.0, 1.0) = 0.0;
uniform float road_berm_at : hint_range(0.5, 8.0) = 2.9;
uniform float road_berm_w : hint_range(0.1, 3.0) = 0.7;
uniform float road_shoulder_keep : hint_range(0.0, 1.0) = 0.0;



uniform float road_track_keep : hint_range(0.0, 1.0) = 0.0;






uniform bool road_use_on = false;



#ifndef GL_LEAN
uniform sampler2D road_use_map : hint_default_black, filter_linear, repeat_disable;
#endif









uniform float city_streets = 0.0;
uniform vec2 city_at = vec2(0.0);
uniform float city_r = 170.0;










#ifndef GL_LEAN
uniform sampler2D city_sdf : hint_default_white, filter_linear, repeat_disable;
#endif
uniform float city_span = 200.0;
uniform float city_range = 6.0;
uniform float city_core = 0.85;


uniform vec3 city_asphalt : source_color = vec3(0.50, 0.485, 0.47);


uniform float city_snow_keep : hint_range(0.0, 1.0) = 0.9;
uniform float city_wheel_dark : hint_range(0.0, 1.0) = 0.26;

uniform float city_wet_rough : hint_range(0.05, 1.0) = 0.42;



















uniform sampler2D trench_sdf : hint_default_white, filter_linear, repeat_disable;
uniform float trench_range = 9.0;



uniform float trench_reach : hint_range(0.0, 6.0) = 2.4;
uniform float trench_soft : hint_range(0.1, 6.0) = 2.2;




uniform float trench_wobble : hint_range(0.0, 8.0) = 2.9;
uniform float trench_wobble_scale = 0.085;


uniform vec3 trench_tint : source_color = vec3(0.74, 0.69, 0.60);



uniform float trench_sweeps : hint_range(0.0, 1.0) = 0.92;


uniform float trench_clump : hint_range(0.0, 1.0) = 0.34;












uniform float trench_hold = 0.0;
uniform vec3 trench_spoil : source_color = vec3(0.40, 0.32, 0.24);
uniform float trench_spoil_mix : hint_range(0.0, 1.0) = 0.0;
uniform float trench_clods : hint_range(0.0, 1.0) = 0.0;
uniform float trench_clod_m = 0.35;
uniform float trench_clod_reach = 1.6;






uniform float trench_sweep_edge : hint_range(0.0, 1.0) = 0.0;




#ifndef GL_LEAN
uniform sampler2D farm_dug : hint_default_white, filter_linear, repeat_disable;
#endif
uniform float farm_dug_range = 3.4;
uniform float farm_dug_on = 0.0;













uniform float trench_look = 0.0;
uniform float trench_crumbs = 0.0;



















uniform sampler2D track_map : hint_default_black, filter_linear, repeat_disable;



#ifndef GL_LEAN
uniform sampler2D human_track_map : hint_default_black, filter_linear, repeat_disable;
#endif


uniform float track_active : hint_range(0.0, 1.0) = 0.0;
uniform float track_half = 84.0;




uniform vec3 track_tint : source_color = vec3(0.74, 0.685, 0.60);



uniform float track_cleat_pitch : hint_range(0.05, 1.5) = 0.34;
uniform float track_cleat : hint_range(0.0, 0.5) = 0.11;



uniform float track_relief : hint_range(0.0, 2.5) = 1.15;












uniform float track_grouser : hint_range(0.0, 1.0) = 0.35;





uniform float track_rim : hint_range(0.0, 2.0) = 0.85;



uniform float track_sweeps : hint_range(0.0, 1.0) = 0.90;







uniform float track_fade : hint_range(0.0, 1.0) = 0.0;





















uniform float track_wobble : hint_range(0.0, 4.0) = 0.85;
uniform float track_wobble_scale = 0.55;
uniform float track_jitter : hint_range(0.0, 2.0) = 0.34;
uniform float track_jitter_scale = 2.9;








uniform float track_fine_on = 0.0;
#ifndef GL_LEAN
uniform sampler2DArray track_fine : hint_default_black, filter_linear, repeat_disable;
uniform sampler2D track_page : hint_default_black, filter_nearest, repeat_disable;



uniform sampler2DArray track_pits : hint_default_black, filter_nearest, repeat_disable;
#endif
uniform float track_fine_tile = 32.0;
uniform float track_fine_n = 256.0;
uniform float track_fine_grid = 1.0;



uniform float track_fine_jitter : hint_range(0.0, 0.3) = 0.03;
uniform float track_fine_jitter_scale = 3.1;












uniform sampler2D way_map : hint_default_black, filter_linear, repeat_disable;
uniform float way_half = 21.0;
uniform float way_active = 0.0;
uniform float way_cut = 0.0;

varying vec3 world_pos;
varying vec3 world_nrm;
#ifdef ROCK_GROUND
varying vec4 rock_w;
#endif
#ifdef DECK_LIP

varying vec2 lip_uv;
#endif
#ifdef FAR_GROUND



varying float far_depth;
#endif
#ifdef CANOPY_SKIRT_ON



varying float skirt_y;
varying vec2 skirt_patch;
#endif


void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
#ifdef ROCK_GROUND
	rock_w = COLOR;
#endif
#ifdef DECK_LIP
	lip_uv = UV;
#endif
#ifdef FAR_GROUND
	far_depth = UV.x;
#endif
#ifdef CANOPY_SKIRT_ON






	vec3 fwd = -INV_VIEW_MATRIX[2].xyz;
	skirt_y = world_pos.y;
	world_pos += fwd * (world_pos.y / max(-fwd.y, 0.2));
	world_pos.y = 0.0;
	world_nrm = vec3(0.0, 1.0, 0.0);
	skirt_patch = canopy_patch(world_pos.xz);
#endif
#ifdef WALL_FOOT


	world_pos.y = 0.0;
	foot_field = vec4(UV.x, COLOR.r, COLOR.g, UV.y);
	foot_out = UV2;
#endif
}




vec2 shuffle(vec2 uv) {
	vec2 off = floor(hash22(floor(uv) + 3.71) * float(slabs)) / float(slabs);
	return fract(uv) + off;
}




vec2 gradient_of(vec3 n, float scale) {
	return vec2(n.x, -n.y) * (scale / max(n.z, 0.05));
}







float legible(float metres, float px) {
	return 1.0 - smoothstep(metres * 0.55, metres * 2.4, px);
}




vec3 vnoise_d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	vec2 du = 6.0 * f * (1.0 - f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	float k1 = b - a;
	float k2 = c - a;
	float k4 = a - b - c + d;
	return vec3(a + k1 * u.x + k2 * u.y + k4 * u.x * u.y,
			du * vec2(k1 + k4 * u.y, k2 + k4 * u.x));
}




vec3 scallop_add(vec3 acc, vec2 i, vec2 f, vec2 g, float k) {
	vec2 r = g + hash22(i + g) - f;
	float w = exp(-k * dot(r, r));
	return acc + vec3(w, w * r);
}













vec3 scallop(vec2 p, float k) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec3 a = vec3(0.0);
	a = scallop_add(a, i, f, vec2(-1.0, -1.0), k);
	a = scallop_add(a, i, f, vec2(0.0, -1.0), k);
	a = scallop_add(a, i, f, vec2(1.0, -1.0), k);
	a = scallop_add(a, i, f, vec2(-1.0, 0.0), k);
	a = scallop_add(a, i, f, vec2(0.0, 0.0), k);
	a = scallop_add(a, i, f, vec2(1.0, 0.0), k);
	a = scallop_add(a, i, f, vec2(-1.0, 1.0), k);
	a = scallop_add(a, i, f, vec2(0.0, 1.0), k);
	a = scallop_add(a, i, f, vec2(1.0, 1.0), k);
	float sw = max(a.x, 1e-6);
	return vec3(-log(sw) / k, -2.0 * a.yz / sw);
}


vec2 dune_axis() {
	float l = length(dune_dir);
	return l > 0.0001 ? dune_dir / l : vec2(1.0, 0.0);
}

















void dune_train(vec2 p, vec2 axis, float len, float skew, float wander,
		float wander_scale, out float h, out vec2 dh) {
	float k = 6.2831853 / max(len, 0.25);
	float along = dot(p, axis);
	float across = dot(p, vec2(-axis.y, axis.x));
	along += (vnoise(vec2(across * wander_scale, 7.31)) - 0.5) * wander * len;
	float ph = along * k;












	float n = 1.0 + skew;
	h = (sin(ph) - skew * 0.5 * sin(ph * 2.0)) / n;
	dh = axis * ((cos(ph) - skew * cos(ph * 2.0)) * k / n);
}



float dune_body(vec2 p, out vec2 dh) {
	vec2 ax = dune_axis();
	float h1;
	vec2 d1;
	dune_train(p, ax, dune_len, dune_skew, dune_wander, dune_wander_scale,
			h1, d1);
	if (dune_second <= 0.001) {
		dh = d1;
		return h1;
	}
	float c = cos(dune_second_ang);
	float s = sin(dune_second_ang);
	vec2 ax2 = vec2(ax.x * c - ax.y * s, ax.x * s + ax.y * c);
	float h2;
	vec2 d2;


	dune_train(p, ax2, dune_second_len, dune_skew * 0.7, dune_wander * 1.5,
			dune_wander_scale * 2.7, h2, d2);




	float n = 1.0 + dune_second * 0.6;
	dh = (d1 + d2 * dune_second) / n;
	return (h1 + h2 * dune_second) / n;
}








float city_tracks(float d, vec2 wp, float half_w, float core) {



	float n1 = vnoise(wp * 0.017 + vec2(13.1, 4.7));
	float n2 = vnoise(wp * 0.026 + vec2(2.3, 17.9));
	float bend = (vnoise(wp * 0.023 + vec2(7.3, 1.9)) - 0.5) * 0.7;
	float avg = (n1 + n2) * 0.5;
	vec4 there = smoothstep(vec4(0.30), vec4(0.54), vec4(n1, n2, avg + 0.06, 1.0 - avg + 0.06));
	float t = 0.0;
	float first = core + 0.5;
	float gap = max(half_w * 0.80 - first, 0.6) / 3.0;
	for (int i = 0; i < 4; i++) {
		float fi = float(i);
		float at = first + gap * fi + bend * (0.35 + 0.1 * fi);
		float w = 0.19 + 0.05 * fi;
		t = max(t, exp(-pow((d - at) / w, 2.0)) * there[i]);
	}
	return t;
}












uniform int hatch_n = 0;
uniform vec4 hatch_at[8];
uniform float hatch_half = 0.565;

void fragment() {
	for (int hi = 0; hi < hatch_n; hi++) {
		vec2 hd = abs(world_pos.xz - hatch_at[hi].xy);
		if (max(hd.x, hd.y) < hatch_half && abs(world_pos.y - hatch_at[hi].z) < 0.6) {
			discard;
		}
	}


	if (way_active * way_cut > 0.5
			&& texture(way_map, world_pos.xz / (way_half * 2.0) + 0.5).r > 0.5) {
		discard;
	}
#ifdef CANOPY_SKIRT_ON




	if (PROJECTION_MATRIX[3][3] < 0.5 || CANOPY_ON <= 0.0
			|| canopy_skirt_bound(vec2(world_pos.x, -world_pos.z), skirt_patch) <= skirt_y) {
		discard;
	}
#endif

	vec3 base_n = normalize(world_nrm);


	float top = smoothstep(0.55, 0.85, base_n.y);








	const vec3 TANG = vec3(1.0, 0.0, 0.0);
	const vec3 BITANG = vec3(0.0, 0.0, -1.0);
	vec2 pw = vec2(world_pos.x, -world_pos.z);

	vec2 uv = pw / ground_metres;
	vec2 ddx = dFdx(uv);
	vec2 ddy = dFdy(uv);
	vec2 st = shuffle(uv);

#ifdef EAST_GROUND



	vec2 e_uv = east_turn(pw, 1.91) / ground_metres + vec2(0.37, 0.61);
	vec2 e_dx = dFdx(e_uv);
	vec2 e_dy = dFdy(e_uv);
	float e_sn = e_vn2(world_pos.xz / 37.0 + vec2(3.7, 1.3));
	float e_m = smoothstep(0.40, 0.60, e_sn);
#ifdef EAST_TOWNS

	float e_tk = east_town_k(world_pos.xz);
#endif
	vec3 alb = vec3(0.0);
	vec3 gnm = vec3(0.0, 0.0, 1.0);
	vec3 orm = vec3(1.0);
	if (e_m < 1.0) {
		alb = textureGrad(ground_albedo, st, ddx, ddy).rgb;
#ifndef GL_LEAN
		gnm = textureGrad(ground_normal, st, ddx, ddy).xyz * 2.0 - 1.0;
		orm = textureGrad(ground_orm, st, ddx, ddy).rgb;
#endif
	}
	if (e_m > 0.0) {
		alb = mix(alb, textureGrad(ground_albedo, e_uv, e_dx, e_dy).rgb, e_m);
#ifndef GL_LEAN
		gnm = normalize(mix(gnm, textureGrad(ground_normal, e_uv, e_dx, e_dy).xyz * 2.0 - 1.0, e_m));
		orm = mix(orm, textureGrad(ground_orm, e_uv, e_dx, e_dy).rgb, e_m);
#endif
	}
#else
	vec3 alb = textureGrad(ground_albedo, st, ddx, ddy).rgb;
#ifdef GL_LEAN
	vec3 gnm = vec3(0.0, 0.0, 1.0);
	vec3 orm = vec3(1.0);
#else
	vec3 gnm = textureGrad(ground_normal, st, ddx, ddy).xyz * 2.0 - 1.0;
	vec3 orm = textureGrad(ground_orm, st, ddx, ddy).rgb;
#endif
#endif
#ifdef ROCK_GROUND


	float rock_sand_cap = 1.0;
	float rock_amt = 0.0;


	float rock_track = (1.0 - smoothstep(hill_road_half_w * 0.55, hill_road_half_w + hill_road_soft * 1.3,
			texture(road_sdf, world_pos.xz / (map_half * 2.0) + 0.5).r * road_range)) * rock_w.a;
	rock_bed(world_pos, rock_w, rock_track, alb, gnm, orm, rock_sand_cap, rock_amt);


	if (ruin_apron_on) {
		float ap = texture(ruin_apron_map, world_pos.xz / (map_half * 2.0) + 0.5).r;
		if (ap > 0.0) {
			ap = smoothstep(0.08, 0.72, ap + (fbm2(world_pos.xz / 2.9 + vec2(4.1, 2.3)) - 0.1) * 0.42);


			vec2 g1 = rg_turn(world_pos.xz, 1.13) / (scree_m * 0.62) + vec2(0.17, 0.43);
			vec2 g2 = rg_turn(world_pos.xz, -0.71) / (scree_m * 0.9) + vec2(0.71, 0.09);
			float gm = smoothstep(-0.3, 0.3, fbm2(world_pos.xz / 6.1 + vec2(2.9, 5.5)));
			vec3 grav = rg_stone(mix(texture(rock_cap_albedo, g1).rgb, texture(rock_cap_albedo, g2).rgb, gm)) * 0.98;
			vec3 grav_n = mix(texture(rock_cap_normal, g1).rgb, texture(rock_cap_normal, g2).rgb, gm) * 2.0 - 1.0;
			float gw = ap * ruin_apron_grit * smoothstep(-0.75, 0.55, fbm2(world_pos.xz / 4.3 + vec2(8.3, 0.7)));
			alb = mix(alb, mix(grav, alb, 0.38), gw);
			gnm = normalize(mix(gnm, grav_n, gw));
			rock_sand_cap = min(rock_sand_cap, 1.0 - ap * ruin_apron_bare);
			alb *= mix(vec3(1.0), vec3(0.90, 0.89, 0.87), ap * ruin_apron_tread);
		}
	}
#endif
	vec2 grad = gradient_of(gnm, normal_scale);






	float pave = 0.0;










	vec2 kerb_grad = vec2(0.0);








	float road_d = texture(road_sdf, world_pos.xz / (map_half * 2.0) + 0.5).r
			* road_range;
#ifdef DECK_LIP



	road_d = mix(road_d, abs(lip_uv.x), smoothstep(0.0, 0.5, lip_uv.y));
#endif
#ifdef ROCK_GROUND



	road_d += rock_amt * 60.0 * (1.0 - rock_w.a);
#endif


	float dirt = 0.0;
	if (hill_roads_on) {
		float hill_d = texture(hill_road_sdf, world_pos.xz / (map_half * 2.0) + 0.5).r * road_range;
		dirt = 1.0 - smoothstep(road_d + 0.3, road_d + 1.4, hill_d);
	}
#ifdef ROCK_GROUND
	dirt = max(dirt, rock_w.a);
#endif
	float rd_half = mix(road_half_w, hill_road_half_w, dirt);
	float rd_soft = mix(road_soft, hill_road_soft, dirt);
	float rd_wobble = mix(road_wobble, hill_road_wobble, dirt);
	vec3 rd_tint = mix(road_tint, hill_road_tint, dirt);
	float rd_dust = road_dust * (1.0 - dirt);
	float rd_mark = mark_amount * (1.0 - dirt);
	float rd_pave = pave_w * (1.0 - dirt);
#ifdef EAST_GROUND


	float road_wob = 0.0;
	if (road_d < 14.0) {
		road_wob = fbm2(world_pos.xz * road_wobble_scale) * rd_wobble;
	}
#else
	float road_wob = fbm2(world_pos.xz * road_wobble_scale) * rd_wobble;
#endif
	float rut_d = road_d + road_wob * rut_follow;
	road_d += road_wob;
	float road = smoothstep(rd_half + rd_soft, rd_half - rd_soft * 0.35,
			road_d);








#ifdef EAST_GROUND



	float e_lane = 0.0;
#ifndef GL_LEAN
	if (road_use_on && road_d < rd_half + east_mud_reach + 1.5) {
		e_lane = texture(road_use_map, world_pos.xz / (map_half * 2.0) + 0.5).r * east_lane
#ifdef EAST_TOWNS
				* (1.0 - smoothstep(0.9, 1.3, e_tk));
#else
				* (1.0 - smoothstep(east_town_r * 0.9, east_town_r * 1.3, distance(world_pos.xz, east_town_c)));
#endif
	}
#endif
	if (road_d < rd_half + east_mud_reach) {
		float e_mb = (1.0 - smoothstep(rd_half, rd_half + east_mud_reach, road_d)) * (1.0 - dirt) * east_mud
				* (1.0 - e_lane);
		e_mb *= 0.55 + 0.45 * smoothstep(0.35, 0.70, e_vn2(world_pos.xz * 0.21 + vec2(1.7, 6.3)));
		alb = mix(alb, alb * vec3(0.52, 0.47, 0.42), e_mb);
		orm.g = mix(orm.g, orm.g * 0.55, e_mb);
	}
#endif
	vec3 deck_alb = alb;





	vec2 road_grad = vec2(0.0);
	vec2 rut_gw = vec2(0.0);
	float rut_on = 0.0;
	float road_use = 1.0;

	float city_k = 0.0;
	float city_sweep = 0.0;
	if (rut_relief > 0.0) {
		vec2 wdx = dFdx(world_pos.xz);
		vec2 wdy = dFdy(world_pos.xz);
		float rdx = dFdx(rut_d);
		float rdy = dFdy(rut_d);
		float det = wdx.x * wdy.y - wdx.y * wdy.x;
		rut_gw = vec2(wdy.y * rdx - wdx.y * rdy, wdx.x * rdy - wdy.x * rdx)
				/ (abs(det) > 1e-9 ? det : 1e-9);
		float gl = length(rut_gw);




#ifndef GL_LEAN
		if (road_use_on) {
			if (rut_d < rd_half + rd_soft + 1.5) {
				road_use = 1.0 - road_track_keep * texture(road_use_map, world_pos.xz / (map_half * 2.0) + 0.5).r;
			}
		} else {
			road_use = mix(1.0 - road_track_keep, 1.0, 1.0 - smoothstep(1.62, 1.9, gl));
		}
#else
		road_use = mix(1.0 - road_track_keep, 1.0, 1.0 - smoothstep(1.62, 1.9, gl));
#endif
		rut_gw *= min(gl, 3.0) / max(gl, 1e-5);

		float be = (rut_d - road_berm_at) / road_berm_w;
		if (be * be < 9.0) {
			float dh = -2.0 * be * exp(-be * be) * road_berm / road_berm_w;
			road_grad = vec2(-dh * rut_gw.x, dh * rut_gw.y) * rut_relief * road_use;
		}
	}

	if (road > 0.002) {






		float rut = exp(-pow((rut_d - rut_at) / rut_width, 2.0)) * (1.0 - dirt);


		float patch = fbm2(world_pos.xz * 0.16) * 0.5 + 0.5;
		if (rut_relief > 0.0) {


			float rx = (rut_d - rut_at) / rut_width;
			float lo = rx + rut_lip_at;
			float hi = rx - rut_lip_at;
			float dh = (2.0 * rx * rut * rut_sink
					- 4.0 * (lo * exp(-2.0 * lo * lo) + hi * exp(-2.0 * hi * hi)) * rut_lip)
					/ rut_width;

			float deep = road * road_use * mix(0.25, 1.0, smoothstep(0.30, 0.70, patch)) * (1.0 - dirt);
			road_grad += vec2(-dh * rut_gw.x, dh * rut_gw.y) * rut_relief * deep;
		}
		if (rut_many > 0.0) {


			float r_out = exp(-pow((rut_d - rut_at - rut_step) / rut_width, 2.0));
			float r_in = exp(-pow((rut_d - max(rut_at - rut_step * 0.8,
					rut_width)) / rut_width, 2.0));
			float on_out = smoothstep(0.38, 0.62, vnoise(world_pos.xz * 0.031
					+ vec2(3.1, 8.7)));
			float on_in = smoothstep(0.45, 0.70, vnoise(world_pos.xz * 0.043
					+ vec2(17.9, 2.3)));
			rut = max(rut, max(r_out * on_out, r_in * on_in) * rut_many * (1.0 - dirt));
		}
		rut_on = rut;
		float wear = 1.0 - rut * rut_depth + (1.0 - rut) * 0.035;


		wear *= mix(0.90, 1.06, patch);

		vec3 track = alb * rd_tint * wear;
#ifdef EAST_GROUND
#ifndef GL_LEAN



		vec2 e_road_grad = vec2(0.0);
		{
			vec2 c = world_pos.xz / (map_half * 2.0) + 0.5;
			float hh = east_road_probe / (map_half * 2.0);
			float q0 = texture(road_sdf, c).r;
			float qx1 = texture(road_sdf, c + vec2(hh, 0.0)).r;
			float qx0 = texture(road_sdf, c - vec2(hh, 0.0)).r;
			float qz1 = texture(road_sdf, c + vec2(0.0, hh)).r;
			float qz0 = texture(road_sdf, c - vec2(0.0, hh)).r;
			float qa = texture(road_sdf, c + vec2(hh, hh)).r;
			float qb = texture(road_sdf, c + vec2(hh, -hh)).r;
			float qc = texture(road_sdf, c + vec2(-hh, hh)).r;
			float qd = texture(road_sdf, c + vec2(-hh, -hh)).r;
			float hxx = qx1 * qx1 - 2.0 * q0 * q0 + qx0 * qx0;
			float hzz = qz1 * qz1 - 2.0 * q0 * q0 + qz0 * qz0;
			float hxz = (qa * qa - qb * qb - qc * qc + qd * qd) * 0.25;
			float th = 0.5 * atan(2.0 * hxz, hxx - hzz);
			vec2 e_across = vec2(cos(th), sin(th));
			vec2 e_along = vec2(-e_across.y, e_across.x);
			vec2 e_ruv = vec2(0.5 + rut_d / east_road_w, dot(world_pos.xz, e_along) / east_road_len);
			vec3 e_road = texture(east_road_albedo, e_ruv).rgb;


			float e_cross = 1.0 - smoothstep(0.25, 0.60, sqrt((hxx - hzz) * (hxx - hzz) + 4.0 * hxz * hxz)
					/ (abs(hxx + hzz) + 1e-6));
			vec2 e_ruv2 = vec2(0.5 + dot(world_pos.xz, e_along) / east_road_w, dot(world_pos.xz, e_across) / east_road_len);
			vec3 e_road2 = texture(east_road_albedo, e_ruv2).rgb;
			e_road = mix(e_road, mix(mix(e_road, e_road2, 0.5), min(e_road, e_road2), east_cross_min), e_cross);
			float e_rl = dot(e_road, vec3(0.2126, 0.7152, 0.0722));
			float e_wet = (1.0 - smoothstep(0.30, 0.52, e_rl)) * east_road_wet;
			e_road = mix(e_road, e_road * vec3(0.46, 0.43, 0.40), e_wet);
			e_road *= mix(vec3(1.0), vec3(0.46, 0.43, 0.40), smoothstep(0.52, 0.84, patch) * east_road_slush);
			track = mix(track, e_road, east_road_amt * (1.0 - dirt) * (1.0 - e_lane));
			track = mix(track, east_pack_col * (0.86 + 0.28 * patch), e_lane * 0.8);
			float e_ice = smoothstep(0.66, 0.82, vnoise(world_pos.xz * 0.11 + vec2(12.7, 3.1))) * east_road_ice
					* east_road_amt * (1.0 - dirt) * (1.0 - e_lane);
			track = mix(track, track * vec3(0.78, 0.82, 0.90), e_ice * 0.7);
			orm.g = mix(orm.g, 0.10, e_ice);
			vec3 e_rn = texture(east_road_normal, e_ruv).xyz * 2.0 - 1.0;
			vec2 e_rg = gradient_of(e_rn, normal_scale);
			vec2 e_gw = e_across * e_rg.x + e_along * e_rg.y;
			e_road_grad = vec2(e_gw.x, -e_gw.y);
		}
#endif
#endif






		if (city_streets > 0.0) {
#ifndef GL_LEAN
			float cd = max(texture(city_sdf, (world_pos.xz - city_at) / (city_span * 2.0) + 0.5).r * city_range,
					city_core) + road_wob * rut_follow;
			city_k = city_streets * (1.0 - dirt) * (1.0 - smoothstep(rd_half + 0.4, rd_half + 1.4, cd))
					* (1.0 - smoothstep(city_r * 0.92, city_r * 1.10, distance(world_pos.xz, city_at)));
#else




			float cd = rut_d;
			city_k = 0.0;
#endif
			if (city_k > 0.0) {
				float tr = city_tracks(cd, world_pos.xz, rd_half, city_core);



				float lying = smoothstep(0.36, 0.62, patch * 0.6 + vnoise(world_pos.xz * 0.11 + vec2(3.7, 9.2)) * 0.4);
				float kerb = smoothstep(rd_half * 0.58, rd_half * 1.02, cd);
				float mid = (1.0 - smoothstep(city_core + 0.1, city_core + 0.6, cd)) * 0.5;
				float keep = clamp(max(max(lying * 0.7, kerb * 0.9), mid) * (1.0 - tr * 0.92), 0.0, 1.0);
				city_sweep = 1.0 - keep * city_snow_keep;
				vec3 asph = city_asphalt * mix(0.84, 1.12, patch) * (1.0 - city_wheel_dark * tr);
				track = mix(track, asph, city_k);
				orm.g = mix(orm.g, mix(city_wet_rough + 0.2, city_wet_rough, tr), road * city_k);
			}
		}
		if (rd_dust > 0.0) {
			float tl = dot(alb, vec3(0.2126, 0.7152, 0.0722));
			vec3 dusty = mix(road_dust_col, road_rut_col, clamp(rut * rut_depth * 2.2, 0.0, 1.0))
					* mix(0.86, 1.10, patch) * clamp(tl * 3.4, 0.72, 1.28);
			track = mix(track, dusty, rd_dust);
		}
#ifdef REAL_ROAD
#ifndef GL_LEAN

		vec2 r_road_grad = vec2(0.0);
		float r_wet = 0.0;
		{

			vec2 c = world_pos.xz / (map_half * 2.0) + 0.5;
			float hh = real_road_probe / (map_half * 2.0);
			float q0 = texture(road_sdf, c).r;
			float qx1 = texture(road_sdf, c + vec2(hh, 0.0)).r;
			float qx0 = texture(road_sdf, c - vec2(hh, 0.0)).r;
			float qz1 = texture(road_sdf, c + vec2(0.0, hh)).r;
			float qz0 = texture(road_sdf, c - vec2(0.0, hh)).r;
			float qa = texture(road_sdf, c + vec2(hh, hh)).r;
			float qb = texture(road_sdf, c + vec2(hh, -hh)).r;
			float qc = texture(road_sdf, c + vec2(-hh, hh)).r;
			float qd = texture(road_sdf, c + vec2(-hh, -hh)).r;
			float hxx = qx1 * qx1 - 2.0 * q0 * q0 + qx0 * qx0;
			float hzz = qz1 * qz1 - 2.0 * q0 * q0 + qz0 * qz0;
			float hxz = (qa * qa - qb * qb - qc * qc + qd * qd) * 0.25;
			float th = 0.5 * atan(2.0 * hxz, hxx - hzz);
			vec2 r_across = vec2(cos(th), sin(th));
			vec2 r_along = vec2(-r_across.y, r_across.x);

			float r_cross = 1.0 - smoothstep(0.25, 0.60, sqrt((hxx - hzz) * (hxx - hzz) + 4.0 * hxz * hxz)
					/ (abs(hxx + hzz) + 1e-6));
			vec2 ruv = vec2(rut_d, dot(world_pos.xz, r_along)) / real_road_m;
			vec2 ruv2 = vec2(dot(world_pos.xz, r_along), dot(world_pos.xz, r_across)) / real_road_m;


			float r_mix = smoothstep(0.25, 0.75, vnoise(world_pos.xz * 0.23 + vec2(4.3, 11.9)));
			float vp = inversesqrt(r_mix * r_mix + (1.0 - r_mix) * (1.0 - r_mix));
			vec4 g0 = texture(real_road_albedo, vec3(ruv, 0.0));
			vec4 g1 = texture(real_road_albedo, vec3(vec2(-ruv.y, ruv.x) + vec2(0.37, 0.61), 0.0));
			vec4 m0 = texture(real_road_albedo, vec3(mix(ruv, ruv2, step(0.5, r_cross)), 1.0));
			vec4 m1 = texture(real_road_albedo, vec3(mix(ruv, ruv2, step(0.5, r_cross)) + vec2(0.5, 0.37), 1.0));
			vec3 gm = textureLod(real_road_albedo, vec3(0.5, 0.5, 0.0), 12.0).rgb;
			vec3 mm = textureLod(real_road_albedo, vec3(0.5, 0.5, 1.0), 12.0).rgb;
			vec3 grav = max(gm + (mix(g0.rgb, g1.rgb, r_mix) - gm) * vp, vec3(0.0));
			vec3 mud = max(mm + (mix(m0.rgb, m1.rgb, r_mix) - mm) * vp, vec3(0.0));
			float wheel = clamp(rut * 1.2, 0.0, 1.0) * real_rut_mud;
			vec3 surf = mix(grav, mud, wheel);
			float hgt = mix(mix(g0.a, g1.a, r_mix), mix(m0.a, m1.a, r_mix), wheel);


			float ruts = clamp(rut * 2.0, 0.0, 1.0);
			float pn = vnoise(world_pos.xz * 0.85 + vec2(21.7, 5.3)) * 0.6 + vnoise(world_pos.xz * 2.1 + vec2(3.1, 14.2)) * 0.4
					+ (0.5 - hgt) * 0.25;
			float damp = smoothstep(real_puddle_cut - 0.08, real_puddle_cut, pn) * ruts;
			r_wet = smoothstep(real_puddle_cut, real_puddle_cut + 0.025, pn) * ruts * real_puddle;
			surf = mix(surf, surf * vec3(0.70, 0.66, 0.62), damp * 0.4);
			surf = mix(surf, real_puddle_col, r_wet);
			track = mix(track, surf, real_road_amt * (1.0 - dirt));

			vec4 rn4 = mix(texture(real_road_normal, vec3(ruv, 0.0)), texture(real_road_normal,
					vec3(mix(ruv, ruv2, step(0.5, r_cross)), 1.0)), wheel);
			vec2 rnxy = rn4.xy * 2.0 - 1.0;
			vec3 rn = vec3(rnxy, sqrt(max(1.0 - dot(rnxy, rnxy), 0.0)));
			vec2 rg = gradient_of(rn, normal_scale) * real_road_relief * (1.0 - r_wet);
			vec2 gw = r_across * rg.x + r_along * rg.y;
			r_road_grad = vec2(gw.x, -gw.y);
		}
#endif
#endif


		alb = mix(alb, track, road);
		grad = mix(grad, grad * 0.30, road);
#ifdef REAL_ROAD
#ifndef GL_LEAN
		grad += r_road_grad * road * real_road_amt * (1.0 - dirt);





		{
			float band = smoothstep(rd_half - 1.0, rd_half - 0.2, road_d) * (1.0 - smoothstep(rd_half + 0.3, rd_half + 1.1, road_d));
			band *= smoothstep(0.30, 0.55, vnoise(world_pos.xz * 0.55 + vec2(8.1, 2.9)) * 0.7
					+ vnoise(world_pos.xz * 1.9 + vec2(1.3, 7.7)) * 0.3);
			float dens = max(band * real_stones_edge, real_stones_scatter * (1.0 - smoothstep(rd_half - 1.4, rd_half - 0.7, road_d)));
			dens *= real_road_amt * (1.0 - dirt);
			if (real_stone_dbg > 0.5) {
				alb = mix(alb, vec3(1.0, 0.0, 1.0), dens);
			} else if (dens > 0.001) {
				vec2 sp = world_pos.xz / real_stone_m;
				vec2 si = floor(sp);
				vec2 sf = fract(sp);
				float best = 9.0;
				float shade = 0.0;
				vec2 sd = vec2(0.0);
				for (int y = -1; y <= 1; y++) {
					for (int x = -1; x <= 1; x++) {
						vec2 g = vec2(float(x), float(y));
						vec2 cell = si + g;
						if (hash12(cell + vec2(7.3, 1.9)) >= dens) {
							continue;
						}
						vec2 o = hash22(cell) * 0.6 + 0.2;
						float rad = 0.30 + 0.28 * hash12(cell + vec2(3.1, 9.4));

						float a = hash12(cell + vec2(2.7, 6.1)) * 6.2832;
						vec2 d = g + o - sf;
						d = vec2(cos(a) * d.x - sin(a) * d.y, sin(a) * d.x + cos(a) * d.y)
								* vec2(1.0, 1.15 + 0.5 * hash12(cell + vec2(5.5, 2.2)));
						float wob = (vnoise(d * 3.1 + cell * 1.7) - 0.5) * 0.35;
						float q = length(d) / rad + wob;
						if (q < best) {
							best = q;
							shade = hash12(cell + vec2(11.7, 4.4));
							sd = (g + o - sf) / max(rad, 1e-3);
						}
					}
				}
				float stone = 1.0 - smoothstep(0.8, 1.0, best);
				if (stone > 0.0) {

					vec3 scol = mix(vec3(0.15, 0.143, 0.132), vec3(0.42, 0.40, 0.365), shade);
					scol *= mix(0.62, 1.0, smoothstep(0.95, 0.35, best));
					alb = mix(alb, scol, stone);
					grad += vec2(-sd.x, sd.y) * 2.5 * stone;
					orm.g = mix(orm.g, 0.68, stone);
				}
			}
		}
#endif
#endif
#ifdef EAST_GROUND
#ifndef GL_LEAN
		grad += e_road_grad * road * east_road_amt * (1.0 - dirt) * (1.0 - e_lane);
#endif
#endif
		orm.g = mix(orm.g, orm.g * 0.94 + 0.04, road);
#ifdef REAL_ROAD
#ifndef GL_LEAN
		orm.g = mix(orm.g, real_puddle_rough, r_wet * road * real_road_amt);
#endif
#endif







		if (rd_mark > 0.001 && road_d < rd_half) {








			vec2 muv = world_pos.xz / (map_half * 2.0) + 0.5;
			float mstep = 1.6 / (map_half * 2.0);
			float m0 = texture(road_sdf, muv).r;
			float ax = abs(texture(road_sdf, muv + vec2(mstep, 0.0)).r - m0)
					+ abs(texture(road_sdf, muv - vec2(mstep, 0.0)).r - m0);
			float az = abs(texture(road_sdf, muv + vec2(0.0, mstep)).r - m0)
					+ abs(texture(road_sdf, muv - vec2(0.0, mstep)).r - m0);









			float run = ax > az ? world_pos.z : world_pos.x;



			float jstep = mark_junction_r / (map_half * 2.0);
			float jx = max(texture(road_sdf, muv + vec2(jstep, 0.0)).r,
					texture(road_sdf, muv - vec2(jstep, 0.0)).r) * road_range;
			float jz = max(texture(road_sdf, muv + vec2(0.0, jstep)).r,
					texture(road_sdf, muv - vec2(0.0, jstep)).r) * road_range;
			float open_f = max(jx, jz);
			float period = max(mark_dash + mark_gap, 0.4);
			float along = fract(run / period) * period;








			float da = max(fwidth(run), 0.01);
			float dash = smoothstep(0.0, da * 2.0, along)
					* (1.0 - smoothstep(mark_dash - da * 2.0, mark_dash, along));
			float aa = max(fwidth(road_d), 0.004);
			float centre = 1.0 - smoothstep(mark_w - aa, mark_w + aa, road_d);
			float edge_at = max(rd_half - mark_edge_in, mark_w * 2.5);
			float edge = (1.0 - smoothstep(mark_w - aa, mark_w + aa,
					abs(road_d - edge_at))) * mark_edge;
			float paint = max(centre * dash, edge);
			paint *= smoothstep(mark_junction_at * 0.72, mark_junction_at,
					open_f);


			float scuff = fbm2(world_pos.xz * mark_wear_scale) * 0.5 + 0.5;
			paint *= smoothstep(mark_wear, mark_wear + 0.26, scuff);
			float lies = fbm2(world_pos.xz * mark_snow_scale
					+ vec2(31.7, 11.3)) * 0.5 + 0.5;
			paint *= 1.0 - mark_snow * smoothstep(0.34, 0.72, lies);
			paint *= road * rd_mark;
			alb = mix(alb, mark_tint, paint);
			orm.g = mix(orm.g, mark_rough, paint);
		}
	}










	if (rd_pave > 0.001 && road_d < rd_half + rd_pave + pave_soft) {
		float outer = rd_half + rd_pave;
		pave = smoothstep(rd_half - pave_kerb_soft,
					rd_half + pave_kerb_soft, road_d)
				* (1.0 - smoothstep(outer - pave_soft, outer + pave_soft * 0.4,
					road_d));







		vec2 fuv = world_pos.xz / (map_half * 2.0) + 0.5;
		float step_uv = 1.5 / 512.0;
		float here = texture(road_sdf, fuv).r;
		vec2 slope_d = vec2(
				texture(road_sdf, fuv + vec2(step_uv, 0.0)).r - here,
				texture(road_sdf, fuv + vec2(0.0, step_uv)).r - here);
		float dlen = length(slope_d);
		vec2 out_dir = dlen > 1e-7 ? slope_d / dlen : vec2(1.0, 0.0);













		float kt = clamp((road_d - (rd_half - pave_kerb_soft))
				/ (2.0 * pave_kerb_soft), 0.0, 1.0);
		float dk = 6.0 * kt * (1.0 - kt) / (2.0 * pave_kerb_soft);
		kerb_grad = -dk * pave_kerb * pave_relief
				* vec2(out_dir.x, -out_dir.y) * pave;













		vec2 sc = world_pos.xz / max(pave_slab, 0.05);
		vec2 cf = fract(sc);
		float gx = min(cf.x, 1.0 - cf.x);
		float gy = min(cf.y, 1.0 - cf.y);
		float joint = 1.0 - smoothstep(pave_joint * 0.35, pave_joint,
				min(gx, gy));
		float cell = hash12(floor(sc));
		float wear = fbm2(world_pos.xz * 0.21) * 0.5 + 0.5;

		vec3 slab = pave_tint
				* (1.0 + (cell - 0.5) * pave_vary)
				* mix(1.0, 0.78 + wear * 0.30, pave_wear)
				* (1.0 - joint * pave_joint_dark);
		alb = mix(alb, deck_alb * slab, pave);



		orm.g = mix(orm.g, mix(pave_rough, 0.95, joint), pave);
		orm.r = mix(orm.r, orm.r * (1.0 - joint * 0.25), pave);
	}









	float dug_d = texture(trench_sdf, world_pos.xz / (map_half * 2.0) + 0.5).r
			* trench_range;



#ifndef GL_LEAN
	if (farm_dug_on > 0.0) {
		float rd = texture(farm_dug, world_pos.xz / (farm_half * 2.0) + 0.5).r;
		dug_d = min(dug_d, rd * farm_dug_range + smoothstep(0.85, 1.0, rd) * 10.0);
	}
#endif




	float dug_raw = dug_d;
	float dug = 0.0;
	float dug_sweep = 0.0;
	float dug_lump = 0.0;
	if (trench_look < 0.5 || dug_raw < trench_reach + trench_soft + trench_wobble
			+ (trench_clods > 0.0 ? trench_clod_reach : 0.0)) {


		float dug_hold = trench_hold > 0.0
				? smoothstep(trench_hold * 0.25, trench_hold, dug_d) : 1.0;
		dug_d += fbm2(world_pos.xz * trench_wobble_scale) * trench_wobble * dug_hold;
		dug = smoothstep(trench_reach + trench_soft,
				trench_reach - trench_soft * 0.6, dug_d);

		if (trench_clods > 0.0) {
			float ring = 1.0 - smoothstep(trench_reach,
					trench_reach + trench_soft + trench_clod_reach, dug_d);
			float lump = vnoise(world_pos.xz / max(trench_clod_m, 0.05) + vec2(3.1, 7.7)) * 0.7
					+ vnoise(world_pos.xz / max(trench_clod_m * 0.45, 0.03) + vec2(9.4, 1.2)) * 0.3;
			dug = max(dug, smoothstep(0.66, 0.80, lump) * ring * trench_clods);
			dug_lump = lump;
		}


		dug_sweep = dug * mix(1.0, clamp(1.0 - dug_d
				/ max(trench_reach + trench_soft * 0.5, 0.01), 0.0, 1.0), trench_sweep_edge);
	}

	if (dug > 0.002) {



		float clump = fbm2(world_pos.xz * 0.22) * 0.5 + 0.5;
		float churn = mix(1.0 - trench_clump, 1.0 + trench_clump * 0.55, clump);


		float near_lip = clamp(1.0 - dug_d / max(trench_reach, 0.01), 0.0, 1.0);
		vec3 turned = alb * trench_tint * churn;
		turned = mix(turned, trench_spoil * churn, trench_spoil_mix);
		alb = mix(alb, turned, dug);




		grad = mix(grad, grad * (1.35 + near_lip * 0.5), dug);
		orm.g = mix(orm.g, 0.96, dug);
		orm.r = mix(orm.r, orm.r * (1.0 - near_lip * 0.22), dug);




		if (trench_crumbs > 0.5 && world_pos.y < -0.006 && dug_raw < 1.2) {
			float edge = smoothstep(-0.006, -0.05, world_pos.y);
			float crumb = smoothstep(0.52, 0.72, dug_lump) * edge;
			alb *= 1.0 - 0.30 * crumb;
			grad *= 1.0 + 0.9 * crumb;
			orm.g = mix(orm.g, 1.0, crumb);
		}
	}










	vec2 settle_grad = vec2(0.0);
	float trod = 0.0;
	vec4 settle_dirt = vec4(0.0);
	vec2 settled = settle_cut(alb, settle_grad, trod, orm, world_pos, settle_dirt);






	float track = 0.0;
	float veh_keep = 1.0;




	float pit_p = 0.0;
	float pit_px = max(fwidth(world_pos.x), fwidth(world_pos.z));
	float pit_texel = track_fine_tile / max(track_fine_n, 1.0);
	vec2 pit_slope = vec2(0.0);
	float pit_bowl = 0.0;
	float pit_sink = 0.0;
	float pit_spray_at = 0.0;
	if (track_active > 0.5 || trod > 0.0) {







		vec2 straight_uv = world_pos.xz / (track_half * 2.0) + 0.5;
		vec4 human_tk;
		vec4 vehicle_tk;
#ifdef GL_LEAN



		{
			vec2 tw = world_pos.xz
				+ vec2(fbm2(world_pos.xz * track_wobble_scale),
					fbm2(world_pos.xz * track_wobble_scale + vec2(19.7, 4.3)))
					* track_wobble
				+ vec2(fbm2(world_pos.xz * track_jitter_scale),
					fbm2(world_pos.xz * track_jitter_scale + vec2(7.1, 31.5)))
					* track_jitter;
			human_tk = vec4(0.0);
			vehicle_tk = texture(track_map, tw / (track_half * 2.0) + 0.5);
		}
#else
		if (track_fine_on > 0.5) {



			vec2 fine_p = world_pos.xz + (vec2(vnoise(world_pos.xz * track_fine_jitter_scale),
				vnoise(world_pos.xz * track_fine_jitter_scale + vec2(7.1, 31.5))) - 0.5)
				* (2.0 * track_fine_jitter);
			vec2 ftc = (fine_p + track_half) / track_fine_tile;
			vec2 fine_mark = vec2(0.0);
			if (ftc.x >= 0.0 && ftc.y >= 0.0 && ftc.x < track_fine_grid
					&& ftc.y < track_fine_grid) {
				vec2 fine_page = texelFetch(track_page, ivec2(ftc), 0).rg;
				float fine_layer = floor(fine_page.r * 255.0 + 0.5);
				if (fine_layer > 0.5) {


					vec2 fine_uv = (fract(ftc) * track_fine_n + 1.0) / (track_fine_n + 2.0);
					fine_mark = textureLod(track_fine, vec3(fine_uv, fine_layer - 1.0), 0.0).rg;





					if (fine_page.g > 0.5 && pit_amount > 0.0) {
						vec4 pg = textureGather(track_pits, vec3(fine_uv, fine_layer - 1.0), 0);
						vec4 pv = vec4(pg.w, pg.z, pg.x, pg.y);
						vec2 ptc = fract(ftc) * track_fine_n + 1.0;
						vec2 pbase = floor(ptc - 0.5);
						vec2 pblend = ptc - 0.5 - pbase;
						pit_p = mix(mix(pv.x, pv.y, pblend.x), mix(pv.z, pv.w, pblend.x),
							pblend.y);
						if (pit_p > 0.001 && pit_resolve(pit_texel, pit_px) > 0.001) {
							pit_sites(ptc - pbase, floor(ftc) * track_fine_n + pbase - 1.0,
								pv, pit_texel, pit_px, pit_slope, pit_bowl, pit_sink,
								pit_spray_at);
						}
					}
				}
			}


			vec4 coarse_tk = texture(track_map, straight_uv);
			vehicle_tk = vec4(fine_mark.r, coarse_tk.g, coarse_tk.b, 1.0);
			human_tk = vec4(fine_mark.g, 0.0, 0.0, 0.0);
		} else {
			vec2 tw = world_pos.xz
				+ vec2(fbm2(world_pos.xz * track_wobble_scale),
					fbm2(world_pos.xz * track_wobble_scale + vec2(19.7, 4.3)))
					* track_wobble
				+ vec2(fbm2(world_pos.xz * track_jitter_scale),
					fbm2(world_pos.xz * track_jitter_scale + vec2(7.1, 31.5)))
					* track_jitter;
			human_tk = texture(human_track_map, straight_uv);
			vehicle_tk = texture(track_map,
				tw / (track_half * 2.0) + 0.5);
		}
#endif
		float vehicle_bit = smoothstep(0.20, 0.80, vehicle_tk.a);



		float human_shape = smoothstep(0.030, 0.12, human_tk.r);
		float human_track = human_tk.r * human_shape;

		human_track = max(human_track, trod);
		float vehicle_track = vehicle_tk.r * vehicle_bit;
		float vehicle_owns = step(human_track, vehicle_track);
		vec4 tk = mix(vec4(human_track, 0.0, 0.0, 0.0), vehicle_tk,
			vehicle_owns);
		track = max(human_track, vehicle_track);
		tk.r = track;


		tk.a = vehicle_owns * vehicle_bit;
		veh_keep = 1.0 - track_fade * tk.a;
		if (track > 0.004) {























			float mark = sqrt(track);
			vec2 dir = tk.gb * 2.0 - 1.0;
			float dlen = length(dir);
			vec2 fwd = dlen > 0.05 ? dir / dlen : vec2(1.0, 0.0);





			float along = dot(world_pos.xz, fwd);
			float cleat = sin(along * (6.2831853 / max(track_cleat_pitch, 0.02)));


			cleat *= fbm2(world_pos.xz * 0.9) * 0.6 + 0.4;




			cleat += track_grouser * 0.34 * sin(along
				* (6.2831853 / max(track_cleat_pitch, 0.02)) * 3.0);


			cleat *= tk.a;









			float rim = smoothstep(0.05, 0.42, track)
				* (1.0 - smoothstep(0.42, 0.92, track));


			float wear = 1.0 - track * 0.16 + cleat * track_cleat * track



				+ rim * track_rim * 0.09;





			vec3 contact_tint = track_tint * mix(1.0, 0.36, 1.0 - tk.a);
			vec3 churn = alb * contact_tint * wear;









			float human_grain = fbm2(world_pos.xz * 7.5) * 0.5 + 0.5;
			float human_detail = mix(0.84 + human_grain * 0.22, 1.0, tk.a);
			float tone_presence = mix(track, min(mark * 1.28, 0.90), 1.0 - tk.a)
				* human_detail;
			alb = mix(alb, churn, tone_presence * veh_keep);




			grad = mix(grad, grad * (1.0 + track_relief * (1.0 + rim * track_rim)),
				mark * human_detail * veh_keep);
			orm.g = mix(orm.g, 0.95, mark);
			orm.r = mix(orm.r, orm.r * (1.0 - track * 0.20), mark);
		}
	}

















	float pit_sweep = pit_cut(alb, grad, orm, pit_p, pit_texel, pit_px,
		pit_slope, pit_bowl, pit_sink, pit_spray_at);
	float crater_shade = 0.0;
	vec3 hole = crater_cut(alb, grad, orm, world_pos, INV_VIEW_MATRIX[2].xyz, canopy_sun, crater_shade);






















	float dune_h = 0.0;
	vec2 dune_dh = vec2(0.0);
	float dune_at = 0.0;
	if (dune_amount > 0.0) {
		dune_h = dune_body(world_pos.xz, dune_dh);






		if (dune_vary > 0.0) {
			float vy = vnoise(world_pos.xz * dune_vary_scale + vec2(5.31, 9.07));
			float m = mix(1.0 - dune_vary, 1.0 + dune_vary * 0.30, vy);
			dune_h *= m;
			dune_dh *= m;
		}




		float fld = fbm2(world_pos.xz * dune_field_scale) * 0.5 + 0.5;
		dune_at = dune_amount * mix(dune_field_min, 1.0,
				smoothstep(0.34, 0.74, fld));
	}

#ifdef EAST_GROUND

	float macro = 0.5;
#else
	float macro = fbm2(world_pos.xz * drift_scale) * 0.5 + 0.5;
#endif
#ifdef EAST_GROUND





	float e_cov1 = 1.0;
	float e_dark = 0.0;
	float e_even = 0.0;
	float e_town = 0.0;



	float e_m3 = 0.0;
	float e_drift = 0.0;
	float e_lee = 0.0;
	float e_sm = 0.0;
	{
		const vec3 W = vec3(0.2126, 0.7152, 0.0722);
		vec2 e_suv = pw / sand_metres;
		float e_c = cos(sand_turn);
		float e_s = sin(sand_turn);
		e_suv = vec2(e_c * e_suv.x - e_s * e_suv.y, e_s * e_suv.x + e_c * e_suv.y);


		vec2 e_suv3 = east_turn(pw, east_alt_turn) / (sand_metres * east_alt_size) + vec2(0.61, 0.17);
		vec2 e_d1x = dFdx(e_suv);
		vec2 e_d1y = dFdy(e_suv);
		vec2 e_d3x = dFdx(e_suv3);
		vec2 e_d3y = dFdy(e_suv3);
		e_m3 = smoothstep(0.5 - east_alt_soft, 0.5 + east_alt_soft,
				vnoise(east_turn(world_pos.xz, 0.61) * east_alt_scale + vec2(5.3, 1.9))) * east_alt;
		float e_f1 = 0.0;
		float e_b1 = 0.0;
		if (e_m3 < 1.0) {
			e_f1 = dot(textureGrad(sand_albedo, e_suv, e_d1x, e_d1y).rgb, W);
			e_b1 = dot(textureLod(sand_albedo, e_suv, east_cov_lod).rgb, W);
		}
		if (e_m3 > 0.0) {
			e_f1 = mix(e_f1, dot(textureGrad(sand_albedo, e_suv3, e_d3x, e_d3y).rgb, W), e_m3);
			e_b1 = mix(e_b1, dot(textureLod(sand_albedo, e_suv3, east_cov_lod).rgb, W), e_m3);
		}
		vec2 e_uv2 = east_turn(pw, 0.83) / (sand_metres * 2.6) + vec2(0.29, 0.71);
		float e_b2 = dot(textureLod(sand_albedo, e_uv2, east_cov_lod).rgb, W);
		float e_l1 = mix(e_b1, e_f1, east_cov_fine);
		e_cov1 = smoothstep(east_cov_lo, east_cov_hi, e_l1);
		e_dark = 1.0 - smoothstep(east_cov_lo, east_cov_hi, e_f1);


		e_even = smoothstep(0.54, 0.70, e_vn2(world_pos.xz * east_even_scale + vec2(7.1, 2.9))) * east_even;


#ifdef EAST_TOWNS
		if (e_tk < 1.35) {
			e_town = (1.0 - smoothstep(0.7, 1.35, e_tk))
#else
		float e_td = distance(world_pos.xz, east_town_c);
		if (e_td < east_town_r * 1.35) {
			e_town = (1.0 - smoothstep(east_town_r * 0.7, east_town_r * 1.35, e_td))
#endif
					* (0.6 + 0.4 * smoothstep(0.30, 0.75, e_vn2(world_pos.xz * 0.05 + vec2(2.3, 8.1))));
		}
		float e_cov = smoothstep(east_cov_lo + 0.03 * e_town, east_cov_hi + 0.03 * e_town, mix(e_l1, e_b2, east_cov_far));
		e_cov = mix(e_cov, max(e_cov, 0.80), e_even);

		e_sm = smoothstep(east_smooth_lo, east_smooth_lo + east_smooth_soft, e_sn) * east_smooth;

		float e_out = max(abs(world_pos.x), abs(world_pos.z)) / max(map_half, 1.0);
		float e_plain = smoothstep(east_plain_from, east_plain_to, e_out) * east_plain;
		e_sm = max(e_sm, e_plain * 0.9);
		e_cov = mix(e_cov, max(e_cov, east_smooth_cover), e_sm);
		e_cov = mix(e_cov, 1.0, e_plain * 0.8);
		macro = mix(macro, e_cov, east_cov_mix);
	}
#endif
	float sand_amt = clamp(((macro + sand_cover - 1.0) / sand_softness)
			+ (orm.b - 0.5) * 0.40 + 0.5
			+ dune_h * dune_bed * dune_at, 0.0, 1.0);
	sand_amt = smoothstep(0.0, 1.0, sand_amt);
#ifdef ROCK_GROUND

	sand_amt = min(sand_amt, rock_sand_cap);
#endif










	int farm_kind = 0;
	float farm_in = 0.0;
	float farm_hin = 0.0;
	float farm_edge = 0.0;
	float farm_row = 0.5;
	float farm_line = 0.0;
	float farm_shade = 0.5;
	float farm_across = 0.0;
	vec2 farm_grad = vec2(0.0);


	float farm_along = 0.0;
	float farm_weed = 0.0;
	vec2 farm_fdir = vec2(1.0, 0.0);
	float farm_fp = max(length(dFdx(world_pos.xz)), length(dFdy(world_pos.xz)));

	vec2 farm_wdx = dFdx(world_pos.xz);
	vec2 farm_wdy = dFdy(world_pos.xz);
#ifdef ROCK_GROUND


	if (farm_active > 0.0 && rock_amt < 0.5) {
#else
	if (farm_active > 0.0) {
#endif
		vec2 fuv = world_pos.xz / (farm_half * 2.0) + 0.5;
#ifdef FAR_GROUND



		fuv = clamp(world_pos.xz, vec2(-map_half), vec2(map_half)) / (farm_half * 2.0) + 0.5;
#endif
		int fpx = int(farm_px);





		vec4 fid = texelFetch(farm_map, clamp(ivec2(fuv * farm_px), ivec2(0),
				ivec2(fpx - 1)), 0);
		farm_kind = int(fid.r * 255.0 + 0.5);
		farm_shade = fid.b;
		float fedge = texture(farm_map, fuv).a * 63.75 - farm_edge_bias;
		farm_edge = fedge;


		vec2 lee_gw = vec2(0.0);
		if (farm_lee > 0.0) {
			vec2 wdx = dFdx(world_pos.xz);
			vec2 wdy = dFdy(world_pos.xz);
			float edx = dFdx(fedge);
			float edy = dFdy(fedge);
			float det = wdx.x * wdy.y - wdx.y * wdy.x;
			lee_gw = vec2(wdy.y * edx - wdx.y * edy, wdx.x * edy - wdy.x * edx)
					/ (abs(det) > 1e-9 ? det : 1e-9);
		}
		float fang = fid.g * PI;
		vec2 fperp = vec2(-sin(fang), cos(fang));
		float cover = sand_amt;
		float spacing = 0.0;
		float relief = 0.0;
		float pull = 0.0;
		if (farm_kind == 1) {
			cover = farm_plough_cover;
			spacing = farm_plough_rows;
			relief = farm_plough_relief;
			pull = farm_plough_drift;
		} else if (farm_kind == 2) {
			cover = farm_stubble_cover;
			spacing = farm_stubble_rows;
			relief = 0.25;
		} else if (farm_kind == 3) {
			cover = farm_fallow_cover;
		} else if (farm_kind == 4) {
			cover = farm_shoots_cover;
			spacing = farm_shoots_rows;
			relief = 0.35;
			pull = 0.60;
		} else if (farm_kind == 5) {
			cover = farm_sunflower_cover;
			spacing = farm_sunflower_rows;
			relief = 0.45;
			pull = 0.20;
		} else if (farm_kind == 6) {
			cover = farm_scorch_cover;
		}


		if (farm_kind >= 1 && farm_kind <= 6 && fedge > 0.0) {
			farm_in = smoothstep(0.0, farm_headland, fedge);










			if (farm_edge_warp > 0.0 && fedge < farm_edge_warp + farm_headland * 2.4 + farm_edge_patch_reach * 1.5) {
				vec2 key = vec2(farm_shade * 17.0, farm_shade * 5.0);
				float fine = vnoise(world_pos.xz * 0.27 + key) - 0.5;
				float mid = vnoise(world_pos.xz * 0.065 + key.yx) - 0.5;
				float wide = vnoise(world_pos.xz * 0.024 + key * 0.37) - 0.5;
				float w = clamp(0.55 + (macro - 0.5) * 0.6 + mid * 0.8 + wide * 1.0 + fine * 0.3, 0.08, 1.0);
				float fe = fedge - w * farm_edge_warp;
				float hl = farm_headland * mix(0.55, 2.4, smoothstep(0.25, 0.8, macro));
				farm_in = smoothstep(0.0, hl, fe);



				if (farm_edge_rag > 0.0) {
					float pn = vnoise(world_pos.xz * 0.21 + key.yx * 1.3) * 0.6
							+ vnoise(world_pos.xz * 0.55 + key * 2.1) * 0.4;
					float rag = smoothstep(0.30, 0.70, clamp(fe / hl, -0.5, 1.0) + (pn - 0.5) * 1.6 * farm_edge_rag);
					farm_in = mix(farm_in, rag, min(farm_edge_rag, 1.0));
				}
				float reach = farm_edge_patch_reach * (0.5 + macro);
				farm_in *= 1.0 - farm_edge_patch * smoothstep(0.62, 0.82, macro * 0.5 + wide + 0.25 + fine * 0.35)
						* (1.0 - smoothstep(0.0, reach, fedge));
			}



			vec2 fdir = vec2(fperp.y, -fperp.x);
			float along = dot(world_pos.xz, fdir);
			farm_along = along;
			farm_fdir = fdir;
			farm_across = dot(world_pos.xz, fperp)
					+ fbm2(world_pos.xz * 0.019 + vec2(farm_shade * 31.0))
					* farm_row_wobble * 2.4
					+ (vnoise(vec2(along * 0.45, farm_shade * 53.0)) - 0.5) * 0.10;
			if (spacing > 0.0) {





				float ph = farm_across / spacing;
				float ri = floor(ph);
				vec2 rr = hash22(vec2(ri, floor(farm_shade * 255.0)));
				float wid = mix(0.30, 0.46, rr.y);
				float dd = (fract(ph) - 0.5 - (rr.x - 0.5) * farm_row_jitter) / wid;
				float clod = vnoise(vec2(along * 2.1 / spacing, ri * 7.13));
				float run = smoothstep(farm_row_break, farm_row_break + 0.22,
						vnoise(vec2(along * 0.09, ri * 3.71 + 11.0)));
				float patchy = mix(1.0 - farm_row_patch, 1.0,
						smoothstep(0.30, 0.70, vnoise(world_pos.xz * 0.045 + vec2(5.0))));
				float amp = mix(1.0 - farm_row_clod, 1.0, clod) * run * patchy
						* mix(0.75, 1.10, rr.x);
				float inside = step(abs(dd), 1.0);
				float h = amp * (1.0 - dd * dd) * inside;








				float ph_px = (abs(dot(fperp, farm_wdx)) + abs(dot(fperp, farm_wdy))) / spacing;
				if (farm_row_filter == 1) {
					ph_px = fwidth(ph);
				} else if (farm_row_filter == 2) {
					ph_px = 0.0;
				}
				float keep = 1.0 - smoothstep(0.25, 0.55, ph_px);
				farm_row = mix(0.45, h, keep);


				float stalks = 1.0;
				if (farm_kind == 2 || farm_kind == 5) {
					stalks = smoothstep(0.38, 0.62, vnoise(vec2(
							along * (farm_kind == 2 ? 11.0 : 4.5), ri * 1.7)));
				}
				farm_line = smoothstep(0.55, 0.95, h) * stalks * keep;


				if (farm_kind == 1 && farm_plough_weeds > 0.0) {
					float run_w = smoothstep(0.52, 0.80, vnoise(vec2(along * 0.42, ri * 5.3 + 2.0)));
					farm_weed = mix(0.12, (1.0 - smoothstep(0.0, 0.3, h)) * run_w, keep);
				}




				float slope = amp * (-2.0 * dd) * inside / wid * relief * 0.05 * keep;
				farm_grad = vec2(-slope * fperp.x, slope * fperp.y);
			}



			float mine = clamp(cover + (macro - 0.5) * 0.55
					+ (0.5 - farm_row) * pull * 1.6, 0.0, 1.0);


			if (farm_kind == 1 && farm_plough_weeds > 0.0) {
				vec2 wk = vec2(farm_shade * 23.0, farm_shade * 41.0);
				float wp = vnoise(world_pos.xz * 0.045 + wk) * 0.5 + vnoise(world_pos.xz * 0.17 + wk.yx) * 0.3
						+ vnoise(world_pos.xz * 0.52 + wk * 0.7) * 0.2;
				float fw = farm_plough_weeds * mix(0.35, 1.0, fract(farm_shade * 7.31 + 0.21));


				mine = clamp(mine + smoothstep(0.50, 0.76, wp + (macro - 0.5) * 0.3) * fw * 1.15 + farm_weed * fw * 0.8,
						0.0, 1.0);
			}
#ifdef EAST_TOWNS









			if (east_streak > 0.0 && farm_kind == 1) {
				float e_thin = clamp(1.25 - macro, 0.35, 1.0);
				float e_s1 = vnoise(vec2(farm_across / east_streak_w, farm_along / east_streak_len + farm_shade * 41.0));
				float e_s2 = vnoise(vec2(farm_across / (east_streak_w * 0.38), farm_along / (east_streak_len * 0.45)
						+ farm_shade * 13.0 + 7.0));
				mine = clamp(mine + ((e_s1 - 0.5) * 0.75 + (e_s2 - 0.5) * 0.45) * east_streak * e_thin, 0.0, 1.0);
			}
			if (east_tram > 0.0 && (farm_kind == 2 || farm_kind == 3 || farm_kind == 5)
					&& fract(farm_shade * 3.91 + 0.37) < east_tram_share) {
				float e_sp = mix(east_tram_every.x, east_tram_every.y, fract(farm_shade * 7.13));
				float e_q = farm_across / e_sp + farm_shade * 3.7;
				float e_wheel = abs(abs(fract(e_q) - 0.5) * e_sp - east_tram_gauge * 0.5);
				float e_px = max(abs(dot(fperp, farm_wdx)) + abs(dot(fperp, farm_wdy)), 1e-3);
				float e_hw = east_tram_w * 0.5;
				float e_wcov = clamp((min(e_wheel + e_px * 0.5, e_hw) - max(e_wheel - e_px * 0.5, -e_hw)) / e_px, 0.0, 1.0);
				float e_run = smoothstep(0.28, 0.52, vnoise(vec2(farm_along * 0.03, floor(e_q) * 3.1 + farm_shade * 7.0)));
				mine = clamp(mine - e_wcov * e_run * east_tram * mix(0.75, 1.0, clamp(1.2 - macro, 0.0, 1.0)), 0.0, 1.0);
			}
#endif
			if (farm_lee > 0.0 && fedge < farm_lee_reach * 1.35) {


				float gl = length(lee_gw);
				float into = gl > 1e-4 ? dot(lee_gw / gl, normalize(wind_dir)) : 0.0;
				float reach = farm_lee_reach * (0.65 + 0.7 * macro);
				float drift = clamp(into * 1.6, 0.0, 1.0)
						* (1.0 - smoothstep(0.0, reach, fedge)) * farm_lee;
#ifdef EAST_GROUND
				e_lee = drift * farm_in;
#endif
				float bare = clamp(-into * 1.6, 0.0, 1.0)
						* (1.0 - smoothstep(0.0, reach * 0.5, fedge)) * farm_lee_scour;
				mine = mix(mine * (1.0 - bare), 1.0, drift);
				farm_row = mix(farm_row, 0.5, drift);
				farm_line *= 1.0 - drift;
				farm_grad *= 1.0 - drift * 0.85;
			}
#ifdef EAST_GROUND
			mine = clamp(mine + (farm_shade - 0.5) * east_field_vary, 0.0, 1.0);
#endif
			sand_amt = mix(sand_amt, mine, farm_in);
		} else if (farm_kind == 7) {


			farm_hin = farm_edge_bias > 0.0 ? smoothstep(0.0, farm_hedge_soft, fedge) : 1.0;
			sand_amt = mix(sand_amt, clamp(farm_hedge_cover
					+ (macro - 0.5) * 0.40, 0.0, 1.0), 0.85 * farm_hin);
		}
	}








	float war_bowl = 0.0;
	float war_rut = 0.0;
	float war_burn = 0.0;
	vec2 war_grad = vec2(0.0);
#ifndef GL_LEAN
	if (farm_scars > 0.0) {
		vec2 wuv = world_pos.xz / (farm_half * 2.0) + 0.5;
#ifdef FAR_GROUND

		wuv = clamp(world_pos.xz, vec2(-map_half), vec2(map_half)) / (farm_half * 2.0) + 0.5;
#endif
		float wt = 1.0 / farm_war_px;
		vec4 w0 = texture(farm_war, wuv);
		vec4 wx = texture(farm_war, wuv + vec2(wt, 0.0));
		vec4 wz = texture(farm_war, wuv + vec2(0.0, wt));

		float h0 = w0.g * farm_rim_height - w0.r * farm_bowl_depth;
		float hx = wx.g * farm_rim_height - wx.r * farm_bowl_depth;
		float hz = wz.g * farm_rim_height - wz.r * farm_bowl_depth;
		float tm = farm_half * 2.0 * wt;
		war_grad = vec2(-(hx - h0) / tm, (hz - h0) / tm);
		war_bowl = smoothstep(farm_crater_edge, farm_crater_edge + 0.55,
				w0.r + (farm_crater_tear > 0.0 && w0.r > 0.0 ? fbm2(world_pos.xz * 0.85) * farm_crater_tear : 0.0));



		sand_amt *= 1.0 - war_bowl * farm_crater_sweep;
		sand_amt = min(1.0, sand_amt + w0.g * farm_rim_drift);


		float td = w0.b * farm_track_range + (vnoise(world_pos.xz * 1.3) - 0.5) * 0.10;
		war_rut = smoothstep(farm_rut_w, farm_rut_w * 0.1, abs(td - farm_rut_at));



		war_rut *= mix(0.40, 1.0, vnoise(world_pos.xz * 0.07));
		float trodden = smoothstep(1.3, 0.7, td) * 0.35;
		sand_amt *= 1.0 - (war_rut + trodden) * farm_rut_sweep;






		if (w0.a > 0.004) {
			float bn = vnoise(world_pos.xz * 0.045) * 0.50
					+ vnoise(world_pos.xz * 0.19) * 0.32
					+ vnoise(world_pos.xz * 0.83) * 0.18;
			float torn = w0.a + (bn - 0.5) * 0.85 * smoothstep(0.02, 0.30, w0.a);
			war_burn = smoothstep(0.34, 0.60, torn);
			war_burn *= mix(0.50, 1.0,
					smoothstep(0.25, 0.65, vnoise(world_pos.xz * 0.31 + 17.0)));
		}
		sand_amt *= 1.0 - war_burn * 0.6;
	}
#endif





	float crown = road_crown * (1.0 - smoothstep(rut_at - rut_width * 1.7,
			rut_at - rut_width * 0.5, rut_d));




	if (city_k > 0.0) {
		sand_amt *= 1.0 - road * mix(road_sweeps * (1.0 - crown)
				* (1.0 - road_shoulder_keep * (1.0 - rut_on)) * road_use, city_sweep, city_k)
				* (1.0 - 0.35 * dirt);
	} else {
		float e_sweep = road_sweeps;
#ifdef EAST_GROUND

		e_sweep *= 1.0 - east_track_snow * (1.0 - rut_on)
#ifdef EAST_TOWNS
				* smoothstep(1.0, 1.5, e_tk);
#else
				* smoothstep(east_town_r, east_town_r * 1.5, distance(world_pos.xz, east_town_c));
#endif

		e_sweep *= mix(1.0, 0.08 + 0.8 * (1.0 - smoothstep(0.7, 2.1, rut_d + (vnoise(world_pos.xz * 0.6 + vec2(2.1, 5.5))
				- 0.5) * 0.9)), e_lane);
#endif
		sand_amt *= 1.0 - road * e_sweep * (1.0 - crown)
				* (1.0 - road_shoulder_keep * (1.0 - rut_on)) * road_use

				* (1.0 - 0.35 * dirt);
	}
#ifdef EAST_GROUND
#ifndef GL_LEAN


	if (east_path_on > 0.5) {
		vec2 e_pf = texture(east_path_sdf, world_pos.xz / (map_half * 2.0) + 0.5).rg * east_path_range;

		if (min(e_pf.x, e_pf.y) < east_path_range - 0.05) {


			float e_fn = smoothstep(0.35, 0.75, vnoise(east_turn(world_pos.xz, 0.9) * 0.35 + vec2(9.1, 0.4)));
			e_drift = (1.0 - smoothstep(0.1, east_fence_reach * (0.55 + 0.75 * e_fn), e_pf.y)) * east_fence_drift;
			sand_amt = max(sand_amt, e_drift);
			float e_pd = e_pf.x + (vnoise(world_pos.xz * 0.9 + vec2(4.2, 7.7)) - 0.5) * 0.44;
			float e_path = 1.0 - smoothstep(east_path_w * 0.55, east_path_w * 1.35, e_pd);
			sand_amt *= 1.0 - e_path * east_path_wear;
		}
	}
#endif
#endif












#ifdef EAST_GROUND

	float walked = 0.0;
	if (pave > 0.0) {
		walked = pave * clamp(0.45 + (fbm2(world_pos.xz * 0.34) * 0.5 + 0.5) * 0.95, 0.0, 1.0);
	}
#else
	float walked = pave * clamp(0.45 + (fbm2(world_pos.xz * 0.34) * 0.5 + 0.5)
			* 0.95, 0.0, 1.0);
#endif
	sand_amt *= 1.0 - walked * pave_sweeps;




	sand_amt *= 1.0 - dug_sweep * trench_sweeps;









	sand_amt *= 1.0 - settled.x * settle_sweeps;
	sand_amt = min(1.0, sand_amt + settled.y * settle_bank);








	sand_amt *= 1.0 - sqrt(track) * track_sweeps * veh_keep;

	sand_amt *= 1.0 - pit_sweep;





	sand_amt *= 1.0 - hole.x * crater_sweeps;
	sand_amt = min(1.0, sand_amt + hole.y * crater_rim_sand);












	float swept_amt = 0.0;
	float snow_pile = 0.0;
	if (snow_amount > 0.0) {
		float unswept = smoothstep(0.0, 1.0, clamp(((macro + sand_cover - 1.0)
				/ sand_softness) + (orm.b - 0.5) * 0.40 + 0.5
				+ dune_h * dune_bed * dune_at, 0.0, 1.0));
		swept_amt = clamp(1.0 - sand_amt / max(unswept, 0.001), 0.0, 1.0);
		sand_amt = snow_creep_at(sand_amt, swept_amt, world_pos);
		snow_pile = snow_edge(swept_amt) * unswept;
	}






	vec2 suv = pw / sand_metres;
	float stc = cos(sand_turn);
	float sts = sin(sand_turn);
	suv = vec2(stc * suv.x - sts * suv.y, sts * suv.x + stc * suv.y);


	float r_calm = 0.0;
	float r_coarse = 0.0;
	if (sand_vary > 0.0) {





		float vf = fbm2(world_pos.xz * sand_vary_scale + vec2(17.3, 5.9)) * 0.5 + 0.5;
		float vg = vnoise(world_pos.xz * sand_vary_scale * 1.7 + vec2(-8.1, 23.4));
		r_calm = 1.0 - smoothstep(sand_calm - sand_vary_soft,
				sand_calm + sand_vary_soft, vf);
		r_coarse = smoothstep(sand_coarse - sand_vary_soft,
				sand_coarse + sand_vary_soft, vg) * (1.0 - r_calm);
		if (dune_at > 0.0) {




			float along = dot(dune_dh, dune_axis()) * dune_relief * dune_at;
			float slip = smoothstep(0.10, 0.35, -along);
			float stoss = smoothstep(0.02, 0.12, along) * sand_stoss_sharp;
			r_calm = max(r_calm, slip * sand_slip_calm) * (1.0 - stoss);
			r_coarse *= (1.0 - slip) * (1.0 - stoss);
		}
		r_calm *= sand_vary;
		r_coarse *= sand_vary;
	}
#ifdef EAST_GROUND

	r_calm = max(r_calm, e_sm);
#endif






	vec3 salb = vec3(0.0);
	vec2 sgrad = vec2(0.0);
	if (CANOPY_ON < 1.0) {
#ifdef EAST_GROUND


		vec2 e_suv3 = east_turn(pw, east_alt_turn) / (sand_metres * east_alt_size) + vec2(0.61, 0.17);
		vec2 e_d1x = dFdx(suv);
		vec2 e_d1y = dFdy(suv);
		vec2 e_d3x = dFdx(e_suv3);
		vec2 e_d3y = dFdy(e_suv3);
		float e_cb = exp2(r_calm * 4.0);
		if (e_m3 < 1.0) {
			salb = textureGrad(sand_albedo, suv, e_d1x * e_cb, e_d1y * e_cb).rgb * sand_tint;
		}
		if (e_m3 > 0.0) {
			salb = mix(salb, textureGrad(sand_albedo, e_suv3, e_d3x * e_cb, e_d3y * e_cb).rgb * sand_tint, e_m3);
		}
#else
		salb = texture(sand_albedo, suv, r_calm * 4.0).rgb * sand_tint;
#endif
#ifdef EAST_GROUND
		salb = mix(salb, east_snow_col * sand_tint, max(max(clamp(east_snow_clean + e_even * 0.6, 0.0, 1.0) * e_dark
				* (1.0 - e_sm), e_drift * east_fence_clean), e_lee * east_lee_clean));


		salb = mix(salb, east_snow_col * sand_tint, e_sm * east_smooth_clean);


		float e_pl = smoothstep(east_plain_from, east_plain_to, max(abs(world_pos.x), abs(world_pos.z)) / max(map_half, 1.0))
				* east_plain;
		salb = mix(salb, east_snow_col * sand_tint, e_pl * east_plain_clean);
		salb *= mix(vec3(1.0), vec3(0.91, 0.90, 0.89), e_town * east_town_grime);

		float e_edge = (1.0 - smoothstep(rd_half + 0.3, rd_half + 2.4, road_d)) * smoothstep(rd_half - 1.2, rd_half + 0.1, road_d)
				* (1.0 - e_lane);
		salb = mix(salb, salb * vec3(0.72, 0.68, 0.63), e_edge * east_road_dirt * (1.0 - dirt));
#endif
#ifndef GL_LEAN
#ifdef EAST_GROUND
		vec3 snm = vec3(0.0, 0.0, 1.0);
		if (e_m3 < 1.0) {
			snm = textureGrad(sand_normal, suv, e_d1x, e_d1y).xyz * 2.0 - 1.0;
			snm.xy = vec2(stc * snm.x - sts * snm.y, sts * snm.x + stc * snm.y);
		}
		if (e_m3 > 0.0) {

			vec3 e_n3 = textureGrad(sand_normal, e_suv3, e_d3x, e_d3y).xyz * 2.0 - 1.0;
			e_n3.xy = east_turn(e_n3.xy, east_alt_turn);
			snm = mix(snm, e_n3, e_m3);
		}
#else
		vec3 snm = texture(sand_normal, suv).xyz * 2.0 - 1.0;
		snm.xy = vec2(stc * snm.x - sts * snm.y, sts * snm.x + stc * snm.y);
#endif
		sgrad = gradient_of(snm, sand_normal_scale);
		if (r_coarse > 0.002) {


			float ct = sand_turn + sand_coarse_turn;
			float cc = cos(ct);
			float cs = sin(ct);
			vec2 cuv = pw / (sand_metres * sand_coarse_size);
			cuv = vec2(cc * cuv.x - cs * cuv.y, cs * cuv.x + cc * cuv.y) + vec2(0.37, 0.61);
			vec3 cnm = texture(sand_normal, cuv, sand_coarse_soft).xyz * 2.0 - 1.0;
			cnm.xy = vec2(cc * cnm.x - cs * cnm.y, cs * cnm.x + cc * cnm.y);
			sgrad = mix(sgrad, gradient_of(cnm, sand_normal_scale * sand_coarse_relief),
					r_coarse);
		}
		sgrad *= 1.0 - r_calm;
#endif
	}




	sgrad *= 1.0 + (snow_relief - 1.0) * snow_amount;




	float canopy_occ = 1.0;
	float canopy_h = 0.0;
	if (CANOPY_ON > 0.0) {
		vec3 calb;
		vec2 cgrad;
		canopy_sample(pw, world_pos.xz, road_d - rd_half, TIME, sand_amt, calb,
				cgrad, canopy_occ, canopy_h);
		salb = mix(salb, calb, CANOPY_ON);
		sgrad = mix(sgrad, cgrad, CANOPY_ON);
	}
#ifdef CANOPY_SKIRT_ON



	if (canopy_lift(world_pos.xz, canopy_h, sand_amt, SCREEN_UV) <= skirt_y) {
		discard;
	}
#endif

	alb = mix(alb, salb, sand_amt);




	if (hole.z > 0.001) {
		float dl = dot(alb, vec3(0.2126, 0.7152, 0.0722));
		alb = mix(alb, vec3(dl) * crater_dust_tint, hole.z * sand_amt);
	}
	grad = mix(grad, sgrad, sand_amt);

	grad += kerb_grad;

	grad += road_grad;
	float rough = mix(orm.g, 0.93, sand_amt);
	float ao = mix(orm.r, 1.0, sand_amt * 0.75);
	ao = mix(ao, canopy_occ, sand_amt * CANOPY_ON);













	float snow_shape = smoothstep(0.62, 0.95,
			dot(salb, vec3(0.2126, 0.7152, 0.0722)));
	alb = snow_albedo(alb, sand_amt, snow_shape, world_pos);
	rough = snow_rough(rough, sand_amt);




	if (snow_pile > 0.001) {
		float pile = min(snow_pile, 1.0);
		alb = mix(alb, salb * 1.06, pile * 0.85);
		grad = mix(grad, sgrad * (1.0 + 2.2 * pile), pile * 0.9);
		rough = mix(rough, snow_gloss, pile * 0.7);
	}










	settle_finish(alb, grad, settled, settle_grad, trod, settle_dirt);











	if (dune_at > 0.0) {






		float sand_here = dune_at * mix(dune_bare, 1.0, sqrt(sand_amt));



		float px = fwidth(world_pos.x) + fwidth(world_pos.z);



		vec2 ax = dune_axis();







		grad += vec2(-dune_dh.x, dune_dh.y) * dune_relief * sand_here;



		float t = clamp(dune_h * 0.5 + 0.5, 0.0, 1.0);
		alb *= mix(vec3(1.0), mix(dune_trough_tint, dune_crest_tint, t),
				dune_tone * sand_here);



		rough = mix(rough, min(rough + 0.05, 1.0), (1.0 - t) * sand_here * 0.6);


		ao *= 1.0 - clamp(-dot(dune_dh, ax) * 3.0, 0.0, 1.0) * 0.16 * sand_here;


		if (ripple_amount > 0.0) {
			float lg = legible(ripple_len, px);
			if (lg > 0.002) {
				float rh;
				vec2 rdh;
				dune_train(world_pos.xz, ax, ripple_len, ripple_skew,
						ripple_wander, ripple_wander_scale, rh, rdh);





				float stoss = mix(1.0 - ripple_stoss, 1.0,
						smoothstep(-0.035, 0.035, dot(dune_dh, ax)));
				float ra = ripple_amount * lg * sand_amt * stoss;








				if (ripple_break > 0.0) {
					float r_along = dot(world_pos.xz, ax);
					float r_across = dot(world_pos.xz, vec2(-ax.y, ax.x));
					float brk = vnoise(vec2(r_across * ripple_break_scale,
							r_along * ripple_break_scale * 0.24)
							+ vec2(13.7, 2.9));
					ra *= mix(1.0, smoothstep(0.26, 0.74, brk), ripple_break);
				}

				grad += vec2(-rdh.x, rdh.y) * ripple_relief * ra;
				alb *= 1.0 + rh * ripple_tone * ra;
			}
		}






		if (grit_amount > 0.0) {
			float gl = legible(1.0 / max(grit_scale, 0.1), px);
			if (gl > 0.002) {
				float patch = pow(clamp(fbm2(world_pos.xz * grit_patch_scale
						+ vec2(4.7, 19.1)) * 0.5 + 0.5, 0.0, 1.0),
						mix(1.0, 3.2, grit_patch_bite));
				float ga = grit_amount * gl * patch
						* mix(1.0, 0.30, clamp(t, 0.0, 1.0) * dune_at)
						* mix(1.0, grit_sand, sand_amt);
				if (ga > 0.003) {







					vec2 q = world_pos.xz * grit_scale;
					vec2 cel = floor(q);
					vec2 fr = fract(q);
					float keep = step(hash12(cel + 7.73), grit_cover);





					float hs = hash12(cel + 3.11);
					float rad = 0.09 + hs * hs * 0.31;
					vec2 pt = vec2(rad) + hash22(cel) * (1.0 - 2.0 * rad);




					float an = hash12(cel + 1.93) * 6.2831853;
					float ca = cos(an);
					float sa = sin(an);
					float str = 1.0 + hash12(cel + 8.41) * 0.8;
					vec2 dv = fr - pt;
					vec2 e = vec2(ca * dv.x + sa * dv.y, (ca * dv.y - sa * dv.x) * str);
					float d = max(length(e), 1e-4);
					float lo = rad * 0.45;
					float tt = clamp((d - lo) / max(rad - lo, 1e-4), 0.0, 1.0);
					float peb = (1.0 - tt * tt * (3.0 - 2.0 * tt)) * keep;

					float dss = -6.0 * tt * (1.0 - tt) / max(rad - lo, 1e-4)
							* keep * grit_scale;
					vec2 se = vec2(e.x, e.y * str) / d;
					vec2 gdh = dss * vec2(ca * se.x - sa * se.y, sa * se.x + ca * se.y);


					grad += vec2(-gdh.x, gdh.y) * grit_relief * ga;


					vec3 ptint = mix(grit_tint, grit_tint_b,
							step(hash12(cel + 5.37), grit_mix));
					alb *= mix(vec3(1.0), ptint, peb * ga);
					rough = mix(rough, 0.88, peb * ga * 0.8);
				}
			}
		}
	}







	if (hum_amount > 0.0 || scour_amount > 0.0) {
		float open_g = (1.0 - road * 0.85) * (1.0 - dug) * (1.0 - hole.x);
		if (hum_amount > 0.0) {




			const mat2 H1 = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
			const mat2 H2 = mat2(vec2(0.28, 0.96), vec2(-0.96, 0.28));
			float hf = 1.0 / hum_len;
			vec3 n0 = vnoise_d(world_pos.xz * hf);
			vec3 n1 = vnoise_d(H1 * world_pos.xz * (hf * 2.13) + vec2(7.3));
			vec3 n2 = vnoise_d(H2 * world_pos.xz * (hf * 4.54) + vec2(14.6));
			float hh = (n0.x - 0.5) + 0.42 * (n1.x - 0.5) + 0.1764 * (n2.x - 0.5);
			vec2 hdh = hf * (n0.yz + 0.42 * 2.13 * (transpose(H1) * n1.yz)
					+ 0.1764 * 4.54 * (transpose(H2) * n2.yz));
			float hk = hum_amount * open_g;
			grad += vec2(-hdh.x, hdh.y) * hum_height * 1.6 * hk;
			float ht = clamp(hh * 1.45 + 0.5, 0.0, 1.0);
			alb *= mix(vec3(1.0), mix(hum_hollow_tint, hum_crest_tint, ht),
					hum_tone * hk);
		}
		if (scour_amount > 0.0) {
			float spx = fwidth(world_pos.x) + fwidth(world_pos.z);
			float sl = legible(scour_len, spx);
			if (sl > 0.002) {
				vec2 wa = dune_axis();
				vec2 wc = vec2(-wa.y, wa.x);

				vec2 q = vec2(dot(world_pos.xz, wa) / scour_stretch,
						dot(world_pos.xz, wc));


				vec2 wq = q / scour_len;
				wq += (vec2(vnoise(wq * 0.21 + vec2(3.7, 9.1)),
						vnoise(wq * 0.21 + vec2(11.3, 1.9))) - 0.5) * scour_warp;
				vec3 s1 = scallop(wq, scour_soft);
				vec3 s2 = scallop(q / (scour_len * scour_coarse) + vec2(5.3, 1.7),
						scour_soft * 0.8);
				float sh = s1.x * (1.0 - scour_coarse_mix * 0.5)
						+ s2.x * scour_coarse_mix;
				vec2 sq = s1.yz / scour_len * (1.0 - scour_coarse_mix * 0.5)
						+ s2.yz / (scour_len * scour_coarse) * scour_coarse_mix;

				vec2 sdh = wa * (sq.x / scour_stretch) + wc * sq.y;
				float sp = mix(scour_patch_min, 1.0, smoothstep(0.30, 0.70,
						vnoise(world_pos.xz * scour_patch_scale + vec2(41.3, 7.7))));
				float sk = scour_amount * sl * sp * open_g;
				grad += vec2(-sdh.x, sdh.y) * scour_depth * sk;
				alb *= 1.0 + (clamp(sh, 0.0, 1.2) - 0.45) * scour_tone * sk;
			}
		}
	}

	float v = fbm2(world_pos.xz * 0.011);
	alb *= 1.0 + v * macro_strength * macro_tint;




	if (mid_strength > 0.0) {
		alb *= 1.0 + fbm2(world_pos.xz * mid_scale) * mid_strength * sand_amt
				* mix(macro_tint, mid_tint, mid_hue);
	}






	if (farm_in > 0.0) {
		vec3 ft = vec3(1.0);




		float sw = 0.0;
		if (farm_kind != 3 && farm_kind != 6) {
			sw = (vnoise(vec2(farm_across / farm_swath_w, farm_shade * 17.0)) - 0.5)
					* farm_swath;
		}
		if (farm_kind == 1) {
			ft = farm_plough_tint * (1.0 + (farm_row - 0.5) * 2.0 * farm_plough_crest);


			if (farm_plough_mottle > 0.0) {
				vec2 mk = vec2(farm_shade * 13.0, farm_shade * 29.0);
				float wq = vnoise(world_pos.xz * 0.016 + mk) - 0.5;
				float t = (vnoise(world_pos.xz * 0.029 + vec2(wq, -wq) * 2.4 + mk.yx) - 0.5) * 1.5
						+ (vnoise(world_pos.xz * 0.11 + mk * 1.7) - 0.5) * 0.8 + (macro - 0.5) * 0.9;
				ft *= mix(vec3(1.0), t < 0.0 ? farm_plough_damp : farm_plough_dry,
						min(abs(t), 1.0) * farm_plough_mottle);
			}



			if (farm_plough_clods > 0.0) {
				vec2 fq = vec2(farm_along, farm_across) + farm_shade * vec2(91.0, 57.0);
				vec3 cb = vnoise_d(fq / vec2(2.6, 1.1));
				vec3 cf = vnoise_d(fq / vec2(0.62, 0.42) + 3.7);
				float kb = 1.0 - smoothstep(0.20, 0.45, farm_fp);
				float kf = 1.0 - smoothstep(0.05, 0.12, farm_fp);


				vec2 s = cb.yz / vec2(2.6, 1.1) * (0.24 * kb) + cf.yz / vec2(0.62, 0.42) * (0.09 * kf);
				vec2 dh = farm_fdir * s.x + vec2(-farm_fdir.y, farm_fdir.x) * s.y;
				grad += vec2(-dh.x, dh.y) * farm_plough_clods * farm_in;
				float hk = (cb.x - 0.5) * mix(0.30, 0.14, kb) * (1.0 - smoothstep(0.7, 1.4, farm_fp))
						+ (cf.x - 0.5) * 0.16 * kf;
				ft *= 1.0 + hk * farm_plough_clods;
			}
		} else if (farm_kind == 2) {
			ft = farm_stubble_tint * (1.0 - farm_line * farm_stubble_dark);
		} else if (farm_kind == 3) {
			ft = farm_fallow_tint;
		} else if (farm_kind == 4) {
			ft = mix(vec3(1.0), farm_shoots_tint, farm_line);
		} else if (farm_kind == 5) {
			ft = farm_sunflower_tint * (1.0 - farm_line * farm_sunflower_dark);
		} else if (farm_kind == 6) {
			ft = farm_scorch_tint;
		}
		ft *= (1.0 + sw) * (1.0 + (farm_shade - 0.5) * 2.0 * farm_vary);
		if (farm_hues > 0.0) {
			vec3 hue = vec3(1.0);
			if (farm_kind == 1) {
				hue = mix(farm_plough_a, farm_plough_b, farm_shade);
			} else if (farm_kind == 2) {
				hue = mix(farm_stubble_a, farm_stubble_b, farm_shade);
			} else if (farm_kind == 3) {
				hue = mix(farm_fallow_a, farm_fallow_b, farm_shade);
			} else if (farm_kind == 4) {
				hue = mix(farm_shoots_a, farm_shoots_b, farm_shade);
			}

			float st = vnoise(vec2(farm_across * 0.17, farm_shade * 37.0));
			ft *= hue * (1.0 + (st - 0.5) * farm_streak) * (1.0 + (macro - 0.5) * farm_streak * 1.4);
		}


		float crater_not = 1.0;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
		crater_not = 1.0 - hole.x * crater_exact;
#endif
		alb *= mix(vec3(1.0), ft, farm_in * crater_not);
		grad += farm_grad * farm_in;
	} else if (farm_kind == 7) {
		alb *= mix(vec3(1.0), farm_hedge_tint, farm_hin);
	}

	if (farm_scars > 0.0) {
		alb *= 1.0 - war_bowl * farm_crater_dark;
		alb *= 1.0 - war_rut * farm_rut_dark;
		alb *= mix(vec3(1.0), farm_burn_tint, war_burn * farm_burn);
		grad += war_grad;
	}


	if (farm_debug > 0.0 && farm_active > 0.0) {
		vec3 dc = vec3(0.70, 0.66, 0.54);
		if (farm_kind == 1) {
			dc = vec3(0.45, 0.30, 0.18);
		} else if (farm_kind == 2) {
			dc = vec3(0.90, 0.80, 0.40);
		} else if (farm_kind == 3) {
			dc = vec3(0.55, 0.60, 0.35);
		} else if (farm_kind == 4) {
			dc = vec3(0.25, 0.65, 0.20);
		} else if (farm_kind == 5) {
			dc = vec3(0.20, 0.18, 0.16);
		} else if (farm_kind == 6) {
			dc = vec3(0.08, 0.08, 0.08);
		} else if (farm_kind == 7) {
			dc = vec3(0.05, 0.25, 0.05);
		}
		if (farm_edge < 0.0) {
			dc = vec3(0.70, 0.66, 0.54);
		}
		dc *= mix(0.55, 1.0, max(farm_in, farm_hin)) * (0.8 + 0.4 * farm_row);
		alb = mix(alb, dc, farm_debug);
	}

















	wind_blow(alb, grad, rough, sand_amt, world_pos.xz, pw, TIME);













	alb *= deck_tint * deck_brightness;



	alb *= vec3(1.0 + deck_warmth * 0.18, 1.0, 1.0 - deck_warmth * 0.18);


	float luma = dot(alb, vec3(0.2126, 0.7152, 0.0722));
	alb = mix(vec3(luma), alb, deck_saturation);
	alb = (alb - vec3(deck_pivot)) * deck_contrast + vec3(deck_pivot);




	alb = max(alb, vec3(0.0));
	alb = pow(alb, vec3(1.0 / deck_gamma));
	if (deck_split > 0.0) {
		float sl = clamp(dot(alb, vec3(0.2126, 0.7152, 0.0722)), 0.0, 1.0);
		alb *= mix(vec3(1.0), mix(deck_shadow_tint, deck_light_tint, sl),
				deck_split);
	}


	alb *= mix(vec3(1.0), crater_shadow_tint, crater_shade);










#ifndef GL_LEAN
	{
		float b_flat;
		vec2 b_tilt;
		blood_ground(world_pos, base_n.y, sand_amt, alb, rough, b_flat, b_tilt);
		grad *= 1.0 - b_flat;
		grad += vec2(b_tilt.x, -b_tilt.y);


		base_n = normalize(mix(base_n, vec3(0.0, 1.0, 0.0), b_flat * blood_organic));
	}
#endif

	vec3 n = normalize(base_n + TANG * grad.x + BITANG * grad.y);



	if (wet_amount > 0.0) {
		float damp = 1.0 - smoothstep(wet_y, wet_y + wet_run, world_pos.y);
		damp *= wet_amount;





		alb *= mix(vec3(1.0), wet_col * 2.0, damp);
		rough = mix(rough, rough * (1.0 - wet_gloss), damp);
		if (bank_earth > 0.0) {
			float steep = 1.0 - smoothstep(0.86, 0.975, base_n.y);
			float face = smoothstep(wet_y + 0.05, wet_y + 0.40, world_pos.y)
				* (1.0 - smoothstep(-0.32, -0.04, world_pos.y));
			float br = vnoise(world_pos.xz * 0.55) * 0.6
				+ vnoise(world_pos.xz * 2.1 + vec2(7.3, 1.9)) * 0.4;
			float bare = clamp(steep * face * (0.35 + 1.4 * br) - 0.10, 0.0, 1.0)
				* bank_earth;
			vec3 earth = bank_earth_col
				* (0.72 + 0.56 * vnoise(world_pos.xz * 4.7 + vec2(3.1, 0.7)));
			alb = mix(alb, earth, bare);
			rough = mix(rough, 0.96, bare);
		}
	}

	ALBEDO = mix(rim_colour, alb, top);
	ROUGHNESS = mix(0.95, rough, top);
	METALLIC = 0.0;
	SPECULAR = 0.32;
	AO = mix(1.0, ao, top);
	AO_LIGHT_AFFECT = 0.45;
	NORMAL = normalize((VIEW_MATRIX * vec4(mix(base_n, n, top), 0.0)).xyz);
#ifdef CANOPY_SKIRT_ON



	ALPHA = 1.0;
#endif
#ifdef FAR_GROUND




	{
		float out_d = max(max(abs(world_pos.x), abs(world_pos.z)) - map_half, 0.0);
		float above = world_pos.y - far_water_level;
		float wet = far_water_on * (1.0 - smoothstep(0.0, 0.04, above))
				* smoothstep(0.0, 0.15, far_depth);
		float mud = far_water_on * (1.0 - smoothstep(0.0, far_mud, above)) * (1.0 - wet);
		vec3 g_alb = mix(alb * (1.0 - 0.45 * mud), mix(far_water_shallow, far_water_deep,
				clamp(far_depth / far_water_reach, 0.0, 1.0)), wet);



		vec2 sw1 = vec2(0.956, 0.292);
		vec2 sw2 = vec2(0.225, 0.974);
		vec2 sw3 = vec2(-0.755, 0.656);
		vec2 tilt = sw1 * (0.05 * cos(dot(world_pos.xz, sw1) * 0.57 + TIME * 0.9))
				+ sw2 * (0.035 * cos(dot(world_pos.xz, sw2) * 0.9 + TIME * 1.2 + 1.7))
				+ sw3 * (0.025 * cos(dot(world_pos.xz, sw3) * 1.46 + TIME * 1.6 + 4.1));
		vec3 rip = normalize(vec3(-tilt.x, 1.0, -tilt.y));
		float fog = far_haze_most * (1.0 - exp(-out_d / far_haze_len));


		float in_w = smoothstep(0.0, far_war_in, out_d);
		float edge_dark = 0.0;
		float war_at = far_war;
		if (far_shroud_on > 0.5) {
			war_at = max(far_war, far_darkness * far_fade);
#ifndef GL_LEAN
			vec2 mu = (world_pos.xz + map_half) / (2.0 * map_half);
			mu = 1.0 - abs(mod(mu, 2.0) - 1.0);
			vec2 ms = mu * 2.0 * map_half - map_half;
			float l = textureLod(far_explored, (ms - far_shroud_origin) / far_shroud_size, 0.0).r;
			float seen = clamp((l - far_floor_l) / max(1.0 - far_floor_l, 0.001), 0.0, 1.0);
			edge_dark = (1.0 - smoothstep(0.08, 0.92, seen)) * far_darkness * far_fade;
#endif
		}
		float want = mix(edge_dark, war_at, in_w);
		float laid = edge_dark * (1.0 - in_w);
		float dark = clamp(1.0 - (1.0 - want) / max(1.0 - laid, 0.001), 0.0, 1.0);
		ALBEDO = g_alb * (1.0 - fog) * (1.0 - dark);
		EMISSION = far_haze * fog * (1.0 - dark) + far_war_col * dark;
		AO = mix(ao, 1.0, wet);
		ROUGHNESS = mix(mix(0.95, rough, top), 0.27, wet);
		SPECULAR = mix(0.32, 0.5, wet);
		NORMAL = normalize((VIEW_MATRIX * vec4(mix(mix(base_n, n, top),
				rip, wet), 0.0)).xyz);
	}
#endif
#ifdef DECK_LIP

	{
		float lf = lip_uv.y;




		float lobe = smoothstep(0.22, 0.78,
				fbm2(world_pos.xz * 0.30 + vec2(3.7, 8.1)) * 0.5 + 0.5);
		float crumb = fbm2(world_pos.xz * 2.1 + vec2(1.3, 7.9));
		float past = lf - (lip_full + lip_rag * lobe) + crumb * lip_crumb;
		float dirt = max(1.0 - smoothstep(-0.07, 0.07, past),
				(1.0 - smoothstep(-0.10, 0.85, past)) * lip_film);

		float wheel = exp(-pow((rut_d - rut_at) / max(rut_width * 1.8, 0.25), 2.0));
		float streak = smoothstep(0.35, 0.72, fbm2(vec2(lf * 1.4, lip_uv.x * 3.3)
				+ world_pos.xz * 0.05 + vec2(9.1, 2.3)) * 0.5 + 0.5);
		dirt = max(dirt, wheel * streak * 0.85 * (1.0 - smoothstep(0.0, lip_track, past)));

		float tuft = fbm2(world_pos.xz * 4.3 + vec2(6.2, 0.4));
		float sward = 1.0 - smoothstep(-0.05, 0.05,
				lf - lip_sward * (0.25 + 0.75 * lobe) + tuft * 0.18);
		float cover = mix(dirt, sward, clamp(sand_amt * 1.25, 0.0, 1.0));

		ALPHA = cover * (1.0 - smoothstep(lip_len - 0.45, lip_len - 0.05, lf));
	}
#endif
}
