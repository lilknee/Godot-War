class_name ExplosionPreset
extends Resource














@export_group("Burst flipbook")



















@export var sheet_paths: PackedStringArray = [




























	"res://Assets/Explosions/baked/exp_ue_punchy_1.png", 
	"res://Assets/Explosions/baked/exp_ue_hot_1.png", 
	"res://Assets/Explosions/baked/exp_ue_wisp_1.png", 
	"res://Assets/Explosions/baked/exp_ue_std_1.png", 











	"res://Assets/Explosions/baked/exp_ue_iso_1.png", 












	"res://Assets/Explosions/baked/exp_ue_flash_1.png", 
	"res://Assets/Explosions/baked/exp_ue_snap_1.png", 
	"res://Assets/Explosions/baked/exp_ue_jet_1.png", 






















	"res://Assets/Explosions/baked/exp_ue_squat_1.png", 
	"res://Assets/Explosions/baked/exp_ue_spark_1.png", 
	"res://Assets/Explosions/baked/exp_ue_cinder_1.png", 
]

@export var sheet_cols: = 8
@export var sheet_rows: = 8




























@export var sheet_ease: = 1.0


@export var burst_time: = 3.2












@export var burst_size: = 8.6








@export var burst_lift: = 0.2

@export var fire_energy: = 1.9





















@export var smoke_tint: = Color(0.975, 0.962, 0.945)
@export var smoke_density: = 1.0



@export var alpha_lift: = 0.5

@export_group("Dispersal")






@export var dissolve_soft: = 0.6

@export var dissolve_noise: = 0.75

@export var dissolve_scale: = 6.0




@export var edge_noise: = 0.5
@export var edge_scale: = 26.0


@export var shade_noise: = 0.22
@export var shade_scale: = 5.0














@export var soft_dist: = 0.0


@export var burst_roll: = 0.35

@export_group("Flash")
@export var flash_energy: = 36.0
@export var flash_range: = 26.0
@export var flash_time: = 0.26
@export var flash_color: = Color(1.0, 0.82, 0.5)







@export var pop_enabled: = true
@export var pop_energy: = 55.0
@export var pop_range: = 28.0
@export var pop_time: = 0.1
@export var pop_color: = Color(1.0, 0.94, 0.82)






@export var pop_hold: = 0.035














@export var flash_shadows: = true


@export var flash_shadow_range: = 42.0


@export var flash_shadow_max: = 3







@export var flash_glow_time: = 1.8

@export var flash_glow_level: = 0.36

@export_group("Lingering smoke")





@export var smoke_enabled: = true



@export var smoke_impact: = true

















@export var smoke_impact_size: = 1.05


@export var smoke_impact_lift: = 0.16
























@export var smoke_impact_prewarm: = 1.8












@export var smoke_delay: = 0.15
@export var smoke_count: = 34

























@export var smoke_life: = 16.0









@export var smoke_life_spread: = 0.42
















@export var smoke_bloom: = 2.6


@export var smoke_emit_time: = 0.9




@export var smoke_start_size: = 1.0
@export var smoke_end_size: = 2.6








@export var smoke_match: = 0.62










@export var smoke_fill_ref: = 0.93


















@export_range(0.0, 1.0) var plate_seat_follow: = 1.0




@export var smoke_drift: = Vector3(0.72, 0.86, -0.5)
@export var smoke_speed_min: = 1.1
@export var smoke_speed_max: = 3.1









@export var smoke_color: = Color(0.166, 0.148, 0.121)
@export var smoke_opacity: = 0.63

@export_group("Ground dust")








@export var dust_enabled: = false
@export var dust_count: = 30
@export var dust_life: = 5.5
@export var dust_speed: = 6.5
@export var dust_size: = 0.9
@export var dust_end_size: = 3.4
@export var dust_color: = Color(0.46, 0.39, 0.31)
@export var dust_opacity: = 0.34






@export_group("Blast smoke")








@export var blast_smoke_enabled: = true








@export var blast_smoke_conceal: = true





@export var blast_smoke_count: = 26



@export var blast_smoke_pool: = 5

@export var blast_smoke_opacity: = 0.7






















@export var blast_smoke_surge_color: = Color(0.324, 0.289, 0.236)
@export var blast_smoke_body_color: = Color(0.236, 0.21, 0.172)
@export var blast_smoke_crown_color: = Color(0.34, 0.303, 0.248)
@export var blast_smoke_jet_color: = Color(0.39, 0.348, 0.284)

@export_group("Chunks")











@export var chunk_enabled: = true
@export var chunk_count: = 62
@export var chunk_life: = 3.4



@export var chunk_speed_min: = 5.0
@export var chunk_speed_max: = 13.0


@export var chunk_spread: = 48.0
@export var chunk_gravity: = 26.0

@export var chunk_size_min: = 0.09
@export var chunk_size_max: = 0.24
@export var chunk_spin: = 900.0

@export var chunk_color: = Color(0.3, 0.25, 0.2)

@export var chunk_ember: = 0.22
@export var chunk_ember_color: = Color(1.0, 0.45, 0.12)

@export_group("Crater")

















@export var crater_enabled: = false





@export var crater_albedo_paths: PackedStringArray = []


@export var crater_normal_paths: PackedStringArray = []


@export var crater_size: = 7.4
@export var crater_size_jitter: = 0.22


@export var crater_depth: = 0.6
@export var crater_opacity: = 0.95





@export var crater_hold: = 90.0
@export var crater_fade: = 12.0

@export var crater_max: = 24










@export var scar_enabled: = true





@export var scar_of_plate: = 0.25









@export var scar_spread: = 1.6



@export var scar_min: = 1.0
@export var scar_max: = 9.0




func scar_radius(size: float) -> float:
	return clampf(crater_size * scar_of_plate * pow(maxf(size, 0.01), scar_spread), 
		scar_min, scar_max)








func scar_develop(radius: float) -> float:
	return clampf((radius - 1.6) / 3.6, 0.2, 1.0)

@export_group("Vehicle burst")












@export var vehicle_sheet_paths: PackedStringArray = [







	"res://Assets/Explosions/baked/exp_ue_dense_1.png", 
	"res://Assets/Explosions/baked/exp_ue_sooty_1.png", 
	"res://Assets/Explosions/baked/exp_ue_billow_1.png", 










	"res://Assets/Explosions/baked/exp_ue_ember_1.png", 
	"res://Assets/Explosions/baked/exp_ue_earth_1.png", 














	"res://Assets/Explosions/baked/exp_ue_roll_1.png", 
	"res://Assets/Explosions/baked/exp_ue_smoulder_1.png", 
]





@export var vehicle_size: = 11.0





@export var vehicle_lift: = 0.2




























@export var vehicle_shadow_max: = 4
@export var vehicle_shadow: = true


@export var vehicle_shadow_reach: = 2.2

@export_group("Bomb burst")

















@export var bomb_sheet_paths: PackedStringArray = [









	"res://Assets/Explosions/baked/exp_ue_wide_1.png", 
	"res://Assets/Explosions/baked/exp_ue_plume_1.png", 
	"res://Assets/Explosions/baked/exp_ue_lazy_1.png", 






	"res://Assets/Explosions/baked/exp_ue_stalk_1.png", 












	"res://Assets/Explosions/baked/exp_ue_bloom_1.png", 
]




@export var bomb_burst_size: = 12.6







@export var bomb_lift: = 0.27

















@export var bomb_speed_fast: = 1.5
@export var bomb_speed_mid: = 1.15
@export var bomb_speed_late: = 0.6
@export var bomb_speed_fast_end: = 1.35
@export var bomb_speed_mid_end: = 3.4

@export_group("Layered plates")



















































@export var xg_grenade_sheet_paths: PackedStringArray = [
	"res://Assets/Explosions/baked/exp_xg_std_firerise_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_morefire_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_pillar_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_mushroom_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_earthfire_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_blackspiky_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_widecap_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_dustskirt_1.png", 
	"res://Assets/Explosions/baked/exp_xg_tank_clods_1.png", 
]



@export var xg_rocket_sheet_paths: PackedStringArray = [
	"res://Assets/Explosions/baked/exp_xg_std_firerise_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_morefire_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_pillar_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_mushroom_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_earthfire_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_blackspiky_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_widecap_1.png", 
	"res://Assets/Explosions/baked/exp_xg_std_dustskirt_1.png", 
	"res://Assets/Explosions/baked/exp_xg_tank_clods_1.png", 
	"res://Assets/Explosions/baked/exp_xg_tank_firespikes_1.png", 
]








@export var xg_shell_sheet_paths: PackedStringArray = [
	"res://Assets/Explosions/baked/exp_xg_tank_clods_1.png", 
	"res://Assets/Explosions/baked/exp_xg_tank_fireplume_1.png", 
	"res://Assets/Explosions/baked/exp_xg_tank_firespikes_1.png", 



	"res://Assets/Explosions/baked/exp_xg_tank_palesmoke_1.png", 




	"res://Assets/Explosions/baked/exp_xg_tank_v2round_1.png", 
]




@export var xg_wreck_sheet_paths: PackedStringArray = [
	"res://Assets/Explosions/baked/exp_xg_wreck_brewup_1.png", 
	"res://Assets/Explosions/baked/exp_xg_wreck_inferno_1.png", 
	"res://Assets/Explosions/baked/exp_xg_wreck_cookoff_1.png", 
	"res://Assets/Explosions/baked/exp_xg_wreck_fuelsplash_1.png", 
	"res://Assets/Explosions/baked/exp_xg_wreck_doubleblast_1.png", 
	"res://Assets/Explosions/baked/exp_xg_wreck_tongues_1.png", 







	"res://Assets/Explosions/baked/exp_xg_wreck_comets_1.png", 
]






@export var xg_bomb_sheet_paths: PackedStringArray = [
	"res://Assets/Explosions/baked/exp_xg_hq_surge_1.png", 
	"res://Assets/Explosions/baked/exp_xg_hq_flare_1.png", 


	"res://Assets/Explosions/baked/exp_xg_hq_mushroom_1.png", 
	"res://Assets/Explosions/baked/exp_xg_hq_pillar_1.png", 
]




@export var xg_grad_sheet_paths: PackedStringArray = [
	"res://Assets/Explosions/baked/exp_xg_tank_clods_1.png", 
	"res://Assets/Explosions/baked/exp_xg_tank_fireplume_1.png", 
	"res://Assets/Explosions/baked/exp_xg_tank_firespikes_1.png", 
]



@export var xg_hind_sheet_paths: PackedStringArray = [
	"res://Assets/Explosions/baked/exp_xg_tank_clods_1.png", 
	"res://Assets/Explosions/baked/exp_xg_tank_fireplume_1.png", 
	"res://Assets/Explosions/baked/exp_xg_tank_firespikes_1.png", 
]







@export var xg_room_sheet_paths: PackedStringArray = [
	"res://Assets/Explosions/baked/exp_xg_room_darkpuff_1.png", 
	"res://Assets/Explosions/baked/exp_xg_room_dustburst_1.png", 
	"res://Assets/Explosions/baked/exp_xg_room_billows_1.png", 
]

@export_range(0.2, 2.0, 0.01) var xg_room_scale: = 1.0

@export_range(0.5, 2.0, 0.01) var xg_room_rocket: = 1.15

@export_range(0.02, 1.5, 0.01) var room_feather: = 0.32

@export_range(0.1, 1.0, 0.01) var room_flash: = 0.45


@export_range(0.0, 1.0, 0.01) var xg_solo_share: = 0.3




@export_range(0.0, 1.0, 0.01) var xg_under_smoke: = 0.3


@export_range(0.0, 1.0, 0.01) var xg_under_fire: = 0.8



@export_range(0.0, 0.5, 0.01) var xg_under_tail_lead: = 0.08





@export_range(0.0, 0.5, 0.01) var xg_sort_offset: = 0.15



@export_range(0.5, 2.0, 0.01) var xg_partner_fit: = 1.1





































@export_range(0.05, 1.0, 0.001) var xg_scale_grenade: = 0.7
@export_range(0.05, 1.0, 0.001) var xg_scale_rocket: = 0.7










@export_range(0.05, 2.0, 0.001) var xg_scale_shell: = 0.706



@export_range(0.05, 1.0, 0.001) var xg_scale_vehicle: = 0.923
@export_range(0.05, 2.0, 0.001) var xg_scale_grad: = 0.4645


@export_range(0.05, 1.0, 0.001) var xg_scale_grad_bomb: = 0.1305
@export_range(0.05, 2.0, 0.001) var xg_scale_hind: = 0.872
@export_range(0.05, 1.0, 0.001) var xg_scale_bomb: = 0.29
@export_range(0.05, 1.0, 0.001) var xg_scale_heavy: = 0.29
@export_range(0.05, 1.0, 0.001) var xg_scale_air_bomb: = 0.29





@export_range(0.05, 1.0, 0.001) var xg_scale_air_bomb_snow: = 0.311







@export var xg_snow_pair: = true









@export_range(0.0, 1.0, 0.01) var heavy_mix_share: = 0.4



@export_range(0.5, 2.0, 0.01) var heavy_mix_size: = 1.2







@export var xg_small_alone: = true







@export var xg_blend_all: = false


@export_range(0.0, 1.0, 0.01) var xg_pm_srgb: = 1.0

@export_range(0.0, 1.0, 0.01) var xg_opacity: = 0.99

@export_range(0.0, 0.2, 0.005) var xg_border_feather: = 0.03


@export_range(0.0, 1.0, 0.01) var xg_feather: = 0.6


@export_range(0.05, 1.0, 0.01) var xg_feather_body: = 0.7

@export_range(0.0, 1.0, 0.01) var xg_sheet_aa: = 1.0


@export_range(0.0, 2.0, 0.01) var xg_sharpen: = 1.2


@export_range(-1.0, 0.5, 0.005) var xg_small_roll: = 0.06



@export_range(0.0, 60.0, 0.5) var xg_contact_ref: = 24.0







@export_range(0.1, 1.0, 0.01) var xg_small_scar: = 0.5



@export var xg_small_masonry: = false


@export var xg_small_column: = false


@export var xg_shell_alone: = true






@export var xg_wreck_alone: = true







@export var xg_linger: = true






@export_range(0.0, 0.95, 0.01) var xg_linger_at: = 0.0


@export_range(0.1, 3.0, 0.05) var xg_linger_fade_in: = 0.8
@export_range(0.0, 20.0, 0.1) var xg_linger_hold: = 4.5
@export_range(0.5, 10.0, 0.1) var xg_linger_fade: = 3.0

@export_range(0.2, 3.0, 0.01) var xg_linger_size: = 0.85
@export_range(0.0, 1.0, 0.01) var xg_linger_opacity: = 0.6



@export var xg_linger_color: = Color(0.5, 0.46, 0.42)

@export_range(2, 40) var xg_linger_count: = 20












@export var heavy_linger: = true
@export_range(0.1, 6.0, 0.1) var heavy_linger_fade_in: = 1.2
@export_range(0.0, 15.0, 0.1) var heavy_linger_hold: = 6.0
@export_range(0.5, 10.0, 0.1) var heavy_linger_fade: = 5.0

@export_range(0.2, 3.0, 0.01) var heavy_linger_size: = 0.8


@export_range(4, 60) var heavy_linger_count: = 40


@export var heavy_linger_color: = Color(0.4, 0.375, 0.35)
@export_range(0.0, 1.0, 0.01) var heavy_linger_opacity: = 0.65




@export_range(0.0, 0.4, 0.01) var xg_size_jitter: = 0.1






@export_range(0.0, 0.95, 0.01) var xg_handoff: = 0.64








@export var xg_impact_puff: = false

















@export var xg_clean: = true


@export_range(0.0, 1.5, 0.01) var xg_prelit_level: = 0.8
@export_range(0.0, 1.0, 0.01) var xg_edge_wrap: = 0.6

@export_range(0.0, 6.0, 0.1) var xg_edge_wrap_lod: = 2.5



@export_range(0.0, 1.0, 0.01) var xg_ground_tint: = 0.5
@export_range(0.01, 0.5, 0.005) var xg_ground_tint_height: = 0.14


@export_range(0.0, 0.2, 0.005) var xg_ground_feather: = 0.035


@export var ground_dust_color: = Color(0.8, 0.7, 0.54)




@export var xg_blast_smoke: = false





@export var xg_skirt: = false
@export_range(4, 160) var xg_skirt_count: = 96

@export_range(0.02, 1.0, 0.01) var xg_skirt_radius: = 0.13
@export_range(0.0, 2.0, 0.01) var xg_skirt_speed: = 0.34

@export_range(0.02, 0.6, 0.01) var xg_skirt_puff: = 0.12
@export_range(0.0, 1.0, 0.01) var xg_skirt_alpha: = 0.42

@export_range(0.0, 10.0, 0.1) var xg_skirt_linger: = 1.2


@export var xg_light: = true
@export var xg_light_color: = Color(1.0, 0.56, 0.26)
@export_range(0.0, 30.0, 0.1) var xg_light_energy: = 2.6

@export_range(0.1, 3.0, 0.01) var xg_light_range: = 0.75
@export_range(0.2, 12.0, 0.1) var xg_light_time: = 3.4





@export var xg_ground_shadow: = true



@export var ground_shadow_shade: = Color(0.24, 0.2, 0.19)





@export_range(0.0, 1.0, 0.01) var xg_shadow_opacity: = 0.7





@export_range(0.0, 1.5, 0.01) var xg_depth: = 1.0


@export_range(0.0, 4.0, 0.05) var xg_contact_height: = 1.5


@export_range(0.0, 1.0, 0.01) var xg_contact_ragged: = 0.6
@export_range(0.1, 5.0, 0.05) var xg_contact_noise: = 0.9



@export_range(0.0, 1.0, 0.01) var xg_ground_ao: = 0.5
@export_range(0.0, 1.0, 0.01) var xg_contact_smoke: = 0.8




@export var xg_grad_alone: = true


















@export_range(0.0, 1.0, 0.01) var xg_dark_lift: = 0.1
const XG_DARK_LIFT_DESERT: = 0.1

@export_group("Smoke grenade plates")















@export var smoke_sheet_paths: PackedStringArray = [
	"res://Assets/Explosions/baked/exp_xg_hq_smoke_1.png", 
	"res://Assets/Explosions/baked/exp_xg_hq_smoke_2.png", 
	"res://Assets/Explosions/baked/exp_xg_hq_smoke_3.png", 
	"res://Assets/Explosions/baked/exp_xg_hq_smoke_4.png", 
	"res://Assets/Explosions/baked/exp_xg_hq_smoke_5.png", 
]


@export var smoke_plates: = true


@export_range(0.25, 3.0, 0.01) var smoke_plate_scale: = 1.0



@export_range(0.5, 1.0, 0.01) var smoke_plate_tail: = 0.96




@export_range(0.0, 3.0, 0.01) var smoke_contact_height: = 0.35



@export_range(0.0, 1.0, 0.01) var smoke_contact_smoke: = 0.2





@export_range(0.0, 4.0, 0.05) var smoke_deck_veil_h: = 1.2












@export_range(0.0, 6.0, 0.05) var smoke_grow_time: = 2.0
@export_range(0.01, 1.0, 0.01) var smoke_grow_from: = 0.04





@export_range(0.0, 1.0, 0.01) var smoke_feather: = 0.0






@export var smoke_plate_tint: = Color(0.78, 0.78, 0.79)





@export_range(0.0, 0.4, 0.01) var smoke_vary_size: = 0.15
@export_range(0.0, 0.2, 0.01) var smoke_vary_bright: = 0.05
@export_range(0.1, 4.0, 0.05) var smoke_feather_r0: = 1.0
@export_range(0.0, 6.0, 0.05) var smoke_feather_rate: = 1.3

@export_group("Heavy artillery finish")




@export var heavy_edge_noise: = 0.82
@export var heavy_edge_scale: = 31.0


@export var heavy_edge_tear: = 0.92



@export var heavy_top_mask: = 1.0
@export var heavy_top_content: = 65.0 / 256.0
@export var heavy_top_jag: = 0.076
@export var heavy_top_feather: = 0.038
@export var heavy_top_scale: = 7.2
@export var heavy_top_start: = 0.22
@export var heavy_shade_noise: = 0.34
@export var heavy_shade_scale: = 4.2
@export var heavy_dissolve_soft: = 0.72
@export var heavy_dissolve_noise: = 0.96
@export var heavy_dissolve_scale: = 4.4




@export var heavy_handoff_tint: = Color(0.433, 0.452, 0.47)
@export var heavy_handoff_start: = 0.5





@export var heavy_smoke_match: = 0.89




@export var heavy_smoke_particle_fit: = 1.45





@export var heavy_smoke_lift: = 0.08



@export_range(0.0, 0.95, 0.01) var heavy_handoff_time: = 0.6




@export var heavy_handoff_prewarm: = 3.5




@export var heavy_ground_smoke_scale: = 0.94




@export var heavy_ground_smoke_hold: = 2.2

@export_group("Heavy artillery shockwave")
@export var heavy_shock_enabled: = true

@export var heavy_shock_reach: = 2.15
@export var heavy_shock_life: = 1.55
@export var heavy_shock_strength: = 1.08
@export var heavy_shock_dust_color: = Color(0.34, 0.315, 0.275)

@export_group("Air bomb shockwave")




@export var air_bomb_shock_enabled: = true
@export var air_bomb_shock_reach: = 2.6
@export var air_bomb_shock_life: = 2.1
@export var air_bomb_shock_strength: = 1.35
@export var air_bomb_shock_dust_color: = Color(0.36, 0.33, 0.285)
@export var air_bomb_dome_enabled: = true
@export var air_bomb_dome_radius: = 58.0
@export var air_bomb_dome_life: = 0.95
@export var air_bomb_dome_strength: = 1.0

@export_group("Armoured impact shockwave")



@export var armour_shock_enabled: = true
@export var armour_shock_reach: = 1.58
@export var armour_shock_life: = 1.02
@export var armour_shock_strength: = 0.72
@export var armour_shock_dust_color: = Color(0.31, 0.292, 0.265)

@export_group("Rocket-artillery shockwave")































@export var rocket_shock_enabled: = true





















@export var rocket_shock_reach: = 1.86
@export var rocket_shock_life: = 0.71
@export var rocket_shock_strength: = 1.55



@export var rocket_shock_dust_color: = Color(0.29, 0.25, 0.205)

@export_group("Shockwave")









@export var shock_enabled: = false
@export var shock_sheet: = ""


@export var shock_ring_sheet: = ""



@export var shock_size: = 19.0


@export var shock_lift: = 0.06
@export var shock_energy: = 1.25
@export var shock_opacity: = 0.85

@export_group("Debris")







@export var debris_enabled: = false
@export var debris_sheet: = ""
@export var debris_size: = 17.0
@export var debris_lift: = 0.3
@export var debris_energy: = 1.0
@export var debris_opacity: = 1.0


@export var debris_roll: = 1.2

@export_group("Blast shadow")

















@export var shadow_enabled: = true


@export var shadow_size: = 1.15










@export var shadow_opacity: = 0.5

@export var shadow_lift: = 0.04


















@export var shadow_offset: = 1.12























@export_range(-180.0, 180.0, 1.0) var shadow_turn: = 0.0






























@export_range(-180.0, 180.0, 1.0) var shadow_spin: = 41.0
const SHADOW_SPIN_WINTER: = 107.0












@export_range(-1.0, 4.0, 0.01) var shadow_stretch: = -1.0


















@export var shadow_anchor: = 0.02














@export var smoke_shadow: = true




@export var smoke_shadow_size: = 1.55


@export var smoke_shadow_grow: = 2.1











@export var smoke_shadow_opacity: = 0.27


@export var smoke_shadow_lift: = 0.06



















@export var smoke_shadow_rise: = 0.07



@export var smoke_shadow_wane: = 0.3
























@export_range(0.2, 1.0, 0.01) var smoke_shadow_life: = 0.52

@export_group("Weapon tiers")










































@export var grenade_size: = 1.15
@export var grenade_speed: = 1.55
@export var grenade_punch: = 1.25
@export var grenade_tail: = 0.8

@export var rocket_size: = 1.4
@export var rocket_speed: = 1.12
@export var rocket_punch: = 1.1
@export var rocket_tail: = 0.8






@export var shell_size: = 1.7
@export var shell_speed: = 0.95
@export var shell_punch: = 0.95
@export var shell_tail: = 0.8

@export var vehicle_speed: = 0.85
@export var vehicle_punch: = 0.9
@export var vehicle_tail: = 0.82


























@export var bomb_size: = 1.9
@export var bomb_speed: = 1.0
@export var bomb_punch: = 1.0
@export var bomb_tail: = 0.84




@export var bomb_small_size: = 1.35
@export var bomb_small_speed: = 1.25
@export var bomb_small_punch: = 1.0
@export var bomb_small_tail: = 0.84




@export var heavy_artillery_size: = 2.35
@export var heavy_artillery_speed: = 1.0
@export var heavy_artillery_punch: = 1.02
@export var heavy_artillery_tail: = 0.82






@export var air_bomb_size: = 2.85
@export var air_bomb_speed: = 0.92
@export var air_bomb_punch: = 1.08
@export var air_bomb_tail: = 0.86

@export_group("Speed curve")












@export var speed_fast: = 1.85
@export var speed_mid: = 0.62
@export var speed_late: = 0.22

@export var speed_fast_end: = 2.0






@export var speed_mid_end: = 4.0


@export var speed_blend: = 0.5


@export_group("Lighting")









@export var lit: = true


@export var normal_strength: = 0.85














@export var light_wrap: = 0.68



@export var scatter_gain: = 1.6
@export var scatter_sharp: = 4.0

@export_group("Blackbody")








@export var blackbody_mix: = 0.6

@export var temp_cool: = 1100.0
@export var temp_hot: = 3600.0


@export var fire_gamma: = 1.15



@export var cool_to: = 0.18
@export var cool_bias: = 1.4

@export_group("Heat haze")





@export var haze_enabled: = false



@export var haze_swell: = 1.45

@export var haze_strength: = 0.014


@export var haze_falloff: = 12.0

@export var haze_churn: = 2.2
@export var haze_opacity: = 1.0

@export_group("Debug")

@export var crater_debug_fast: = false










func tier(kind: int) -> Vector4:
	match kind:
		ExplosionFX.Kind.ROCKET:
			return Vector4(rocket_size, rocket_speed, rocket_punch, rocket_tail)
		ExplosionFX.Kind.SHELL:
			return Vector4(shell_size, shell_speed, shell_punch, shell_tail)
		ExplosionFX.Kind.VEHICLE:



			return Vector4(1.0, vehicle_speed, vehicle_punch, vehicle_tail)
		ExplosionFX.Kind.BOMB:
			return Vector4(bomb_size, bomb_speed, bomb_punch, bomb_tail)
		ExplosionFX.Kind.BOMB_SMALL:
			return Vector4(bomb_small_size, bomb_small_speed, 
				bomb_small_punch, bomb_small_tail)
		ExplosionFX.Kind.HEAVY_ARTILLERY:
			return Vector4(heavy_artillery_size, heavy_artillery_speed, 
				heavy_artillery_punch, heavy_artillery_tail)
		ExplosionFX.Kind.AIR_BOMB:
			return Vector4(air_bomb_size, air_bomb_speed, air_bomb_punch, air_bomb_tail)
		_:
			return Vector4(grenade_size, grenade_speed, grenade_punch, grenade_tail)











func plate_frame(kind: int) -> Vector2:
	if bomb(kind):
		return Vector2(bomb_burst_size, bomb_lift)
	if grounded(kind):
		return Vector2(vehicle_size, vehicle_lift)
	return Vector2(burst_size, burst_lift)









func curve(kind: int) -> PackedFloat32Array:
	if bomb(kind):
		return PackedFloat32Array([bomb_speed_fast, bomb_speed_mid, 
			bomb_speed_late, bomb_speed_fast_end, bomb_speed_mid_end])
	return PackedFloat32Array([speed_fast, speed_mid, speed_late, 
		speed_fast_end, speed_mid_end])





func plate_size(kind: int, size: float) -> float:
	return plate_frame(kind).x * size





func tier_size(kind: int) -> float:
	return tier(kind).x
















@export_group("Destruction")
@export var grenade_breach_r: = 1.5
@export var grenade_breach_power: = 1.0
@export var rocket_breach_r: = 2.2
@export var rocket_breach_power: = 2.4
@export var shell_breach_r: = 3.0
@export var shell_breach_power: = 3.6

@export var vehicle_breach_r: = 3.4
@export var vehicle_breach_power: = 2.8





@export var bomb_breach_r: = 3.8
@export var bomb_breach_power: = 4.2
@export var bomb_small_breach_r: = 3.2
@export var bomb_small_breach_power: = 3.4
@export var heavy_artillery_breach_r: = 4.2
@export var heavy_artillery_breach_power: = 4.8


@export var air_bomb_breach_r: = 4.9
@export var air_bomb_breach_power: = 5.6


func breach_radius(kind: int) -> float:
	match kind:
		ExplosionFX.Kind.ROCKET:
			return rocket_breach_r
		ExplosionFX.Kind.SHELL:
			return shell_breach_r
		ExplosionFX.Kind.VEHICLE:
			return vehicle_breach_r
		ExplosionFX.Kind.BOMB:
			return bomb_breach_r
		ExplosionFX.Kind.BOMB_SMALL:
			return bomb_small_breach_r
		ExplosionFX.Kind.HEAVY_ARTILLERY:
			return heavy_artillery_breach_r
		ExplosionFX.Kind.AIR_BOMB:
			return air_bomb_breach_r
		_:
			return grenade_breach_r


func breach_power(kind: int) -> float:
	match kind:
		ExplosionFX.Kind.ROCKET:
			return rocket_breach_power
		ExplosionFX.Kind.SHELL:
			return shell_breach_power
		ExplosionFX.Kind.VEHICLE:
			return vehicle_breach_power
		ExplosionFX.Kind.BOMB:
			return bomb_breach_power
		ExplosionFX.Kind.BOMB_SMALL:
			return bomb_small_breach_power
		ExplosionFX.Kind.HEAVY_ARTILLERY:
			return heavy_artillery_breach_power
		ExplosionFX.Kind.AIR_BOMB:
			return air_bomb_breach_power
		_:
			return grenade_breach_power





static func grounded(kind: int) -> bool:
	return kind == ExplosionFX.Kind.SHELL or kind == ExplosionFX.Kind.VEHICLE








static func bomb(kind: int) -> bool:
	return kind == ExplosionFX.Kind.BOMB or kind == ExplosionFX.Kind.BOMB_SMALL\
	or kind == ExplosionFX.Kind.HEAVY_ARTILLERY or kind == ExplosionFX.Kind.AIR_BOMB





static func heavy(kind: int) -> bool:
	return kind == ExplosionFX.Kind.HEAVY_ARTILLERY or kind == ExplosionFX.Kind.AIR_BOMB











func xg_lists() -> Array:
	return [xg_grenade_sheet_paths, xg_rocket_sheet_paths, xg_shell_sheet_paths, 
		xg_wreck_sheet_paths, xg_bomb_sheet_paths, xg_grad_sheet_paths, xg_hind_sheet_paths]
const XG_LIST_NAMES: = ["grenade", "rocket", "shell", "wreck", "bomb", "grad", "hind"]







func xg_scale(kind: int, grad: = false, hind: = false, own: = true) -> float:
	if grad:
		return xg_scale_grad if own else xg_scale_grad_bomb
	if hind and own:
		return xg_scale_hind
	match kind:
		ExplosionFX.Kind.ROCKET:
			return xg_scale_rocket
		ExplosionFX.Kind.SHELL:
			return xg_scale_shell
		ExplosionFX.Kind.VEHICLE:
			return xg_scale_vehicle
		ExplosionFX.Kind.BOMB, ExplosionFX.Kind.BOMB_SMALL:
			return xg_scale_bomb
		ExplosionFX.Kind.HEAVY_ARTILLERY:
			return xg_scale_heavy
		ExplosionFX.Kind.AIR_BOMB:
			return xg_scale_air_bomb_snow if ExplosionFX.snow_look(ExplosionFX.plate_style)\
			else xg_scale_air_bomb
		_:
			return xg_scale_grenade






func heavy_mix_scale() -> float:
	return xg_scale_shell * shell_size * heavy_mix_size / maxf(heavy_artillery_size, 0.01)


static func style_xg_dark_lift(style: int) -> float:
	return XG_DARK_LIFT_DESERT if style == MatchConfig.Style.DESERT else 0.0




static func style_ground_shadow_shade(style: int) -> Color:





	match style:
		MatchConfig.Style.SNOW:
			return Color(0.36, 0.38, 0.46)
		MatchConfig.Style.DESERT:
			return Color(0.24, 0.2, 0.19)
		_:
			return Color(0.27, 0.25, 0.25)

















const XG_CONTACT_PLATE: = {
	"exp_xg_hq_mushroom_1": Vector3(0.6667, 1.3333, 1.125), 
	"exp_xg_hq_pillar_1": Vector3(1.6, 0.6667, 0.75), 
}




static func xg_contact_factors(name: String) -> Vector3:
	for style: String in ["_desert", "_snow"]:
		if name.ends_with(style):
			name = name.trim_suffix(style)
	return XG_CONTACT_PLATE.get(name, Vector3.ONE)


static func style_plate_variant(style: int) -> String:
	match style:
		MatchConfig.Style.DESERT:
			return "desert"
		MatchConfig.Style.SNOW:
			return "snow"



		MatchConfig.Style.GRASS:
			return "grass"
		_:
			return ""


static func style_ground_dust(style: int) -> Color:
	match style:
		MatchConfig.Style.SNOW:
			return Color(0.9, 0.92, 0.95)
		MatchConfig.Style.GRASS:
			return Color(0.5, 0.45, 0.36)
		MatchConfig.Style.PROTOTYPE:
			return Color(0.62, 0.6, 0.56)
		_:
			return Color(0.8, 0.7, 0.54)





static func style_shadow_spin(style: int) -> float:
	if style == MatchConfig.Style.SNOW:
		return SHADOW_SPIN_WINTER
	return 41.0


static func load_or_default(path: String) -> ExplosionPreset:
	if ResourceLoader.exists(path):
		var r: = ResourceLoader.load(path)
		if r is ExplosionPreset:
			return r
		push_warning("%s is not an ExplosionPreset; using defaults" % path)
	return ExplosionPreset.new()





static func tex(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var t: = ResourceLoader.load(FxSheets.path(path))
	return t as Texture2D
