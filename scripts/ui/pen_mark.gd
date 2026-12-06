class_name PenMark
extends RefCounted


















const RING_R: = 9.0
const STROKE: = 2.0
const DISC: = 3.5

const LIFT: = 2.2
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
	if game == null or SpeechBubbles.menu_up(game) or bool(game.get("match_over")):
		return
	var sur = game.get("surrender")
	if sur == null or sur.get("pens") == null:
		return
	_live = sur.pens.view(int(game.get("player_team")))


static func live(game: Node) -> bool:
	scan(game)
	return not _live.is_empty()



static func draw_all(c: CanvasItem, game: Node, cam: Camera3D, s: float) -> int:
	scan(game)
	if _live.is_empty() or cam == null or bool(game.get("view_below")) or SpeechBubbles.menu_up(game):
		return 0
	var size: = c.get_viewport_rect().size
	var n: = 0
	for v in _live:
		var world: Vector3 = (v.at as Vector3) + Vector3.UP * LIFT
		if cam.is_position_behind(world):
			continue
		var p: = cam.unproject_position(world)
		if p.x < -80.0 or p.y < -60.0 or p.x > size.x + 80.0 or p.y > size.y + 60.0:
			continue
		draw(c, p - Vector2(0.0, (RING_R + DISC) * s), v, s)
		n += 1
	return n



static func clock(secs: float) -> String:
	var t: = maxi(int(ceil(secs)), 0)
	return "%d:%02d" % [t / 60, t % 60]



static func words_of(v: Dictionary) -> Array:
	if bool(v.own):
		var held: = "PRISONERS %d" % int(v.n)


		if bool(v.get("holds", false)):
			return [held, "HELD TO THE END"]
		if bool(v.get("fight", false)):
			return [held, "WAITING OUT THE FIGHT"]
		if bool(v.moving) or float(v.left) <= 0.0:
			return [held, "GOING TO THE REAR"]
		return [held, "TO THE REAR " + clock(float(v.left))]
	if bool(v.stale):
		return ["OURS HELD %d" % int(v.n), "LAST SEEN %s AGO" % clock(float(v.ago))]
	return ["OURS HELD %d" % int(v.n), "SEEN %s AGO" % clock(float(v.ago)) if float(v.ago) >= 5.0 else "IN SIGHT"]


static func draw(c: CanvasItem, at: Vector2, v: Dictionary, s: = 1.0) -> void :
	s = clampf(s, UnitBadge.MIN_SCALE, 1.0)
	var own: = bool(v.own)
	var stale: = bool(v.get("stale", false))
	var r: = RING_R * s
	var said: = words_of(v)
	var ink: = Color(Dossier.INK, 0.95) if own else (Color(Dossier.MUTE, 0.9) if stale else Color(Dossier.WARN, 0.98))
	if s >= WORDS_MIN:
		Dossier.type()
		var fs: = 9
		var w0: = Dossier.width(Dossier.caps_font, String(said[0]), fs)
		var w1: = Dossier.width(Dossier.time_font, String(said[1]), 10)
		var tx: = at.x + r + DISC * s + 7.0
		var end: = tx + w0 + 8.0 + w1
		var band: = Rect2(at.x, at.y - 8.5, end + 6.0 - at.x, 17.0)
		var clear: = Color(SHADE, 0.0)
		c.draw_rect(band, SHADE)
		c.draw_polygon(PackedVector2Array([Vector2(band.end.x, band.position.y), 
			Vector2(band.end.x + 34.0, band.position.y), Vector2(band.end.x + 34.0, band.end.y), 
			Vector2(band.end.x, band.end.y)]), PackedColorArray([SHADE, clear, clear, SHADE]))
		var b: = roundf(at.y + 3.5)
		Dossier.words(c, Dossier.caps_font, Vector2(tx, b), String(said[0]), fs, ink)
		Dossier.words(c, Dossier.time_font, Vector2(tx + w0 + 8.0, b), String(said[1]), 10, Dossier.MUTE)
	c.draw_circle(at, r + DISC * s, GLASS, true, -1.0, true)
	c.draw_arc(at, r, 0.0, TAU, 40, Color(ink, 0.35 if stale else 0.6), STROKE * maxf(s, 0.75), true)
	_cuff(c, at, s, ink)



static func _cuff(c: CanvasItem, m: Vector2, s: float, col: Color) -> void :
	var rr: = 2.6 * s
	var dx: = 3.0 * s
	c.draw_arc(m + Vector2( - dx, 0.0), rr, 0.0, TAU, 20, col, 1.4 * maxf(s, 0.75), true)
	c.draw_arc(m + Vector2(dx, 0.0), rr, 0.0, TAU, 20, col, 1.4 * maxf(s, 0.75), true)
	c.draw_line(m + Vector2( - dx + rr, 0.0), m + Vector2(dx - rr, 0.0), col, 1.0 * maxf(s, 0.75), true)
