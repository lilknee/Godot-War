class_name PrisonerIntel
extends CanvasLayer




























const PLATE_IN: = 0.3
const PLATE_HOLD: = 3.0
const PLATE_OUT: = 0.5


const LIFT: = 3.0
const RING_R: = 9.0
const STROKE: = 2.0
const DISC: = 3.5
const WORDS_MIN: = 0.7
static var GLASS: = Color(0.016, 0.02, 0.025, 0.66)
static var SHADE: = Color(0.012, 0.015, 0.018, 0.62)

const BANNER_IN: = 0.28
const BANNER_OUT: = 0.7
const BANNER_RISE: = 7.0
const BANNER_W: = 236.0
const BANNER_H: = 50.0

const TOP: = 42.0
const TOP_CAMPAIGN: = 62.0

static var enabled: = not UserArgs.args.has("--noprisonerintel")

static var reveals: Array = []

static var reveals_applied: = 0
static var plates_shown: = 0

var game: Node = null
var _surface: Control = null


var _top: CanvasLayer = null
var _top_surface: Control = null

var _plates: Array = []

static var _log: = UserArgs.args.has("--intellog")

var _banner: = {}
var _warm: = false



static func of(g: Node) -> PrisonerIntel:
	if g == null or not is_instance_valid(g):
		return null
	var n = g.get_node_or_null("PrisonerIntel")
	if n != null:
		return n
	var me: = PrisonerIntel.new()
	me.game = g
	g.add_child(me)
	return me


func _ready() -> void :
	name = "PrisonerIntel"

	layer = 7
	_surface = Control.new()
	_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_surface.draw.connect(_draw_all)
	add_child(_surface)
	_top = CanvasLayer.new()
	_top.name = "Banner"
	_top.layer = 11
	add_child(_top)
	_top_surface = Control.new()
	_top_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_top_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_surface.draw.connect(_draw_top)
	_top.add_child(_top_surface)
	set_process(false)


func _warm_type() -> void :
	if _warm:
		return
	_warm = true
	Dossier.warm()
	Dossier.caps_font.get_string_size("INTEL LEAKED ENEMY BASE REVEALED PRISONER TAKEN IN SUPPLY", 
		HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
	Dossier.num_font.get_string_size("+0123456789", HORIZONTAL_ALIGNMENT_LEFT, -1, 11)







func taken_in(captor: int, lost: int, base_at: Vector3, fig: int, who: String, rv_at: Vector3, 
		rv_r: float, secs: float) -> void :
	var mine: int = int(game.get("player_team")) if game != null else -1
	if mine != captor:
		return
	var now: = Time.get_ticks_msec()
	reveals.append({"team": captor, "at": rv_at, "r": rv_r, "until": now + int(secs * 1000.0)})
	reveals_applied += 1
	var sh = game.get("shroud")
	if sh != null and is_instance_valid(sh) and sh.has_method("reveal_told"):
		sh.reveal_told(self, rv_at, rv_r)
	if not enabled:
		return
	_warm_type()
	var t: = float(now) * 0.001
	_plates.append({"at": base_at, "who": who, "fig": fig, "born": t})
	plates_shown += 1
	_banner = {"born": t, "until": t + secs, "team": captor}
	set_process(true)
	_surface.queue_redraw()
	_top_surface.queue_redraw()



static func live_reveal(team: int) -> bool:
	if reveals.is_empty():
		return false
	var now: = Time.get_ticks_msec()
	for i in range(reveals.size() - 1, -1, -1):
		var e: Dictionary = reveals[i]
		if now > int(e.until):
			reveals.remove_at(i)
		elif int(e.team) == team:
			return true
	return false



static func revealed(team: int, p: Vector3) -> bool:
	for e in reveals:
		if int(e.team) != team:
			continue
		var at: Vector3 = e.at
		var r: float = float(e.r)
		var dx: = p.x - at.x
		var dz: = p.z - at.z
		if dx * dx + dz * dz <= r * r:
			return true
	return false


static func clear_reveals() -> void :
	reveals.clear()



func banner_left() -> float:
	if _banner.is_empty():
		return -1.0
	return maxf(float(_banner.until) - float(Time.get_ticks_msec()) * 0.001, 0.0)


func plates_live() -> int:
	return _plates.size()




func _process(_delta: float) -> void :
	var t: = float(Time.get_ticks_msec()) * 0.001
	for i in range(_plates.size() - 1, -1, -1):
		if t - float(_plates[i].born) > PLATE_IN + PLATE_HOLD + PLATE_OUT:
			_plates.remove_at(i)
	if not _banner.is_empty() and t > float(_banner.until) + BANNER_OUT:
		_banner = {}
	if _plates.is_empty() and _banner.is_empty():
		set_process(false)
	_surface.queue_redraw()
	_top_surface.queue_redraw()



func _draw_top() -> void :
	if game == null or not enabled or _banner.is_empty():
		return
	if SpeechBubbles.menu_up(game) or bool(game.get("match_over")):
		return
	Dossier.type()
	_draw_banner(_top_surface, float(Time.get_ticks_msec()) * 0.001)



func _draw_all() -> void :
	if game == null or not enabled:
		return
	if SpeechBubbles.menu_up(game) or bool(game.get("match_over")):
		if _log:
			print("[intel] draw: under a menu or the match over")
		return
	var t: = float(Time.get_ticks_msec()) * 0.001
	Dossier.type()
	if _plates.is_empty() or bool(game.get("view_below")):
		if _log and not _plates.is_empty():
			print("[intel] draw: the view is below the deck")
		return
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var s: = UnitBadge.scale_for_zoom(cam.size)
	var size: = _surface.get_viewport_rect().size
	for e: Dictionary in _plates:
		var world: Vector3 = (e.at as Vector3) + Vector3.UP * LIFT
		if cam.is_position_behind(world):
			if _log:
				print("[intel] plate %s behind the camera at %v" % [String(e.who), world])
			continue
		var p: = cam.unproject_position(world)
		if p.x < -80.0 or p.y < -60.0 or p.x > size.x + 80.0 or p.y > size.y + 60.0:
			if _log:
				print("[intel] plate %s off the screen at %v (view %v)" % [String(e.who), p, size])
			continue
		var age: = t - float(e.born)
		var a: = clampf(age / PLATE_IN, 0.0, 1.0)
		a = a * a * (3.0 - 2.0 * a)
		if age > PLATE_IN + PLATE_HOLD:
			a *= 1.0 - clampf((age - PLATE_IN - PLATE_HOLD) / PLATE_OUT, 0.0, 1.0)
		if a <= 0.001:
			continue

		var at: = p - Vector2(0.0, (RING_R + DISC) * s + (1.0 - a) * 6.0)
		if _log:
			print("[intel] plate %s at %v (age %.2f a %.2f s %.2f, cam size %.1f, view %v)" % [
				String(e.who), at, age, a, s, cam.size, size])
		_draw_plate(at, e, s, a)




func _draw_plate(at: Vector2, e: Dictionary, s: float, a: float) -> void :
	var c: = _surface
	s = clampf(s, UnitBadge.MIN_SCALE, 1.0)
	var r: = RING_R * s
	var ink: = Color(Dossier.INK, 0.95 * a)
	if s >= WORDS_MIN:
		var who: = String(e.who)
		var fig: = int(e.fig)
		var fs: = 9
		var w0: = Dossier.width(Dossier.caps_font, who, fs)
		var fig_s: = "+%d" % fig
		var w1: = Dossier.width(Dossier.num_font, fig_s, 11) if fig > 0 else 0.0
		var w2: = Dossier.width(Dossier.caps_font, "SUPPLY", 8) if fig > 0 else 0.0
		var w3: = Dossier.width(Dossier.caps_font, "PRISONER TAKEN IN", 8)
		var tx: = at.x + r + DISC * s + 7.0
		var top: = tx + w0 + (10.0 + w1 + 4.0 + w2 if fig > 0 else 0.0)
		var end: = maxf(top, tx + w3)
		var band: = Rect2(at.x, at.y - 12.5, end + 6.0 - at.x, 28.0)
		var shade: = Color(SHADE, SHADE.a * a)
		var clear: = Color(SHADE, 0.0)
		c.draw_rect(band, shade)
		c.draw_polygon(PackedVector2Array([Vector2(band.end.x, band.position.y), 
			Vector2(band.end.x + 36.0, band.position.y), Vector2(band.end.x + 36.0, band.end.y), 
			Vector2(band.end.x, band.end.y)]), PackedColorArray([shade, clear, clear, shade]))
		var b: = roundf(at.y - 1.5)
		Dossier.words(c, Dossier.caps_font, Vector2(tx, b), who, fs, ink)
		if fig > 0:
			var x: = tx + w0 + 10.0
			Dossier.words(c, Dossier.num_font, Vector2(x, b), fig_s, 11, 
				Color(DeliveryTally.COL_SUPPLY, 0.98 * a))
			Dossier.words(c, Dossier.caps_font, Vector2(x + w1 + 4.0, b), "SUPPLY", 8, 
				Color(DeliveryTally.COL_SUPPLY, 0.75 * a))
		Dossier.words(c, Dossier.caps_font, Vector2(tx, b + 12.0), "PRISONER TAKEN IN", 8, 
			Color(Dossier.MUTE, 0.92 * a))
	c.draw_circle(at, r + DISC * s, Color(GLASS, GLASS.a * a), true, -1.0, true)
	c.draw_arc(at, r, 0.0, TAU, 40, Color(ink, 0.6 * a), STROKE * maxf(s, 0.75), true)
	_cuff(at, s, ink)



func _cuff(m: Vector2, s: float, col: Color) -> void :
	var c: = _surface
	var rr: = 2.6 * s
	var dx: = 3.0 * s
	c.draw_arc(m + Vector2( - dx, 0.0), rr, 0.0, TAU, 20, col, 1.4 * maxf(s, 0.75), true)
	c.draw_arc(m + Vector2(dx, 0.0), rr, 0.0, TAU, 20, col, 1.4 * maxf(s, 0.75), true)
	c.draw_line(m + Vector2( - dx + rr, 0.0), m + Vector2(dx - rr, 0.0), col, 1.0 * maxf(s, 0.75), true)




func _draw_banner(c: Control, t: float) -> void :
	var born: = float(_banner.born)
	var until: = float(_banner.until)
	var a: = clampf((t - born) / BANNER_IN, 0.0, 1.0)
	a = a * a * (3.0 - 2.0 * a)
	var rise: = (1.0 - a) * BANNER_RISE
	if t > until:
		a *= 1.0 - clampf((t - until) / BANNER_OUT, 0.0, 1.0)
	if a <= 0.001:
		return
	var top: = TOP_CAMPAIGN if game.get("campaign") != null else TOP
	var size: = c.get_viewport_rect().size
	var r: = Rect2((size.x - BANNER_W) * 0.5, top + rise, BANNER_W, BANNER_H)
	var shade: = Color(SHADE, 0.72 * a)
	var clear: = Color(SHADE, 0.0)
	var fade: = 44.0
	c.draw_rect(r, shade)
	c.draw_polygon(PackedVector2Array([Vector2(r.end.x, r.position.y), 
		Vector2(r.end.x + fade, r.position.y), Vector2(r.end.x + fade, r.end.y), 
		Vector2(r.end.x, r.end.y)]), PackedColorArray([shade, clear, clear, shade]))
	c.draw_polygon(PackedVector2Array([Vector2(r.position.x - fade, r.position.y), 
		Vector2(r.position.x, r.position.y), Vector2(r.position.x, r.end.y), 
		Vector2(r.position.x - fade, r.end.y)]), PackedColorArray([clear, shade, shade, clear]))
	var head: = "INTEL LEAKED"
	var sub: = "ENEMY BASE REVEALED"
	var hw: = Dossier.width(Dossier.title_font, head, 11)
	var sw: = Dossier.width(Dossier.caps_font, sub, 9)
	var mid: = r.position.x + BANNER_W * 0.5
	Dossier.words(c, Dossier.title_font, Vector2(roundf(mid - hw * 0.5), r.position.y + 19.0), head, 11, 
		Color(Dossier.INK, 0.96 * a))
	Dossier.words(c, Dossier.caps_font, Vector2(roundf(mid - sw * 0.5), r.position.y + 33.0), sub, 9, 
		Color(Dossier.MUTE, 0.9 * a))
	var line: = Rect2(r.position.x + 18.0, r.end.y - 6.0, BANNER_W - 36.0, 2.0)
	c.draw_rect(line, Color(Dossier.INK, 0.14 * a))
	var frac: = clampf((until - t) / maxf(until - born, 0.001), 0.0, 1.0)
	c.draw_rect(Rect2(line.position, Vector2(line.size.x * frac, 2.0)), Color(Dossier.GOLD, 0.9 * a))
