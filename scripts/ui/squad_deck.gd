class_name SquadDeck
extends "res://scripts/ui/squad_pips.gd"



























const LOOK: = preload("res://scripts/ui/hud_look.gd")
const ROWS: = preload("res://scripts/ui/hud_rows.gd")

const DW: = 362.0
const METER_H: = 26.0
const STEP_MAX: = 34.0
const STEP_MIN: = 22.0
const TEAM_GAP: = 18.0
const LINE: = 59.0
const RIDE_TILE: = 24.0

const ART: = Vector2(190.0, 104.0)

const ART_TOOL: = {&"rifles": CommandLayer.Tool.SQ_RIFLES, &"mg": CommandLayer.Tool.SQ_MG, &"at": CommandLayer.Tool.SQ_AT, 
	&"recon": CommandLayer.Tool.SQ_RECON, &"sappers": CommandLayer.Tool.SQ_SAPPERS, 
	&"manpads": CommandLayer.Tool.SQ_MANPADS, &"mortar": CommandLayer.Tool.SQ_MORTARS, 
	&"snipers": CommandLayer.Tool.SQ_SNIPERS, &"atgm": CommandLayer.Tool.SQ_ATGM, 
	&"support": CommandLayer.Tool.SQ_SUPPORT}

static var _arts: = {}


var _bar: PackedVector2Array = PackedVector2Array()
var _team_x1: PackedFloat32Array = PackedFloat32Array()
var _ammo_y: = -1.0
var _ord: Array = []
var _rows_y: = 0.0
var _disband: = Rect2()
var _art: Control = null



static func art_of(sq: Squad, men: Array) -> Texture2D:
	if sq == null or not is_instance_valid(sq):
		return null
	var fig: = UnitFigures.of_squad(sq, men)
	var f: = Game.faction_of(sq.team)
	var key: = "%s|%d|%d|%d" % [fig, f, int(Game.winter), int(Game.grass)]
	if not _arts.has(key):
		var path: = RtsSidebar.card_path(int(ART_TOOL.get(fig, CommandLayer.Tool.SQ_RIFLES)), f)
		_arts[key] = load(path) as Texture2D if path != "" and ResourceLoader.exists(path) else null
	return _arts[key]


func show_rows(s: Dictionary) -> void :
	if s == rows_st:
		return
	var was: = ROWS.card_height(rows_st)
	rows_st = s
	if not is_equal_approx(was, ROWS.card_height(rows_st)):
		_lay_out()
	else:
		_rparts = ROWS.card_parts(LOOK.PAD, _rows_y, DW - LOOK.PAD * 2.0, rows_st)
	queue_redraw()


func _lay_out() -> void :
	_pips.clear()
	_teams.clear()
	_bar.clear()
	_team_x1.clear()
	Dossier.type()
	var pad: float = LOOK.PAD
	var cw: = DW - pad * 2.0
	var pips: Array = vm.get("pips", [])

	var groups: Array = []
	var i: = 0
	while i < pips.size():
		var t: = int((pips[i] as Dictionary).get("team", 0))
		var first: = i
		while i < pips.size() and int((pips[i] as Dictionary).get("team", 0)) == t:
			i += 1
		groups.append([t, first, i - first])
	var n: = pips.size()
	var step: = STEP_MAX
	if n > 0:
		step = clampf(floorf((cw - TEAM_GAP * float(maxi(groups.size() - 1, 0))) / float(n)), STEP_MIN, STEP_MAX)
	var x: = pad
	var y: = pad + 1.0
	for g in groups:
		var first: int = g[1]
		var count: int = g[2]

		if x > pad and x + float(count) * step > pad + cw + 0.5:
			x = pad
			y += LINE
		var x0: = x
		for k in count:
			if x + step > pad + cw + 0.5 and x > pad:
				x = pad
				y += LINE
			_bar.append(Vector2(x, y + 15.0))
			_pips.append(Rect2(x - 3.0, y + 12.0, step - 2.0, 44.0))
			x += step
		_teams.append([int(g[0]), Rect2(x0 - 3.0, y - 2.0, 52.0, 13.0), first, count])
		_team_x1.append(x - step + 5.0)
		x += TEAM_GAP
	y += LINE if n > 0 else 0.0

	_ammo_y = -1.0
	_ord = []
	var am: Dictionary = vm.get("ammo", {})
	var ords: Dictionary = vm.get("orders", {})
	if not am.is_empty() or not ords.is_empty():
		_ammo_y = y + 4.0
		if not ords.is_empty():
			var wx: = pad
			for k in 2:
				var word: = String(CHIPS.WORDS[k])
				var w: = Dossier.width(Dossier.caps_font, word, 8) + 6.0 + Dossier.width(Dossier.caps_font, "OFF", 8)
				_ord.append(Rect2(wx - 2.0, _ammo_y + 20.0, w + 4.0, 14.0))
				wx += w + 16.0
		y = _ammo_y + 38.0
	_ride_y = -1.0
	if String(vm.get("ride", "")) != "":
		_ride_y = y
		y += RIDE_TILE + ROWS.GAP
	_ctl_y = y
	_rows_y = y
	_rparts = ROWS.card_parts(pad, y, cw, rows_st)
	var fire: = ROWS.fire_rect(_rparts)
	var half: = (cw - ROWS.GAP) * 0.5
	if fire.size.x > 0.0:
		y += ROWS.card_height(rows_st)
		_disband = Rect2(pad + half + ROWS.GAP, fire.position.y, half, ROWS.TILE_H)
	else:

		if not _rparts.is_empty():
			y += ROWS.card_height(rows_st) + ROWS.GAP
		_disband = Rect2(pad + half + ROWS.GAP, y, half, ROWS.TILE_H)
		y += ROWS.TILE_H
	_play_y = -1.0
	var hulls: Array = vm.get("hulls", [])
	_hulls_y = y + (8.0 if not hulls.is_empty() else 0.0)
	_foot_y = _hulls_y + HULL_H * float(hulls.size())
	custom_minimum_size = Vector2(DW, _foot_y + pad)
	update_minimum_size()
	_place_art()



func _place_art() -> void :
	var tex: Texture2D = vm.get("art") as Texture2D
	if tex == null:
		if _art != null:
			_art.visible = false
		return
	if _art == null:
		_art = _Art.new()
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art.show_behind_parent = true
		add_child(_art)
	_art.visible = true
	_art.position = Vector2(DW - ART.x - 1.0, 1.0)
	_art.size = ART
	_art.set_tex(tex)


func disband_rect() -> Rect2:
	return _disband


func standing_rect() -> Rect2:
	return Rect2()


func orders_rects() -> Array:
	return _ord


func ride_rect() -> Rect2:
	if _ride_y < 0.0:
		return Rect2()
	return Rect2(LOOK.PAD, _ride_y, DW - LOOK.PAD * 2.0, RIDE_TILE)


func _part_at(p: Vector2) -> int:
	for i in _pips.size():
		if _pips[i].has_point(p):
			return i
	for k in _teams.size():
		if (_teams[k][1] as Rect2).has_point(p) and _teams.size() > 1:
			return 400 + k
	var rid: int = ROWS.at(_rparts, p, rows_st)
	if rid >= 0:
		return 800 + rid
	var hulls: Array = vm.get("hulls", [])
	if p.y >= _hulls_y and p.y < _hulls_y + HULL_H * hulls.size():
		return 100 + int(floor((p.y - _hulls_y) / HULL_H))
	if ride_rect().size.x > 0.0 and ride_rect().has_point(p):
		return 700
	for k in _ord.size():
		if (_ord[k] as Rect2).has_point(p):
			return 600 + k
	if _disband.grow(2.0).has_point(p):
		return 300
	return -1


func _draw() -> void :
	if vm.is_empty():
		return
	Dossier.type()
	var e: = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	draw_set_transform(Vector2(0.0, roundf((1.0 - e) * Dossier.RISE)))
	LOOK.pane(self, Rect2(Vector2.ZERO, size))
	var pips: Array = vm.get("pips", [])
	_draw_meters(pips)
	_draw_ammo(pips)
	_draw_ride_tile()
	ROWS.draw(self, _rparts, rows_st, hover - 800 if hover >= 800 and hover < 2000 else -1)
	var hot_d: = hover == 300
	LOOK.tile(self, _disband, LOOK.HOT if hot_d else LOOK.QUIET)
	var dw: = Dossier.width(Dossier.caps_font, "DISBAND", 9)
	Dossier.words(self, Dossier.caps_font, Vector2(_disband.position.x + (_disband.size.x - dw) * 0.5, 
		_disband.position.y + _disband.size.y * 0.5 + 3.5), "DISBAND", 9, Dossier.WARN if hot_d else LOOK.QUIET_INK)
	_draw_hulls(size.x)


func _draw_meters(pips: Array) -> void :
	var words: Array = vm.get("pip_teams", [])
	for k in _teams.size():
		var tr: Rect2 = _teams[k][1]
		var t: = int(_teams[k][0])
		var word: = ""
		for tv in words:
			if int((tv as Dictionary).get("t", -1)) == t:
				word = String((tv as Dictionary).get("word", ""))
		if word == "":
			continue
		var hot: = hover == 400 + k
		var ww: = Dossier.words(self, Dossier.caps_font, Vector2(tr.position.x + 3.0, tr.position.y + 11.0), 
			fit_team(word, 96.0), 8, Color.WHITE if hot else LOOK.GOLD)
		var x0: = tr.position.x + 3.0 + ww + 7.0
		if k < _team_x1.size() and _team_x1[k] > x0 + 6.0:
			LOOK.hair(self, x0, _team_x1[k], tr.position.y + 7.5)
	for i in mini(pips.size(), _bar.size()):
		var p: Dictionary = pips[i]
		var at: = _bar[i]
		var hot: = hover == i
		if hot:
			draw_rect(_pips[i], Color(1.0, 1.0, 1.0, 0.07))
		var down: = bool(p.get("down", false))
		var f: = clampf(float(p.get("hp", 1.0)), 0.0, 1.0)
		var hc: Color = Dossier.BAD if down or f <= 0.3 else (Dossier.WARN if f <= 0.6 else Dossier.INK)
		draw_rect(Rect2(at.x, at.y, 5.0, METER_H), Color(0.0, 0.0, 0.0, 0.26))
		var fh: = maxf(METER_H * f, 2.0)
		draw_rect(Rect2(at.x, at.y + METER_H - fh, 5.0, fh), hc)
		if p.has("load"):
			var lf: = clampf(float(p.get("load", 1.0)), 0.0, 1.0)
			var band: = int(p.get("band", 0))
			var lh: = maxf(METER_H * lf, 1.0)
			draw_rect(Rect2(at.x + 7.0, at.y + METER_H - lh, 1.5, lh), AMMO.ink(band) if AMMO.low(band) else LOOK.GOLD)
		var tag: = String(p.get("tag", ""))
		var ink: Color = Dossier.BAD if down or f <= 0.3 else (LOOK.GOLD if bool(p.get("leads", false)) else Dossier.INK)
		if hot:
			ink = Color.WHITE
		Dossier.words(self, Dossier.caps_font, Vector2(at.x - 1.0, at.y + METER_H + 12.0), tag, 8, ink)
		if _flash > 0.0:
			var fa: = _flash / FLASH_S
			draw_rect(Rect2(at.x - 2.0, at.y - 4.0, 9.0, 1.5), Color(Dossier.WARN, fa * fa))



func _draw_ammo(pips: Array) -> void :
	if _ammo_y < 0.0:
		return
	var pad: float = LOOK.PAD
	var x1: = size.x - pad
	LOOK.hair(self, pad, x1, _ammo_y + 0.5)
	var b1: = _ammo_y + 16.0
	var b2: = _ammo_y + 31.0
	var one: Dictionary = pips[hover] if hover >= 0 and hover < pips.size() else {}
	if not one.is_empty():
		var x: = pad
		x += Dossier.words(self, Dossier.caps_font, Vector2(x, b1), String(one.get("rank", "")), 9, LOOK.QUIET_INK) + 6.0
		Dossier.words(self, Dossier.caps_font, Vector2(x, b1), String(one.get("name", "")).to_upper(), 10, Dossier.INK)
		Dossier.words(self, Dossier.caps_font, Vector2(x1, b1), String(one.get("cls", "")), 8, LOOK.QUIET_INK, true)
		var doing: = String(one.get("word", ""))
		if doing != "":
			Dossier.words(self, Dossier.caps_font, Vector2(pad, b2), doing, 8, 
				Dossier.tone_ink(int(one.get("tone", Dossier.Tone.QUIET))))
		return
	var am: Dictionary = vm.get("ammo", {})
	if not am.is_empty():
		var band: = int(am.get("band", 0))
		var lvl: = clampf((float(am.get("full", 0)) + float(am.get("frac", 0.0))) / maxf(float(am.get("n", 5)), 1.0), 0.0, 1.0)
		var x: = pad + Dossier.words(self, Dossier.caps_font, Vector2(pad, b1), "AMMO", 8, LOOK.QUIET_INK) + 10.0
		var bar_ink: Color = AMMO.ink(band) if AMMO.low(band) else Dossier.INK
		draw_rect(Rect2(x, b1 - 4.0, 96.0, 1.0), Color(1.0, 1.0, 1.0, 0.34))
		draw_rect(Rect2(x, b1 - 5.0, roundf(96.0 * lvl), 3.0), bar_ink)
		x += 106.0
		x += Dossier.words(self, Dossier.num_font, Vector2(x, b1 + 0.5), "%d%%" % int(round(lvl * 100.0)), 12, Dossier.INK) + 10.0

		var word: = String(AMMO.PRESERVING if bool((vm.get("orders", {}) as Dictionary).get("save", false)) and not AMMO.low(band)
			else AMMO.WORD[clampi(band, 0, AMMO.WORD.size() - 1)])
		if int(rows_st.get("rule", 0)) != 2:
			Dossier.words(self, Dossier.caps_font, Vector2(x, b1), word, 8, AMMO.ink(band) if AMMO.low(band) else LOOK.QUIET_INK)
		if bool(am.get("near", false)):
			Dossier.words(self, Dossier.caps_font, Vector2(x1, b2), "RESUPPLY IN REACH", 8, LOOK.GOLD, true)
	var ords: Dictionary = vm.get("orders", {})
	for k in _ord.size():
		var r: Rect2 = _ord[k]
		var on_k: bool = bool(ords.get("auto", true)) if k == 0 else bool(ords.get("save", false))
		var hot: = hover == 600 + k
		var wx: = r.position.x + 2.0
		wx += Dossier.words(self, Dossier.caps_font, Vector2(wx, b2), String(CHIPS.WORDS[k]), 8, 
			Color.WHITE if hot else LOOK.QUIET_INK) + 6.0
		Dossier.words(self, Dossier.caps_font, Vector2(wx, b2), "ON" if on_k else "OFF", 8, 
			Dossier.INK if on_k else LOOK.FAINT_INK)



func _draw_ride_tile() -> void :
	var rr: = ride_rect()
	if rr.size.x <= 0.0:
		return
	var hot: = hover == 700
	LOOK.tile(self, rr, LOOK.HOT if hot else LOOK.PLAIN)
	var txt: = String(vm.get("ride", ""))
	var k: Color = Color.WHITE if hot else LOOK.GOLD
	var tw: = Dossier.width(Dossier.caps_font, txt, 10)
	var x0: = rr.get_center().x - (tw + 16.0) * 0.5
	var my: = rr.position.y + rr.size.y * 0.5
	var up: = txt != "DISMOUNT"
	var gm: = Vector2(x0 + 5.0, my)
	draw_line(gm + Vector2(0.0, -4.5), gm + Vector2(0.0, 4.5), k, 1.3, true)
	var tip: = gm + Vector2(0.0, -4.5 if up else 4.5)
	var back: = 3.2 if up else -3.2
	draw_line(tip, tip + Vector2(-3.2, back), k, 1.3, true)
	draw_line(tip, tip + Vector2(3.2, back), k, 1.3, true)
	Dossier.words(self, Dossier.caps_font, Vector2(x0 + 16.0, my + 3.5), txt, 10, k)




class _Art:
	extends Control
	var tex: Texture2D = null

	const REGION: = Rect2(0.13, 0.185, 0.74, 0.489)

	const STRENGTH: = 0.55
	static var _mat: ShaderMaterial = null

	func set_tex(t: Texture2D) -> void :
		if _mat == null:
			var sh: = Shader.new()
			sh.code = "\nshader_type canvas_item;\nrender_mode unshaded;\nuniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0);\nuniform vec2 px = vec2(190.0, 104.0);\nuniform float corner = 6.0;\nuniform float keep = 0.22;\nuniform vec3 tone : source_color = vec3(1.0, 0.91, 0.77);\nuniform float strength = 0.55;\nvoid fragment() {\n\tvec2 l = (UV - region.xy) / region.zw;\n\tvec4 c = COLOR;\n\tfloat y = dot(c.rgb, vec3(0.299, 0.587, 0.114));\n\tvec3 g = mix(vec3(y) * tone, c.rgb, keep);\n\tfloat a = smoothstep(0.0, 0.6, l.x) * (1.0 - smoothstep(0.34, 1.0, l.y));\n\tvec2 p = l * px;\n\tvec2 q = p - vec2(px.x - corner, corner);\n\tif (q.x > 0.0 && q.y < 0.0) {\n\t\ta *= 1.0 - smoothstep(corner - 1.0, corner, length(q));\n\t}\n\tCOLOR = vec4(g, c.a * a * strength);\n}\n"






















			_mat = ShaderMaterial.new()
			_mat.shader = sh
			_mat.set_shader_parameter("region", Vector4(REGION.position.x, REGION.position.y, REGION.size.x, REGION.size.y))
			_mat.set_shader_parameter("strength", STRENGTH)
		material = _mat
		if t != tex:
			tex = t
			queue_redraw()

	func _draw() -> void :
		if tex == null:
			return
		_mat.set_shader_parameter("px", size)
		var ts: = tex.get_size()
		draw_texture_rect_region(tex, Rect2(Vector2.ZERO, size), Rect2(REGION.position * ts, REGION.size * ts))
