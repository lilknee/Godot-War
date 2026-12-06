class_name RealEast
extends RefCounted























static var on: = false



const WORD: = "EASTERN FRONT VILLAGE"



static func sync(cfg) -> void :
	on = cfg != null and bool(cfg.get("real_east"))



static func asked() -> bool:
	return UserArgs.args.has("--realeast")

























static func village_cars(arena) -> bool:
	return on and arena != null and bool(arena.get("is_village")) and not UserArgs.args.has("--oldeastcars")


static func no_street_bags() -> bool:
	return on and not UserArgs.args.has("--oldeastbags")


static func no_front_guns() -> bool:
	return on and not UserArgs.args.has("--oldeastnests")


static func works_dressed() -> bool:
	return on and not UserArgs.args.has("--oldeasttrench")




static func position_nets() -> bool:
	return works_dressed() and not UserArgs.args.has("--noeastnets")








const BREEZE: = 0.85


static func trees_breeze() -> void :
	if not on:
		return
	var wd: Vector2 = Weather.dir()
	RenderingServer.global_shader_parameter_set(&"tree_breeze", 
		Vector4(0.0 if UserArgs.args.has("--notreebreeze") else BREEZE, wd.x, wd.y, 0.0))
