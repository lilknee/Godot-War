class_name AutoBattlerPage
extends Control




































signal start_pressed(spectate: bool)

signal back_pressed()


const MARGIN: = 72.0
const TITLE_Y: = 92.0
const PANEL_Y: = 120.0
const PANEL_GAP: = 48.0
const PAD: = 24.0


const COLS: = 6
const CARD_GAP: = 10.0

const CARD_ASPECT: = 424.0 / 512.0
const BUTTON: = Vector2(204.0, 50.0)
const FOOT_Y: = 800.0

const PULSE: = 0.22
const WARN_FOR: = 0.9

const ARRIVE: = 0.2

const SIDE_WORD: = ["YOUR ARMY", "ENEMY ARMY"]















const PHOTO_SHADER: = "\nshader_type canvas_item;\nrender_mode unshaded;\nuniform float pick = 0.0;\nuniform float lift = 0.0;\nuniform vec2 px = vec2(124.0, 103.0);\nuniform float cut = 9.0;\nvoid fragment() {\n\tvec4 c = COLOR;\n\tvec2 p = UV * px;\n\t// The cut top-right corner, the glass's.\n\tfloat a = step(p.x, px.x - cut + p.y);\n\t// A cut-out has a clear corner somewhere (the engineer's tank runs off the top right); a\n\t// photograph has none.\n\tfloat open = 1.0 - step(0.5, min(min(texture(TEXTURE, vec2(0.004, 0.004)).a,\n\t\ttexture(TEXTURE, vec2(0.996, 0.004)).a), min(texture(TEXTURE, vec2(0.004, 0.996)).a,\n\t\ttexture(TEXTURE, vec2(0.996, 0.996)).a)));\n\tif (open > 0.5) {\n\t\t// The glass, and the pool of light the unit stands in.\n\t\tvec3 glass = mix(vec3(0.074, 0.078, 0.084), vec3(0.020, 0.022, 0.026),\n\t\t\tsmoothstep(0.0, 1.0, UV.y));\n\t\tfloat pool = 1.0 - smoothstep(0.0, 0.62, length((UV - vec2(0.5, 0.70)) * vec2(1.0, 2.2)));\n\t\tglass += vec3(1.0, 0.88, 0.70) * pool * pool * (0.07 + 0.05 * max(lift, 0.0));\n\t\t// The unit in the dossier's champagne, its own colour coming up as it is picked; its\n\t\t// shadow is black at the shadow's depth, the glass under it darker.\n\t\tfloat y = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));\n\t\tvec3 toned = pow(vec3(y), vec3(1.12)) * vec3(1.0, 0.91, 0.77) * 0.86;\n\t\tvec3 unit = mix(toned, c.rgb, clamp(0.28 + pick * 0.72, 0.0, 1.0));\n\t\tvec3 col = mix(glass, unit, c.a) * (1.0 + lift);\n\t\t// Darker toward the foot, where the name is set.\n\t\tcol *= 1.0 - smoothstep(0.58, 1.0, UV.y) * 0.5;\n\t\tCOLOR = vec4(col, a);\n\t} else {\n\t\tfloat y = dot(c.rgb, vec3(0.299, 0.587, 0.114));\n\t\tvec3 toned = vec3(y) * vec3(1.0, 0.93, 0.80) * 0.56;\n\t\tvec3 col = mix(toned, c.rgb, pick);\n\t\tcol *= 1.0 + lift;\n\t\t// Darker toward the foot, where the name is set, and a breath at the top.\n\t\tfloat foot = smoothstep(0.42, 1.0, UV.y);\n\t\tcol *= 1.0 - foot * 0.62;\n\t\tcol *= 1.0 - (1.0 - smoothstep(0.0, 0.16, UV.y)) * 0.18 * (1.0 - pick);\n\t\tCOLOR = vec4(col, c.a * a);\n\t}\n}\n"















































const MAP_CARD: = Vector2(166.0, 64.0)




static var SCRIM: = Color(0.01, 0.013, 0.017)
const SCRIM_STOPS: = [[0.0, 0.86], [0.17, 0.52], [0.8, 0.5], [1.0, 0.9]]

var battle: AutoBattle = null

var lobby_mode: = false

var _cards: Array = [[], []]
var _tabs: Array = [null, null]
var _clear: Array = [null, null]
var _map: _MapTabs = null
var _play: _GlassButton = null
var _watch: _GlassButton = null
var _back: _TextButton = null

var _lab: _GlassButton = null

var _panel: Array = [Rect2(), Rect2()]
var _inf_y: = 0.0
var _veh_y: = 0.0
var _foot_y: = 0.0

var _warn: Array = [0.0, 0.0]


var _net_role: = 0
var _versus: = false

var _arrive: = ARRIVE

static var _textures: = {}
static var _photo_shader: Shader = null
static var _scrim: ImageTexture = null

static var _shade: ImageTexture = null
static var _title_font: Font = null
static var _tab_font: Font = null
static var _eyebrow_font: Font = null


func _ready() -> void :


	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	Dossier.type()
	if _title_font == null:
		_title_font = MenuStyle.font(680, 32, 3.0)
		_tab_font = MenuStyle.font(640, 14, 1.8)
		_eyebrow_font = MenuStyle.font(600, 14, 3.0)
	if battle == null:
		battle = AutoBattle.load_saved()
	if _scrim == null:
		_scrim = _ramp()
		_shade = _corner_shade()

	for side in 2:
		var tabs: = _FactionTabs.new()
		tabs.page = self
		tabs.side = side
		add_child(tabs)
		_tabs[side] = tabs
		var clear: = _TextButton.new()
		clear.word = "CLEAR"
		clear.pressed.connect(_on_clear.bind(side))
		add_child(clear)
		_clear[side] = clear

	_map = _MapTabs.new()
	_map.page = self
	add_child(_map)

	_back = _TextButton.new()
	_back.word = "BACK"
	_back.chevron = true
	_back.pressed.connect( func() -> void : back_pressed.emit())
	add_child(_back)

	_watch = _GlassButton.new()
	_watch.word = "SPECTATE"
	_watch.pressed.connect( func() -> void : _start(true))
	add_child(_watch)
	_play = _GlassButton.new()
	_play.word = "PLAY"
	_play.primary = true
	_play.pressed.connect( func() -> void : _start(false))
	add_child(_play)




	_lab = _GlassButton.new()
	_lab.name = "SimLabButton"
	_lab.word = "SIMULATION LAB"
	_lab.tooltip_text = "AI against AI, round after round, with its numbers on the screen. The CQB lab: a breach on every kind of building. The skirmish lab: the general against the general, match after match."
	_lab.pressed.connect( func() -> void :
		load("res://scripts/modes/sim_lab.gd").choose(self))
	add_child(_lab)

	for side in 2:
		_build_cards(side)
	resized.connect(_layout)
	visibility_changed.connect( func() -> void :
		if visible:
			_arrive = 0.0
			modulate.a = 0.0
			set_process(true))
	_layout()
	set_process(false)



func set_battle(b: AutoBattle) -> void :
	battle = b
	if not is_node_ready():
		return
	for side in 2:
		_build_cards(side)
	_layout()




static func _ramp() -> ImageTexture:
	var h: = 128
	var img: = Image.create_empty(1, h, false, Image.FORMAT_RGBA8)
	for y in h:
		var t: = float(y) / float(h - 1)
		var a: = float(SCRIM_STOPS[0][1])
		for i in range(1, SCRIM_STOPS.size()):
			var t0: float = SCRIM_STOPS[i - 1][0]
			var t1: float = SCRIM_STOPS[i][0]
			if t <= t1:
				a = lerpf(float(SCRIM_STOPS[i - 1][1]), float(SCRIM_STOPS[i][1]), 
					smoothstep(t0, t1, t))
				break
		img.set_pixel(0, y, Color(SCRIM, a))
	return ImageTexture.create_from_image(img)



static func _corner_shade() -> ImageTexture:
	var n: = 64
	var img: = Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var d: = Vector2(x + 0.5, y + 0.5).length() / float(n)
			var a: = 0.8 * pow(clampf(1.0 - d, 0.0, 1.0), 1.6)
			img.set_pixel(x, y, Color(0.0, 0.0, 0.0, a))
	return ImageTexture.create_from_image(img)





func set_lobby_mode(on: bool) -> void :
	lobby_mode = on
	if _play != null:
		_play.word = "DONE" if on else "PLAY"
		_play.queue_redraw()
	if _watch != null:
		_watch.visible = not on and not (_net_role == Net.Role.HOST and _versus)
	_lab_vis()
	queue_redraw()




func set_net(role: int, versus: bool) -> void :
	_net_role = role
	_versus = versus
	if _watch != null:
		_watch.visible = not lobby_mode and not (role == Net.Role.HOST and versus)
	_lab_vis()
	queue_redraw()



func _lab_vis() -> void :
	if _lab != null:
		_lab.visible = not lobby_mode and _net_role == Net.Role.OFF\
		and bool(load("res://scripts/modes/sim_lab.gd").offered())




func _build_cards(side: int) -> void :
	for c in _cards[side]:
		remove_child(c)
		c.queue_free()
	_cards[side] = []
	var f: = int(battle.factions[side])
	for card in AutoBattle.cards(f, true):
		var u: = _UnitCard.new()
		u.page = self
		u.side = side
		u.card = card
		u.tex = picture(card, f)
		add_child(u)
		_cards[side].append(u)



static func picture(card: Dictionary, f: int) -> Texture2D:
	var path: = AutoBattle.picture_path(card, f)
	if path == "":
		return null
	if not _textures.has(path):
		_textures[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _textures[path]



static func map_picture(i: int) -> Texture2D:
	var path: String = SandboxGround.PICTURE[clampi(i, 0, SandboxGround.PICTURE.size() - 1)]
	if not _textures.has(path):
		_textures[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _textures[path]




static func photo(tex: Texture2D) -> _Pic:
	if _photo_shader == null:
		_photo_shader = Shader.new()
		_photo_shader.code = PHOTO_SHADER
	var p: = _Pic.new()
	p.tex = tex
	p.show_behind_parent = true
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.set_anchors_preset(Control.PRESET_FULL_RECT)
	var m: = ShaderMaterial.new()
	m.shader = _photo_shader
	m.set_shader_parameter("cut", Dossier.CUT - 1.0)
	p.material = m
	return p



static func tone(pic: Control, px: Vector2, pick: float, lift: float) -> void :
	if pic == null:
		return
	var m: = pic.material as ShaderMaterial
	m.set_shader_parameter("px", px)
	m.set_shader_parameter("pick", pick)
	m.set_shader_parameter("lift", lift)
	pic.queue_redraw()



static func hairline(c: CanvasItem, w: float) -> void :
	var x1: = w - Dossier.CUT - 1.0
	c.draw_polyline_colors(PackedVector2Array([Vector2(0.0, 0.5), Vector2(x1 * 0.4, 0.5), 
		Vector2(x1, 0.5)]), PackedColorArray([Color(MenuStyle.ACCENT, 0.95), 
		Color(MenuStyle.ACCENT, 0.6), Color(MenuStyle.ACCENT, 0.0)]), 1.0)




func step_card(u: _UnitCard, n: int) -> void :
	var got: = battle.step(u.side, u.card, n)
	if got != 0:
		u.pulse = 1.0

	if n > 0 and got < n:
		_warn[u.side] = WARN_FOR
	set_process(true)
	_refresh()


func _on_clear(side: int) -> void :
	battle.clear(side)
	_refresh()


func set_faction(side: int, f: int) -> void :
	if int(battle.factions[side]) == f:
		return
	battle.set_faction(side, f)
	_build_cards(side)
	_layout()

	for t in _tabs:
		(t as Control).queue_redraw()



func set_ground(g: int) -> void :
	if battle.ground == g and not SandboxGround.sizes(g).is_empty():
		battle.set_ground(g, (battle.size_of(g) + 1) % SandboxGround.sizes(g).size())
	else:
		battle.set_ground(g)
	_refresh()



func set_map(m: int) -> void :
	battle.map = m
	_refresh()


func _start(spectate: bool) -> void :
	if not battle.can_start():
		return
	battle.save()
	start_pressed.emit(spectate)



func _refresh() -> void :
	queue_redraw()
	for side in 2:
		for u in _cards[side]:
			u.queue_redraw()
		(_clear[side] as _TextButton).visible = battle.men(side) + battle.hulls(side) > 0
	_map.refresh()
	var ok: = battle.can_start()
	_play.disabled = not ok
	_watch.disabled = not ok
	_play.queue_redraw()
	_watch.queue_redraw()


func _process(delta: float) -> void :
	var busy: = false
	if _arrive < ARRIVE:
		_arrive = minf(_arrive + delta, ARRIVE)
		modulate.a = ease(_arrive / ARRIVE, 0.4)
		busy = true
	for side in 2:
		if _warn[side] > 0.0:
			_warn[side] = maxf(_warn[side] - delta, 0.0)
			busy = true
		for u in _cards[side]:
			if u.pulse > 0.0:
				u.pulse = maxf(u.pulse - delta / PULSE, 0.0)
				u.queue_redraw()
				busy = true
	queue_redraw()
	if not busy:
		set_process(false)






func _layout() -> void :
	var w: = size.x if size.x > 100.0 else 1600.0
	var pw: = (w - MARGIN * 2.0 - PANEL_GAP) * 0.5
	var cw: = floorf((pw - PAD * 2.0 - CARD_GAP * (COLS - 1)) / COLS)
	var ch: = roundf(cw * CARD_ASPECT)


	var rows_inf: = 1
	var rows_veh: = 1
	for f in Faction.NAME.size():
		var ni: = 0
		var nv: = 0
		for c in AutoBattle.cards(f, true):
			if bool(c.vehicle):
				nv += 1
			else:
				ni += 1
		rows_inf = maxi(rows_inf, ceili(ni / float(COLS)))
		rows_veh = maxi(rows_veh, ceili(nv / float(COLS)))
	_inf_y = PANEL_Y + 106.0
	_veh_y = _inf_y + rows_inf * ch + (rows_inf - 1) * CARD_GAP + 32.0
	_foot_y = _veh_y + rows_veh * ch + maxi(rows_veh - 1, 0) * CARD_GAP + 20.0
	var ph: = _foot_y + 58.0 - PANEL_Y
	for side in 2:
		var x: = MARGIN + side * (pw + PANEL_GAP)
		_panel[side] = Rect2(x, PANEL_Y, pw, ph)
		var tabs: _FactionTabs = _tabs[side]
		tabs.position = Vector2(x + PAD, PANEL_Y + 34.0)
		tabs.size = Vector2(pw - PAD * 2.0, 34.0)
		var clear: _TextButton = _clear[side]
		clear.size = clear.measure()
		clear.position = Vector2(x + pw - PAD - clear.size.x + 8.0, _foot_y + 20.0)
		var i: = 0
		var j: = 0
		for u in _cards[side]:
			var veh: bool = u.card.vehicle
			var k: int = j if veh else i
			var top: float = _veh_y if veh else _inf_y
			u.position = Vector2(x + PAD + (k % COLS) * (cw + CARD_GAP), 
				top + (k / COLS) * (ch + CARD_GAP))
			u.size = Vector2(cw, ch)
			if veh:
				j += 1
			else:
				i += 1

	_map.fit(w - MARGIN - title_end() - TITLE_CLEAR)
	_map.size = _map.measure()
	_map.position = Vector2(w - MARGIN - _map.size.x, 22.0)
	_map._place()
	var foot: = PANEL_Y + ph + 22.0
	_play.size = BUTTON
	_play.position = Vector2(w - MARGIN - BUTTON.x, foot)
	_watch.size = BUTTON
	_watch.position = Vector2(_play.position.x - 12.0 - BUTTON.x, foot)
	_lab.size = BUTTON
	_lab.position = Vector2(_watch.position.x - 12.0 - BUTTON.x, foot)
	_lab_vis()
	_back.size = _back.measure()
	_back.position = Vector2(MARGIN - 6.0, foot + (BUTTON.y - _back.size.y) * 0.5)
	_refresh()



const TITLE: = "SANDBOX"
const TITLE_CLEAR: = 24.0



func title_end() -> float:
	return MARGIN - 2.0 + (Dossier.width(_title_font, TITLE, 30) if _title_font != null else 0.0)



func foot_bottom() -> float:
	return _play.position.y + BUTTON.y if _play != null else FOOT_Y




func _draw() -> void :
	draw_texture_rect(_scrim, Rect2(Vector2.ZERO, size), false)

	Dossier.words(self, _eyebrow_font, Vector2(MARGIN, 56.0), "DEFILADE", 11, MenuStyle.MUTE)
	Dossier.words(self, _title_font, Vector2(MARGIN - 2.0, TITLE_Y), TITLE, 30, 
		MenuStyle.INK)
	for side in 2:
		_draw_panel(side)

	if battle.big():
		var r: Rect2 = _panel[0]
		var big: = "%d men on the field. A weaker machine may slow down." % (battle.men(0) + battle.men(1))

		if _lab != null and _lab.visible\
		and r.position.x + 150.0 + Dossier.width(Dossier.body_font, big, 13) > _lab.position.x - 12.0:
			big = "%d men on the field." % (battle.men(0) + battle.men(1))
		Dossier.words(self, Dossier.body_font, Vector2(r.position.x + 150.0, 
			_play.position.y + BUTTON.y * 0.5 + 4.5), big, 13, Color(Dossier.WARN, 0.9))
	elif _net_role == Net.Role.HOST:
		var r: Rect2 = _panel[0]
		Dossier.words(self, Dossier.caps_font, Vector2(r.position.x + 150.0, 
			_play.position.y + BUTTON.y * 0.5 + 4.0), 
			"HOSTING VERSUS. THE OTHER PLAYER COMMANDS THE ENEMY ARMY" if _versus
			else "HOSTING CO-OP. YOU BOTH COMMAND YOUR ARMY", 10, Dossier.MUTE)


func _draw_panel(side: int) -> void :
	var r: Rect2 = _panel[side]
	var f: = int(battle.factions[side])
	var alt: = side == 1 and int(battle.factions[0]) == f
	var accent: Color = Faction.ALT_ACCENT[f] if alt else Faction.ACCENT[f]
	Dossier.glass(self, r, accent.lightened(0.15))
	var x: = r.position.x + PAD
	var right: = r.end.x - PAD


	Dossier.words(self, Dossier.caps_font, Vector2(x, r.position.y + 26.0), SIDE_WORD[side], 
		10, Dossier.MUTE)
	if alt:
		Dossier.words(self, Dossier.caps_font, Vector2(right, r.position.y + 26.0), 
			"FIGHTS AS %s" % Faction.ALT_NAME[f], 10, accent, true)
	draw_line(Vector2(x, r.position.y + 78.5), Vector2(right, r.position.y + 78.5), 
		Dossier.HAIR, 1.0)

	Dossier.words(self, Dossier.caps_font, Vector2(x, _inf_y - 11.0), "INFANTRY", 10, 
		Dossier.FAINT)
	var has_veh: = false
	for u in _cards[side]:
		if bool(u.card.vehicle):
			has_veh = true
			break
	Dossier.words(self, Dossier.caps_font, Vector2(x, _veh_y - 11.0), "VEHICLES", 10, 
		Dossier.FAINT)
	if not has_veh:
		Dossier.words(self, Dossier.body_font, Vector2(x, _veh_y + 18.0), 
			"this side fields no vehicles", 12, Dossier.FAINT)
	draw_line(Vector2(x, _foot_y + 0.5), Vector2(right, _foot_y + 0.5), Dossier.HAIR, 1.0)

	var warn: float = clampf(_warn[side] / WARN_FOR * 1.6, 0.0, 1.0)
	var fig: = Dossier.INK.lerp(Dossier.WARN, warn)
	var y: = _foot_y + 34.0
	var men: = battle.men(side)
	var hulls: = battle.hulls(side)
	var fx: = x
	for pair in [[men, "MEN" if men != 1 else "MAN"], [hulls, "VEHICLES" if hulls != 1 else "VEHICLE"]]:
		var n: int = pair[0]
		var col: Color = fig if n > 0 else Dossier.FAINT
		var nw: = Dossier.words(self, Dossier.num_font, Vector2(fx, y), str(n), 22, col)
		Dossier.words(self, Dossier.caps_font, Vector2(fx, y + 17.0), String(pair[1]), 10, 
			Dossier.MUTE)
		fx += maxf(nw, Dossier.width(Dossier.caps_font, String(pair[1]), 10)) + 34.0


func _unhandled_input(e: InputEvent) -> void :
	if not is_visible_in_tree() or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	match (e as InputEventKey).keycode:
		KEY_ESCAPE:
			back_pressed.emit()
		KEY_ENTER, KEY_KP_ENTER:
			_start(false)
		_:
			return
	get_viewport().set_input_as_handled()






class _UnitCard:
	extends Control

	var page: AutoBattlerPage = null
	var side: = 0
	var card: Dictionary = {}
	var tex: Texture2D = null
	var hover: = false

	var pulse: = 0.0


	var _pic: _Pic = null

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE

	func _ready() -> void :
		_pic = AutoBattlerPage.photo(tex)
		add_child(_pic)

	func _gui_input(e: InputEvent) -> void :
		if not (e is InputEventMouseButton) or not e.pressed:
			return
		var mb: = e as InputEventMouseButton


		var n: = 25 if mb.is_command_or_control_pressed() else (5 if mb.shift_pressed else 1)
		if mb.button_index == MOUSE_BUTTON_LEFT:
			page.step_card(self, n)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			page.step_card(self, - n)
			accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_ENTER:
			hover = true
			queue_redraw()
		elif what == NOTIFICATION_MOUSE_EXIT:
			hover = false
			queue_redraw()

	func _draw() -> void :
		if page == null or page.battle == null:
			return
		var n: = page.battle.count(side, card)
		var picked: = n > 0


		AutoBattlerPage.tone(_pic, size, 1.0 if picked else (0.42 if hover else 0.0), 
			(0.12 if hover else 0.0) + pulse * 0.22)
		if picked:
			AutoBattlerPage.hairline(self, size.x)

		var name_ink: Color = Dossier.INK if picked or hover else Dossier.DIM
		var nm: = Dossier.fit(Dossier.caps_font, String(card.name), 10, size.x - 16.0)
		Dossier.words(self, Dossier.caps_font, Vector2(8.0, size.y - 9.0), nm, 10, name_ink)


		if picked:
			var s: = str(n)
			var tw: = Dossier.width(Dossier.num_font, s, 18)
			draw_texture_rect(AutoBattlerPage._shade, Rect2(0.0, 0.0, 44.0 + tw, 40.0), false)
			var at: = Vector2(9.0, 23.0)
			var k: = 1.0 + 0.4 * pulse * pulse
			var mid: = at + Vector2(tw * 0.5, -6.0)
			draw_set_transform(mid * (1.0 - k), 0.0, Vector2(k, k))
			Dossier.words(self, Dossier.num_font, at + Vector2(0.0, 1.0), s, 18, 
				Color(0.0, 0.0, 0.0, 0.55))
			Dossier.words(self, Dossier.num_font, at, s, 18, Dossier.INK)
			draw_set_transform(Vector2.ZERO)



class _Pic:
	extends Control

	var tex: Texture2D = null

	func _draw() -> void :
		if tex != null:
			draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
		else:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.07, 0.08))




class _FactionTabs:
	extends Control

	const GAP: = 30.0
	var page: AutoBattlerPage = null
	var side: = 0
	var _hot: = -1

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE

	func _spans() -> Array:
		var out: Array = []
		var x: = 0.0
		for f in Faction.NAME.size():
			var w: = Dossier.width(AutoBattlerPage._tab_font, String(Faction.NAME[f]), 15)
			out.append(Vector2(x, w))
			x += w + GAP
		return out

	func _at(p: Vector2) -> int:
		var spans: = _spans()
		for f in spans.size():
			var s: Vector2 = spans[f]
			if p.x >= s.x - 8.0 and p.x <= s.x + s.y + 8.0 and p.y >= -4.0 and p.y <= size.y:
				return f
		return -1

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			var h: = _at((e as InputEventMouseMotion).position)
			if h != _hot:
				_hot = h
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h >= 0\
				else Control.CURSOR_ARROW
				queue_redraw()
		elif e is InputEventMouseButton and e.pressed\
		and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var f: = _at((e as InputEventMouseButton).position)
			if f >= 0:
				page.set_faction(side, f)
				queue_redraw()
				accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and _hot >= 0:
			_hot = -1
			queue_redraw()

	func _draw() -> void :
		if page == null or page.battle == null:
			return
		var chosen: = int(page.battle.factions[side])
		var spans: = _spans()
		for f in spans.size():
			var s: Vector2 = spans[f]
			var on: = f == chosen
			var ink: Color = Dossier.INK if on else (Dossier.DIM if f == _hot else Dossier.FAINT)
			Dossier.words(self, AutoBattlerPage._tab_font, Vector2(s.x, 21.0), 
				String(Faction.NAME[f]), 15, ink)
			if on:
				var alt: = side == 1 and int(page.battle.factions[0]) == f
				var c: Color = Faction.ALT_ACCENT[f] if alt else Faction.ACCENT[f]
				draw_rect(Rect2(s.x, 30.0, s.y, 2.0), c)

				draw_rect(Rect2(s.x, 28.0, s.y, 6.0), Color(c, 0.1))






class _MapTabs:
	extends Control

	const GAP: = 10.0

	const GAP_MIN: = 6.0
	var page: AutoBattlerPage = null
	var _tiles: Array = []

	var tile_w: float = AutoBattlerPage.MAP_CARD.x
	var gap: = GAP


	var widths: = PackedFloat32Array()

	var rows: = 1

	var row_from: = PackedInt32Array([0])

	const ROW_GAP: = 6.0
	static var old_row: = UserArgs.args.has("--oldmaprow")

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		focus_mode = Control.FOCUS_NONE

	func _ready() -> void :
		for g in SandboxGround.shown():
			var t: = _MapTile.new()
			t.page = page
			t.index = g
			t.tex = AutoBattlerPage.map_picture(g)
			add_child(t)
			_tiles.append(t)
		_place()

















	func fit(room: float) -> void :
		var shown: Array = SandboxGround.shown()
		var n: = maxi(shown.size(), 1)
		rows = 1
		row_from = PackedInt32Array([0])
		gap = GAP
		tile_w = minf(AutoBattlerPage.MAP_CARD.x, floorf((room - (n - 1) * gap) / n))
		var need: = name_room()
		if tile_w < need and n > 1:
			gap = clampf(floorf((room - n * need) / (n - 1)), GAP_MIN, GAP)
			tile_w = minf(AutoBattlerPage.MAP_CARD.x, floorf((room - (n - 1) * gap) / n))
		widths.resize(shown.size())
		widths.fill(tile_w)
		if tile_w >= need or shown.size() < 2:
			return
		var needs: = PackedFloat32Array()
		var total: = 0.0
		for g in shown:
			var own: = ceilf(Dossier.width(Dossier.caps_font, String(SandboxGround.NAME[g]), 10)) + 16.0
			needs.append(own)
			total += own
		var left: = room - (n - 1) * gap

		if total > left:
			if old_row or n < 4:
				return
			gap = GAP_MIN



			for r_n: int in [2, 3]:
				rows = r_n
				_split(n)
				if r_n == 3 or _rows_fit(room, needs):
					break
			_row_widths(room, needs)
			tile_w = widths[0]
			return

		var even: = tile_w
		for _pass in n:
			var kept: = 0.0
			var k: = 0
			for wd: float in needs:
				if wd > even:
					kept += wd
					k += 1
			if k >= n:
				break
			var share: = floorf((left - kept) / float(n - k))
			if share >= even:
				break
			even = share
		for i in widths.size():
			widths[i] = maxf(needs[i], even)
		tile_w = even


	func name_room() -> float:
		Dossier.type()
		var wd: = 0.0
		for g in SandboxGround.shown():
			wd = maxf(wd, Dossier.width(Dossier.caps_font, String(SandboxGround.NAME[g]), 10))
		return ceilf(wd) + 16.0


	func width_of(i: int) -> float:
		return widths[i] if i >= 0 and i < widths.size() else tile_w


	func first_row() -> int:
		var n: = maxi(SandboxGround.shown().size(), 1)
		return n if rows < 2 or row_from.size() < 2 else row_from[1]


	func _split(n: int) -> void :
		row_from = PackedInt32Array()
		var at: = 0
		for r in rows:
			row_from.append(at)
			at += int(ceil(float(n - at) / float(rows - r)))


	func _row_span(r: int, n: int) -> Vector2i:
		var from: = row_from[r] if r < row_from.size() else n
		var to: = row_from[r + 1] if r + 1 < row_from.size() else n
		return Vector2i(from, maxi(to - from, 0))


	func _rows_fit(room: float, needs: PackedFloat32Array) -> bool:
		for r in rows:
			var sp: = _row_span(r, needs.size())
			var need: = float(maxi(sp.y - 1, 0)) * gap
			for i in range(sp.x, sp.x + sp.y):
				need += needs[i]
			if need > room:
				return false
		return true





	func _row_widths(room: float, needs: PackedFloat32Array) -> void :
		var n: = needs.size()
		var k_max: = 0
		for r in rows:
			k_max = maxi(k_max, _row_span(r, n).y)
		var across: = minf(room, float(k_max) * AutoBattlerPage.MAP_CARD.x + float(maxi(k_max - 1, 0)) * gap)
		for r in rows:
			var sp: = _row_span(r, n)
			var row_need: = float(maxi(sp.y - 1, 0)) * gap
			for i in range(sp.x, sp.x + sp.y):
				row_need += needs[i]
			across = minf(room, maxf(across, row_need))
		for r in rows:
			var sp: = _row_span(r, n)
			var from: = sp.x
			var k: = sp.y
			if k <= 0:
				continue
			var left_r: = across - float(k - 1) * gap
			var even_r: = floorf(left_r / float(k))
			for _pass in k:
				var kept_r: = 0.0
				var kk: = 0
				for i in range(from, from + k):
					if needs[i] > even_r:
						kept_r += needs[i]
						kk += 1
				if kk >= k:
					break
				var share_r: = floorf((left_r - kept_r) / float(k - kk))
				if share_r >= even_r:
					break
				even_r = share_r
			for i in range(from, from + k):
				widths[i] = maxf(needs[i], even_r)

	func measure() -> Vector2:
		var n: = maxi(SandboxGround.shown().size(), 1)
		var across: = 0.0

		for r in maxi(rows, 1):
			var sp: = Vector2i(0, n) if rows < 2 else _row_span(r, n)
			var w: = float(maxi(sp.y - 1, 0)) * gap
			for i in range(sp.x, sp.x + sp.y):
				w += width_of(i)
			across = maxf(across, w)
		return Vector2(across, AutoBattlerPage.MAP_CARD.y + 18.0)

	func _place() -> void :
		var th: = AutoBattlerPage.MAP_CARD.y if rows < 2\
		else floorf((AutoBattlerPage.MAP_CARD.y - ROW_GAP * float(rows - 1)) / float(rows))
		var x: = 0.0
		var r: = 0
		for i in _tiles.size():
			var t: Control = _tiles[i]
			var wd: = width_of(i)
			while rows > 1 and r + 1 < row_from.size() and i >= row_from[r + 1]:
				r += 1
				x = 0.0
			t.position = Vector2(x, 18.0 + float(r) * (th + ROW_GAP))
			t.size = Vector2(wd, th)
			x += wd + gap

	func _notification(what: int) -> void :
		if what == NOTIFICATION_RESIZED:
			_place()

	func refresh() -> void :
		queue_redraw()
		for t in _tiles:
			(t as Control).queue_redraw()

	func _draw() -> void :
		Dossier.words(self, AutoBattlerPage._eyebrow_font, Vector2(size.x, 10.0), 
			"BATTLEFIELD", 11, MenuStyle.MUTE, true)
		if page != null and page.battle != null:
			var g: = page.battle.ground
			var line: = String(SandboxGround.NOTE[clampi(g, 0, SandboxGround.NOTE.size() - 1)])
			var room: = size.x - Dossier.width(AutoBattlerPage._eyebrow_font, "BATTLEFIELD", 11) - 24.0
			Dossier.words(self, Dossier.body_font, Vector2(0.0, 10.0), 
				Dossier.fit(Dossier.body_font, line, 12, room), 12, Dossier.DIM)



class _MapTile:
	extends Control

	var page: AutoBattlerPage = null
	var index: = 0
	var tex: Texture2D = null
	var hover: = false
	var _pic: _Pic = null

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE

	func _ready() -> void :
		_pic = AutoBattlerPage.photo(tex)
		add_child(_pic)

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseButton and e.pressed\
		and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			page.set_ground(index)
			accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_ENTER:
			hover = true
			queue_redraw()
		elif what == NOTIFICATION_MOUSE_EXIT:
			hover = false
			queue_redraw()

	func _draw() -> void :
		if page == null or page.battle == null:
			return
		var on: = index == page.battle.ground
		AutoBattlerPage.tone(_pic, size, 1.0 if on else (0.42 if hover else 0.0), 
			0.1 if hover and not on else 0.0)
		if on:
			AutoBattlerPage.hairline(self, size.x)
		var sz: = SandboxGround.size_words(index, page.battle.size_of(index))

		var low: = size.y < 40.0
		var sz_w: = (Dossier.width(Dossier.caps_font, sz, 9) + 20.0) if (low and on and sz != "") else 0.0
		var nm: = Dossier.fit(Dossier.caps_font, String(SandboxGround.NAME[index]), 10, 
			size.x - 16.0 - sz_w)

		if low and on:
			draw_rect(Rect2(0.0, maxf(size.y - 19.0, 0.0), size.x, minf(19.0, size.y)), Color(0.03, 0.035, 0.04, 0.6))
		Dossier.words(self, Dossier.caps_font, Vector2(8.0, size.y - 8.0), nm, 10, 
			Dossier.INK if on or hover else Dossier.DIM)
		if low:
			if on and sz != "":
				Dossier.words(self, Dossier.caps_font, Vector2(size.x - 16.0, size.y - 8.0), sz, 9, Dossier.INK, true)
				var lx: = size.x - 12.0
				draw_polyline(PackedVector2Array([Vector2(lx, size.y - 14.5), Vector2(lx + 3.0, size.y - 11.5), 
					Vector2(lx, size.y - 8.5)]), Color(Dossier.INK, 0.8), 1.2, true)
			return


		if on and sz != "":
			var tw: = Dossier.width(Dossier.caps_font, sz, 9)
			draw_texture_rect(AutoBattlerPage._shade, Rect2(0.0, 0.0, tw + 40.0, 30.0), false)
			Dossier.words(self, Dossier.caps_font, Vector2(8.0, 16.0), sz, 9, Dossier.INK)
			var cx: = 8.0 + tw + 7.0
			draw_polyline(PackedVector2Array([Vector2(cx, 9.5), Vector2(cx + 3.0, 12.5), 
				Vector2(cx, 15.5)]), Color(Dossier.INK, 0.8), 1.2, true)





class _GlassButton:
	extends Button

	var word: = ""
	var primary: = false



	var quiet_off: = false

	func _init() -> void :
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for s in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)

	func _draw() -> void :
		Dossier.type()
		var lit: = is_hovered() and not disabled
		var r: = Rect2(Vector2.ZERO, size)
		if not (quiet_off and disabled):
			Dossier.tab_glass(self, r, lit or (primary and not disabled))
		if lit:
			draw_rect(Rect2(1.0, 1.0, size.x - 2.0, size.y - 2.0), Color(1.0, 1.0, 1.0, 0.035))
		if primary and not disabled:

			draw_polygon(PackedVector2Array([Vector2(0.0, size.y * 0.35), 
				Vector2(size.x, size.y * 0.35), Vector2(size.x, size.y), Vector2(0.0, size.y)]), 
				PackedColorArray([Color(MenuStyle.ACCENT, 0.0), Color(MenuStyle.ACCENT, 0.0), 
				Color(MenuStyle.ACCENT, 0.16 if lit else 0.1), 
				Color(MenuStyle.ACCENT, 0.16 if lit else 0.1)]))
			var x1: = size.x - 9.0
			draw_polyline_colors(PackedVector2Array([Vector2(0.0, 0.5), 
				Vector2(x1 * 0.55, 0.5), Vector2(x1, 0.5)]), PackedColorArray([
				Color(MenuStyle.ACCENT, 1.0 if lit else 0.8), 
				Color(MenuStyle.ACCENT, 0.55 if lit else 0.4), Color(MenuStyle.ACCENT, 0.0)]), 
				1.0)
		var ink: Color = (Dossier.FAINT if quiet_off else Dossier.MUTE) if disabled\
		else (Dossier.INK if lit or primary else Dossier.DIM)
		var px: = 13
		var w: = Dossier.width(Dossier.title_font, word, px)
		var chev: = 14.0 if primary else 0.0
		var x: = roundf((size.x - w - chev) * 0.5)
		var base: = roundf(size.y * 0.5 + 5.0)
		Dossier.words(self, Dossier.title_font, Vector2(x, base), word, px, ink)
		if primary:
			var cx: = x + w + 9.0 + (2.0 if lit else 0.0)
			var cy: = size.y * 0.5
			draw_polyline(PackedVector2Array([Vector2(cx, cy - 4.5), Vector2(cx + 4.0, cy), 
				Vector2(cx, cy + 4.5)]), Color(ink, 0.9), 1.4, true)




class _TextButton:
	extends Button

	var word: = ""
	var chevron: = false

	func _init() -> void :
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for s in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)


	func measure() -> Vector2:
		Dossier.type()
		return Vector2(Dossier.width(Dossier.title_font, word, 11) + (30.0 if chevron else 16.0), 
			30.0)

	func _draw() -> void :
		var ink: Color = Dossier.INK if is_hovered() else Dossier.MUTE
		var x: = 8.0
		var cy: = size.y * 0.5
		if chevron:
			draw_polyline(PackedVector2Array([Vector2(x + 4.0, cy - 4.0), Vector2(x, cy), 
				Vector2(x + 4.0, cy + 4.0)]), ink, 1.3, true)
			x += 14.0
		Dossier.words(self, Dossier.title_font, Vector2(x, roundf(cy + 4.0)), word, 11, ink)
