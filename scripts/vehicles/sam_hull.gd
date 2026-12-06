class_name SamHull
extends RefCounted


























const SPEC: = {



	"gepard": {
		"scene": "res://Assets/Vehicles/lowpoly/gepard.scn", 
		"bake": "tools/bake_armour.gd -- --only=gepard", 
		"name": "GEPARD", 

		"guns": true, 


		"rounds": 640, 

		"rpm": 550.0, 


		"burst": Vector2i(10, 15), 


		"follow_up": 0.7, 

		"lock": 1.0, 


		"reach": 230.0, "min_range": 9.0, 


		"traverse": deg_to_rad(90.0), "elev_rate": deg_to_rad(45.0), 
		"elev_min": deg_to_rad(-10.0), "elev_max": deg_to_rad(82.0), 


		"radar_rate": TAU * 1.0, "radar_tracks": false, 
		"tracker_rate": deg_to_rad(140.0), 

		"reload_time": 36.0, "reload_crates": 8.0, 



		"v0": 340.0, "drag": 0.2, "sd": Vector2(1.0, 1.3), 







		"hit": 0.075, "crit": 0.12, "spread": 0.007, "aim_err": 0.032, 




		"heli_hit": 0.017, "air_spread": 0.0125, "air_err": 0.046, "track_lag": 0.6, 
		"ride": {

			&"axles": [-2.32, -1.64, -0.99, -0.32, 0.32, 0.98, 1.62], &"half": 1.24, 
			&"pivot": Vector3(0.0, 1.0, -0.2), &"roll_y": 0.55, 
			&"hz": Vector3(1.15, 0.95, 1.3), &"zeta": Vector3(0.34, 0.28, 0.38), 
			&"full": 3.2, &"road": 1.25, &"squat": 0.0062, &"lean": 0.0028, 
			&"max": Vector3(0.12, 0.072, 0.06), 
		}, 


		"marks": {"deck": Vector3(0.0, 1.62, 2.4), "deck_size": Vector2(0.92, 0.3), 
			"flank": [1.5, 1.5, 1.18, -1.6]}, 
	}, 



	"kub": {
		"scene": "res://Assets/Vehicles/lowpoly/kub.scn", 
		"bake": "tools/bake_armour.gd -- --only=kub", 
		"name": "KUB", 
		"missile": SamMissile.Type.KUB, 
		"rounds": 3, 
		"tubes": [], 


		"rails": ["Missile0", "Missile1", "Missile2"], 
		"elevator": "Launcher", 
		"tube_len": 0.0, 



		"rail_lead": 0.0, "rail_tail": 2.77, 


		"salvo": 2, "salvo_gap": 2.6, "follow_up": 4.0, 

		"lock": 1.6, 
		"reach": 260.0, "min_range": 44.0, 


		"traverse": deg_to_rad(62.0), "elev_rate": deg_to_rad(30.0), 
		"elev_min": deg_to_rad(0.0), "elev_max": deg_to_rad(45.0), 






		"stow_yaw": PI, "travel_elev": deg_to_rad(0.6), "clear_elev": deg_to_rad(9.0), 


		"net_back_from": deg_to_rad(0.5), "net_back_elev": deg_to_rad(4.5), 

		"radar_rate": 0.0, "radar_tracks": false, 
		"reload_time": 30.0, "reload_crates": 6.0, 


		"launch_rock": Vector2(0.12, 0.08), 
		"heavy_launch": true, 
		"ride": {

			&"axles": [-2.06, -1.3, -0.54, 0.24, 1.04, 1.81], &"half": 1.3, 
			&"pivot": Vector3(0.0, 1.0, 0.0), &"roll_y": 0.55, 
			&"hz": Vector3(1.15, 0.95, 1.3), &"zeta": Vector3(0.32, 0.26, 0.36), 
			&"full": 3.2, &"road": 1.25, &"squat": 0.0065, &"lean": 0.003, 
			&"max": Vector3(0.12, 0.075, 0.06), 
		}, 


		"marks": {"deck": Vector3(0.0, 2.08, 2.15), "deck_size": Vector2(0.92, 0.3), 
			"flank": [1.59, 1.555, 1.42, -0.55]}, 
	}, 
}




static func model_of(f: int) -> String:
	return Faction.SAM[clampi(f, 0, Faction.SAM.size() - 1)]




static func spec_of(f: int) -> Dictionary:
	var m: = model_of(f)
	return SPEC.get(m if m != "" else "gepard", SPEC["gepard"])


static func scene_path(f: int) -> String:
	return spec_of(f)["scene"]


static func bake_of(f: int) -> String:
	return spec_of(f)["bake"]



static func label(f: int) -> String:
	return spec_of(f)["name"]


static func ride_of(f: int) -> Dictionary:
	return spec_of(f)["ride"]


static func marks_for(f: int) -> Dictionary:
	return spec_of(f)["marks"]
