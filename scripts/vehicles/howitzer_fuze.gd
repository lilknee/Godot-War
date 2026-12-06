class_name HowitzerFuze
extends RefCounted
























const NONE: = -1
const IMPACT: = 0
const AIR: = 1


static var given: = 0
static var general_given: = 0



static func on() -> bool:
	return not ShellAirburst.off



static func ask(gun: Object, air: bool) -> bool:
	if not (gun is HowitzerLauncher) or not on():
		return false
	(gun as HowitzerLauncher).fuze_ask = AIR if air else IMPACT
	if air:
		ShellAirburst.warm((gun as HowitzerLauncher).game)
	return true




static func fire(gun: Object, at: Vector3, radius: float, air: bool, count: = 0, standing: = false) -> bool:
	if not ask(gun, air):
		return gun.fire_mission(at, radius, count, standing) if gun != null else false
	var ok: bool = gun.fire_mission(at, radius, count, standing)
	if not ok:
		(gun as HowitzerLauncher).fuze_ask = NONE
	elif air:
		given += 1
	return ok




static func order(gun: Object, at: Vector3, radius: float, air: bool, standing: = false) -> bool:
	if not ask(gun, air):
		return gun.order_mission(at, radius, standing) if gun != null else false
	var ok: bool = (gun as HowitzerLauncher).order_mission(at, radius, standing)
	if not ok:
		(gun as HowitzerLauncher).fuze_ask = NONE
	elif air:
		given += 1
	return ok



static func drop(gun: Object) -> void :
	if gun is HowitzerLauncher:
		(gun as HowitzerLauncher).fuze_ask = NONE




static func take(gun: HowitzerLauncher, standing: bool) -> bool:
	var air: = false
	if gun.fuze_ask != NONE:
		air = gun.fuze_ask == AIR
		gun.fuze_ask = NONE
		if standing:
			gun.standing_air = air
	elif standing:
		air = gun.standing_air
	if not standing:
		gun.standing_air = false
	return air and on()




static func general(gun: Object, at: Vector3, bunker: = false) -> void :
	if not (gun is HowitzerLauncher) or not on():
		return
	var air: = not bunker and not _roofed((gun as HowitzerLauncher).game, at)
	ask(gun, air)
	if air:
		general_given += 1



static func _roofed(game: Node, at: Vector3) -> bool:
	if game == null:
		return false
	var ar = game.get("arena")
	if ar == null or not ar.has_method("building_at"):
		return false
	return ar.building_at(at, 1.0) != null





static func net_code(steer_id: float, air: bool, take: = 0) -> float:
	if not air:
		return steer_id
	return - (maxf(steer_id, 0.0) * 8.0 + 1.0 + float(clampi(take, 0, 7)))



static func net_decode(extra: float) -> Vector3i:
	if extra >= 0.0:
		return Vector3i(int(round(extra)), 0, 0)
	var code: = int(round( - extra)) - 1
	return Vector3i(code / 8, 1, posmod(code, 8))
