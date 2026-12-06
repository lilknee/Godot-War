class_name AtgmPlace
extends RefCounted























const SITE: = preload("res://scripts/units/atgm_site.gd")
const LAUNCHER: = preload("res://scripts/units/atgm_launcher.gd")


static var on: bool = not UserArgs.args.has("--noatgmplace") and not UserArgs.args.has("--oldatgmsite")


const DRAG_MIN_M: = 0.6

const TURN: = deg_to_rad(1.5)
const REPLAN_MS: = 50


const FAN_N: = 13
const FAN_DRAW: = 30.0
const FAN_FROM: = 1.6

const PRESS_S: = 0.16

const LIP_OVER: = 0.29

static var TINT_OK: = Color(0.45, 1.0, 0.55, 1.0)
static var TINT_NO: = Color(1.0, 0.38, 0.3, 1.0)

var cl = null

var pressing: = false
var dragged: = false
var a: = Vector3.INF
var face: = Vector3.ZERO

var site: = {}
var fan: = PackedFloat32Array()
var _screen: = Vector2.INF
var _press_ms: = 0
var _plan_face: = Vector3.INF
var _plan_ms: = 0
var _ghost: Node3D = null
var _helper: Node3D = null
var _parts: Array = []
var _mat: ShaderMaterial = null


static var given: = 0
static var clicks: = 0
static var refused: = 0


func _init(layer) -> void :
	cl = layer





func teams() -> Array:
	var out: Array = []
	if cl == null or not cl.has_method("held_atgms"):
		return out
	for t in cl.held_atgms():
		if t != null and is_instance_valid(t) and t.has_method("can_place") and t.can_place():
			out.append(t)
	return out




func wants() -> bool:
	if not on or cl == null or cl.game == null or bool(cl.build_mode) or bool(cl.spectating)\
	or not (cl.selected_vehicles as Array).is_empty():
		return false
	var ts: = teams()
	if ts.is_empty():
		return false
	var crew: = {}
	for t in ts:
		crew[t.no1] = true
		crew[t.no2] = true
	var others: = 0
	for m in cl.selected_men:
		if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
			continue
		if not crew.has(m.body):
			others += 1
	return others <= ts.size()





func press() -> bool:
	if pressing:
		return true
	if not wants():
		return false
	var p: = _point()
	if p == Vector3.INF or not _a_spot(p):
		return false
	press_at(p)
	_screen = cl.get_viewport().get_mouse_position()
	return true



func press_at(p: Vector3) -> void :
	pressing = true
	dragged = false
	a = p
	face = Vector3.ZERO
	site = {}
	fan = PackedFloat32Array()
	_plan_face = Vector3.INF
	_press_ms = Time.get_ticks_msec()
	_screen = Vector2.INF



func motion() -> bool:
	if not pressing:
		return false
	if _screen != Vector2.INF and cl.get_viewport().get_mouse_position().distance_to(_screen) < float(cl.BOX_MIN) * 2.0:

		if dragged:
			dragged = false
			face = Vector3.ZERO
			site = {}
			fan = PackedFloat32Array()
			_plan_face = Vector3.INF
			_hide()
		return true
	var g: = _level_point(a.y)
	if g != Vector3.INF:
		drag_to(g)
	return true



func drag_to(g: Vector3) -> bool:
	if not pressing:
		return false
	var d: = Vector3(g.x - a.x, 0.0, g.z - a.z)
	if d.length() < DRAG_MIN_M:
		return true
	dragged = true
	face = d.normalized()
	_replan(false)
	return true



func release() -> bool:
	if not pressing:
		return false
	var at: = a
	var f: = face
	var was: = dragged and f.length_squared() > 0.01
	pressing = false
	dragged = false
	a = Vector3.INF
	face = Vector3.ZERO
	_hide()
	if was:
		site = SITE.find(cl.game, int(cl.team), at, f)
		if bool(site.ok):
			if cl.atgm_place(at, f):
				given += 1
		else:
			refused += 1
			cl._note_now(String(site.why))
	elif at != Vector3.INF:
		clicks += 1
		cl._right_tail()
	site = {}
	fan = PackedFloat32Array()
	return true



func cancel() -> void :
	pressing = false
	dragged = false
	a = Vector3.INF
	face = Vector3.ZERO
	site = {}
	fan = PackedFloat32Array()
	_hide()


func _replan(force: bool) -> void :
	var now: = Time.get_ticks_msec()
	if not force and not site.is_empty() and _plan_face != Vector3.INF\
	and (_plan_face.angle_to(face) < TURN or now - _plan_ms < REPLAN_MS):
		return
	site = SITE.find(cl.game, int(cl.team), a, face)
	fan = SITE.fan(cl.game, site, FAN_N, AtgmTeam.reach_at(site.at)) if bool(site.ok) else PackedFloat32Array()
	_plan_face = face
	_plan_ms = now






func _point() -> Vector3:
	var p: Vector3 = cl._ground_under_mouse()
	if cl.net_mouse != null:
		return p
	var cam: Camera3D = cl.game.view_camera()
	if cam == null:
		return p
	var mp: Vector2 = cl.pointer()
	var from: = cam.project_ray_origin(mp)
	var hp: Vector3 = cl._house_roof_point(from, cam.project_ray_normal(mp))
	if hp == Vector3.INF:
		return p




	if p != Vector3.INF and p.y >= SITE.UP_Y and from.distance_squared_to(p) < from.distance_squared_to(hp):
		return p
	return hp




func _level_point(y: float) -> Vector3:
	var cam: Camera3D = cl.game.view_camera()
	if cam == null:
		return Vector3.INF
	var mp: Vector2 = cl.pointer()
	var from: = cam.project_ray_origin(mp)
	var dir: = cam.project_ray_normal(mp)
	if absf(dir.y) < 0.0001:
		return Vector3.INF
	var t: = (y - from.y) / dir.y
	return from + dir * t if t >= 0.0 else Vector3.INF




func _a_spot(p: Vector3) -> bool:
	if p.y >= SITE.UP_Y:
		return true

	if cl.has_method("_hover_garrison_target") and cl._hover_garrison_target() != null:
		return false
	var arena = cl.game.get("arena")
	if arena == null or not arena.has_method("building_at"):
		return true
	return arena.building_at(Vector3(p.x, 0.0, p.z)) == null





func draw(im: ImmediateMesh) -> void :
	if not pressing or a == Vector3.INF:
		_draw_held(im)
		return


	if _screen != Vector2.INF and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		cancel()
		return
	var ink = cl.get("_ink")
	var ok: = site.is_empty() or bool(site.get("ok", false))
	var col: Color = cl.MAN_ORDER_COL
	if ink != null:
		col = ink.ink(OrderInk.Ink.MOVE) if ok else ink.ink(OrderInk.Ink.ATTACK)
	var up: = Vector3.UP * 0.09
	if not dragged:
		var k: = clampf(float(Time.get_ticks_msec() - _press_ms) * 0.001 / PRESS_S, 0.0, 1.0)
		var e: = 1.0 - pow(1.0 - k, 3.0)
		var r: = lerpf(0.9, 0.42, e)
		if ink != null:
			ink.ring(a + up, Color(col, col.a * (0.35 + 0.65 * e)), r)
		else:
			cl._line_begin(im)
			cl._ring(im, a + up, r, col)
		return
	_replan(false)
	ok = bool(site.get("ok", false))
	if not ok:

		_hide()
		var no: Color = ink.ink(OrderInk.Ink.ATTACK) if ink != null else Color(1.0, 0.4, 0.3, 0.8)
		if ink != null:
			ink.ring(a + up, no, 0.55)
		else:
			cl._line_begin(im)
			cl._ring(im, a + up, 0.55, no)
		return
	var base: Transform3D = site.base
	var c: = _fan_centre(base, float(site.get("rise", 0.0)))
	if ink != null:
		ink.ring(c, col, 0.55)
	else:
		cl._line_begin(im)
		cl._ring(im, c, 0.55, col)
	_ghost_show(true)
	_fan_outline(im, ink, base, c, fan, col)




func _fan_centre(base: Transform3D, rise: float) -> Vector3:
	var hub: = base.origin
	var lvl: = hub.y
	if hub.y < -0.5:
		lvl = hub.y + rise + LAUNCHER.MUZZLE_H - LIP_OVER
	return Vector3(hub.x, lvl + 0.09, hub.z)





func _fan_outline(im: ImmediateMesh, ink, base: Transform3D, c: Vector3, f: PackedFloat32Array, col: Color) -> void :
	var n: = f.size()
	if n < 2:
		return
	var ends: = PackedVector3Array()
	var open_any: = false
	for i in n:
		var ang: = lerpf( - LAUNCHER.TRAVERSE_ARC, LAUNCHER.TRAVERSE_ARC, float(i) / float(n - 1))
		var dir: = (base.basis * Basis(Vector3.UP, ang)) * Vector3.FORWARD
		if f[i] > FAN_FROM + 0.4:
			open_any = true


		var k: = sqrt(clampf(f[i] / SITE.FAN_REACH, 0.0, 1.0))
		ends.append(c + dir * lerpf(FAN_FROM, FAN_DRAW, k))
	var ahead: = - base.basis.z
	if not open_any:

		var shut: Color = ink.ink(OrderInk.Ink.ATTACK, col.a) if ink != null else Color(1.0, 0.4, 0.3, 0.8 * col.a)
		_stroke(im, ink, c + ahead * FAN_FROM, c + ahead * (FAN_FROM + 1.4), shut)
		return
	var f0: = (base.basis * Basis(Vector3.UP, - LAUNCHER.TRAVERSE_ARC)) * Vector3.FORWARD
	var f1: = (base.basis * Basis(Vector3.UP, LAUNCHER.TRAVERSE_ARC)) * Vector3.FORWARD
	_stroke(im, ink, c + f0 * FAN_FROM, ends[0], col)
	_stroke(im, ink, c + f1 * FAN_FROM, ends[n - 1], col)
	for i in n - 1:
		_stroke(im, ink, ends[i], ends[i + 1], col)
	var mid: = n / 2
	_stroke(im, ink, c + ahead * FAN_FROM, ends[mid], Color(col, col.a * 0.5))
	if ink != null:
		ink.dot(ends[mid], col)






static var held_on: bool = not UserArgs.args.has("--noatgmheldfan")
const HELD_MS: = 2000
const HELD_ALPHA: = 0.42
var _held: = {}
static var held_drawn: = 0


func _draw_held(im: ImmediateMesh) -> void :
	if not on or not held_on or cl == null or (cl.selected_men as Array).is_empty() or bool(cl.build_mode)\
	or bool(cl.spectating) or not cl.has_method("held_atgms"):
		if not _held.is_empty():
			_held.clear()
		return
	var ink = cl.get("_ink")
	var col: Color = ink.ink(OrderInk.Ink.MOVE, HELD_ALPHA) if ink != null else Color(cl.MAN_ORDER_COL, 0.3)
	var now: = Time.get_ticks_msec()
	var live: = {}
	for t in cl.held_atgms():
		if t == null or not is_instance_valid(t) or not bool(t.deployed) or t.launcher == null\
		or not is_instance_valid(t.launcher) or int(t.state) == 1 or int(t.state) == 6:

			continue
		var id: int = t.get_instance_id()
		live[id] = true
		var base: Transform3D = t.launcher.base
		var e = _held.get(id)
		if e == null or now - int(e.ms) > HELD_MS or not (e.base as Transform3D).is_equal_approx(base):
			var st: = {"ok": true, "base": base, "rise": float(t.rise)}
			e = {"base": base, "ms": now, "fan": SITE.fan(cl.game, st, FAN_N)}
			_held[id] = e
		_fan_outline(im, ink, base, _fan_centre(base, float(t.rise)), e.fan, col)
		held_drawn += 1
	if _held.size() > live.size():
		for id in _held.keys():
			if not live.has(id):
				_held.erase(id)


func _stroke(im: ImmediateMesh, ink, p: Vector3, q: Vector3, col: Color) -> void :
	if ink != null:
		ink.seg(p, q, col)
		return
	cl._line_begin(im)
	im.surface_set_color(col)
	im.surface_add_vertex(p)
	im.surface_set_color(col)
	im.surface_add_vertex(q)




func ghost_spots() -> Array:
	if not pressing or not dragged or site.is_empty() or not bool(site.get("ok", false)):
		return []
	var base: Transform3D = site.base
	var f: = - base.basis.z
	var pose: = 0 if bool(site.stand) else 1
	return [[site.seat, f, pose], [site.no2, (f - base.basis.x * 0.35).normalized(), pose]]







func _ghost_show(ok: bool) -> void :
	if not _ghost_make():
		return
	var l = _helper
	l.base = site.base
	l.rise = float(site.get("rise", 0.0))
	l.yaw = 0.0
	l.pitch = 0.0
	l.place_assembled(true)
	var xfs: Array = [l.tripod.global_transform, l.tripod.global_transform * l.legs[0].transform, 
		l.tripod.global_transform * l.legs[1].transform, l.tripod.global_transform * l.legs[2].transform, 
		l.clu.global_transform, l.can_loaded.global_transform]
	for i in _parts.size():
		var mi: MultiMeshInstance3D = _parts[i]
		mi.global_transform = xfs[i]
		mi.visible = true
	_mat.set_shader_parameter("tint", TINT_OK if ok else TINT_NO)
	(_mat.next_pass as ShaderMaterial).set_shader_parameter("tint", TINT_OK if ok else TINT_NO)
	_ghost.visible = true


func _hide() -> void :
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.visible = false


func _ghost_make() -> bool:
	if _ghost != null and is_instance_valid(_ghost):
		return not _parts.is_empty()
	if cl == null or not is_instance_valid(cl) or not LAUNCHER.load_model():
		return false
	_ghost = Node3D.new()
	_ghost.name = "AtgmGhost"
	cl.add_child(_ghost)
	_helper = LAUNCHER.new()
	_helper.name = "AtgmGhostFrame"
	_helper.visible = false
	_ghost.add_child(_helper)
	if not _helper.build():
		return false

	for n in _helper.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).layers = 0
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/stance_ghost.gdshader")
	var xray: = ShaderMaterial.new()
	xray.shader = load("res://shaders/stance_ghost_xray.gdshader")
	_mat.next_pass = xray
	for name_ in ["TripodHead", "Leg0", "Leg1", "Leg2", "CLU", "Canister"]:
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = LAUNCHER.mesh(name_)
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D.IDENTITY)
		mm.set_instance_custom_data(0, Color(1.0, 0.0, 0.0, 0.0))
		var mi: = MultiMeshInstance3D.new()
		mi.name = "Ghost" + name_
		mi.multimesh = mm
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.top_level = true
		mi.visible = false
		_ghost.add_child(mi)
		_parts.append(mi)
	_ghost.visible = false
	return true
