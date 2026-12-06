extends RefCounted




















static var GOLD_TOP: = Color(1.0, 0.93, 0.74)
static var GOLD_BOT: = Color(0.78, 0.6, 0.31)
static var SILVER_TOP: = Color(0.97, 0.975, 0.98)
static var SILVER_BOT: = Color(0.6, 0.63, 0.68)
static var BRASS_TOP: = Color(0.93, 0.8, 0.58)
static var BRASS_BOT: = Color(0.64, 0.45, 0.24)
static var EDGE: = Color(0.06, 0.045, 0.02, 0.82)
static var SHADOW: = Color(0.0, 0.0, 0.0, 0.34)
static var SHEEN: = Color(1.0, 0.99, 0.94, 0.55)
static var CLOTH: = Color(0.2, 0.24, 0.16)
const NAMES: = ["MAJ", "LT COL", "COL", "BRIG", "GEN"]




static func draw(c: CanvasItem, at: Vector2, grade: int, faction: int, h: float, alpha: = 1.0) -> float:
	if alpha <= 0.01 or h < 3.0:
		return 0.0
	var g: = clampi(grade, 0, 4)
	match faction:
		Faction.Kind.RED:
			return _board(c, at, g, h, alpha)
		Faction.Kind.REBELS:
			return _bars(c, at, g, h, alpha)
	match g:
		0:
			return _leaf(c, at, h, alpha, false)
		1:
			return _leaf(c, at, h, alpha, true)
		2:
			return _eagle(c, at, h, alpha)
		3:
			_star(c, at, h * 0.48, alpha, true)
			return h * 0.96
	var sp: = h * 0.62
	_star(c, at + Vector2( - sp * 0.5, 0.0), h * 0.4, alpha, true)
	_star(c, at + Vector2(sp * 0.5, 0.0), h * 0.4, alpha, true)
	return sp + h * 0.8


static func _metal(silver: bool, k: float, a: float) -> Color:
	var col: = (SILVER_TOP.lerp(SILVER_BOT, clampf(k, 0.0, 1.0))) if silver\
	else (GOLD_TOP.lerp(GOLD_BOT, clampf(k, 0.0, 1.0)))
	col.a = a
	return col


static func _a(col: Color, a: float) -> Color:
	return Color(col.r, col.g, col.b, col.a * a)




static func _piece(c: CanvasItem, pts: PackedVector2Array, silver: bool, a: float) -> void :
	if pts.size() < 3:
		return
	var top: = INF
	var bot: = - INF
	for p in pts:
		top = minf(top, p.y)
		bot = maxf(bot, p.y)
	var sh: = PackedVector2Array()
	for p in pts:
		sh.append(p + Vector2(0.0, 1.0))
	c.draw_colored_polygon(sh, _a(SHADOW, a))
	var cols: = PackedColorArray()
	for p in pts:
		cols.append(_metal(silver, (p.y - top) / maxf(bot - top, 0.001) * 0.9, a))
	c.draw_polygon(pts, cols)
	var ring: = pts.duplicate()
	ring.append(pts[0])
	c.draw_polyline(ring, _a(EDGE, a * 0.85), 0.9, true)

	for i in pts.size():
		var p: = pts[i]
		var q: = pts[(i + 1) % pts.size()]
		if absf(q.x - p.x) > absf(q.y - p.y) * 1.2 and (p.y + q.y) * 0.5 < (top + bot) * 0.5:
			c.draw_line(p + Vector2(0.0, 0.6), q + Vector2(0.0, 0.6), _a(SHEEN, a * 0.7), 0.7, true)



static func _leaf(c: CanvasItem, at: Vector2, h: float, a: float, silver: bool) -> float:
	var w: = h * 0.78
	var pts: = PackedVector2Array()
	var n: = 40
	for k in n:
		var t: = float(k) / float(n)

		var y: = lerpf(-0.5, 0.36, t)
		var env: = sin(clampf(t, 0.0, 1.0) * PI) * (0.82 - 0.25 * t)
		var lobe: = 0.78 + 0.22 * cos(t * PI * 7.0)
		pts.append(at + Vector2(env * lobe * w * 0.5, y * h))
	var left: = PackedVector2Array()
	for k in range(pts.size() - 1, 0, -1):
		var p: = pts[k]
		left.append(Vector2(at.x - (p.x - at.x), p.y))
	var shape: = pts.duplicate()
	shape.append(at + Vector2(h * 0.05, h * 0.36))
	shape.append(at + Vector2(h * 0.05, h * 0.5))
	shape.append(at + Vector2( - h * 0.05, h * 0.5))
	shape.append(at + Vector2( - h * 0.05, h * 0.36))
	shape.append_array(left)
	_piece(c, shape, silver, a)

	var rib: = _metal(silver, 1.0, a * 0.8)
	c.draw_line(at + Vector2(0.0, - h * 0.4), at + Vector2(0.0, h * 0.44), rib, maxf(0.7, h * 0.05), true)
	for k in 3:
		var y: = - h * 0.22 + float(k) * h * 0.17
		c.draw_line(at + Vector2(0.0, y + h * 0.06), at + Vector2(w * 0.24, y - h * 0.02), rib, 0.7, true)
		c.draw_line(at + Vector2(0.0, y + h * 0.06), at + Vector2( - w * 0.24, y - h * 0.02), rib, 0.7, true)
	return w



static func _eagle(c: CanvasItem, at: Vector2, h: float, a: float) -> float:
	var w: = h * 1.25
	var s: = h
	for side in [-1.0, 1.0]:
		var wing: = PackedVector2Array([
			at + Vector2(side * s * 0.08, - s * 0.12), 
			at + Vector2(side * s * 0.36, - s * 0.4), 
			at + Vector2(side * s * 0.62, - s * 0.36), 
			at + Vector2(side * s * 0.52, - s * 0.18), 
			at + Vector2(side * s * 0.58, - s * 0.1), 
			at + Vector2(side * s * 0.44, - s * 0.0), 
			at + Vector2(side * s * 0.46, s * 0.08), 
			at + Vector2(side * s * 0.1, s * 0.12)])
		if side < 0.0:
			wing.reverse()
		_piece(c, wing, true, a)
	var body: = PackedVector2Array([at + Vector2( - s * 0.11, - s * 0.16), at + Vector2(s * 0.11, - s * 0.16), 
		at + Vector2(s * 0.13, s * 0.22), at + Vector2(s * 0.2, s * 0.42), at + Vector2(0.0, s * 0.34), 
		at + Vector2( - s * 0.2, s * 0.42), at + Vector2( - s * 0.13, s * 0.22)])
	_piece(c, body, true, a)
	var head: = PackedVector2Array([at + Vector2( - s * 0.07, - s * 0.18), at + Vector2( - s * 0.02, - s * 0.36), 
		at + Vector2(s * 0.12, - s * 0.38), at + Vector2(s * 0.2, - s * 0.31), at + Vector2(s * 0.08, - s * 0.27), 
		at + Vector2(s * 0.08, - s * 0.18)])
	_piece(c, head, true, a)
	return w



static func _star(c: CanvasItem, m: Vector2, r: float, a: float, silver: bool) -> void :
	var pts: = PackedVector2Array()
	for k in 10:
		var ang: = - PI * 0.5 + float(k) * PI / 5.0
		var rr: = r if k % 2 == 0 else r * 0.42
		pts.append(m + Vector2(cos(ang), sin(ang)) * rr)
	_piece(c, pts, silver, a)




static func _board(c: CanvasItem, at: Vector2, g: int, h: float, a: float) -> float:
	var w: = h * 0.46
	var r: = Rect2(at - Vector2(w * 0.5, h * 0.5), Vector2(w, h))
	var top: = r.position.y
	var shape: = PackedVector2Array([Vector2(r.position.x, r.end.y), Vector2(r.position.x, top + w * 0.36), 
		Vector2(at.x, top), Vector2(r.end.x, top + w * 0.36), Vector2(r.end.x, r.end.y)])
	var sh: = PackedVector2Array()
	for p in shape:
		sh.append(p + Vector2(0.0, 1.0))
	c.draw_colored_polygon(sh, _a(SHADOW, a))
	var general: = g >= 3
	if general:

		c.draw_colored_polygon(shape, _metal(false, 0.75, a))
		var y: = top + w * 0.45
		var step: = maxf(2.2, h * 0.09)
		while y < r.end.y - 1.0:
			var zz: = PackedVector2Array()
			var k: = 0
			var x: = r.position.x + 1.0
			while x <= r.end.x - 1.0:
				zz.append(Vector2(x, y + (step * 0.35 if k % 2 == 0 else 0.0)))
				x += step * 0.5
				k += 1
			if zz.size() >= 2:
				c.draw_polyline(zz, _metal(false, 0.25, a * 0.55), 0.7, true)
			y += step
	else:
		c.draw_colored_polygon(shape, Color(CLOTH.r, CLOTH.g, CLOTH.b, 0.92 * a))

		for sx in [-0.22, 0.22]:
			c.draw_line(Vector2(at.x + w * sx, top + w * 0.42), Vector2(at.x + w * sx, r.end.y - 0.5), 
				_metal(false, 0.35, a * 0.95), maxf(0.9, w * 0.11), true)
	var ring: = shape.duplicate()
	ring.append(shape[0])
	c.draw_polyline(ring, _metal(false, 0.45, 0.9 * a), 1.0, true)
	c.draw_circle(Vector2(at.x, top + w * 0.42), maxf(0.9, h * 0.06), _metal(false, 0.2, a), true, -1.0, true)
	var stars: int = [1, 2, 3, 1, 2][g]
	var sr: = w * (0.3 if general else 0.27)
	var y0: = top + h * 0.48
	var dy: = h * 0.17
	for i in stars:
		var m: = Vector2(at.x, y0 + float(i) * dy)
		if not general and g == 1:
			m = Vector2(at.x, y0 + float(i) * dy * 1.3)
		_star(c, m, sr, a, not general)
	return w



static func _bars(c: CanvasItem, at: Vector2, g: int, h: float, a: float) -> float:
	var r: = h * 0.36
	c.draw_arc(at + Vector2(0.0, 1.0), r, 0.0, TAU, 32, _a(SHADOW, a), h * 0.11 + 1.4, true)
	c.draw_arc(at, r, 0.0, TAU, 32, _a(EDGE, a), h * 0.11 + 1.5, true)
	c.draw_arc(at, r, 0.0, TAU, 32, BRASS_TOP.lerp(BRASS_BOT, 0.45) * Color(1, 1, 1, a), h * 0.11, true)
	var n: = g + 1
	for i in n:
		var y: = at.y - float(n - 1) * h * 0.09 + float(i) * h * 0.18
		var q: = PackedVector2Array([Vector2(at.x - r * 0.7, y - h * 0.045), Vector2(at.x + r * 0.7, y - h * 0.045), 
			Vector2(at.x + r * 0.7, y + h * 0.045), Vector2(at.x - r * 0.7, y + h * 0.045)])
		c.draw_polygon(q, PackedColorArray([BRASS_TOP * Color(1, 1, 1, a), BRASS_TOP * Color(1, 1, 1, a), 
			BRASS_BOT * Color(1, 1, 1, a), BRASS_BOT * Color(1, 1, 1, a)]))
	return h * 0.84
