class_name ConsoleLook
extends RefCounted

















































const GLASS: = preload("res://scripts/ui/campaign_glass.gd")

static var _current: ConsoleLook = null


static var version: = 0



static func current() -> ConsoleLook:
	if _current == null:
		_current = ConsoleLook.new()
		version += 1
		_current.warm()
	return _current




static var _type: = {}





static func inter(weight: int, opsz: = 14, track: = 0.0, tnum: = false) -> Font:
	var key: = "%d|%d|%.1f|%d" % [weight, opsz, track, int(tnum)]
	if _type.has(key):
		return _type[key]
	var f: Font = Dossier.font(weight, opsz, track, tnum)
	_type[key] = f
	return f



static func thousands(n: int) -> String:
	var s: = str(absi(n))
	var out: = ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out





func warm() -> void :
	GLASS.warm()
	var chars: = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:;/-+()%×'…"
	for px in [FIG_PX, 10, 11, 12]:
		Dossier.num_font.get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	for px in [8, 9, 10, 11]:
		Dossier.caps_font.get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	for w in [600, 700]:
		for px in [8, 9, 10, 11]:
			radar_font(w).get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	if AutoBattlerPage._shade == null:
		AutoBattlerPage._shade = AutoBattlerPage._corner_shade()






static func draw_man(ci: CanvasItem, foot: Vector2, h: float, col: Color) -> void :
	var r: = h * 0.19
	ci.draw_circle(foot + Vector2(0.0, - h + r), r, col, true, -1.0, true)
	var w: = h * 0.4
	ci.draw_colored_polygon(PackedVector2Array([foot + Vector2( - w, 0.0), 
		foot + Vector2( - w * 0.8, - h * 0.4), foot + Vector2( - w * 0.32, - h * 0.55), 
		foot + Vector2(w * 0.32, - h * 0.55), foot + Vector2(w * 0.8, - h * 0.4), 
		foot + Vector2(w, 0.0)]), col)



class Painter:
	extends Control

	var paint: Callable

	func _init(fn: Callable = Callable()) -> void :
		paint = fn
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ready() -> void :
		resized.connect(queue_redraw)

	func _draw() -> void :
		if paint.is_valid():
			paint.call(self)







const DENSITY: = 0.84


static var OURS: Color:
	get: return GLASS.BLUE
static var THEIRS: Color:
	get: return GLASS.RED
static var OURS_LIT: = Color(0.5, 0.7, 0.98)
static var THEIRS_LIT: = Color(0.98, 0.5, 0.42)


const FIG_PX: = 17
const STRIP_H: = 48.0
const STRIP_PAD: = 15.0

const STRIP_FB: = 25.0


const CAT_GLYPH: = [&"defences", &"base", &"man", &"armour"]
const CAT_WORD: = ["DEFENCES", "BASE", "INFANTRY", "ARMOUR"]




func state_color(state: StringName) -> Color:
	match state:
		&"ok":
			return Dossier.MUTE
		&"bad":
			return Dossier.BAD
		&"town":
			return Dossier.DIM
	return Dossier.WARN




func network_words(total: int, built: int, live: int) -> Array:
	if total == 0:
		return ["NO BASE", &"warn"]
	if built == 0:
		return ["BASE GOING UP" if total == 1 else "%d BASES GOING UP" % total, &"warn"]
	if live < built:
		var cut: = built - live
		return ["%d BASE%s CUT OFF" % [cut, "" if cut == 1 else "S"], &"bad"]
	return ["%d BASE%s SUPPLIED" % [live, "" if live == 1 else "S"], &"ok"]



func panel_box() -> StyleBox:
	return StyleBoxEmpty.new()



func panel_gap() -> int:
	return 10



func curtain_color() -> Color:
	return Color(0.006, 0.008, 0.011, 0.74)





func build_header(sb: RtsSidebar) -> Control:
	var s: = RtsSidebar.Strip.new()
	s.name = "Stock"
	s.look = self
	s.custom_minimum_size = Vector2(0.0, STRIP_H)

	s.z_index = 4
	sb._strip = s
	return s


func strip_h() -> float:
	return STRIP_H



func strip_hit(s: RtsSidebar.Strip, p: Vector2) -> StringName:
	for k: StringName in s.hits:
		if (s.hits[k] as Rect2).has_point(p):
			return k
	return &""


func draw_strip(s: RtsSidebar.Strip) -> void :
	Dossier.type()
	var r: = Rect2(Vector2.ZERO, s.size)
	Dossier.glass(s, r, Dossier.GOLD, DENSITY)
	s.hits.clear()
	var fb: = STRIP_FB
	var x: = STRIP_PAD

	var hot: = s.hover == &"supply"
	var fw: = Dossier.words(s, Dossier.num_font, Vector2(x, fb), s.supply, FIG_PX, 
		Dossier.INK.lerp(Dossier.GOLD_HI, s.supply_flash * 0.7))
	var head: = fw

	if s.income != "":
		head += 5.0 + Dossier.words(s, Dossier.num_font, Vector2(x + head + 5.0, fb), s.income, 10, Dossier.DIM)
	if s.town != "":
		head += 5.0 + Dossier.words(s, Dossier.num_font, Vector2(x + head + 5.0, fb), s.town, 10, 
			Dossier.DIM)
	var word: = "SUPPLY" if s.net_words == "" else s.net_words
	var wink: Color = (Dossier.DIM if hot else Dossier.MUTE) if s.net_words == ""\
	else state_color(s.net_state)
	var ww: = Dossier.words(s, Dossier.caps_font, Vector2(x, fb + 13.0), word, 9, wink)
	var gw: = maxf(head, ww)
	s.hits[&"supply"] = Rect2(x - 8.0, 4.0, gw + 16.0, r.size.y - 8.0)
	x += gw + 15.0


	if s.on:
		GLASS.tick(s, x - 8.0, fb + 6.0, 16.0)
		var low: = s.men < 2.0
		var dry: = s.men < 1.0
		var ink: Color = Dossier.BAD if dry else (Dossier.WARN if low else Dossier.INK)
		var shown: = s.men if s._shown < 0.0 else s._shown
		var fig: = str(int(floor(shown + 0.001)))
		var nw: = Dossier.words(s, Dossier.num_font, Vector2(x, fb), fig, FIG_PX, 
			ink.lerp(Dossier.GOLD_HI, s._flash * 0.7))
		var mhead: = nw
		if s.pts_rate > 0.05:
			var pr: = "+%d/MIN" % roundi(s.pts_rate) if absf(s.pts_rate - roundf(s.pts_rate)) < 0.05\
			else "+%.1f/MIN" % s.pts_rate
			mhead += 5.0 + Dossier.words(s, Dossier.num_font, Vector2(x + nw + 5.0, fb), pr, 10, 
				Dossier.DIM)
		var mw: = Dossier.words(s, Dossier.caps_font, Vector2(x, fb + 13.0), "MEN", 9, 
			Dossier.DIM if s.hover == &"men" else Dossier.MUTE)
		var span: = maxf(maxf(mhead, mw), 46.0)
		var gy: = fb + 18.5
		s.draw_line(Vector2(x, gy), Vector2(x + span, gy), Color(1.0, 1.0, 1.0, 0.1), 1.0)
		var k: = clampf(shown / maxf(s.cap, 1.0), 0.0, 1.0)
		if k > 0.0:
			s.draw_line(Vector2(x, gy), Vector2(x + span * k, gy), 
				Color(ink if (low or dry) else Dossier.DIM, 0.9), 2.0)
		s.hits[&"men"] = Rect2(x - 8.0, 4.0, span + 16.0, r.size.y - 8.0)
		x += span + 15.0


	if not s.pts.is_empty():


		var room: = r.size.x - STRIP_PAD - 4.0 - (x + 12.0)
		var step: = clampf(room / maxf(float(s.pts.size() - 1), 1.0), 9.0, 19.0)
		var px0: = r.size.x - STRIP_PAD - step * float(s.pts.size() - 1) - 4.0
		GLASS.tick(s, px0 - 15.0, fb + 6.0, 16.0)
		for i in s.pts.size():
			var p: Array = s.pts[i]
			var m: = Vector2(px0 + step * float(i), fb - 5.5)
			var holder: = int(p[0])
			var taker: = int(p[1])
			var fought: = bool(p[2]) or (taker >= 0 and taker != holder)
			var col: Color = Dossier.FAINT
			if holder >= 0:
				col = OURS if holder == s.team else THEIRS

				if Game.three_sides and holder != s.team:
					col = (Game.TEAM_ACCENT[clampi(holder, 0, Game.TEAM_ACCENT.size() - 1)] as Color).lerp(Color.WHITE, 0.15)
			var d: = minf(4.6, step * 0.42)
			var dia: = PackedVector2Array([m + Vector2(0, - d), m + Vector2(d, 0), m + Vector2(0, d), 
				m + Vector2( - d, 0)])
			if holder >= 0:
				s.draw_colored_polygon(dia, Color(col, 0.85))
			var edge: = dia.duplicate()
			edge.append(dia[0])
			s.draw_polyline(edge, Dossier.WARN if fought else Color(col, 0.95), 1.2, true)
			var letter: String = String(p[3]) if p.size() > 3 else String(["A", "B", "C"][mini(i, 2)])
			Dossier.words(s, Dossier.caps_font, Vector2(m.x - Dossier.width(Dossier.caps_font, 
				letter, 8) * 0.5, fb + 13.0), letter, 8, Dossier.WARN if fought else Dossier.MUTE)
		s.hits[&"points"] = Rect2(px0 - 10.0, 4.0, r.size.x - px0 + 6.0, r.size.y - 8.0)

	var tag: Array = []
	var tag_x: = 0.0
	match s.hover:
		&"supply":
			tag = [s.net_all if s.net_all != "" else "SUPPLY"]
			if s.income != "":
				tag.append("%s A MINUTE FROM YOUR BASES" % s.income.trim_suffix("/MIN"))
			if s.town != "":
				tag.append("%s ON EVERY LOAD" % s.town)
		&"men":
			tag = ["MANPOWER %d / %d" % [int(s.men), int(s.cap)]]
			if s.rate > 0.05:
				tag.append("+%.1f A MINUTE" % s.rate)
			tag_x = (s.hits[&"men"] as Rect2).position.x if s.hits.has(&"men") else 0.0
		&"points":
			var ours: = 0
			for p in s.pts:
				if int(p[0]) == s.team:
					ours += 1
			tag = ["CAPTURE POINTS", "%d HELD" % ours]
			var each: = roundi(maxf(RtsSettings.i().mp_point_bonus, 0.0)) if s.pays else 0
			if each > 0:
				tag.append("+%d MEN A MINUTE EACH" % each)
			var tw: = 22.0
			for w in tag:
				tw += Dossier.width(Dossier.caps_font, String(w), 9) + 12.0
			tag_x = maxf(s.size.x - tw, 0.0)
	if not tag.is_empty():
		GLASS.tag(s, Vector2(tag_x, r.size.y + 6.0), tag, Dossier.INK)





func radar_host_h() -> float:
	if HUD_LOOK.on:
		return ceilf((float(RtsSidebar.PANEL_W) - 2.0) * TABLE_KY + TABLE_HEAD + TABLE_SLAB + 8.0)
	return float(RtsSidebar.PANEL_W)


func radar_host_box() -> StyleBox:
	return StyleBoxEmpty.new()




func tabs_h() -> float:
	return 34.0


func tabs_gap() -> int:
	return 6





func dress_tab(_sb: RtsSidebar, b: Button, cat: int) -> void :
	b.text = ""
	b.custom_minimum_size.y = tabs_h()
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var p: = Painter.new(_paint_tab.bind(b, cat))
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p.z_index = 4
	b.add_child(p)
	b.mouse_entered.connect(p.queue_redraw)
	b.mouse_exited.connect(p.queue_redraw)
	b.toggled.connect( func(_on: bool) -> void : p.queue_redraw())


func _paint_tab(c: Control, b: Button, cat: int) -> void :
	var r: = Rect2(Vector2.ZERO, c.size)
	var on: = b.button_pressed
	var hot: = b.is_hovered() and not b.disabled
	Dossier.tab_glass(c, r, on or hot)
	if on:
		c.draw_rect(Rect2(r.position.x + 10.0, r.end.y - 2.0, r.size.x - 20.0, 2.0), 
			Color(Dossier.INK, 0.9))
	var col: Color = Dossier.INK if on else (Dossier.DIM if hot else Dossier.MUTE)
	GLASS.glyph(c, CAT_GLYPH[cat], r.get_center() + Vector2(0.5, -0.5), 8.0, col, 1.4)
	if hot:
		GLASS.tag(c, Vector2(0.0, r.end.y + 5.0), [CAT_WORD[cat]], Dossier.INK)





func bay_pad() -> Vector4:
	return Vector4(10, 10, 10, 10)


func bay_box() -> StyleBox:
	var b: = StyleBoxEmpty.new()
	var m: = bay_pad()
	b.content_margin_left = m.x
	b.content_margin_top = m.y
	b.content_margin_right = m.z
	b.content_margin_bottom = m.w
	return b



func dress_bay(_sb: RtsSidebar, bay: Control) -> void :
	bay.draw.connect( func() -> void :
		Dossier.glass(bay, Rect2(Vector2.ZERO, bay.size), Dossier.GOLD, DENSITY))




func dress_scroll(scroll: ScrollContainer) -> void :
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER


func card_cols() -> int:
	return 3



func card_h() -> float:
	var m: = bay_pad()
	var w: = (float(RtsSidebar.PANEL_W) - m.x - m.z - float(card_gap()) * float(card_cols() - 1))\
	/ float(card_cols())
	return floorf(w * 424.0 / 512.0)


func card_gap() -> int:
	return 6


static var _photo_shader: Shader = null





func dress_card(card: RtsSidebar.ProductionCard) -> void :
	card.custom_minimum_size = Vector2(0.0, card_h())
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for c: Control in [card._image, card._clock]:
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _photo_shader == null:
		_photo_shader = Shader.new()
		_photo_shader.code = AutoBattlerPage.PHOTO_SHADER
	var m: = ShaderMaterial.new()
	m.shader = _photo_shader
	m.set_shader_parameter("cut", Dossier.CUT - 1.0)
	card._image.material = m
	for state in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		card.add_theme_stylebox_override(state, StyleBoxEmpty.new())



func update_card(card: RtsSidebar.ProductionCard) -> void :
	card._face.queue_redraw()
	card._clock.queue_redraw()





func _tone(card: RtsSidebar.ProductionCard, hot: bool) -> void :
	var m: = card._image.material as ShaderMaterial
	if m == null:
		return
	var on: = card.has_queue or card.state == "current"
	var pick: = 0.32 if on else (0.25 if hot else 0.0)
	var lift: = (0.12 if hot else 0.0) + (0.06 if on else 0.0)
	if not card.ok and not card.has_queue:
		lift -= 0.18 if card.why == "CAN'T AFFORD" else 0.36
	m.set_shader_parameter("px", card._image.size)
	m.set_shader_parameter("pick", pick)
	m.set_shader_parameter("lift", lift)


func draw_card(face: Control, card: RtsSidebar.ProductionCard) -> void :
	Dossier.type()
	var size: = face.size
	var hot: = card.is_hovered()
	_tone(card, hot)


	if card.texture == null:
		face.draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.06, 0.07, 0.86))
		var cat: = int(CommandLayer.TOOL_CAT[card.tool]) if card.tool >= 0\
		and card.tool < CommandLayer.TOOL_CAT.size() else -1
		if cat >= 0 and cat < CAT_GLYPH.size():
			GLASS.glyph(face, CAT_GLYPH[cat], Vector2(size.x * 0.5, size.y * 0.46), 13.0, 
				Color(Dossier.MUTE, 0.55), 1.6)
	var on: = card.has_queue or card.state == "current"
	if on:
		AutoBattlerPage.hairline(face, size.x)


	if CommandLayer.is_free_tool(card.tool):
		var fw: = Dossier.width(Dossier.num_font, "FREE", 12)
		face.draw_texture_rect(AutoBattlerPage._shade, Rect2(0.0, 0.0, fw + 44.0, 34.0), false)
		Dossier.words(face, Dossier.num_font, Vector2(7.0, 17.0), "FREE", 12, Dossier.INK)
	elif card.cost > 0 or card.men > 0:
		var sup: = thousands(card.cost) if card.cost > 0 else ""
		var men: = str(card.men) if card.men > 0 else ""
		var sw: = Dossier.width(Dossier.num_font, sup, 12) + (19.0 if sup != "" else 0.0)
		var mw: = Dossier.width(Dossier.num_font, men, 12) + (14.0 if men != "" else 0.0)
		face.draw_texture_rect(AutoBattlerPage._shade, Rect2(0.0, 0.0, sw + mw + 44.0, 34.0), false)
		var b: = 17.0

		var short_sup: = card.why == "CAN'T AFFORD" or card.short_supply
		var short_men: = card.why.contains("MEN") or card.why.contains("MANPOWER")
		var x: = 7.0
		if sup != "":
			var si: Color = Dossier.WARN if short_sup else Dossier.INK
			x += Dossier.words(face, Dossier.num_font, Vector2(x, b), sup, 12, si) + 4.0
			GLASS.glyph(face, &"crate", Vector2(x + 4.0, b - 4.0), 3.6, Color(si, 0.8), 1.1)
			x += 15.0
		if men != "":
			var mi: Color = Dossier.WARN if short_men else Dossier.INK
			x += Dossier.words(face, Dossier.num_font, Vector2(x, b), men, 12, mi) + 3.0
			draw_man(face, Vector2(x + 3.5, b), 8.5, Color(mi, 0.8))

	if card.has_queue and card.queued_count > 1:
		var m: = _ring_at(size)
		var t: = "×%d" % card.queued_count
		var tw: = Dossier.width(Dossier.num_font, t, 12)
		GLASS.band(face, Rect2(m.x + RING_R + 1.5, m.y - 8.0, tw + 10.0, 16.0), 0.8, 
			Color(0, 0, 0, 0), 16.0)
		Dossier.words(face, Dossier.num_font, Vector2(m.x + RING_R + 7.5, m.y + 4.5), t, 12, Dossier.INK)


	if card.roll != "":
		Dossier.words(face, Dossier.time_font, Vector2(size.x - 7.0, 17.0), 
			card.roll.replace(" OF ", "/"), 9, Dossier.DIM, true)


	var foot: = size.y - 8.0
	var warn: = hot and card.why != "" and not card.has_queue
	var waiting: = card.state == "paused"
	var word: = card.why if warn else ("WAITING" if waiting and hot else card.label)
	var ink: Color = Dossier.WARN if (warn or (waiting and hot)) else\
	(Dossier.INK if hot or on else (Dossier.DIM if card.ok else Dossier.FAINT))
	var right: = ""
	if hot and card.has_queue and card.seconds > 0 and not waiting:
		right = GLASS.clock(float(card.seconds))
	var rw: = Dossier.width(Dossier.time_font, right, 9) + 6.0 if right != "" else 0.0
	var room: = size.x - 12.0 - rw


	var px: = 9 if Dossier.width(Dossier.caps_font, word, 9) <= room else 8
	var lines: = _foot_lines(word, px, room)
	for i in lines.size():
		Dossier.words(face, Dossier.caps_font, Vector2(7.0, foot - 10.0 * float(lines.size() - 1 - i)), 
			Dossier.fit(Dossier.caps_font, String(lines[i]), px, room), px, ink)
	if right != "":
		Dossier.words(face, Dossier.time_font, Vector2(size.x - 7.0, foot), right, 9, Dossier.MUTE, true)




static func _foot_lines(word: String, px: int, room: float) -> Array:
	if Dossier.width(Dossier.caps_font, word, px) <= room or not word.contains(" "):
		return [word]
	var best: = -1
	var mid: = word.length() / 2
	for i in word.length():
		if word[i] == " " and (best < 0 or absi(i - mid) < absi(best - mid)):
			best = i
	return [word.substr(0, best), word.substr(best + 1)]



const RING_R: = 8.0


static func _ring_at(size: Vector2) -> Vector2:
	return Vector2(roundf(size.x * 0.5), roundf(size.y * 0.5) + 1.0)





func draw_clock(clock: Control, amount: float, queued: bool, running: bool) -> void :
	var card: = clock.get_parent() as RtsSidebar.ProductionCard
	if card == null or not card.has_queue:
		return
	var m: = _ring_at(clock.size)
	if queued:
		GLASS.ring(clock, m, RING_R, amount, not running, 1.0)
	else:
		GLASS.ring(clock, m, RING_R, 0.0, false, 1.0)





func tuck_overlap() -> float:
	return -8.0


func tuck_box(_state: String) -> StyleBox:
	return StyleBoxEmpty.new()



func draw_tuck(tab: Button, tucked: bool, hot: bool) -> void :
	var r: = Rect2(Vector2.ZERO, tab.size)
	Dossier.tab_glass(tab, r, hot)
	GLASS.chevron(tab, r.get_center() + Vector2(0.5, 0.0), Vector2(-1.0 if tucked else 1.0, 0.0), 
		4.0, Dossier.INK if hot else Dossier.MUTE, 1.4)






func field_radar_box() -> StyleBox:
	return StyleBoxEmpty.new()


func dress_field_radar(_plate: Control) -> void :
	pass







static var RADAR_DARK: = Color(0.055, 0.063, 0.075)
static var RADAR_MAP: = Color(0.69, 0.72, 0.76, 1.0)
static var RADAR_MAP_INNER: = Color(1.0, 1.0, 1.0, 0.0)
static var RADAR_EDGE: = Color(1.0, 1.0, 1.0, 0.72)
static var RADAR_EDGE_DIM: = Color(RADAR_DARK, 0.22)
static var RADAR_GRID: = Color(RADAR_DARK, 0.0)
static var RADAR_GRID_MAJOR: = Color(RADAR_DARK, 0.0)
static var RADAR_ROAD: = Color(RADAR_DARK, 0.26)
static var RADAR_ROAD_MAJOR: = Color(RADAR_DARK, 0.4)
static var RADAR_BUILDING: = Color(RADAR_DARK, 0.62)
static var RADAR_BUILDING_EDGE: = Color(RADAR_DARK, 0.0)
static var RADAR_OBJECTIVE: = Color(0.64, 0.47, 0.1, 0.95)
static var RADAR_FRIEND: = Color(0.16, 0.38, 0.74)
static var RADAR_LIVE: = Color(0.16, 0.38, 0.74, 0.78)
static var RADAR_CUT: = Color(RADAR_DARK, 0.45)
static var RADAR_ENEMY: = Color(0.78, 0.22, 0.16)
static var RADAR_AMBER: = Color(0.72, 0.42, 0.06)
static var RADAR_TEXT: = Color(RADAR_DARK, 0.95)
static var RADAR_TEXT_DIM: = Color(RADAR_DARK, 0.56)
static var RADAR_CAMERA: = Color(1.0, 1.0, 1.0)
static var RADAR_PULSE: = Color(1.0, 1.0, 1.0, 0.9)
static var RADAR_NOISE: = Color(RADAR_DARK, 0.0)
static var RADAR_VEIL: = Color(0.03, 0.035, 0.045, 0.52)
static var RADAR_BONUS: = Color(RADAR_DARK, 0.7)




static func ui_look_changed() -> void :
	version += 1




func radar_palette() -> Dictionary:


	if HUD_LOOK.on:
		return {
			"map": RADAR_MAP, 
			"map_inner": RADAR_MAP_INNER, 
			"edge": RADAR_EDGE, 
			"edge_dim": RADAR_EDGE_DIM, 
			"grid": RADAR_GRID, 
			"grid_major": RADAR_GRID_MAJOR, 
			"road": RADAR_ROAD, 
			"road_major": RADAR_ROAD_MAJOR, 
			"building": RADAR_BUILDING, 
			"building_edge": RADAR_BUILDING_EDGE, 
			"objective": RADAR_OBJECTIVE, 
			"friend": RADAR_FRIEND, 
			"live": RADAR_LIVE, 
			"cut": RADAR_CUT, 
			"enemy": RADAR_ENEMY, 
			"amber": RADAR_AMBER, 
			"text": RADAR_TEXT, 
			"text_dim": RADAR_TEXT_DIM, 
			"camera": RADAR_CAMERA, 
			"pulse": RADAR_PULSE, 
			"noise": RADAR_NOISE, 
			"veil": RADAR_VEIL, 
			"bonus": RADAR_BONUS, 
		}
	var ink: = Dossier.INK
	return {


		"map": Color(0.075, 0.088, 0.1, 0.76), 
		"map_inner": Color(1.0, 1.0, 1.0, 0.0), 
		"edge": Color(ink, 0.55), 
		"edge_dim": Color(ink, 0.18), 
		"grid": Color(ink, 0.0), 
		"grid_major": Color(ink, 0.0), 
		"road": Color(ink, 0.22), 
		"road_major": Color(ink, 0.34), 
		"building": Color(ink, 0.26), 
		"building_edge": Color(ink, 0.1), 
		"objective": Color(Dossier.GOLD, 0.9), 
		"friend": OURS_LIT, 
		"live": Color(OURS_LIT, 0.75), 
		"cut": Color(Dossier.FAINT, 0.8), 
		"enemy": THEIRS_LIT, 
		"amber": Dossier.WARN, 
		"text": ink, 
		"text_dim": Dossier.MUTE, 
		"camera": ink, 
		"pulse": Color(ink, 0.85), 
		"noise": Color(ink, 0.0), 
		"veil": Color(0.01, 0.012, 0.016, 0.58), 
		"bonus": Dossier.DIM, 
	}


func radar_font(weight: int) -> Font:
	return inter(clampi(weight, 100, 900), 14, 0.6 if weight >= 600 else 0.0)





func radar_clip() -> bool:
	return true


func radar_round(_r: RtsRadar) -> bool:
	return false



const RADAR_INSET: = 9.0





const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")

const MAP_PHOTO: = preload("res://scripts/ui/map_photo.gd")

static var PHOTO_TINT: = Color(0.92, 0.95, 1.0)
const TABLE_KY: = 0.6
const TABLE_SLAB: = 10.0

const TABLE_HEAD: = 22.0



static func table(r: RtsRadar) -> bool:
	return HUD_LOOK.on and r != null and not r.expanded



func radar_map_rect(r: RtsRadar) -> Rect2:


	if table(r):
		var tw: = r.size.x - 2.0
		return Rect2(Vector2(1.0, TABLE_HEAD), Vector2(tw, tw * TABLE_KY))
	var d: = minf(r.size.x, r.size.y) - RADAR_INSET * 2.0
	return Rect2(Vector2((r.size.x - d) * 0.5, (r.size.y - d) * 0.5), Vector2(d, d))




const TACTICAL_HEAD: = 34.0
const TACTICAL_PAD: = 16.0


func radar_expanded_rect(r: RtsRadar) -> Rect2:
	var d: = maxf(minf(r.size.x - 160.0, r.size.y - 90.0 - TACTICAL_HEAD), 1.0)
	return Rect2(Vector2((r.size.x - d) * 0.5, (r.size.y - d + TACTICAL_HEAD) * 0.5), Vector2(d, d))



func _tactical_glass(map: Rect2) -> Rect2:
	return Rect2(map.position - Vector2(TACTICAL_PAD, TACTICAL_PAD + TACTICAL_HEAD), 
		map.size + Vector2(TACTICAL_PAD * 2.0, TACTICAL_PAD * 2.0 + TACTICAL_HEAD))



func radar_close_rect(r: RtsRadar) -> Rect2:
	if not r.expanded:
		return Rect2()
	var g: = _tactical_glass(r._map_rect())
	return Rect2(g.end.x - 40.0, g.position.y + 4.0, 30.0, 28.0)




func radar_compact_zoom(r: RtsRadar) -> float:
	return 0.69 if r.follow_view else 0.97







const SHROUD_LIFT: = 0.52
static var _shroud_shader: Shader = null


func radar_shroud_material() -> Material:
	if _shroud_shader == null:
		_shroud_shader = Shader.new()
		_shroud_shader.code = "\nshader_type canvas_item;\nrender_mode blend_mul;\nuniform float floor_l = 0.25;\nuniform float lift = 0.52;\nvoid fragment() {\n\tfloat k = clamp((texture(TEXTURE, UV).r - floor_l) / (1.0 - floor_l), 0.0, 1.0);\n\tCOLOR = vec4(vec3(mix(lift, 1.0, k)), 1.0);\n}\n"









	var m: = ShaderMaterial.new()
	m.shader = _shroud_shader
	m.set_shader_parameter("floor_l", FogShroud.FLOOR)
	m.set_shader_parameter("lift", SHROUD_LIFT)
	return m



func radar_fog_outside() -> bool:
	return false



func draw_radar_base(r: RtsRadar, cv: CanvasItem, outer: Rect2, map: Rect2) -> void :
	if table(r):

		var hh: float = r._half
		var top: = PackedVector2Array()
		for c: Vector2 in [Vector2( - hh, - hh), Vector2(hh, - hh), Vector2(hh, hh), Vector2( - hh, hh)]:
			top.append(r._world_to_map(c))


		var area: = 0.0
		for i in 4:
			area += top[i].cross(top[(i + 1) % 4])
		if absf(area) < 4.0:
			return
		for s: Array in [[16.0, Color(0.0, 0.0, 0.0, 0.1)], [13.0, Color(0.0, 0.0, 0.0, 0.14)], 
				[TABLE_SLAB, Color(0.063, 0.071, 0.082)], [TABLE_SLAB * 0.65, Color(0.118, 0.129, 0.149)], 
				[TABLE_SLAB * 0.3, Color(0.18, 0.196, 0.22)]]:
			var low: = PackedVector2Array()
			for p in top:
				low.append(p + Vector2(0.0, float(s[0])))
			cv.draw_colored_polygon(low, s[1])



		var photo: Texture2D = MAP_PHOTO.for_game(r.game)
		if photo != null:
			cv.draw_polygon(top, PackedColorArray([PHOTO_TINT, PHOTO_TINT, PHOTO_TINT, PHOTO_TINT]), 
				PackedVector2Array([Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)]), photo)
		else:
			cv.draw_colored_polygon(top, r.COL_MAP)
			MAP_PHOTO.later(r.game)
		var ring: = top.duplicate()
		ring.append(top[0])
		cv.draw_polyline(ring, r.COL_EDGE, 1.0, true)
		return
	var g: = _tactical_glass(map) if r.expanded else outer
	Dossier.glass(cv, g, Dossier.GOLD, DENSITY)
	cv.draw_rect(map, r.COL_MAP, true)
	cv.draw_rect(map.grow(0.5), Color(1.0, 1.0, 1.0, 0.06), false, 1.0)



func draw_radar_scan(_r: RtsRadar, _cv: CanvasItem, _map: Rect2) -> void :
	pass



func draw_radar_camera(r: RtsRadar, cv: CanvasItem, poly: PackedVector2Array) -> void :
	if HUD_LOOK.on:

		cv.draw_colored_polygon(poly, Color(1.0, 1.0, 1.0, 0.14))
		var wr: = poly.duplicate()
		wr.append(poly[0])
		cv.draw_polyline(wr, Color(1.0, 1.0, 1.0, 0.95), 1.3, true)
		return
	var col: Color = r.COL_CAMERA
	cv.draw_colored_polygon(poly, Color(col, 0.035))
	var ring: = poly.duplicate()
	ring.append(poly[0])
	cv.draw_polyline(ring, Color(col, 0.62), 1.0, true)




func draw_radar_bezel(r: RtsRadar, cv: CanvasItem, _outer: Rect2, _map: Rect2) -> void :
	if not r.expanded:
		return
	var c: = radar_close_rect(r)
	GLASS.glyph(cv, &"close", c.get_center(), 4.5, Dossier.INK if r.close_hot else Dossier.MUTE, 1.4)
