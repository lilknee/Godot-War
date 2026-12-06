class_name BaseClick
extends RefCounted





































static var on: bool = not UserArgs.args.has("--oldbaseclick")



const POST_CLICK: = preload("res://scripts/ui/post_click.gd")



const BODY_R: = 0.75

const BODY_MIN_PX: = 5.0

const HULL_GROW: = 0.3


const GIVE_BACK_MS: = 1500


static var gave_back: = 0


static var _pending: = {}
static var _kept: = {}




static func building(cl) -> Node:
	if cl == null or cl.game == null or cl.game.get("supply") == null:
		return null
	var f: Fob = cl._fob_under_mouse()
	if f != null and cl._ally_owns(f):
		return f
	var fac: Facility = cl._facility_under_mouse()
	if fac != null and cl._ally_owns(fac) and ( not fac.built or fac.kind != Facility.Kind.RESEARCH):
		return fac

	if POST_CLICK.on:
		var op: Fob = cl._post_under_mouse()
		if op != null and cl._ally_owns(op):
			return op
	return null





static func man_on(cl, m) -> bool:
	var cam: Camera3D = cl.game.view_camera() if cl != null and cl.game != null else null
	if cam == null or m == null or not is_instance_valid(m) or m.get("body") == null:
		return true
	var chest: Vector3 = m.body.global_position + Vector3.UP * 0.9
	if cam.is_position_behind(chest):
		return false
	var at: = cam.unproject_position(chest)
	var r: = (cam.unproject_position(chest + cam.global_basis.x * BODY_R) - at).length()
	return at.distance_to(cl.pointer()) <= clampf(r, BODY_MIN_PX, _old_reach(cl))




static var _reach: = -1.0


static func _old_reach(cl) -> float:
	if _reach < 0.0:
		_reach = float(cl.get_script().get_script_constant_map().get("PICK_PIXELS", 30.0))
	return _reach




static func hull_on(cl, v: Vehicle, o: = Vector3.INF, d: = Vector3.ZERO) -> bool:
	if v == null or not is_instance_valid(v):
		return true
	if o == Vector3.INF:
		var cam: Camera3D = cl.game.view_camera() if cl != null and cl.game != null else null
		if cam == null:
			return true
		var mp: Vector2 = cl.pointer()
		o = cam.project_ray_origin(mp)
		d = cam.project_ray_normal(mp)
	if absf(d.y) < 0.0001:
		return false
	var box: = Vector3(3.0, 2.5, 7.0)
	if v.kind >= 0 and v.kind < Vehicle.HULL.size():
		box = Vehicle.HULL[v.kind]
	var inv: = v.global_transform.affine_inverse()
	var hw: = box.x * 0.5 + HULL_GROW
	var hl: = box.z * 0.5 + HULL_GROW
	for k: float in [0.0, 0.5, 1.0]:
		var t: = (v.global_position.y + box.y * k - o.y) / d.y
		if t <= 0.0:
			continue
		var q: = inv * (o + d * t)
		if absf(q.x) <= hw and absf(q.z) <= hl:
			return true
	return false



static func hull(cl) -> Vehicle:
	var cam: Camera3D = cl.game.view_camera() if cl != null and cl.game != null else null
	if cam == null:
		return null
	var mp: Vector2 = cl.pointer()
	var o: = cam.project_ray_origin(mp)
	var d: = cam.project_ray_normal(mp)
	var best: Vehicle = null
	var best_d: = INF
	for v: Vehicle in cl.my_vehicles():
		var p: Vector3 = v.global_position + Vector3.UP * 1.2
		if cam.is_position_behind(p) or not hull_on(cl, v, o, d):
			continue
		var dd: = cam.unproject_position(p).distance_to(mp)
		if dd < best_d:
			best_d = dd
			best = v
	return best




static func man(cl, m):
	if not on or m == null or man_on(cl, m) or building(cl) == null:
		return m
	return null




static func vehicle(cl, v: Vehicle) -> Vehicle:
	if not on or v == null or building(cl) == null:
		return v
	return hull(cl)




static func takes(cl, o) -> bool:
	if not on or o == null:
		return true
	if o is Vehicle:
		return hull_on(cl, o) or building(cl) == null
	return man_on(cl, o) or building(cl) == null



static func before(cl) -> void :
	_kept = {}
	if not on or cl.selected_men.is_empty():
		_pending = {}
		return
	_pending = {"men": cl.selected_men.duplicate(), "hulls": cl.selected_vehicles.duplicate(), 
		"with": cl._held_with.duplicate(), "squad": bool(cl.squad_held)}



static func opens(cl) -> bool:
	if not on:
		return false
	var f: Fob = cl._fob_under_mouse()
	if f != null and f.built and cl._ally_owns(f):
		return true

	if POST_CLICK.on:
		var op: Fob = cl._post_under_mouse()
		return op != null and op.built and cl._ally_owns(op)
	return false



static func keep(f: Fob) -> void :
	if _pending.is_empty() or f == null:
		return
	_kept = _pending.duplicate()
	_kept["base"] = weakref(f)
	_kept["t"] = Time.get_ticks_msec()
	_pending = {}





static func give_back(cl) -> bool:
	if not on or _kept.is_empty():
		return false
	var k: = _kept
	_kept = {}
	if Time.get_ticks_msec() - int(k.t) > GIVE_BACK_MS:
		return false
	var f = (k.base as WeakRef).get_ref()

	var is_post: bool = f != null and is_instance_valid(f) and bool(f.get("post"))
	if is_post and not POST_CLICK.on:
		return false
	if f == null or not is_instance_valid(f) or (cl._post_under_mouse() if is_post else cl._fob_under_mouse()) != f:
		return false
	cl._drop_fob()
	var men: Array = []
	for m in k.men:
		if is_instance_valid(m):
			men.append(m)
	var hulls: Array = []
	for v in k.hulls:
		if is_instance_valid(v):
			hulls.append(v)
	cl.selected_men = men
	cl.selected_vehicles = hulls
	cl._held_with = k.with
	cl.squad_held = bool(k.squad)

	if is_post:
		var gun = cl._nest_under_mouse()
		if gun != null and POST_CLICK.post_of_gun(cl.game, gun) != null and cl._nest_click(gun):
			gave_back += 1
			return true
	if cl._garrison_click(cl._hover_garrison_target(), true):
		gave_back += 1
		return true
	return false
