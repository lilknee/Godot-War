class_name AssaultRow
extends RefCounted

















const PLAY: = preload("res://scripts/ai/assault_play.gd")

const H: = 46.0
const HEAD: = 15.0
const TILE_H: = 25.0
const X: = 15.0
const GAP: = 2.0

static func rects(y: float, w: float) -> Array:
	var n: int = PLAY.PICKS
	var tw: = (w - X * 2.0 - GAP * float(n - 1)) / float(n)
	var out: Array = []
	for i in n:
		out.append(Rect2(X + float(i) * (tw + GAP), y + HEAD + 2.0, tw, TILE_H))
	return out


static func at(rs: Array, p: Vector2) -> int:
	for i in rs.size():
		if (rs[i] as Rect2).grow(1.0).has_point(p):
			return i
	return -1





static func draw(c: CanvasItem, y: float, w: float, v: Dictionary, hot: int, bloom: = 0.0) -> void :
	var pick: = int(v.get("pick", 0))
	var shown: = int(v.get("shown", -1))
	c.draw_line(Vector2(X, y - 0.5), Vector2(w - X, y - 0.5), Dossier.HAIR, 1.0)
	var base: = y + 11.0
	Dossier.words(c, Dossier.caps_font, Vector2(X, base), "ASSAULT", 9, Dossier.MUTE)


	if hot >= 0:
		Dossier.words(c, Dossier.caps_font, Vector2(w - X, base), String(PLAY.NAME[hot]), 9, Dossier.INK, true)
	elif shown >= 0:
		var said: = String(PLAY.NAME[shown])
		if pick == PLAY.Play.AUTO:
			said = "AUTO  ·  " + said
		var ph: = String(v.get("phase", ""))

		var room: = w - X * 2.0 - Dossier.width(Dossier.caps_font, "ASSAULT", 9) - 14.0
		if ph != "" and Dossier.width(Dossier.caps_font, said, 9) + Dossier.width(Dossier.caps_font, ph, 8) + 8.0 > room:
			if pick == PLAY.Play.AUTO:
				said = String(PLAY.NAME[shown])
			if Dossier.width(Dossier.caps_font, said, 9) + Dossier.width(Dossier.caps_font, ph, 8) + 8.0 > room:
				said = ph
				ph = ""
		var pw: = 0.0
		if ph != "":
			pw = Dossier.words(c, Dossier.caps_font, Vector2(w - X, base), ph, 8, Dossier.MUTE, true) + 8.0
		Dossier.words(c, Dossier.caps_font, Vector2(w - X - pw, base), said, 9, Dossier.GOLD_HI, true)
	else:


		var wait: = String(v.get("wait", ""))
		var ww: = 0.0
		if wait != "":
			ww = Dossier.words(c, Dossier.caps_font, Vector2(w - X, base), wait, 8, Dossier.MUTE, true) + 8.0
		Dossier.words(c, Dossier.caps_font, Vector2(w - X - ww, base), String(PLAY.NAME[pick]), 9, 
			Dossier.GOLD if pick != PLAY.Play.DEFAULT else Dossier.DIM, true)
	var rs: = rects(y, w)
	for i in rs.size():
		var r: Rect2 = rs[i]
		var on: = i == pick
		var lit: = i == shown


		if lit and pick == PLAY.Play.AUTO:
			_glow(c, r, bloom)
		elif lit:
			c.draw_rect(r, Color(Dossier.GOLD, 0.2))
			c.draw_rect(r, Color(Dossier.GOLD, 0.85), false, 1.0)
		elif on:
			c.draw_rect(r, Color(1.0, 1.0, 1.0, 0.07))
		elif i == hot:
			c.draw_rect(r, Color(1.0, 1.0, 1.0, 0.045))
		if on:
			c.draw_line(Vector2(r.position.x + 3.0, r.end.y - 0.5), Vector2(r.end.x - 3.0, r.end.y - 0.5), 
				Color(Dossier.GOLD, 0.95), 1.0)
		var ink: Color = Dossier.GOLD_HI if lit else (Dossier.INK if (on or i == hot) else Dossier.MUTE)
		glyph(c, r, i, ink)









const GLOW_S: = 1.1


static func _glow(c: CanvasItem, r: Rect2, bloom: float) -> void :
	var b: = clampf(bloom, 0.0, 1.0)
	var e: = b * b * (3.0 - 2.0 * b)
	for k in range(1, 5 + int(round(e * 3.0))):
		var a: = 0.3 / float(k * k) * (1.0 + e * 1.2) + e * 0.05 / float(k)
		c.draw_rect(r.grow(float(k)), Color(Dossier.GOLD_HI, minf(a, 0.6)), false, 1.0)
	c.draw_rect(r, Color(Dossier.GOLD, 0.1 + 0.16 * e))
	c.draw_rect(r, Color(Dossier.GOLD_HI, 0.92), false, 1.0)
	c.draw_line(Vector2(r.position.x + 2.0, r.position.y + 1.5), Vector2(r.end.x - 2.0, r.position.y + 1.5), 
		Color(1.0, 1.0, 1.0, 0.2 + 0.3 * e), 1.0)


static func _arrow(c: CanvasItem, pts: PackedVector2Array, col: Color, wd: = 1.3) -> void :
	if pts.size() < 2:
		return
	c.draw_polyline(pts, col, wd, true)
	var a: = pts[pts.size() - 2]
	var b: = pts[pts.size() - 1]
	var d: = (b - a).normalized()
	var n: = Vector2( - d.y, d.x)
	c.draw_line(b, b - d * 3.4 + n * 2.4, col, wd, true)
	c.draw_line(b, b - d * 3.4 - n * 2.4, col, wd, true)





static func _enemy(c: CanvasItem, at: Vector2, col: Color) -> void :
	c.draw_line(Vector2(at.x - 3.5, at.y), Vector2(at.x + 3.5, at.y), col, 2.0, true)




static func glyph(c: CanvasItem, r: Rect2, i: int, col: Color) -> void :
	var m: = r.get_center()
	var l: = r.position.x + 4.0
	var rt: = r.end.x - 4.0
	var top: = r.position.y + 5.0
	var bot: = r.end.y - 4.0
	var en: = Vector2(m.x, top + 1.5)
	var dim: = Color(col, col.a * 0.75)
	match i:
		PLAY.Play.AUTO:
			var tw: = Dossier.width(Dossier.caps_font, "AUTO", 7)
			Dossier.words(c, Dossier.caps_font, Vector2(m.x - tw * 0.5, m.y + 3.0), "AUTO", 7, col)
		PLAY.Play.DEFAULT:

			_enemy(c, en, col)
			c.draw_line(Vector2(m.x, bot), Vector2(m.x, top + 6.0), dim, 1.3, true)
			c.draw_line(Vector2(m.x - 4.0, bot), Vector2(m.x + 4.0, bot), dim, 1.3, true)
		PLAY.Play.BUNKER:

			c.draw_rect(Rect2(m.x - 3.5, top - 1.0, 7.0, 5.0), dim, false, 1.2)
			c.draw_line(Vector2(m.x - 4.0, bot), Vector2(m.x - 4.0, bot - 4.0), dim, 1.3, true)
			_arrow(c, PackedVector2Array([Vector2(m.x, bot), Vector2(m.x + 7.0, bot - 5.0), 
				Vector2(m.x + 7.0, top + 1.5), Vector2(m.x + 4.6, top + 1.5)]), col, 1.2)
		PLAY.Play.SUPPORT:

			_enemy(c, en, col)
			c.draw_line(Vector2(m.x - 7.0, bot), Vector2(m.x + 7.0, bot), col, 1.6, true)
			for s2: float in [-5.0, 0.0, 5.0]:
				for k in 3:
					var a2: = Vector2(m.x + s2, bot - 2.5 - float(k) * 4.2)
					c.draw_line(a2, a2 + Vector2( - s2 * 0.12, -1.8), dim, 1.1, true)
		PLAY.Play.ASSAULT:
			var s: = 1.0
			_enemy(c, en, col)

			c.draw_line(Vector2(m.x - s * 3.0, bot), Vector2(m.x - s * 3.0, bot - 4.0), dim, 1.3, true)
			_arrow(c, PackedVector2Array([Vector2(m.x + s * 1.0, bot), Vector2(m.x + s * 6.5, bot - 5.0), 
				Vector2(m.x + s * 6.5, top + 1.5), Vector2(m.x + s * 2.8, top + 1.5)]), col)
		PLAY.Play.PINCER:
			_enemy(c, en, col)
			c.draw_line(Vector2(m.x, bot), Vector2(m.x, bot - 4.0), dim, 1.3, true)
			for s: float in [-1.0, 1.0]:
				_arrow(c, PackedVector2Array([Vector2(m.x + s * 2.5, bot), Vector2(m.x + s * 6.5, bot - 5.0), 
					Vector2(m.x + s * 6.5, top + 3.0), Vector2(m.x + s * 2.8, top + 2.0)]), col, 1.2)
		PLAY.Play.LINE:
			_enemy(c, en, col)
			for s: float in [-5.0, 0.0, 5.0]:
				_arrow(c, PackedVector2Array([Vector2(m.x + s, bot), Vector2(m.x + s, top + 6.0)]), col, 1.2)
		PLAY.Play.SMOKE:
			_enemy(c, en, col)
			for o: Vector2 in [Vector2(-4.0, 0.5), Vector2(0.0, -1.0), Vector2(4.0, 0.5)]:
				c.draw_arc(Vector2(m.x, m.y) + o, 2.8, 0.0, TAU, 14, dim, 1.0, true)
			_arrow(c, PackedVector2Array([Vector2(m.x, bot), Vector2(m.x, top + 5.5)]), col, 1.2)
		PLAY.Play.TRENCH:

			var zy: = top + 3.0
			c.draw_polyline(PackedVector2Array([Vector2(l, zy), Vector2(l + 4.0, zy - 2.5), Vector2(m.x, zy), 
				Vector2(rt - 4.0, zy - 2.5), Vector2(rt, zy)]), dim, 1.2, true)
			_arrow(c, PackedVector2Array([Vector2(m.x, bot), Vector2(l + 1.0, bot - 4.0), Vector2(l + 1.0, zy + 4.0), 
				Vector2(m.x + 2.0, zy + 4.0)]), col, 1.2)
		PLAY.Play.BREACH:

			var hx: = m.x - 5.0
			var hy: = top - 1.0
			c.draw_polyline(PackedVector2Array([Vector2(m.x - 1.8, hy + 9.0), Vector2(hx, hy + 9.0), Vector2(hx, hy), 
				Vector2(hx + 10.0, hy), Vector2(hx + 10.0, hy + 9.0), Vector2(m.x + 1.8, hy + 9.0)]), dim, 1.2, true)
			_arrow(c, PackedVector2Array([Vector2(m.x, bot + 1.0), Vector2(m.x, hy + 7.0)]), col, 1.3)
		PLAY.Play.CREEP:
			_enemy(c, en, col)
			for s: float in [-1.0, 0.0, 1.0]:
				var a: = Vector2(m.x + s * 7.0, bot)
				var b: = Vector2(m.x + s * 3.2, top + 6.5)
				for k in 3:
					var t0: = float(k) / 3.0
					c.draw_line(a.lerp(b, t0), a.lerp(b, t0 + 0.2), col, 1.3, true)
		PLAY.Play.RUSH:
			_enemy(c, en, col)
			for k in 2:
				var yy: = bot - 2.0 - float(k) * 5.5
				c.draw_polyline(PackedVector2Array([Vector2(m.x - 5.5, yy), Vector2(m.x, yy - 4.5), 
					Vector2(m.x + 5.5, yy)]), col, 1.6, true)
