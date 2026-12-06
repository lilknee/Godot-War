class_name WayBackDrag
extends RefCounted













const WB: = preload("res://scripts/vehicles/way_back.gd")


const STEP: = 2.5

const DRAG_PX: = 14.0

const DOUBLE_MS: = 380

const MAX_LEN: = 260.0
const MAX_POINTS: = 110

const GHOST_MS: = 90

var cl = null
var pressing: = false
var pts: = PackedVector3Array()
var _press_screen: = Vector2.INF
var _len: = 0.0
var _r_ms: = -100000
var _ghosts_up: = false
var _ghost_ms: = 0
var _ghost_n: = -1


static var lines: = 0
static var straights: = 0
static var tracks: = 0


func _init(layer) -> void :
	cl = layer



func hulls() -> Array:
	var out: Array = []
	if not WB.on or cl == null:
		return out
	for v in cl.selected_vehicles:
		if is_instance_valid(v) and not v.dead and v.heli == null:
			out.append(v)
	return out



static func claims_r(game) -> bool:
	if not WB.on or game == null:
		return false
	var c = game.get("command")
	if c == null:
		return false
	for v in c.selected_vehicles:
		if is_instance_valid(v) and not v.dead and v.heli == null:
			return true
	return false




func key(e: InputEvent) -> bool:
	var k: = e as InputEventKey
	if k == null or not k.pressed or k.echo or k.keycode != KEY_R\
	or k.ctrl_pressed or k.meta_pressed or k.alt_pressed or k.shift_pressed:
		return false
	if hulls().is_empty():
		return false
	var now: = Time.get_ticks_msec()
	if now - _r_ms <= DOUBLE_MS:
		_r_ms = -100000
		tracks += 1
		cl.order_way_back(PackedVector3Array(), WB.Mode.TRACKS)
	else:
		_r_ms = now
	return true




func press(at: Vector3) -> bool:
	if pressing or at == Vector3.INF or not Input.is_key_pressed(KEY_R) or hulls().is_empty():
		return false
	pressing = true

	_press_screen = cl.pointer()
	pts = PackedVector3Array([Vector3(at.x, 0.0, at.z)])
	_len = 0.0

	_r_ms = -100000
	_ghost_n = -1
	return true



func motion() -> void :
	if not pressing:
		return
	_take(cl._ground_under_mouse())


func _take(g: Vector3) -> void :
	if g == Vector3.INF or pts.is_empty():
		return
	var p: = Vector3(g.x, 0.0, g.z)
	var d: = pts[pts.size() - 1].distance_to(p)
	if d < STEP or _len + d > MAX_LEN or pts.size() >= MAX_POINTS:
		return
	pts.append(p)
	_len += d


func _dragged() -> bool:
	return pts.size() >= 2 and cl.pointer().distance_to(_press_screen) >= DRAG_PX



func release() -> void :
	if not pressing:
		return
	pressing = false
	var g: Vector3 = cl._ground_under_mouse()
	if g != Vector3.INF and pts.size() >= 1:
		var p: = Vector3(g.x, 0.0, g.z)
		if p.distance_to(pts[pts.size() - 1]) > 0.8 and pts.size() < MAX_POINTS and _len < MAX_LEN:
			pts.append(p)
	var line: = _dragged()
	var way: = pts
	pts = PackedVector3Array()
	_hide()
	if way.is_empty():
		return
	if line:
		lines += 1
		cl.order_way_back(way, WB.Mode.LINE)
	else:
		straights += 1
		cl.order_way_back(PackedVector3Array([way[0]]), WB.Mode.STRAIGHT)



func cancel() -> void :
	pressing = false
	pts = PackedVector3Array()
	_hide()



func tick() -> void :
	if not pressing:
		return
	var gh = cl.get("_hull_ghosts")
	if gh == null or pts.is_empty():
		return
	var now: = Time.get_ticks_msec()
	var line: = _dragged()
	var n: = pts.size() if line else 0
	if n == _ghost_n and now - _ghost_ms < GHOST_MS * 4:
		return
	if now - _ghost_ms < GHOST_MS and _ghost_n >= 0:
		return
	_ghost_n = n
	_ghost_ms = now
	var spots: Array = WB.ends(hulls(), pts if line else PackedVector3Array([pts[0]]), 
		WB.Mode.LINE if line else WB.Mode.STRAIGHT)
	if spots.is_empty():
		_hide()
		return
	gh.show_spots(spots)
	_ghosts_up = true


func _hide() -> void :
	_ghost_n = -1
	if not _ghosts_up:
		return
	_ghosts_up = false
	var gh = cl.get("_hull_ghosts") if cl != null else null
	if gh != null:
		gh.hide_spots()



func draw(im: ImmediateMesh) -> void :
	if not pressing or pts.is_empty():
		return
	var ink = cl.get("_ink")
	var col: Color = ink.ink(OrderInk.Ink.HULL) if ink != null else cl.VEHICLE_ORDER_COL
	var up: = Vector3.UP * 0.09
	if not _dragged():
		if ink != null:
			ink.ring(pts[0] + up, col)
		else:
			cl._line_begin(im)
			cl._ring(im, pts[0] + up, 1.3, col)
		return
	for i in range(pts.size() - 1):
		if ink != null:
			ink.seg(pts[i] + up, pts[i + 1] + up, col)
		else:
			cl._line_begin(im)
			im.surface_set_color(col)
			im.surface_add_vertex(pts[i] + up)
			im.surface_set_color(col)
			im.surface_add_vertex(pts[i + 1] + up)
	if ink != null:
		ink.ring(pts[pts.size() - 1] + up, col)
