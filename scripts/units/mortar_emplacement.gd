class_name MortarEmplacement
extends Node3D































































const MODEL: = "res://Assets/Mortar team/lowpoly/mortar_60.scn"





const TRAVERSE_RATE: = deg_to_rad(52.0)


const LAY_TOLERANCE: = deg_to_rad(2.5)





const MOUTH_CLEAR: = 0.16



const SMOKE_PUFFS: = 8
const SMOKE_SIZE: = 1.15
const SMOKE_SPEED: = 7.5
const SMOKE_TINT: = Color(0.5, 0.485, 0.46, 0.0)



const GROUND_PUFFS: = 7
const GROUND_SIZE: = 1.35
const GROUND_SPEED: = 3.0
const GROUND_TINT: = Color(0.6, 0.53, 0.42, 0.0)

const FLASH_SCALE: = 1.9


const CANNON_STAND_IN: = 1.15
const FLASH_COLOUR: = Color(1.0, 0.72, 0.34)
const FLASH_ENERGY: = 3.4



const KICK_DROP: = 0.045
const KICK_ROCK: = deg_to_rad(3.5)
const KICK_TIME: = 0.42



const BOX_ROUNDS: = 4
const BOX_SIZE: = Vector3(0.3, 0.13, 0.33)
const BOX_OUT: = 0.4
const BOX_BACK: = 0.12
const BOX_COLOUR: = Color(0.24, 0.25, 0.19)



static var live: Array = []

signal fired(from: Vector3, at: Vector3)

var team: = 0
var game: Node = null


var owner_body: Node = null

var _model: Node3D = null
var _muzzle: Marker3D = null
var _yaw: = 0.0
var _want_yaw: = 0.0



var _muzzle_local: = Vector3(0.0, 0.85, -0.65)




var _socket_local: = Vector3(0.0, 0.11, 0.0)

var rounds_fired: = 0
var _reported: = 0
var _kick_t: = INF
var _box: Node3D = null
var _box_rounds: Array[Node3D] = []
var _box_full: = BOX_ROUNDS


func setup(g: Node, in_team: int, at: Vector3, by: Node = null) -> void :
	game = g
	team = in_team
	owner_body = by
	global_position = at
	var ps: = load(MODEL) as PackedScene
	if ps != null:
		_model = ps.instantiate()
		add_child(_model)
		_muzzle = _model.get_node_or_null("Muzzle") as Marker3D
		if _muzzle != null:
			_muzzle_local = _muzzle.position
		var sk: = _model.get_node_or_null("Socket") as Marker3D
		if sk != null:
			_socket_local = sk.position
	else:
		push_warning("mortar bake missing -- run tools/bake_mortar.gd")
		_model = _stand_in()
		add_child(_model)
	_apply_yaw()
	set_process(false)


func _enter_tree() -> void :
	if not live.has(self):
		live.append(self)



static func nearest(at: Vector3, r: float) -> MortarEmplacement:
	var best: MortarEmplacement = null
	var best_d: = r
	for t in live:
		if t == null or not is_instance_valid(t):
			continue
		var d: float = (t as MortarEmplacement).global_position.distance_to(at)
		if d < best_d:
			best_d = d
			best = t
	return best


func _exit_tree() -> void :
	live.erase(self)






func _stand_in() -> Node3D:
	var n: = Node3D.new()
	var mat: = StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.17, 0.13)
	mat.roughness = 0.7
	var tube: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 0.038
	cm.bottom_radius = 0.045
	cm.height = 1.0
	tube.mesh = cm
	tube.material_override = mat
	tube.position = _muzzle_local * 0.5
	tube.look_at_from_position(tube.position, tube.position + _muzzle_local, Vector3.UP)
	tube.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	n.add_child(tube)
	var plate: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(0.42, 0.05, 0.42)
	plate.mesh = bm
	plate.material_override = mat
	plate.position = Vector3(0.0, 0.025, 0.0)
	n.add_child(plate)
	return n






func lay_to(at: Vector3) -> void :
	var flat: = Vector3(at.x - global_position.x, 0.0, at.z - global_position.z)
	if flat.length_squared() < 0.0004:
		return




	_want_yaw = atan2( - flat.x, - flat.z)


func laid() -> bool:
	return absf(wrapf(_want_yaw - _yaw, - PI, PI)) <= LAY_TOLERANCE


func advance(delta: float) -> void :
	var err: = wrapf(_want_yaw - _yaw, - PI, PI)
	var step: = TRAVERSE_RATE * delta
	_yaw += clampf(err, - step, step)
	_apply_yaw()


func _apply_yaw() -> void :
	rotation = Vector3(0.0, _yaw, 0.0)


	if _pick_side() and _box != null and is_instance_valid(_box):
		place_box(float(_box_full) / float(BOX_ROUNDS))


func bearing() -> float:
	return _yaw





func muzzle_point() -> Vector3:
	return global_transform * _muzzle_local





func mouth_point() -> Vector3:
	return muzzle_point() + bore() * MOUTH_CLEAR




func bore() -> Vector3:
	var v: Vector3 = global_transform.basis * (_muzzle_local - _socket_local)
	return v.normalized() if v.length_squared() > 0.0001 else - global_transform.basis.z

















const LOADER_OUT: = 0.62
const LOADER_SIDE: = 0.54
const GUNNER_BACK: = 0.3
const GUNNER_SIDE: = 0.34


const VIEW_YAW: = 45.0

var crew_side: = 1.0
var _side_yaw: = INF


func loader_stand() -> Vector3:
	var out: = _flat_bore()
	var side: = Vector3.UP.cross(out).normalized() * crew_side
	return global_position + out * LOADER_OUT + side * LOADER_SIDE


func observer_stand() -> Vector3:
	var out: = _flat_bore()
	var side: = Vector3.UP.cross(out).normalized() * crew_side
	return global_position - out * GUNNER_BACK + side * GUNNER_SIDE








const SIDE_SWITCH: = 0.3


func _pick_side() -> bool:
	var y: = deg_to_rad(VIEW_YAW)
	var away: = Vector3( - sin(y), 0.0, - cos(y))
	var d: = Vector3.UP.cross(_flat_bore()).dot(away)
	var was: = crew_side
	if _side_yaw == INF:
		crew_side = 1.0 if d >= 0.0 else -1.0
	elif d * crew_side < - SIDE_SWITCH:
		crew_side = - crew_side
	_side_yaw = _yaw
	return crew_side != was




func yaw_changed() -> void :
	if _pick_side() and _box != null and is_instance_valid(_box):
		place_box(float(_box_full) / float(BOX_ROUNDS))









func place_box(full: = 1.0) -> void :
	if _box != null and is_instance_valid(_box):
		_box.queue_free()
	_box_rounds.clear()
	_box = Node3D.new()
	_box.name = "Rounds"
	add_child(_box)
	_box.top_level = true
	_pick_side()
	var out: = _flat_bore()
	var side: = Vector3.UP.cross(out).normalized() * crew_side
	var at: = loader_stand() + side * BOX_OUT - out * BOX_BACK
	at.y = _deck_y(at)
	_box.global_transform = Transform3D(Basis.looking_at( - side, Vector3.UP), at)
	_build_box(_box)
	_box_full = clampi(int(ceil(full * BOX_ROUNDS)), 1, BOX_ROUNDS)
	_show_box(_box_full)



func box_point() -> Vector3:
	if _box == null or not is_instance_valid(_box):
		return Vector3.INF
	return _box.global_position + Vector3.UP * (BOX_SIZE.y + 0.04)


func _show_box(n: int) -> void :
	for i in _box_rounds.size():
		if is_instance_valid(_box_rounds[i]):
			_box_rounds[i].visible = i < n






func _build_box(root: Node3D) -> void :
	var mat: = StandardMaterial3D.new()
	mat.albedo_color = BOX_COLOUR
	mat.roughness = 0.9
	var w: = BOX_SIZE.x
	var h: = BOX_SIZE.y
	var l: = BOX_SIZE.z
	var t: = 0.014
	for part: Array in [
			[Vector3(w, t, l), Vector3(0.0, t * 0.5, 0.0)], 
			[Vector3(t, h, l), Vector3( - w * 0.5 + t * 0.5, h * 0.5, 0.0)], 
			[Vector3(t, h, l), Vector3(w * 0.5 - t * 0.5, h * 0.5, 0.0)], 
			[Vector3(w, h, t), Vector3(0.0, h * 0.5, - l * 0.5 + t * 0.5)], 
			[Vector3(w, h, t), Vector3(0.0, h * 0.5, l * 0.5 - t * 0.5)]]:
		var mi: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = part[0]
		mi.mesh = bm
		mi.material_override = mat
		mi.position = part[1]
		root.add_child(mi)


	var lid: = MeshInstance3D.new()
	var lm: = BoxMesh.new()
	lm.size = Vector3(w + 0.02, 0.018, l + 0.02)
	lid.mesh = lm
	lid.material_override = mat
	lid.position = Vector3(w + 0.1, 0.012, 0.03)
	lid.rotation = Vector3(0.0, deg_to_rad(17.0), deg_to_rad(4.0))
	lid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(lid)
	var ps: = load(MortarBomb.MODEL) as PackedScene
	for i in BOX_ROUNDS:
		var r: Node3D
		if ps != null:
			r = ps.instantiate() as Node3D
		else:
			var mi: = MeshInstance3D.new()
			var cm: = CapsuleMesh.new()
			cm.radius = 0.03
			cm.height = 0.24
			mi.mesh = cm
			r = mi

		r.rotation = Vector3(deg_to_rad(90.0), 0.0, 0.0)
		r.position = Vector3( - w * 0.5 + 0.055 + float(i) * (w - 0.11) / float(BOX_ROUNDS - 1), 
			t + 0.034, 0.0)
		root.add_child(r)
		_box_rounds.append(r)
	for mi: GeometryInstance3D in MortarBomb._all_meshes(root):
		if mi != lid:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON




func _deck_y(at: Vector3) -> float:
	if not is_inside_tree():
		return at.y
	var q: = PhysicsRayQueryParameters3D.create(Vector3(at.x, at.y + 3.0, at.z), 
		Vector3(at.x, at.y - 3.0, at.z), Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = get_world_3d().direct_space_state.intersect_ray(q)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y


func _flat_bore() -> Vector3:
	var b: = bore()
	b.y = 0.0
	return b.normalized() if b.length_squared() > 0.0001 else Vector3.FORWARD













func fire(at: Vector3, smoke: = false, take: = -1) -> bool:
	var from: = muzzle_point()
	var flat: = Vector2(at.x - from.x, at.z - from.z).length()
	if not MortarBomb.in_range(flat):
		return false
	var vel: = MortarBomb.solve(from, at)
	if vel == Vector3.ZERO:
		return false

	var b: = MortarBomb.new()
	b.name = "MortarBomb"
	b.smoke = smoke
	b.take = take
	var host: Node = game if game != null else get_parent()
	host.add_child(b)
	b.launch(game, owner_body, team, from, vel)
	rounds_fired += 1

	_report(from)
	fired.emit(from, at)
	return true








func _report(from: Vector3) -> void :


	_kick_t = 0.0
	set_process(true)
	if _box != null and is_instance_valid(_box) and rounds_fired_here() % 4 == 0:
		_box_full = maxi(_box_full - 1, 1)
		_show_box(_box_full)
	if game == null:
		return
	var b: = bore()
	if game.has_method("flash_light"):
		game.flash_light(from + b * 0.3, FLASH_COLOUR, FLASH_ENERGY)





	if game.has_method("spawn_muzzle_blast")\
	and (game.spawn_muzzle_blast(from, b, 1.0, &"mortar")
				or game.spawn_muzzle_blast(from, b, CANNON_STAND_IN, &"cannon")):
		if game.has_method("gun_flash"):
			game.gun_flash(from, b, FLASH_SCALE * 0.6)
		_thump()
		return
	if game.has_method("gun_flash"):
		game.gun_flash(from, b, FLASH_SCALE)
	if game.has_method("spawn_gun_smoke"):
		game.spawn_gun_smoke(from, b, SMOKE_PUFFS, SMOKE_SIZE, SMOKE_SPEED, 
			SMOKE_TINT)



		var back: = - _flat_bore()
		game.spawn_gun_smoke(global_position + Vector3(0.0, 0.1, 0.0), 
			(back + Vector3.UP * 0.3).normalized(), 
			GROUND_PUFFS, GROUND_SIZE, GROUND_SPEED, GROUND_TINT)
	_thump()





func _thump() -> void :
	if game != null and game.has_method("on_sound") and not Net.puppet():
		game.on_sound(null, global_position, Game.Sfx.MORTAR)




func rounds_fired_here() -> int:
	_reported += 1
	return _reported





func _process(delta: float) -> void :
	if _model == null or _kick_t == INF:
		set_process(false)
		return
	_kick_t += delta
	var u: = clampf(_kick_t / KICK_TIME, 0.0, 1.0)
	var k: = (1.0 - u) * (1.0 - u) * cos(u * PI * 1.6)
	_model.position = Vector3(0.0, - KICK_DROP * k, 0.0)
	_model.rotation = Vector3( - KICK_ROCK * k, 0.0, 0.0)
	if u >= 1.0:
		_model.position = Vector3.ZERO
		_model.rotation = Vector3.ZERO
		_kick_t = INF
		set_process(false)
