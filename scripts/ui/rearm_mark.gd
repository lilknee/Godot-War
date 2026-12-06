class_name RearmMark
extends RefCounted


































const HULL: = preload("res://scripts/ui/hull_readout.gd")


const RING_R: = 9.0
const STROKE: = 2.0
const DISC: = 3.5


const LIFT: = 6.0

const WORDS_MIN: = 0.7
static var GLASS: = Color(0.016, 0.02, 0.025, 0.66)
static var SHADE: = Color(0.012, 0.015, 0.018, 0.58)

static var _live: Array = []
static var _next: = 0




static func scan(game: Node) -> void :
	var now: = Time.get_ticks_msec()
	if now < _next:
		return
	_next = now + 200
	_live.clear()

	if not HULL.marks_on or game == null or SpeechBubbles.menu_up(game)\
	or bool(game.get("match_over")):
		return
	var ours: = int(game.get("player_team"))
	var vs = game.get("vehicles")
	if not (vs is Array):
		return
	for v in vs:
		if v == null or not is_instance_valid(v) or v.dead or v.team != ours:
			continue
		var st: Dictionary = HULL.rearm(v)
		var ph: = int(st.phase)
		if ph == HULL.Phase.LOAD or ph == HULL.Phase.WAIT:
			_live.append([v, st])



static func live(game: Node) -> bool:
	scan(game)
	return not _live.is_empty()




static func draw_all(c: CanvasItem, game: Node, cam: Camera3D, s: float, held: Array) -> int:
	scan(game)
	if _live.is_empty() or cam == null or bool(game.get("view_below"))\
	or SpeechBubbles.menu_up(game):
		return 0
	var size: = c.get_viewport_rect().size
	var n: = 0
	for e in _live:
		var v = e[0]
		if v == null or not is_instance_valid(v) or v.dead:
			continue
		var world: Vector3 = (v as Vehicle).global_position + Vector3.UP * UnitBadge.ANCHOR_UP_VEHICLE
		if cam.is_position_behind(world):
			continue
		var p: = cam.unproject_position(world)
		if p.x < -60.0 or p.y < -60.0 or p.x > size.x + 60.0 or p.y > size.y + 60.0:
			continue
		var at: = p - Vector2(0.0, (RING_R + DISC + LIFT) * s)
		if held.has(v):
			var m: = UnitBadge.plate_centre(p, 1.0, s)
			at = Vector2(p.x, m.y - UnitBadge.R * UnitBadge.ASPECT * s - (RING_R + DISC + 3.0) * s)
		draw(c, at, e[1], s)
		n += 1
	return n



static func draw(c: CanvasItem, at: Vector2, st: Dictionary, s: = 1.0) -> void :
	s = clampf(s, UnitBadge.MIN_SCALE, 1.0)
	var waiting: = int(st.get("phase", 0)) == HULL.Phase.WAIT
	var r: = RING_R * s
	var said: Array = HULL.rearm_words(st)
	var words: = s >= WORDS_MIN and String(said[0]) != ""

	if words:
		Dossier.type()
		var fs: = 9
		var w0: = Dossier.width(Dossier.caps_font, String(said[0]), fs)
		var w1: = Dossier.width(Dossier.time_font, String(said[1]), 10) if String(said[1]) != ""\
		else 0.0
		var tx: = at.x + r + DISC * s + 7.0
		var end: = tx + w0 + (w1 + 8.0 if w1 > 0.0 else 0.0)
		var band: = Rect2(at.x, at.y - 8.5, end + 6.0 - at.x, 17.0)
		var clear: = Color(SHADE, 0.0)
		c.draw_rect(band, SHADE)
		c.draw_polygon(PackedVector2Array([Vector2(band.end.x, band.position.y), 
			Vector2(band.end.x + 34.0, band.position.y), Vector2(band.end.x + 34.0, band.end.y), 
			Vector2(band.end.x, band.end.y)]), PackedColorArray([SHADE, clear, clear, SHADE]))
		var b: = roundf(at.y + 3.5)
		Dossier.words(c, Dossier.caps_font, Vector2(tx, b), String(said[0]), fs, 
			Color(Dossier.WARN, 0.98) if waiting else Color(Dossier.INK, 0.95))
		if w1 > 0.0:
			Dossier.words(c, Dossier.time_font, Vector2(tx + w0 + 8.0, b), String(said[1]), 10, 
				Dossier.MUTE)

	c.draw_circle(at, r + DISC * s, GLASS, true, -1.0, true)
	if waiting:
		c.draw_arc(at, r, 0.0, TAU, 40, Color(Dossier.WARN, 0.85), STROKE * maxf(s, 0.75), true)
	else:
		c.draw_arc(at, r, 0.0, TAU, 40, Color(1.0, 1.0, 1.0, 0.16), STROKE * maxf(s, 0.75), true)
		var f: = clampf(float(st.get("frac", 0.0)), 0.0, 1.0)
		if f > 0.004:
			var seg: = maxi(int(ceil(48.0 * f)), 2)
			c.draw_arc(at, r, - PI * 0.5, - PI * 0.5 + TAU * f, seg, Color(Dossier.INK, 0.96), 
				STROKE * maxf(s, 0.75), true)
	_rounds(c, at, s, Color(Dossier.WARN, 0.55) if waiting else Color(Dossier.DIM, 0.95))




static func _rounds(c: CanvasItem, m: Vector2, s: float, col: Color) -> void :
	var w: = 1.6 * s
	for k in [[-2.6, 4.6], [0.0, 5.6], [2.6, 4.6]]:
		var x: float = m.x + float(k[0]) * s
		var h: float = float(k[1]) * s
		var foot: = m.y + 3.0 * s
		c.draw_rect(Rect2(x - w * 0.5, foot - h + w * 0.5, w, h - w * 0.5), col)
		c.draw_circle(Vector2(x, foot - h + w * 0.5), w * 0.5, col, true, -1.0, true)
