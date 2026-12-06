class_name CoachArrow
extends Control





























const LOOK: = preload("res://scripts/ui/hud_look.gd")

static var on: bool = not UserArgs.args.has("--nocoacharrow")

static var log_on: bool = UserArgs.args.has("--log") or UserArgs.args.has("--coacharrowlog")


const PEN: = 4.4
static var SHADOW: = Color(0.0, 0.0, 0.0, 0.52)
const SHADOW_OFF: = Vector2(0.8, 1.6)
const SHADOW_GROW: = 3.4

const SHADOW_SOFT: = 2.4

const TAIL_GAP: = 5.0
const HEAD_GAP: = 9.0

const TAIL_INSET: = 24.0

const MIN_LEN: = 56.0

const DRAW_MIN: = 0.42
const DRAW_MAX: = 0.78
const DRAW_BASE: = 0.3
const DRAW_PER_PX: = 1.0 / 1900.0

const HEAD_WAIT: = 0.035
const HEAD_T: = 0.15

const HOLD_MIN: = 0.7
const HOLD_MAX: = 2.6

const LEAVE: = 0.36

const LATE: = 2.5

const FORGET: = 0.6


const STILL_PX: = 2.5
const STILL_T: = 0.3

const TOGETHER: = 0.25






const HOOK_SLANT: = 78.0
const HOOK_IN: = 14.0

const FOLLOW: = 0.06


enum {TOP, BOTTOM, LEFT, RIGHT}


var coach: Node = null

var _t: = 0.0


var _lit: = {}

var _arrows: Array = []

var _shown_n: = 0

var draws: = 0


var _pts: = PackedVector2Array()
var _cols: = PackedColorArray()
var _idx: = PackedInt32Array()


func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE




func _process(delta: float) -> void :
	_t += delta
	if coach == null or not is_instance_valid(coach):
		return
	var items: Array = coach.get("items")
	var ending: = bool(coach.get("end_up"))

	var order: Array = []
	var by: = {}
	for it: Dictionary in items:

		if String(it.get("t", "")) == "ghost":
			continue
		var g: = String(it.get("g", ""))
		if g == "":
			continue
		if not by.has(g):
			by[g] = []
			order.append(g)
		(by[g] as Array).append(it)
	for g in order:
		var e: Dictionary = _lit.get(g, {})
		if e.is_empty() or _t - float(e.last) > FORGET:
			_lit[g] = {"since": _t, "last": _t, "done": false, "c": Vector2.INF, "still": _t}
		else:
			e.last = _t
	for g in _lit.keys():
		if _t - float(_lit[g].last) > FORGET:
			_lit.erase(g)
	var plate: Rect2 = coach.caption_rect() if not ending else Rect2()

	if plate.size.x > 1.0:
		for g in order:
			var e: Dictionary = _lit[g]
			if bool(e.done):
				continue
			if _t - float(e.since) > LATE:
				e.done = true
				if log_on:
					print("[coacharrow] none for %s: %s" % [g, "never still on the screen" if e.c != Vector2.INF
						else "nothing of it on the screen to point at"])
				continue
			var tgt: = _target(by[g], plate)
			if tgt.is_empty():
				e.c = Vector2.INF
				continue
			var c: Vector2 = tgt.c
			if e.c == Vector2.INF or (e.c as Vector2).distance_to(c) > STILL_PX:
				e.still = _t
			e.c = c
			if _t - float(e.still) < STILL_T:
				continue
			if _inside_current(tgt.r):
				e.done = true
				continue
			_begin(g, tgt, plate)
			for g2 in order:
				if absf(float(_lit[g2].since) - float(e.since)) <= TOGETHER:
					_lit[g2].done = true
			break

	var k: = 1.0 - exp( - delta / FOLLOW)
	var newest: Dictionary = _arrows.back() if not _arrows.is_empty() else {}
	for a: Dictionary in _arrows:
		var lit: bool = by.has(a.g)
		if lit and plate.size.x > 1.0 and float(a.leave) < 0.0:
			var tgt: = _target(by[a.g], plate)
			if tgt.is_empty():

				lit = false
			else:
				a.r = tgt.r
				var s: = _tail(plate, int(a.side), float(a.u))
				var h: = _hook_head(tgt.r, int(a.side), s) if bool(a.get("hook", false)) else _head(tgt.r, s)
				a.s = _follow(a.s, s, k)
				a.h = _follow(a.h, h, k)
		if float(a.leave) >= 0.0:
			continue
		var drawn: float = float(a.born) + float(a.dur) + HEAD_WAIT + HEAD_T
		var held: = _t - drawn
		if ending or not is_same(a, newest):
			a.leave = _t
		elif held >= HOLD_MAX:
			a.leave = _t
		elif held >= HOLD_MIN and ( not lit or plate.size.x <= 1.0):
			a.leave = _t
	var keep: Array = []
	for a: Dictionary in _arrows:
		if float(a.leave) < 0.0 or _t - float(a.leave) < LEAVE:
			keep.append(a)
	_arrows = keep

	var dirty: = _arrows.size() != _shown_n
	for a: Dictionary in _arrows:
		var sig: = Rect2(a.s, a.h)
		if _t - float(a.born) < float(a.dur) + HEAD_WAIT + HEAD_T + 0.05 or float(a.leave) >= 0.0 or a.get("sig") != sig:
			dirty = true
		a.sig = sig
	_shown_n = _arrows.size()
	if dirty:
		queue_redraw()



static func _follow(from: Vector2, to: Vector2, k: float) -> Vector2:
	var p: = from.lerp(to, k)
	return to if p.distance_squared_to(to) < 0.0025 else p



func _inside_current(r: Rect2) -> bool:
	if _arrows.is_empty():
		return false
	var a: Dictionary = _arrows.back()
	return float(a.leave) < 0.0 and (a.r as Rect2).grow(12.0).encloses(r)



func _begin(g: String, tgt: Dictionary, plate: Rect2) -> void :
	var r: Rect2 = tgt.r
	var c: Vector2 = tgt.c
	var side: = RIGHT if c.x >= plate.get_center().x else LEFT
	var u: = 0.5
	if r.end.y < plate.position.y - 24.0 or r.position.y > plate.end.y + 24.0:
		side = TOP if r.end.y < plate.position.y - 24.0 else BOTTOM

		var x: float = coach.said_x()
		if x < 0.0:
			x = c.x - plate.position.x
		var inset: = minf(TAIL_INSET, plate.size.x * 0.3)
		u = clampf(x, inset, plate.size.x - inset) / maxf(plate.size.x, 1.0)
	var s: = _tail(plate, side, u)
	var h: = _head(r, s)
	var reach: = s.distance_to(h)
	if reach < MIN_LEN and (side == LEFT or side == RIGHT):

		side = TOP
		var inset: = minf(TAIL_INSET, plate.size.x * 0.3)
		u = (inset if c.x < plate.get_center().x else plate.size.x - inset) / maxf(plate.size.x, 1.0)
		s = _tail(plate, side, u)
		h = _head(r, s)
		reach = s.distance_to(h)
	var hook: = false
	if reach < MIN_LEN and (side == TOP or side == BOTTOM) and bool(tgt.get("hook", false)):

		var inset: = minf(TAIL_INSET, plate.size.x * 0.3)
		var way: = 1.0 if plate.get_center().x >= c.x else -1.0
		var sx: = clampf(c.x + way * HOOK_SLANT, plate.position.x + inset, plate.end.x - inset)
		u = (sx - plate.position.x) / maxf(plate.size.x, 1.0)
		s = _tail(plate, side, u)
		h = _hook_head(r, side, s)
		reach = s.distance_to(h)
		hook = true
	if reach < MIN_LEN or r.grow(HEAD_GAP).has_point(s):
		if log_on:
			print("[coacharrow] none for %s: the thing is %.0f px from the words" % [g, reach])
		return
	if log_on:
		print("[coacharrow] %s -> %s, %.0f px from the %s edge%s, drawn in %.2f s" % [g, str(r.get_center().round()), reach, 
			["top", "bottom", "left", "right"][side], " (on a slant: it stands right by the words)" if hook else "", 
			clampf(DRAW_BASE + reach * DRAW_PER_PX, DRAW_MIN, DRAW_MAX)])
	var dealt: = absi(hash(g + str(Engine.get_process_frames())))
	_arrows.append({"g": g, "born": _t, "seed": dealt, "side": side, "u": u, "s": s, "h": h, "r": r, 
		"dur": clampf(DRAW_BASE + reach * DRAW_PER_PX, DRAW_MIN, DRAW_MAX), "leave": -1.0, 
		"bow": 1.0 if dealt % 2 == 0 else -1.0, "first": (dealt >> 3) % 2, "hook": hook})




static func _hook_head(r: Rect2, side: int, s: Vector2) -> Vector2:
	var g: = r.grow(HEAD_GAP)
	var c: = g.get_center()
	var x: = c.x + signf(s.x - c.x) * minf(g.size.x * 0.25, HOOK_IN)

	return Vector2(x, g.position.y if side == BOTTOM else g.end.y)



static func _tail(plate: Rect2, side: int, u: float) -> Vector2:
	match side:
		TOP:
			return Vector2(plate.position.x + plate.size.x * u, plate.position.y - TAIL_GAP)
		BOTTOM:
			return Vector2(plate.position.x + plate.size.x * u, plate.end.y + TAIL_GAP)
		LEFT:
			return Vector2(plate.position.x - TAIL_GAP, plate.position.y + plate.size.y * u)
	return Vector2(plate.end.x + TAIL_GAP, plate.position.y + plate.size.y * u)


static func _out(side: int) -> Vector2:
	match side:
		TOP:
			return Vector2.UP
		BOTTOM:
			return Vector2.DOWN
		LEFT:
			return Vector2.LEFT
	return Vector2.RIGHT



static func _head(r: Rect2, toward: Vector2) -> Vector2:
	var g: = r.grow(HEAD_GAP)
	var c: = g.get_center()
	var d: = toward - c
	if d.length() < 0.001:
		return c
	var hx: = g.size.x * 0.5
	var hy: = g.size.y * 0.5
	var t: = INF
	if absf(d.x) > 0.0001:
		t = minf(t, hx / absf(d.x))
	if absf(d.y) > 0.0001:
		t = minf(t, hy / absf(d.y))
	return c + d * minf(t, 1.0)






func _target(marks: Array, plate: Rect2) -> Dictionary:
	var rects: Array = []
	var dots: = PackedVector2Array()
	var hook: = false
	for it: Dictionary in marks:
		if bool(it.get("hook", false)):
			hook = true
		match String(it.get("t", "")):
			"frame":
				var fr: Rect2 = it.get("r", Rect2())
				if fr.size.x > 1.0:
					rects.append(coach.frame_of(fr))
			"ring", "ghostring":
				var rr: = _ring_rect(it.get("at", Vector3.INF), float(it.get("r", 2.0)))
				if rr.size.x > 0.0:
					rects.append(rr)
			"pin":
				var pr: = _pin_rect(it.get("at", Vector3.INF), String(it.get("word", "")))
				if pr.size.x > 0.0:
					rects.append(pr)
			"dot":
				var s: Vector2 = coach.screen_of(it.get("at", Vector3.INF))
				if s != Vector2.INF:
					dots.append(s)
			"line3":
				var a: Vector2 = coach.screen_of(it.get("a", Vector3.INF))
				var b: Vector2 = coach.screen_of(it.get("b", Vector3.INF))
				if a != Vector2.INF and b != Vector2.INF:
					rects.append(Rect2(a, Vector2.ZERO).expand(b).grow(4.0))
	if not dots.is_empty():

		var near: = 0
		for i in dots.size():
			if dots[i].distance_squared_to(plate.get_center()) < dots[near].distance_squared_to(plate.get_center()):
				near = i
		var bunch: = Rect2(dots[near], Vector2.ZERO)
		for p in dots:
			if p.distance_to(dots[near]) < 70.0:
				bunch = bunch.expand(p)
		rects.append(bunch.grow(8.0))
	if rects.is_empty():
		return {}
	var r: Rect2 = rects[0]
	for i in range(1, rects.size()):
		r = r.merge(rects[i])
	var view: = get_viewport_rect().grow(-6.0)
	var c: = r.get_center()
	if not view.has_point(c) or r.intersects(plate.grow(4.0)):
		return {}
	return {"r": r.intersection(view), "c": c, "hook": hook}



func _ring_rect(at: Vector3, rad: float) -> Rect2:
	if at == Vector3.INF:
		return Rect2()
	var out: = Rect2()
	var any: = false
	for d: Vector3 in [Vector3(rad, 0.12, 0.0), Vector3( - rad, 0.12, 0.0), Vector3(0.0, 0.12, rad), Vector3(0.0, 0.12, - rad)]:
		var s: Vector2 = coach.screen_of(at + d)
		if s == Vector2.INF:
			return Rect2()
		out = out.expand(s) if any else Rect2(s, Vector2.ZERO)
		any = true
	return out.grow(2.0)



func _pin_rect(at: Vector3, word: String) -> Rect2:
	if at == Vector3.INF:
		return Rect2()
	var s: Vector2 = coach.screen_of(at + Vector3.UP * 0.1)
	if s == Vector2.INF:
		return Rect2()
	var r: = Rect2(s + Vector2(-6.0, -52.0), Vector2(12.0, 56.0))
	if word != "":
		Dossier.type()
		var w: = Dossier.width(Dossier.caps_font, word, 9) + 18.0
		r = r.merge(Rect2(s + Vector2( - w * 0.5, -48.0 - 30.0), Vector2(w, 20.0)))
	return r





static func _reach(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	return k * k * k * (10.0 + k * (-15.0 + 6.0 * k))


static func _smooth(a: float, b: float, x: float) -> float:
	var k: = clampf((x - a) / (b - a), 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)



static func _wander(x: float, dealt: int) -> float:
	var i: = floori(x)
	var f: = x - float(i)
	f = f * f * (3.0 - 2.0 * f)
	return lerpf(_rnd(i, dealt), _rnd(i + 1, dealt), f)


static func _rnd(i: int, dealt: int) -> float:
	var h: = ((i * 374761393) ^ (dealt * 668265263)) & 2147483647
	h = ((h ^ (h >> 13)) * 1274126177) & 2147483647
	h = h ^ (h >> 16)
	return float(h & 65535) / 32767.5 - 1.0




func _shaft(a: Dictionary, s: Vector2, h: Vector2) -> Dictionary:
	var chord: = h - s
	var d: = chord.length()
	var dir: = chord / maxf(d, 0.001)
	var out: = _out(int(a.side))

	if int(a.side) == TOP or int(a.side) == BOTTOM:
		out = (out + Vector2(signf(dir.x) * 0.28, 0.0)).normalized()

	var n: = Vector2( - dir.y, dir.x)
	var lean: = out.dot(n)
	var bow: = signf(lean) if absf(lean) > 0.12 else float(a.bow)
	n *= bow

	var view: = get_viewport_rect().grow(-4.0)
	var p1: = s
	var p2: = h
	for b: Vector2 in [n, - n, Vector2.ZERO]:
		p1 = s + out * clampf(d * 0.42, 24.0, 200.0) + b * (d * 0.05)
		p2 = h - dir * clampf(d * 0.3, 16.0, 140.0) + b * (d * 0.13)
		var inside: = true
		for i in 9:
			if not view.has_point(_bez(s, p1, p2, h, float(i) / 8.0)):
				inside = false
				break
		if inside:
			break
	var count: = clampi(int(d / 9.0), 16, 90)
	var raw: = PackedVector2Array()
	raw.resize(count + 1)
	for i in count + 1:
		raw[i] = _bez(s, p1, p2, h, float(i) / float(count))

	var amp: = clampf(d * 0.0055, 0.8, 2.4)
	var dealt: = int(a.seed)
	var along: = 0.0
	var pts: = PackedVector2Array()
	pts.resize(count + 1)
	for i in count + 1:
		if i > 0:
			along += raw[i].distance_to(raw[i - 1])
		var tng: = (raw[mini(i + 1, count)] - raw[maxi(i - 1, 0)]).normalized()
		var u: = float(i) / float(count)
		var env: = _smooth(0.0, 0.12, u) * (1.0 - _smooth(0.86, 1.0, u))
		var wob: = 0.7 * _wander(along / 120.0, dealt) + 0.3 * _wander(along / 40.0, dealt + 11)
		pts[i] = raw[i] + Vector2( - tng.y, tng.x) * (wob * amp * env)
	var ls: = PackedFloat32Array()
	ls.resize(count + 1)
	var total: = 0.0
	for i in count + 1:
		if i > 0:
			total += pts[i].distance_to(pts[i - 1])
		ls[i] = total

	var ws: = PackedFloat32Array()
	ws.resize(count + 1)
	for i in count + 1:
		var u: = ls[i] / maxf(total, 0.001)
		var press: = (0.3 + 0.7 * _smooth(0.0, 0.09, u)) * (1.0 - 0.14 * _smooth(0.78, 1.0, u))
		ws[i] = PEN * press * (1.0 + 0.07 * _wander(ls[i] / 60.0, dealt + 23))
	var fwd: = (pts[count] - pts[maxi(count - 3, 0)]).normalized()
	return {"p": pts, "l": ls, "w": ws, "len": total, "legs": _barbs(a, pts[count], fwd)}


static func _bez(a: Vector2, b: Vector2, c: Vector2, d: Vector2, t: float) -> Vector2:
	var m: = 1.0 - t
	return a * (m * m * m) + b * (3.0 * m * m * t) + c * (3.0 * m * t * t) + d * (t * t * t)




func _barbs(a: Dictionary, tip: Vector2, fwd: Vector2) -> Array:
	var dealt: = int(a.seed)
	var back: = - fwd
	var span: = PEN * 4.4
	var t1: = deg_to_rad(27.0 + 3.0 * _rnd(1, dealt))
	var t2: = deg_to_rad(31.0 + 3.0 * _rnd(2, dealt))
	var l1: = span * (1.0 + 0.08 * _rnd(3, dealt))
	var l2: = span * (1.0 + 0.08 * _rnd(4, dealt))
	var apex: = tip + fwd * 1.0
	var e1: = apex + back.rotated(t1) * l1
	var e2: = apex + back.rotated( - t2) * l2
	if int(a.first) == 1:
		var sw: = e1
		e1 = e2
		e2 = sw
	var out: Array = []

	for leg in 2:
		var p0: = e1 if leg == 0 else apex
		var p1: = apex if leg == 0 else e2
		var mid: = (p0 + p1) * 0.5
		var nn: = (p1 - p0).orthogonal().normalized() * ((p1 - p0).length() * 0.07) * (1.0 if leg == 0 else -1.0)
		var p: = PackedVector2Array()
		var w: = PackedFloat32Array()
		for i in 7:
			var t: = float(i) / 6.0
			var m: = 1.0 - t
			p.append(p0 * (m * m) + (mid + nn) * (2.0 * m * t) + p1 * (t * t))
			var at_point: = t if leg == 0 else 1.0 - t
			w.append(PEN * lerpf(0.42 if leg == 0 else 0.36, 0.92, _smooth(0.0, 1.0, at_point)))
		out.append([p, w])
	return out




func _draw() -> void :
	draws += 1
	if _arrows.is_empty():
		return
	_pts.clear()
	_cols.clear()
	_idx.clear()
	var px: = maxf(get_viewport().get_final_transform().get_scale().x, 0.01)
	var feather: = clampf(1.0 / px, 0.45, 1.25)
	var gold: Color = LOOK.GOLD

	var shapes: Array = []
	for a: Dictionary in _arrows:
		shapes.append(_shaft(a, a.s, a.h))
	for pass_n in 2:
		for i in _arrows.size():
			_arrow(_arrows[i], shapes[i], pass_n == 0, feather, gold)
	if not _idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _idx, _pts, _cols)



func _arrow(a: Dictionary, sh: Dictionary, shade: bool, feather: float, gold: Color) -> void :
	var age: = _t - float(a.born)
	var dur: = float(a.dur)
	var total: float = sh.len
	if total < 2.0:
		return
	var drawn: = _reach(age / dur) * total
	var l_from: = 0.0
	var fade: = 1.0
	if float(a.leave) >= 0.0:
		var k: = clampf((_t - float(a.leave)) / LEAVE, 0.0, 1.0)
		l_from = _smooth(0.0, 1.0, k) * total
		fade = 1.0 - _smooth(0.8, 1.0, k)
	var col: = Color(SHADOW, SHADOW.a * fade) if shade else Color(gold, fade)
	var off: = SHADOW_OFF if shade else Vector2.ZERO
	var grow: = SHADOW_GROW if shade else 0.0
	var f: = feather * (SHADOW_SOFT if shade else 1.0)
	if drawn > l_from + 0.5:
		_stroke(sh.p, sh.l, sh.w, l_from, drawn, col, f, off, grow)

	var hk: = (age - dur - HEAD_WAIT) / HEAD_T
	if hk <= 0.0:
		return
	var legs: Array = sh.legs
	var head_fade: = fade
	if float(a.leave) >= 0.0:
		var k: = clampf((_t - float(a.leave)) / LEAVE, 0.0, 1.0)
		head_fade = 1.0 - _smooth(0.7, 1.0, k)
	var hcol: = Color(col, (SHADOW.a if shade else 1.0) * head_fade)

	var p: = 1.0 - pow(1.0 - clampf(hk, 0.0, 1.0), 2.2)
	for leg in 2:
		var k: = clampf(p * 2.0 - float(leg), 0.0, 1.0)
		if k <= 0.0:
			break
		var lp: PackedVector2Array = legs[leg][0]
		var lw: PackedFloat32Array = legs[leg][1]
		var ll: = PackedFloat32Array()
		ll.resize(lp.size())
		var run: = 0.0
		for i in lp.size():
			if i > 0:
				run += lp[i].distance_to(lp[i - 1])
			ll[i] = run
		_stroke(lp, ll, lw, 0.0, k * run, hcol, f, off, grow)




func _stroke(pts: PackedVector2Array, ls: PackedFloat32Array, ws: PackedFloat32Array, l0: float, l1: float, col: Color, 
		feather: float, off: Vector2, grow: float) -> void :
	var n: = pts.size()
	if n < 2 or l1 <= l0:
		return

	var cp: = PackedVector2Array()
	var cw: = PackedFloat32Array()
	for i in n:
		var li: = ls[i]
		if li <= l0 and i + 1 < n and ls[i + 1] > l0:
			var k: = (l0 - li) / maxf(ls[i + 1] - li, 0.0001)
			cp.append(pts[i].lerp(pts[i + 1], k))
			cw.append(lerpf(ws[i], ws[i + 1], k))
		elif li > l0 and li < l1:
			cp.append(pts[i])
			cw.append(ws[i])
		if li < l1 and i + 1 < n and ls[i + 1] >= l1:
			var k: = (l1 - li) / maxf(ls[i + 1] - li, 0.0001)
			cp.append(pts[i].lerp(pts[i + 1], k))
			cw.append(lerpf(ws[i], ws[i + 1], k))
			break
	var m: = cp.size()
	if m < 2:
		return
	var clear: = Color(col, 0.0)
	var base: = _pts.size()
	for i in m:
		var t: = (cp[mini(i + 1, m - 1)] - cp[maxi(i - 1, 0)])
		t = t.normalized() if t.length() > 0.0001 else Vector2.RIGHT
		var nn: = Vector2( - t.y, t.x)
		var half: = cw[i] * 0.5 + grow * 0.5
		var c: = cp[i] + off
		_pts.append(c + nn * (half + feather))
		_pts.append(c + nn * half)
		_pts.append(c - nn * half)
		_pts.append(c - nn * (half + feather))
		_cols.append(clear)
		_cols.append(col)
		_cols.append(col)
		_cols.append(clear)
	for i in m - 1:
		var o: = base + i * 4
		var q: = o + 4
		for s in 3:
			_idx.append(o + s)
			_idx.append(o + s + 1)
			_idx.append(q + s)
			_idx.append(o + s + 1)
			_idx.append(q + s + 1)
			_idx.append(q + s)

	for end in 2:
		var i: = 0 if end == 0 else m - 1
		var j: = 1 if end == 0 else m - 2
		var dir: = (cp[i] - cp[j]).normalized()
		_cap(cp[i] + off, dir, cw[i] * 0.5 + grow * 0.5, feather, col)



func _cap(c: Vector2, dir: Vector2, r: float, feather: float, col: Color) -> void :
	var clear: = Color(col, 0.0)
	var o: = _pts.size()
	_pts.append(c)
	_cols.append(col)
	var steps: = 6
	for i in steps + 1:
		var ang: = - PI * 0.5 + PI * float(i) / float(steps)
		var v: = dir.rotated(ang)
		_pts.append(c + v * r)
		_cols.append(col)
		_pts.append(c + v * (r + feather))
		_cols.append(clear)
	for i in steps:
		var a: = o + 1 + i * 2
		var b: = a + 2
		_idx.append(o)
		_idx.append(a)
		_idx.append(b)
		_idx.append(a)
		_idx.append(a + 1)
		_idx.append(b)
		_idx.append(b)
		_idx.append(a + 1)
		_idx.append(b + 1)



func up() -> Array:
	var out: Array = []
	for a: Dictionary in _arrows:
		out.append({"g": a.g, "s": a.s, "h": a.h, "leaving": float(a.leave) >= 0.0, "age": _t - float(a.born)})
	return out
