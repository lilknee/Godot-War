class_name BubbleGlass
extends RefCounted






























































static var on: = not UserArgs.args.has("--oldbubbles")


static var close: = not UserArgs.args.has("--oldbubbleplace")


static var FILL: = Color(0.016, 0.02, 0.025, 0.66)
static var EDGE: = Color(1.0, 1.0, 1.0, 0.13)

static var INK: = Color(0.955, 0.958, 0.955, 0.97)
static var INK_THOUGHT: = Color(0.77, 0.79, 0.81, 0.97)


const WEIGHT: = 540
const FONT_PX: = 11
const FONT_PX_FAR: = 10
const FAR_UNDER: = 0.88
const NEAR_OVER: = 0.92

const PAD: = Vector2(8.0, 4.0)
const RADIUS: = 8.5
const TAIL: = Vector2(7.0, 5.5)

const MIN_K: = 0.78

const OVER_MAN: = 22.0

const ARRIVE: = 0.14
const RISE: = 4.0


const C_WEIGHT: = 560
const C_FONT_PX: = 10
const C_FONT_PX_FAR: = 9
const C_PAD: = Vector2(7.0, 3.5)
const C_TAIL: = Vector2(6.0, 5.0)

const HEAD_UP: = 0.22
const HEAD_GAP: = 3.0

const HEAD_FOLLOW: = 12.0




const LIE_MID: = -0.15
const DOWN_MID: = 0.8
const DOWN_HEAD: = 1.5
const LIE_REACH: = 0.95



const STACK_GAP: = 2.0
const NUDGE_NEW: = 1.6
const NUDGE_KEEP: = 2.4
const NUDGE_SLACK: = 8.0

const SIDE_GAIN: = 3.0

const GLIDE: = 16.0
const DWELL: = 0.5



const LIFT_STEP: = 4.0
const LIFT_MAX: = 96.0
const LIFT_GAP: = 3.0

static var LEAD_DARK: = Color(0.016, 0.02, 0.025, 0.46)
static var LEAD_LIGHT: = Color(1.0, 1.0, 1.0, 0.34)

const KEEP: = {"i": "I", "i'm": "I'm", "i've": "I've", "i'll": "I'll", "i'd": "I'd", "rpg": "RPG", "rpgs": "RPGs", 
	"ok": "OK"}

static var _font: Font = null
static var _font_c: Font = null
static var _warmed: = false
static var _far: = false

static var _meshes: = {}


static func ui_look_changed() -> void :
	_meshes.clear()

static var _said: = {}

static var _names: = {}


static func the_font() -> Font:
	if close:
		if _font_c == null:
			_font_c = MenuStyle.font(C_WEIGHT, 14, 0.0)
		return _font_c
	if _font == null:
		_font = MenuStyle.font(WEIGHT, 14, 0.0)
	return _font




static func warm() -> void :
	if _warmed:
		return
	_warmed = true
	var chars: = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:;/-+()'!?…"
	for px in ([C_FONT_PX, C_FONT_PX_FAR] if close else [FONT_PX, FONT_PX_FAR]):
		the_font().get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, px)






static func learn(name: String) -> void :
	if name == "":
		return
	var key: = name.to_lower()
	if _names.has(key):
		return
	var proper: = name
	if name == name.to_upper():
		proper = ""
		var up: = true
		for i in key.length():
			var ch: = key[i]
			proper += ch.to_upper() if up else ch
			up = not _letter(ch)
	_names[key] = proper

	_said.clear()


static func _letter(ch: String) -> bool:
	return ch.to_upper() != ch.to_lower()



static func sentence(text: String) -> String:
	var have = _said.get(text)
	if have != null:
		return have
	if _said.size() > 4096:
		_said.clear()
	var out: = _sentence(text)
	_said[text] = out
	return out


static func _sentence(text: String) -> String:
	var low: = text.to_lower()
	var n: = low.length()
	var out: = ""
	var word: = ""

	var start: = true
	for i in n + 1:
		var ch: = low[i] if i < n else ""

		if ch != "" and (_letter(ch) or (ch == "'" and word != "" and i + 1 < n and _letter(low[i + 1]))):
			word += ch
			continue
		if word != "":
			out += _word(word, start)
			start = false
			word = ""
		if ch == "":
			break
		out += ch
		if ch == "!" or ch == "?":
			start = true
		elif ch == ".":

			if not ((i > 0 and low[i - 1] == ".") or (i + 1 < n and low[i + 1] == ".")):
				start = true
		elif ch >= "0" and ch <= "9":

			start = false
	return out


static func _word(w: String, start: bool) -> String:
	var keep = KEEP.get(w)
	if keep != null:
		return keep
	var name = _names.get(w)
	if name != null:
		return name
	if w.ends_with("'s"):
		name = _names.get(w.substr(0, w.length() - 2))
		if name != null:
			return String(name) + "'s"

	if w.length() == 1 and w != "a":
		return w.to_upper()
	if start:
		return w[0].to_upper() + w.substr(1)
	return w












static func head_tip(who, cam: Camera3D, s: float, m: Dictionary, now: float, over_badge: bool) -> Vector2:
	var before: float = float(m.get("g_t", - INF))
	var fresh: bool = now - before > 0.25
	var dt: float = 0.0 if fresh else clampf(now - before, 0.0, 0.1)
	m["g_t"] = now
	m["g_dt"] = dt
	m["g_fresh"] = fresh

	var base: Vector3 = who.get_global_transform_interpolated().origin
	var off_now: Vector3
	var lie_now: = 0.0
	var mid_now: = Vector3.ZERO
	if who.downed or who.dead:
		var along: Vector3 = who.global_transform.basis.z
		along.y = 0.0
		along = along.normalized() if along.length_squared() > 0.0001 else Vector3.ZERO
		off_now = along * DOWN_HEAD + Vector3.UP * 0.3
		lie_now = 1.0
		mid_now = along * DOWN_MID
	else:
		off_now = who.eye_position() - who.global_position + Vector3.UP * HEAD_UP
		if who.prone != null and who.prone.low > 0.001:
			lie_now = float(who.prone.low)
			mid_now = who._prone_fwd() * LIE_MID
	var off: Vector3 = off_now
	var lie: float = lie_now
	var mid: Vector3 = mid_now
	if not fresh and m.has("g_off"):
		var f: float = 1.0 - exp( - HEAD_FOLLOW * dt)
		off = (m["g_off"] as Vector3).lerp(off_now, f)
		lie = lerpf(float(m.get("g_lie", lie_now)), lie_now, f)
		mid = (m.get("g_mid", mid_now) as Vector3).lerp(mid_now, f)
	m["g_off"] = off
	m["g_lie"] = lie
	m["g_mid"] = mid
	var tip: Vector2 = cam.unproject_position(base + off) - Vector2(0.0, HEAD_GAP * s)
	if lie > 0.01:

		var up_ground: Vector3 = cam.global_transform.basis.y
		up_ground.y = 0.0
		up_ground = up_ground.normalized() if up_ground.length_squared() > 0.0001 else Vector3.FORWARD
		var top: float = cam.unproject_position(base + mid + up_ground * LIE_REACH + Vector3.UP * 0.25).y\
		- HEAD_GAP * s
		tip.y = lerpf(tip.y, minf(tip.y, top), lie)
	var up: = 0.0
	if over_badge:
		var p: Vector2 = cam.unproject_position(base + Vector3.UP * UnitBadge.ANCHOR_UP)
		var plate: = UnitBadge.plate_centre(p, 1.0, s)
		up = maxf(tip.y - (plate.y - UnitBadge.R * s * UnitBadge.ASPECT - 3.0 * s), 0.0)
	m["g_up"] = up
	return tip




static func corner_of(body: Vector2, k: float, left: bool, lift: = 0.0, up: = 0.0) -> Vector2:
	var tx: float = foot_x(body, k)
	return Vector2( - (body.x - tx) if left else - tx, 
		- roundf(C_TAIL.y * k) - body.y - roundf(lift) - roundf(up))





static func foot_x(_body: Vector2, k: float) -> float:
	return ceilf((RADIUS + C_TAIL.x * 0.38) * k + 0.6)









static func place(tip: Vector2, body: Vector2, k: float, hard: Array, soft: Array, screen: Vector2, 
		prev: Array, keep: bool, may_change: bool, lean_left: = false, up: = 0.0) -> Array:
	var most: float = (NUDGE_KEEP if keep else NUDGE_NEW) * (body.y + STACK_GAP) + NUDGE_SLACK
	if not prev.is_empty() and not may_change:
		var held: = Rect2(tip + corner_of(body, k, prev[0], prev[1], up), body).grow(1.5)
		if _fits(held, screen) and not _meets(held, hard):
			return prev
	var first: bool = lean_left if prev.is_empty() else bool(prev[0])
	var best: Array = []
	var best_on_plate: = false
	for left in [first, not first]:
		var lift: = _lift_clear_of(tip, body, k, left, up, hard, most)
		if lift < 0.0:
			continue
		var rect: = Rect2(tip + corner_of(body, k, left, lift, up), body).grow(1.5)
		if not _fits(rect, screen):
			continue
		var on_plate: = _meets(rect, soft)
		if best.is_empty() or lift < float(best[1]) - SIDE_GAIN\
		or (lift <= float(best[1]) + SIDE_GAIN and best_on_plate and not on_plate):
			best = [left, lift]
			best_on_plate = on_plate
	return best


static func _fits(rect: Rect2, screen: Vector2) -> bool:
	return rect.position.x >= 2.0 and rect.end.x <= screen.x - 2.0


static func _meets(rect: Rect2, others: Array) -> bool:
	for q in others:
		if (q as Rect2).intersects(rect):
			return true
	return false




static func _lift_clear_of(tip: Vector2, body: Vector2, k: float, left: bool, up: float, hard: Array, 
		most: float) -> float:
	var lift: = 0.0
	for _try in 8:
		var rect: = Rect2(tip + corner_of(body, k, left, lift, up), body).grow(1.5)
		var more: = -1.0
		for q in hard:
			if (q as Rect2).intersects(rect):
				more = maxf(more, rect.end.y - (q as Rect2).position.y + STACK_GAP)
		if more < 0.0:
			return lift
		lift = ceilf(lift + more)
		if lift > most:
			return -1.0
	return -1.0





static func draw_close(c: CanvasItem, tip: Vector2, text: String, w: float, body: Vector2, px: int, 
		thought: bool, age: float, alpha: float, k: float, at_place: Array, m: Dictionary) -> void :
	var left: bool = at_place[0]
	var lift: float = at_place[1]
	var rel: = corner_of(body, k, left, lift, float(m.get("g_up", 0.0)))
	var ease: Vector2 = Vector2.ZERO
	if not bool(m.get("g_fresh", true)) and m.has("g_rel"):
		ease = m.get("g_ease", Vector2.ZERO)
		var was: Vector2 = m["g_rel"]
		if was.distance_squared_to(rel) > 0.25:
			ease += was - rel
		ease *= exp( - GLIDE * float(m.get("g_dt", 0.0)))
		if ease.length_squared() < 0.09:
			ease = Vector2.ZERO
	m["g_rel"] = rel
	m["g_ease"] = ease

	var t: float = clampf(age / ARRIVE, 0.0, 1.0)
	var e: float = 1.0 - (1.0 - t) * (1.0 - t)
	var a: float = alpha * e
	var at: = (tip + rel + ease + Vector2(0.0, (1.0 - e) * RISE)).round()
	c.draw_mesh(_mesh_close(body, k, left, lift <= 0.5 and float(m.get("g_up", 0.0)) <= 0.0), null, 
		Transform2D(0.0, at), Color(1.0, 1.0, 1.0, a))
	var ink: Color = INK_THOUGHT if thought else INK
	c.draw_string(the_font(), Vector2(at.x + roundf((body.x - w) * 0.5), 
		at.y + roundf(body.y * 0.5 + float(px) * 0.36)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 
		Color(ink, ink.a * a))




static func _mesh_close(body: Vector2, k: float, left: bool, tail: bool) -> ArrayMesh:
	var key: = "c|%d|%d|%d|%d|%d" % [int(body.x), int(body.y), int(round(k * 20.0)), int(left), int(tail)]
	var have: ArrayMesh = _meshes.get(key)
	if have != null:
		return have
	var pen: = UnitBadge._MeshPen.new()
	var poly: = outline(Rect2(Vector2.ZERO, body), minf(RADIUS * k, body.y * 0.5), 
		tail_of(body, k, left) if tail else [])
	_soft_fill(pen, poly, FILL)
	pen.stroke(poly, EDGE, 1.0, true)
	var mesh: = pen.mesh()
	_meshes[key] = mesh
	return mesh




static func tail_of(body: Vector2, k: float, left: bool) -> Array:
	if body.x < 30.0 * k:
		return []
	var tx: float = foot_x(body, k)
	var x: float = body.x - tx if left else tx
	var tw: float = C_TAIL.x * k
	var tip: = Vector2(x, body.y + roundf(C_TAIL.y * k))
	if left:
		return [x + tw * 0.38, tip, x - tw * 0.62]
	return [x + tw * 0.62, tip, x - tw * 0.38]







static func draw_row(c: CanvasItem, tip: Vector2, said: String, thought: bool, age: float, alpha: float, 
		s: float, rects: Array) -> void :
	var k: float = maxf(s, MIN_K)
	var px: = px_for(k)
	var text: = sentence(said)
	var font: = the_font()
	var w: float = ceilf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
	var body: = body_for(w, px, k)
	tip = tip.round()
	var lift: = lay_out(tip, body, k, rects)

	var t: float = clampf(age / ARRIVE, 0.0, 1.0)
	var e: float = 1.0 - (1.0 - t) * (1.0 - t)
	var a: float = alpha * e
	var at: = tip + Vector2(0.0, roundf((1.0 - e) * RISE))
	c.draw_mesh(_mesh(body, k, lift), null, Transform2D(0.0, at), Color(1.0, 1.0, 1.0, a))
	var corner: = at + body_pos(body, k, lift)
	var ink: Color = INK_THOUGHT if thought else INK
	c.draw_string(font, Vector2(roundf(corner.x + (body.x - w) * 0.5), 
		roundf(corner.y + body.y * 0.5 + float(px) * 0.36)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 
		Color(ink, ink.a * a))




static func px_for(k: float) -> int:
	if _far:
		_far = k < NEAR_OVER
	else:
		_far = k < FAR_UNDER
	if close:
		return C_FONT_PX_FAR if _far else C_FONT_PX
	return FONT_PX_FAR if _far else FONT_PX




static func body_for(w: float, px: int, k: float) -> Vector2:
	var pad: Vector2 = C_PAD if close else PAD
	var pad_y: float = pad.y * lerpf(0.74, 1.0, (k - MIN_K) / (1.0 - MIN_K))
	return Vector2(ceilf((w + pad.x * k * 2.0) * 0.5) * 2.0, ceilf(float(px) + pad_y * 2.0))




static func body_pos(body: Vector2, k: float, lift: float) -> Vector2:
	var tx: float = roundf(clampf(body.x * 0.28, 12.0 * k, 18.0 * k))
	return Vector2( - tx, - roundf(TAIL.y * k) - lift - body.y)




static func lay_out(tip: Vector2, body: Vector2, k: float, rects: Array) -> float:
	var lift: = 0.0
	for _try in 10:
		var rect: = Rect2(tip + body_pos(body, k, lift), body).grow(2.0)
		var over: = Rect2()
		var hit: = false
		for q in rects:
			if (q as Rect2).intersects(rect):
				hit = true
				over = q
				break
		if not hit:
			rects.append(rect)
			return lift
		lift = minf(ceilf((lift + rect.end.y - over.position.y + LIFT_GAP) / LIFT_STEP) * LIFT_STEP, LIFT_MAX)
		if lift >= LIFT_MAX:
			break
	rects.append(Rect2(tip + body_pos(body, k, lift), body).grow(2.0))
	return lift




static func _mesh(body: Vector2, k: float, lift: float) -> ArrayMesh:
	var key: = "%d|%d|%d|%d" % [int(body.x), int(body.y), int(round(k * 20.0)), int(round(lift))]
	var have: ArrayMesh = _meshes.get(key)
	if have != null:
		return have
	var r: = Rect2(body_pos(body, k, lift), body)
	var pen: = UnitBadge._MeshPen.new()
	var tail: Array = []
	if lift > 0.0:
		var line: = PackedVector2Array([Vector2(0.5, r.end.y), Vector2(0.5, -1.0)])
		pen.stroke(line, LEAD_DARK, 2.6, false)
		pen.stroke(line, LEAD_LIGHT, 1.0, false)
	elif body.x >= 28.0 * k:
		tail = [TAIL.x * k * 0.62, Vector2.ZERO, - TAIL.x * k * 0.38]
	var poly: = outline(r, minf(RADIUS * k, body.y * 0.5), tail)
	_soft_fill(pen, poly, FILL)
	pen.stroke(poly, EDGE, 1.0, true)
	var mesh: = pen.mesh()
	_meshes[key] = mesh
	return mesh




static func outline(r: Rect2, rad: float, tail: Array) -> PackedVector2Array:
	var raw: = PackedVector2Array()
	var x0: = r.position.x
	var y0: = r.position.y
	var x1: = r.end.x
	var y1: = r.end.y
	_corner(raw, Vector2(x0 + rad, y0 + rad), rad, PI, PI * 1.5)
	_corner(raw, Vector2(x1 - rad, y0 + rad), rad, PI * 1.5, TAU)
	_corner(raw, Vector2(x1 - rad, y1 - rad), rad, 0.0, PI * 0.5)
	if not tail.is_empty():
		raw.append(Vector2(float(tail[0]), y1))
		raw.append(tail[1])
		raw.append(Vector2(float(tail[2]), y1))
	_corner(raw, Vector2(x0 + rad, y1 - rad), rad, PI * 0.5, PI)
	var out: = PackedVector2Array()
	for p in raw:
		if out.is_empty() or out[out.size() - 1].distance_squared_to(p) > 0.01:
			out.append(p)
	while out.size() > 3 and out[0].distance_squared_to(out[out.size() - 1]) <= 0.01:
		out.remove_at(out.size() - 1)
	return out


static func _corner(into: PackedVector2Array, cen: Vector2, r: float, a0: float, a1: float) -> void :
	var n: = maxi(int(ceil(r * 1.1)), 4)
	for i in n + 1:
		var a: = lerpf(a0, a1, float(i) / float(n))
		into.append(cen + Vector2(cos(a), sin(a)) * r)




static func _soft_fill(pen, poly: PackedVector2Array, col: Color) -> void :
	var n: = poly.size()
	var area: = 0.0
	for i in n:
		area += poly[i].cross(poly[(i + 1) % n])
	var sgn: = 1.0 if area > 0.0 else -1.0
	pen.fill(poly, col)
	var clear: = Color(col.r, col.g, col.b, 0.0)
	var base: int = pen.pts.size()
	for i in n:
		var b: Vector2 = poly[i]
		var n1: Vector2 = (b - poly[(i + n - 1) % n]).orthogonal().normalized() * sgn
		var n2: Vector2 = (poly[(i + 1) % n] - b).orthogonal().normalized() * sgn
		var nm: Vector2 = (n1 + n2).normalized()
		var reach: float = 1.0 / maxf(nm.dot(n1), 0.5)
		pen.pts.append(b)
		pen.cols.append(col)
		pen.pts.append(b + nm * reach)
		pen.cols.append(clear)
	for i in n:
		var j: = (i + 1) % n
		var a0: = base + i * 2
		var b0: = base + j * 2
		pen.idx.append_array(PackedInt32Array([a0, a0 + 1, b0 + 1, a0, b0 + 1, b0]))
