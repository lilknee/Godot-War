class_name VehicleGunSmoke
extends RefCounted






























static var on: = not UserArgs.args.has("--oldvehiclesmoke")




const CANNON: = 2.6
const MAIN_100: = 3.4

const HULL_MG: = {
	Vehicle.Kind.STRYKER: 2.0, 
	Vehicle.Kind.BTR: 2.0, 
	Vehicle.Kind.APC: 1.7, 
	Vehicle.Kind.MTLB: 1.6, 
}

const TECHNICAL: = 1.5

const OTHER_MG: = 1.6

const LOOSE_HEAVY: = 1.6
const LOOSE_LIGHT: = 1.4


const MATCH_R: = 3.0



static func mg_size(v: Vehicle) -> float:
	if v == null:
		return OTHER_MG
	if HULL_MG.has(v.kind):
		return float(HULL_MG[v.kind])
	if Vehicle.ROLE[v.kind] == Vehicle.Kind.TECHNICAL:
		return TECHNICAL
	return OTHER_MG





static func fire_marker(game: Node, m: Node3D, from: Vector3, dir: Vector3, k: float) -> bool:
	if not on or game == null:
		return false
	var rb: Variant = game.get("_rifle_blasts")
	if not (rb is RifleBlastFX) or not (rb as RifleBlastFX).enabled:
		return false
	var at: = from
	var bore: = dir
	if m != null and is_instance_valid(m) and m.is_inside_tree():
		at = m.global_position
		bore = - m.global_transform.basis.z
	if bore.length_squared() < 1e-06:
		bore = dir
	if not BlackFog.fx_ok(at):
		return true
	return (rb as RifleBlastFX).fire(at, bore.normalized(), k)



static func cannon(v: Vehicle, from: Vector3, dir: Vector3) -> bool:
	if v == null or v.game == null:
		return false
	return fire_marker(v.game, v._mg_muzzle, from, dir, CANNON)



static func main_100(v: Vehicle, from: Vector3, dir: Vector3) -> bool:
	if v == null or v.game == null:
		return false
	var m: Node3D = null
	if v.bmp_guns != null:
		m = v.bmp_guns.get("muzzle_main") as Node3D
	return fire_marker(v.game, m, from, dir, MAIN_100)




static func gun_at(game: Node, at: Vector3) -> Array:
	var best: Array = []
	var best_d: = MATCH_R * MATCH_R
	var vs: Variant = game.get("vehicles")
	if not (vs is Array):
		return best
	for o: Variant in vs:
		if not is_instance_valid(o) or not (o is Vehicle):
			continue
		var v: = o as Vehicle
		for m: Variant in [v._mg_muzzle, v._coax_muzzle, 
				v.bmp_guns.get("muzzle_coax") if v.bmp_guns != null else null]:
			if m == null or not is_instance_valid(m) or not (m as Node3D).is_inside_tree():
				continue
			var d: = (m as Node3D).global_position.distance_squared_to(at)
			if d < best_d:
				best_d = d
				best = [v, m]
	return best




static func hull_round(game: Node, at: Vector3, dir: Vector3, muzzle_scale: float) -> bool:
	if not on:
		return false
	var hit: = gun_at(game, at)
	if hit.is_empty():
		return fire_marker(game, null, at, dir, LOOSE_HEAVY if muzzle_scale >= 2.5 else LOOSE_LIGHT)
	return fire_marker(game, hit[1], at, dir, mg_size(hit[0]))
