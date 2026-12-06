class_name OrderInk
extends MeshInstance3D























static var old: = UserArgs.args.has("--oldorderline")

const SHADER: = preload("res://shaders/order_line.gdshader")


const WORLD_WORDS: = preload("res://scripts/ui/world_words.gd")


enum Ink{MOVE, HULL, ATTACK}

enum Mark{NONE, DOT, RING, POST, GOAL}



const INK_HALF_PX: = 1.0
const EDGE_PX: = 2.4
const PAD_PX: = 1.5


const CLEAR_M: = 0.46
const GAP_PX: = 3.0

const ARROW_HALF_PX: = 5.6


const GROUP_END_M: = 14.0
const GROUP_START_M: = 20.0

const SETTLED_S: = 60.0

const ROUTE_DOTS_PX: = 7.0

const DOT_R: = 0.15
const DOT_MIN_PX: = 3.0
const RING_R: = 0.42
const RING_MIN_PX: = 6.0
const HULL_RING_R: = 1.3
const SQUAD_RING_R: = 1.1
const GOAL_R: = 1.0

const POST_TICK: = Vector2(0.56, 0.82)


const GROW_S: = 0.26
const REGROW_M: = 2.5



const YOUNG_S: = 1.0
const REGROW_YOUNG_M: = 12.0

const LOCK_FROM: = 3.2
const LOCK_S: = 0.36



static var SNOW: = {"ink": [Color(0.12, 0.56, 0.31), Color(0.8, 0.57, 0.04), Color(0.82, 0.17, 0.11)], 
	"edge": 0.34}
static var SAND: = {"ink": [Color(0.07, 0.47, 0.3), Color(0.64, 0.34, 0.03), Color(0.76, 0.13, 0.07)], 
	"edge": 0.4}
static var SWARD: = {"ink": [Color(0.76, 0.98, 0.87), Color(1.0, 0.86, 0.52), Color(1.0, 0.5, 0.4)], 
	"edge": 0.56}

static var AUTUMN: = {"ink": [Color(0.76, 0.98, 0.87), Color(1.0, 0.93, 0.74), Color(1.0, 0.48, 0.38)], 
	"edge": 0.6}
static var DARK: = {"ink": [Color(0.62, 0.96, 0.74), Color(1.0, 0.82, 0.4), Color(1.0, 0.4, 0.3)], 
	"edge": 0.5}

var _im: = ImmediateMesh.new()
var _edge: = ShaderMaterial.new()
var _ink: = ShaderMaterial.new()
var _open: = false

var _drew: = false

var _game: Node = null
var _prepped: = false
var _cam: Camera3D = null
var _ortho: = true
var _f: = Vector3.FORWARD
var _right: = Vector3.RIGHT
var _up: = Vector3.UP
var _eye: = Vector3.ZERO

var _ppm: = 1.0
var _ground: = -1
var _inks: Array = SNOW.ink

var _born: = {}
var _frame: = 0


var _clock: = 0.0


var _wants: Array = []

var strokes: = 0


func _init() -> void :
	name = "OrderInk"
	mesh = _im
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_edge.shader = SHADER
	_ink.shader = SHADER
	_edge.set_shader_parameter("edge_pass", true)
	for m: ShaderMaterial in [_edge, _ink]:
		m.set_shader_parameter("ink_half_px", INK_HALF_PX)
		m.set_shader_parameter("edge_px", EDGE_PX)
		m.set_shader_parameter("grow_s", GROW_S)


	_edge.render_priority = Material.RENDER_PRIORITY_MAX - 1
	_ink.render_priority = Material.RENDER_PRIORITY_MAX
	_edge.next_pass = _ink




static func palette(style: int, autumn: bool, below: bool) -> Dictionary:
	if below:
		return DARK
	match style:
		MatchConfig.Style.SNOW:
			return SNOW
		MatchConfig.Style.DESERT:
			return SAND
		MatchConfig.Style.GRASS:
			return AUTUMN if autumn else SWARD
	return DARK




func ink(kind: int, a: = 1.0) -> Color:
	_prep()
	if kind == Ink.MOVE:
		kind = WORLD_WORDS.move_ink(Ink.MOVE, Ink.HULL)
	return Color(_inks[kind], a)




func begin(game: Node) -> void :
	if _drew:
		_im.clear_surfaces()
		_drew = false
	_open = false
	strokes = 0
	_frame += 1
	_clock += get_process_delta_time()
	_game = game
	_prepped = false
	_cam = null




func _prep() -> bool:
	if _prepped:
		return _cam != null
	_prepped = true
	if _game == null or not is_instance_valid(_game):
		return false
	var cam: Camera3D = _game.view_camera()
	_cam = cam if cam != null and is_instance_valid(cam) and cam.is_inside_tree() else null
	if _cam == null:
		return false
	var arena = _game.get("arena")
	var style: int = int(arena.style) if arena != null else MatchConfig.Style.PROTOTYPE
	var below: = bool(_game.get("view_below"))
	var key: = style * 4 + int(Autumn.on) * 2 + int(below)
	if key != _ground:
		_ground = key
		var pal: = palette(style, Autumn.on, below)
		_inks = pal.ink
		_edge.set_shader_parameter("edge_alpha", float(pal.edge))
	var b: = _cam.global_transform.basis
	_f = - b.z.normalized()
	_right = b.x.normalized()
	_up = b.y.normalized()
	_eye = _cam.global_position
	_ortho = _cam.projection == Camera3D.PROJECTION_ORTHOGONAL
	var vh: = _cam.get_viewport().get_visible_rect().size.y
	if _ortho:
		_ppm = vh / maxf(_cam.size, 0.001)
	else:
		_ppm = vh / (2.0 * tan(deg_to_rad(_cam.fov) * 0.5))
	return true



func end() -> void :
	if not _wants.is_empty():
		flush()
	if _open:
		_im.surface_end()
		_open = false
		_drew = true
	if not _born.is_empty():
		for k in _born.keys():
			if int(_born[k][2]) != _frame:
				_born.erase(k)




func age(key: int, to: Vector3) -> float:
	var e = _born.get(key)
	var moved: = INF if e == null else Vector2((e[0] as Vector3).x - to.x, (e[0] as Vector3).z - to.z).length()
	var young: bool = e != null and _clock - float(e[1]) < YOUNG_S
	if moved > (REGROW_YOUNG_M if young else REGROW_M):
		_born[key] = [to, _clock, _frame]
		return 0.0
	e[0] = to
	e[2] = _frame
	return _clock - float(e[1])



static func wiped(a: float) -> float:
	var u: = clampf(a / GROW_S, 0.0, 1.0)
	return 1.0 - pow(1.0 - u, 3.0)



func _px(p: Vector3) -> float:
	if _ortho:
		return _ppm
	return _ppm / maxf((p - _eye).dot(_f), 0.05)



func _seen(p: Vector3) -> bool:
	return _ortho or (p - _eye).dot(_f) > 0.3




func _quad(p00: Vector3, p10: Vector3, p11: Vector3, p01: Vector3, u0: float, u1: float, v0: float, 
		v1: float, k: Vector2, col: Color) -> void :
	if not _open:
		_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _edge)
		_open = true
	strokes += 1
	_im.surface_set_color(col)
	_im.surface_set_uv2(k)
	var a: = Vector2(u0, v0)
	var c: = Vector2(u1, v1)
	_im.surface_set_uv(a)
	_im.surface_add_vertex(p00)
	_im.surface_set_uv(Vector2(u1, v0))
	_im.surface_add_vertex(p10)
	_im.surface_set_uv(c)
	_im.surface_add_vertex(p11)
	_im.surface_set_uv(a)
	_im.surface_add_vertex(p00)
	_im.surface_set_uv(c)
	_im.surface_add_vertex(p11)
	_im.surface_set_uv(Vector2(u0, v1))
	_im.surface_add_vertex(p01)






func seg(a: Vector3, b: Vector3, col: Color, cut_a: = 0.0, cut_b: = 0.0, code: = -1.0, 
		len_px: = -1.0) -> void :
	if not _prep() or not _seen(a) or not _seen(b):
		return
	if len_px < 0.0:
		len_px = _cam.unproject_position(a).distance_to(_cam.unproject_position(b))
	var drawn: = len_px - cut_a - cut_b
	if drawn <= 0.5:
		return
	var v: = _f if _ortho else (a.lerp(b, 0.5) - _eye).normalized()
	var s: = b - a
	var sp: = s - v * s.dot(v)
	if sp.length_squared() < 1e-08:
		return
	var dir: = sp.normalized()
	var side: = dir.cross(v).normalized()
	var reach: = ARROW_HALF_PX if code >= 0.0 else INK_HALF_PX * (1.25 if code <= -2.0 else 1.0)
	var ext: = reach + EDGE_PX + PAD_PX
	var ea: = ext / _px(a)
	var eb: = ext / _px(b)
	_quad(a - dir * ea - side * ea, b + dir * eb - side * eb, b + dir * eb + side * eb, 
		a - dir * ea + side * ea, - cut_a - ext, len_px - cut_a + ext, - ext, ext, 
		Vector2(drawn, code), col)




static func _reach(ab: Vector2, d: Vector2) -> float:
	var q: = Vector2(d.x / maxf(ab.x, 0.0001), d.y / maxf(ab.y, 0.0001))
	return 1.0 / maxf(q.length(), 0.0001)





func _axes(c: Vector3, r: float, least: float) -> Vector2:
	var ppm: = _px(c)
	var rr: = maxf(r, least / ppm)
	var v: = _f if _ortho else (c - _eye).normalized()
	return Vector2(rr * ppm, rr * ppm * clampf(absf(v.y), 0.15, 1.0))



func _mark(c: Vector3, ab: Vector2, col: Color, filled: bool) -> void :
	if not _prep() or not _seen(c):
		return
	var ppm: = _px(c)
	var ext: = INK_HALF_PX + EDGE_PX + PAD_PX
	var hx: = ab.x + ext
	var hy: = ab.y + ext
	var wx: = _right * (hx / ppm)
	var wy: = _up * (hy / ppm)
	_quad(c - wx - wy, c + wx - wy, c + wx + wy, c - wx + wy, - hx, hx, - hy, hy, 
		Vector2( - ab.x, - ab.y if filled else ab.y), col)


func dot(c: Vector3, col: Color, r: = DOT_R) -> void :
	_mark(c, _axes(c, r, DOT_MIN_PX), col, true)


func ring(c: Vector3, col: Color, r: = RING_R) -> void :
	_mark(c, _axes(c, r, RING_MIN_PX), col, false)


static func _mark_r(kind: int) -> float:
	match kind:
		Mark.DOT:
			return DOT_R
		Mark.GOAL:
			return GOAL_R
	return RING_R



func mark(at: Vector3, kind: int, col: Color, r: = -1.0) -> void :
	match kind:
		Mark.DOT:
			dot(at, col)
		Mark.RING:
			ring(at, col, r if r > 0.0 else RING_R)
		Mark.POST:
			ring(at, col)
			for i in 4:
				var ang: = PI * 0.25 + PI * 0.5 * float(i)
				var d: = Vector3(cos(ang), 0.0, sin(ang))
				seg(at + d * POST_TICK.x, at + d * POST_TICK.y, col)
		Mark.GOAL:
			ring(at, col, r if r > 0.0 else GOAL_R)
			dot(at, col)







func order(from: Vector3, to: Vector3, col: Color, kind: = Mark.DOT, marked: = true, 
		clear: = CLEAR_M, r: = -1.0, key: = -1) -> void :
	if not _prep() or not _seen(from) or not _seen(to):
		return
	var t: = age(key, to) if key >= 0 else SETTLED_S
	var g: = wiped(t)
	var d: = _cam.unproject_position(to) - _cam.unproject_position(from)
	var len_px: = d.length()
	if len_px >= 1.0:
		d /= len_px
		var cut_a: = _reach(_axes(from, clear, 0.0), d)
		var cut_b: = 0.0
		if kind != Mark.NONE:
			var rr: = r if r > 0.0 else _mark_r(kind)
			var least: = DOT_MIN_PX if kind == Mark.DOT else RING_MIN_PX
			cut_b = _reach(_axes(to, rr, least), d) + GAP_PX + (0.0 if kind == Mark.DOT else INK_HALF_PX)
		seg(from, to, col, cut_a, cut_b, t, len_px)
	if not marked or kind == Mark.NONE:
		return

	if g > 0.55:
		mark(to, kind, Color(col, col.a * smoothstep(0.55, 1.0, g)), r)

	var u: = (t - GROW_S * 0.7) / LOCK_S
	if u > 0.0 and u < 1.0:
		var e: = 1.0 - pow(1.0 - u, 3.0)
		var base: = r if r > 0.0 else (_mark_r(kind) if kind != Mark.DOT else DOT_R * 1.6)
		var least: = (DOT_MIN_PX * 1.6) if kind == Mark.DOT else RING_MIN_PX
		var k: = lerpf(LOCK_FROM if kind == Mark.DOT else 1.7, 1.0, e)
		_mark(to, _axes(to, base, least) * k, Color(col, col.a * 0.9 * sin(PI * u)), false)




func want(from: Vector3, to: Vector3, col: Color, kind: = Mark.DOT, key: = -1, marked: = true, 
		clear: = CLEAR_M) -> void :
	_wants.append([from, to, col, kind, key, marked, clear])






func flush() -> void :
	var wants: = _wants
	_wants = []
	if wants.is_empty() or not _prep():
		return
	var groups: Array = []
	for w in wants:
		var placed: = false
		for gr: Array in groups:
			var f: Array = gr[0]
			if f[2] == w[2] and int(f[3]) == int(w[3]) and _flat(f[1], w[1]) < GROUP_END_M\
			and _flat(f[0], w[0]) < GROUP_START_M:
				gr.append(w)
				placed = true
				break
		if not placed:
			groups.append([w])
	for gr: Array in groups:
		if gr.size() == 1:
			var w: Array = gr[0]
			order(w[0], w[1], w[2], int(w[3]), bool(w[5]), float(w[6]), -1.0, int(w[4]))
		else:
			_group(gr)


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()






func _group(gr: Array) -> void :
	var n: = float(gr.size())
	var s0: = Vector3.ZERO
	var e0: = Vector3.ZERO
	for w: Array in gr:
		s0 += w[0]
		e0 += w[1]
	s0 /= n
	e0 /= n
	var re: = 0.0
	var t: = SETTLED_S
	var ages: Array = []
	for w: Array in gr:
		re = maxf(re, _flat(w[1], e0))
		var t_w: = age(int(w[4]), w[1]) if int(w[4]) >= 0 else SETTLED_S
		ages.append(t_w)
		t = minf(t, t_w)
	var col: Color = gr[0][2]
	var kind: int = int(gr[0][3])
	var marked: bool = bool(gr[0][5])
	var dir: = Vector3(e0.x - s0.x, 0.0, e0.z - s0.z)
	if dir.length_squared() > 0.0001:
		dir = dir.normalized()
		var a: = s0
		var b: = e0
		if (b - a).dot(dir) > 0.5:
			var d: = _cam.unproject_position(b) - _cam.unproject_position(a)
			var len_px: = d.length()
			if len_px >= 1.0:
				d /= len_px
				var least: = DOT_MIN_PX if kind == Mark.DOT else RING_MIN_PX
				var cut_a: = _reach(_axes(a, float(gr[0][6]), 0.0), d)
				var cut_b: = _reach(_axes(b, _mark_r(kind), least), d) + GAP_PX\
				+ (0.0 if kind == Mark.DOT else INK_HALF_PX)
				seg(a, b, col, cut_a, cut_b, t, len_px)
	if not marked:
		return

	for i in gr.size():
		var w: Array = gr[i]
		var g: = wiped(float(ages[i]))
		if g > 0.55:
			mark(w[1], kind, Color(col, col.a * smoothstep(0.55, 1.0, g)), -1.0)

	var u: = (t - GROW_S * 0.7) / LOCK_S
	if u > 0.0 and u < 1.0:
		var e: = 1.0 - pow(1.0 - u, 3.0)
		var ab: = _axes(e0, re + _mark_r(kind) + 0.25, RING_MIN_PX)
		_mark(e0, ab * lerpf(1.25, 1.0, e), Color(col, col.a * 0.75 * sin(PI * u)), false)




func routes(cl) -> void :

	for m in cl.selected_men:
		if not is_instance_valid(m) or m.body == null or m.waypoints.is_empty():
			continue
		if not _prep():
			return
		var mc: = ink(Ink.MOVE)
		var own: bool = m.has_order()
		var from: Vector3 = m.order_at if own else m.body.global_position
		var fr: = DOT_R if own else CLEAR_M
		for w in m.waypoints:
			var p: Vector3 = w[0]
			p = Vector3(p.x, 0.1, p.z)
			leg(Vector3(from.x, 0.1, from.z), p, mc, fr)
			from = p
			fr = DOT_R
	if CommandLayer.squads_on:
		for sq in cl.held_squads():
			if sq.waypoints.is_empty():
				continue
			if not _prep():
				return
			var mc: = ink(Ink.MOVE)
			var from: Vector3 = sq.cmd_at
			var fr: = SQUAD_RING_R
			for p in sq.waypoints:
				var q: = Vector3(p.x, 0.1, p.z)
				leg(Vector3(from.x, 0.1, from.z), q, mc, fr)
				from = q
				fr = DOT_R
	for v in cl.selected_vehicles:
		if not is_instance_valid(v) or v.dead or v.route_queue.is_empty():
			continue
		if not _prep():
			return
		var hc: = ink(Ink.HULL)
		var from: Vector3 = v.order_point()
		var fr: = HULL_RING_R
		if from == Vector3.INF:
			from = v.global_position
		for p in v.route_queue:
			var q: = Vector3(p.x, 0.1, p.z)
			leg(Vector3(from.x, 0.1, from.z), q, hc, fr)
			from = q
			fr = DOT_R




func leg(from: Vector3, to: Vector3, col: Color, from_r: = DOT_R) -> void :
	if not _prep() or not _seen(from) or not _seen(to):
		return
	var d: = _cam.unproject_position(to) - _cam.unproject_position(from)
	var len_px: = d.length()
	if len_px >= 1.0:
		d /= len_px
		var least: = DOT_MIN_PX if from_r <= DOT_R else RING_MIN_PX
		var cut_a: = _reach(_axes(from, from_r, least), d) + GAP_PX
		var cut_b: = _reach(_axes(to, DOT_R, DOT_MIN_PX), d) + GAP_PX
		seg(from, to, col, cut_a, cut_b, - ROUTE_DOTS_PX, len_px)
	dot(to, col)
