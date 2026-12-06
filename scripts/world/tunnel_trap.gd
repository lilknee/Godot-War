class_name TunnelTrap
extends Node3D















































static var enabled: = UserArgs.args.has("--tunneltraps")

enum Kind{PUNJI, WIRE, LOG, DEADFALL}

const KIND_NAME: = ["PUNJI PIT", "TRIPWIRE", "SPIKE LOG", "DEADFALL"]

const WORK: = [28.0, 22.0, 42.0, 46.0]
const CREW: = [1, 1, 2, 2]


const TRIGGER_R: = [0.72, 0.3, 0.3, 0.85]

const LOG_DAMAGE: = 92.0
const LOG_REACH: = 1.05
const DEADFALL_LETHAL: = 2.2
const DEADFALL_BLAST: = 3.6
const DEADFALL_DAMAGE: = 175.0

const SPOT_RANGE: = 7.0
const SPOT_DARK: = 0.5




const BLAST_R: = [4.0, 4.6, 4.2, 4.6]


const LOG_ROPE: = 1.0
const LOG_ARMED: = deg_to_rad(82.0)
const LOG_DAMP: = 2.6
const LOG_W: = 3.4
const TICK: = 0.1

var game: Node = null
var net: TunnelNet = null
var team: = 0
var kind: int = Kind.PUNJI
var cell: = Vector2i(-9999, -9999)
var built: = false
var sprung: = false

var spotted_by: = {}

var caught: = 0

var _anchor: = {}
var _centre: = Vector3.ZERO

var _along: = Vector3.FORWARD
var _across: = Vector3.RIGHT
var _mesh: MeshInstance3D = null
var _stakes: MeshInstance3D = null
var _lids: Array[Node3D] = []
var _pivot: Node3D = null
var _pivot_basis: = Basis.IDENTITY
var _swing_t: = -1.0
var _tick_t: = 0.0
var _look_t: = 0.0


func setup(g: Node, n: TunnelNet, in_team: int, c: Vector2i) -> void :
	game = g
	net = n
	team = in_team
	cell = c
	_anchor = n.fixture_anchor(c)
	_centre = n.centre_of(c)
	global_position = _centre

	var dir: Vector3 = _anchor.dir
	_across = dir
	_along = Vector3( - dir.z, 0.0, dir.x)
	name = "Trap_%s_%d_%d" % [KIND_NAME[kind].replace(" ", ""), c.x, c.y]



func raise() -> void :
	if built:
		return
	built = true
	_build()
	_refresh_visible()
	set_process(true)
	if net != null:
		net.traps_changed()





func blast_springs(at: Vector3) -> bool:
	if not built or sprung or at.y >= TunnelNet.BELOW_Y:
		return false
	var d: = at - _centre
	d.y = 0.0
	if d.length() > BLAST_R[kind]:
		return false
	return net == null or net.line_in_channel(Vector3(at.x, TunnelNet.FLOOR, at.z), _centre, 0.0)


func _build() -> void :
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var basis: = Basis(_across, Vector3.UP, - _along)
	var timber: = TunnelNet.COL_TIMBER * 0.8
	var dark: = Color(0.06, 0.05, 0.04)
	match kind:
		Kind.PUNJI:



			TunnelNet.push_box(v, n, cl, Vector3(0.0, 0.012, 0.0), Vector3(1.25, 0.01, 1.25), 
				dark, TrenchNet.KIND_BARE, basis)
			var sv: = PackedVector3Array()
			var sn: = PackedVector3Array()
			var sc: = PackedColorArray()
			for i in 3:
				for j in 3:
					TunnelNet.push_box(sv, sn, sc, Vector3(-0.4 + float(i) * 0.4, 0.14, -0.4 + float(j) * 0.4), 
						Vector3(0.035, 0.3, 0.035), Color(0.55, 0.48, 0.32), TrenchNet.KIND_TIMBER, basis)
			_stakes = _mesh_of(sv, sn, sc)
			_stakes.name = "Stakes"
			_stakes.visible = false
			add_child(_stakes)

			for side in [-1.0, 1.0]:
				var hinge: = Node3D.new()
				hinge.name = "Lid"
				hinge.transform = Transform3D(basis, basis * Vector3(0.63 * side, 0.03, 0.0))
				add_child(hinge)
				var lv: = PackedVector3Array()
				var ln: = PackedVector3Array()
				var lc: = PackedColorArray()
				for k in 4:
					TunnelNet.push_box(lv, ln, lc, Vector3(-0.31 * side, 0.0, -0.47 + float(k) * 0.31), 
						Vector3(0.6, 0.03, 0.27), TunnelNet.COL_FLOOR * (1.02 + 0.04 * float(k % 2)), 
						TrenchNet.KIND_EARTH)
				var lm: = _mesh_of(lv, ln, lc)
				lm.name = "Mat"
				hinge.add_child(lm)
				_lids.append(hinge)
		Kind.WIRE:

			TunnelNet.push_box(v, n, cl, Vector3(0.0, 0.22, 0.0), Vector3(TunnelNet.CHANNEL + 0.1, 0.012, 0.012), 
				Color(0.3, 0.28, 0.24), TrenchNet.KIND_TIMBER, basis)
			for side in [-1.0, 1.0]:
				TunnelNet.push_box(v, n, cl, Vector3(TunnelNet.CHANNEL * 0.5 * side, 0.15, 0.0), 
					Vector3(0.03, 0.3, 0.03), timber, TrenchNet.KIND_TIMBER, basis)
			TunnelNet.push_box(v, n, cl, Vector3(TunnelNet.CHANNEL * 0.5 - 0.06, 0.24, 0.06), 
				Vector3(0.09, 0.12, 0.09), Color(0.24, 0.28, 0.2), TrenchNet.KIND_TIMBER, basis)
		Kind.LOG:



			TunnelNet.push_box(v, n, cl, Vector3(0.0, 0.22, 0.0), Vector3(TunnelNet.CHANNEL + 0.1, 0.012, 0.012), 
				Color(0.3, 0.28, 0.24), TrenchNet.KIND_TIMBER, basis)
			_pivot = Node3D.new()
			_pivot.name = "Pivot"
			_pivot.transform = Transform3D(basis, basis * Vector3(0.0, TunnelNet.WALL_H - 0.12, 0.0))
			add_child(_pivot)
			var lv: = PackedVector3Array()
			var ln: = PackedVector3Array()
			var lc: = PackedColorArray()
			for side in [-0.55, 0.55]:
				TunnelNet.push_box(lv, ln, lc, Vector3(side, - LOG_ROPE * 0.5, 0.0), 
					Vector3(0.025, LOG_ROPE, 0.025), Color(0.36, 0.3, 0.2), TrenchNet.KIND_TIMBER)
			TunnelNet.push_box(lv, ln, lc, Vector3(0.0, - LOG_ROPE, 0.0), Vector3(1.55, 0.22, 0.22), 
				Color(0.36, 0.28, 0.17), TrenchNet.KIND_TIMBER)
			for i in 6:
				for a in [0.0, PI * 0.5, PI, PI * 1.5]:
					var r: = Basis(Vector3.RIGHT, a + float(i) * 0.4)
					TunnelNet.push_box(lv, ln, lc, Vector3(-0.6 + float(i) * 0.24, - LOG_ROPE, 0.0) + r * Vector3(0.0, 0.0, 0.2), 
						Vector3(0.03, 0.03, 0.22), Color(0.62, 0.56, 0.42), TrenchNet.KIND_TIMBER, r)
			var lm: = _mesh_of(lv, ln, lc)
			lm.name = "Log"
			_pivot.add_child(lm)
			_pivot_basis = basis
			_set_swing(LOG_ARMED)
		Kind.DEADFALL:

			TunnelNet.push_box(v, n, cl, Vector3(TunnelNet.CHANNEL * 0.5 - 0.35, TunnelNet.WALL_H * 0.5 - 0.06, 0.0), 
				Vector3(0.14, TunnelNet.WALL_H - 0.12, 0.14), timber, TrenchNet.KIND_TIMBER, basis)
			TunnelNet.push_box(v, n, cl, Vector3(0.0, TunnelNet.WALL_H - 0.18, 0.0), 
				Vector3(TunnelNet.CHANNEL + 0.3, 0.2, 0.26), timber * 0.9, TrenchNet.KIND_TIMBER, basis)
			TunnelNet.push_box(v, n, cl, Vector3(0.0, 0.22, 0.0), Vector3(TunnelNet.CHANNEL + 0.1, 0.012, 0.012), 
				Color(0.3, 0.28, 0.24), TrenchNet.KIND_TIMBER, basis)
	if not v.is_empty():
		_mesh = _mesh_of(v, n, cl)
		_mesh.name = "Trap"
		add_child(_mesh)


func _mesh_of(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray) -> MeshInstance3D:
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: = MeshInstance3D.new()
	mi.mesh = am
	mi.material_override = net.material() if net != null else null
	mi.layers = TunnelNet.LAYER
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi




func _refresh_visible() -> void :
	var pt: int = int(game.get("player_team")) if game != null else 0
	visible = built and (team == pt or spotted_by.has(pt) or sprung)



func tab_point() -> Vector3:
	return _centre + Vector3.UP * 0.6




func _process(delta: float) -> void :
	_look_t -= delta
	if _look_t <= 0.0:
		_look_t = 0.25
		_refresh_visible()

	if kind == Kind.LOG and _swing_t >= 0.0 and _pivot != null:
		_swing_t += delta
		var a: = LOG_ARMED * cos(_swing_t * LOG_W) * exp( - _swing_t / LOG_DAMP)
		_set_swing(a)
		if _swing_t > 14.0:
			_swing_t = -1.0
			_set_swing(0.0)






func _set_swing(a: float) -> void :
	if _pivot == null:
		return
	_pivot.transform.basis = _pivot_basis * Basis(Vector3.RIGHT, a)


func _physics_process(delta: float) -> void :
	if not built or sprung or Net.puppet() or game == null:
		return
	_tick_t -= delta
	if _tick_t > 0.0:
		return
	_tick_t = TICK
	_tick_trigger()
	_tick_spot(TICK)



func _tick_trigger() -> void :
	for s in game.near(_centre, 2.5):
		if s == null or not is_instance_valid(s) or s.dead or s.downed or s.team == team or not s.below:
			continue
		if _on_trigger(s.global_position):
			spring(s)
			return


func _on_trigger(p: Vector3) -> bool:
	var d: = p - _centre
	d.y = 0.0
	match kind:
		Kind.PUNJI, Kind.DEADFALL:
			return d.length() < TRIGGER_R[kind]
		_:
			return absf(d.dot(_along)) < TRIGGER_R[kind]\
			and absf(d.dot(_across)) < TunnelNet.CHANNEL * 0.5 + 0.1




func _tick_spot(dt: float) -> void :
	for s in game.near(_centre, SPOT_RANGE + 1.0):
		if s == null or not is_instance_valid(s) or s.dead or s.downed or s.team == team or not s.below:
			continue
		if spotted_by.has(s.team):
			continue
		var d: float = s.global_position.distance_to(_centre)
		if d > SPOT_RANGE:
			continue
		if not net.line_in_channel(s.global_position, _centre, 0.15):
			continue
		var chance: float = TrenchNet.MINE_SPOT_CHANCE * SPOT_DARK * dt\
		* (1.0 - clampf(d / SPOT_RANGE, 0.0, 0.9))
		if randf() < chance:
			mark_spotted(s.team)




func mark_spotted(by: int) -> void :
	if spotted_by.has(by):
		return
	spotted_by[by] = true
	_refresh_visible()
	if net != null:
		net.traps_changed()

	if game != null and game.get("net_game") != null and Net.tells()\
	and game.net_game.has_method("ev_trap_seen"):
		game.net_game.ev_trap_seen(cell, by)




func spring(by: Soldier = null, host: = true) -> void :
	if sprung:
		return
	sprung = true
	spotted_by[0] = true
	spotted_by[1] = true
	_refresh_visible()
	if net != null:
		net.traps_changed()

	if host and game != null and game.get("net_game") != null and Net.tells()\
	and game.net_game.has_method("ev_trap_spring"):
		game.net_game.ev_trap_spring(cell)
	var audio = game.get("audio") if game != null else null
	match kind:
		Kind.PUNJI:


			if _stakes != null:
				_stakes.visible = true
			for h in _lids:
				var side: = 1.0 if h.transform.origin.dot(_across) > 0.0 else -1.0
				var tw: = create_tween()
				tw.tween_property(h, "rotation:z", deg_to_rad(-70.0) * side, 0.28).set_ease(Tween.EASE_IN)
			if audio != null:
				audio.play("bounce", _centre, 0.7, -4.0)
			if host:
				for s in game.near(_centre, 1.6):
					if s == null or not is_instance_valid(s) or s.dead or s.downed or not s.below:
						continue
					var d: Vector3 = s.global_position - _centre
					d.y = 0.0
					if d.length() < 0.95:

						s.take_damage(maxf(s.hp, 1.0) + 0.5, null)
						caught += 1
						if audio != null:
							audio.play("down", s.global_position, 1.0, -2.0)
		Kind.WIRE:
			if _mesh != null:
				_mesh.visible = false
			var at: = _centre + _across * (TunnelNet.CHANNEL * 0.5 - 0.06) + Vector3.UP * 0.24
			if host:
				game.on_explosion(at, team, Vector3.UP, 0.9, ExplosionFX.Kind.GRENADE)
				var before: = _count_up(at, Grenade.BLAST)
				game.apply_blast(at, team, null, Grenade.LETHAL, Grenade.BLAST, Grenade.MAX_DAMAGE, 
					Vehicle.GRENADE_ARMOUR)
				caught += before - _count_up(at, Grenade.BLAST)
		Kind.LOG:
			_swing_t = 0.0
			if audio != null:
				audio.play("bounce", _centre, 0.55, -2.0)
			if host:

				for s in game.near(_centre, 2.5):
					if s == null or not is_instance_valid(s) or s.dead or s.downed or not s.below:
						continue
					var d: Vector3 = s.global_position - _centre
					d.y = 0.0
					if absf(d.dot(_along)) < LOG_REACH and absf(d.dot(_across)) < 0.95:
						s.take_damage(LOG_DAMAGE, null)


						s.knock_back(s.global_position - _along * signf(d.dot(_along) + 0.01) * 2.0, 1.6, false, 0.0)
						caught += 1
						if audio != null:
							audio.play("impact_stone", s.global_position, 0.8, -3.0)
		Kind.DEADFALL:
			if host:
				game.on_explosion(_centre + Vector3.UP * 1.2, team, Vector3.UP, 0.55, 
					ExplosionFX.Kind.GRENADE, -8.0)




				game.apply_blast(_centre + Vector3.UP * 1.0, team, null, DEADFALL_LETHAL, 
					DEADFALL_BLAST, DEADFALL_DAMAGE * 0.5)
				for s in game.near(_centre, 2.0):
					if s == null or not is_instance_valid(s) or s.dead or not s.below:
						continue
					var d: Vector3 = s.global_position - _centre
					d.y = 0.0
					if d.length() < TunnelNet.CELL * 0.5 + 0.2:
						s.take_damage(DEADFALL_DAMAGE, null)
						caught += 1
				net.collapse([cell], team, true)





func _count_up(at: Vector3, r: float) -> int:
	var n: = 0
	for s in game.near(at, r + 1.0):
		if s != null and is_instance_valid(s) and not s.dead and not s.downed and s.below\
		and s.global_position.distance_to(at) < r:
			n += 1
	return n


func shutdown() -> void :
	set_process(false)
	set_physics_process(false)
	if net != null and is_instance_valid(net):
		net.traps_changed()
