class_name PorterKit
extends Node3D





















enum Hand{NONE, UP, DOWN}



const HOIST_T: = 3.6
const LOAD_T: = 1.4
const ROPE_OFF: = Vector3(0.3, 0.0, 0.22)
const CRATE_SIZE: = Barrow.CRATE_SIZE

var porter: Soldier = null
var team: = 0
var up: Barrow = null
var down: Barrow = null
var hand: int = Hand.NONE
var hoist_crates: = 0
var hoist_u: = 0.0
var hoist_at: = Vector3.INF

var _hoist: Node3D = null
var _rope_top: MeshInstance3D = null
var _rope_shaft: MeshInstance3D = null
var _hoist_crates: Array[Node3D] = []
var _hoist_layer: = 1


func _init() -> void :
	name = "PorterKit"


func _ready() -> void :
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	up = Barrow.new()
	up.name = "BarrowUp"
	up.team = team
	add_child(up)
	down = Barrow.new()
	down.name = "BarrowDown"
	down.team = team
	add_child(down)
	_build_hoist()


func _build_hoist() -> void :
	_hoist = Node3D.new()
	_hoist.name = "Hoist"
	add_child(_hoist)
	var rm: = StandardMaterial3D.new()
	rm.albedo_color = Color(0.36, 0.3, 0.2)
	rm.roughness = 1.0
	_rope_top = MeshInstance3D.new()
	_rope_top.name = "RopeTop"
	_rope_top.mesh = BoxMesh.new()
	(_rope_top.mesh as BoxMesh).size = Vector3(0.025, 1.0, 0.025)
	_rope_top.material_override = rm
	_rope_top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hoist.add_child(_rope_top)
	_rope_shaft = MeshInstance3D.new()
	_rope_shaft.name = "RopeShaft"
	_rope_shaft.mesh = BoxMesh.new()
	(_rope_shaft.mesh as BoxMesh).size = Vector3(0.025, 1.0, 0.025)
	_rope_shaft.material_override = rm
	_rope_shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rope_shaft.layers = TunnelNet.LAYER
	_hoist.add_child(_rope_shaft)
	for k in Barrow.CAPACITY:


		var real: = AmmoCrate.dress(team, CRATE_SIZE)
		if real != null:
			var holder: = Node3D.new()
			holder.name = "HoistCrate%d" % k
			real.position = Vector3(0.0, - CRATE_SIZE.y * 0.5, 0.0)
			holder.add_child(real)
			_hoist.add_child(holder)
			_hoist_crates.append(holder)
			continue
		var c: = MeshInstance3D.new()
		c.name = "HoistCrate%d" % k
		var bm: = BoxMesh.new()
		bm.size = CRATE_SIZE
		c.mesh = bm
		c.material_override = Barrow._crate_material()
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var lid: = MeshInstance3D.new()
		var lm: = BoxMesh.new()
		lm.size = Vector3(CRATE_SIZE.x + 0.02, 0.04, CRATE_SIZE.z + 0.02)
		lid.mesh = lm
		lid.material_override = Barrow._lid_material(team)
		lid.position = Vector3(0.0, CRATE_SIZE.y * 0.5 + 0.01, 0.0)
		c.add_child(lid)
		_hoist.add_child(c)
		_hoist_crates.append(c)
	_hoist.visible = false



func held() -> Barrow:
	match hand:
		Hand.UP:
			return up
		Hand.DOWN:
			return down
	return null



func take(which: int) -> void :
	if porter == null or not is_instance_valid(porter):
		return
	if hand == which:
		return
	park()
	hand = which
	var b: = held()
	if b != null:
		b.take(porter)
	porter.barrow = b



func park() -> void :
	var b: = held()
	if b != null and porter != null and is_instance_valid(porter):
		var xf: = b.tick_xf()

		var fwd: = - xf.basis.z
		fwd.y = 0.0
		fwd = fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3.FORWARD
		var at: = Vector3(xf.origin.x, porter.global_position.y, xf.origin.z)
		b.lay(Transform3D(Basis.looking_at(fwd, Vector3.UP), at))
	hand = Hand.NONE
	if porter != null and is_instance_valid(porter):
		porter.barrow = null



func begin_hoist(at: Vector3, n: int) -> void :
	hoist_at = at + ROPE_OFF
	hoist_crates = n
	hoist_u = 0.0
	up.crates = 0



func end_hoist() -> void :
	down.crates = hoist_crates
	hoist_crates = 0
	hoist_u = 0.0
	hoist_at = Vector3.INF



func state() -> Array:
	return [hand, up.mode, up.rest.origin, up.rest.basis.get_rotation_quaternion(), up.crates, 
		down.mode, down.rest.origin, down.rest.basis.get_rotation_quaternion(), down.crates, 
		hoist_crates, snappedf(hoist_u, 0.004), hoist_at]


func apply_state(s: Array) -> void :
	hand = int(s[0])
	up.mode = int(s[1])
	up.rest = Transform3D(Basis(s[3] as Quaternion), s[2])
	up.crates = int(s[4])
	down.mode = int(s[5])
	down.rest = Transform3D(Basis(s[7] as Quaternion), s[6])
	down.crates = int(s[8])
	hoist_crates = int(s[9])
	hoist_u = float(s[10])
	hoist_at = s[11]

	var h: = held()
	for b: Barrow in [up, down]:
		if b == h and porter != null and is_instance_valid(porter):
			b.holder = porter
			b.mode = Barrow.Mode.PUSHED
		elif b.mode == Barrow.Mode.PUSHED:
			b.mode = Barrow.Mode.GROUND
		b.visible = b.mode != Barrow.Mode.HIDDEN
		if b.mode == Barrow.Mode.GROUND:
			b.global_transform = b.rest
			b.apply_layer()
	if porter != null and is_instance_valid(porter):
		porter.barrow = h


func _process(_delta: float) -> void :
	if porter != null and not is_instance_valid(porter):

		porter = null
		hand = Hand.NONE
		hoist_crates = 0
	_place_hoist()



func _place_hoist() -> void :
	if hoist_crates <= 0 or hoist_at == Vector3.INF:
		if _hoist.visible:
			_hoist.visible = false
		return
	_hoist.visible = true
	var u: = clampf(hoist_u, 0.0, 1.0)
	var e: = u * u * (3.0 - 2.0 * u)


	var top_y: = hoist_at.y
	var crate_y: = lerpf(top_y + 0.12, TunnelNet.FLOOR, e)
	var lift: = 1.0 - clampf(u / 0.12, 0.0, 1.0)

	var at: = hoist_at + Vector3(0.55 * lift, 0.0, 0.0)
	_hoist.global_position = Vector3.ZERO
	var stack_h: = 0.0
	for k in _hoist_crates.size():
		var c: = _hoist_crates[k]
		c.visible = k < hoist_crates
		c.global_position = Vector3(at.x, crate_y + CRATE_SIZE.y * 0.5 + stack_h, at.z)
		stack_h += CRATE_SIZE.y + 0.02
	var crate_top: = crate_y + stack_h


	var deck_under: = top_y - Arena.DECK_T
	var top_len: = maxf(top_y - maxf(crate_top, deck_under), 0.0)
	_rope_top.visible = top_len > 0.02 and lift < 0.5
	if _rope_top.visible:
		_rope_top.scale = Vector3(1.0, top_len, 1.0)
		_rope_top.global_position = Vector3(at.x, top_y - top_len * 0.5, at.z)
	var shaft_len: = maxf(deck_under - crate_top, 0.0)
	_rope_shaft.visible = shaft_len > 0.02
	if _rope_shaft.visible:
		_rope_shaft.scale = Vector3(1.0, shaft_len, 1.0)
		_rope_shaft.global_position = Vector3(at.x, deck_under - shaft_len * 0.5, at.z)
	var want: = TunnelNet.LAYER if crate_y < TunnelNet.BELOW_Y else 1
	if want != _hoist_layer:
		_hoist_layer = want
		for c in _hoist_crates:
			Soldier._apply_layer(c, want)


func shutdown() -> void :
	if up != null:
		up.hide_away()
	if down != null:
		down.hide_away()
	hoist_crates = 0
	if porter != null and is_instance_valid(porter):
		porter.barrow = null
