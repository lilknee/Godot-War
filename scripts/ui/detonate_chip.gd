class_name DetonateChip
extends "res://scripts/ui/fire_mission_chip.gd"









func _draw() -> void :
	var lift: = roundf((1.0 - (1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0))) * Dossier.RISE)
	draw_set_transform(Vector2(0.0, lift))
	paint_detonate(self, Rect2(Vector2.ZERO, size), state, hover)



static func paint_detonate(c: CanvasItem, r: Rect2, s: Dictionary, hot: bool) -> void :
	Dossier.type()
	var ok: = bool(s.get("ok", true))
	Dossier.glass(c, r, Color(1.0, 1.0, 1.0, 0.0))
	var ink: Color = Dossier.WARN if hot and ok else (Dossier.DIM if ok else Dossier.FAINT)
	var base: = r.position.y + r.size.y * 0.5 + 4.0
	var x: = r.position.x + 16.0

	var cen: = Vector2(x + 6.0, base - 4.0)
	for k in 8:
		var d: = Vector2.RIGHT.rotated(float(k) * PI * 0.25)
		c.draw_line(cen + d * 3.0, cen + d * (7.5 if k % 2 == 0 else 5.5), ink, 1.3, true)
	c.draw_circle(cen, 1.6, ink)
	var w: = Dossier.words(c, Dossier.caps_font, Vector2(x + 20.0, base), String(s.get("word", "DETONATE")), 10, ink)
	if hot and ok:
		c.draw_line(Vector2(x + 20.0, base + 3.5), Vector2(x + 20.0 + w, base + 3.5), Color(ink, 0.6), 1.0)
	var note: = String(s.get("note", ""))
	if note != "":
		Dossier.words(c, Dossier.caps_font, Vector2(r.end.x - 16.0, base), note, 9, 
			Dossier.WARN if hot and ok else Dossier.MUTE, true)
