class_name SupplyDropMark
extends RefCounted







const RING_R: = 10.0
const STROKE: = 2.4
const DISC: = 3.5
const LIFT: = 2.0
const WORDS_MIN: = 0.7
static var GLASS: = Color(0.016, 0.02, 0.025, 0.72)
static var SHADE: = Color(0.012, 0.015, 0.018, 0.6)
static var GREEN_INK: = Color(0.6, 0.86, 0.52)

const SAY_S: = 6.0
const SAY_FADE: = 1.2
const CIRCLE_POINTS: = 48

static var _said: = ""
static var _said_ink: = GREEN_INK
static var _said_until: = 0



static func say(words: String, ink: Color) -> void :
	_said = words
	_said_ink = ink
	_said_until = Time.get_ticks_msec() + int(SAY_S * 1000.0)



static func live(_game) -> bool:
	var sd = SupplyDrops.i
	return (sd != null and is_instance_valid(sd) and not sd.drops.is_empty()) or Time.get_ticks_msec() < _said_until


static func draw_all(c: CanvasItem, game: Node, cam: Camera3D, s: float) -> void :
	if cam == null or SpeechBubbles.menu_up(game):
		return
	_draw_said(c)
	var sd = SupplyDrops.i
	if sd == null or not is_instance_valid(sd) or bool(game.get("view_below")):
		return
	var size: = c.get_viewport_rect().size
	for d in sd.drops:
		var world: Vector3 = d.at + Vector3.UP * LIFT
		if cam.is_position_behind(world):
			continue
		var p: = cam.unproject_position(world)
		if p.x < -120.0 or p.y < -80.0 or p.x > size.x + 120.0 or p.y > size.y + 80.0:
			continue
		if d.down:
			_ground_ring(c, cam, d)
		_mark(c, p - Vector2(0.0, (RING_R + DISC) * s), d, s, game)



static func _ink_of(d, game) -> Color:
	if d.contested:
		return Dossier.WARN
	if int(d.side) < 0:
		return GREEN_INK
	return Color(Game.force_accent(int(d.side), 0))



static func words_of(d, game) -> Array:
	var worth: = "SUPPLY DROP  +%s" % ConsoleLook.thousands(int(d.value))
	if not d.down:
		return [worth, "COMING DOWN"]
	if d.contested:
		return [worth, "CONTESTED"]
	if int(d.side) < 0 or float(d.p) <= 0.0:
		return [worth, "HOLD %s" % PenMark.clock(float(d.hold_s))]
	var left: = PenMark.clock((1.0 - float(d.p)) * float(d.hold_s))
	var mine: bool = int(d.side) == int(game.get("player_team"))
	return [worth, ("HOLDING %s" % left) if mine else ("ENEMY HOLDING %s" % left)]


static func _mark(c: CanvasItem, at: Vector2, d, s: float, game) -> void :
	s = clampf(s, UnitBadge.MIN_SCALE, 1.0)
	var r: = RING_R * s
	var ink: = _ink_of(d, game)
	if s >= WORDS_MIN:
		var said: = words_of(d, game)
		Dossier.type()
		var w0: = Dossier.width(Dossier.caps_font, String(said[0]), 9)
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
		Dossier.words(c, Dossier.caps_font, Vector2(tx, b), String(said[0]), 9, Color(Dossier.INK, 0.95))
		Dossier.words(c, Dossier.time_font, Vector2(tx + w0 + 8.0, b), String(said[1]), 10, ink)
	c.draw_circle(at, r + DISC * s, GLASS, true, -1.0, true)
	c.draw_arc(at, r, 0.0, TAU, 40, Color(ink, 0.28), STROKE * maxf(s, 0.75), true)
	if d.down and float(d.p) > 0.0:
		c.draw_arc(at, r, - PI * 0.5, - PI * 0.5 + TAU * float(d.p), 40, ink, STROKE * maxf(s, 0.75), true)
	_crate(c, at, s, ink)



static func _crate(c: CanvasItem, m: Vector2, s: float, col: Color) -> void :
	var w: = 3.2 * s
	c.draw_rect(Rect2(m + Vector2( - w, 0.5 * s), Vector2(w * 2.0, w * 1.3)), col, false, 1.2 * maxf(s, 0.75), true)
	c.draw_arc(m + Vector2(0.0, -0.5 * s), w * 1.25, PI, TAU, 14, col, 1.2 * maxf(s, 0.75), true)



static func _ground_ring(c: CanvasItem, cam: Camera3D, d) -> void :
	var col: = Color(_ink_of_plain(d), 0.55)
	var pts: = PackedVector2Array()
	pts.resize(CIRCLE_POINTS + 1)
	for k in CIRCLE_POINTS + 1:
		var a: = TAU * float(k) / float(CIRCLE_POINTS)
		pts[k] = cam.unproject_position(Vector3(d.at.x + cos(a) * SupplyDrops.HOLD_R, d.at.y + 0.1, d.at.z + sin(a) * SupplyDrops.HOLD_R))
	c.draw_polyline(pts, col, 1.2, true)


static func _ink_of_plain(d) -> Color:
	if d.contested:
		return Dossier.WARN
	return GREEN_INK if int(d.side) < 0 else Color(Game.force_accent(int(d.side), 0))


static func _draw_said(c: CanvasItem) -> void :
	var left: = float(_said_until - Time.get_ticks_msec()) / 1000.0
	if left <= 0.0 or _said == "":
		return
	Dossier.type()
	var a: = clampf(left / SAY_FADE, 0.0, 1.0)
	var size: = c.get_viewport_rect().size
	var w: = Dossier.width(Dossier.caps_font, _said, 11)



	var y: = 92.0
	if ConquestHud.shown:
		y = maxf(y, ConquestHud.TOP + ConquestHud.PLATE.y + TownBanner.TOP + TownBanner.H + ThreeSides.strip_h + 30.0
			+ 14.0 * float(ConquestHud.feed_rows))
	var at: = Vector2(roundf(size.x * 0.5 - w * 0.5), y)
	var band: = Rect2(at.x - 18.0, at.y - 13.0, w + 36.0, 19.0)
	var shade: = Color(SHADE, SHADE.a * a)
	var clear: = Color(shade, 0.0)
	c.draw_rect(band, shade)
	c.draw_polygon(PackedVector2Array([Vector2(band.end.x, band.position.y), Vector2(band.end.x + 28.0, band.position.y), 
		Vector2(band.end.x + 28.0, band.end.y), Vector2(band.end.x, band.end.y)]), PackedColorArray([shade, clear, clear, shade]))
	c.draw_polygon(PackedVector2Array([Vector2(band.position.x, band.position.y), Vector2(band.position.x - 28.0, band.position.y), 
		Vector2(band.position.x - 28.0, band.end.y), Vector2(band.position.x, band.end.y)]), PackedColorArray([shade, clear, clear, shade]))
	Dossier.words(c, Dossier.caps_font, at, _said, 11, Color(_said_ink, _said_ink.a * a))



static func draw_radar(rd: RtsRadar, cv: CanvasItem) -> void :
	var sd = SupplyDrops.i
	if sd == null or not is_instance_valid(sd):
		return
	for d in sd.drops:
		var q: Vector2 = rd._world_to_map(Vector2(d.at.x, d.at.z))
		cv.draw_rect(Rect2(q - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color(HuntDrops.GREEN.lightened(0.35), 0.95))
		cv.draw_rect(Rect2(q - Vector2(3.5, 3.5), Vector2(7.0, 7.0)), Color(0.0, 0.0, 0.0, 0.6), false, 1.0)



static func draw_map(ci: CanvasItem, map) -> void :
	var sd = SupplyDrops.i
	if sd == null or not is_instance_valid(sd) or map.campaign == null or int(map.campaign.live) < 0:
		return
	for d in sd.drops:
		var q: Vector2 = map.to_screen(map.campaign.front.front_of(map.campaign.live, d.at))
		ci.draw_rect(Rect2(q - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), Color(HuntDrops.GREEN.lightened(0.35), 0.95))
		ci.draw_rect(Rect2(q - Vector2(4.5, 4.5), Vector2(9.0, 9.0)), Color(0.0, 0.0, 0.0, 0.6), false, 1.0)
		Dossier.type()
		Dossier.words(ci, Dossier.caps_font, q + Vector2(9.0, 3.5), "SUPPLY DROP  +%s" % ConsoleLook.thousands(int(d.value)), 9, Color(GREEN_INK, 0.95))
