extends RefCounted



























static var SHADE: = Color(0.012, 0.015, 0.018, 0.74)
static var TICK: = Color(1.0, 1.0, 1.0, 0.18)
static var PAPER: = Color(0.96, 0.97, 0.96)

static var MAP_INK: = Color(0.11, 0.13, 0.14)
static var BLUE: = Color(0.36, 0.58, 0.88)
static var RED: = Color(0.92, 0.42, 0.34)

static var _paper_font: Font = null


static var _warmed: = false





static func warm() -> void :
	Dossier.warm()
	if _warmed:
		return
	_warmed = true
	var chars: = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:;/-+()×–%'"
	for px in [11, 13, 14, 24]:
		Dossier.num_font.get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	for px in [9, 10, 11]:
		Dossier.title_font.get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	Dossier.time_font.get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)



static func arrive(age: float) -> float:
	return 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)



static func rise(age: float) -> float:
	return roundf((1.0 - arrive(age)) * Dossier.RISE)



static func tick(c: CanvasItem, x: float, b: float, h: = 9.0) -> void :
	c.draw_line(Vector2(roundf(x) + 0.5, b - h + 1.0), Vector2(roundf(x) + 0.5, b + 1.0), TICK, 1.0)





static func figure(c: CanvasItem, x: float, b: float, fig: String, word: String, px: = 17, 
		ink: = Dossier.INK, right: = false, word_ink: = Dossier.MUTE) -> float:
	var nw: = Dossier.words(c, Dossier.num_font, Vector2(x, b), fig, px, ink, right)
	var lw: = Dossier.words(c, Dossier.caps_font, Vector2(x, b + 13.0), word, 9 if px >= 15 else 8, 
		word_ink, right)
	return maxf(nw, lw)



static func figure_w(fig: String, word: String, px: = 17) -> float:
	return maxf(Dossier.width(Dossier.num_font, fig, px), Dossier.width(Dossier.caps_font, word, 
		9 if px >= 15 else 8))




static func band(c: CanvasItem, r: Rect2, a: float, bar: = Color(0, 0, 0, 0), fade: = 60.0) -> void :
	var solid: = Color(SHADE, SHADE.a * a)
	var clear: = Color(SHADE, 0.0)
	c.draw_rect(r, solid)
	c.draw_polygon(PackedVector2Array([Vector2(r.end.x, r.position.y), Vector2(r.end.x + fade, 
		r.position.y), Vector2(r.end.x + fade, r.end.y), Vector2(r.end.x, r.end.y)]), 
		PackedColorArray([solid, clear, clear, solid]))
	if bar.a > 0.0:
		c.draw_rect(Rect2(r.position, Vector2(2.0, r.size.y)), Color(bar, bar.a * 0.95 * a))



static func sep(c: CanvasItem, x: float, b: float, a: = 1.0) -> void :
	c.draw_circle(Vector2(x, b - 3.5), 1.3, Color(Dossier.FAINT, a), true, -1.0, true)




static func ink(c: CanvasItem, at: Vector2, s: String, px: = 9, col: = MAP_INK, right: = false) -> float:
	if s == "":
		return 0.0
	Dossier.type()
	var f: = Dossier.caps_font
	var w: = Dossier.width(f, s, px)
	var p: = Vector2(at.x - w if right else at.x, at.y)
	c.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, Color(PAPER, 0.72))
	c.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)
	return w




static func tag(c: CanvasItem, at: Vector2, parts: Array, head_ink: = Dossier.INK, 
		bar: = Color(0, 0, 0, 0)) -> void :
	if parts.is_empty():
		return
	Dossier.type()
	var w: = 0.0
	for i in parts.size():
		w += Dossier.width(Dossier.caps_font, String(parts[i]), 9) + (12.0 if i > 0 else 0.0)
	var r: = Rect2(at.x, at.y, w + 22.0, 19.0)
	band(c, r, 1.0, bar, 40.0)
	var x: = at.x + 11.0
	var b: = at.y + 13.0
	for i in parts.size():
		if i > 0:
			sep(c, x + 5.0, b)
			x += 12.0
		x += Dossier.words(c, Dossier.caps_font, Vector2(x, b), String(parts[i]), 9, 
			head_ink if i == 0 else Dossier.DIM)





static func ring(c: CanvasItem, m: Vector2, r: float, frac: float, waiting: = false, s: = 1.0) -> float:
	var outer: = r + 3.5 * s
	c.draw_circle(m, outer, Color(0.016, 0.02, 0.025, 0.7), true, -1.0, true)
	var w: = 2.0 * maxf(s, 0.75)
	if waiting:
		c.draw_arc(m, r, 0.0, TAU, 40, Color(Dossier.WARN, 0.85), w, true)
		return outer
	c.draw_arc(m, r, 0.0, TAU, 40, Color(1.0, 1.0, 1.0, 0.16), w, true)
	var f: = clampf(frac, 0.0, 1.0)
	if f > 0.004:
		c.draw_arc(m, r, - PI * 0.5, - PI * 0.5 + TAU * f, maxi(int(ceil(48.0 * f)), 2), 
			Color(Dossier.INK, 0.96), w, true)
	return outer




static func ring_words(c: CanvasItem, m: Vector2, outer: float, word: String, clock: String, 
		word_ink: = Dossier.INK, clock_ink: = Dossier.MUTE) -> void :
	Dossier.type()

	var caps: = clock != "" and not clock.substr(0, 1).is_valid_int()
	var cf: Font = Dossier.caps_font if caps else Dossier.time_font
	var cpx: = 9 if caps else 10
	var w0: = Dossier.width(Dossier.caps_font, word, 9)
	var w1: = Dossier.width(cf, clock, cpx) if clock != "" else 0.0
	var tx: = m.x + outer + 7.0
	var end: = tx + w0 + (w1 + 8.0 if w1 > 0.0 else 0.0)
	band(c, Rect2(m.x, m.y - 8.5, end + 6.0 - m.x, 17.0), 0.78, Color(0, 0, 0, 0), 34.0)
	var b: = roundf(m.y + 3.5)
	Dossier.words(c, Dossier.caps_font, Vector2(tx, b), word, 9, word_ink)
	if w1 > 0.0:
		Dossier.words(c, cf, Vector2(tx + w0 + 8.0, b), clock, cpx, clock_ink)



static func clock(s: float) -> String:
	var t: = maxi(0, roundi(s))
	return "%d:%02d" % [t / 60, t % 60]






static func glyph(c: CanvasItem, name: StringName, m: Vector2, u: float, col: Color, w: = 1.4) -> void :
	match name:
		&"select":

			var o: = m + Vector2( - u * 0.42, - u * 0.86)
			var k: = u * 1.72
			var pts: = PackedVector2Array([o, o + Vector2(0.0, 0.8) * k, o + Vector2(0.21, 0.62) * k, 
				o + Vector2(0.36, 0.95) * k, o + Vector2(0.49, 0.89) * k, o + Vector2(0.34, 0.57) * k, 
				o + Vector2(0.6, 0.57) * k, o])
			c.draw_colored_polygon(pts, Color(col, col.a * 0.22))
			c.draw_polyline(pts, col, w, true)
		&"hold":

			var y: = m.y + u * 0.32
			c.draw_line(Vector2(m.x - u, y), Vector2(m.x + u, y), col, w + 0.4, true)
			for k in 4:
				var x: = m.x - u * 0.72 + u * 0.48 * float(k)
				c.draw_line(Vector2(x, y), Vector2(x, y - u * 0.62), col, w, true)
		&"attack":

			var d: = Vector2(1.0, -1.0).normalized()
			var n: = Vector2( - d.y, d.x)
			var a: = m - d * u * 1.05
			var tip: = m + d * u * 1.05
			var base: = tip - d * u * 0.78
			var shape: = PackedVector2Array([a + n * u * 0.22, base + n * u * 0.2, base + n * u * 0.56, tip, 
				base - n * u * 0.56, base - n * u * 0.2, a - n * u * 0.22])
			c.draw_colored_polygon(shape, Color(CampaignMap.PENCIL, 0.3 * col.a))
			var closed: = shape.duplicate()
			closed.append(shape[0])
			c.draw_polyline(closed, col, w, true)
		&"fob":


			var r: = Rect2(m + Vector2( - u, - u * 0.36), Vector2(u * 2.0, u * 1.16))
			c.draw_rect(r, Color(col, col.a * 0.16))
			c.draw_rect(r, col, false, w)
			c.draw_line(Vector2(r.position.x, r.end.y - u * 0.4), Vector2(r.end.x, r.end.y - u * 0.4), 
				col, w * 0.8, true)
			var pole: = Vector2(r.end.x - u * 0.5, r.position.y)
			c.draw_line(pole, pole + Vector2(0.0, - u * 0.62), col, 1.0, true)
			c.draw_colored_polygon(PackedVector2Array([pole + Vector2(0.0, - u * 0.62), 
				pole + Vector2( - u * 0.5, - u * 0.48), pole + Vector2(0.0, - u * 0.34)]), col)
		&"drone":
			UnitBadge._glyph(c, m, u * 0.92, 6, false, col)
		&"strike":

			c.draw_arc(m, u * 0.7, 0.0, TAU, 28, col, w, true)
			for q: Vector2 in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]:
				c.draw_line(m + q * u * 0.42, m + q * u * 1.08, col, w, true)
			c.draw_circle(m, 1.3, col, true, -1.0, true)
		&"strip":

			var d: = Vector2(1.0, -0.55).normalized()
			var n: = Vector2( - d.y, d.x)
			var hl: = u * 1.1
			var hw: = u * 0.34
			var quad: = PackedVector2Array([m - d * hl - n * hw, m + d * hl - n * hw, m + d * hl + n * hw, 
				m - d * hl + n * hw, m - d * hl - n * hw])
			c.draw_polyline(quad, col, w, true)
			for k in 3:
				var t: = -0.6 + 0.6 * float(k)
				c.draw_line(m + d * hl * (t - 0.16), m + d * hl * (t + 0.16), col, w * 0.8, true)
		&"road":

			c.draw_line(m + Vector2( - u * 0.95, u * 0.95), m + Vector2( - u * 0.22, - u * 0.95), col, w, true)
			c.draw_line(m + Vector2(u * 0.95, u * 0.95), m + Vector2(u * 0.22, - u * 0.95), col, w, true)
			for k in 3:
				var y0: = u * (0.85 - 0.62 * float(k))
				c.draw_line(m + Vector2(0.0, y0), m + Vector2(0.0, y0 - u * 0.3 * (1.0 - 0.25 * float(k))), 
					col, w * (1.0 - 0.2 * float(k)), true)
		&"defences":



			var y: = m.y + u * 0.6
			c.draw_polyline(PackedVector2Array([Vector2(m.x - u, y), Vector2(m.x - u * 0.6, y - u * 0.36), 
				Vector2(m.x - u * 0.2, y), Vector2(m.x + u * 0.2, y - u * 0.36), Vector2(m.x + u * 0.6, y), 
				Vector2(m.x + u, y - u * 0.36)]), col, w + 0.2, true)
			var wy: = m.y - u * 0.42
			c.draw_line(Vector2(m.x - u, wy), Vector2(m.x + u, wy), col, w * 0.7, true)
			for k in 3:
				var x: = m.x - u * 0.6 + u * 0.6 * float(k)
				c.draw_line(Vector2(x - u * 0.2, wy - u * 0.2), Vector2(x + u * 0.2, wy + u * 0.2), col, w * 0.8, true)
				c.draw_line(Vector2(x - u * 0.2, wy + u * 0.2), Vector2(x + u * 0.2, wy - u * 0.2), col, w * 0.8, true)
		&"def_trench":

			c.draw_polyline(PackedVector2Array([Vector2(m.x - u, m.y + u * 0.2), Vector2(m.x - u * 0.5, m.y - u * 0.3), 
				Vector2(m.x, m.y + u * 0.2), Vector2(m.x + u * 0.5, m.y - u * 0.3), Vector2(m.x + u, m.y + u * 0.2)]), 
				col, w + 0.3, true)
		&"def_nets":

			c.draw_line(Vector2(m.x - u, m.y + u * 0.5), Vector2(m.x + u, m.y + u * 0.5), col, w, true)
			for k in 4:
				var x: = m.x - u * 0.75 + u * 0.5 * float(k)
				c.draw_line(Vector2(x, m.y - u * 0.5), Vector2(x + u * 0.25, m.y + u * 0.3), col, w * 0.6, true)
				c.draw_line(Vector2(x + u * 0.25, m.y - u * 0.5), Vector2(x, m.y + u * 0.3), col, w * 0.6, true)
		&"def_guns":

			c.draw_line(Vector2(m.x - u, m.y + u * 0.5), Vector2(m.x + u, m.y + u * 0.5), col, w, true)
			c.draw_rect(Rect2(m + Vector2( - u * 0.45, - u * 0.05), Vector2(u * 0.6, u * 0.4)), col, false, w)
			c.draw_line(m + Vector2(u * 0.15, u * 0.05), m + Vector2(u * 0.95, - u * 0.55), col, w + 0.3, true)
		&"def_bunkers":

			c.draw_rect(Rect2(m + Vector2( - u * 0.85, - u * 0.45), Vector2(u * 1.7, u * 0.9)), Color(col, col.a * 0.2))
			c.draw_rect(Rect2(m + Vector2( - u * 0.85, - u * 0.45), Vector2(u * 1.7, u * 0.9)), col, false, w)
			c.draw_line(m + Vector2( - u * 0.45, - u * 0.12), m + Vector2(u * 0.45, - u * 0.12), col, w + 0.6, true)
		&"def_wire":

			c.draw_line(m + Vector2( - u, u * 0.6), m + Vector2( - u, - u * 0.5), col, w, true)
			c.draw_line(m + Vector2(u, u * 0.6), m + Vector2(u, - u * 0.5), col, w, true)
			for k in 4:
				c.draw_arc(m + Vector2( - u * 0.6 + u * 0.4 * float(k), 0.0), u * 0.28, 0.0, TAU, 10, col, w * 0.7, true)
		&"def_traps":

			c.draw_line(m + Vector2( - u * 0.7, u * 0.6), m + Vector2(u * 0.55, - u * 0.6), col, w + 0.2, true)
			c.draw_line(m + Vector2(u * 0.7, u * 0.6), m + Vector2( - u * 0.55, - u * 0.6), col, w + 0.2, true)
			c.draw_line(m + Vector2( - u * 0.85, u * 0.1), m + Vector2(u * 0.85, - u * 0.05), col, w + 0.2, true)
		&"def_pits":

			c.draw_rect(Rect2(m + Vector2( - u * 0.5, - u * 0.8), Vector2(u, u * 1.2)), col, false, w)
			c.draw_line(m + Vector2( - u * 0.5, u * 0.4), m + Vector2( - u * 0.25, u * 0.85), col, w, true)
			c.draw_line(m + Vector2(u * 0.5, u * 0.4), m + Vector2(u * 0.25, u * 0.85), col, w, true)
		&"def_infantry":


			var iy: = m.y + u * 0.6
			c.draw_polyline(PackedVector2Array([Vector2(m.x - u, iy), Vector2(m.x - u * 0.5, iy - u * 0.34), 
				Vector2(m.x, iy), Vector2(m.x + u * 0.5, iy - u * 0.34), Vector2(m.x + u, iy)]), col, w + 0.2, true)
			for k in 4:
				c.draw_arc(m + Vector2( - u * 0.66 + u * 0.44 * float(k), - u * 0.32), u * 0.26, 0.0, TAU, 10, col, w * 0.7, true)
		&"def_vehicle":

			var vw: = m.y - u * 0.62
			c.draw_line(Vector2(m.x - u, vw), Vector2(m.x + u, vw), col, w * 0.7, true)
			for kx: float in [-0.6, 0.0, 0.6]:
				var x: = m.x + u * kx
				c.draw_line(Vector2(x - u * 0.16, vw - u * 0.16), Vector2(x + u * 0.16, vw + u * 0.16), col, w * 0.75, true)
				c.draw_line(Vector2(x - u * 0.16, vw + u * 0.16), Vector2(x + u * 0.16, vw - u * 0.16), col, w * 0.75, true)
			var hm: = m + Vector2(0.0, u * 0.3)
			c.draw_line(hm + Vector2( - u * 0.55, u * 0.45), hm + Vector2(u * 0.42, - u * 0.45), col, w + 0.2, true)
			c.draw_line(hm + Vector2(u * 0.55, u * 0.45), hm + Vector2( - u * 0.42, - u * 0.45), col, w + 0.2, true)
			c.draw_line(hm + Vector2( - u * 0.66, u * 0.06), hm + Vector2(u * 0.66, - u * 0.04), col, w + 0.2, true)
		&"def_mines":

			for q: Vector2 in [Vector2(-0.55, 0.3), Vector2(0.0, -0.35), Vector2(0.55, 0.3)]:
				c.draw_arc(m + q * u, u * 0.26, 0.0, TAU, 12, col, w, true)
				c.draw_circle(m + q * u, 1.0, col, true, -1.0, true)
		&"pause":
			c.draw_rect(Rect2(m + Vector2( - u * 0.5, - u * 0.62), Vector2(1.7, u * 1.24)), col)
			c.draw_rect(Rect2(m + Vector2(u * 0.5 - 1.7, - u * 0.62), Vector2(1.7, u * 1.24)), col)
		&"crate":


			var bw: = u * 1.45
			var bh: = u * 1.15
			var d: = Vector2(u * 0.62, - u * 0.5)
			var tl: = m - Vector2(bw + d.x, bh - d.y) * 0.5
			var f0: = Vector2(tl.x, tl.y - d.y)
			var f1: = f0 + Vector2(bw, 0.0)
			c.draw_colored_polygon(PackedVector2Array([f0, f0 + d, f1 + d, f1]), Color(col, col.a * 0.35))
			c.draw_rect(Rect2(f0, Vector2(bw, bh)), col, false, w * 0.8)
			c.draw_polyline(PackedVector2Array([f0, f0 + d, f1 + d, f1]), col, w * 0.8, true)
			c.draw_polyline(PackedVector2Array([f1 + d, f1 + d + Vector2(0.0, bh), f1 + Vector2(0.0, bh)]), col, 
				w * 0.8, true)
		&"routes":

			c.draw_rect(Rect2(m + Vector2( - u, u * 0.18), Vector2(u * 0.78, u * 0.62)), col, false, w * 0.85)
			c.draw_rect(Rect2(m + Vector2(u * 0.22, - u * 0.8), Vector2(u * 0.78, u * 0.62)), col, false, w * 0.85)
			var p0: = m + Vector2( - u * 0.22, u * 0.3)
			var p1: = m + Vector2(u * 0.22, - u * 0.3)
			for k in 3:
				var t0: = float(k) / 3.0
				c.draw_line(p0.lerp(p1, t0), p0.lerp(p1, t0 + 0.2), col, w * 0.85, true)
		&"page":

			var r: = Rect2(m + Vector2( - u * 0.72, - u), Vector2(u * 1.44, u * 2.0))
			var f: = u * 0.42
			c.draw_polyline(PackedVector2Array([r.position, Vector2(r.end.x - f, r.position.y), 
				Vector2(r.end.x, r.position.y + f), r.end, Vector2(r.position.x, r.end.y), r.position]), col, 
				w * 0.85, true)
			c.draw_polyline(PackedVector2Array([Vector2(r.end.x - f, r.position.y), 
				Vector2(r.end.x - f, r.position.y + f), Vector2(r.end.x, r.position.y + f)]), col, w * 0.7, true)
			for k in 3:
				var y: = r.position.y + u * (0.78 + 0.42 * float(k))
				c.draw_line(Vector2(r.position.x + u * 0.32, y), Vector2(r.end.x - u * (0.32 if k < 2 else 0.7), 
					y), Color(col, col.a * 0.8), 1.0, true)
		&"wagon":

			var r: = Rect2(m + Vector2( - u, - u * 0.55), Vector2(u * 2.0, u * 0.95))
			c.draw_rect(r, col, false, w * 0.85)
			c.draw_circle(Vector2(m.x - u * 0.55, r.end.y + u * 0.3), u * 0.24, col, true, -1.0, true)
			c.draw_circle(Vector2(m.x + u * 0.55, r.end.y + u * 0.3), u * 0.24, col, true, -1.0, true)
		&"sun":
			c.draw_circle(m, u * 0.42, col, true, -1.0, true)
			for k in 8:
				var a: = TAU * float(k) / 8.0
				var q: = Vector2(cos(a), sin(a))
				c.draw_line(m + q * u * 0.66, m + q * u * 0.98, col, w * 0.85, true)
		&"moon":
			var pts: = PackedVector2Array()
			for k in 13:
				var a: = lerpf( - PI * 0.62, PI * 0.62, float(k) / 12.0)
				pts.append(m + Vector2(sin(a), - cos(a)) * u * 0.8)
			for k in 13:
				var a: = lerpf(PI * 0.62, - PI * 0.62, float(k) / 12.0)
				pts.append(m + Vector2(u * 0.34, 0.0) + Vector2(sin(a) * 0.7, - cos(a)) * u * 0.62)
			c.draw_colored_polygon(pts, col)
		&"cloud":
			_cloud(c, m, u, col, w)
		&"snow":
			_cloud(c, m + Vector2(0.0, - u * 0.32), u * 0.82, col, w)
			for k in 3:
				var p: = m + Vector2( - u * 0.5 + u * 0.5 * float(k), u * 0.72)
				c.draw_circle(p, 1.15, col, true, -1.0, true)
		&"blizzard":
			_cloud(c, m + Vector2(0.0, - u * 0.36), u * 0.82, col, w)
			for k in 3:
				var p: = m + Vector2( - u * 0.62 + u * 0.55 * float(k), u * 0.48)
				c.draw_line(p, p + Vector2( - u * 0.3, u * 0.42), col, w * 0.85, true)
		&"fog":
			for k in 3:
				var y: = m.y - u * 0.5 + u * 0.5 * float(k)
				var inset: = u * (0.2 if k == 1 else 0.0)
				c.draw_line(Vector2(m.x - u + inset, y), Vector2(m.x + u - inset * 2.0, y), col, w, true)
		&"thaw":
			_cloud(c, m + Vector2(0.0, - u * 0.32), u * 0.82, col, w)
			for k in 2:
				var p: = m + Vector2( - u * 0.32 + u * 0.64 * float(k), u * 0.62)
				c.draw_colored_polygon(PackedVector2Array([p + Vector2(0.0, - u * 0.3), p + Vector2(u * 0.17, 0.0), 
					p + Vector2(0.0, u * 0.14), p + Vector2( - u * 0.17, 0.0)]), col)
		&"note":

			var d: = Vector2(1.0, -1.0).normalized()
			var n: = Vector2( - d.y, d.x)
			var tip: = m + Vector2( - u * 0.78, u * 0.42)
			var cone: = tip + d * u * 0.5
			var back: = tip + d * u * 1.7
			var hw: = u * 0.24
			c.draw_polyline(PackedVector2Array([cone + n * hw, back + n * hw, back - n * hw, cone - n * hw, 
				cone + n * hw]), col, w * 0.85, true)
			c.draw_polyline(PackedVector2Array([cone + n * hw, tip, cone - n * hw]), col, w * 0.85, true)
			c.draw_line(Vector2(m.x - u, m.y + u * 0.86), Vector2(m.x + u * 0.9, m.y + u * 0.86), 
				Color(col, col.a * 0.8), 1.0, true)
		&"close":
			c.draw_line(m + Vector2( - u, - u), m + Vector2(u, u), col, w, true)
			c.draw_line(m + Vector2( - u, u), m + Vector2(u, - u), col, w, true)
		&"man":
			ConsoleLook.draw_man(c, m + Vector2(0.0, u), u * 2.0, col)
		&"grain":


			var foot: = m.y + u * 0.95
			var t0: = Rect2(m.x - u * 0.62, m.y - u * 0.55, u * 0.62, foot - (m.y - u * 0.55))
			var t1: = Rect2(m.x + u * 0.06, m.y - u * 0.05, u * 0.56, foot - (m.y - u * 0.05))
			for r in [t0, t1]:
				c.draw_rect(r, Color(col, col.a * 0.22))
				c.draw_rect(r, col, false, w * 0.85)
				c.draw_arc(Vector2(r.position.x + r.size.x * 0.5, r.position.y), r.size.x * 0.5, PI, TAU, 10, 
					col, w * 0.85, true)
			c.draw_line(Vector2(m.x - u, foot), Vector2(m.x + u, foot), col, w * 0.85, true)
		&"fuel":

			var top: = m + Vector2(0.0, - u * 1.0)
			var mid: = m + Vector2(0.0, u * 0.28)
			var rr: = u * 0.62
			var pts: = PackedVector2Array([top])
			for i in 13:
				var a: = - PI * 0.12 + (PI * 1.24) * float(i) / 12.0
				pts.append(mid + Vector2(cos(a) * rr, sin(a) * rr))
			pts.append(top)
			c.draw_colored_polygon(pts, Color(col, col.a * 0.22))
			c.draw_polyline(pts, col, w * 0.9, true)
		&"ammo":

			var bw: = u * 0.62
			var base: = m.y + u * 0.95
			var body: = Rect2(m.x - bw * 0.5, m.y - u * 0.2, bw, base - (m.y - u * 0.2))
			c.draw_rect(body, Color(col, col.a * 0.22))
			var nose: = PackedVector2Array([Vector2(body.position.x, body.position.y), 
				Vector2(m.x, m.y - u * 1.0), Vector2(body.end.x, body.position.y)])
			c.draw_colored_polygon(nose, Color(col, col.a * 0.22))
			c.draw_polyline(PackedVector2Array([body.position + Vector2(0.0, body.size.y), body.position, 
				nose[1], Vector2(body.end.x, body.position.y), body.end]), col, w * 0.9, true)
			c.draw_line(Vector2(body.position.x - u * 0.12, base), Vector2(body.end.x + u * 0.12, base), col, w, true)
			c.draw_line(Vector2(body.position.x, base - u * 0.32), Vector2(body.end.x, base - u * 0.32), col, 
				w * 0.7, true)
		&"base":


			var foot: = m.y + u * 0.8
			var hall: = PackedVector2Array([Vector2(m.x - u, foot)])
			for k in 11:
				var a: = PI + PI * float(k) / 10.0
				hall.append(Vector2(m.x + cos(a) * u * 0.92, foot - u * 0.18 + sin(a) * u * 1.25))
			hall.append(Vector2(m.x + u, foot))
			c.draw_colored_polygon(hall, Color(col, col.a * 0.18))
			c.draw_polyline(hall, col, w, true)
			c.draw_rect(Rect2(m.x - u * 0.26, foot - u * 0.62, u * 0.52, u * 0.62), col, false, w * 0.8)
			c.draw_line(Vector2(m.x - u * 1.1, foot), Vector2(m.x + u * 1.1, foot), col, w, true)
		&"armour":


			var hull: = PackedVector2Array([Vector2(m.x - u * 1.05, m.y + u * 0.05), 
				Vector2(m.x + u * 0.95, m.y + u * 0.05), Vector2(m.x + u * 1.1, m.y + u * 0.32), 
				Vector2(m.x + u * 0.86, m.y + u * 0.62), Vector2(m.x - u * 0.9, m.y + u * 0.62), 
				Vector2(m.x - u * 1.12, m.y + u * 0.32), Vector2(m.x - u * 1.05, m.y + u * 0.05)])
			c.draw_colored_polygon(hull, Color(col, col.a * 0.18))
			c.draw_polyline(hull, col, w, true)
			var tur: = PackedVector2Array([Vector2(m.x - u * 0.62, m.y + u * 0.05), 
				Vector2(m.x - u * 0.48, m.y - u * 0.36), Vector2(m.x + u * 0.28, m.y - u * 0.36), 
				Vector2(m.x + u * 0.42, m.y + u * 0.05)])
			c.draw_colored_polygon(tur, Color(col, col.a * 0.18))
			c.draw_polyline(tur, col, w, true)
			c.draw_line(Vector2(m.x + u * 0.34, m.y - u * 0.18), Vector2(m.x + u * 1.25, m.y - u * 0.18), col, 
				w, true)
			for k in 4:
				c.draw_circle(Vector2(m.x - u * 0.63 + u * 0.42 * float(k), m.y + u * 0.37), u * 0.14, col, 
					true, -1.0, true)
		_:
			c.draw_arc(m, u * 0.5, 0.0, TAU, 20, col, w, true)


static func _cloud(c: CanvasItem, m: Vector2, u: float, col: Color, w: float) -> void :
	var pts: = PackedVector2Array()
	var base: = m.y + u * 0.42
	pts.append(Vector2(m.x - u * 0.9, base))
	for k in 7:
		var a: = lerpf(PI, PI * 1.5, float(k) / 6.0)
		pts.append(Vector2(m.x - u * 0.5, base - u * 0.02) + Vector2(cos(a), sin(a)) * u * 0.42)
	for k in 9:
		var a: = lerpf(PI * 1.1, PI * 1.92, float(k) / 8.0)
		pts.append(Vector2(m.x + u * 0.05, base - u * 0.3) + Vector2(cos(a), sin(a)) * u * 0.55)
	for k in 6:
		var a: = lerpf(PI * 1.55, TAU, float(k) / 5.0)
		pts.append(Vector2(m.x + u * 0.55, base - u * 0.02) + Vector2(cos(a), sin(a)) * u * 0.4)
	pts.append(Vector2(m.x + u * 0.95, base))
	pts.append(Vector2(m.x - u * 0.9, base))
	c.draw_polyline(pts, col, w, true)



static func chevron(c: CanvasItem, m: Vector2, dir: Vector2, u: float, col: Color, w: = 1.5) -> void :
	var d: = dir.normalized() if dir.length() > 0.001 else Vector2.RIGHT
	var n: = Vector2( - d.y, d.x)
	c.draw_polyline(PackedVector2Array([m - d * u * 0.5 + n * u, m + d * u * 0.5, m - d * u * 0.5 - n * u]), 
		col, w, true)



static func sky_glyph(sky: String, hour: float) -> StringName:
	var night: = CampaignWeather.night_k(hour) < 0.6
	match sky:
		"clear":
			return &"moon" if night else &"sun"
		"overcast":
			return &"cloud"
		"snow":
			return &"snow"
		"blizzard":
			return &"blizzard"
		"fog":
			return &"fog"
		"thaw":
			return &"thaw"
	return &"cloud"







const ROLE_CARD: = {
	"RIFLES": [CommandLayer.Tool.RIFLEMAN], "MG": [CommandLayer.Tool.GUNNER], 
	"AT": [CommandLayer.Tool.ATGM], "MORTAR": [CommandLayer.Tool.MORTAR], 
	"RECON": [CommandLayer.Tool.RECON, CommandLayer.Tool.MARKSMAN], "ENGINEERS": [CommandLayer.Tool.ENGINEER], 
	"TANKS": [CommandLayer.Tool.LEOPARD, CommandLayer.Tool.T90, CommandLayer.Tool.T72], 
	"IFV": [CommandLayer.Tool.BRADLEY, CommandLayer.Tool.BMP, CommandLayer.Tool.APC], 
	"APC": [CommandLayer.Tool.APC], "ARTILLERY": [CommandLayer.Tool.ARTILLERY], 
	"GRAD": [CommandLayer.Tool.GRAD], "RADAR": [CommandLayer.Tool.RADAR], 
	"HELI": [CommandLayer.Tool.HIND], "HELICOPTER": [CommandLayer.Tool.HIND], 
	"AA": [CommandLayer.Tool.SAM], "ANTI_AIR": [CommandLayer.Tool.SAM], 
	"AIR_DEFENCE": [CommandLayer.Tool.SAM], "MANPADS": [CommandLayer.Tool.SAM], 
}
const HULL_CARD: = {
	"TANK": CommandLayer.Tool.TANK, "APC": CommandLayer.Tool.APC, "TRUCK": CommandLayer.Tool.TRUCK, 
	"GRAD": CommandLayer.Tool.GRAD, "ARTILLERY": CommandLayer.Tool.ARTILLERY, 
	"HIND": CommandLayer.Tool.HIND, "APACHE": CommandLayer.Tool.HIND, 
	"AMMO": CommandLayer.Tool.AMMO_TRUCK, "RADAR": CommandLayer.Tool.RADAR, "SAM": CommandLayer.Tool.SAM, 
	"BLACKHAWK": CommandLayer.Tool.BLACKHAWK, "LEOPARD": CommandLayer.Tool.LEOPARD, 
	"T90": CommandLayer.Tool.T90, "BMP": CommandLayer.Tool.BMP, "BRADLEY": CommandLayer.Tool.BRADLEY, 
	"T72": CommandLayer.Tool.T72, 
	"TOS": CommandLayer.Tool.TOS, 
	"KOZAK": CommandLayer.Tool.KOZAK, "MAXXPRO": CommandLayer.Tool.MAXXPRO, 
	"STRYKER": CommandLayer.Tool.STRYKER, "BTR": CommandLayer.Tool.BTR, 
	"JEEP": CommandLayer.Tool.JEEP, "EXCAVATOR": CommandLayer.Tool.EXCAVATOR, "UGV": CommandLayer.Tool.UGV, 
}
static var _cards: = {}



const SQUAD_PICTURE: = {
	"rifles": CommandLayer.Tool.SQ_RIFLES, "mg": CommandLayer.Tool.SQ_MG, 
	"at": CommandLayer.Tool.SQ_AT, "recon": CommandLayer.Tool.SQ_RECON, 
	"engineers": CommandLayer.Tool.SQ_SAPPERS, "manpads": CommandLayer.Tool.SQ_MANPADS, 
	"air_defence": CommandLayer.Tool.SQ_MANPADS, "mortar": CommandLayer.Tool.SQ_MORTARS, 
	"snipers": CommandLayer.Tool.SQ_SNIPERS, "atgm": CommandLayer.Tool.SQ_ATGM, "support": CommandLayer.Tool.SQ_SUPPORT, 

	"sf": CommandLayer.Tool.SQ_SF, 
}


static func card_path(d: Dictionary, faction: int) -> String:
	var f: = clampi(faction, 0, 2)
	var sq: = String(d.get("id", ""))
	if SQUAD_PICTURE.has(sq):
		var sp: = RtsSidebar.faction_card_path(f, int(SQUAD_PICTURE[sq]))
		if sp != "":
			return sp
	var own: = String(d.get("card", ""))
	if own.begins_with("res://"):
		return own if ResourceLoader.exists(own) else ""
	if own != "" and CommandLayer.Tool.has(own):
		return RtsSidebar.card_path(_own_card(int(CommandLayer.Tool[own]), f), f)

	var hulls: Array = d.get("hulls", [])
	var role: = String(d.get("role", ""))


	if role == "RADAR":
		var rp: = RtsSidebar.FACTION_CARD_DIR + String(Faction.NAME[f]).to_lower() + "/cb_radar.png"
		if ResourceLoader.exists(rp):
			return rp



	if role == "GRAD" or role == "ARTILLERY":
		var hk: = Faction.hull_for(f, Vehicle.Kind.GRAD if role == "GRAD" else Vehicle.Kind.ARTILLERY, 
			0, false)
		if AutoBattle.HULL_TOOL.has(hk):
			var ap: = RtsSidebar.card_path(int(AutoBattle.HULL_TOOL[hk]), f)
			if ap != "":
				return ap
	if ROLE_CARD.has(role) and not (role == "AMMO"):
		var tools: Array = ROLE_CARD[role]
		var p: = RtsSidebar.card_path(int(tools[mini(f, tools.size() - 1)]), f)
		if p != "":
			return p
	if not hulls.is_empty() and HULL_CARD.has(String(hulls[0])):
		return RtsSidebar.card_path(_own_card(int(HULL_CARD[String(hulls[0])]), f), f)
	return ""



static func _own_card(tool: int, faction: int) -> int:
	if tool == CommandLayer.Tool.STRYKER and Faction.apc_kind(faction) == Vehicle.Kind.BTR:
		return CommandLayer.Tool.BTR
	return tool



static func card(d: Dictionary, faction: int) -> Texture2D:
	var path: = card_path(d, faction)
	if path == "":
		return null
	if not _cards.has(path):
		_cards[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _cards[path]
