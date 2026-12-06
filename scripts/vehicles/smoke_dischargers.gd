extends RefCounted





















static var old: = UserArgs.args.has("--olddischargers")






const POINTS: = {


	Vehicle.Kind.APC: [Vector3(-0.41, 0.66, -0.46), Vector3(0.41, 0.66, -0.46)], 
	Vehicle.Kind.BRADLEY: [Vector3(-0.28, 0.93, -0.1), Vector3(0.28, 0.93, -0.1)], 
	Vehicle.Kind.BMP: [Vector3(-0.27, 0.88, -0.06), Vector3(0.27, 0.88, -0.06)], 

	Vehicle.Kind.STRYKER: [Vector3(-0.4, 0.8, -0.32), Vector3(0.4, 0.8, -0.32)], 
	Vehicle.Kind.BTR: [Vector3(-0.12, 0.9, -0.08), Vector3(0.12, 0.9, -0.08)], 
	Vehicle.Kind.LEOPARD: [Vector3(-0.27, 0.86, -0.2), Vector3(0.27, 0.86, -0.2)], 

	Vehicle.Kind.T90: [Vector3(-0.295, 0.725, -0.107), Vector3(0.295, 0.725, -0.107)], 


	Vehicle.Kind.T72: [Vector3(-0.384, 0.699, -0.076), Vector3(-0.384, 0.699, -0.076)], 

	Vehicle.Kind.KOZAK: [Vector3(-0.24, 1.09, 0.05), Vector3(0.24, 1.09, 0.05)], 
}
const DEFAULT: = [Vector3(-0.4, 0.85, -0.3), Vector3(0.4, 0.85, -0.3)]



const LOFT: = 32.0
const SPEED_CAP: = 34.0
const SEAT_AFTER: = 0.25







const WALL_OUT: = 20.0
const WALL_FAN: = [-48.0, 0.0, 48.0]


static var salvos: = 0
static var canisters: = 0



static func launcher(v: Vehicle, side: float) -> Vector3:
	var pts: Array = POINTS.get(v.kind, DEFAULT)
	var f: Vector3 = pts[0] if side < 0.0 else pts[1]
	var box: Vector3 = Vehicle.HULL[v.kind]
	var xf: = v.ride_xf()
	return xf * Vector3(f.x * box.x, f.y * box.y, f.z * box.z)





static func fire(game: Node, v: Vehicle, at: Array, takes: PackedInt32Array = PackedInt32Array()) -> int:
	if game == null or v == null or not is_instance_valid(v) or v.dead:
		return 0
	var right: = v.global_transform.basis.x
	right.y = 0.0
	right = right.normalized() if right.length_squared() > 0.001 else Vector3.RIGHT
	var n: = 0
	var popped: = {}
	for i in at.size():
		var to: Vector3 = at[i]
		var side: = 1.0 if (to - v.global_position).dot(right) >= 0.0 else -1.0
		var from: = launcher(v, side)
		var vel: = Grenade.make_arc_at(from, to, LOFT, SPEED_CAP)
		var t: = _flight(from, vel, to.y)
		var s: = SmokeGrenade.new()
		s.take = takes[i] if i < takes.size() else -1
		game.add_child(s)
		s.launch(game, v, v.team, from, vel, t + SEAT_AFTER)
		n += 1

		if not popped.has(side) and game.has_method("spawn_trail_puff"):
			popped[side] = true
			for k in 3:
				game.spawn_trail_puff(from + Vector3(randf_range(-0.15, 0.15), 
					randf_range(0.0, 0.25), randf_range(-0.15, 0.15)))
	if n > 0:
		salvos += 1
		canisters += n
		if game.has_method("on_sound"):
			game.on_sound(null, v.global_position, Game.Sfx.BOUNCE)
	return n




static func wall(stop: Vector3, bearing: Vector3) -> Array:
	var out: Array = []
	var b: = Vector3(bearing.x, 0.0, bearing.z)
	if b.length_squared() < 0.0001:
		return out
	b = b.normalized()
	for deg in WALL_FAN:
		var p: = stop + b.rotated(Vector3.UP, deg_to_rad(float(deg))) * WALL_OUT
		p.y = 0.0
		out.append(p)
	return out



static func _flight(from: Vector3, vel: Vector3, land_y: float) -> float:
	var g: = Grenade.GRAVITY
	var disc: = vel.y * vel.y + 2.0 * g * (from.y - land_y)
	if disc <= 0.0:
		return 1.0
	return clampf((vel.y + sqrt(disc)) / g, 0.2, 4.0)
