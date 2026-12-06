class_name AttackReticle
extends Control


























































const EXPORTS: = true



static var old: = UserArgs.args.has("--oldreticle")\
or ( not EXPORTS and (OS.has_feature("template") or OS.has_feature("tester")))



static var COL: = Color(0.8, 0.11, 0.07, 0.96)


static var HOT: = Color(1.0, 0.22, 0.12, 1.0)

static var SHADOW: = Color(0.0, 0.0, 0.0, 0.55)



const R_IN: = 19.0
const R_OUT: = 29.0

const W: = 1.3


const IN_T: = 0.085
const IN_WIDE: = 0.32
const OUT_T: = 0.07

const SWAP_DIP: = 0.12
const SWAP_T: = 0.11


const BITE_START: = 0.62
const BITE_DEEP: = 0.5
const BITE_IN_T: = 0.04
const BITE_OUT_T: = 0.2

const BITE_SPRING: = 1.9

const BITE_WEIGHT: = 0.8
const HEAT_T: = 0.2




const ECHO_GO: = 19.0
const ECHO_LEN0: = 0.55
const ECHO_LEN1: = 0.18
const ECHO_T: = 0.26
const ECHO_A: = 0.9

var command = null


var _want = null
var _want_frame: = -100

var _up: = 0.0

var _over_key = null

var _clock: = 0.0
var _swap_at: = -100.0
var _fire_at: = -100.0
var _fire_pending: = false

var _echo_world: = Vector3.INF
var _echo_px: = Vector2.INF
var _arrow_off: = false
var _drawn: = false
var _drawn_at: = Vector2.INF


const POINTER_ARROW: = preload("res://scripts/ui/pointer_arrow.gd")


func _ready() -> void :
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	process_priority = 1




func offer(t) -> void :
	_want = t
	_want_frame = Engine.get_process_frames()



func is_up() -> bool:
	return _up > 0.0



func fire(t) -> void :
	if command == null or not _allowed():
		return



	_fire_pending = true
	_echo_px = command.pointer()
	_echo_world = _depth_point(t)
	queue_redraw()


func _process(delta: float) -> void :
	var dt: = delta / maxf(Engine.time_scale, 0.01)
	_clock += dt
	if _fire_pending:
		_fire_pending = false
		_fire_at = _clock

	var said: = _want != null and Engine.get_process_frames() - _want_frame <= 1
	if not said and _up <= 0.0 and not _drawn and not _arrow_off\
	and _clock - _fire_at >= ECHO_T:
		return
	var ok: = command != null and is_instance_valid(command) and _allowed()

	var t = _want if ok and Engine.get_process_frames() - _want_frame <= 1 else null

	if t != null and typeof(t) == TYPE_OBJECT and not is_instance_valid(t):
		t = null
	if t != null:
		var k = _key(t)


		if typeof(_over_key) != TYPE_NIL and _up > 0.6\
		and (typeof(k) != typeof(_over_key) or k != _over_key):
			_swap_at = _clock
		_over_key = k
		_up = minf(1.0, _up + dt / IN_T)
	else:
		_up = maxf(0.0, _up - dt / OUT_T)
		if _up <= 0.0:
			_over_key = null
	_arrow(t != null and command.stage_pointer == Vector2.INF)
	if not ok:
		_fire_at = -100.0
	var age: = _clock - _fire_at


	var anim: = (_up > 0.0 and _up < 1.0) or age < maxf(ECHO_T, BITE_IN_T + BITE_OUT_T)\
	or _clock - _swap_at < SWAP_T
	var busy: = _up > 0.0 or anim
	if busy:
		var p: Vector2 = command.pointer() if ok else _drawn_at
		if anim or not _drawn or p != _drawn_at:
			_drawn_at = p
			queue_redraw()
	elif _drawn:
		queue_redraw()
	_drawn = busy


func _notification(what: int) -> void :
	if what == NOTIFICATION_EXIT_TREE or what == NOTIFICATION_WM_MOUSE_EXIT\
	or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_arrow(false)
	elif what == NOTIFICATION_PAUSED:

		_arrow(false)
		_up = 0.0
		_fire_at = -100.0
		queue_redraw()



func _allowed() -> bool:
	if command.spectating:
		return false
	var g = command.game
	if g == null or not is_instance_valid(g):
		return false

	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return false
	if command.is_gesturing():
		return false


	var c = g.get("campaign")
	if c != null and is_instance_valid(c):
		var m = c.get("map")
		if m != null and is_instance_valid(m) and m.shown():
			return false


	if command.stage_pointer == Vector2.INF:
		var over: = get_viewport().gui_get_hovered_control()
		if over != null and over.mouse_filter == Control.MOUSE_FILTER_STOP:
			return false
	return true




func _key(t):
	if t is Node or t is BuildingGen.Building:
		return t
	var c: = _middle(t)
	return Vector3i(roundi(c.x), roundi(c.y), roundi(c.z)) if c != Vector3.INF else null



func _middle(t) -> Vector3:
	if t is Soldier:
		return (t as Soldier).global_position + Vector3.UP * 0.9
	if t is Vehicle:
		return (t as Vehicle).global_position + Vector3.UP * 1.2
	if t is Object and t.has_method("centre"):
		var c = t.centre()
		if c is Vector3:
			return c
	if t is Object:
		var p = t.get("centre")
		if p is Vector3:
			return p
	if t is Node3D:
		return (t as Node3D).global_position
	return Vector3.INF





func _depth_point(t) -> Vector3:
	var cam: Camera3D = command.game.view_camera() if command.game != null else null
	var c: = _middle(t)
	if cam == null or c == Vector3.INF:
		return Vector3.INF
	var mp: Vector2 = command.pointer()
	var o: = cam.project_ray_origin(mp)
	var d: = cam.project_ray_normal(mp)
	return o + d * (c - o).dot(d)



func _arrow(off: bool) -> void :
	if off == _arrow_off:
		return
	_arrow_off = off
	POINTER_ARROW.hold(self, off)




func _draw() -> void :
	if command == null or not is_instance_valid(command):
		return
	var age: = _clock - _fire_at
	if _up > 0.0:
		var e: = _out_cubic(_up)

		var k: = lerpf(1.0 + IN_WIDE, 1.0, e)
		var a: = e

		var s: = (_clock - _swap_at) / SWAP_T
		if s >= 0.0 and s < 1.0:
			k *= 1.0 - SWAP_DIP * sin(s * PI)

		var heat: = 0.0
		if age >= 0.0 and age < BITE_IN_T + BITE_OUT_T:
			k *= _bite(age)
		if age >= 0.0 and age < HEAT_T:
			heat = pow(1.0 - age / HEAT_T, 2.0)
		var col: = COL.lerp(HOT, heat)

		var r0: = R_IN * k
		_ticks(command.pointer(), r0, r0 + (R_OUT - R_IN), W * (1.0 + BITE_WEIGHT * heat), col, a)
	if age >= 0.0 and age < ECHO_T:
		var at: = _echo_px
		var cam: Camera3D = command.game.view_camera() if command.game != null else null
		if cam != null and _echo_world != Vector3.INF and not cam.is_position_behind(_echo_world):
			at = cam.unproject_position(_echo_world)
		var u: = age / ECHO_T
		var eo: = 1.0 - pow(1.0 - u, 4.0)
		var e0: = R_OUT + 1.0 + ECHO_GO * eo
		var len: = (R_OUT - R_IN) * lerpf(ECHO_LEN0, ECHO_LEN1, eo)

		_ticks(at, e0, e0 + len, W * lerpf(1.2, 0.85, eo), HOT.lerp(COL, eo), 
			ECHO_A * pow(1.0 - u, 1.3))




func _bite(age: float) -> float:
	if age < BITE_IN_T:
		var i: = age / BITE_IN_T
		return lerpf(BITE_START, BITE_DEEP, 1.0 - (1.0 - i) * (1.0 - i))
	var o: = clampf((age - BITE_IN_T) / BITE_OUT_T, 0.0, 1.0)
	return lerpf(BITE_DEEP, 1.0, _out_back(o))




func _ticks(at: Vector2, r0: float, r1: float, w: float, col: Color, a: float) -> void :
	if a <= 0.004:
		return
	var pts: = PackedVector2Array()
	var sh: = PackedVector2Array()
	var drop: = Vector2( - w * 0.9, w * 0.9)
	for d: Vector2 in [Vector2(0.70710678, -0.70710678), Vector2(0.70710678, 0.70710678), 
			Vector2(-0.70710678, 0.70710678), Vector2(-0.70710678, -0.70710678)]:
		pts.append(at + d * r0)
		pts.append(at + d * r1)
		sh.append(at + d * r0 + drop)
		sh.append(at + d * r1 + drop)
	draw_multiline(sh, Color(SHADOW, SHADOW.a * a), w, true)
	draw_multiline(pts, Color(col, col.a * a), w, true)


static func _out_cubic(x: float) -> float:
	var i: = 1.0 - x
	return 1.0 - i * i * i


static func _out_back(x: float) -> float:
	var c1: = BITE_SPRING
	var c3: = c1 + 1.0
	var y: = x - 1.0
	return 1.0 + c3 * y * y * y + c1 * y * y
