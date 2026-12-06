extends RefCounted

















const WORDS: = ["AUTO RE-ARM", "PRESERVE AMMO"]

const H: = 22.0
const GAP: = 8.0
const ROW: = 30.0

const SW: = Vector2(17.0, 9.0)



static func rects(x0: float, x1: float, y: float) -> Array:
	var w: = floorf((x1 - x0 - GAP) * 0.5)
	return [Rect2(x0, y, w, H), Rect2(x1 - w, y, w, H)]



static func at(r: Array, p: Vector2) -> int:
	for i in r.size():
		if (r[i] as Rect2).grow(2.0).has_point(p):
			return i
	return -1




static func draw(c: CanvasItem, r: Array, st: Dictionary, hot: int) -> void :
	for i in mini(r.size(), 2):
		var rr: Rect2 = r[i]
		var on: bool = bool(st.get("auto", true)) if i == 0 else bool(st.get("save", false))
		Dossier.tab_glass(c, rr, hot == i)
		var ink: Color = Dossier.INK if hot == i else (Dossier.DIM if on else Dossier.MUTE)
		Dossier.words(c, Dossier.caps_font, Vector2(rr.position.x + 10.0, 
			rr.position.y + rr.size.y * 0.5 + 3.5), String(WORDS[i]), 9, ink)
		switch(c, Vector2(rr.end.x - 9.0 - SW.x * 0.5, rr.position.y + rr.size.y * 0.5), on, ink)



static func switch(c: CanvasItem, m: Vector2, on: bool, ink: Color) -> void :
	var rad: = SW.y * 0.5
	var a: = Vector2(m.x - SW.x * 0.5 + rad, m.y)
	var b: = Vector2(m.x + SW.x * 0.5 - rad, m.y)
	if on:
		var fill: = Color(ink, 0.3)
		c.draw_circle(a, rad, fill, true, -1.0, true)
		c.draw_circle(b, rad, fill, true, -1.0, true)
		c.draw_rect(Rect2(a.x, m.y - rad, b.x - a.x, SW.y), fill)
		c.draw_circle(b, rad - 1.6, Color(ink, 0.95), true, -1.0, true)
		return
	var rim: = Color(ink, 0.55)
	c.draw_arc(a, rad - 0.5, PI * 0.5, PI * 1.5, 14, rim, 1.0, true)
	c.draw_arc(b, rad - 0.5, - PI * 0.5, PI * 0.5, 14, rim, 1.0, true)
	c.draw_line(Vector2(a.x, m.y - rad + 0.5), Vector2(b.x, m.y - rad + 0.5), rim, 1.0, true)
	c.draw_line(Vector2(a.x, m.y + rad - 0.5), Vector2(b.x, m.y + rad - 0.5), rim, 1.0, true)
	c.draw_circle(a, rad - 2.0, Color(ink, 0.75), true, -1.0, true)
