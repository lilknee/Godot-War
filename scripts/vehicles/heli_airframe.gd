class_name HeliAirframe
extends RefCounted


















































const SCENE: = {
	Vehicle.Kind.APACHE: "res://Assets/Helicopter/apache/apache.gltf", 
	Vehicle.Kind.BLACKHAWK: "res://Assets/Helicopter/blackhawk/blackhawk.gltf", 
}

const BAKE: = {
	Vehicle.Kind.APACHE: "tools/blender/bake_apache.py", 
	Vehicle.Kind.BLACKHAWK: "tools/blender/bake_blackhawk.py", 
}




const SPEC: = {
	Vehicle.Kind.HIND: {}, 
	Vehicle.Kind.APACHE: {
		"name": "APACHE", 

		"rotor_r": 7.31, 
		"mast_y": 3.49, 
		"tail_r": 1.4, 


		"sky_top": 7.4, 


		"engine_at": Vector3(-0.95, 2.45, -0.6), 



		"air_boxes": [
			[Vector3(-1.19, 0.0, -7.48), Vector3(1.18, 2.98, 0.74)], 
			[Vector3(-2.7, 0.24, -3.92), Vector3(2.7, 2.43, -0.56)], 
			[Vector3(-0.44, 0.0, 1.19), Vector3(0.45, 4.69, 7.56)], 
		], 
		"rotor_rate": TAU * 4.2, 
		"tail_rate": TAU * 8.0, 

		"rotor_dir": 1.0, 
		"droop": deg_to_rad(3.5), 
		"cone": deg_to_rad(2.5), 

		"top_speed": 23.0, 
		"accel": 5.8, 
		"max_bank": deg_to_rad(45.0), 
		"att_wn": 3.9, 
		"yaw_rate": deg_to_rad(70.0), 
		"hover_yaw_rate": deg_to_rad(100.0), 

		"search_r": 200.0, 
		"radar_r": 230.0, 

		"rockets": 38, 
		"pass_rockets": 6, 
		"ripple": 0.13, 
		"rocket_max": 160.0, 

		"hellfires": 8, 

		"cannon_rate": 0.096, 
		"cannon_burst": 10, 
		"cannon_gap": 1.2, 
		"cannon_range": 125.0, 
		"cannon_arc": deg_to_rad(86.0), 
		"cannon_depress": deg_to_rad(60.0), 
		"cannon_elevate": deg_to_rad(11.0), 
		"cannon_traverse": deg_to_rad(120.0), 
		"cannon_spread": deg_to_rad(1.0), 

		"cannon_armour": 22.0, 

		"capacity": 0, 
	}, 


	Vehicle.Kind.BLACKHAWK: {
		"name": "BLACK HAWK", 



		"rotor_r": 8.18, 
		"mast_y": 2.91, 
		"disc_y": 0.45, 
		"tail_r": 1.65, 


		"sky_top": 7.2, 

		"engine_at": Vector3(-0.85, 2.75, -2.4), 



		"air_boxes": [
			[Vector3(-1.22, 0.3, -7.5), Vector3(1.22, 3.1, -1.4)], 
			[Vector3(-0.5, 1.55, -1.4), Vector3(0.5, 3.3, 5.8)], 
			[Vector3(-2.2, 1.55, 5.8), Vector3(2.2, 5.0, 7.5)], 
		], 


		"rotor_rate": TAU * 4.0, 
		"tail_rate": TAU * 7.6, 
		"rotor_dir": 1.0, 

		"top_speed": 23.0, 
		"accel": 5.6, 
		"att_wn": 3.6, 
		"yaw_rate": deg_to_rad(66.0), 
		"hover_yaw_rate": deg_to_rad(92.0), 

		"rockets": 0, 
		"pass_rockets": 0, 
		"hellfires": 0, 

		"capacity": 12, 


		"rope_doors": [
			Vector3(-1.42, 2.15, -3.4), Vector3(-1.42, 2.15, -2.4), 
			Vector3(1.42, 2.15, -3.4), Vector3(1.42, 2.15, -2.4), 
		], 

		"door_side": Vector3(1.17, 0.0, -2.92), 

		"door_slide": 1.71, 
	}, 
}


static func spec(kind: int) -> Dictionary:
	return SPEC.get(kind, {})


static func get_f(kind: int, key: String, fallback: float) -> float:
	return float(spec(kind).get(key, fallback))


static func get_i(kind: int, key: String, fallback: int) -> int:
	return int(spec(kind).get(key, fallback))


static func get_v(kind: int, key: String, fallback: Vector3) -> Vector3:
	return spec(kind).get(key, fallback)




static func scene(kind: int) -> String:
	return String(SCENE.get(kind, ""))


static func bake(kind: int) -> String:
	return String(BAKE.get(kind, ""))



static func name_of(kind: int) -> String:
	return String(spec(kind).get("name", "HIND"))



static func capacity(kind: int) -> int:
	return get_i(kind, "capacity", TroopBay.HIND_CAPACITY)




static func rope_doors(kind: int) -> Array[Vector3]:
	if capacity(kind) <= 0:
		return []
	var out: Array[Vector3] = []
	out.assign(spec(kind).get("rope_doors", Helicopter.ROPE_DOORS))
	return out



static func door_side(kind: int) -> Vector3:
	return get_v(kind, "door_side", Helicopter.DOOR_SIDE)
