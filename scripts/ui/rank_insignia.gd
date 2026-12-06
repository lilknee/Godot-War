class_name RankInsignia
extends RefCounted






















static var TOP: = Color(1.0, 0.93, 0.74)
static var BOT: = Color(0.78, 0.6, 0.31)
static var BRASS_TOP: = Color(0.93, 0.8, 0.58)
static var BRASS_BOT: = Color(0.64, 0.45, 0.24)

static var EDGE: = Color(0.06, 0.045, 0.02, 0.82)
static var SHADOW: = Color(0.0, 0.0, 0.0, 0.34)
static var SHEEN: = Color(1.0, 0.99, 0.94, 0.55)


const CHEVRONS: = [0, 1, 2, 3, 3]
const ROCKER: = [false, true, false, false, true]





static func draw(c: CanvasItem, at: Vector2, grade: int, faction: int, h: float, 
		alpha: = 1.0, air: = false) -> float:
	if alpha <= 0.01 or h < 3.0:
		return 0.0
	var g: = clampi(grade, 0, 4)
	var w: = 0.0
	if g > 0:
		match faction:
			Faction.Kind.RED:
				w = _board(c, at, g, h, alpha)
			Faction.Kind.REBELS:
				w = _beads(c, at, g, h, alpha)
			_:
				w = _chevrons(c, at, g, h, alpha)
	if air:
		_wings(c, at + Vector2(0.0, h * (0.62 if g > 0 else 0.0)), h, alpha)
		w = maxf(w, h * 1.5)
	return w



static func width(grade: int, faction: int, h: float, air: = false) -> float:
	var g: = clampi(grade, 0, 4)
	var w: = 0.0
	if g > 0:
		match faction:
			Faction.Kind.RED:
				w = h * 0.46
			Faction.Kind.REBELS:
				w = h * 1.02 if g < 4 else h * 0.84
			_:
				w = h * 1.02
	return maxf(w, h * 1.5) if air else w


static func _metal(faction: int, k: float, a: float) -> Color:
	var t: = BRASS_TOP if faction == Faction.Kind.REBELS else TOP
	var b: = BRASS_BOT if faction == Faction.Kind.REBELS else BOT
	var col: = t.lerp(b, clampf(k, 0.0, 1.0))
	col.a = a
	return col


static func _a(col: Color, a: float) -> Color:
	return Color(col.r, col.g, col.b, col.a * a)



static func _strip(c: CanvasItem, pts: PackedVector2Array, cols: PackedColorArray, 
		t: float, a: float) -> void :
	var sh: = PackedVector2Array()
	for p in pts:
		sh.append(p + Vector2(0.0, maxf(1.0, t * 0.45)))
	c.draw_polyline(sh, _a(SHADOW, a), t + 1.4, true)
	c.draw_polyline(pts, _a(EDGE, a), t + 1.5, true)
	c.draw_polyline_colors(pts, cols, t, true)
	var hi: = PackedVector2Array()
	for p in pts:
		hi.append(p + Vector2(0.0, - t * 0.28))
	c.draw_polyline(hi, _a(SHEEN, a * 0.8), maxf(0.7, t * 0.22), true)


static func _chevrons(c: CanvasItem, at: Vector2, g: int, h: float, a: float) -> float:
	var n: int = CHEVRONS[g]
	var rocker: bool = ROCKER[g]
	var w: = h * 1.02
	var t: = maxf(1.3, h * 0.15)
	var drop: = h * 0.3
	var sp: = h * 0.24
	var total: = drop + float(n - 1) * sp + (sp * 1.05 if rocker else 0.0)
	var top: = at.y - total * 0.5
	for i in n:
		var y: = top + float(i) * sp
		var pts: = PackedVector2Array([Vector2(at.x - w * 0.5, y + drop), 
			Vector2(at.x, y), Vector2(at.x + w * 0.5, y + drop)])
		var cols: = PackedColorArray([_metal(Faction.Kind.BLUE, 0.85, a), 
			_metal(Faction.Kind.BLUE, 0.0, a), _metal(Faction.Kind.BLUE, 0.85, a)])
		_strip(c, pts, cols, t, a)
	if rocker:
		var y0: = top + float(maxi(n - 1, 0)) * sp + drop + sp * 0.62
		var pts: = PackedVector2Array()
		var cols: = PackedColorArray()
		for k in 9:
			var u: = float(k) / 8.0
			var x: = lerpf(-0.5, 0.5, u)
			pts.append(Vector2(at.x + x * w, y0 + (0.25 - x * x) * h * 0.42))
			cols.append(_metal(Faction.Kind.BLUE, 0.3 + (0.25 - x * x) * 2.0, a))
		_strip(c, pts, cols, t, a)
	return w


static func _board(c: CanvasItem, at: Vector2, g: int, h: float, a: float) -> float:
	var w: = h * 0.46
	var r: = Rect2(at - Vector2(w * 0.5, h * 0.5), Vector2(w, h))

	c.draw_rect(Rect2(r.position + Vector2(0.0, 1.0), r.size), _a(SHADOW, a), true)
	c.draw_rect(r, Color(0.07, 0.08, 0.06, 0.62 * a), true)
	c.draw_rect(r, _metal(Faction.Kind.RED, 0.45, 0.9 * a), false, 1.0, true)
	c.draw_circle(Vector2(at.x, r.position.y + h * 0.16), maxf(0.9, h * 0.07), 
		_metal(Faction.Kind.RED, 0.2, a), true, -1.0, true)
	var stripes: Array = []
	match g:
		1:
			stripes = [[0.62, 0.09]]
		2:
			stripes = [[0.56, 0.09], [0.72, 0.09]]
		3:
			stripes = [[0.48, 0.09], [0.63, 0.09], [0.78, 0.09]]
		_:
			stripes = [[0.6, 0.24]]
	for s in stripes:
		var y: float = r.position.y + h * float(s[0])
		var th: float = maxf(1.2, h * float(s[1]))
		var q: = PackedVector2Array([Vector2(r.position.x + 0.8, y), 
			Vector2(r.end.x - 0.8, y), Vector2(r.end.x - 0.8, y + th), 
			Vector2(r.position.x + 0.8, y + th)])
		var cols: = PackedColorArray([_metal(Faction.Kind.RED, 0.0, a), 
			_metal(Faction.Kind.RED, 0.0, a), _metal(Faction.Kind.RED, 0.9, a), 
			_metal(Faction.Kind.RED, 0.9, a)])
		c.draw_polygon(q, cols)
		c.draw_line(q[0], q[1], _a(SHEEN, a * 0.7), 0.7, true)
	return w


static func _beads(c: CanvasItem, at: Vector2, g: int, h: float, a: float) -> float:
	var f: = Faction.Kind.REBELS
	if g >= 4:
		var rr: = h * 0.36
		c.draw_arc(at + Vector2(0.0, 1.0), rr, 0.0, TAU, 32, _a(SHADOW, a), h * 0.13 + 1.4, true)
		c.draw_arc(at, rr, 0.0, TAU, 32, _a(EDGE, a), h * 0.13 + 1.5, true)
		c.draw_arc(at, rr, 0.0, TAU, 32, _metal(f, 0.45, a), h * 0.13, true)
		c.draw_arc(at, rr, PI * 1.1, PI * 1.9, 12, _a(SHEEN, a * 0.8), 0.8, true)
		_bead(c, at, h * 0.12, a)
		return h * 0.84
	var r: = maxf(1.2, h * 0.15)
	var sp: = h * 0.4
	for i in g:
		var x: = (float(i) - float(g - 1) * 0.5) * sp
		_bead(c, at + Vector2(x, 0.0), r, a)
	return float(g - 1) * sp + r * 2.0


static func _bead(c: CanvasItem, p: Vector2, r: float, a: float) -> void :
	var f: = Faction.Kind.REBELS
	c.draw_circle(p + Vector2(0.0, 1.0), r + 0.9, _a(SHADOW, a), true, -1.0, true)
	c.draw_circle(p, r + 0.75, _a(EDGE, a), true, -1.0, true)
	c.draw_circle(p, r, _metal(f, 0.75, a), true, -1.0, true)
	c.draw_circle(p + Vector2( - r * 0.22, - r * 0.25), r * 0.55, _metal(f, 0.0, a * 0.95), 
		true, -1.0, true)



static func _wings(c: CanvasItem, at: Vector2, h: float, a: float) -> void :
	var col: = _metal(Faction.Kind.BLUE, 0.35, a)
	for s in [-1.0, 1.0]:
		var pts: = PackedVector2Array([at + Vector2(s * h * 0.12, 0.0), 
			at + Vector2(s * h * 0.45, - h * 0.05), at + Vector2(s * h * 0.75, - h * 0.16)])
		c.draw_polyline(pts, _a(EDGE, a), 2.2, true)
		c.draw_polyline(pts, col, 1.1, true)
	c.draw_circle(at, maxf(1.0, h * 0.07), col, true, -1.0, true)
