class_name PointerMarks
extends Control

































enum Kind{NONE, GET_IN, GET_OUT, BUILD, TREAT, PRISONER, ATTACK_MOVE, CANNOT}


static var on: = not UserArgs.args.has("--oldpointer") and not UserArgs.args.has("--oldunitmarks")\
and not UserArgs.args.has("--oldreticle")

const POINTER_ARROW: = preload("res://scripts/ui/pointer_arrow.gd")

static var INK: = Color(0.955, 0.962, 0.955, 0.97)
static var AMBER: = Color(1.0, 0.78, 0.28, 0.97)
static var RED: = Color(0.8, 0.11, 0.07, 0.96)
static var RED_HOT: = Color(1.0, 0.22, 0.12, 1.0)
static var GREY: = Color(0.66, 0.69, 0.72, 0.9)
static var SHADOW: = Color(0.0, 0.0, 0.0, 0.55)


static var CASE: = Color(0.02, 0.03, 0.04, 0.62)
const CASE_W: = 2.6

const W: = 1.4
const W_HEAVY: = 2.0

const IN_T: = 0.085
const IN_WIDE: = 0.32
const OUT_T: = 0.07
const SWAP_DIP: = 0.12
const SWAP_T: = 0.11
const BITE_START: = 0.72
const BITE_DEEP: = 0.6
const BITE_IN_T: = 0.04
const BITE_OUT_T: = 0.2
const BITE_SPRING: = 1.9
const HEAT_T: = 0.2

var command = null

var _want: int = Kind.NONE
var _want_key = null
var _want_frame: = -100

var _kind: int = Kind.NONE
var _key = null
var _up: = 0.0
var _clock: = 0.0
var _swap_at: = -100.0
var _fire_at: = -100.0
var _fire_pending: = false
var _arrow_off: = false
var _drawn: = false
var _drawn_at: = Vector2.INF

var bites: = 0


func _ready() -> void :
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	process_priority = 1




func offer(kind: int, key = null) -> void :
	_want = kind
	_want_key = key
	_want_frame = Engine.get_process_frames()



func is_up() -> bool:
	return _up > 0.0



func shown() -> int:
	return _kind if _up > 0.0 else Kind.NONE




func _input(e: InputEvent) -> void :
	if _up < 0.5 or not (e is InputEventMouseButton) or not e.pressed:
		return
	var b: int = (e as InputEventMouseButton).button_index
	var takes: = false
	if _kind == Kind.ATTACK_MOVE:
		takes = (b == MOUSE_BUTTON_LEFT or b == MOUSE_BUTTON_RIGHT) and not (e as InputEventMouseButton).shift_pressed
	elif _kind != Kind.CANNOT and _kind != Kind.NONE:
		takes = b == MOUSE_BUTTON_RIGHT
	if takes:
		bite()



func bite() -> void :
	_fire_pending = true
	bites += 1
	queue_redraw()


func _process(delta: float) -> void :
	var dt: = delta / maxf(Engine.time_scale, 0.01)
	_clock += dt
	if _fire_pending:
		_fire_pending = false
		_fire_at = _clock
	var said: = _want != Kind.NONE and Engine.get_process_frames() - _want_frame <= 1
	var age: = _clock - _fire_at
	var biting: = age >= 0.0 and age < BITE_IN_T + BITE_OUT_T
	if not said and _up <= 0.0 and not _drawn and not _arrow_off and not biting:
		return
	var ok: bool = command != null and is_instance_valid(command) and _allowed()
	var k: int = _want if ok and said else Kind.NONE
	var key = _want_key
	if key != null and typeof(key) == TYPE_OBJECT and not is_instance_valid(key):
		key = null
	if k != Kind.NONE:

		if _up > 0.6 and (k != _kind or typeof(key) != typeof(_key) or key != _key):
			_swap_at = _clock
		_kind = k
		_key = key
		_up = minf(1.0, _up + dt / IN_T)
	elif biting and ok:

		pass
	else:
		_up = maxf(0.0, _up - dt / OUT_T)
		if _up <= 0.0:
			_kind = Kind.NONE
			_key = null
	_arrow(_up > 0.0 and ok and command.stage_pointer == Vector2.INF)
	if not ok:
		_fire_at = -100.0
	var anim: = (_up > 0.0 and _up < 1.0) or biting or _clock - _swap_at < SWAP_T or age < HEAT_T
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
		_kind = Kind.NONE
		_fire_at = -100.0
		queue_redraw()



func _allowed() -> bool:
	var r = command.get("_reticle")
	if r != null and is_instance_valid(r):
		return bool(r.call("_allowed"))
	return false


func _arrow(off: bool) -> void :
	if off == _arrow_off:
		return
	_arrow_off = off
	POINTER_ARROW.hold(self, off)




func _draw() -> void :
	if command == null or not is_instance_valid(command) or _up <= 0.0 or _kind == Kind.NONE:
		return
	var e: = _out_cubic(_up)
	var k: = lerpf(1.0 + IN_WIDE, 1.0, e)
	var s: = (_clock - _swap_at) / SWAP_T
	if s >= 0.0 and s < 1.0:
		k *= 1.0 - SWAP_DIP * sin(s * PI)
	var age: = _clock - _fire_at
	var heat: = 0.0
	if age >= 0.0 and age < BITE_IN_T + BITE_OUT_T:
		k *= _bite(age)
	if age >= 0.0 and age < HEAT_T:
		heat = pow(1.0 - age / HEAT_T, 2.0)
	paint(self, _kind, _drawn_at if _drawn_at != Vector2.INF else command.pointer(), k, e, heat)




static func paint(ci: CanvasItem, kind: int, at: Vector2, k: = 1.0, a: = 1.0, heat: = 0.0) -> void :
	if a <= 0.004:
		return
	var w: = W * (1.0 + 0.7 * heat)
	match kind:
		Kind.GET_IN:
			var c: = INK.lerp(Color.WHITE, heat)
			_stroke(ci, at, k, [Vector2(-16.0, -6.5), Vector2(-9.5, 0.0), Vector2(-16.0, 6.5)], w, c, a)
			_stroke(ci, at, k, [Vector2(16.0, -6.5), Vector2(9.5, 0.0), Vector2(16.0, 6.5)], w, c, a)
		Kind.GET_OUT:
			var c2: = INK.lerp(Color.WHITE, heat)
			_stroke(ci, at, k, [Vector2(-10.0, -6.5), Vector2(-16.5, 0.0), Vector2(-10.0, 6.5)], w, c2, a)
			_stroke(ci, at, k, [Vector2(10.0, -6.5), Vector2(16.5, 0.0), Vector2(10.0, 6.5)], w, c2, a)
		Kind.BUILD:
			var c3: = AMBER.lerp(Color(1.0, 0.92, 0.6, 1.0), heat)
			var h: = 11.5
			var i: = 6.0
			_stroke(ci, at, k, [Vector2( - h, - i), Vector2( - h, - h), Vector2( - i, - h)], w, c3, a)
			_stroke(ci, at, k, [Vector2(i, - h), Vector2(h, - h), Vector2(h, - i)], w, c3, a)
			_stroke(ci, at, k, [Vector2(h, i), Vector2(h, h), Vector2(i, h)], w, c3, a)
			_stroke(ci, at, k, [Vector2( - i, h), Vector2( - h, h), Vector2( - h, i)], w, c3, a)
		Kind.TREAT:
			var c4: = INK.lerp(Color.WHITE, heat)
			var wh: = W_HEAVY * (1.0 + 0.5 * heat)
			for d: Vector2 in [Vector2(0.0, -1.0), Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(-1.0, 0.0)]:
				_stroke(ci, at, k, [d * 5.5, d * 13.0], wh, c4, a)
		Kind.PRISONER:
			var c5: = INK.lerp(Color.WHITE, heat)
			_stroke(ci, at, k, [Vector2(-12.5, -10.0), Vector2(-6.5, 8.0)], w, c5, a)
			_stroke(ci, at, k, [Vector2(12.5, -10.0), Vector2(6.5, 8.0)], w, c5, a)
			var head: = at + Vector2(0.0, -4.0) * k
			ci.draw_circle(head, 2.5 + CASE_W * 0.5, Color(CASE, CASE.a * a), true, -1.0, true)
			ci.draw_circle(head, 2.5, Color(c5, c5.a * a), true, -1.0, true)
		Kind.ATTACK_MOVE:
			var c6: = RED.lerp(RED_HOT, heat)
			var dart: = PackedVector2Array([at + Vector2(-8.0, -10.0) * k, at + Vector2(0.0, -5.0) * k, 
				at + Vector2(8.0, -10.0) * k, at + Vector2(0.0, 8.5) * k])
			var edge: = dart.duplicate()
			edge.append(dart[0])
			ci.draw_polyline(edge, Color(CASE, CASE.a * a), CASE_W, true)
			ci.draw_colored_polygon(dart, Color(c6, c6.a * a))

			var rim: = dart.duplicate()
			rim.append(dart[0])
			ci.draw_polyline(rim, Color(c6, c6.a * a), 1.0, true)
			for d2: Vector2 in [Vector2(0.70710678, 0.70710678), Vector2(-0.70710678, 0.70710678)]:
				_stroke(ci, at, k, [d2 * 12.0, d2 * 19.0], w, c6, a)
		Kind.CANNOT:
			_stroke(ci, at, k, [Vector2(-9.0, 0.0), Vector2(9.0, 0.0)], W_HEAVY, GREY, a)



static func _stroke(ci: CanvasItem, at: Vector2, k: float, pts: Array, w: float, col: Color, a: float) -> void :
	var line: = PackedVector2Array()
	for p: Vector2 in pts:
		line.append(at + p * k)

	var cased: = line.duplicate()
	var n: = cased.size()
	if n >= 2:
		cased[0] = line[0] + (line[0] - line[1]).normalized() * (CASE_W * 0.5)
		cased[n - 1] = line[n - 1] + (line[n - 1] - line[n - 2]).normalized() * (CASE_W * 0.5)
	ci.draw_polyline(cased, Color(CASE, CASE.a * a), w + CASE_W, true)
	ci.draw_polyline(line, Color(col, col.a * a), w, true)




static func _bite(age: float) -> float:
	if age < BITE_IN_T:
		var i: = age / BITE_IN_T
		return lerpf(BITE_START, BITE_DEEP, 1.0 - (1.0 - i) * (1.0 - i))
	var o: = clampf((age - BITE_IN_T) / BITE_OUT_T, 0.0, 1.0)
	var c1: = BITE_SPRING
	var c3: = c1 + 1.0
	var y: = o - 1.0
	return lerpf(BITE_DEEP, 1.0, 1.0 + c3 * y * y * y + c1 * y * y)


static func _out_cubic(x: float) -> float:
	var i: = 1.0 - x
	return 1.0 - i * i * i
