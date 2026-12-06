class_name ApcCrates
extends Node3D








































static var enabled: = not UserArgs.args.has("--noapccrates")
static var on_deck: = UserArgs.args.has("--oldcratesdeck")


const CRATES: = 4
const CRATES_UTILITY: = 8

const REFILL_NEAR: = 30.0
const REFILL_EVERY: = 4.0


const ISSUE_OUT: = 1.4
const ISSUE_REACH: = 2.2

const STILL_SPEED: = 0.35










const DECK: = {




	Vehicle.Kind.APC: [0.89, 0.13, 0.29], 
	Vehicle.Kind.BMP: [0.8, 0.17, 0.49], 
	Vehicle.Kind.BRADLEY: [[-0.6, 2.16, 2.21, 93.0], [0.6, 2.16, 2.21, 86.0], 
		[-0.55, 2.16, 2.66, 4.0], [0.55, 2.08, 2.66, -6.0]], 
}

var veh: Vehicle = null
var game: Node = null
var stock: = CRATES

var cap: = CRATES

var issued: = 0
var refilled: = 0
var _refill_t: = 0.0
var _boxes: Array[Node3D] = []

var _inside: = false
var _seen: = false
const DOOR_SEEN: = 0.02


func setup(v: Vehicle, g: Node) -> void :
	veh = v
	game = g
	cap = CRATES_UTILITY if v != null and v.is_utility() else CRATES
	stock = cap
	_build_boxes()





func can_issue() -> bool:
	if veh == null or not is_instance_valid(veh) or veh.dead or stock < 1:
		return false
	if veh.net_puppet:
		return false
	return absf(veh._speed) < STILL_SPEED


func issue() -> bool:
	if not can_issue():
		return false
	stock -= 1
	issued += 1
	_show_boxes()

	if veh != null and veh.bay != null:
		veh.bay.open_for(3.0)
	return true






func begin_draw() -> void :
	if veh != null and veh.bay != null and not veh.dead:
		veh.bay.open_for(AmmoCrate.DRAW_TIME + 3.0)




func issue_point(from: Vector3) -> Vector3:
	var p: = tailgate(from)
	return Vector3(p.x, 0.0, p.z)



func issue_gap(p: Vector3) -> float:
	var d: = tailgate(p)
	return maxf(Vector2(p.x - d.x, p.z - d.z).length() - ISSUE_REACH, 0.0)


func tailgate(from: = Vector3.INF) -> Vector3:
	if veh == null:
		return global_position

	if TroopBay.CLIMB.climbs(veh):
		return TroopBay.CLIMB.stand(veh, TroopBay.CLIMB.side_of(veh, from) if from != Vector3.INF else 1)
	var back: Vector3 = veh.global_transform.basis.z
	back.y = 0.0
	back = back.normalized()
	if not on_deck and veh.bay != null and veh.bay.inside_capacity() > 0:
		var g: Dictionary = veh.bay.gangway()
		return veh.global_position + back * (float(g["foot"]) + 0.35)
	return veh.global_position + back * (Vehicle.HULL[veh.kind].z * 0.5 + ISSUE_OUT)






func tick(delta: float) -> void :

	if _inside and veh != null and veh.bay != null and (veh.bay.door > DOOR_SEEN) != _seen:
		_seen = not _seen
		_show_boxes()
	if veh == null or veh.dead or veh.net_puppet or stock >= cap\
	or game == null or game.get("supply") == null:
		_refill_t = 0.0
		return
	var base: = _base_beside()
	if base == null:
		_refill_t = 0.0
		return
	_refill_t += delta
	if _refill_t < REFILL_EVERY:
		return
	_refill_t = 0.0
	if base.ammo >= AmmoTruck.LOAD_KEEP + 1.0 and base.issue():
		stock += 1
		refilled += 1
		_show_boxes()



func _base_beside() -> Fob:
	var net = game.supply
	var here: = veh.global_position
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != veh.team or not f.built or f.hp <= 0.0:
			continue
		if not net.is_live(f) or f.ammo < AmmoTruck.LOAD_KEEP + 1.0:
			continue
		if here.distance_to(f.global_position) <= REFILL_NEAR:
			return f
	return null







func _build_boxes() -> void :
	for b in _boxes:
		b.queue_free()
	_boxes.clear()
	if veh == null:
		return
	if not on_deck and veh.bay != null and veh.bay.inside_capacity() > 0:
		_build_inside()
		return
	if not DECK.has(veh.kind):
		return
	var spec: Array = DECK[veh.kind]
	var box: Vector3 = Vehicle.HULL[veh.kind]
	var line: = not spec[0] is Array
	var y: float = float(spec[0]) * box.y if line else 0.0
	var z0: float = float(spec[1]) * box.z if line else 0.0
	var z1: float = float(spec[2]) * box.z if line else 0.0
	for i in CRATES:
		var t: = (float(i) + 0.5) / float(CRATES)
		var crate: = Node3D.new()
		crate.name = "Crate%d" % i
		if not line:

			var c: Array = spec[i]
			crate.position = Vector3(c[0], c[1], c[2])
			crate.rotation.y = deg_to_rad(c[3])
		else:




			var off: = 0.07 if i % 2 == 0 else -0.07
			crate.position = Vector3(off, y, lerpf(z0, z1, t))
			crate.rotation.y = deg_to_rad(6.0 if i % 2 == 0 else -5.0)

		var real: = AmmoCrate.dress(veh.team)
		if real != null:
			crate.add_child(real)
			add_child(crate)
			_boxes.append(crate)
			continue
		var body: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(0.42, 0.22, 0.28)
		body.mesh = bm
		var mat: = StandardMaterial3D.new()
		mat.albedo_color = Color(0.28, 0.3, 0.22)
		mat.roughness = 0.92
		body.material_override = mat
		body.position = Vector3(0, 0.11, 0)
		crate.add_child(body)
		var lid: = MeshInstance3D.new()
		var lm: = BoxMesh.new()
		lm.size = Vector3(0.44, 0.05, 0.3)
		lid.mesh = lm
		var lmat: = StandardMaterial3D.new()
		lmat.albedo_color = AmmoCrate.LID_BASE.lerp(
			Game.TEAM_ACCENT[veh.team % Game.TEAM_ACCENT.size()], AmmoCrate.LID_TINT)
		lmat.roughness = 0.85
		lid.material_override = lmat
		lid.position = Vector3(0, 0.24, 0)
		crate.add_child(lid)
		add_child(crate)
		_boxes.append(crate)
	_show_boxes()







func _build_inside() -> void :
	_inside = true
	var g: Dictionary = veh.bay.gangway()
	var plane: float = float(g["plane"])
	var floor_y: float = float(g["floor"])
	var spots: Array = []
	if UTILITY_BENCH.has(veh.kind):
		var bench: Dictionary = UTILITY_BENCH[veh.kind]
		for i in cap:
			var side: = -1.0 if i % 2 == 0 else 1.0
			var row: = i / 2
			spots.append([Vector3(side * float(bench["x"]), floor_y + float(bench["y"]), 
				plane - 0.3 - float(row) * 0.33), 90.0 + (5.0 if row % 2 == 0 else -4.0)])
	else:
		for i in cap:
			var side: = -1.0 if i % 2 == 0 else 1.0
			var row: = i / 2
			spots.append([Vector3(side * 0.42, floor_y, plane - 0.45 - float(row) * 0.36), 
				(6.0 if i % 2 == 0 else -5.0)])
	var holder: Node3D = self
	var sprung: = veh.get_node_or_null("Model/Sprung") as Node3D
	if sprung != null:

		holder = Node3D.new()
		holder.name = "Crates"
		sprung.add_child(holder)
		holder.transform = sprung.global_transform.affine_inverse() * veh.global_transform
	for sp in spots:
		var crate: = Node3D.new()
		crate.position = sp[0]
		crate.rotation.y = deg_to_rad(float(sp[1]))
		var real: = AmmoCrate.dress(veh.team)
		if real == null:
			continue
		crate.add_child(real)
		holder.add_child(crate)
		_boxes.append(crate)
	_show_boxes()





const UTILITY_BENCH: = {
	Vehicle.Kind.APC: {"x": 0.6, "y": 0.46}, 
	Vehicle.Kind.MTLB: {"x": 0.66, "y": 0.37}, 
	Vehicle.Kind.KOZAK: {"x": 0.74, "y": 0.42}, 
	Vehicle.Kind.MAXXPRO: {"x": 0.73, "y": 0.49}, 
}


func _show_boxes() -> void :
	for i in _boxes.size():
		_boxes[i].visible = i < stock and (_seen or not _inside)





func net_apply(n: int) -> void :
	stock = clampi(n, 0, cap)
	_show_boxes()
