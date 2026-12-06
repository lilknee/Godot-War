class_name GroundStyle
extends Node3D
























































































const PALETTE: = {
	MatchConfig.Style.DESERT: {
		"dir": "res://Assets/Terrain/Desert/", 
		"manifest": "desert_manifest.json", 
		"name": "desert", 
		"bake": "tools/bake_desert.py", 



















		"cover": 0.66, 




		"drift_scale": 0.017, 



		"stone_tint": Color(1.0, 0.94, 0.83), 
		"plinth_tint": Color(0.8, 0.76, 0.7), 
		"ground_uniforms": {










			"settle_amount": 0.95, 
			"settle_sweeps": 0.86, 



			"settle_dirt_tint": Color(0.58, 0.55, 0.5), 
			"settle_mud_tint": Color(0.4, 0.36, 0.31), 



			"settle_bank": 0.9, 





			"settle_wobble": 0.78, 
			"settle_bite": 0.3, 





			"settle_bank_tint": Color(0.97, 0.985, 1.0), 
			"settle_bank_lift": 0.11, 
			"settle_bank_smooth": 0.55, 
			"settle_relief": 0.35, 


			"settle_trod_depth": 0.26, 

















			"deck_brightness": 0.885, 
			"deck_contrast": 1.09, 




			"deck_saturation": 0.88, 
			"deck_warmth": 0.0, 


















			"road_tint": Color(0.89, 0.862, 0.815), 







			"trench_tint": Color(0.88, 0.84, 0.78), 
			"trench_reach": 1.15, 
			"trench_soft": 0.9, 
			"trench_wobble": 1.2, 
			"trench_wobble_scale": 0.55, 
			"trench_clump": 0.6, 
			"trench_hold": 0.9, 
			"trench_clods": 0.4, 



			"trench_sweeps": 0.35, 
			"track_tint": Color(0.855, 0.82, 0.765), 


			"track_fade": 0.3, 







			"mid_strength": 0.085, 
			"mid_scale": 0.3, 



















			"dune_amount": 0.658, 
















			"dune_dir": Vector2(0.819, -0.574), 










			"dune_len": 88.4, 






















			"dune_relief": 3.0, 
			"dune_skew": 0.46, 
			"dune_wander": 1.05, 
			"dune_wander_scale": 0.028, 
			"dune_second": 0.78, 



























			"dune_second_len": 20.0, 
			"dune_second_ang": 0.94, 
			"dune_field_scale": 0.0068, 
			"dune_field_min": 0.46, 
			"dune_bare": 0.55, 
			"dune_bed": 0.34, 



			"dune_vary": 0.86, 
			"dune_vary_scale": 0.042, 
			"dune_crest_tint": Color(1.07, 1.04, 0.985), 




			"dune_trough_tint": Color(0.912, 0.892, 0.872), 







			"dune_tone": 0.75, 





			"ripple_amount": 1.0, 





			"sand_normal_scale": 3.0, 










			"sand_vary": 1.0, 
			"sand_vary_scale": 0.028, 
			"sand_calm": 0.46, 
			"sand_coarse": 0.52, 
			"sand_vary_soft": 0.08, 
			"sand_coarse_size": 3.0, 
			"sand_coarse_soft": 1.6, 
			"sand_coarse_relief": 0.65, 
			"sand_coarse_turn": 0.15, 
			"sand_slip_calm": 0.85, 
			"sand_stoss_sharp": 0.5, 















			"ripple_len": 4.0, 
			"ripple_relief": 0.016, 
			"ripple_skew": 0.5, 







			"ripple_wander": 0.52, 
			"ripple_wander_scale": 0.34, 
			"ripple_stoss": 0.72, 
			"ripple_tone": 0.038, 


			"ripple_break": 0.85, 
			"ripple_break_scale": 0.2, 














			"grit_amount": 1.0, 
			"grit_scale": 2.1, 
			"grit_cover": 0.4, 
			"grit_relief": 0.05, 
			"grit_tint": Color(0.775, 0.72, 0.645), 
			"grit_tint_b": Color(1.06, 1.05, 1.02), 
			"grit_mix": 0.5, 
			"grit_sand": 0.3, 
			"grit_patch_scale": 0.075, 
			"grit_patch_bite": 0.6, 














			"crater_tint": Color(0.3029, 0.2431, 0.1755), 
			"crater_floor_tint": Color(0.6883, 0.513, 0.2676), 
			"crater_scorch": 0.833, 
			"crater_scorch_tint": Color(0.42, 0.38, 0.36), 
			"crater_scorch_reach": 0.702, 



			"crater_depth": 0.506, 
			"crater_relief": 5.19, 
			"crater_flatten": 0.422, 
			"crater_rim_at": 0.427, 
			"crater_rim_w": 0.111, 
			"crater_rim_h": 0.209, 
			"crater_wobble": 0.532, 
			"crater_wobble_scale": 0.106, 
			"crater_bite": 0.133, 
			"crater_grain": 0.259, 
			"crater_grain_scale": 1.298, 
			"crater_ao": 0.507, 
			"crater_rough": 0.391, 


			"crater_ejecta": 0.883, 
			"crater_ejecta_tint": Color(0.4128, 0.3058, 0.1571), 
			"crater_ejecta_amt": 0.719, 
			"crater_ejecta_relief": 1.535, 
			"crater_rays": 19.47, 
			"crater_ray_sharp": 4.55, 
			"crater_ray_break": 2.197, 
			"crater_ray_sweep": 0.699, 





			"crater_sweeps": 0.974, 
			"crater_rim_sand": 0.559, 



			"crater_fill": 0.62, 

			"crater_soil_dark": Color(0.33, 0.275, 0.225), 
			"crater_soil_mid": Color(0.5, 0.415, 0.32), 
			"crater_soil_dry": Color(0.7, 0.6, 0.46), 
			"crater_soil_grain": 0.25, 



			"crater_edge_thin": 0.75, 
			"crater_edge_from": 0.62, 
			"crater_edge_to": 1.15, 
			"crater_edge_crumb": 0.45, 
			"crater_edge_halo_r": 1.55, 
			"crater_edge_dry": 0.9, 
			"crater_shoot": 1.0, 
			"crater_shoot_reach": 0.95, 
			"crater_shoot_w": 0.16, 
			"wind_gust_scale": 0.02, 
			"wind_meander_scale": 0.048, 
			"wind_fine": 3.4, 
			"wind_fine_mix": 0.85, 
























			"wind_tint": Color(0.855, 0.78, 0.65), 








			"wind_opacity": 0.24, 



			"wind_along": 0.055, 
			"wind_across": 1.45, 


			"wind_cover_calm": 0.875, 
			"wind_meander": 1.4, 
			"wind_speed": 8.5, 




			"wind_creep": 0.3, 
			"wind_ripple": 2.2, 
			"wind_comb": 0.34, 
			"wind_skew": 0.28, 

			"wind_rough": 0.06, 


			"wind_gust_bite": 0.62, 









			"wind_veil": 0.032, 
			"wind_veil_scale": 0.0092, 
			"wind_veil_tint": Color(0.87, 0.8, 0.68), 
		}, 
		"stone_uniforms": {}, 


		"tuft_colour": Color(0.66, 0.6, 0.4), 





		"tuft_per": 150.0, 
		"tuft_blades": 9, 
		"tuft_height": Vector2(0.3, 0.62), 
		"tuft_lean": Vector2(0.28, 0.62), 
		"tuft_width": Vector2(0.035, 0.055), 
		"tuft_road_keep": 0.0, 











		"stone_per": 30.0, 




		"stone_size": Vector2(0.26, 0.62), 



		"stone_clump_scale": 0.022, 
		"stone_clump_bite": 0.38, 



		"stone_road_keep": 2.2, 




















		"stone_scatter_colour": Color(0.64, 0.608, 0.548), 
	}, 
	MatchConfig.Style.GRASS: {
		"dir": "res://Assets/Terrain/Grass/", 
		"manifest": "grass_manifest.json", 
		"name": "grassland", 
		"bake": "tools/bake_grass.py", 


		"canopy": true, 








		"cover": 0.9, 




		"drift_scale": 0.013, 



		"stone_tint": Color(1.02, 1.0, 0.955), 



		"plinth_tint": Color(0.66, 0.6, 0.5), 
		"ground_uniforms": {









			"settle_amount": 0.78, 
			"settle_sweeps": 0.88, 
			"settle_bank": 0.24, 

			"settle_dirt_tint": Color(0.33, 0.28, 0.21), 
			"settle_mud_tint": Color(0.21, 0.17, 0.13), 



			"settle_pad_amt": 0.72, 
			"settle_pad_tint": Color(0.72, 0.68, 0.6), 

			"settle_wobble": 0.44, 


			"settle_bank_lift": 0.04, 
			"settle_bank_smooth": 0.3, 
			"settle_relief": 0.25, 


			"settle_trod": 0.65, 








			"crater_sweeps": 0.95, 



			"crater_fill": 0.18, 




			"crater_rim_sand": 0.0, 








			"crater_tint": Color(0.72, 0.72, 0.8), 
			"crater_floor_tint": Color(0.78, 0.78, 0.85), 

			"crater_scorch": 0.4, 
			"crater_ejecta_amt": 0.75, 
			"crater_ejecta_tint": Color(0.84, 0.84, 0.9), 









			"crater_relief": 1.4, 
			"crater_slope_cap": 0.32, 


			"crater_rim_at": 0.55, 
			"crater_rim_w": 0.2, 



			"crater_wobble": 0.22, 
			"crater_wobble_scale": 0.9, 
			"crater_bite": 0.08, 

			"crater_ray_sweep": 0.3, 






			"crater_clods": 1.0, 
			"crater_clod_amt": 0.9, 
			"crater_clod_scale": 2.6, 
			"crater_dust": 0.85, 



			"crater_edge_thin": 0.88, 
			"crater_edge_from": 0.62, 
			"crater_edge_to": 1.12, 
			"crater_edge_crumb": 0.9, 
			"crater_edge_halo": 0.85, 
			"crater_edge_halo_r": 1.55, 
			"crater_edge_dry": 1.0, 
			"crater_shoot": 0.5, 
			"crater_shoot_reach": 0.65, 
			"crater_shoot_w": 0.09, 
			"wind_gust_scale": 0.016, 
			"wind_cover_calm": 0.7, 
			"wind_meander": 2.2, 
			"wind_meander_scale": 0.03, 
			"wind_fine": 2.6, 
			"wind_fine_mix": 0.7, 
			"wind_veil_scale": 0.008, 















			"wind_ripple": 0.22, 





			"wind_comb": 0.35, 
			"wind_creep": 5.2, 
			"wind_speed": 6.5, 



			"wind_along": 0.038, 
			"wind_across": 0.55, 




			"wind_tint": Color(0.95, 0.94, 0.8), 
			"wind_opacity": 0.05, 
			"wind_rough": -0.09, 
			"wind_skew": 0.18, 


			"wind_veil": 0.04, 
			"wind_veil_tint": Color(0.98, 0.96, 0.88), 
			"wind_gust_bite": 0.55, 












			"road_tint": Color(0.8, 0.8, 0.86), 
			"road_half_w": 2.6, 
			"road_soft": 1.3, 
			"rut_at": 0.95, 
			"rut_width": 0.32, 
			"rut_depth": 0.42, 
			"rut_many": 0.7, 
			"road_crown": 0.7, 




			"road_sweeps": 0.97, 
			"trench_tint": Color(0.72, 0.67, 0.6), 
			"trench_sweeps": 0.97, 





			"trench_reach": 1.0, 
			"trench_soft": 0.9, 
			"trench_wobble": 1.3, 
			"trench_wobble_scale": 0.55, 
			"trench_clump": 0.45, 
			"trench_hold": 0.7, 
			"trench_spoil": Color(0.38, 0.32, 0.25), 
			"trench_spoil_mix": 0.45, 


			"trench_sweep_edge": 0.5, 
			"trench_clods": 0.4, 
			"trench_clod_m": 0.3, 
			"trench_clod_reach": 1.2, 





			"track_tint": Color(0.5, 0.45, 0.4), 
			"track_sweeps": 0.95, 



			"sand_softness": 0.46, 
			"rim_colour": Color(0.235, 0.195, 0.145), 


















			"macro_strength": 0.12, 
			"macro_tint": Color(1.0, 0.98, 0.9), 

















			"mid_strength": 0.3, 
			"mid_scale": 0.065, 
			"mid_tint": Color(1.0, 0.54, 0.91), 
			"mid_hue": 1.0, 










			"deck_brightness": 0.92, 


			"deck_saturation": 1.0, 







			"canopy_dry": 0.32, 
			"canopy_shade": 0.8, 
			"canopy_ao": 1.0, 
			"canopy_relief": 1.6, 
			"canopy_lush_tint": Color(0.96, 1.1, 1.4), 
			"canopy_dry_tint": Color(1.22, 1.22, 1.32), 
			"canopy_short_tint": Color(1.02, 1.04, 1.45), 




			"hum_amount": 0.75, 
			"hum_len": 16.0, 
			"hum_height": 0.6, 
			"hum_tone": 0.55, 
			"hum_hollow_tint": Color(0.86, 0.92, 0.84), 
			"hum_crest_tint": Color(1.1, 1.06, 0.96), 







			"farm_plough_cover": 0.05, 
			"farm_plough_rows": 0.62, 
			"farm_plough_relief": 1.1, 
			"farm_plough_drift": 0.08, 
			"farm_plough_crest": 0.16, 
			"farm_plough_tint": Color(0.96, 0.94, 0.92), 
			"farm_stubble_cover": 0.94, 
			"farm_stubble_rows": 0.21, 
			"farm_stubble_dark": 0.26, 
			"farm_stubble_tint": Color(1.03, 1.0, 0.9), 
			"farm_swath": 0.16, 
			"farm_fallow_cover": 0.86, 


			"farm_shoots_cover": 0.3, 
			"farm_shoots_rows": 0.17, 
			"farm_shoots_tint": Color(0.8, 1.0, 0.72), 
			"farm_sunflower_cover": 0.18, 
			"farm_sunflower_rows": 0.7, 
			"farm_sunflower_dark": 0.48, 
			"farm_hedge_cover": 0.8, 
			"farm_hedge_tint": Color(0.86, 0.86, 0.82), 
			"farm_vary": 0.16, 
		}, 
		"stone_uniforms": {



			"sand_climb": 0.42, 





			"top_sand": 0.2, 



			"sand_tint": Color(0.8, 0.85, 0.72), 


			"bleach": 0.025, 
			"streak": 0.22, 
		}, 





		"tuft_colour": Color(0.38, 0.4, 0.24), 





		"tuft_per": 18.0, 
		"tuft_blades": 11, 


		"tuft_height": Vector2(0.22, 0.46), 
		"tuft_lean": Vector2(0.08, 0.26), 
		"tuft_width": Vector2(0.02, 0.034), 



		"tuft_road_keep": 3.4, 
	}, 










	MatchConfig.Style.SNOW: {
		"dir": "res://Assets/Terrain/Snow/", 
		"manifest": "snow_manifest.json", 
		"name": "winter", 
		"bake": "tools/bake_snow.py", 





		"cover": 0.9, 



		"drift_scale": 0.014, 


		"stone_tint": Color(0.97, 0.99, 1.03), 




		"plinth_tint": Color(0.52, 0.54, 0.6), 
		"ground_uniforms": {














			"settle_amount": 1.0, 
			"settle_sweeps": 0.94, 
			"settle_bank": 0.86, 


			"settle_dirt_tint": Color(0.4, 0.35, 0.29), 
			"settle_mud_tint": Color(0.24, 0.2, 0.16), 




			"settle_wobble": 0.36, 
			"settle_bite": 0.2, 
			"settle_pad_soft": 0.55, 





			"settle_pad_amt": 0.34, 

			"settle_bank_tint": Color(0.985, 0.992, 1.0), 
			"settle_bank_lift": 0.04, 
			"settle_bank_smooth": 0.6, 
			"settle_relief": 0.3, 


			"settle_trod_depth": 0.12, 









			"crater_sweeps": 1.0, 
			"crater_ray_sweep": 1.0, 
			"crater_rim_sand": 0.12, 




			"crater_fill": 0.115, 














			"crater_tint": Color(0.26, 0.17, 0.1), 
			"crater_floor_tint": Color(0.22, 0.15, 0.09), 
			"crater_scorch": 0.62, 
			"crater_scorch_tint": Color(0.16, 0.13, 0.115), 
			"crater_scorch_reach": 0.62, 








			"crater_ejecta_amt": 0.85, 
			"crater_ejecta_tint": Color(0.46, 0.32, 0.2), 



			"crater_ejecta_relief": 0.6, 
			"crater_ejecta": 1.15, 
			"crater_rays": 21.0, 
			"crater_ray_sharp": 2.6, 
			"crater_ray_break": 1.6, 
			"crater_clods": 1.0, 
			"crater_clod_amt": 0.9, 
			"crater_clod_scale": 2.4, 
			"crater_dust": 1.0, 
			"crater_dust_tint": Vector3(0.4, 0.355, 0.32), 



			"crater_wobble": 0.32, 
			"crater_wobble_scale": 0.55, 
			"crater_bite": 0.09, 




			"crater_soil_dark": Color(0.345, 0.318, 0.3), 
			"crater_soil_mid": Color(0.385, 0.345, 0.312), 
			"crater_soil_dry": Color(0.6, 0.565, 0.53), 
			"crater_soil_grain": 0.15, 
			"crater_plate_cap": 1.25, 
			"crater_plate_film": 1.9, 



			"crater_edge_thin": 0.7, 
			"crater_edge_from": 0.62, 
			"crater_edge_to": 1.15, 
			"crater_edge_crumb": 0.45, 
			"crater_edge_halo": 0.5, 
			"crater_edge_halo_r": 1.55, 
			"crater_edge_dry": 0.5, 
			"crater_shoot": 1.0, 
			"crater_shoot_reach": 0.95, 
			"crater_shoot_w": 0.16, 






			"pit_sweeps": 0.75, 
			"pit_relief": 4.0, 
			"pit_tint_amt": 0.42, 
			"pit_dark": 0.18, 
			"pit_ao": 0.38, 
			"pit_spray": 0.75, 
			"wind_gust_scale": 0.024, 






			"wind_cover_calm": 0.755, 
			"wind_cover_gust": 0.249, 







			"wind_meander": 9.69, 
			"wind_meander_scale": 0.2, 
			"wind_fine": 4.01, 
			"wind_fine_rate": 1.074, 




			"wind_fine_mix": 0.512, 
			"wind_veil_scale": 0.0085, 


































			"wind_tint": Color(0.99, 1.0, 1.04), 


















			"wind_opacity": 0.593, 
			"wind_rough": -0.26, 














			"wind_speed": 2.14, 

















			"wind_along": 0.2585, 
			"wind_across": 0.24, 



			"wind_ripple": 1.3, 
			"wind_comb": 1.05, 
			"wind_skew": 0.34, 
			"wind_creep": 0.55, 


			"wind_gust_bite": 0.5, 



			"wind_surge": 0.39, 


			"wind_edge": 0.262, 
			"wind_veil": 0.26, 
			"wind_veil_tint": Color(0.97, 0.99, 1.05), 



















			"road_tint": Color(0.92, 0.94, 1.0), 


			"road_sweeps": 1.0, 








			"road_soft": 1.15, 



			"road_half_w": 1.77, 








			"road_wobble": 2.76, 
			"road_wobble_scale": 0.548, 

			"rut_at": 1.703, 
			"trench_tint": Color(1.02, 1.0, 0.98), 




			"trench_sweeps": 1.0, 







			"trench_reach": 1.75, 
			"trench_soft": 1.1, 
			"trench_wobble": 1.56, 




			"trench_wobble_scale": 1.0, 


			"trench_clump": 0.45, 





			"trench_hold": 1.1, 




			"trench_spoil": Color(0.42, 0.37, 0.32), 
			"trench_spoil_mix": 0.85, 
			"trench_sweep_edge": 0.55, 
			"trench_clods": 0.5, 
			"trench_clod_m": 0.32, 
			"trench_clod_reach": 1.4, 
			"track_tint": Color(0.88, 0.9, 0.96), 






			"track_fade": 0.44, 
			"track_sweeps": 0.98, 







			"track_cleat_pitch": 0.458, 
			"track_cleat": 0.274, 
			"track_wobble_scale": 0.694, 
			"track_jitter": 0.586, 
			"track_jitter_scale": 1.39, 




			"sand_softness": 0.3, 


			"rim_colour": Color(0.15, 0.14, 0.13), 













			"macro_strength": 0.2449, 
			"macro_tint": Color(0.86, 0.92, 1.05), 










			"mid_strength": 0.5, 
			"mid_scale": 0.103, 









			"deck_saturation": 0.563, 









			"deck_brightness": 0.893, 











			"farm_plough_cover": 0.4, 
			"farm_plough_rows": 0.66, 
			"farm_plough_relief": 0.9, 
			"farm_plough_drift": 0.5, 
			"farm_plough_crest": 0.1, 
			"farm_stubble_cover": 0.52, 
			"farm_stubble_rows": 0.24, 
			"farm_stubble_dark": 0.42, 
			"farm_swath": 0.12, 
			"farm_fallow_cover": 0.58, 
			"farm_sunflower_cover": 0.38, 
			"farm_sunflower_rows": 0.72, 
			"farm_sunflower_dark": 0.6, 
			"farm_hedge_cover": 0.94, 
			"farm_vary": 0.1, 









			"deck_contrast": 1.154, 









			"deck_gamma": 1.154, 
			"deck_warmth": 0.141, 








			"ground_metres": 37.39, 










			"sand_metres": 0.35, 











			"snow_amount": 0.315, 


			"snow_gloss": 0.345, 
			"snow_relief": 1.45, 
		}, 
		"stone_uniforms": {























			"top_sand": 0.503, 
			"sand_climb": 0.845, 







			"sand_cover": 0.681, 
			"drift_scale": 0.585, 








			"destr_throw": 3.69, 
			"destr_spin": 4.67, 
			"destr_reach": 6.58, 




























			"destr_breach_h": 8.67, 



			"sand_tint": Color(1.0, 1.0, 1.0), 



			"bleach": 0.0, 
			"streak": 0.26, 
			"snow_amount": 1.0, 



			"snow_relief": 1.1, 
		}, 





		"tuft_colour": Color(0.52, 0.44, 0.3), 




		"tuft_per": 70.0, 
		"tuft_blades": 7, 


		"tuft_height": Vector2(0.26, 0.52), 
		"tuft_lean": Vector2(0.1, 0.3), 
		"tuft_width": Vector2(0.016, 0.028), 
		"tuft_road_keep": 3.4, 













		"bank_h": Vector2(0.19, 0.38), 
		"bank_w": Vector2(0.46, 1.0), 
		"bank_drift": 0.55, 




		"bank_crest": 0.34, 
		"bank_lumps": 1.0, 





		"bank_round": 1.0, 
		"bank_round_h": 0.28, 
		"bank_round_w": 0.9, 
		"bank_round_lee": 0.3, 
	}, 
}






















const URBAN: = {



















	"road_half_w": TownPlan.AVENUE_W * 0.5, 
	"road_wobble": 0.26, 
	"road_wobble_scale": 0.19, 
	"road_soft": 0.38, 
	"rut_depth": 0.05, 
	"rut_width": 2.6, 
	"pave_w": 2.3, 
	"pave_soft": 0.55, 
	"pave_kerb": 0.155, 
	"pave_relief": 3.4, 







	"mark_amount": 1.0, 
}



const URBAN_BY_STYLE: = {
	MatchConfig.Style.DESERT: {

























		"road_tint": Color(0.85, 0.832, 0.805), 
		"pave_tint": Color(1.05, 1.03, 0.99), 
		"pave_sweeps": 0.3, 


		"mark_tint": Color(0.86, 0.83, 0.74), 
		"mark_wear": 0.56, 
		"mark_snow": 0.0, 
	}, 
	MatchConfig.Style.GRASS: {
		"road_tint": Color(0.6, 0.6, 0.6), 
		"pave_tint": Color(1.08, 1.07, 1.05), 
		"pave_sweeps": 0.45, 
		"mark_tint": Color(0.93, 0.92, 0.86), 
		"mark_wear": 0.38, 
		"mark_snow": 0.0, 
	}, 
	MatchConfig.Style.SNOW: {













		"road_tint": Color(0.78, 0.79, 0.82), 



		"road_sweeps": 0.99, 


		"pave_sweeps": 0.34, 
		"pave_tint": Color(1.02, 1.03, 1.06), 

		"pave_joint_dark": 0.22, 








		"mark_tint": Color(0.97, 0.97, 0.95), 
		"mark_wear": 0.34, 
		"mark_snow": 0.72, 
	}, 
}












static var no_dunes: = false



static var no_canopy: = false



static var no_grass_skirt: = false


static var old_canopy_lean: = UserArgs.args.has("--oldcanopylean")

static var _skirt_deck: Shader = null
static var _foot_deck: Shader = null

static var _east_deck: Shader = null

static var _east_towns_deck: Shader = null

var _pre_east: = {}

static var _far_deck: Shader = null











const FAR_CLEARED: = ["trench_sdf", "farm_dug", "track_map", 
	"human_track_map", "track_fine", "track_page", "track_pits", "way_map", 
	"crater_map", "settle_map", "blood_page", "blood_cells", "blood_prims"]
const FAR_GATES: = ["farm_dug_on", "track_active", "track_fine_on", "way_active", 
	"crater_active", "settle_active", "blood_on"]

var style: int = MatchConfig.Style.DESERT


func _pal() -> Dictionary:
	var pal: Dictionary = PALETTE.get(style, PALETTE[MatchConfig.Style.DESERT])



	if villages and VILLAGES_SCATTER.has(style):
		pal = pal.duplicate()
		pal.merge(VILLAGES_SCATTER[style], true)
	if Autumn.on and style == MatchConfig.Style.GRASS:
		pal = pal.duplicate()
		pal.merge(Autumn.PAL, true)
	return pal



const BLOCK_LEN: = 0.86
const COURSE_H: = 0.42


const JOINT: = 0.05


const FACE_MIN: = 0.14
const FACE_MAX: = 0.24




const CORE_BITE: = 0.55


const EROSION_HIGH: = 0.55
const EROSION_LOW: = 0.14

const MISS_CAP_HIGH: = 0.16
const MISS_CAP_LOW: = 0.05
const MISS_BODY: = 0.03

const CHUNK_M: = 26.0



const MAX_BLOCKS: = 42000



const STRIDE: = 20






static var _tex: Dictionary = {}
static var _manifest: Dictionary = {}



static var _canopy_tex: Dictionary = {}

var block_mesh: Mesh
var mat_stone: ShaderMaterial


var mat_core: ShaderMaterial


var urban: = false


var farm: = false

var villages: = false




var desert_map: = false


const VILLAGES_SCATTER: = {
	MatchConfig.Style.DESERT: {


		"stone_per": 0.0, 
		"tuft_per": 80.0, 
	}, 
}









const VILLAGES: = {
	MatchConfig.Style.DESERT: {

		"dune_amount": 0.3, 
		"dune_relief": 1.2, 
		"dune_len": 120.0, 
		"dune_second": 1.0, 
		"dune_second_len": 16.0, 
		"ripple_amount": 0.0, 
		"sand_normal_scale": 0.15, 
		"sand_vary": 0.0, 


		"sand_cover": 0.35, 
		"drift_scale": 0.06, 
		"sand_softness": 0.45, 
		"deck_brightness": 1.05, 
		"grit_amount": 1.0, 
		"macro_strength": 0.18, 
		"mid_strength": 0.12, 
		"mid_scale": 0.12, 
		"deck_warmth": 0.06, 
		"deck_saturation": 0.92, 




		"road_sweeps": 0.75, 
		"road_tint": Color(1.16, 1.1, 1.02), 
		"road_soft": 3.4, 
		"road_wobble": 1.0, 
		"rut_depth": 0.4, 
		"rut_width": 0.18, 
		"rut_follow": 0.2, 
		"rut_many": 1.0, 




		"hum_amount": 1.0, 
		"hum_height": 3.0, 
		"hum_tone": 0.75, 
		"hum_hollow_tint": Color(0.92, 0.87, 0.8), 
		"scour_amount": 1.0, 
		"scour_depth": 0.2, 
		"scour_tone": 0.36, 


		"grit_scale": 1.3, 
		"grit_cover": 0.14, 
		"grit_tint": Color(0.55, 0.45, 0.36), 
		"grit_tint_b": Color(0.8, 0.74, 0.66), 
		"grit_mix": 0.35, 
		"grit_relief": 0.06, 


		"deck_tint": Color(1.0, 0.97, 0.975), 
	}, 
}














const FARM: = {



	MatchConfig.Style.GRASS: {
		"farm_crater_sweep": 0.8, 
		"farm_crater_edge": 0.06, 
		"farm_crater_tear": 0.26, 



		"farm_crater_dark": 0.55, 
		"farm_rut_sweep": 0.75, 
		"farm_rut_dark": 0.25, 
		"farm_burn": 0.8, 
	}, 
	MatchConfig.Style.DESERT: {
		"farm_crater_sweep": 0.5, 
		"farm_crater_edge": 0.04, 
		"farm_crater_tear": 0.22, 
		"farm_crater_dark": 0.18, 
		"farm_bowl_depth": 0.6, 
		"farm_rut_sweep": 0.5, 
		"farm_rut_dark": 0.25, 
		"farm_burn": 0.6, 
		"dune_amount": 0.0, 
		"ripple_amount": 0.25, 
		"sand_normal_scale": 1.4, 
		"farm_plough_cover": 0.3, 
		"farm_plough_relief": 0.8, 
		"farm_plough_drift": 0.35, 
		"farm_plough_crest": 0.12, 
		"farm_stubble_cover": 0.7, 
		"farm_stubble_tint": Color(1.04, 1.0, 0.88), 
		"farm_fallow_cover": 0.8, 
		"farm_sunflower_cover": 0.4, 
		"farm_sunflower_dark": 0.35, 
		"farm_hedge_cover": 0.86, 
		"farm_vary": 0.12, 
	}, 
	MatchConfig.Style.SNOW: {
		"farm_crater_sweep": 0.95, 


		"farm_crater_edge": 0.34, 
		"farm_crater_tear": 0.34, 
		"farm_crater_dark": 0.12, 
		"farm_rim_drift": 0.35, 



		"farm_rut_sweep": 0.55, 
		"farm_rut_dark": 0.1, 
		"farm_rut_w": 0.34, 


		"rut_depth": 0.1, 
		"farm_burn": 0.5, 










		"road_half_w": 3.5, 
		"road_soft": 1.6, 
		"road_wobble": 0.8, 
		"road_wobble_scale": 0.07, 
		"rut_at": 2.5, 
		"rut_width": 0.38, 
		"rut_follow": 1.0, 
		"rut_many": 0.8, 
		"rut_step": 0.6, 



		"road_sweeps": 0.58, 
		"road_shoulder_keep": 0.6, 
		"road_track_keep": 0.8, 
		"rut_relief": 1.0, 
		"rut_sink": 0.45, 
		"rut_lip": 0.16, 
		"rut_lip_at": 1.5, 
		"road_berm": 0.15, 
		"road_berm_at": 4.6, 
		"road_berm_w": 0.7, 


		"farm_lee": 0.8, 
		"farm_lee_reach": 26.0, 
		"farm_lee_scour": 0.35, 
		"farm_hedge_cover": 0.95, 



		"farm_stubble_cover": 0.97, 
		"farm_fallow_cover": 0.96, 
		"farm_vary": 0.07, 
	}, 
}

var mat_ground: ShaderMaterial
var mat_sand: ShaderMaterial


var mat_skirt: ShaderMaterial = null


var mat_bank: ShaderMaterial
var mat_shrub: StandardMaterial3D




var mat_stones: StandardMaterial3D
var stones_built: = 0

var _stone_mmis: = {}
var _stone_grid: = 1









static var stone_shadows: = true
static var stones_on: = true



var _shrubs: Array[MultiMeshInstance3D] = []
var _shrub_all: Array[PackedFloat32Array] = []



var _shrub_kept: Array[PackedByteArray] = []



var _shrub_cells: Array[Dictionary] = []


var _shrub_dirty: = {}

var _shrubs_culled: = false

var _mat_plinth: ShaderMaterial = null



var destruction: DestructionField





static var core_bond: = not UserArgs.args.has("--nocorebond")




var way: WayField = null

var blocks_built: = 0

var _rng: = RandomNumberGenerator.new()
var _half: = 21.0
var _chunks: = 1
var _block_buf: Array[PackedFloat32Array] = []




var wall_stones: Array = []


var field_keep: Array[Rect2] = []
var _wall_stone_buf: Array[PackedFloat32Array] = []


var _wall_heart_buf: Array[PackedFloat32Array] = []
var wall_stones_built: = 0


var _stone_nodes: Array = []
var _stones_far: = false

var _cur_base: = 0.0


var _cur_indoor: = false
var _rubble_buf: Array[PackedFloat32Array] = []


var _drift_buf: Array[PackedFloat32Array] = []
var _block_len: = BLOCK_LEN
var _course_h: = COURSE_H



func set_far_stones(far: bool) -> void :
	if far == _stones_far:
		return
	_stones_far = far
	for n in _stone_nodes:
		if is_instance_valid(n):
			(n as Node3D).visible = not far





func build(boxes: Array[Dictionary], half: float, map_seed: int) -> void :
	_rng.seed = map_seed ^ 24301
	_half = half
	_load_textures()
	_make_materials()


	var sliced: = CampaignBuild.timing
	if sliced:
		await CampaignBuild.point(&"skin_mats")
	_bind_rank(map_seed, half)
	_pick_module(boxes)
	block_mesh = _make_block_mesh()



	_keep_clear.clear()
	if not RoofTerrace.old_landing:
		for bx in boxes:
			if bool(bx.get("phantom", false)) and not bool(bx.get("dead", false)):
				var ab: = Arena.box_aabb(bx)
				_keep_clear.append(Rect2(ab.position.x, ab.position.z, ab.size.x, ab.size.z).grow(1.0))
	if sliced:
		await CampaignBuild.point(&"skin_module")




	destruction = DestructionField.new()
	destruction.setup(half, boxes, field_keep)
	destruction.bind(mat_stone)
	destruction.bind(mat_core, true)

	_chunks = maxi(1, int(ceil(half * 2.0 / CHUNK_M)))
	_block_buf.clear()
	_rubble_buf.clear()
	_drift_buf.clear()
	_wall_stone_buf.clear()
	_wall_heart_buf.clear()
	for i in _chunks * _chunks:
		_wall_stone_buf.append(PackedFloat32Array())
		_wall_heart_buf.append(PackedFloat32Array())
	for i in _chunks * _chunks:
		_block_buf.append(PackedFloat32Array())
		_rubble_buf.append(PackedFloat32Array())
		_drift_buf.append(PackedFloat32Array())














	var cores: Array[SurfaceTool] = []
	var drift: Array[SurfaceTool] = []
	for i in _chunks * _chunks:
		var c: = SurfaceTool.new()
		c.begin(Mesh.PRIMITIVE_TRIANGLES)
		cores.append(c)
		var d: = SurfaceTool.new()
		d.begin(Mesh.PRIMITIVE_TRIANGLES)
		drift.append(d)


	_round_setup(boxes)

	if _east():
		_east_paths(half)
	for bi in boxes.size():
		var b: = boxes[bi]




		var k: = _chunk_of(b.center)
		_dress(b, cores[k], drift[k])

		if sliced and bi % 256 == 255:
			await CampaignBuild.point(&"skin_dress")

	if sliced:
		await CampaignBuild.point(&"skin_dress")

	if _round and sliced:
		await _round_drift_build(drift, sliced)
	elif _round:
		_round_drift_build(drift, sliced)
	for i in cores.size():
		_flush_surface(cores[i], "Cores%d" % i, mat_core)







		if FaceFix.old or _round:
			_flush_surface(drift[i], "Drift%d" % i, mat_sand)
		if sliced and i % 8 == 7:
			await CampaignBuild.point(&"skin_flush")
	_flush_multimesh(_block_buf, block_mesh, "Blocks", mat_stone)
	_flush_multimesh(_rubble_buf, block_mesh, "Rubble", mat_stone)

	if not wall_stones.is_empty():
		var wr: = RandomNumberGenerator.new()
		wr.seed = 358926
		for e: Array in wall_stones:
			var foot: float = e[5]
			var cu: = Color(wr.randf() * 8.0 + 8.0 * float(clampi(roundi(foot * 10.0), 0, 99999)), wr.randf() * 8.0, 
				float(e[3]), float(e[4]))
			_push(_wall_heart_buf if bool(e[6]) else _wall_stone_buf, e[0], e[1], e[2], cu)
			wall_stones_built += 1
		_flush_multimesh(_wall_stone_buf, StoneWalls._block_mesh(), "WallStones", mat_stone)
		_flush_multimesh(_wall_heart_buf, block_mesh, "WallHearts", mat_stone, false)
		_stone_nodes.clear()
		for c in get_children():
			if c is MultiMeshInstance3D and (String(c.name).begins_with("WallStones")
					or String(c.name).begins_with("WallHearts")):
				_stone_nodes.append(c)
				(c as Node3D).visible = not _stones_far



	_flush_multimesh(_drift_buf, block_mesh, "Banks", mat_bank)
	if sliced:
		await CampaignBuild.point(&"skin_flush")
	_scatter_shrubs(boxes)
	if sliced:
		await CampaignBuild.point(&"skin_shrubs")


	if LoadSlices.active:
		await _scatter_stones(boxes)
	else:
		_scatter_stones(boxes)
	if sliced:
		await CampaignBuild.point(&"skin_stones")




func _pick_module(boxes: Array[Dictionary]) -> void :
	var area: = 0.0
	for b in boxes:
		if not b.get("dress", true) or b.get("mud", false):
			continue
		var s: Vector3 = b.size
		area += 2.0 * (s.x + s.z) * s.y + s.x * s.z
	var predicted: = area / (BLOCK_LEN * COURSE_H)
	var k: = maxf(1.0, sqrt(predicted / float(MAX_BLOCKS)))
	_block_len = BLOCK_LEN * k
	_course_h = COURSE_H * k




func _dress(b: Dictionary, cores: SurfaceTool, drift: SurfaceTool) -> void :




	if not b.get("dress", true):
		return


	if b.get("mud", false):
		return



	if b.get("edge", false):
		return



	if b.get("plain", false):
		_cur_base = maxf((b.center as Vector3).y, 0.0)
		_bank_sand(b.center, b.size, drift, b.get("dry", Vector3.ZERO))
		_cur_base = 0.0
		return
	var c: Vector3 = b.center
	var s: Vector3 = b.size
	var high: bool = b.high

	_cur_base = maxf(c.y, 0.0)


	_cur_indoor = not indoor_rubble_old and b.get("dry", Vector3.ZERO) == Vector3.UP

	var courses: = maxi(2, int(round(s.y / _course_h)))
	var heights: = _course_heights(courses, s.y)
	var ch: = s.y / float(courses)
	var thin: = minf(s.x, s.z)
	var face: = clampf(thin * 0.26, FACE_MIN, FACE_MAX)


	face = minf(face, thin * 0.34)



	var inset: = face * CORE_BITE
	var cap_h: float = heights[courses - 1]
	var core_size: = Vector3(maxf(s.x - inset * 2.0, 0.12), maxf(s.y - cap_h * 0.75, 0.2), 
		maxf(s.z - inset * 2.0, 0.12))
	_add_core(cores, c + Vector3(0.0, core_size.y * 0.5, 0.0), core_size)

	var y: = c.y
	for course in courses - 1:
		_lay_ring(c, s, face, course, y, heights[course])
		y += heights[course]
	_lay_cap(c, s, y, cap_h, high)
	_bank_sand(c, s, drift, b.get("dry", Vector3.ZERO))

	_fallen(c, s, high, not indoor_rubble_old and b.get("dry", Vector3.ZERO) == Vector3.UP)
	_cur_base = 0.0
	_cur_indoor = false







func _course_heights(courses: int, total: float) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	var sum: = 0.0
	for i in courses:
		var v: = _rng.randf_range(0.84, 1.16)
		out.append(v)
		sum += v
	var k: = total / sum
	for i in courses:
		out[i] *= k
	return out









func _lay_ring(c: Vector3, s: Vector3, face: float, course: int, y0: float, 
		ch: float) -> void :
	var swap: bool = course % 2 == 1
	var phase: bool = course % 2 == 1
	var y: = y0 + ch * 0.5

	for side in 4:
		var nrm: Vector3
		var run: float
		var half_dim: float
		if side < 2:
			nrm = Vector3(1.0 if side == 0 else -1.0, 0.0, 0.0)
			run = s.z if not swap else s.z - face * 2.0
			half_dim = s.x * 0.5
		else:
			nrm = Vector3(0.0, 0.0, 1.0 if side == 2 else -1.0)
			run = (s.x - face * 2.0) if not swap else s.x
			half_dim = s.z * 0.5
		if run <= _block_len * 0.3:
			continue
		var dir: = Vector3.UP.cross(nrm)
		var lens: = _split_run(run, phase)
		var at: = - run * 0.5
		for i in lens.size():
			var l: float = lens[i]
			var mid: = at + l * 0.5
			at += l
			if course > 0 and _rng.randf() < MISS_BODY:
				continue
			var rec: = _rng.randf() * 0.045
			var depth: = face
			var pos: = Vector3(c.x, y, c.z) + dir * mid\
			+ nrm * (half_dim - depth * 0.5 - rec)
			var size: = Vector3(maxf(l - JOINT, 0.05), ch - JOINT, depth)
			_push_block(pos, _settled(dir, Vector3.UP, nrm, size, nrm), size, false)






func _lay_cap(c: Vector3, s: Vector3, y0: float, ch: float, high: bool) -> void :
	var erode: = (EROSION_HIGH if high else EROSION_LOW) * ch
	var miss: = MISS_CAP_HIGH if high else MISS_CAP_LOW

	var nx: = maxi(1, int(round(s.x / _block_len)))
	var nz: = maxi(1, int(round(s.z / _block_len)))
	var lx: = s.x / float(nx)
	var lz: = s.z / float(nz)




	var wave_phase: = _rng.randf() * TAU
	var wave_k: = _rng.randf_range(0.35, 0.75)

	for iz in nz:
		for ix in nx:
			if _rng.randf() < miss:
				continue
			var along: = (ix + 0.5) * lx + (iz + 0.5) * lz
			var sag: = 0.3 + 0.85 * (0.5 + 0.5 * sin(along * wave_k + wave_phase))
			var d: = _rng.randf()
			var cut: = erode * d * d * sag
			var h: = maxf(ch - cut, ch * 0.25)
			var pos: = Vector3(
				c.x - s.x * 0.5 + (ix + 0.5) * lx, 
				y0 + h * 0.5, 
				c.z - s.z * 0.5 + (iz + 0.5) * lz)
			var size: = Vector3(maxf(lx - JOINT, 0.05), h, maxf(lz - JOINT, 0.05))
			_push_block(pos, _settled(Vector3.RIGHT, Vector3.UP, Vector3.BACK, 
				size, Vector3.UP), size, true)





func _split_run(run: float, phase: bool) -> PackedFloat32Array:
	var n: = maxi(1, int(round(run / _block_len)))
	var out: = PackedFloat32Array()
	var sum: = 0.0
	if phase:
		out.append(0.5)
		sum += 0.5
	for i in (n - 1 if phase else n):
		var w: = _rng.randf_range(0.78, 1.22)
		out.append(w)
		sum += w
	if phase:
		out.append(0.5)
		sum += 0.5


	var k: = run / maxf(sum, 0.001)
	for i in out.size():
		out[i] *= k
	return out







func _settled(dir: Vector3, up: Vector3, nrm: Vector3, size: Vector3, 
		axis: Vector3) -> Basis:
	var b: = Basis(dir * size.x, up * size.y, nrm * size.z)
	var roll: = _rng.randf_range(-0.016, 0.016)
	var tip: = _rng.randf_range(-0.008, 0.008)
	return Basis(axis, roll) * Basis(dir, tip) * b


















var _keep_clear: Array[Rect2] = []







static var indoor_rubble_old: bool = UserArgs.args.has("--oldindoorrubble")




static var drift_lumps_old: bool = UserArgs.args.has("--olddriftlumps")


func _fallen(c: Vector3, s: Vector3, high: bool, indoors: = false) -> void :
	if c.y > 0.12:
		return
	var n: = 2 if high else 1
	if _rng.randf() < 0.35:
		n += 1
	for i in n:
		var side: = _rng.randi_range(0, 3)
		var nrm: = Vector3(1.0, 0.0, 0.0) if side == 0 else (
			Vector3(-1.0, 0.0, 0.0) if side == 1 else (
			Vector3(0.0, 0.0, 1.0) if side == 2 else Vector3(0.0, 0.0, -1.0)))
		var dir: = Vector3.UP.cross(nrm)
		var half_dim: float = (s.x if absf(nrm.x) > 0.5 else s.z) * 0.5
		var run: float = (s.z if absf(nrm.x) > 0.5 else s.x)
		var pos: = Vector3(c.x, c.y, c.z)\
		+ dir * _rng.randf_range( - run * 0.5, run * 0.5)\
		+ nrm * (half_dim + _rng.randf_range(0.18, 0.75))


		var lim: = _half - 0.6
		pos.x = clampf(pos.x, - lim, lim)
		pos.z = clampf(pos.z, - lim, lim)

		var clear: = true
		for r: Rect2 in _keep_clear:
			if r.has_point(Vector2(pos.x, pos.z)):
				clear = false
				break
		_scatter_chunk(pos, clear and not indoors)


func _scatter_chunk(pos: Vector3, lay: = true) -> void :
	var k: = _rng.randf_range(0.28, 0.72)
	var size: = Vector3(_block_len * k, _course_h * _rng.randf_range(0.55, 1.0), 
		_block_len * k * _rng.randf_range(0.55, 0.95))

	var p: = pos + Vector3(0.0, size.y * 0.5 - _rng.randf_range(0.03, 0.13), 0.0)
	var b: = Basis(Vector3.UP, _rng.randf() * TAU)\
	* Basis(Vector3.RIGHT, _rng.randf_range(-0.5, 0.5))\
	* Basis(Vector3.BACK, _rng.randf_range(-0.4, 0.4))
	b = b.scaled_local(size)
	var tint: = _stone_tint(0.86)
	var custom: = _custom(0.1, 0.35)
	if lay:
		_push(_rubble_buf, p, b, tint, custom)



















func _bank_sand(c: Vector3, s: Vector3, st: SurfaceTool, 
		dry: = Vector3.ZERO) -> void :






















	if c.y > 0.12:
		return






	if dry.y > 0.5:
		return
	var pal: = _pal()
	var bh: Vector2 = pal.get("bank_h", Vector2(0.07, 0.17))
	var bw: Vector2 = pal.get("bank_w", Vector2(0.3, 0.62))
	var drift: float = pal.get("bank_drift", 0.0)



	var crest: float = pal.get("bank_crest", 0.0)


	var lumps: float = pal.get("bank_lumps", 0.0)
	for side in 4:
		var nrm: Vector3
		var run: float
		var half_dim: float
		if side < 2:
			nrm = Vector3(1.0 if side == 0 else -1.0, 0.0, 0.0)
			run = s.z
			half_dim = s.x * 0.5
		else:
			nrm = Vector3(0.0, 0.0, 1.0 if side == 2 else -1.0)
			run = s.x
			half_dim = s.z * 0.5
		if dry.length_squared() > 0.5 and nrm.dot(dry) > 0.7:
			continue
		var dir: = Vector3.UP.cross(nrm)


		var step: = 0.85 if drift <= 0.001 else 0.55
		var segs: = maxi(2, int(round(run / step)))
		var base: = Vector3(c.x, c.y, c.z) + nrm * half_dim




		var wave: = func(at: Vector3) -> float:
			if drift <= 0.001:
				return 1.0






			var u: = at.x * 1.9 + at.z * 1.4
			return 1.0 + drift * (sin(u) * 0.45 + sin(u * 0.33 + 1.7) * 0.55)

		var prev_in: = base + dir * ( - run * 0.5)
		var prev_k: float = wave.call(prev_in)
		var prev_h: = _rng.randf_range(bh.x, bh.y) * prev_k
		var prev_w: = _rng.randf_range(bw.x, bw.y) * prev_k
		for i in range(1, segs + 1):
			var t: = - run * 0.5 + run * float(i) / float(segs)
			var cur_in: = base + dir * t
			var cur_k: float = wave.call(cur_in)
			var cur_h: = _rng.randf_range(bh.x, bh.y) * cur_k
			var cur_w: = _rng.randf_range(bw.x, bw.y) * cur_k


			var a: = prev_in - nrm * 0.04 + Vector3.UP * prev_h
			var b: = cur_in - nrm * 0.04 + Vector3.UP * cur_h
			var a2: = prev_in + nrm * prev_w
			var b2: = cur_in + nrm * cur_w
			if lumps > 0.001:
				_drift_lump(prev_in, cur_in, nrm, prev_h, prev_w, lumps)
			if _round:

				pass
			elif crest <= 0.001:
				_quad(st, a, b, b2, a2, Vector3.UP)
			else:





















				var pc: = prev_in + nrm * (prev_w * crest)
				var cc: = cur_in + nrm * (cur_w * crest)
				var pk: = pc + Vector3.UP * (prev_h * 0.92)
				var ck: = cc + Vector3.UP * (cur_h * 0.92)

				_quad(st, a, b, ck, pk, Vector3.UP)

				_quad(st, pk, ck, b2, a2, Vector3.UP)
			prev_in = cur_in
			prev_h = cur_h
			prev_w = cur_w

		if _round:
			_df_face(side, c, s)























func _drift_lump(a: Vector3, b: Vector3, nrm: Vector3, h: float, w: float, 
		k: float) -> void :
	var mid: = (a + b) * 0.5
	var along: = b - a
	var run: = along.length()
	if run < 0.05:
		return
	var dir: = along / run


	var out: = nrm * (w * _rng.randf_range(0.18, 0.42))





	var size: = Vector3(
		run * _rng.randf_range(1.2, 1.9), 
		h * _rng.randf_range(0.85, 1.45) * k, 
		w * _rng.randf_range(0.7, 1.25))


	var pos: = mid + out + Vector3(0.0, size.y * 0.5 - h * 0.62, 0.0)
	var basis: = Basis(Vector3.UP, atan2(dir.x, dir.z)
		+ _rng.randf_range(-0.14, 0.14))\
		* Basis(Vector3.RIGHT, _rng.randf_range(-0.1, 0.1))\
		* Basis(Vector3.BACK, _rng.randf_range(-0.08, 0.08))


	var cu: = _custom(0.0, 0.0)
	if not _round:
		_push(_drift_buf, pos, basis.scaled_local(size), Color(1.0, 1.0, 1.0), cu)






























const RUN_MIN: = 0.7

const DRIFT_STEP: = 0.4

const DRIFT_X: Array[float] = [-1.0, 0.18, 0.42, 0.68, 1.0]

const W_PER_H: = 2.9

const FAN_STEPS: = 3

const DG_CELL: = 2.0

var _round: = false
var _round_h: = 0.28
var _round_w: = 0.9
var _round_lee: = 0.3
var _round_swell: = 0.55


var _df: Array[PackedFloat32Array] = []



var _dg_rects: Array[Rect2] = []
var _dg_cells: = {}
var _dg_keep_from: = 0
const VH_KIT: = "res://scripts/world/vh_kit.gd"

const REAL_AUTUMN: = preload("res://scripts/world/real_autumn.gd")

const REAL_EAST: = preload("res://scripts/world/real_east.gd")

const EAST_COUNTRY: = preload("res://scripts/world/east_country.gd")

var round_runs: = 0
var round_corners: = 0
var round_tris: = 0


var _round_index: Array = []
var _round_vc: = PackedInt32Array()

var _round_hidden: Array[Rect2] = []
var _round_orig: = {}


func _round_setup(boxes: Array[Dictionary]) -> void :
	_df.clear()
	_dg_rects.clear()
	_dg_cells.clear()
	_round_index.clear()
	_round_hidden.clear()
	_round_orig.clear()
	round_runs = 0
	round_corners = 0
	round_tris = 0
	var pal: = _pal()


	_round = not drift_lumps_old and REAL_EAST.on and float(pal.get("bank_round", 0.0)) > 0.5
	if not _round:
		return
	_round_h = float(pal.get("bank_round_h", 0.28))
	_round_w = float(pal.get("bank_round_w", 0.9))
	_round_lee = float(pal.get("bank_round_lee", 0.3))
	_round_swell = float(pal.get("bank_drift", 0.55))
	for b in boxes:
		var c: Vector3 = b.center
		if c.y > 0.12 or b.get("edge", false):
			continue
		var s: Vector3 = b.size
		_dg_add(Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z))


	_dg_keep_from = _dg_rects.size()
	var ar: = get_parent()
	if ar != null and ResourceLoader.exists(VH_KIT):
		var bl = ar.get("buildings")
		if bl is Array:
			var kit = load(VH_KIT)
			for b in bl:
				if b == null or not is_instance_valid(b) or b.get("is_vhouse") != true:
					continue
				for sd: Dictionary in kit.steps(b):
					_dg_add(sd["rect"])


func _dg_add(r: Rect2) -> void :
	var i: = _dg_rects.size()
	_dg_rects.append(r)
	for gx in range(floori(r.position.x / DG_CELL), floori(r.end.x / DG_CELL) + 1):
		for gz in range(floori(r.position.y / DG_CELL), floori(r.end.y / DG_CELL) + 1):
			var k: = Vector2i(gx, gz)
			var cell: Array = _dg_cells.get(k, [])
			if cell.is_empty():
				_dg_cells[k] = cell
			cell.append(i)



func _dg_hit(p: Vector2, keep: = false) -> bool:
	var cell: Array = _dg_cells.get(Vector2i(floori(p.x / DG_CELL), floori(p.y / DG_CELL)), [])
	for i: int in cell:
		if (i >= _dg_keep_from) == keep and _dg_rects[i].has_point(p):
			return true
	return false



func _df_face(side: int, c: Vector3, s: Vector3) -> void :
	var ax: = 0 if side < 2 else 1
	var sg: = 1.0 if (side == 0 or side == 2) else -1.0
	var off: float = (c.x + sg * s.x * 0.5) if ax == 0 else (c.z + sg * s.z * 0.5)
	var a: float = (c.z - s.z * 0.5) if ax == 0 else (c.x - s.x * 0.5)
	var b: float = (c.z + s.z * 0.5) if ax == 0 else (c.x + s.x * 0.5)



	var lo: = minf(off, off + sg * 0.05)
	var hi: = maxf(off, off + sg * 0.05)
	var klo: = minf(off, off + sg * 0.3)
	var khi: = maxf(off, off + sg * 0.3)
	var cover: Array[Vector2] = []
	var seen: = {}
	var gn: = floori(off / DG_CELL)
	for g in range(floori(a / DG_CELL), floori(b / DG_CELL) + 1):
		for gm in range(gn - 1, gn + 2):
			var cell: Array = _dg_cells.get(Vector2i(gm, g) if ax == 0 else Vector2i(g, gm), [])
			for i: int in cell:
				if seen.has(i):
					continue
				seen[i] = true
				var r: Rect2 = _dg_rects[i]
				var n0: float = r.position.x if ax == 0 else r.position.y
				var n1: float = r.end.x if ax == 0 else r.end.y
				if i >= _dg_keep_from:
					if n0 >= khi or n1 <= klo:
						continue
				elif n0 >= hi - 0.005 or n1 <= lo + 0.005:
					continue
				var t0: float = r.position.y if ax == 0 else r.position.x
				var t1: float = r.end.y if ax == 0 else r.end.x
				if t1 > a and t0 < b:
					cover.append(Vector2(t0, t1))
	cover.sort_custom( func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
	var base: = minf(c.y, 0.0)
	var cap: = s.y * 0.42
	var t: = a
	for cv in cover:
		if cv.x > t + 0.05:
			_df.append(PackedFloat32Array([ax, sg, off, t, cv.x, base, cap]))
		t = maxf(t, cv.y)
	if b > t + 0.05:
		_df.append(PackedFloat32Array([ax, sg, off, t, b, base, cap]))


func _df_less(p: PackedFloat32Array, q: PackedFloat32Array) -> bool:
	if p[0] != q[0]:
		return p[0] < q[0]
	if p[1] != q[1]:
		return p[1] < q[1]
	return p[2] < q[2]


func _df_from_less(p: PackedFloat32Array, q: PackedFloat32Array) -> bool:
	return p[3] < q[3]



func _round_drift_build(drift: Array[SurfaceTool], sliced: bool) -> void :
	_df.sort_custom(_df_less)
	var runs: Array[PackedFloat32Array] = []
	var n: = _df.size()
	var i: = 0
	while i < n:

		var j: = i + 1
		while j < n and _df[j][0] == _df[i][0] and _df[j][1] == _df[i][1] and _df[j][2] - _df[j - 1][2] <= 0.05:
			j += 1
		var group: Array[PackedFloat32Array] = []
		for k in range(i, j):
			group.append(_df[k])
		group.sort_custom(_df_from_less)
		var cur: PackedFloat32Array = group[0]
		for k in range(1, group.size()):
			var f: PackedFloat32Array = group[k]
			if f[3] <= cur[4] + 0.08:
				cur[4] = maxf(cur[4], f[4])
				cur[5] = minf(cur[5], f[5])
				cur[6] = maxf(cur[6], f[6])

				cur[2] = maxf(cur[2], f[2]) if cur[1] > 0.0 else minf(cur[2], f[2])
			else:
				if cur[4] - cur[3] >= RUN_MIN:
					runs.append(cur)
				cur = f
		if cur[4] - cur[3] >= RUN_MIN:
			runs.append(cur)
		i = j

	var ends: = {}
	for ri in runs.size():
		for e in 2:
			var p: = _run_end(runs[ri], e)
			var k: = Vector2i(floori(p.x * 4.0), floori(p.y * 4.0))
			var lst: Array = ends.get(k, [])
			if lst.is_empty():
				ends[k] = lst
			lst.append(ri * 2 + e)
	_round_vc = PackedInt32Array()
	_round_vc.resize(drift.size())
	for ri in runs.size():
		var r: = runs[ri]
		var k0: = _run_end_kind(runs, ends, ri, 0)
		var k1: = _run_end_kind(runs, ends, ri, 1)
		var mid: = _run_end(r, 0).lerp(_run_end(r, 1), 0.5)
		var ck: = _chunk_of(Vector3(mid.x, 0.0, mid.y))
		var st: = drift[ck]
		var tris0: = round_tris
		_run_strip(st, r, k0, k1)
		if k0 == 2:
			_run_fan(st, r, 0)
		if k1 == 2:
			_run_fan(st, r, 1)
		var vn: = (round_tris - tris0) * 3
		_round_index.append([ck, _round_vc[ck], vn, _run_end(r, 0), _run_end(r, 1)])
		_round_vc[ck] += vn
		round_runs += 1
		if sliced and ri % 128 == 127:
			await CampaignBuild.point(&"skin_dress")






func drift_hide(r: Rect2, on: bool) -> int:
	if not _round:
		return 0
	var chunks: = {}
	var n: = 0
	for e: Array in _round_index:
		if r.has_point(e[3]) and r.has_point(e[4]):
			chunks[e[0]] = true
			n += 1
	if n == 0:
		return 0
	if on:
		_round_hidden.append(r)
	else:
		var at: = _round_hidden.find(r)
		if at < 0:
			return 0
		_round_hidden.remove_at(at)
	for ck: int in chunks:
		_round_reupload(ck)
	return n




func _round_reupload(ck: int) -> void :
	var mi: = get_node_or_null(NodePath("Drift%d" % ck)) as MeshInstance3D
	if mi == null:
		return
	var am: = mi.mesh as ArrayMesh
	if am == null or am.get_surface_count() == 0:
		return
	if not _round_orig.has(ck):
		_round_orig[ck] = am.surface_get_arrays(0)
	var arrays: Array = (_round_orig[ck] as Array).duplicate()
	var pos: PackedVector3Array = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	for e: Array in _round_index:
		if int(e[0]) != ck:
			continue
		var hid: = false
		for hr: Rect2 in _round_hidden:
			if hr.has_point(e[3]) and hr.has_point(e[4]):
				hid = true
				break
		var v0: int = e[1]
		var vn: int = e[2]
		if not hid or vn <= 0 or v0 + vn > pos.size():
			continue
		var under: = pos[v0] + Vector3(0.0, -0.3, 0.0)
		for v in range(v0, v0 + vn):
			pos[v] = under
	arrays[Mesh.ARRAY_VERTEX] = pos
	am.clear_surfaces()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)



func _run_end(r: PackedFloat32Array, e: int) -> Vector2:
	var t: float = r[3] if e == 0 else r[4]
	return Vector2(r[2], t) if int(r[0]) == 0 else Vector2(t, r[2])



func _run_n(r: PackedFloat32Array) -> Vector2:
	return Vector2(r[1], 0.0) if int(r[0]) == 0 else Vector2(0.0, r[1])



func _run_out(r: PackedFloat32Array, e: int) -> Vector2:
	var sgn: = -1.0 if e == 0 else 1.0
	return Vector2(0.0, sgn) if int(r[0]) == 0 else Vector2(sgn, 0.0)




func _run_end_kind(runs: Array[PackedFloat32Array], ends: Dictionary, ri: int, e: int) -> int:
	var r: = runs[ri]
	var p: = _run_end(r, e)
	var nn: = _run_n(r)
	var d: = _run_out(r, e)
	var kx: = floori(p.x * 4.0)
	var kz: = floori(p.y * 4.0)
	for gx in range(kx - 1, kx + 2):
		for gz in range(kz - 1, kz + 2):
			var lst: Array = ends.get(Vector2i(gx, gz), [])
			for code: int in lst:
				var rj: = code >> 1
				var ej: = code & 1
				if rj == ri or runs[rj][0] == r[0]:
					continue
				var r2: = runs[rj]
				if _run_end(r2, ej).distance_to(p) <= 0.12 and _run_n(r2).dot(d) > 0.9\
				and _run_out(r2, ej).dot(nn) > 0.9:
					return 2

	if _dg_hit(p + d * 0.08 + nn * 0.15, true):
		return 0

	if _dg_hit(p + d * 0.08 + nn * 0.25) or _dg_hit(p + d * 0.08 - nn * 0.15):
		return 1
	return 0



func _drift_h(at: Vector3, lee: float, cap: float) -> float:
	return minf(_round_h * _drift_wave(at) * lee, cap)




func _drift_wave(at: Vector3) -> float:
	var u: = at.x * 1.9 + at.z * 1.4
	return 1.0 + _round_swell * (sin(u) * 0.45 + sin(u * 0.33 + 1.7) * 0.55)\
	+ 0.08 * sin((at.x * 1.3 - at.z * 1.7) * 2.2 + 0.4)



func _drift_lee(out: Vector3) -> float:
	var deg: = deg_to_rad(float(Weather.STYLE_BEARING.get(style, -35.0)))
	return 1.0 + _round_lee * (out.x * cos(deg) + out.z * sin(deg))


func _drift_taper(t: float, a: float, b: float, la: float, lb: float) -> float:
	var ft: = 1.0
	if la > 0.0:
		ft = minf(ft, smoothstep(0.0, la, t - a))
	if lb > 0.0:
		ft = minf(ft, smoothstep(0.0, lb, b - t))
	return ft



func _run_strip(st: SurfaceTool, r: PackedFloat32Array, k0: int, k1: int) -> void :
	var ax: = int(r[0])
	var out: = Vector3(r[1], 0.0, 0.0) if ax == 0 else Vector3(0.0, 0.0, r[1])
	var al: = Vector3(0.0, 0.0, 1.0) if ax == 0 else Vector3(1.0, 0.0, 0.0)
	var a: float = r[3]
	var b: float = r[4]
	var cap: float = r[6]
	var run_len: = b - a
	var lee: = _drift_lee(out)
	var at0: = Vector3(r[2], r[5], 0.0) if ax == 0 else Vector3(0.0, r[5], r[2])

	var la: = 0.0
	var lb: = 0.0
	if k0 == 0:
		la = clampf(4.5 * _drift_h(at0 + al * a, lee, cap), 0.3, run_len * 0.45)
	if k1 == 0:
		lb = clampf(4.5 * _drift_h(at0 + al * b, lee, cap), 0.3, run_len * 0.45)
	var ts: = PackedFloat32Array()
	var segs: = maxi(1, ceili(run_len / DRIFT_STEP))
	for i in segs + 1:
		ts.append(a + run_len * float(i) / float(segs))
	if la > 0.0:
		ts.append(a + la)
	if lb > 0.0:
		ts.append(b - lb)
	ts.sort()
	var prev: Array = []
	var last_t: = - INF
	for t in ts:
		if t - last_t < 0.03:
			continue
		last_t = t
		var at: = at0 + al * t
		var ft: = _drift_taper(t, a, b, la, lb)
		var h0: = _drift_h(at, lee, cap)
		var w: = maxf(_round_w * (0.7 + 0.3 * _drift_wave(at)) * lee, h0 * W_PER_H) * lerpf(0.5, 1.0, ft)
		var e: = 0.05
		var dh: = (_drift_h(at + al * e, lee, cap) * _drift_taper(t + e, a, b, la, lb)
			- _drift_h(at - al * e, lee, cap) * _drift_taper(t - e, a, b, la, lb)) / (2.0 * e)
		var col: = _drift_section(at, out, al, h0 * ft, w, dh, ft)
		if not prev.is_empty():
			_drift_band(st, prev, col)
		prev = col




func _run_fan(st: SurfaceTool, r: PackedFloat32Array, e: int) -> void :
	var ax: = int(r[0])
	var out: = Vector3(r[1], 0.0, 0.0) if ax == 0 else Vector3(0.0, 0.0, r[1])
	var p: = _run_end(r, e)
	var d2: = _run_out(r, e)
	var d: = Vector3(d2.x, 0.0, d2.y)
	var at: = Vector3(p.x, r[5], p.y)
	var cap: float = r[6]


	var lee0: = _drift_lee(out)
	var dhd: = (_drift_h(at + d * 0.05, lee0, cap) - _drift_h(at - d * 0.05, lee0, cap)) / 0.1
	var prev: Array = []
	for k in FAN_STEPS + 1:
		var th: = deg_to_rad(45.0) * float(k) / float(FAN_STEPS)
		var ray: = out * cos(th) + d * sin(th)
		var lee: = _drift_lee(ray)
		var h: = _drift_h(at, lee, cap)
		var w: = maxf(_round_w * (0.7 + 0.3 * _drift_wave(at)) * lee, h * W_PER_H)
		var col: = _drift_section(at, ray, d, h, w, dhd * (1.0 - float(k) / float(FAN_STEPS)), 1.0)
		if not prev.is_empty():
			_drift_band(st, prev, col)
		prev = col
	round_corners += 1





func _drift_section(at: Vector3, out: Vector3, al: Vector3, h: float, w: float, dh: float, ft: float) -> Array:
	var pts: = PackedVector3Array()
	var nrs: = PackedVector3Array()
	var sink: = 0.035 * (1.0 - ft)
	for x: float in DRIFT_X:
		var f: = 1.0
		var slope: = 0.0
		var dx: = -0.06
		if x >= 0.0:
			f = 1.0 - smoothstep(0.0, 1.0, x)
			slope = h * 6.0 * x * (1.0 - x) / maxf(w, 0.05)
			dx = x * w

		var y: = h * f - sink - (0.012 if x >= 1.0 else 0.0)
		pts.append(at + out * dx + Vector3(0.0, y, 0.0))


		var nrm: = Vector3.UP + out * slope - al * (dh * f)
		var hz: = Vector2(nrm.x, nrm.z).length()
		if hz > 0.577:
			nrm.x *= 0.577 / hz
			nrm.z *= 0.577 / hz
		nrs.append(nrm.normalized())
	return [pts, nrs]


func _drift_band(st: SurfaceTool, p: Array, q: Array) -> void :
	var pp: PackedVector3Array = p[0]
	var pn: PackedVector3Array = p[1]
	var qp: PackedVector3Array = q[0]
	var qn: PackedVector3Array = q[1]
	for j in pp.size() - 1:
		_drift_tri(st, pp[j], pn[j], qp[j], qn[j], qp[j + 1], qn[j + 1])
		_drift_tri(st, pp[j], pn[j], qp[j + 1], qn[j + 1], pp[j + 1], pn[j + 1])



func _drift_tri(st: SurfaceTool, a: Vector3, na: Vector3, b: Vector3, nb: Vector3, c: Vector3, 
		nc: Vector3) -> void :
	if (b - a).cross(c - a).y > 0.0:
		st.set_normal(na)
		st.add_vertex(a)
		st.set_normal(nc)
		st.add_vertex(c)
		st.set_normal(nb)
		st.add_vertex(b)
	else:
		st.set_normal(na)
		st.add_vertex(a)
		st.set_normal(nb)
		st.add_vertex(b)
		st.set_normal(nc)
		st.add_vertex(c)
	round_tris += 1


























const SHRUB_STRIDE: = 20


const PER_TUFT_CHUNK: = 150


const TUFT_CELL: = 2.0


const SHRUB_INDEX_M: = 16.0










var dry: = Callable()


func _dry(p: Vector3) -> bool:
	return not dry.is_valid() or bool(dry.call(p))

var tufts_built: = 0


var road: RoadField = null

var _tuft_grid: = 1


func _scatter_shrubs(boxes: Array[Dictionary]) -> void :
	var pal: = _pal()
	var area: = _half * _half * 4.0
	var n: = int(area / float(pal["tuft_per"]))
	if n <= 0:
		return
	_tuft_grid = clampi(int(round(sqrt(float(n) / float(PER_TUFT_CHUNK)))), 1, 
		maxi(1, _chunks))
	var keep_road: float = pal["tuft_road_keep"]

	var solid: = _stamp_boxes(boxes)
	var mesh: = _make_shrub_mesh()
	var bufs: Array[PackedFloat32Array] = []
	for i in _tuft_grid * _tuft_grid:
		bufs.append(PackedFloat32Array())

	var placed: = 0
	for i in n * 3:
		if placed >= n:
			break
		var p: = Vector3(_rng.randf_range( - _half + 2.0, _half - 2.0), 0.0, 
			_rng.randf_range( - _half + 2.0, _half - 2.0))
		if not _dry(p):
			continue
		if solid.has(Vector2i(int(floor(p.x / TUFT_CELL)), int(floor(p.z / TUFT_CELL)))):
			continue
		if keep_road > 0.0 and road != null and road.distance_at(p) < keep_road:
			continue
		placed += 1
		var k: = _rng.randf_range(0.7, 1.35)
		var b: = Basis(Vector3.UP, _rng.randf() * TAU).scaled_local(
			Vector3(k, k * _rng.randf_range(0.8, 1.25), k))
		_append(bufs[_tuft_chunk_of(p)], p, b, Color(1, 1, 1), Color(0, 0, 0, 0))
	if placed == 0:
		return
	tufts_built = placed





	_shrub_all = bufs
	_shrub_kept.clear()
	_shrub_cells.clear()
	_shrub_dirty.clear()
	_shrubs_culled = false
	for i in bufs.size():
		var buf: = bufs[i]
		if buf.is_empty():
			_shrubs.append(null)
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = int(buf.size() / SHRUB_STRIDE)
		mm.buffer = buf
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "Tufts%d" % i
		mmi.multimesh = mm
		mmi.material_override = mat_shrub


		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
		_shrubs.append(mmi)

































const STONE_CHUNK: = 150





const STONE_FLAT: = 0.72







func _scatter_stones(boxes: Array[Dictionary]) -> void :
	if not stones_on:
		return
	var pal: = _pal()
	var per: float = pal.get("stone_per", 0.0)
	if per <= 0.0:
		return
	var area: = _half * _half * 4.0
	var n: = int(area / per)
	if n <= 0:
		return
	var grid: = clampi(int(round(sqrt(float(n) / float(STONE_CHUNK)))), 1, 
		maxi(1, _chunks))
	var size: Vector2 = pal.get("stone_size", Vector2(0.1, 0.34))
	var keep_road: float = pal.get("stone_road_keep", 1.6)






	var clump: = FastNoiseLite.new()
	clump.seed = int(_rng.randi())
	clump.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	clump.frequency = float(pal.get("stone_clump_scale", 0.02))
	clump.fractal_octaves = 2
	var bite: float = pal.get("stone_clump_bite", 0.42)

	var solid: = _stamp_boxes(boxes)


	var cut: = LoadSlices.active
	if cut:
		await CampaignBuild.point(&"stones_stamp")
	var mesh: = _make_stone_mesh()
	var bufs: Array[PackedFloat32Array] = []
	for i in grid * grid:
		bufs.append(PackedFloat32Array())

	var placed: = 0



	for i in n * 3:
		if cut and (i & 8191) == 8191:
			await CampaignBuild.point(&"stones")
		if placed >= n:
			break
		var p: = Vector3(_rng.randf_range( - _half + 2.0, _half - 2.0), 0.0, 
			_rng.randf_range( - _half + 2.0, _half - 2.0))
		if not _dry(p):
			continue
		if solid.has(Vector2i(int(floor(p.x / TUFT_CELL)), 
				int(floor(p.z / TUFT_CELL)))):
			continue
		if keep_road > 0.0 and road != null and road.distance_at(p) < keep_road:
			continue



		var f: = clump.get_noise_2d(p.x, p.z) * 0.5 + 0.5
		if f < bite and _rng.randf() > f / maxf(bite, 0.01) * 0.3:
			continue
		placed += 1













		var k: = _rng.randf_range(size.x, size.y)
		p.y = - k * STONE_FLAT * _rng.randf_range(0.06, 0.3)










		var b: = Basis.from_euler(Vector3(
			_rng.randf_range(-0.34, 0.34), 
			_rng.randf() * TAU, 
			_rng.randf_range(-0.34, 0.34)))
		b = b.scaled_local(Vector3(k * _rng.randf_range(0.8, 1.45), k, 
			k * _rng.randf_range(0.8, 1.45)))
		_append(bufs[_scatter_chunk_at(p, grid)], p, b, 
			_stone_tint(1.0), Color(0, 0, 0, 0))
	if placed == 0:
		return
	stones_built = placed
	_stone_grid = grid

	for i in bufs.size():
		var buf: = bufs[i]
		if buf.is_empty():
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = int(buf.size() / SHRUB_STRIDE)
		mm.buffer = buf
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "Stones%d" % i
		mmi.multimesh = mm
		mmi.material_override = mat_stones
		if not stone_shadows:
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF





		add_child(mmi)
		_stone_mmis[i] = mmi





func stones_off(r: Rect2) -> int:
	if _stone_mmis.is_empty():
		return 0
	var chunks: = {}
	for c: Vector2 in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
		chunks[_scatter_chunk_at(Vector3(c.x, 0.0, c.y), _stone_grid)] = true
	var n: = 0
	for k: int in chunks:
		var mmi: MultiMeshInstance3D = _stone_mmis.get(k)
		if mmi == null or not is_instance_valid(mmi):
			continue
		var buf: PackedFloat32Array = mmi.multimesh.buffer
		var hit: = false
		for i in range(0, buf.size(), SHRUB_STRIDE):
			if r.has_point(Vector2(buf[i + 3], buf[i + 11])):
				for j: int in [0, 1, 2, 4, 5, 6, 8, 9, 10]:
					buf[i + j] = 0.0
				hit = true
				n += 1
		if hit:
			mmi.multimesh.buffer = buf
	return n









func _scatter_chunk_at(p: Vector3, g: int) -> int:
	var s: = _half * 2.0 / float(g)
	var i: = clampi(int((p.x + _half) / s), 0, g - 1)
	var j: = clampi(int((p.z + _half) / s), 0, g - 1)
	return j * g + i












func _make_stone_mesh() -> ArrayMesh:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 331177




	var corner: = PackedVector3Array()
	for i in 8:
		var c: = Vector3(
			-0.5 if (i & 1) == 0 else 0.5, 
			-0.5 if (i & 2) == 0 else 0.5, 
			-0.5 if (i & 4) == 0 else 0.5)
		corner.append(c * rng.randf_range(0.62, 1.0)
			+ Vector3(rng.randf_range(-0.07, 0.07), 0.0, 
				rng.randf_range(-0.07, 0.07)))


	for i in corner.size():
		corner[i] = Vector3(corner[i].x, corner[i].y * STONE_FLAT, corner[i].z)




	var faces: = [
		[0, 2, 3, 1], [5, 7, 6, 4], 
		[4, 6, 2, 0], [1, 3, 7, 5], 
		[0, 1, 5, 4], [6, 7, 3, 2], 
	]
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var cols: = PackedColorArray()
	var idx: = PackedInt32Array()
	for f in faces:
		var a: Vector3 = corner[f[0]]
		var b: Vector3 = corner[f[1]]
		var c: Vector3 = corner[f[2]]
		var d: Vector3 = corner[f[3]]
		var nrm: = (b - a).cross(c - a).normalized()




		var v: = rng.randf_range(0.74, 1.16)
		var col: = Color(v, v * rng.randf_range(0.97, 1.02), 
			v * rng.randf_range(0.92, 1.0))
		var base: = verts.size()
		for p in [a, b, c, d]:
			verts.append(p)
			norms.append(nrm)
			cols.append(col)



		if FaceFix.old:
			idx.append_array([base, base + 1, base + 2, 
				base, base + 2, base + 3])
		else:
			idx.append_array([base, base + 2, base + 1, 
				base, base + 3, base + 2])

	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m






func _stamp_boxes(boxes: Array[Dictionary]) -> Dictionary:
	var grid: = {}
	for b in boxes:
		var c: Vector3 = b.center
		var s: Vector3 = b.size
		var x0: = int(floor((c.x - s.x * 0.5 - 0.5) / TUFT_CELL))
		var x1: = int(floor((c.x + s.x * 0.5 + 0.5) / TUFT_CELL))
		var z0: = int(floor((c.z - s.z * 0.5 - 0.5) / TUFT_CELL))
		var z1: = int(floor((c.z + s.z * 0.5 + 0.5) / TUFT_CELL))
		for x in range(x0, x1 + 1):
			for z in range(z0, z1 + 1):
				grid[Vector2i(x, z)] = true
	return grid


func _tuft_chunk_of(p: Vector3) -> int:
	var m: = _half * 2.0 / float(_tuft_grid)
	var cx: = clampi(int((p.x + _half) / m), 0, _tuft_grid - 1)
	var cz: = clampi(int((p.z + _half) / m), 0, _tuft_grid - 1)
	return cz * _tuft_grid + cx
















func cull_shrubs(keep: Callable) -> void :
	_shrubs_culled = true
	_shrub_kept.resize(_shrubs.size())
	_shrub_dirty.clear()


	var sliced: = CampaignBuild.timing
	for i in _shrubs.size():
		if _shrubs[i] == null:
			continue
		var src: PackedFloat32Array = _shrub_all[i]
		var rows: = int(src.size() / SHRUB_STRIDE)
		var mask: = PackedByteArray()
		mask.resize(rows)
		mask.fill(0)
		for r in rows:
			if sliced and r % 256 == 255:
				await CampaignBuild.point(&"shrub_cull")
			var o: = r * SHRUB_STRIDE
			if keep.call(Vector3(src[o + 3], src[o + 7], src[o + 11])):
				mask[r] = 1
		_shrub_kept[i] = mask
		_write_shrubs(i)
		if sliced:
			await CampaignBuild.point(&"shrub_cull")








func cull_shrubs_within(area: Rect2, reject: Callable) -> void :
	_mask_within(area, func(p: Vector3) -> bool: return not reject.call(p), false)






func recull_shrubs_within(area: Rect2, keep: Callable) -> void :
	_mask_within(area, keep, true)




func _mask_within(area: Rect2, keep: Callable, restore: bool) -> void :
	if _shrub_cells.size() != _shrubs.size():
		_index_shrubs()
	if _shrub_kept.size() != _shrubs.size():
		_shrub_kept.resize(_shrubs.size())
	var c0: = int(floor(area.position.x / SHRUB_INDEX_M))
	var c1: = int(floor(area.end.x / SHRUB_INDEX_M))
	var d0: = int(floor(area.position.y / SHRUB_INDEX_M))
	var d1: = int(floor(area.end.y / SHRUB_INDEX_M))
	for i in _shrubs.size():
		if _shrubs[i] == null:
			continue
		var grid: Dictionary = _shrub_cells[i]
		var src: PackedFloat32Array = _shrub_all[i]
		var mask: PackedByteArray = _shrub_kept[i]
		var hit: = false
		for cx in range(c0, c1 + 1):
			for cz in range(d0, d1 + 1):
				for r in grid.get(Vector2i(cx, cz), PackedInt32Array()) as PackedInt32Array:
					var was: = 1 if mask.is_empty() else int(mask[r])
					if was == 0 and not restore:
						continue
					var o: = r * SHRUB_STRIDE
					var p: = Vector3(src[o + 3], src[o + 7], src[o + 11])
					if not area.has_point(Vector2(p.x, p.z)):
						continue
					var want: = 1 if keep.call(p) else 0
					if want == was:
						continue
					if mask.is_empty():
						mask.resize(int(src.size() / SHRUB_STRIDE))
						mask.fill(1)
					mask[r] = want
					hit = true
		if hit:

			_shrub_kept[i] = mask
			_shrub_dirty[i] = true



func cull_shrubs_flush() -> void :
	for i in _shrub_dirty:
		_write_shrubs(int(i))
	_shrub_dirty.clear()




func shrubs_culled() -> bool:
	return _shrubs_culled





func _write_shrubs(i: int) -> void :
	var mmi: MultiMeshInstance3D = _shrubs[i]
	var src: PackedFloat32Array = _shrub_all[i]
	var mask: PackedByteArray = _shrub_kept[i]
	var buf: = PackedFloat32Array()
	var kept: = 0
	for r in mask.size():
		if mask[r] == 0:
			continue
		var o: = r * SHRUB_STRIDE
		buf.append_array(src.slice(o, o + SHRUB_STRIDE))
		kept += 1
	mmi.visible = kept > 0
	if kept == 0:
		return


	var mm: MultiMesh = mmi.multimesh
	mm.instance_count = kept
	mm.buffer = buf


func _index_shrubs() -> void :
	_shrub_cells.clear()
	for i in _shrubs.size():
		var grid: = {}
		if _shrubs[i] != null:
			var src: PackedFloat32Array = _shrub_all[i]
			for r in int(src.size() / SHRUB_STRIDE):
				var o: = r * SHRUB_STRIDE
				var k: = Vector2i(int(floor(src[o + 3] / SHRUB_INDEX_M)), 
					int(floor(src[o + 11] / SHRUB_INDEX_M)))
				var bucket: PackedInt32Array = grid.get(k, PackedInt32Array())
				bucket.append(r)
				grid[k] = bucket
		_shrub_cells.append(grid)

















func plinth_material() -> ShaderMaterial:
	if _mat_plinth != null:
		return _mat_plinth
	_load_textures()
	if mat_stone == null:
		_make_materials()
	_mat_plinth = mat_stone.duplicate()
	_mat_plinth.set_shader_parameter("tint", _pal()["plinth_tint"])
	_mat_plinth.set_shader_parameter("top_sand", 0.0)
	_mat_plinth.set_shader_parameter("sand_climb", 0.001)
	_mat_plinth.set_shader_parameter("streak", 0.04)




	if destruction != null:
		destruction.bind_inert(_mat_plinth)




	if way != null:
		way.bind_inert(_mat_plinth)
	return _mat_plinth




func make_ground(parent: Node3D, half: float, decal_layer: int) -> void :
	_load_textures()
	if mat_ground == null:
		_make_materials()

	var plinth: = MeshInstance3D.new()
	plinth.name = "Plinth"
	var pm: = BoxMesh.new()
	pm.size = Vector3(half * 2.0 + 2.4, 0.7, half * 2.0 + 2.4)
	plinth.mesh = pm
	plinth.position = Vector3(0, -0.45, 0)
	plinth.material_override = plinth_material()
	plinth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(plinth)

	var deck: = MeshInstance3D.new()
	deck.name = "Deck"
	var dm: = BoxMesh.new()
	dm.size = Vector3(half * 2.0, 0.2, half * 2.0)
	deck.mesh = dm
	deck.position = Vector3(0, -0.1, 0)
	deck.material_override = mat_ground
	deck.layers |= decal_layer
	parent.add_child(deck)














func _make_block_mesh() -> ArrayMesh:
	const BEVEL: = 0.3
	var faces: = [
		[Vector3.RIGHT, Vector3.BACK, Vector3.UP], 
		[Vector3.LEFT, Vector3.FORWARD, Vector3.UP], 
		[Vector3.UP, Vector3.RIGHT, Vector3.BACK], 
		[Vector3.DOWN, Vector3.RIGHT, Vector3.FORWARD], 
		[Vector3.BACK, Vector3.LEFT, Vector3.UP], 
		[Vector3.FORWARD, Vector3.RIGHT, Vector3.UP], 
	]
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var idx: = PackedInt32Array()
	for f in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var base: = verts.size()
		for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), 
				Vector2(-1, 1)]:
			var p: = (n + u * c.x + v * c.y) * 0.5
			verts.append(p)
			norms.append((n + p.normalized() * BEVEL).normalized())
		idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])

	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m











func _make_shrub_mesh() -> ArrayMesh:
	var pal: = _pal()
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var cols: = PackedColorArray()
	var idx: = PackedInt32Array()
	var rng: = RandomNumberGenerator.new()
	rng.seed = 90210

	var hr: Vector2 = pal["tuft_height"]
	var lr: Vector2 = pal["tuft_lean"]
	var wr: Vector2 = pal["tuft_width"]
	var blades: int = pal["tuft_blades"]
	for i in blades:
		var a: = TAU * float(i) / float(blades) + rng.randf_range(-0.25, 0.25)
		var out: = Vector3(cos(a), 0.0, sin(a))
		var side: = Vector3( - out.z, 0.0, out.x)
		var h: = rng.randf_range(hr.x, hr.y)
		var lean: = rng.randf_range(lr.x, lr.y)
		var w: = rng.randf_range(wr.x, wr.y)
		var base: = verts.size()
		var segs: = 3
		for s in segs + 1:
			var t: = float(s) / float(segs)

			var p: = out * (lean * t * t) + Vector3.UP * (h * t)
			var hw: = w * (1.0 - t * 0.85)
			verts.append(p - side * hw)
			verts.append(p + side * hw)
			norms.append(Vector3.UP)
			norms.append(Vector3.UP)
			var shade: = 0.55 + 0.45 * t
			cols.append(Color(shade, shade, shade))
			cols.append(Color(shade, shade, shade))
		for s in segs:
			var o: = base + s * 2
			idx.append_array([o, o + 1, o + 3, o, o + 3, o + 2])

	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _add_core(st: SurfaceTool, centre: Vector3, size: Vector3) -> void :
	var h: = size * 0.5
	st.set_uv2(Vector2(_cur_base, 0.0))
	var corners: = [
		centre + Vector3( - h.x, - h.y, - h.z), centre + Vector3(h.x, - h.y, - h.z), 
		centre + Vector3(h.x, - h.y, h.z), centre + Vector3( - h.x, - h.y, h.z), 
		centre + Vector3( - h.x, h.y, - h.z), centre + Vector3(h.x, h.y, - h.z), 
		centre + Vector3(h.x, h.y, h.z), centre + Vector3( - h.x, h.y, h.z), 
	]


	_quad(st, corners[4], corners[5], corners[6], corners[7], Vector3.UP)
	_quad(st, corners[1], corners[0], corners[4], corners[5], Vector3.FORWARD)
	_quad(st, corners[2], corners[1], corners[5], corners[6], Vector3.RIGHT)
	_quad(st, corners[3], corners[2], corners[6], corners[7], Vector3.BACK)
	_quad(st, corners[0], corners[3], corners[7], corners[4], Vector3.LEFT)



















func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, 
		outward: Vector3) -> void :
	var n: = (b - a).cross(d - a).normalized()
	var flip: = n.dot(outward) < 0.0
	if flip:
		n = - n
	if flip != FaceFix.old:
		for p: Vector3 in [a, b, c, a, c, d]:
			st.set_normal(n)
			st.add_vertex(p)
		return
	for p: Vector3 in [a, d, c, a, c, b]:
		st.set_normal(n)
		st.add_vertex(p)




func _push_block(pos: Vector3, basis: Basis, size: Vector3, cap: bool) -> void :
	blocks_built += 1


	var dust: = _rng.randf() * (0.16 if cap else 0.06)
	var bleach: = _rng.randf() * (1.0 if cap else 0.45)
	_push(_block_buf, pos, basis, _stone_tint(1.0), _custom(dust, bleach))


func _push(bufs: Array[PackedFloat32Array], pos: Vector3, basis: Basis, 
		col: Color, custom: Color) -> void :
	_append(bufs[_chunk_of(pos)], pos, basis, col, custom)










func _chunk_aabb(i: int) -> AABB:








	var r: float = DestructionField.REACH
	if mat_stone != null:
		for name in [&"destr_reach", &"destr_reach_far"]:




			var mr: Variant = mat_stone.get_shader_parameter(name)
			if mr != null:
				r = maxf(r, float(mr))
	var cx: = i % _chunks
	var cz: = i / _chunks
	var x0: = - _half + float(cx) * CHUNK_M - r
	var z0: = - _half + float(cz) * CHUNK_M - r
	return AABB(Vector3(x0, -2.0 - r, z0), 
		Vector3(CHUNK_M + r * 2.0, 26.0 + r, CHUNK_M + r * 2.0))


func _chunk_of(p: Vector3) -> int:
	var cx: = clampi(int((p.x + _half) / CHUNK_M), 0, _chunks - 1)
	var cz: = clampi(int((p.z + _half) / CHUNK_M), 0, _chunks - 1)
	return cz * _chunks + cx






func _append(buf: PackedFloat32Array, pos: Vector3, b: Basis, col: Color, 
		custom: Color) -> void :
	buf.append(b.x.x)
	buf.append(b.y.x)
	buf.append(b.z.x)
	buf.append(pos.x)
	buf.append(b.x.y)
	buf.append(b.y.y)
	buf.append(b.z.y)
	buf.append(pos.y)
	buf.append(b.x.z)
	buf.append(b.y.z)
	buf.append(b.z.z)
	buf.append(pos.z)
	buf.append(col.r)
	buf.append(col.g)
	buf.append(col.b)
	buf.append(col.a)
	buf.append(custom.r)
	buf.append(custom.g)
	buf.append(custom.b)
	buf.append(custom.a)






func _stone_tint(scale: float) -> Color:
	var v: = _rng.randf_range(0.8, 1.15) * scale
	var warm: = _rng.randf_range(-0.055, 0.055)
	return Color(v * (1.0 + warm), v, v * (1.0 - warm * 0.8))




func _custom(dust: float, bleach: float) -> Color:




	return Color(_rng.randf() * 8.0 + 8.0 * float(clampi(roundi(_cur_base * 10.0), 0, 99999)), 
		_rng.randf() * 8.0, -2.0 if _cur_indoor else dust, bleach)


func _flush_multimesh(bufs: Array[PackedFloat32Array], mesh: Mesh, name: String, 
		mat: Material, shadows: = true) -> void :
	for i in bufs.size():
		var buf: = bufs[i]
		var n: = buf.size() / STRIDE
		if n == 0:
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = n
		mm.buffer = buf
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "%s%d" % [name, i]
		mmi.multimesh = mm
		mmi.material_override = mat











		mmi.custom_aabb = _chunk_aabb(i)
		if not shadows:
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)


func _flush_surface(st: SurfaceTool, name: String, mat: Material) -> void :
	var mesh: = st.commit()
	if mesh == null or mesh.get_surface_count() == 0:
		return
	var mi: = MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.material_override = mat
	add_child(mi)




const TEX_KEYS: = ["ground_albedo", "ground_normal", "ground_orm", "sand_albedo", 
	"sand_normal", "stone_albedo", "stone_normal", "stone_orm"]


func _load_textures() -> void :
	if _tex.has(style):
		return
	var pal: = _pal()
	var dir: String = pal["dir"]
	var set_: Dictionary = {}
	for k: String in TEX_KEYS:
		var path: String = dir + k + ".png"
		if ResourceLoader.exists(path):
			set_[k] = load(path)
	_tex[style] = set_
	if bool(pal.get("canopy", false)):
		var cset: Dictionary = {}
		for k: String in ["canopy_albedo", "canopy_normal", "canopy_far_albedo", 
				"canopy_far_normal"]:
			var cpath: String = dir + k + ".png"
			if ResourceLoader.exists(cpath):
				cset[k] = load(cpath)
		_canopy_tex[style] = cset
	var mpath: String = dir + str(pal["manifest"])
	if FileAccess.file_exists(mpath):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(mpath))
		if parsed is Dictionary:
			_manifest[style] = parsed


func _my_tex() -> Dictionary:
	return _tex.get(style, {})


func _my_manifest() -> Dictionary:
	return _manifest.get(style, {})






func textures_ready() -> bool:
	return _my_tex().size() == TEX_KEYS.size()


func summary() -> String:
	var pal: = _pal()
	if not textures_ready():
		return "%s textures missing -- run %s" % [pal["name"], pal["bake"]]
	return "%s %d blocks, %d tufts, %d stones" % [pal["name"], blocks_built, 
		tufts_built, stones_built]








func _make_materials() -> void :
	if mat_stone != null:
		return
	var pal: = _pal()
	var man: = _my_manifest()
	var ground_m: = 3.2
	var sand_m: = 30.0
	var stone_m: = 1.55
	var slabs: = 1
	if man.has("ground"):
		ground_m = float(man["ground"].get("metres", ground_m))
		slabs = int(man["ground"].get("slabs", slabs))
	if man.has("sand"):
		sand_m = float(man["sand"].get("metres", sand_m))
	if man.has("stone"):
		stone_m = float(man["stone"].get("metres", stone_m))

	var cover: float = pal["cover"]
	var drift: float = pal["drift_scale"]

	mat_stone = ShaderMaterial.new()
	mat_stone.shader = load("res://shaders/desert_stone.gdshader")
	_bind(mat_stone, ["stone_albedo", "stone_normal", "stone_orm", "sand_albedo", 
		"sand_normal"])
	mat_stone.set_shader_parameter("stone_metres", stone_m)
	mat_stone.set_shader_parameter("sand_metres", sand_m)
	mat_stone.set_shader_parameter("tint", pal["stone_tint"])
	mat_stone.set_shader_parameter("sand_cover", cover)
	mat_stone.set_shader_parameter("drift_scale", drift)
	_uniforms(mat_stone, pal["stone_uniforms"])

	if not core_bond:
		mat_stone.set_shader_parameter("destr_bond", 0.0)





	mat_core = mat_stone.duplicate()
	mat_core.set_shader_parameter("destr_core", 1.0)

	mat_ground = ShaderMaterial.new()
	mat_ground.shader = load("res://shaders/desert_ground.gdshader")
	_bind(mat_ground, ["ground_albedo", "ground_normal", "ground_orm", 
		"sand_albedo", "sand_normal"])
	mat_ground.set_shader_parameter("ground_metres", ground_m)
	mat_ground.set_shader_parameter("sand_metres", sand_m)
	mat_ground.set_shader_parameter("slabs", slabs)
	mat_ground.set_shader_parameter("drift_scale", drift)
	mat_ground.set_shader_parameter("sand_cover", cover)
	_uniforms(mat_ground, pal["ground_uniforms"])
	_bind_canopy(mat_ground, man)









	if man.has("sand") and man["sand"].has("ripple_deg"):
		var dd: Vector2 = pal["ground_uniforms"].get("dune_dir", Vector2(0.819, -0.574))
		var ax: = Vector2(dd.x, - dd.y)
		if ax.length() > 0.001:
			mat_ground.set_shader_parameter("sand_turn", 
				deg_to_rad(float(man["sand"]["ripple_deg"])) - ax.angle())
	if no_dunes:




		for k in ["dune_amount", "ripple_amount", "grit_amount", "sand_vary"]:
			mat_ground.set_shader_parameter(k, 0.0)








	if urban:
		_uniforms(mat_ground, URBAN)
		var extra: Dictionary = URBAN_BY_STYLE.get(style, {})
		_uniforms(mat_ground, extra)

	if farm:
		_uniforms(mat_ground, FARM.get(style, {}))

	if Autumn.on and style == MatchConfig.Style.GRASS:
		_uniforms(mat_ground, Autumn.GROUND)
		if farm:
			_uniforms(mat_ground, Autumn.FARM)

		if not Autumn.old_ground:
			_uniforms(mat_ground, Autumn.LIFT)

		if not Autumn.old_plough_edge:
			_uniforms(mat_ground, Autumn.FIELD_EDGE)

		if not Autumn.old_plough_look:
			_uniforms(mat_ground, Autumn.PLOUGH)


	if villages or desert_map:
		_uniforms(mat_ground, VILLAGES.get(style, {}))
		if UserArgs.args.has("--novillageground"):
			_uniforms(mat_ground, {"hum_amount": 0.0, "scour_amount": 0.0})

	if desert_map and not DesertMap.old_roads:
		_uniforms(mat_ground, DesertMap.ROADS)


	if CraterField.old_edge:
		_uniforms(mat_ground, {"crater_edge_thin": 0.0, "crater_edge_crumb": 0.0, "crater_edge_halo": 0.0, 
			"crater_edge_dry": 0.0, "crater_shoot": 0.0})

		if Autumn.on and style == MatchConfig.Style.GRASS:
			_uniforms(mat_ground, {"crater_dust": 0.85, "crater_dust_tint": Vector3(1.08, 1.0, 0.86), 
				"crater_soil_dry": Color(0.53, 0.45, 0.35)})









	if _east():
		_east_apply(mat_ground)



	if REAL_AUTUMN.ground_on(style):
		REAL_AUTUMN.apply_ground(mat_ground)
	mat_sand = mat_ground.duplicate()
	mat_sand.set_shader_parameter("sand_cover", 1.0)
	mat_sand.set_shader_parameter("sand_softness", 0.05)
	mat_sand.set_shader_parameter("macro_strength", 0.06)

	if _east():
		mat_sand.set_shader_parameter("east_snow_clean", 1.0)


	mat_skirt = null



	if Autumn.on and not WallFoot.off:
		mat_skirt = mat_ground.duplicate()

		mat_skirt.shader = REAL_AUTUMN.road_shader("WALL_FOOT") if REAL_AUTUMN.road_on(style) else _foot_shader()

		mat_ground.set_shader_parameter("settle_amount", 0.0)
		mat_sand.set_shader_parameter("settle_amount", 0.0)
	elif has_grass_skirt():
		var sk: = _skirt_shader()
		if sk != null:
			mat_skirt = mat_ground.duplicate()
			mat_skirt.shader = sk


			mat_skirt.render_priority = -110



















	Weather.clear()
	Weather.setup(style)
	Weather.bind(mat_ground)
	Weather.bind(mat_sand)
	if mat_skirt != null:
		Weather.bind(mat_skirt)


	if REAL_EAST.on:
		REAL_EAST.trees_breeze()













	mat_bank = mat_stone.duplicate()
	mat_bank.set_shader_parameter("top_sand", 1.0)
	mat_bank.set_shader_parameter("sand_climb", 6.0)
	mat_bank.set_shader_parameter("sand_cover", 1.0)
	mat_bank.set_shader_parameter("bleach", 0.0)
	mat_bank.set_shader_parameter("streak", 0.0)



	mat_shrub = StandardMaterial3D.new()
	mat_shrub.albedo_color = pal["tuft_colour"]
	mat_shrub.vertex_color_use_as_albedo = true
	mat_shrub.roughness = 0.95
	mat_shrub.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_shrub.specular_mode = BaseMaterial3D.SPECULAR_DISABLED

	mat_stones = StandardMaterial3D.new()
	mat_stones.albedo_color = pal.get("stone_scatter_colour", 
		Color(0.52, 0.455, 0.36))
	mat_stones.vertex_color_use_as_albedo = true
	mat_stones.roughness = 0.93
	mat_stones.specular_mode = BaseMaterial3D.SPECULAR_DISABLED





func _bind_canopy(mat: ShaderMaterial, man: Dictionary) -> void :
	var c: Dictionary = _canopy_tex.get(style, {})
	if no_canopy or c.size() < 2:
		mat.set_shader_parameter("canopy_on", 0.0)
		return
	mat.set_shader_parameter("canopy_albedo", c["canopy_albedo"])
	mat.set_shader_parameter("canopy_normal", c["canopy_normal"])
	mat.set_shader_parameter("canopy_on", 1.0)
	if man.has("canopy"):
		mat.set_shader_parameter("canopy_metres", 
			float(man["canopy"].get("metres", 6.0)))

	for k: String in ["canopy", "canopy_far"]:
		var lean: Array = (man.get(k, {}) as Dictionary).get("lean", [])
		var lx: = Vector3.ZERO
		var ly: = Vector3.ZERO
		if not old_canopy_lean:
			for i in mini(lean.size(), 3):
				lx[i] = float(lean[i][0])
				ly[i] = float(lean[i][1])
		var pre: = "canopy_far_lean_" if k == "canopy_far" else "canopy_lean_"
		mat.set_shader_parameter(pre + "x", lx)
		mat.set_shader_parameter(pre + "y", ly)

	var far_on: = c.has("canopy_far_albedo") and c.has("canopy_far_normal")
	mat.set_shader_parameter("canopy_macro_on", 1.0 if far_on else 0.0)
	if far_on:
		mat.set_shader_parameter("canopy_macro_albedo", c["canopy_far_albedo"])
		mat.set_shader_parameter("canopy_macro_normal", c["canopy_far_normal"])
		if man.has("canopy_far"):
			mat.set_shader_parameter("canopy_macro_metres", 
				float(man["canopy_far"].get("metres", 24.0)))





func _bind_rank(map_seed: int, half: float) -> void :
	if not has_canopy():
		return
	GrassRank.build(map_seed, half)
	for m: ShaderMaterial in [mat_ground, mat_sand, mat_skirt]:
		if m == null:
			continue
		m.set_shader_parameter("canopy_rank", GrassRank.texture())


		m.set_shader_parameter("canopy_rank_on", 0.0 if Autumn.on else 1.0)
		m.set_shader_parameter("canopy_rank_half", GrassRank.half())
		m.set_shader_parameter("canopy_rank_band", Autumn.RANK_BAND if Autumn.on else GrassRank.band)



func has_canopy() -> bool:
	return not no_canopy and (_canopy_tex.get(style, {}) as Dictionary).size() >= 2





func has_grass_skirt() -> bool:

	if Autumn.on:
		return false
	return has_canopy() and not no_grass_skirt\
	and RenderingServer.get_current_rendering_method() != "gl_compatibility"











const EAST_DIR: = "res://Assets/Terrain/EastSnow/"
const EAST_KEYS: = ["ground_albedo", "ground_normal", "ground_orm", "sand_albedo", "sand_normal"]

var east_paths_laid: = 0

static var east_ground_off: bool = UserArgs.args.has("--noeastground")


static var old_east_far: bool = UserArgs.args.has("--oldeastfar")


func _east() -> bool:
	return style == MatchConfig.Style.SNOW and REAL_EAST.on and not east_ground_off\
	and ResourceLoader.exists(EAST_DIR + "sand_albedo.png")


func _east_apply(mat: ShaderMaterial) -> void :
	var sh: = _east_shader()
	if sh != null:
		mat.shader = sh



	_pre_east.clear()
	for k: String in EAST_KEYS:
		var path: String = EAST_DIR + k + ".png"
		if ResourceLoader.exists(path):
			_pre_east[k] = mat.get_shader_parameter(k)
			mat.set_shader_parameter(k, load(path))

	for k: String in ["road_albedo", "road_normal"]:
		var rp: String = EAST_DIR + k + ".png"
		if ResourceLoader.exists(rp):
			mat.set_shader_parameter("east_" + k, load(rp))
	var mp: = EAST_DIR + "east_ground.json"
	if FileAccess.file_exists(mp):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(mp))
		if parsed is Dictionary and parsed.get("ground_uniforms") is Dictionary:
			for k: String in (parsed["ground_uniforms"] as Dictionary):
				if not k.begins_with("east_"):
					_pre_east[k] = mat.get_shader_parameter(k)
			_uniforms(mat, parsed["ground_uniforms"])


func _east_shader() -> Shader:


	if EastTowns.active():
		if _east_towns_deck == null:
			var tc: = (load("res://shaders/desert_ground.gdshader") as Shader).code
			var tl: = tc.find("\n", tc.find(";", tc.find("render_mode")))
			_east_towns_deck = Shader.new()
			_east_towns_deck.code = tc.substr(0, tl + 1) + "#define EAST_GROUND\n#define EAST_TOWNS\n" + tc.substr(tl + 1)
		return _east_towns_deck
	if _east_deck == null:
		var code: = (load("res://shaders/desert_ground.gdshader") as Shader).code
		var nl: = code.find("\n", code.find(";", code.find("render_mode")))
		_east_deck = Shader.new()
		_east_deck.code = code.substr(0, nl + 1) + "#define EAST_GROUND\n" + code.substr(nl + 1)
	return _east_deck








const EAST_PATH_RANGE: = 4.0






const EAST_TOWNS_MOST: = 12


func _east_towns(vp) -> void :
	if not (EastTowns.active() and vp is OneMapPlan):
		return
	var list: Array[Vector4] = []
	if true:
		for st: Array in (vp as OneMapPlan).stamps:
			if list.size() >= EAST_TOWNS_MOST:
				break
			var v: VillagePlan = st[0]
			var c: Vector2 = (st[1] as Vector2) + v.centre
			list.append(Vector4(c.x, c.y, v.radius, 0.0))
	var arr: Array[Vector4] = list.duplicate()
	while arr.size() < EAST_TOWNS_MOST:
		arr.append(Vector4.ZERO)
	mat_ground.set_shader_parameter("east_towns", arr)
	mat_ground.set_shader_parameter("east_towns_n", list.size())


	if EAST_COUNTRY.on():
		for k: String in EAST_COUNTRY.FIELDS:
			mat_ground.set_shader_parameter(k, EAST_COUNTRY.FIELDS[k])


func _east_paths(half: float) -> void :
	var ar: = get_parent()
	if ar == null:
		return
	var plan = ar.get("plan")
	var vp = plan.get("farm") if plan != null else null
	if vp == null or not (vp.get("plots") is Array):
		return

	if vp.get("centre") is Vector2:
		mat_ground.set_shader_parameter("east_town_c", vp.centre)
		mat_ground.set_shader_parameter("east_town_r", float(vp.get("radius")))
	_east_towns(vp)
	var doors: Array[Vector2] = []
	var bl = ar.get("buildings")
	if bl is Array and ResourceLoader.exists(VH_KIT):
		var kit = load(VH_KIT)
		for b in bl:
			if b == null or not is_instance_valid(b) or b.get("is_vhouse") != true:
				continue
			for sd: Dictionary in kit.steps(b):
				doors.append((sd["rect"] as Rect2).get_center())
	var segs: Array[PackedVector2Array] = []
	var yard_ways: = 0


	var spots: Array = []



	var fences: Array[PackedVector2Array] = []
	var vd = ar.get("village")
	if vd != null and is_instance_valid(vd):
		var runs = vd.get("_runs")
		if runs is Array:
			for r in runs:
				fences.append(PackedVector2Array([r.a, r.b]))
		var sw = vd.get("walls")
		if sw != null and is_instance_valid(sw) and sw.get("walls") is Array:
			for w in sw.walls:
				if int(w.kind) != 5:
					fences.append(PackedVector2Array([w.a, w.b]))
	for p in vp.plots:
		var pd = p.get("dress")
		if pd == null or int(pd.get("gate_kind")) == 0:
			continue
		var gp: Vector2 = pd.gate_pos
		var fr: Vector2 = p.front
		segs.append(PackedVector2Array([gp, gp + fr * 9.0]))
		var rect: Rect2 = (p.rect as Rect2).grow(1.5)
		var door: = Vector2.INF
		for d in doors:
			if rect.has_point(d) and d.distance_to(gp) < door.distance_to(gp):
				door = d
		var hs: Vector2 = pd.house_size
		if door.x == INF and hs.length() > 0.1:
			door = (pd.house_xf as Transform2D).origin + fr * (hs.y * 0.5 + 0.6)
		if door.x == INF:
			continue
		var hr: Array = pd.house_rects
		_east_walk(segs, gp, door, hr)
		spots.append([door, 0.6])
		spots.append([gp, 0.4])


		var kept: Array = (pd.keep_out as Array).duplicate()
		kept.sort_custom( func(ra: Rect2, rb: Rect2) -> bool:
			return ra.get_center().distance_squared_to(door) < rb.get_center().distance_squared_to(door))
		for k in mini(kept.size(), 3):
			var kr: Rect2 = (kept[k] as Rect2).grow(0.4)
			var to: = Vector2(clampf(door.x, kr.position.x, kr.end.x), clampf(door.y, kr.position.y, kr.end.y))
			if to.distance_to(door) < 35.0:
				_east_walk(segs, door, to, hr)
				spots.append([to, 0.9])
				yard_ways += 1
	if segs.is_empty() and fences.is_empty():
		print("[eastground] footpaths: none (%d yards)" % (vp.plots as Array).size())
		return
	var t0: = Time.get_ticks_usec()
	var n: = mini(int(ceil(half * 2.0 / 0.4)), 2048)
	var mpp: = half * 2.0 / float(n)
	var data: = PackedByteArray()
	data.resize(n * n * 2)
	data.fill(255)


	var all_segs: Array = []
	var fence_m: = 0.0
	for k in 2:
		for s: PackedVector2Array in (segs if k == 0 else fences):
			var sl: float = s[0].distance_to(s[1])
			if k == 1:
				fence_m += sl
			var cut: = maxi(1, ceili(sl / 3.0))
			for j in cut:
				all_segs.append([PackedVector2Array([s[0].lerp(s[1], float(j) / cut), s[0].lerp(s[1], float(j + 1) / cut)]), k, 0.0])
	for sp: Array in spots:
		all_segs.append([PackedVector2Array([sp[0], sp[0]]), 0, sp[1]])
	for sc: Array in all_segs:
		var s: PackedVector2Array = sc[0]
		var ch: int = sc[1]
		var extra: float = sc[2]
		var a: Vector2 = s[0]
		var b: Vector2 = s[1]
		var reach: = EAST_PATH_RANGE + extra
		var x0: = clampi(int((minf(a.x, b.x) - reach + half) / mpp), 0, n - 1)
		var x1: = clampi(int((maxf(a.x, b.x) + reach + half) / mpp), 0, n - 1)
		var y0: = clampi(int((minf(a.y, b.y) - reach + half) / mpp), 0, n - 1)
		var y1: = clampi(int((maxf(a.y, b.y) + reach + half) / mpp), 0, n - 1)
		for y in range(y0, y1 + 1):
			var wz: = - half + (float(y) + 0.5) * mpp
			for x in range(x0, x1 + 1):
				var w: = Vector2( - half + (float(x) + 0.5) * mpp, wz)
				var d: = maxf(Geometry2D.get_closest_point_to_segment(w, a, b).distance_to(w) - extra, 0.0)
				if d < EAST_PATH_RANGE:
					var v: = int(d / EAST_PATH_RANGE * 255.0)
					var i: = (y * n + x) * 2 + ch
					if v < data[i]:
						data[i] = v
	print("[eastground] footpaths: %d segments from %d yards, %d doors, %d to the sheds, %d trampled spots; drifts along %d fences and walls (%.0f m); %.0f ms"
		%[segs.size(), (vp.plots as Array).size(), doors.size(), yard_ways, spots.size(), fences.size(), fence_m, 
		(Time.get_ticks_usec() - t0) / 1000.0])
	var img: = Image.create_from_data(n, n, false, Image.FORMAT_RG8, data)
	mat_ground.set_shader_parameter("east_path_sdf", ImageTexture.create_from_image(img))
	mat_ground.set_shader_parameter("east_path_range", EAST_PATH_RANGE)
	mat_ground.set_shader_parameter("east_path_on", 1.0)
	east_paths_laid = segs.size()




static func _east_walk(segs: Array[PackedVector2Array], a: Vector2, b: Vector2, rects: Array) -> void :
	if rects.is_empty():
		segs.append(PackedVector2Array([a, b]))
		return
	var box: Rect2 = rects[0]
	for r: Rect2 in rects:
		box = box.merge(r)
	var inner: = box.grow(-0.2)
	if not _east_crosses(inner, a, b):
		segs.append(PackedVector2Array([a, b]))
		return
	var g: = box.grow(1.0)
	var cs: Array[Vector2] = [g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)]
	var best: = PackedVector2Array()
	var bl: = INF
	for start in 4:
		for dir: int in [1, -1]:
			var pts: = PackedVector2Array([a])
			var l: = 0.0
			var cur: = a
			var i: = start
			for step in 4:
				var c: Vector2 = cs[i]
				if _east_crosses(inner, cur, c):
					break
				pts.append(c)
				l += cur.distance_to(c)
				cur = c
				if not _east_crosses(inner, cur, b):
					l += cur.distance_to(b)
					if l < bl:
						bl = l
						best = pts.duplicate()
						best.append(b)
					break
				i = posmod(i + dir, 4)
	if best.size() < 2:
		return
	for j in best.size() - 1:
		segs.append(PackedVector2Array([best[j], best[j + 1]]))



static func _east_crosses(r: Rect2, p: Vector2, q: Vector2) -> bool:
	for i in range(1, 16):
		if r.has_point(p.lerp(q, i / 16.0)):
			return true
	return false


func _foot_shader() -> Shader:
	if _foot_deck == null:
		var code: = (load("res://shaders/desert_ground.gdshader") as Shader).code
		var nl: = code.find("\n", code.find(";", code.find("render_mode")))
		_foot_deck = Shader.new()
		_foot_deck.code = code.substr(0, nl + 1) + "#define WALL_FOOT\n" + code.substr(nl + 1)
	return _foot_deck









func _skirt_shader() -> Shader:
	if _skirt_deck == null:
		var code: = (load("res://shaders/desert_ground.gdshader") as Shader).code
		var at: = code.find("render_mode")
		var semi: = code.find(";", at) if at >= 0 else -1
		var nl: = code.find("\n", semi) if semi >= 0 else -1
		if nl < 0:
			push_error("GroundStyle: no render_mode line in the deck shader; no grass skirts")
			return null
		_skirt_deck = Shader.new()
		_skirt_deck.code = code.substr(0, semi) + ", depth_draw_always"\
		+ code.substr(semi, nl + 1 - semi) + "#define CANOPY_SKIRT\n" + code.substr(nl + 1)
	return _skirt_deck








func far_material() -> ShaderMaterial:
	if mat_ground == null:
		return null
	if _far_deck == null:
		var code: = (load("res://shaders/desert_ground.gdshader") as Shader).code
		var at: = code.find("render_mode")
		var semi: = code.find(";", at) if at >= 0 else -1
		var nl: = code.find("\n", semi) if semi >= 0 else -1
		if nl < 0:
			push_error("GroundStyle: no render_mode line in the deck shader; no far ground")
			return null
		_far_deck = Shader.new()
		_far_deck.code = code.substr(0, nl + 1) + "#define FAR_GROUND\n" + code.substr(nl + 1)
	var m: = mat_ground.duplicate() as ShaderMaterial
	m.shader = _far_deck


	if not old_east_far:
		for k: String in _pre_east:
			m.set_shader_parameter(k, _pre_east[k])
	for k: String in FAR_CLEARED:
		m.set_shader_parameter(k, null)



	for k: String in FAR_GATES:
		m.set_shader_parameter(k, 0.0)
	Weather.bind(m)
	return m


func _bind(mat: ShaderMaterial, keys: Array) -> void :
	var set_: = _my_tex()
	for k in keys:
		if set_.has(k):
			mat.set_shader_parameter(k, set_[k])








func _uniforms(mat: ShaderMaterial, vals: Dictionary) -> void :
	for k: String in vals:
		mat.set_shader_parameter(k, vals[k])
