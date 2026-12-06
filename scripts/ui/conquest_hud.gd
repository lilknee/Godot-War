class_name ConquestHud
extends CanvasLayer



























const PLATE: = Vector2(440.0, 50.0)
const TOP: = 12.0

const TOP_FRONT: = 62.0
const FEED_S: = 5.0
const FEED_MOST: = 3
static var COL_OURS: = Color(0.36, 0.58, 0.88)
static var COL_THEIRS: = Color(1.0, 0.5, 0.44)

const THREE_MORE: = 96.0

const D: = 7.0
const STEP: = 26.0


static var shown: = false

var cq: RtsConquest = null

var top: = TOP
var feed: Array = []
var _plate: _Plate = null
var _sig: = ""


func setup(c: RtsConquest) -> void :
	cq = c
	layer = 11
	name = "ConquestHud"
	Dossier.type()
	_plate = _Plate.new()
	_plate.hud = self
	add_child(_plate)
	cq.news.connect(_on_news)
	shown = true


func _exit_tree() -> void :
	shown = false


func _on_news(words: String, tone: int) -> void :
	feed.append({"w": words, "t": FEED_S, "tone": tone})
	while feed.size() > FEED_MOST:
		feed.remove_at(0)
	_sig = ""



func me() -> int:
	var m: = cq._me() if cq != null else 0
	return clampi(m, 0, maxi(cq.tickets.size() - 1, 1) if cq != null else 1)




static var feed_rows: = 0



func three() -> bool:
	return cq != null and cq.tickets.size() > 2



static var old_watch: = UserArgs.args.has("--oldwatchplate")



func watching() -> bool:
	return not old_watch and cq != null and cq._me() < 0



func side_word(t: int) -> String:
	if watching():
		return String(Game.TEAM_NAME[clampi(t, 0, Game.TEAM_NAME.size() - 1)])
	return "TICKETS" if t == me() else "ENEMY"



func word_col(t: int) -> Color:
	return _col(t) if watching() else Dossier.DIM



func others() -> Array[int]:
	var out: Array[int] = []
	var m: = me()
	for t in cq.tickets.size():
		if t != m:
			out.append(t)
	return out


func _ui_on() -> bool:
	var g = cq.game if cq != null else null
	if g == null or not is_instance_valid(g):
		return false
	var h = g.get("hud")
	if h != null and h.get("ui_on") != null and not bool(h.ui_on):
		return false
	return not bool(g.get("_menu_backdrop"))


func _process(delta: float) -> void :
	if cq == null:
		return
	var on: = _ui_on()
	_plate.visible = on
	shown = on


	feed_rows = feed.size() if on else 0
	if not on:
		return
	var fading: = false
	for i in range(feed.size() - 1, -1, -1):
		var e: Dictionary = feed[i]
		e.t = float(e.t) - delta
		if float(e.t) <= 0.0:
			feed.remove_at(i)
			_sig = ""
		elif float(e.t) < 1.2:
			fading = true
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var w: = plate_w()
	_plate.position = Vector2(roundf((vp.x - w) * 0.5), top)
	_plate.size = Vector2(w, PLATE.y)
	var sig: = _signature()
	if sig != _sig or fading:
		_sig = sig
		_plate.queue_redraw()



func plate_w() -> float:
	var n: = cq._flags().size() if cq != null else 0



	if many():
		return LEFT_W + STEP * float(maxi(n, 1)) + 32.0 + right_w()
	return maxf(PLATE.x, 200.0 + STEP * float(n)) + (THREE_MORE if three() else 0.0)



func many() -> bool:
	return cq != null and cq.tickets.size() > 3



const LEFT_W: = 112.0



func col_w(t: int) -> float:
	var fig: = "OUT" if not cq.in_it(t) else str(roundi(cq.tickets[t]))
	var word: = String(Game.TEAM_NAME[clampi(t, 0, Game.TEAM_NAME.size() - 1)])
	return maxf(maxf(Dossier.width(Dossier.num_font, fig, 15), Dossier.width(Dossier.caps_font, word, 8)), 38.0)




var _rw: = 0.0
var _rw_key: = -1


func right_w() -> float:
	var key: = 17
	for t in cq.tickets.size():
		key = key * 31 + roundi(cq.tickets[t]) * 2 + int(cq.in_it(t))
	key = key * 31 + me()
	if key == _rw_key:
		return _rw
	_rw_key = key
	_rw = 14.0
	for t in others():
		_rw += col_w(t) + 18.0
	return _rw




func flags_mid(plate_w_now: float) -> float:
	if not many():
		return plate_w_now * 0.5
	return LEFT_W + (plate_w_now - LEFT_W - right_w()) * 0.5



func _signature() -> String:
	var s: = "%d" % feed.size()
	for t in cq.tickets.size():
		s += "|%d|%d|%d" % [roundi(cq.tickets[t]), int(cq.bleed[t] > 0.0), int(cq.in_it(t))]
	for p in cq._flags():
		var st: = SupplyNet.flag_state(int(p.holder), int(p.capture_team), float(p.capture_t), RtsConquest.CAPTURE_S)
		s += "|%d:%d:%d" % [int(st[0]), roundi(float(st[1]) * 20.0), int(p.contested())]
	return s


func _col(team: int) -> Color:
	if team < 0:
		return Dossier.GOLD

	if three() or watching():
		return (Game.TEAM_ACCENT[clampi(team, 0, Game.TEAM_ACCENT.size() - 1)] as Color).lightened(0.12)
	return COL_OURS if team == me() else COL_THEIRS


class _Plate:
	extends Control
	var hud: ConquestHud

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void :
		var cq: RtsConquest = hud.cq
		if cq == null:
			return
		Dossier.glass(self, Rect2(Vector2.ZERO, size))
		var me: = hud.me()
		var three: = hud.three()
		var them: = hud.others()[0] if three else 1 - me
		var f: = Dossier.num_font
		var c: = Dossier.caps_font
		var b: = 25.0

		var ours: = roundi(cq.tickets[me])
		var theirs: = roundi(cq.tickets[them])
		var w0: = Dossier.words(self, f, Vector2(14.0, b), str(ours), 20, 
			Dossier.WARN if cq.bleed[me] > 0.0 else Dossier.INK)
		Dossier.words(self, c, Vector2(14.0, b + 15.0), hud.side_word(me), 9, hud.word_col(me))
		if cq.bleed[me] > 0.0:
			_chevron(Vector2(14.0 + w0 + 8.0, b - 7.0), Dossier.WARN)
		var start: = maxf(cq.start, 1.0)
		var bar_w: = 74.0
		var y: = size.y - 6.0
		if three:
			_three_right(cq, f, c, b, start, y)
		else:
			var w1: = Dossier.width(f, str(theirs), 20)
			Dossier.words(self, f, Vector2(size.x - 14.0, b), str(theirs), 20, 
				Dossier.WARN if cq.bleed[them] > 0.0 else Dossier.INK, true)
			Dossier.words(self, c, Vector2(size.x - 14.0, b + 15.0), hud.side_word(them), 9, hud.word_col(them), true)
			if cq.bleed[them] > 0.0:
				_chevron(Vector2(size.x - 14.0 - w1 - 12.0, b - 7.0), Dossier.WARN)
		draw_line(Vector2(14.0, y), Vector2(14.0 + bar_w, y), Color(1, 1, 1, 0.1), 2.0)
		draw_line(Vector2(14.0, y), Vector2(14.0 + bar_w * clampf(cq.tickets[me] / start, 0.0, 1.0), y), 
			Color(hud._col(me) if three or hud.watching() else ConquestHud.COL_OURS, 0.85), 2.0)
		if not three:
			draw_line(Vector2(size.x - 14.0 - bar_w, y), Vector2(size.x - 14.0, y), Color(1, 1, 1, 0.1), 2.0)
			draw_line(Vector2(size.x - 14.0 - bar_w * clampf(cq.tickets[them] / start, 0.0, 1.0), y), 
				Vector2(size.x - 14.0, y), Color(hud._col(them) if hud.watching() else ConquestHud.COL_THEIRS, 0.85), 
				2.0)

		var fl: = cq._flags()
		var n: = fl.size()
		var x0: = hud.flags_mid(size.x) - ConquestHud.STEP * float(n - 1) * 0.5
		for k in n:
			var p = fl[k]
			var at: = Vector2(x0 + ConquestHud.STEP * float(k), 19.0)
			_flag(p, at)
			var held: = int(p.holder) >= 0
			var lw: = Dossier.width(c, String(p.letter), 9)
			Dossier.words(self, c, Vector2(at.x - lw * 0.5, 41.0), String(p.letter), 9, 
				Dossier.INK if held else Dossier.MUTE)

		var ly: = size.y + 16.0 + TownBanner.H + 12.0
		for e in hud.feed:
			var a: = clampf(float(e.t) / 1.2, 0.0, 1.0)
			var col: = Dossier.INK
			match int(e.tone):
				RtsConquest.Tone.OURS:
					col = ConquestHud.COL_OURS.lightened(0.35)
				RtsConquest.Tone.THEIRS:
					col = Dossier.BAD
			var ww: = Dossier.width(c, String(e.w), 9)
			Dossier.words(self, c, Vector2((size.x - ww) * 0.5, ly), String(e.w), 9, Color(col, a))
			ly += 14.0



	func _three_right(cq: RtsConquest, f: Font, c: Font, b: float, start: float, y: float) -> void :
		var x: = size.x - 14.0
		var others: Array[int] = hud.others()
		for k in range(others.size() - 1, -1, -1):
			var t: int = others[k]
			var col: Color = hud._col(t)
			var gone: = not cq.in_it(t)
			var fig: = "OUT" if gone else str(roundi(cq.tickets[t]))
			var name: = String(Game.TEAM_NAME[clampi(t, 0, Game.TEAM_NAME.size() - 1)])
			var col_w: = maxf(maxf(Dossier.width(f, fig, 15), Dossier.width(c, name, 8)), 38.0)
			Dossier.words(self, f, Vector2(x, b - 2.0), fig, 15, 
				Dossier.MUTE if gone else (Dossier.WARN if cq.bleed[t] > 0.0 else Dossier.INK), true)
			Dossier.words(self, c, Vector2(x, b + 15.0), name, 8, Color(col, 0.5 if gone else 1.0), true)
			draw_line(Vector2(x - col_w, y), Vector2(x, y), Color(1, 1, 1, 0.1), 2.0)
			if not gone:
				draw_line(Vector2(x - col_w * clampf(cq.tickets[t] / start, 0.0, 1.0), y), Vector2(x, y), 
					Color(col, 0.85), 2.0)
			x -= col_w + 18.0


	func _flag(p, at: Vector2) -> void :
		var d: = ConquestHud.D
		var poly: = PackedVector2Array([at + Vector2(0.0, - d), at + Vector2(d, 0.0), at + Vector2(0.0, d), 
			at + Vector2( - d, 0.0)])
		var st: = SupplyNet.flag_state(int(p.holder), int(p.capture_team), float(p.capture_t), RtsConquest.CAPTURE_S)
		var team: = int(st[0])
		var h: = clampf(float(st[1]), 0.0, 1.0)
		draw_colored_polygon(poly, Color(0.0, 0.0, 0.0, 0.28))
		if team >= 0 and h > 0.02:
			var top: = at.y + d - 2.0 * d * h
			var clip: = PackedVector2Array([Vector2(at.x - d - 1.0, top), Vector2(at.x + d + 1.0, top), 
				Vector2(at.x + d + 1.0, at.y + d + 1.0), Vector2(at.x - d - 1.0, at.y + d + 1.0)])
			for part in Geometry2D.intersect_polygons(poly, clip):
				draw_colored_polygon(part, Color(hud._col(team), 0.92))
		var edge: = hud._col(int(p.holder))
		var closed: = poly.duplicate()
		closed.append(poly[0])
		draw_polyline(closed, Color(edge, 0.9 if int(p.holder) >= 0 else 0.55), 1.0, true)
		if p.contested():
			draw_line(at + Vector2(-4.0, - d - 4.0), at + Vector2(4.0, - d - 4.0), Color(Dossier.GOLD, 0.9), 1.5)


	func _chevron(at: Vector2, col: Color) -> void :
		draw_polyline(PackedVector2Array([at + Vector2(-3.5, -1.5), at, at + Vector2(3.5, -1.5)]), col, 1.4, true)
		draw_polyline(PackedVector2Array([at + Vector2(-3.5, 2.5), at + Vector2(0.0, 4.0), at + Vector2(3.5, 2.5)]), 
			Color(col, 0.6), 1.4, true)
