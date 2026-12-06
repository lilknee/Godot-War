class_name Sandbox
extends Node












































































































enum Phase{DEPLOY, FIGHT}


enum Drag{NONE, PRESS, BOX, TURN, TOOL}





const EDGE_KEEP: = 12.0







const APART_MIN: = 24.0











const RING_R: = 9.0
const POLE_H: = 11.0

const BAD_COL: = Color(0.75, 0.25, 0.2, 0.9)




const AUTO_SHARE: = 0.55
const AUTO_APART: = Vector2(200.0, 290.0)



const AUTO_STEP: = 4.0
const AUTO_REACH: = 60.0
const AUTO_ROOM: = 7.0





const CARD_REFRESH: = 0.2




const PICK_PX: = 22.0
const DRAG_PX: = 7.0



const TURN_MIN: = 2.5
const FACE_MIN: = 0.8

const EDGE_MAN: = 3.0
const EDGE_HULL: = 7.0

const SAY_FOR: = 2.6


static var SEL_COL: Color:
	get: return CommandLayer.MAN_COL





static var autodeploy: = UserArgs.args.has("--autodeploy")

var game: Game = null
var phase: int = Phase.DEPLOY


var side: = 0


var units: Array = []

var selected: Array = []





var _squads: Array = []
var _lifted: Array = []
var _lift_from: Array = []
var _front: Array = []
var _turned: Array = []

var _layer: CanvasLayer = null


const UI_GUIDE: = preload("res://scripts/ui/ui_guide.gd")
var _deploy_guide: CanvasLayer = null
var _bar: _DeployBar = null
var _veil: _Veil = null
var _marks: MeshInstance3D = null
var _cursor: = Vector3.INF
var _hover: Node3D = null
var _last_mp: = Vector2.INF
var _refused: = ""
var _refused_t: = 0.0

var _open: = false



var _drag: int = Drag.NONE
var _press_px: = Vector2.ZERO
var _press_unit: Node3D = null
var _press_shift: = false
var _box_to: = Vector2.ZERO



var _turn_units: Array = []
var _turn_from: Array = []
var _turn_pivot: = Vector3.ZERO
var _turn_ref: = INF
var _turn_by: = 0.0

var _turn_at: = Vector3.INF




var _start_on_spawn: = false
var harness_start: = false


var _fight_layer: CanvasLayer = null
var _strike_card: StrikeChip = null

var _nuke_card: NukeChip = null
var _card_t: = 0.0





const FIELD_GENERAL: = preload("res://scripts/ai/field_general.gd")
var general = null






var hand: SandboxHand = null

var note: SandboxNote = null

var mind: SandboxMind = null


var orders: SandboxOrders = null
var view: SandboxView = null

var build: SandboxBuild = null


var pause: TacticalPause = null

var _tray_live: = false
var tool: = {}
var _tray: SandboxTray = null


var _tool_from: = Vector3.INF
var _tool_to: = Vector3.INF
var _tool_mods: = 0

const ROUTE_RING: = 2.2

const DROP_MAN_R: = 2.4
const DROP_HULL_R: = 4.4


func setup(g: Game) -> void :
	game = g



	if game.cfg.sandbox_stale():
		game.cfg.forget_sandbox_spawns()
	for t in game.cfg.teams:
		units.append([])
		_squads.append([])
		_lifted.append(false)
		_lift_from.append(Vector3.INF)
		_front.append(Vector3.FORWARD)
		_turned.append(false)
	hand = SandboxHand.new()
	hand.setup(self)
	note = SandboxNote.new()
	note.setup(self)
	add_child(note)
	if SandboxMind.enabled:
		mind = SandboxMind.new()
		add_child(mind)
		mind.setup(self)
		SandboxTest.reset()
		orders = SandboxOrders.new()
		add_child(orders)
		orders.setup(self)
		view = SandboxView.new()
		add_child(view)
		view.setup(self)
	_build_marks()
	_build_overlay()
	_build_strike_card()


	pause = TacticalPause.i if TacticalPause.enabled else null

	if SandboxBuild.enabled:
		build = SandboxBuild.new()
		add_child(build)
		build.setup(self)




	apply()


	if Net.puppet():


		SandboxGoals.person_default(game)
		side = clampi(game.player_team, 0, game.cfg.teams - 1)
		_refresh()
		return







	if game.cfg.sandbox_placed() and not (game.cfg.auto_battle and not autodeploy):
		_start_on_spawn = true
	elif game.cfg.auto_battle and autodeploy and auto_place():
		apply()
		_start_on_spawn = true
	else:


		SandboxGoals.person_default(game)
		side = maxi(_first_unplaced(), 0)
		_refresh()


func fighting() -> bool:
	return phase == Phase.FIGHT



func _exit_tree() -> void :
	SandboxTest.reset()



func _sync() -> void :
	pass











func apply() -> void :
	if game == null or game.arena == null:
		return
	for t in game.cfg.teams:
		var p: Vector3 = game.cfg.sandbox_spawn(t)
		if p == Vector3.INF:
			continue
		while game.arena.spawns.size() <= t:
			game.arena.spawns.append(p)
		game.arena.spawns[t] = Vector3(p.x, 0.0, p.z)


	if Net.tells() and game.net_game != null:
		game.net_game.refresh_spawn_print()








func refusal(at: Vector3, for_side: int) -> String:
	if at == Vector3.INF:
		return "off the map"
	if game == null or game.arena == null:
		return ""
	var lim: float = game.arena.half - EDGE_KEEP
	if absf(at.x) > lim or absf(at.z) > lim:
		return "too near the edge of the map"
	if game.map != null and game.map.is_solid_world(at):
		return "there is something standing there"
	for t in game.cfg.teams:
		if t == for_side:
			continue
		var o: Vector3 = game.cfg.sandbox_spawn(t)
		if o == Vector3.INF:
			continue
		if o.distance_to(at) < APART_MIN:
			return "too close to %s" % Game.TEAM_NAME[t]
	return ""





func place(at: Vector3) -> bool:
	if phase != Phase.DEPLOY or game == null or Net.puppet():
		return false
	var why: = refusal(at, side)
	if not why.is_empty():
		_say(why)
		return false
	var t: = side
	var p: = Vector3(at.x, 0.0, at.z)
	var carried: bool = _lifted[t] and not (units[t] as Array).is_empty()
	var from: Vector3 = _lift_from[t]
	game.cfg.set_sandbox_spawn(t, p)
	if carried:
		_move_side(t, p - from)
	else:
		_deploy_side(t)
		hand.placed_whole(t)

	for o in game.cfg.teams:
		if o != t and _down(o):
			_face_enemy(o)
	_face_enemy(t)
	_refused = ""
	_advance_side()
	_refresh()
	return true




func undo() -> void :
	if phase != Phase.DEPLOY:
		return
	if _lifted[side]:
		_put_back(side)
	elif _down(side):
		lift()




func lift() -> void :
	var t: = side
	if phase != Phase.DEPLOY or not _down(t) or (units[t] as Array).is_empty():
		return
	_select([])
	_lifted[t] = true
	_lift_from[t] = game.cfg.sandbox_spawn(t)
	for u in _live(units[t]):
		u.visible = false
	game.cfg.set_sandbox_spawn(t, Vector3.INF)
	_hover = null
	_refresh()



func _put_back(t: int) -> void :
	if not _lifted[t]:
		return
	_lifted[t] = false
	game.cfg.set_sandbox_spawn(t, _lift_from[t])
	for u in _live(units[t]):
		u.visible = true
	_refresh()



func set_side(t: int) -> void :
	if t < 0 or t >= game.cfg.teams or t == side:
		return
	side = t
	tool = {}
	_select([])
	_draw()
	_refresh()



func select_all() -> void :
	if phase == Phase.DEPLOY and _down(side):
		_select(_live(units[side]))

















func auto_place() -> bool:
	if game == null or game.arena == null or game.arena.spawns.size() < game.cfg.teams:
		return false
	var mid: = Vector3.ZERO
	for t in game.cfg.teams:
		mid += game.arena.spawns[t]
	mid /= float(maxi(game.cfg.teams, 1))
	mid.y = 0.0
	game.cfg.forget_sandbox_spawns()
	for t in game.cfg.teams:
		var own: Vector3 = game.arena.spawns[t]
		var out: = Vector3(own.x - mid.x, 0.0, own.z - mid.z)
		var r: = clampf(out.length() * AUTO_SHARE, AUTO_APART.x * 0.5, AUTO_APART.y * 0.5)
		var want: = mid + (out.normalized() if out.length_squared() > 1.0
			else Vector3.RIGHT.rotated(Vector3.UP, TAU * t / float(game.cfg.teams))) * r
		var at: = _open_near(want, t)
		game.cfg.set_sandbox_spawn(t, at if at != Vector3.INF else Vector3(own.x, 0.0, own.z))
	return game.cfg.sandbox_placed()




func _open_near(want: Vector3, t: int) -> Vector3:
	if _open_ground(want, t):
		return want
	var r: = AUTO_STEP
	while r <= AUTO_REACH:
		var n: = maxi(8, int(TAU * r / AUTO_STEP))
		for i in n:
			var a: = TAU * float(i) / float(n)
			var p: = want + Vector3(cos(a), 0.0, sin(a)) * r
			if _open_ground(p, t):
				return p
		r += AUTO_STEP
	return Vector3.INF





func _open_ground(p: Vector3, t: int) -> bool:
	if not refusal(p, t).is_empty():
		return false
	var w = game.arena.get("water")
	if w != null and w.wet(Vector2(p.x, p.z), AUTO_ROOM):
		return false
	if game.map == null:
		return true
	for i in 8:
		var a: = TAU * float(i) / 8.0
		if game.map.is_solid_world(p + Vector3(cos(a), 0.0, sin(a)) * AUTO_ROOM):
			return false
	return true



func start() -> void :
	if phase == Phase.FIGHT or game == null or not game.cfg.sandbox_placed():
		return
	_end_drag(false)
	_select([])
	_keep_poses()
	phase = Phase.FIGHT
	tool = {}
	apply()
	_hide_deployment()
	game.begin_sandbox_fight()
	if build != null:
		build.on_fight()

	if not Net.puppet():
		SandboxGoals.hold_start(game)


		SandboxTest.reassert(game)
		SandboxSquads.mark_start(game)






func start_general() -> void :
	if general != null or Net.puppet() or not FIELD_GENERAL.enabled or game == null:
		return
	general = FIELD_GENERAL.new()
	add_child(general)


	general.skip_teams = SandboxGoals.held_teams(game.cfg)
	general.setup(game)
	for t in general.sides:
		if SandboxGoals.routed(game.cfg, t):
			general.sides[t].route = SandboxGoals.route(game.cfg, t)
	if general.sides.is_empty():
		general.queue_free()
		general = null




func commands_hull(v) -> bool:
	if general != null and general.commanded(v):
		return true
	return game != null and SandboxGoals.holds_hull(game.cfg, v)



func start_remote() -> void :
	if phase == Phase.FIGHT:
		return
	phase = Phase.FIGHT
	_hide_deployment()
	game.begin_sandbox_fight()
	if build != null:
		build.on_fight()


func _hide_deployment() -> void :
	_hover = null
	_cursor = Vector3.INF
	_draw()
	if _marks != null:
		_marks.visible = false
	if _layer != null:
		_layer.visible = false
	if _deploy_guide != null and is_instance_valid(_deploy_guide):
		_deploy_guide.queue_free()
	_deploy_guide = null






func on_round_spawned() -> void :
	if game == null or Net.puppet():
		return
	if phase == Phase.DEPLOY:
		for t in game.cfg.teams:
			if game.cfg.sandbox_spawn(t) != Vector3.INF and (units[t] as Array).is_empty():
				_deploy_side(t)
		side = 0
		if _start_on_spawn:
			_start_on_spawn = false
			harness_start = true
			start()
			return
		_refresh()
		return
	for t in game.cfg.teams:
		units[t] = _round_units(t)
		_squads[t] = []
		_pose_side(t, true)




func held() -> Array:
	var out: Array = []
	for t in units.size():
		out.append_array(_live(units[t]))
		for sq in _squads[t]:
			if is_instance_valid(sq):
				out.append(sq)
	return out




func has_deployed() -> bool:
	for t in units.size():
		if not _live(units[t]).is_empty():
			return true
	return false



func is_placed(t: int) -> bool:
	return _down(t)


func _down(t: int) -> bool:
	return game != null and game.cfg.sandbox_spawn(t) != Vector3.INF\
	and not bool(_lifted[t] if t < _lifted.size() else false)


func _first_unplaced() -> int:
	for t in game.cfg.teams:
		if game.cfg.sandbox_spawn(t) == Vector3.INF:
			return t
	return -1







func _deploy_side(t: int) -> void :
	apply()

	if hand != null and hand.by_hand(t):
		_squads[t] = []
		units[t] = hand.replay(t)
		_lifted[t] = false
		_front[t] = game.inward_of(t)
		_turned[t] = true
		_pose_side(t)
		return
	var sq: Array = []
	units[t] = game.sandbox_deploy_side(t, phase == Phase.DEPLOY, sq)
	_squads[t] = sq
	_lifted[t] = false
	_front[t] = game.inward_of(t)
	_turned[t] = false
	if not _pose_side(t):
		_face_enemy(t)




func _move_side(t: int, by: Vector3) -> void :
	apply()
	var list: = _live(units[t])
	for u in list:
		var p: Vector3 = u.global_position
		u.global_position = Vector3(p.x + by.x, p.y, p.z + by.z)
		u.visible = true
	_lifted[t] = false
	_settle(list)



func _round_units(t: int) -> Array:
	var out: Array = []
	for s in game.soldiers:
		if is_instance_valid(s) and s.team == t and not s.dead:
			out.append(s)
	for v in game.vehicles:
		if is_instance_valid(v) and v.team == t and not v.dead and not v.dressing\
		and not v.has_meta(&"net_map"):
			out.append(v)
	return out






func _pose_side(t: int, fighting: = false) -> bool:
	var poses: Array = game.cfg.sandbox_pose(t)
	var list: Array = units[t]
	if poses.is_empty() or list.is_empty():
		return false
	var took: = 0
	for i in mini(poses.size(), list.size()):
		var p = poses[i]
		var u = list[i]
		if not (p is Array) or (p as Array).size() < 4 or not is_instance_valid(u)\
		or String(p[0]) != _tag(u):
			continue
		_set_pose(u, Vector3(float(p[1]), 0.0, float(p[2])), float(p[3]))
		took += 1
	if took == 0:
		return false
	_settle(_live(list))
	_turned[t] = true
	if fighting:
		for u in _live(list):
			if u is Vehicle and (u as Vehicle).heli == null and (u as Vehicle).dest != Vector3.INF:
				(u as Vehicle).order_to((u as Vehicle).dest)
	return true



func _keep_poses() -> void :
	var all: Array = []
	var any: = false
	for t in game.cfg.teams:
		var row: Array = []
		for u in _live(units[t]):
			var p: Vector3 = u.global_position


			var sec: = -1
			var book_id: = ""
			if u is Soldier and (u as Soldier).brain != null and is_instance_valid((u as Soldier).brain):
				var sq = (u as Soldier).brain.squad
				sec = (_squads[t] as Array).find(sq)
				if sq != null and is_instance_valid(sq) and sq.has_meta(&"sandbox_squad"):
					book_id = String(sq.get_meta(&"sandbox_squad"))
			row.append([_tag(u), snappedf(p.x, 0.01), snappedf(p.z, 0.01), 
				snappedf(_yaw(u), 0.0001), sec, book_id])
		any = any or not row.is_empty()
		all.append(row)
	if any:
		game.cfg.sandbox_poses = all




func _face_enemy(t: int) -> void :
	if _turned[t] or _lifted[t]:
		return
	var list: = _live(units[t])
	if list.is_empty():
		return
	var pivot: = _middle(list)
	var foe: = _enemy_point(t)
	var want: = Vector3(foe.x - pivot.x, 0.0, foe.z - pivot.z)
	var front: Vector3 = _front[t]
	if want.length_squared() < 1.0 or front.length_squared() < 0.01:
		return
	var by: = wrapf(_bearing(want) - _bearing(front), - PI, PI)
	if absf(by) < 0.02:
		return
	_rotate(list, _snapshot(list), pivot, by)
	_front[t] = want.normalized()
	_settle(list)




func _enemy_point(t: int) -> Vector3:
	var sum: = Vector3.ZERO
	var n: = 0
	for o in game.cfg.teams:
		if o == t:
			continue
		var p: Vector3 = game.cfg.sandbox_spawn(o)
		if p == Vector3.INF and _lifted[o]:
			p = _lift_from[o]
		if p == Vector3.INF and o < game.arena.spawns.size():
			p = game.arena.spawns[o]
		if p == Vector3.INF:
			continue
		sum += p
		n += 1
	return sum / float(n) if n > 0 else Vector3.ZERO





func _settle(list: Array) -> void :
	if game.arena == null or game.map == null:
		return
	var lim_m: float = game.arena.half - EDGE_MAN
	var lim_h: float = game.arena.half - EDGE_HULL
	var taken: Array[Vector3] = []
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and not list.has(v):
			taken.append(Vector3(v.global_position.x, 0.0, v.global_position.z))
	for u in list:
		if not is_instance_valid(u):
			continue
		var p: Vector3 = u.global_position
		if u is Soldier:
			var q: = Vector3(clampf(p.x, - lim_m, lim_m), 0.0, clampf(p.z, - lim_m, lim_m))
			u.global_position = game._free_spot(q)
		elif u is Vehicle:
			var v: = u as Vehicle
			var q: = Vector3(clampf(p.x, - lim_h, lim_h), 0.0, clampf(p.z, - lim_h, lim_h))
			var at: Vector3 = game._free_vehicle_spot(q, taken)
			taken.append(at)
			v.global_position = Vector3(at.x, v.global_position.y, at.z)
			if v.heli != null:
				if game.helipad != null and v.heli.pad != Vector3.INF:
					game.helipad.move(v.heli.pad, at)
				v.heli.pad = Vector3(at.x, 0.0, at.z)
		u.reset_physics_interpolation()




func _rotate(list: Array, from: Array, pivot: Vector3, by: float) -> void :
	for i in mini(list.size(), from.size()):
		var u = list[i]
		if not is_instance_valid(u):
			continue
		var f: Array = from[i]
		var off: Vector3 = f[0] - pivot
		off.y = 0.0
		_set_pose(u, pivot + off.rotated(Vector3.UP, by), float(f[1]) + by)



func _snapshot(list: Array) -> Array:
	var out: Array = []
	for u in list:
		out.append([u.global_position, _yaw(u)])
	return out




func _set_pose(u: Node3D, at: Vector3, yaw: float) -> void :
	var fwd: = Vector3( - sin(yaw), 0.0, - cos(yaw))
	var p: = Vector3(at.x, u.global_position.y, at.z)
	if u is Soldier:
		var s: = u as Soldier
		s.look_at_from_position(p, p + fwd, Vector3.UP)
		s.desired_facing = fwd
	else:
		u.global_position = p
		u.global_rotation = Vector3(0.0, yaw, 0.0)
	u.reset_physics_interpolation()



static func _yaw(u: Node3D) -> float:
	var f: = - u.global_transform.basis.z
	return atan2( - f.x, - f.z)



static func _bearing(v: Vector3) -> float:
	return atan2(v.x, v.z)



static func _tag(u) -> String:
	if u is Soldier:
		var s: = u as Soldier
		return "s%d" % (s.cls.kind if s.cls != null else -1)
	if u is Vehicle:
		return "v%d" % (u as Vehicle).kind
	return ""


static func _middle(list: Array) -> Vector3:
	var c: = Vector3.ZERO
	for u in list:
		c += u.global_position
	c /= float(maxi(list.size(), 1))
	return Vector3(c.x, 0.0, c.z)



static func _live(list: Array) -> Array:
	var out: Array = []
	for u in list:
		if is_instance_valid(u) and not bool(u.get("dead")):
			out.append(u)
	return out




func _select(list: Array) -> void :
	for u in selected:
		if is_instance_valid(u) and u is Soldier:
			(u as Soldier).selected = false
	selected = []
	for u in list:
		if is_instance_valid(u) and not selected.has(u):
			selected.append(u)
			if u is Soldier:
				(u as Soldier).selected = true
	_draw()
	_refresh()




func _click(u: Node3D) -> void :
	if u != null and is_instance_valid(u):
		var t: int = u.team
		if _press_shift and t == side and not selected.is_empty():
			var now: = selected.duplicate()
			if now.has(u):
				now.erase(u)
			else:
				now.append(u)
			_select(now)
			return
		side = t
		_select([u])
		return
	if not _down(side):
		place(_ground_at(get_viewport().get_mouse_position()))
	elif not selected.is_empty():
		_select([])




func _box_select(r: Rect2) -> void :
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var best: Array = []
	var of: = side
	for t in game.cfg.teams:
		if not _down(t):
			continue
		var got: Array = []
		for u in _live(units[t]):
			var at: Vector3 = u.global_position + Vector3.UP * (1.0 if u is Soldier else 1.2)
			if not cam.is_position_behind(at) and r.has_point(cam.unproject_position(at)):
				got.append(u)
		if got.is_empty():
			continue
		if t == side:
			best = got
			of = t
			break
		if got.size() > best.size():
			best = got
			of = t
	side = of
	_select(best)





func _pick(mp: Vector2) -> Node3D:
	var cam: Camera3D = game.view_camera() if game != null else null
	if cam == null:
		return null
	var mid: = _ground_at(mp, 1.1)
	if mid != Vector3.INF:
		for t in game.cfg.teams:
			if not _down(t):
				continue
			for u in _live(units[t]):
				if u is Vehicle and _over_hull(u as Vehicle, mid):
					return u
	var best: Node3D = null
	var best_d: = PICK_PX
	for t in game.cfg.teams:
		if not _down(t):
			continue
		for u in _live(units[t]):
			if not (u is Soldier):
				continue
			var at: Vector3 = u.global_position + Vector3.UP * 1.0
			if cam.is_position_behind(at):
				continue
			var d: = cam.unproject_position(at).distance_to(mp)
			if d < best_d:
				best_d = d
				best = u
	return best


static func _over_hull(v: Vehicle, p: Vector3) -> bool:
	var h: Vector3 = _hull_size(v)
	var l: Vector3 = v.global_transform.affine_inverse() * Vector3(p.x, v.global_position.y, p.z)
	return absf(l.x) <= h.x * 0.5 + 0.4 and absf(l.z) <= h.z * 0.5 + 0.4


static func _hull_size(v: Vehicle) -> Vector3:
	if v.kind >= 0 and v.kind < Vehicle.HULL.size():
		return Vehicle.HULL[v.kind]
	return Vector3(3.3, 2.3, 6.7)




func _begin_turn() -> void :
	var u: = _press_unit
	if not selected.has(u):
		side = u.team
		_select([u])
	_turn_units = _live(selected)
	_turn_from = _snapshot(_turn_units)
	var at: Vector3 = u.global_position
	_turn_pivot = _middle(_turn_units) if _turn_units.size() > 1 else Vector3(at.x, 0.0, at.z)
	_turn_ref = INF
	_turn_by = 0.0
	_drag = Drag.TURN




func _turn_to(g: Vector3) -> void :
	if g == Vector3.INF or _turn_units.is_empty():
		return
	_turn_at = g
	var d: = Vector3(g.x - _turn_pivot.x, 0.0, g.z - _turn_pivot.z)
	if _turn_units.size() == 1:
		if d.length() < FACE_MIN:
			return
		var want: = atan2( - d.x, - d.z)
		var u = _turn_units[0]
		if not is_instance_valid(u):
			return
		_turn_by = want - float(_turn_from[0][1])
		_set_pose(u, u.global_position, want)
		return
	if d.length() < TURN_MIN:
		return
	if _turn_ref == INF:
		_turn_ref = _bearing(d)
		return
	_turn_by = wrapf(_bearing(d) - _turn_ref, - PI, PI)
	_rotate(_turn_units, _turn_from, _turn_pivot, _turn_by)




func _commit_turn() -> void :
	if _turn_units.is_empty() or absf(_turn_by) < 0.001:
		return
	_settle(_turn_units)
	var t: int = _turn_units[0].team
	if t >= 0 and t < _turned.size():
		_turned[t] = true




func _end_drag(cancel: bool) -> void :
	if cancel and _drag == Drag.TURN:
		for i in mini(_turn_units.size(), _turn_from.size()):
			var u = _turn_units[i]
			if is_instance_valid(u):
				_set_pose(u, _turn_from[i][0], float(_turn_from[i][1]))
	_drag = Drag.NONE
	_press_unit = null
	_turn_units = []
	_turn_from = []
	_turn_at = Vector3.INF
	_tool_from = Vector3.INF
	_tool_to = Vector3.INF
	if _veil != null:
		_veil.queue_redraw()
	_draw()
	_refresh()


func _say(why: String) -> void :
	_refused = why
	_refused_t = SAY_FOR
	_refresh()







func _unhandled_input(e: InputEvent) -> void :
	if phase != Phase.DEPLOY or game == null:
		return

	if build != null and build.layer_busy():
		return

	if Net.puppet():
		if not joiner_hands() or tool.is_empty() or not (e is InputEventMouseButton) or not e.pressed:
			return
		var jb: = e as InputEventMouseButton
		var jp: = get_viewport().get_mouse_position()
		if jb.button_index == MOUSE_BUTTON_LEFT:
			_drag = Drag.TOOL
			_press_px = jp
			_tool_from = _ground_at(jp)
			_tool_to = _tool_from
			_tool_mods = 2 if jb.is_command_or_control_pressed() else (1 if jb.shift_pressed else 0)
		elif jb.button_index == MOUSE_BUTTON_RIGHT:
			arm({})
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton and e.pressed:
		var mb: = e as InputEventMouseButton
		var mp: = get_viewport().get_mouse_position()
		if mb.button_index == MOUSE_BUTTON_LEFT:

			if not tool.is_empty():
				_drag = Drag.TOOL
				_press_px = mp
				_tool_from = _ground_at(mp)
				_tool_to = _tool_from
				_tool_mods = 2 if mb.is_command_or_control_pressed() else (1 if mb.shift_pressed else 0)
				get_viewport().set_input_as_handled()
				return
			var u: = _pick(mp)

			if mb.shift_pressed and u == null:
				return
			_drag = Drag.PRESS
			_press_px = mp
			_box_to = mp
			_press_unit = u
			_press_shift = mb.shift_pressed
			get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:



			if tool.get("route", false) and SandboxGoals.pop_point(game.cfg, side):
				_draw()
				_refresh()
			elif not tool.is_empty():
				arm({})
			elif not selected.is_empty():
				_select([])
			else:
				undo()
			get_viewport().set_input_as_handled()
		return
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var k: = e as InputEventKey
	match k.keycode:
		KEY_TAB:


			set_side(wrapi(side + 1, 0, game.cfg.teams))
		KEY_A:

			if not k.is_command_or_control_pressed():
				return
			select_all()
		KEY_BACKSPACE, KEY_DELETE:

			if not selected.is_empty():
				remove_selected()
			else:
				undo()
		KEY_ESCAPE:
			if tool.is_empty():
				return
			arm({})
		KEY_ENTER, KEY_KP_ENTER:
			if game.cfg.sandbox_placed():
				start()
			else:
				_say("every side needs putting down first")
		_:
			return
	get_viewport().set_input_as_handled()


func _input(e: InputEvent) -> void :


	if phase == Phase.FIGHT and _tray_live and not tool.is_empty() and _drag == Drag.NONE\
	and e is InputEventMouseButton and e.pressed and ( not Net.puppet() or joiner_hands()):
		var mp0: = get_viewport().get_mouse_position()
		if get_viewport().gui_get_hovered_control() == null:
			var mb: = e as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_drag = Drag.TOOL
				_press_px = mp0
				_tool_from = _ground_at(mp0)
				_tool_to = _tool_from
				_tool_mods = 2 if mb.is_command_or_control_pressed() else (1 if mb.shift_pressed else 0)
				get_viewport().set_input_as_handled()
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				if tool.get("route", false) and SandboxGoals.pop_point(game.cfg, side):
					_goal_live(side)
					_draw()
					_refresh()
				else:
					arm({})
				get_viewport().set_input_as_handled()
		return
	if _drag == Drag.NONE or (phase != Phase.DEPLOY and _drag != Drag.TOOL):
		return
	var mp: = get_viewport().get_mouse_position()
	if e is InputEventMouseMotion:
		_drag_to(mp)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
		_drag_end(mp)
		get_viewport().set_input_as_handled()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
		_end_drag(true)
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and (e as InputEventKey).keycode == KEY_ESCAPE:
		_end_drag(true)
		get_viewport().set_input_as_handled()


func _drag_to(mp: Vector2) -> void :
	match _drag:
		Drag.PRESS:
			if mp.distance_to(_press_px) < DRAG_PX:
				return
			if _press_unit != null and is_instance_valid(_press_unit):
				_begin_turn()
			else:
				_drag = Drag.BOX
			_drag_to(mp)
		Drag.BOX:
			_box_to = mp
			_veil.queue_redraw()
		Drag.TURN:
			_turn_to(_ground_at(mp))
			_draw()
		Drag.TOOL:
			_tool_to = _ground_at(mp)
			_draw()


func _drag_end(mp: Vector2) -> void :
	match _drag:
		Drag.PRESS:
			_click(_press_unit)
		Drag.BOX:
			_box_select(Rect2(_press_px, Vector2.ZERO).expand(mp))
		Drag.TURN:
			_commit_turn()
		Drag.TOOL:
			_tool_release(mp)
	_end_drag(false)




func _ground_at(mp: Vector2, y: = 0.0) -> Vector3:
	var cam: Camera3D = game.view_camera() if game != null else null
	if cam == null:
		return Vector3.INF
	var from: = cam.project_ray_origin(mp)
	var dir: = cam.project_ray_normal(mp)
	if absf(dir.y) < 0.0001:
		return Vector3.INF
	var t: = (y - from.y) / dir.y
	if t < 0.0:
		return Vector3.INF
	return from + dir * t


func _over_ui(mp: Vector2) -> bool:
	if _tray != null and _tray.is_visible_in_tree() and _tray.get_global_rect().has_point(mp):
		return true
	return _bar != null and _bar.is_visible_in_tree() and _bar.get_global_rect().has_point(mp)




func _ghost_up() -> bool:
	if build != null and (build.layer_busy() or build.panel_shown()) and phase == Phase.DEPLOY:
		return false
	if Net.puppet():
		return joiner_hands() and not tool.is_empty() and (_drag == Drag.NONE or _drag == Drag.TOOL)
	if not tool.is_empty():
		return _drag == Drag.NONE or _drag == Drag.TOOL
	return _drag == Drag.NONE and not _down(side)





func joiner_hands() -> bool:
	return Net.puppet() and game != null and game.human_team(game.player_team)




func arm(t: Dictionary) -> void :
	if (phase != Phase.DEPLOY and not _tray_live) or (Net.puppet() and not joiner_hands()):
		return
	if _drag == Drag.TOOL:
		_end_drag(true)
	tool = t
	if not t.is_empty():
		_select([])
	_last_mp = Vector2.INF
	_draw()
	_refresh()



func set_goal(t: int, k: int) -> void :

	if Net.puppet():
		if joiner_hands() and t == game.player_team:
			SandboxGoals.set_kind(game.cfg, t, k)
			SandboxNet.send(game, SandboxNet.GOAL, [k])
			_refresh()
		return
	var was: = SandboxGoals.kind(game.cfg, t)
	SandboxGoals.set_kind(game.cfg, t, k)
	if phase == Phase.FIGHT and was != k:
		_goal_live(t)
	if k == SandboxGoals.Kind.ROUTE:
		arm({"route": true})
	elif tool.get("route", false):
		arm({})
	_draw()
	_refresh()


func clear_route(t: int) -> void :
	SandboxGoals.clear_route(game.cfg, t)
	if phase == Phase.FIGHT:
		_goal_live(t)
	_draw()
	_refresh()





func _goal_live(t: int) -> void :
	if game.human_team(t):
		if SandboxGoals.holds(game.cfg, t):
			SandboxGoals.hold_start(game)
		return
	if SandboxGoals.holds(game.cfg, t):
		if general != null and general.sides.has(t):
			general.drop_side(t)
		SandboxGoals.hold_start(game)
		return
	if general == null:
		start_general()
	elif not general.sides.has(t):
		general.add_side(t)
	if general != null and general.sides.has(t):
		general.sides[t].route = SandboxGoals.route(game.cfg, t) if SandboxGoals.routed(game.cfg, t) else []
		general.sides[t].route_i = 0



func add_waypoint(at: Vector3) -> void :
	var why: = _hand_refusal(at)
	if not why.is_empty():
		_say(why)
		return
	if not SandboxGoals.add_point(game.cfg, side, at):
		_say("a route takes %d waypoints at most" % SandboxGoals.MAX_POINTS)
		return
	_refused = ""
	if phase == Phase.FIGHT:
		_goal_live(side)
	_draw()
	_refresh()




func show_tray(on: bool) -> void :
	if phase != Phase.FIGHT or (Net.puppet() and not joiner_hands()) or _layer == null:
		return
	_tray_live = on
	if not on:
		tool = {}
		_end_drag(true)

	elif build != null and build.panel_shown():
		build.show_panel(false)
	_layer.visible = on
	if _bar != null:
		_bar.visible = false
	if _marks != null:
		_marks.visible = on
	_last_mp = Vector2.INF
	_draw()
	_refresh()


func tray_shown() -> bool:
	return phase == Phase.DEPLOY or _tray_live






func _release_live(made: Array) -> void :
	var men: Array = []
	var brains: Array = []
	var squads: Array = []
	var hulls: Array = []
	for u in made:
		if not is_instance_valid(u):
			continue
		if u is Soldier:
			men.append(u)
			var b = (u as Soldier).brain
			if b != null and is_instance_valid(b):
				brains.append(b)
				if b.squad != null and not squads.has(b.squad):
					squads.append(b.squad)
		elif u is Vehicle:
			hulls.append(u)
	game.sandbox_hold(men + squads + hulls, false)
	var t: = side
	if general != null and general.sides.has(t):
		general.take_in(t, brains, hulls)
		return
	for sq in squads:
		SandboxGoals.hold_squad(sq)
	for v in hulls:
		if (v as Vehicle).heli == null:
			(v as Vehicle).stop()



func remove_selected() -> void :
	var list: = _live(selected)
	_select([])
	_hover = null
	hand.remove(list)
	_draw()
	_refresh()




func _hand_refusal(at: Vector3) -> String:
	if at == Vector3.INF:
		return "off the map"
	var lim: float = game.arena.half - EDGE_KEEP
	if absf(at.x) > lim or absf(at.z) > lim:
		return "too near the edge of the map"
	return ""




func _tool_release(mp: Vector2) -> void :
	var at: = _tool_from
	if at == Vector3.INF or tool.is_empty():
		return
	var dragged: = mp.distance_to(_press_px) >= DRAG_PX * 2.0 and _tool_to != Vector3.INF
	if tool.get("route", false):
		add_waypoint(_tool_to if dragged else at)
		return
	var why: = _hand_refusal(at)
	if not why.is_empty():
		_say(why)
		return


	if tool.has("preset"):
		var pc: Dictionary = tool.preset
		if Net.puppet():
			SandboxNet.send(game, SandboxNet.PRESET, [String(pc.squad), at])
			hand.take_kinds(side, SandboxSquadCards.roster(game, side, int(pc.def)))
		else:
			var made_sq: = hand.preset(side, int(pc.def), at)
			if phase == Phase.FIGHT:
				_release_live(made_sq)
		_after_drop()
		return


	if tool.has("squad"):
		if Net.puppet():
			SandboxNet.send(game, SandboxNet.SQUAD, [SandboxNet.squad_spec(tool.squad), at])
			for p in tool.squad:
				hand._take(side, p[0], int(p[1]))
		else:
			var put: = hand.squad(side, tool.squad, at)
			if phase == Phase.FIGHT:
				_release_live(put)
		_after_drop()
		return

	if Net.puppet():
		var card: Dictionary = tool.get("card", {})
		var r: = Vector3(_tool_to.x - at.x, 0.0, _tool_to.z - at.z).length() if dragged else 0.0
		var n: int = -1 if tool.get("all", false) else int([1, 5, 25][clampi(_tool_mods, 0, 2)])
		SandboxNet.send(game, SandboxNet.DROP, SandboxNet.drop_args(card, at, n, r))
		if card.is_empty() or n < 0:
			hand.placed_whole(side)
		elif r > 0.0:
			hand._take(side, card, maxi(hand.left_of(side, card), 1))
		else:
			hand._take(side, card, n)
		if not hand.any_left(side) and phase == Phase.DEPLOY:
			tool = {}
		_draw()
		_refresh()
		return
	var made: Array = []
	if dragged:
		var r: = Vector3(_tool_to.x - at.x, 0.0, _tool_to.z - at.z).length()
		made = hand.scatter(side, tool.get("card", {}), at, r)
	elif tool.get("all", false):

		if phase == Phase.DEPLOY and not _down(side) and _live(units[side]).is_empty() and not _lifted[side]:
			tool = {}
			place(at)
			return
		made = hand.drop_rest(side, at)
	else:
		made = hand.drop(side, tool.card, at, [1, 5, 25][clampi(_tool_mods, 0, 2)])
	if phase == Phase.FIGHT:
		_release_live(made)
	_after_drop()




func _after_drop() -> void :
	_refused = ""
	if phase == Phase.FIGHT:
		_last_mp = Vector2.INF
		_draw()
		_refresh()
		return
	for o in game.cfg.teams:
		if o != side and _down(o):
			_face_enemy(o)


	if tool.has("preset"):
		_last_mp = Vector2.INF
		_draw()
		_refresh()
		return
	if not hand.any_left(side):
		tool = {}
	_advance_side()
	_last_mp = Vector2.INF
	_draw()
	_refresh()





func _advance_side() -> void :
	if hand == null or hand.any_left(side):
		return
	for k in range(1, game.cfg.teams):
		var o: = (side + k) % game.cfg.teams
		if not _down(o) and not bool(_lifted[o]) and _live(units[o]).is_empty():
			tool = {}
			side = o
			_select([])
			return



func on_ground(t: int) -> Vector2i:
	var men: = 0
	var hulls: = 0
	for u in _live(units[t] if t >= 0 and t < units.size() else []):
		if u is Soldier:
			men += 1
		elif u is Vehicle:
			hulls += 1
	return Vector2i(men, hulls)



func _tool_r() -> float:
	if tool.get("route", false):
		return ROUTE_RING
	if tool.get("all", false):
		return RING_R
	if tool.has("squad") or tool.has("preset"):
		return DROP_MAN_R * 1.6
	var c = tool.get("card", {})
	return DROP_HULL_R if c is Dictionary and int(c.get("hull", -1)) >= 0 else DROP_MAN_R


func _process(d: float) -> void :
	if phase != Phase.DEPLOY:
		_tick_strike_card(d)
		if not _tray_live:
			return

	var ui = game.hud.get("ui_on") if game != null and game.hud != null else true
	if _layer != null and _layer.visible != (ui != false):
		_layer.visible = ui != false
	if _refused_t > 0.0:
		_refused_t -= d
		if _refused_t <= 0.0:
			_refused = ""
			_refresh()
	if Net.puppet() and tool.is_empty():
		return
	var mp: = get_viewport().get_mouse_position()
	if mp.distance_squared_to(_last_mp) < 0.25:
		return
	_last_mp = mp
	var over: = _over_ui(mp)
	var redraw: = false
	var p: = Vector3.INF if over or not _ghost_up() else _ground_at(mp)
	if p != _cursor:
		_cursor = p
		redraw = true


	if _drag == Drag.NONE and phase == Phase.DEPLOY:
		var h: Node3D = null if over else _pick(mp)
		if h != _hover:
			_hover = h
			redraw = true
	if redraw:
		_draw()






















func _build_strike_card() -> void :
	_fight_layer = CanvasLayer.new()
	_fight_layer.name = "StrikeCard"


	_fight_layer.layer = 10
	_fight_layer.visible = false
	add_child(_fight_layer)

	_strike_card = StrikeChip.new()
	_strike_card.name = "AirStrike"
	_strike_card.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_strike_card.offset_top = - Dossier.MARGIN - Dossier.TAB_H
	_strike_card.offset_bottom = - Dossier.MARGIN
	_place_chip(null)
	_strike_card.pressed.connect(_on_strike_card)
	_fight_layer.add_child(_strike_card)

	if NukeStrike.enabled:
		_nuke_card = NukeChip.new()
		_nuke_card.name = "Nuke"
		_nuke_card.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		_nuke_card.pressed.connect(_on_nuke_card)
		_fight_layer.add_child(_nuke_card)




func _place_chip(c) -> void :
	var x: = Dossier.MARGIN
	var d = c.get("_dossier") if c != null else null
	if d != null and is_instance_valid(d):
		var end: float = d.tab_end()
		if end > 0.0:
			x = end + Dossier.SEP
	_strike_card.offset_left = x
	_strike_card.offset_right = x + _strike_card.custom_minimum_size.x
	_strike_card.offset_top = - Dossier.MARGIN - Dossier.TAB_H
	_strike_card.offset_bottom = - Dossier.MARGIN

	if _nuke_card != null:
		var nx: = x + (_strike_card.custom_minimum_size.x + Dossier.SEP
			if _strike_card.visible else 0.0)
		_nuke_card.offset_left = nx
		_nuke_card.offset_right = nx + _nuke_card.custom_minimum_size.x
		_nuke_card.offset_top = - Dossier.MARGIN - Dossier.TAB_H
		_nuke_card.offset_bottom = - Dossier.MARGIN





func _tick_strike_card(delta: float) -> void :
	if _fight_layer == null:
		return



	var c = game.command
	var ui = game.hud.get("ui_on") if game.hud != null else true

	var on: bool = is_instance_valid(c) and c.free_strikes\
	and (c.strikes_ready() > 0 or _nuke_card != null) and ui != false and phase == Phase.FIGHT
	if _fight_layer.visible != on:
		_fight_layer.visible = on
		_card_t = 0.0
	if not on:
		return
	_card_t -= delta
	if _card_t > 0.0:
		return
	_card_t = CARD_REFRESH
	_refresh_strike_card(c)



func _refresh_strike_card(c) -> void :
	_strike_card.visible = c.strikes_ready() > 0
	_strike_card.set_active(c.airstrike_active())

	if _nuke_card != null:
		_nuke_card.set_active(c.nuke_active())
		_nuke_card.set_busy(NukeStrike.any_live())
	_place_chip(c)


func _on_strike_card() -> void :
	var c = game.command
	if not is_instance_valid(c):
		return
	c.toggle_airstrike()
	_refresh_strike_card(c)
	_card_t = CARD_REFRESH



func strike_card() -> StrikeChip:
	return _strike_card



func _on_nuke_card() -> void :
	var c = game.command
	if not is_instance_valid(c):
		return
	c.toggle_nuke()
	_refresh_strike_card(c)
	_card_t = CARD_REFRESH



func nuke_card() -> NukeChip:
	return _nuke_card










class StrikeChip:
	extends Button

	const WORD: = "AIR STRIKE"
	const KEY: = "P"

	const CAP: = 15.0


	const PLANE: = [Vector2(0.0, -7.5), Vector2(1.25, -5.5), Vector2(1.25, -1.8), 
		Vector2(7.6, 1.6), Vector2(7.6, 2.8), Vector2(1.25, 1.2), Vector2(1.1, 4.6), 
		Vector2(4.2, 6.6), Vector2(4.2, 7.5), Vector2(0.9, 7.1)]

	static var _cap_box: StyleBoxFlat = null


	var active: = false

	func _init() -> void :
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		for s in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		Dossier.type()
		custom_minimum_size = Vector2(roundf(34.0 + Dossier.width(Dossier.caps_font, WORD, 9)
			+ 9.0 + CAP + 8.0), Dossier.TAB_H)

	func set_active(on: bool) -> void :
		if on != active:
			active = on
			queue_redraw()

	func _draw() -> void :
		Dossier.type()
		var lit: = active or is_hovered()
		Dossier.tab_glass(self, Rect2(Vector2.ZERO, size), lit)
		var ink: Color = Dossier.INK if lit else Dossier.DIM
		_aircraft(self, Vector2(18.0, size.y * 0.5), Dossier.WARN if active else ink)
		var base: = roundf(size.y * 0.5 + 4.0)
		var x: = 34.0 + Dossier.words(self, Dossier.caps_font, Vector2(34.0, base - 0.5), WORD, 
			9, ink) + 9.0
		if _cap_box == null:
			_cap_box = StyleBoxFlat.new()
			_cap_box.bg_color = Color(1.0, 1.0, 1.0, 0.05)
			_cap_box.border_color = Color(1.0, 1.0, 1.0, 0.26)
			_cap_box.set_border_width_all(1)
			_cap_box.set_corner_radius_all(3)
		var cap: = Rect2(x, roundf((size.y - CAP) * 0.5), CAP, CAP)

		if HudLook.on and HudLook.u2_rest:
			HudLook.cap(self, x + HudLook.cap_w(KEY), roundf(size.y * 0.5), KEY)
		else:
			draw_style_box(_cap_box, cap)
			Dossier.words(self, Dossier.caps_font, Vector2(roundf(cap.get_center().x
				- Dossier.width(Dossier.caps_font, KEY, 9) * 0.5), base - 0.5), KEY, 9, Dossier.INK)
		if active:
			draw_line(Vector2(10.0, size.y - 0.5), Vector2(size.x - 10.0, size.y - 0.5), 
				Color(Dossier.INK, 0.7), 1.0)

	static func _aircraft(c: CanvasItem, m: Vector2, col: Color) -> void :
		var pts: = PackedVector2Array()
		for p: Vector2 in PLANE:
			pts.append(m + p * 0.9)
		for i in range(PLANE.size() - 1, 0, -1):
			var p: Vector2 = PLANE[i]
			pts.append(m + Vector2( - p.x, p.y) * 0.9)
		c.draw_colored_polygon(pts, col)

		pts.append(pts[0])
		c.draw_polyline(pts, Color(col, col.a * 0.55), 0.8, true)







class NukeChip:
	extends Button

	const WORD: = "NUKE"

	const CAP: = [Vector2(-6.5, -2.2), Vector2(-6.8, -4.2), Vector2(-5.0, -6.4), 
		Vector2(-2.2, -7.6), Vector2(0.0, -7.8), Vector2(2.2, -7.6), Vector2(5.0, -6.4), 
		Vector2(6.8, -4.2), Vector2(6.5, -2.2), Vector2(4.0, -1.0), Vector2(1.6, -1.4), 
		Vector2(1.5, 4.6), Vector2(4.2, 6.0), Vector2(5.6, 7.2), Vector2(-5.6, 7.2), 
		Vector2(-4.2, 6.0), Vector2(-1.5, 4.6), Vector2(-1.6, -1.4), Vector2(-4.0, -1.0)]

	var active: = false
	var busy: = false

	func _init() -> void :
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for st in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		Dossier.type()
		custom_minimum_size = Vector2(roundf(34.0 + Dossier.width(Dossier.caps_font, WORD, 9)
			+ 14.0), Dossier.TAB_H)

	func set_active(on: bool) -> void :
		if on != active:
			active = on
			queue_redraw()

	func set_busy(on: bool) -> void :
		if on != busy:
			busy = on
			disabled = on
			mouse_default_cursor_shape = Control.CURSOR_ARROW if on\
			else Control.CURSOR_POINTING_HAND
			queue_redraw()

	func _draw() -> void :
		Dossier.type()
		var lit: = (active or is_hovered()) and not busy
		Dossier.tab_glass(self, Rect2(Vector2.ZERO, size), lit)
		var ink: Color = Dossier.INK if lit else Dossier.DIM
		if busy:
			ink = Color(ink, ink.a * 0.45)
		var m: = Vector2(18.0, size.y * 0.5)
		var pts: = PackedVector2Array()
		for p: Vector2 in CAP:
			pts.append(m + p * 0.95)
		var col: Color = Dossier.WARN if active else ink
		draw_colored_polygon(pts, col)
		pts.append(pts[0])
		draw_polyline(pts, Color(col, col.a * 0.55), 0.8, true)
		var base: = roundf(size.y * 0.5 + 4.0)
		Dossier.words(self, Dossier.caps_font, Vector2(34.0, base - 0.5), WORD, 9, ink)
		if active:
			draw_line(Vector2(10.0, size.y - 0.5), Vector2(size.x - 10.0, size.y - 0.5), 
				Color(Dossier.INK, 0.7), 1.0)




func _build_marks() -> void :
	_marks = MeshInstance3D.new()
	_marks.name = "DeployMarks"
	_marks.mesh = ImmediateMesh.new()
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA



	m.no_depth_test = true

	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_marks.material_override = m
	_marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	game.add_child(_marks)









func _build_overlay() -> void :
	_layer = CanvasLayer.new()
	_layer.name = "DeployUI"
	_layer.layer = 20
	add_child(_layer)
	var root: = Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_veil = _Veil.new()
	_veil.sandbox = self


	ScreenFit.allow_off(_veil)
	root.add_child(_veil)
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bar = _DeployBar.new()
	_bar.sandbox = self
	root.add_child(_bar)

	_tray = SandboxTray.new()
	_tray.sandbox = self
	root.add_child(_tray)



	if UI_GUIDE.enabled and UI_GUIDE.hover_on:
		_deploy_guide = UI_GUIDE.new()
		_deploy_guide.name = "DeployGuide"
		add_child(_deploy_guide)
		_deploy_guide.setup(game, null)



func _refresh() -> void :
	if _bar != null:
		_bar.refresh()
	if _tray != null:
		_tray.visible = (phase == Phase.DEPLOY or _tray_live) and ( not Net.puppet() or joiner_hands())\
		and not (build != null and build.panel_shown() and phase == Phase.DEPLOY)
		_tray.refresh()




func hint() -> Array:

	if build != null and build.panel_shown() and phase == Phase.DEPLOY:
		return ["Building for %s before the battle. Pick a defence on the left and place it. B goes back to your units."
			%String(Game.TEAM_NAME[clampi(side, 0, Game.TEAM_NAME.size() - 1)]), Dossier.MUTE]
	if Net.puppet() and ( not joiner_hands() or tool.is_empty()):
		return ["Pick a card on the left to put your side down. The host starts the battle." if joiner_hands()
			and phase == Phase.DEPLOY else "the host is setting up the battle", Dossier.MUTE]
	if not _refused.is_empty():
		return [_refused, Dossier.WARN]
	var nm: = String(Game.TEAM_NAME[side])
	if not tool.is_empty():
		if tool.get("route", false):
			return ["Click the ground to add a waypoint for %s. Right-click takes the last one off." % nm, 
				Dossier.MUTE]
		if tool.get("all", false):
			return ["Click to put down everything %s has left. Drag a circle to scatter it. Right-click puts it away."
				%nm, Dossier.MUTE]

		if tool.has("preset"):
			var pc: Dictionary = tool.preset
			var holds_it: bool = SandboxGoals.holds(game.cfg, side) or (phase == Phase.FIGHT
				and (game.human_team(side) or general == null or not general.sides.has(side)))
			var hold_word: = "It holds there until you order it." if holds_it\
			else ("It marches on the enemy at START." if game.human_team(side)
				else "%s's general takes it in." % nm)
			return ["Click to put down a %s for %s: %s. %s Right-click puts it away." % [String(pc.name), nm, 
				SandboxSquadCards.men_line(game, side, int(pc.def)), hold_word], Dossier.MUTE]
		if tool.has("squad"):
			return ["Click the map to put the squad down for %s. Right-click puts it away." % nm, Dossier.MUTE]
		var c: Dictionary = tool.card
		var n: int = hand.left_of(side, c)
		var nm_c: = String(c.name)
		var art: = "an" if nm_c.left(1) in ["A", "E", "I", "O"] or nm_c.begins_with("RPG") else "a"
		return ["Click to put down %s %s, shift five, ctrl 25. Drag a circle to scatter %s. Right-click puts it away."
			%[art, nm_c, ("the %d left" % n) if n > 0 else "five more"], Dossier.MUTE]
	if _drag == Drag.TURN:
		return ["right-click puts %s back" % ("it" if _turn_units.size() == 1 else "them"), 
			Dossier.MUTE]
	if not _down(side):
		if _lifted[side]:
			return ["Click to put %s down there. Right-click puts it back." % nm, Dossier.MUTE]
		return ["click the ground to place %s" % nm, Dossier.MUTE]
	if not selected.is_empty():
		var n: = selected.size()
		return ["%d held. Drag %s to turn %s. DELETE takes %s off. Right-click lets go." % [n, 
			"it" if n == 1 else "one of them", "it" if n == 1 else "them all", 
			"it" if n == 1 else "them"], Dossier.MUTE]
	var next: = _first_unplaced()
	if next >= 0 and next != side:
		return ["Click a unit or drag a box to select. Drag a unit to turn it, then click %s to place it."
			%Game.TEAM_NAME[next], Dossier.MUTE]
	return ["Click a unit or drag a box to select. Drag a unit to turn it. Right-click picks %s up."
		%nm, Dossier.MUTE]












func _draw() -> void :
	if _marks == null:
		return
	var im: = _marks.mesh as ImmediateMesh
	im.clear_surfaces()
	_open = false
	if phase != Phase.DEPLOY and not _tray_live:
		return
	var accent: Color = Game.TEAM_ACCENT[side % Game.TEAM_ACCENT.size()]
	var ghost_col: = Color.TRANSPARENT

	_draw_routes(im)
	if not tool.is_empty() and ( not Net.puppet() or joiner_hands()):
		_draw_tool(im, accent)
	elif _cursor != Vector3.INF and _ghost_up():
		var bad: = not refusal(_cursor, side).is_empty()
		ghost_col = BAD_COL if bad else accent



		for k in 3:
			_ring(im, _cursor, RING_R * (1.0 + 0.008 * float(k - 1)), 
				Color(ghost_col, 0.9 - 0.25 * float(absi(k - 1))), 0.12)
		_ring(im, _cursor, RING_R * 1.03, Color(0.0, 0.0, 0.0, 0.35), 0.12)
		_pole(im, _cursor, Color(ghost_col, 0.75))
	for u in selected:
		if is_instance_valid(u) and u is Vehicle:
			_corners(im, u as Vehicle, SEL_COL)
			_corners(im, u as Vehicle, Color(SEL_COL, 0.5), 0.12)
	if _hover != null and is_instance_valid(_hover) and not selected.has(_hover)\
	and _drag == Drag.NONE:
		if _hover is Vehicle:
			_corners(im, _hover as Vehicle, Color(SEL_COL, 0.45))
		else:
			_ring(im, _hover.global_position, 0.5, Color(SEL_COL, 0.5), 0.08)
	if _drag == Drag.TURN and not _turn_units.is_empty():
		var g: = _turn_at
		if g != Vector3.INF:


			var a: = Vector3(_turn_pivot.x, 0.12, _turn_pivot.z)
			var b: = Vector3(g.x, 0.12, g.z)
			var along: = (b - a).normalized() if (b - a).length_squared() > 0.01 else Vector3.RIGHT
			var off: = Vector3( - along.z, 0.0, along.x) * 0.14
			_vert(im, a + off, Color(0.0, 0.0, 0.0, 0.35))
			_vert(im, b + off, Color(0.0, 0.0, 0.0, 0.2))
			_vert(im, a, Color(accent, 0.95))
			_vert(im, b, Color(accent, 0.6))
			if _turn_units.size() > 1:
				var r: = Vector3(g.x - _turn_pivot.x, 0.0, g.z - _turn_pivot.z).length()
				if r >= TURN_MIN:
					_ring(im, _turn_pivot, r, Color(accent, 0.45), 0.12)
					_ring(im, _turn_pivot, r + 0.14, Color(0.0, 0.0, 0.0, 0.18), 0.12)
	if _open:
		im.surface_end()
		_open = false

	_route_ribbons(im)


	if ghost_col.a > 0.0:
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		var n: = 40
		var fill: = Color(ghost_col, 0.1)
		var c: = Vector3(_cursor.x, 0.1, _cursor.z)
		for i in n:
			var a0: = TAU * float(i) / float(n)
			var a1: = TAU * float(i + 1) / float(n)
			for q in [c, c + Vector3(cos(a0), 0.0, sin(a0)) * RING_R, 
					c + Vector3(cos(a1), 0.0, sin(a1)) * RING_R]:
				im.surface_set_color(fill)
				im.surface_add_vertex(q)
		im.surface_end()




func _draw_tool(im: ImmediateMesh, accent: Color) -> void :
	var col: Color = accent
	var dragging: = _drag == Drag.TOOL and _tool_from != Vector3.INF and _tool_to != Vector3.INF\
	and get_viewport().get_mouse_position().distance_to(_press_px) >= DRAG_PX * 2.0
	if dragging and not tool.get("route", false) and not tool.has("squad") and not tool.has("preset"):
		var r: = maxf(Vector3(_tool_to.x - _tool_from.x, 0.0, _tool_to.z - _tool_from.z).length(), 
			SandboxHand.SCATTER_MIN)
		for k in 3:
			_ring(im, _tool_from, r * (1.0 + 0.006 * float(k - 1)), Color(col, 0.85 - 0.25 * float(absi(k - 1))), 0.12)
		_ring(im, _tool_from, r * 1.02, Color(0.0, 0.0, 0.0, 0.35), 0.12)
		_pole(im, _tool_from, Color(col, 0.6))
		return
	var at: = _cursor
	if at == Vector3.INF:
		return
	if not _hand_refusal(at).is_empty():
		col = BAD_COL
	var r: = _tool_r()
	for k in 3:
		_ring(im, at, r * (1.0 + 0.02 * float(k - 1)), Color(col, 0.9 - 0.25 * float(absi(k - 1))), 0.12)
	_ring(im, at, r * 1.06, Color(0.0, 0.0, 0.0, 0.35), 0.12)
	_pole(im, at, Color(col, 0.75))




func _draw_routes(im: ImmediateMesh) -> void :
	for t in game.cfg.teams:
		if SandboxGoals.kind(game.cfg, t) != SandboxGoals.Kind.ROUTE:
			continue
		var pts: = SandboxGoals.route(game.cfg, t)
		var col: Color = Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()]
		for i in pts.size():
			var p: Vector3 = pts[i]
			for k in 3:
				_ring(im, p, ROUTE_RING + 0.08 * float(k), Color(col, 0.95), 0.15)
			_ring(im, p, ROUTE_RING + 0.32, Color(0.0, 0.0, 0.0, 0.3), 0.15)
			if i == pts.size() - 1:
				_pole(im, p, Color(col, 0.9))




func _route_ribbons(im: ImmediateMesh) -> void :
	var legs: Array = []
	for t in game.cfg.teams:
		if SandboxGoals.kind(game.cfg, t) != SandboxGoals.Kind.ROUTE:
			continue
		var pts: = SandboxGoals.route(game.cfg, t)
		if pts.is_empty():
			continue
		var live: = _live(units[t])
		var from: Vector3 = _middle(live) if not live.is_empty() else game.cfg.sandbox_spawn(t)
		var chain: Array = []
		if from != Vector3.INF:
			chain.append(from)
		chain.append_array(pts)
		var col: Color = Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()]
		for i in range(1, chain.size()):
			legs.append([chain[i - 1], chain[i], col])
	if legs.is_empty():
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for pass_i in 2:
		var hw: = 0.75 if pass_i == 0 else 0.45
		var y: = 0.1 if pass_i == 0 else 0.13
		for leg in legs:
			var a: Vector3 = leg[0]
			var b: Vector3 = leg[1]
			var along: = Vector3(b.x - a.x, 0.0, b.z - a.z)
			if along.length_squared() < 0.01:
				continue
			var off: = Vector3( - along.z, 0.0, along.x).normalized() * hw
			var c: Color = Color(0.0, 0.0, 0.0, 0.28) if pass_i == 0 else Color(leg[2] as Color, 0.78)
			var q: = [Vector3(a.x, y, a.z) - off, Vector3(a.x, y, a.z) + off, 
				Vector3(b.x, y, b.z) + off, Vector3(b.x, y, b.z) - off]
			for k in [0, 1, 2, 0, 2, 3]:
				im.surface_set_color(c)
				im.surface_add_vertex(q[k])
	im.surface_end()



func _vert(im: ImmediateMesh, at: Vector3, col: Color) -> void :
	if not _open:
		im.surface_begin(Mesh.PRIMITIVE_LINES)
		_open = true
	im.surface_set_color(col)
	im.surface_add_vertex(at)


func _ring(im: ImmediateMesh, at: Vector3, r: float, col: Color, y: float) -> void :
	var n: = clampi(int(r * 5.0), 20, 64)
	for i in n:
		var a0: = TAU * float(i) / float(n)
		var a1: = TAU * float(i + 1) / float(n)
		_vert(im, Vector3(at.x + cos(a0) * r, y, at.z + sin(a0) * r), col)
		_vert(im, Vector3(at.x + cos(a1) * r, y, at.z + sin(a1) * r), col)








func _pole(im: ImmediateMesh, at: Vector3, col: Color) -> void :
	_vert(im, Vector3(at.x, 0.35, at.z), col)
	_vert(im, Vector3(at.x, POLE_H, at.z), Color(col.r, col.g, col.b, 0.0))




func _corners(im: ImmediateMesh, v: Vehicle, col: Color, out: = 0.0) -> void :
	var h: = _hull_size(v)
	var hw: = h.x * 0.5 + 0.6 + out
	var hl: = h.z * 0.5 + 0.6 + out
	var b: = v.global_transform.basis
	var r: = Vector3(b.x.x, 0.0, b.x.z).normalized()
	var f: = Vector3(b.z.x, 0.0, b.z.z).normalized()
	var c: = Vector3(v.global_position.x, 0.12, v.global_position.z)
	var arm: = minf(hw, hl) * 0.5
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var k: Vector3 = c + r * (hw * sx) + f * (hl * sz)
			_vert(im, k, col)
			_vert(im, k - r * (arm * sx), col)
			_vert(im, k, col)
			_vert(im, k - f * (arm * sz), col)






class _Veil:
	extends Control

	var sandbox: Sandbox = null

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void :
		if sandbox == null or sandbox._drag != Sandbox.Drag.BOX:
			return
		var r: = Rect2(sandbox._press_px, Vector2.ZERO).expand(sandbox._box_to)
		if r.size.length() < Sandbox.DRAG_PX:
			return
		draw_rect(r, Color(Sandbox.SEL_COL, 0.08), true)
		draw_rect(r, Color(Sandbox.SEL_COL, 0.75), false, 1.0)












class _DeployBar:
	extends Control


	const W: = 960.0
	const H: = 92.0
	const FOOT: = 24.0
	const PAD: = 22.0
	const GAP: = 34.0
	const BUTTON: = Vector2(158.0, 44.0)

	var sandbox: Sandbox = null
	var _start: AutoBattlerPage._GlassButton = null
	var _all: AutoBattlerPage._TextButton = null

	var _spans: Array = []
	var _hot: = -1

	static var _name_font: Font = null

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE

	func _ready() -> void :
		Dossier.type()
		if _name_font == null:
			_name_font = MenuStyle.font(640, 14, 1.8)
		set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		offset_left = - W * 0.5
		offset_right = W * 0.5
		offset_top = - H - FOOT
		offset_bottom = - FOOT
		_start = AutoBattlerPage._GlassButton.new()
		_start.word = "START"
		_start.primary = true
		_start.quiet_off = true
		_start.size = BUTTON
		_start.position = Vector2(W - PAD - BUTTON.x, 13.0)
		_start.pressed.connect( func() -> void : sandbox.start())
		add_child(_start)
		_all = AutoBattlerPage._TextButton.new()
		_all.word = "SELECT ALL"
		_all.size = _all.measure()
		_all.position = Vector2(_start.position.x - 12.0 - _all.size.x, 
			13.0 + (BUTTON.y - _all.size.y) * 0.5)
		_all.pressed.connect( func() -> void : sandbox.select_all())
		add_child(_all)
		refresh()

	func refresh() -> void :
		if sandbox == null or sandbox.game == null or _start == null:
			return
		var joiner: = Net.puppet()
		_start.visible = not joiner
		_start.disabled = not sandbox.game.cfg.sandbox_placed()
		_start.queue_redraw()
		_all.visible = not joiner and sandbox.is_placed(sandbox.side)
		queue_redraw()

	func _side_at(p: Vector2) -> int:
		for t in _spans.size():
			var s: Vector2 = _spans[t]
			if p.x >= s.x - 10.0 and p.x <= s.x + s.y + 10.0 and p.y >= 10.0 and p.y <= 64.0:
				return t
		return -1

	func _gui_input(e: InputEvent) -> void :
		if Net.puppet():
			return
		if e is InputEventMouseMotion:
			var h: = _side_at((e as InputEventMouseMotion).position)
			if h != _hot:
				_hot = h
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h >= 0\
				else Control.CURSOR_ARROW
				queue_redraw()
		elif e is InputEventMouseButton and e.pressed\
		and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var t: = _side_at((e as InputEventMouseButton).position)
			if t >= 0:
				sandbox.set_side(t)
				accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and _hot >= 0:
			_hot = -1
			queue_redraw()

	func _draw() -> void :
		if sandbox == null or sandbox.game == null:
			return
		var g: Game = sandbox.game
		var joiner: = Net.puppet()
		var on: = sandbox.side
		var accent: Color = Game.TEAM_ACCENT[on % Game.TEAM_ACCENT.size()]
		Dossier.glass(self, Rect2(Vector2.ZERO, size), accent.lightened(0.15))

		_spans.clear()
		var x: = PAD
		for t in g.cfg.teams:
			var nm: = String(Game.TEAM_NAME[t])
			var lit: = t == on and not joiner
			var down: = sandbox.is_placed(t)
			var ink: Color = Dossier.INK if lit else (Dossier.DIM if t == _hot else Dossier.MUTE)
			var w: = Dossier.words(self, _name_font, Vector2(x, 34.0), nm, 15, ink)
			var a: Army = g.cfg.sandbox_army(t)
			var line: = ""
			if joiner:
				line = "%d MEN   %d VEHICLES" % [a.total_men(), a.total_hulls()]
			elif down:


				var og: Vector2i = sandbox.on_ground(t)
				line = "%d %s   %d %s" % [og.x, "MAN" if og.x == 1 else "MEN", og.y, 
					"VEHICLE" if og.y == 1 else "VEHICLES"]
				var lm: int = sandbox.hand.left_men(t) + sandbox.hand.left_hulls(t)
				if lm > 0:
					line += "   %d LEFT" % lm
				line += "   ·   " + SandboxGoals.words(g.cfg, t)
			else:
				line = "NOT PLACED"
			var lw: = Dossier.words(self, Dossier.caps_font, Vector2(x, 56.0), line, 9, 
				Dossier.MUTE if down or joiner else Dossier.FAINT)
			var c: Color = Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()]
			if lit:
				draw_rect(Rect2(x, 40.5, w, 2.0), c)
				draw_rect(Rect2(x, 38.5, w, 6.0), Color(c, 0.1))
			var span: = maxf(w, lw)
			_spans.append(Vector2(x, span))
			x += span + GAP


		if g.cfg.teams == 2 and sandbox.is_placed(0) and sandbox.is_placed(1):
			var d: float = (g.cfg.sandbox_spawn(0) as Vector3).distance_to(g.cfg.sandbox_spawn(1))
			var fw: = Dossier.words(self, Dossier.num_font, Vector2(x + 4.0, 36.0), 
				str(int(round(d))), 20, Dossier.INK)
			Dossier.words(self, Dossier.caps_font, Vector2(x + 4.0 + fw + 5.0, 36.0), "M", 9, 
				Dossier.MUTE)
			Dossier.words(self, Dossier.caps_font, Vector2(x + 4.0, 56.0), "APART", 9, 
				Dossier.MUTE)

		draw_line(Vector2(PAD, 68.5), Vector2(size.x - PAD, 68.5), Dossier.HAIR, 1.0)
		var h: Array = sandbox.hint()
		var text: = Dossier.fit(Dossier.body_font, String(h[0]), 12, size.x - PAD * 2.0)
		Dossier.words(self, Dossier.body_font, Vector2(PAD, 84.0), text, 12, h[1] as Color)
