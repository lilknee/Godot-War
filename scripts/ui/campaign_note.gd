class_name CampaignNote
extends CanvasLayer















































static var enabled: bool = not UserArgs.args.has("--nocampaignnote")

const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const W: = 580.0
const PAD: = 18.0
const TEXT_TOP: = 64.0
const TEXT_H: = 160.0
const FOOT: = 44.0

const NAME_H: = 40.0
const NAME_ASK: = "YOUR DISCORD NAME"

const KEEP_WARS: = 12

const RADIO_LINES: = 8
const NEAR_UNITS: = 16
const TOAST_S: = 2.2

var c = null
var panel: _Panel = null
var edit: TextEdit = null
var name_edit: LineEdit = null

var asking: = false
var toast: _Toast = null

var sent_n: = 0
var head_parts: Array = []
var _ctx: = {}
var _shot: Image = null



const NOTE_MEN: = preload("res://scripts/ui/note_men.gd")
var _was_paused: = false


func setup(campaign) -> void :
	c = campaign
	name = "CampaignNote"
	layer = 46
	process_mode = Node.PROCESS_MODE_ALWAYS
	Dossier.warm()

	Dossier.body_font.get_string_size("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:;'!?", 
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	panel = _Panel.new()
	panel.note = self
	panel.visible = false
	add_child(panel)
	edit = TextEdit.new()
	edit.name = "Words"
	edit.placeholder_text = "What happened? What felt wrong, or right? Write as much as you like."
	edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	edit.position = Vector2(PAD - 8.0, TEXT_TOP)
	edit.size = Vector2(W - PAD * 2.0 + 16.0, TEXT_H)
	edit.add_theme_font_override("font", Dossier.body_font)
	edit.add_theme_font_size_override("font_size", 14)
	edit.add_theme_color_override("font_color", Dossier.INK)
	edit.add_theme_color_override("font_placeholder_color", Color(Dossier.MUTE, 0.85))
	edit.add_theme_color_override("caret_color", Dossier.GOLD)
	edit.add_theme_color_override("selection_color", Color(Dossier.GOLD, 0.26))
	edit.add_theme_color_override("current_line_color", Color(0, 0, 0, 0))
	edit.add_theme_constant_override("line_spacing", 5)
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.24)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	edit.add_theme_stylebox_override("normal", sb)
	edit.add_theme_stylebox_override("focus", sb)

	if HudLook.on and HudLook.u2_rest:
		var tile: = HudLook.tile_box(HudLook.PLAIN).duplicate() as StyleBoxFlat
		var lit: = HudLook.tile_box(HudLook.ON).duplicate() as StyleBoxFlat
		for b: StyleBoxFlat in [tile, lit]:
			b.content_margin_left = sb.content_margin_left
			b.content_margin_right = sb.content_margin_right
			b.content_margin_top = sb.content_margin_top
			b.content_margin_bottom = sb.content_margin_bottom
		edit.add_theme_stylebox_override("normal", tile)
		edit.add_theme_stylebox_override("focus", lit)
	panel.add_child(edit)

	name_edit = LineEdit.new()
	name_edit.name = "Who"
	name_edit.placeholder_text = "asked once, so RBGames knows whose notes these are"
	name_edit.max_length = 40
	var nx: = PAD + Dossier.width(Dossier.caps_font, NAME_ASK, 9) + 14.0
	name_edit.position = Vector2(nx, TEXT_TOP)
	name_edit.size = Vector2(W - PAD + 8.0 - nx, 30.0)
	name_edit.add_theme_font_override("font", Dossier.body_font)
	name_edit.add_theme_font_size_override("font_size", 14)
	name_edit.add_theme_color_override("font_color", Dossier.INK)
	name_edit.add_theme_color_override("font_placeholder_color", Color(Dossier.MUTE, 0.85))
	name_edit.add_theme_color_override("caret_color", Dossier.GOLD)
	name_edit.add_theme_color_override("selection_color", Color(Dossier.GOLD, 0.26))
	var nb: = sb.duplicate() as StyleBoxFlat
	nb.content_margin_top = 5.0
	nb.content_margin_bottom = 5.0
	name_edit.add_theme_stylebox_override("normal", nb)
	name_edit.add_theme_stylebox_override("focus", nb)
	name_edit.visible = false
	panel.add_child(name_edit)
	toast = _Toast.new()
	toast.visible = false
	add_child(toast)

	ReportGuide.arm(self)


func is_open() -> bool:
	return panel != null and panel.visible




func report_word() -> String:
	return "CAMPAIGN NOTE"


func log_tag() -> String:
	return "CNOTE"


func _input(e: InputEvent) -> void :

	if not enabled or c == null or not (e is InputEventKey) or bool(c.game.get("_noinput")):
		return
	var k: = e as InputEventKey
	if not k.pressed or k.echo:
		return
	if is_open():
		if k.keycode == KEY_ESCAPE:
			cancel()
			get_viewport().set_input_as_handled()
		elif k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER:


			if name_edit.has_focus():
				edit.grab_focus()
			elif k.shift_pressed:
				edit.insert_text_at_caret("\n")
			else:
				send()
			get_viewport().set_input_as_handled()
		return
	if k.keycode != KEY_L or k.shift_pressed or k.ctrl_pressed or k.alt_pressed or k.meta_pressed:
		return
	if not may_open() or _battle_wants_l():
		return
	open()
	get_viewport().set_input_as_handled()




func may_open() -> bool:
	if not enabled or c == null or c.game == null or is_open():
		return false
	if get_tree().paused:
		return false
	var pm = c.game.get("pause_menu")
	if pm != null and is_instance_valid(pm) and bool(pm.get("is_open")):
		return false
	var focus: = get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit:
		return false
	return not (ChatBox.typing or PlayLog.typing or RtsPanel.typing or DevPanel.typing)






func _battle_wants_l() -> bool:
	if c.live < 0 or bool(c.game.get("locked")):
		return false
	var cl = c.game.command
	if cl == null or not is_instance_valid(cl):
		return false
	if cl.held_gunners() > 0:
		return true
	for v in cl.selected_vehicles:
		if is_instance_valid(v) and not v.dead and v.bay != null and v.bay.aboard() > 0:
			return true
	for m in cl.selected_men:
		if m != null and is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
		and m.body.carrier != null:
			return true
	return false




func _asks_name() -> bool:
	if UserArgs.args.has("--nonameask") or not SentryReport.on or c.game == null:
		return false
	return String(c.game.get("reports_name")) == "" and c.game.get("reports_asked") != true



func text_top() -> float:
	return TEXT_TOP + (NAME_H if asking else 0.0)




func open() -> void :
	if is_open():
		return
	_shot = get_viewport().get_texture().get_image()
	if c.has_method("_sync"):
		c._sync()
	_ctx = context()
	if NOTE_MEN.on and c != null and c.get("game") != null:
		_ctx["men"] = NOTE_MEN.of(c.game, get_viewport().get_camera_3d())
	head_parts = _ctx.head
	_was_paused = get_tree().paused
	if Net.role == Net.Role.OFF:
		get_tree().paused = true
	edit.text = ""
	asking = _asks_name()
	name_edit.text = ""
	name_edit.visible = asking
	panel.show_note()
	if asking:
		name_edit.grab_focus()
	else:
		edit.grab_focus()
	PlayLog.note(log_tag(), "opened  %s%s" % [String(_ctx.where), "  (asking the name)" if asking else ""])




func send() -> void :
	if not is_open():
		return
	var words: = edit.text.strip_edges()
	if words == "":
		cancel()
		return

	if asking:
		var who: = name_edit.text.strip_edges()
		if who != "" and c.game.has_method("set_reports_name"):
			c.game.set_reports_name(who)
		if c.game.has_method("set_reports_asked"):
			c.game.set_reports_asked()
		asking = false
	sent_n += 1
	var rec: = _ctx.duplicate(true)
	rec.erase("head")
	rec["n"] = sent_n
	rec["note"] = words
	rec["written"] = Time.get_datetime_string_from_system(false, true)
	var war: = _save_war()
	rec["war_file"] = war.get_file()
	var notes: = notes_path()
	rec["shot_file"] = _keep_shot(notes, sent_n)
	_append(notes, rec)
	PlayLog.attach(notes)
	if war != "":
		PlayLog.attach(war)
		ReportBudget.heavy(war)
	PlayLog.note(log_tag(), "#%d  %s  --  %s" % [sent_n, String(_ctx.where), words])




	var files: Array = [] if UserArgs.args.has("--oldreportfiles") else Array(PlayLog.record_paths())
	if files.is_empty():
		files = [notes]
		if war != "":
			files.append(war)
	var reported: = SentryReport.send_report("%s: %s\n\n%s" % [report_word(), words, String(_ctx.where)], 
		files, _shot)
	_close()
	toast.say(["NOTE SENT" if reported else "NOTE SAVED", String(head_parts[0]) if not head_parts.is_empty() else ""])



func _keep_shot(notes: String, n: int) -> String:
	if not NOTE_MEN.on or _shot == null or _shot.is_empty():
		return ""
	var at: = "%s_%d.jpg" % [notes.get_basename(), n]
	return at.get_file() if _shot.save_jpg(at, 0.85) == OK else ""



func cancel() -> void :
	if not is_open():
		return
	PlayLog.note(log_tag(), "put away unsent")
	_close()


func _close() -> void :
	panel.visible = false
	if edit.has_focus():
		edit.release_focus()
	if name_edit.has_focus():
		name_edit.release_focus()
	_shot = null
	if Net.role == Net.Role.OFF:
		get_tree().paused = _was_paused





func context() -> Dictionary:
	var w: CampaignWar = c.war
	var me: int = c.player_side
	var hour: = w.hour()
	var day: int = c.war.day()
	var clock: = w.clock


	if Net.puppet() and not c.snap.is_empty():
		hour = float(c.snap.get("hour", hour))
		day = int(c.snap.get("day", day))
		clock = float(c.snap.get("clock", clock))
	var time: = "%02d:%02d" % [int(hour), int(fmod(hour, 1.0) * 60.0)]
	var at: Vector2 = c.camera_front()
	var s: int = c.front.sector_at(at)
	var sector: = String(c.front.sectors[s].name) if s >= 0 else ""
	var zoom: = float(c.game._cam_zoom)
	var on_map: bool = c.live < 0 or c.map.shown()
	var view: = "the opening" if c.deploying else ("the map" if on_map else "the battle")
	var speed: = float(c.SPEEDS[c.speed_i])
	var units: = [0, 0]
	var men: = [0, 0]
	var hulls: = [0, 0]
	var near: Array = []
	var radio: Array = []


	if _puppet():
		_from_snap(s, at, me, units, men, hulls, near, radio)
	else:
		for u in w.units:
			if u.empty():
				continue
			units[u.side] += 1
			men[u.side] += u.men.size()
			hulls[u.side] += u.hulls.size()
		if s >= 0:
			var here: Array = w.units_in(s)
			here.sort_custom( func(a, b): return a.pos.distance_to(at) < b.pos.distance_to(at))
			for u in here.slice(0, NEAR_UNITS):
				near.append("%s %s" % ["ours" if u.side == me else "theirs", u.summary()])
		for k in range(w.radio.size() - 1, -1, -1):
			var r: Dictionary = w.radio[k]
			if int(r.side) != me:
				continue
			radio.append("%s %s" % [_clock_of(w, float(r.t)), String(r.text)])
			if radio.size() >= RADIO_LINES:
				break
	var battle: = {}
	if c.live >= 0:
		var live_men: = [0, 0]
		var live_hulls: = [0, 0]

		if _puppet():
			for sd in c.game.get("soldiers"):
				if is_instance_valid(sd) and not sd.dead and int(sd.team) >= 0 and int(sd.team) < 2:
					live_men[int(sd.team)] += 1
			for v in c.game.get("vehicles"):
				if is_instance_valid(v) and not v.dead and int(v.team) >= 0 and int(v.team) < 2:
					live_hulls[int(v.team)] += 1
		for id in ([] if _puppet() else c._men_of.keys()):
			var u: CampaignUnit = w.unit(int(id))
			if u == null:
				continue
			for b in c._men_of[id]:
				if is_instance_valid(b) and not b.dead:
					live_men[u.side] += 1
			for v in c._hulls_of.get(id, []):
				if is_instance_valid(v) and not v.dead:
					live_hulls[u.side] += 1
		battle = {"sector": String(c.front.sectors[c.live].name), "men": live_men, "hulls": live_hulls, 
			"assaults": int(c.conductor.assaults)}
	var stock: = {}
	var eco: Array = c.snap.get("economy", [])
	if eco.size() > me:
		stock = ((eco[me] as Dictionary).get("stock", {}) as Dictionary).duplicate()
	var gen = w.system("generals")
	var supreme: bool = gen != null and bool(gen.supreme_on(me))


	var head: = ["DAY %d  %s" % [day, time]]
	if sector != "":
		head.append(sector)
	head.append("THE OPENING" if c.deploying else ("ON THE MAP" if on_map else "IN THE BATTLE"))
	if not c.deploying and on_map and speed > 0.0:
		head.append("%d×" % int(speed))
	var where: = "day %d %s · %s · %s · zoom %.0f · %s%s" % [day, time, sector if sector != "" else "off the front", 
		view, zoom, "paused" if speed <= 0.0 else "%.0fx chosen" % speed, 
		", the war at 1x in the battle" if c.live >= 0 and not on_map else ""]
	return {"head": head, "where": where, "day": day, "time": time, "war_clock": snappedf(clock, 0.1), 
		"view": view, "zoom": snappedf(zoom, 1.0), "sector": sector, "at": [snappedf(at.x, 1.0), snappedf(at.y, 1.0)], 
		"built": String(c.front.sectors[c.built].name) if c.built >= 0 else "", 
		"live": String(c.front.sectors[c.live].name) if c.live >= 0 else "", 
		"speed_chosen": speed, "war_speed": c.war_speed(), "opening": bool(c.deploying), 
		"supreme": supreme, "stock": stock, "units": units, "men": men, "hulls": hulls, "near": near, 
		"battle": battle, "radio": radio, 
		"war": {"seed": int(c.cfg.campaign_seed), "size": CampaignFront.SIZE_NAME[int(c.cfg.campaign_size)], 
			"battle": int(c.cfg.campaign_battle), "start": String(c.cfg.campaign_start), "grand": bool(w.grand), 

			"fog": bool(c.fog), "assault": CityAssault.on, "soviet": SovietCity.on, "industrial": IndustrialTown.on}, 
		"fps": Engine.get_frames_per_second(), "build": BuildStamp.VERSION if BuildStamp.VERSION != "" else "source"}



func _puppet() -> bool:
	return Net.puppet() and not c.snap.is_empty()




func _from_snap(s: int, at: Vector2, me: int, units: Array, men: Array, hulls: Array, near: Array, 
		radio: Array) -> void :
	var here: Array = []
	for d in c.snap.get("units", []):
		var side: = int(d.get("side", -1))
		if side < 0 or side > 1:
			continue
		var who: = String(d.get("who", ""))
		units[side] += 1
		if who.ends_with("hulls"):
			hulls[side] += who.to_int()
		else:
			men[side] += who.to_int()
		var p = d.get("pos")
		if s >= 0 and p is Vector2 and c.front.sector_at(p) == s:
			here.append(d)
	here.sort_custom( func(a, b): return (a.pos as Vector2).distance_to(at) < (b.pos as Vector2).distance_to(at))
	for d in here.slice(0, NEAR_UNITS):
		var o: = clampi(int(d.get("order", 0)), 0, CampaignUnit.ORDER_NAME.size() - 1)
		near.append("%s %s · %s · %s · ammo %d%%" % ["ours" if int(d.side) == me else "theirs", String(d.get("label", "")), 
			String(d.get("who", "")), CampaignUnit.ORDER_NAME[o], roundi(float(d.get("ammo", 0.0)) * 100.0)])
	var rl: Array = c.snap.get("radio", [])
	for k in range(rl.size() - 1, -1, -1):
		var r: Dictionary = rl[k]
		if int(r.get("side", -1)) != me:
			continue
		radio.append("%s %s" % [_clock_of(c.war, float(r.get("t", 0.0))), String(r.get("text", ""))])
		if radio.size() >= RADIO_LINES:
			break


static func _clock_of(w: CampaignWar, t: float) -> String:
	var h: = CampaignWar.start_hour() + t / 3600.0
	return "%02d:%02d" % [int(h) % 24, int(fmod(h, 1.0) * 60.0)]




func notes_path() -> String:
	if PlayLog.on and PlayLog.path != "":
		return PlayLog.path.get_base_dir().path_join(
			PlayLog.path.get_file().get_basename().replace("play_", "cnotes_") + ".jsonl")
	return "user://campaigns/notes/cnotes.jsonl"


static func _append(path: String, rec: Dictionary) -> void :
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f: = FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if f == null:
		push_warning("[campaign] could not write a field note to %s" % path)
		return
	f.seek_end()
	f.store_line(JSON.stringify(rec))
	f.close()




func _save_war() -> String:
	var notes: = notes_path()
	var path: = notes.get_base_dir().path_join("%s_%d.json" % [
		notes.get_file().get_basename().replace("cnotes_", "cnote_"), sent_n])
	var f: = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	if _puppet():


		f.store_string(JSON.stringify({"joiner": true, "what": "the host's snap this joiner's map drew", 
			"clock": c.snap.get("clock", 0.0), "snap": c.snap}))
	else:
		c._note_live()
		f.store_string(JSON.stringify(CampaignSave.to_dict(c)))
	f.close()
	var dir: = DirAccess.open(path.get_base_dir())
	if dir != null:
		var wars: Array = []
		for fn in dir.get_files():
			if fn.begins_with("cnote_") and fn.ends_with(".json"):
				wars.append(fn)


		wars.sort_custom( func(a, b): return String(a).naturalnocasecmp_to(String(b)) < 0)
		while wars.size() > KEEP_WARS:
			dir.remove(String(wars.pop_front()))
	return path




class _Panel extends Control:
	var note: CampaignNote = null
	var age: = 99.0
	var hover: = ""

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE
		custom_minimum_size = Vector2(W, TEXT_TOP + TEXT_H + FOOT)
		size = custom_minimum_size

	func show_note() -> void :
		custom_minimum_size = Vector2(W, note.text_top() + TEXT_H + FOOT)
		size = custom_minimum_size
		var room: = get_viewport().get_visible_rect().size
		position = Vector2(roundf((room.x - W) * 0.5), roundf(room.y * 0.24))
		visible = true
		age = 0.0
		hover = ""
		queue_redraw()

	func _process(delta: float) -> void :
		if visible and age < Dossier.ARRIVE:
			age += delta
			modulate.a = GLASS.arrive(age)
			note.edit.position.y = note.text_top() + GLASS.rise(age)
			note.name_edit.position.y = TEXT_TOP + GLASS.rise(age)
			queue_redraw()

	func _close_rect() -> Rect2:
		return Rect2(size.x - 38.0, 7.0, 30.0, 26.0)

	func _send_rect() -> Rect2:
		return Rect2(size.x - PAD - 76.0, size.y - FOOT + 9.0, 76.0, 26.0)

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			var p: = (e as InputEventMouseMotion).position
			var h: = "close" if _close_rect().has_point(p) else ("send" if _send_rect().has_point(p) else "")
			if h != hover:
				hover = h
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h != "" else Control.CURSOR_ARROW
				queue_redraw()
		elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed\
		and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var p: = (e as InputEventMouseButton).position
			if _close_rect().has_point(p):
				note.cancel()
			elif _send_rect().has_point(p):
				note.send()
			accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and hover != "":
			hover = ""
			mouse_default_cursor_shape = Control.CURSOR_ARROW
			queue_redraw()

	func _draw() -> void :
		Dossier.type()
		draw_set_transform(Vector2(0.0, GLASS.rise(age)))
		var w: = size.x
		Dossier.glass(self, Rect2(Vector2.ZERO, size), Dossier.GOLD)
		GLASS.glyph(self, &"note", Vector2(PAD + 7.0, 20.5), 6.5, Dossier.DIM, 1.3)
		Dossier.words(self, Dossier.title_font, Vector2(PAD + 24.0, 26.0), "FIELD NOTE", 11, Dossier.INK)
		GLASS.glyph(self, &"close", _close_rect().get_center() + Vector2(0.0, -1.0), 4.0, 
			Dossier.INK if hover == "close" else Dossier.MUTE, 1.3)

		var b: = 47.0
		var x: = PAD
		var parts: Array = note.head_parts
		for i in parts.size():
			if i > 0:
				GLASS.sep(self, x + 6.0, b)
				x += 13.0
			x += Dossier.words(self, Dossier.caps_font, Vector2(x, b), String(parts[i]), 9, 
				Dossier.DIM if i == 0 else Dossier.MUTE)


		if get_tree().paused:
			var pw: = Dossier.width(Dossier.caps_font, "PAUSED", 9)
			GLASS.glyph(self, &"pause", Vector2(w - PAD - pw - 9.0, b - 3.5), 4.2, Dossier.MUTE)
			Dossier.words(self, Dossier.caps_font, Vector2(w - PAD, b), "PAUSED", 9, Dossier.MUTE, true)
		draw_line(Vector2(PAD, 56.5), Vector2(w - PAD, 56.5), Dossier.HAIR, 1.0)

		if note.asking:
			Dossier.words(self, Dossier.caps_font, Vector2(PAD, TEXT_TOP + 19.0), NAME_ASK, 9, Dossier.DIM)

		var sr: = _send_rect()
		var fb: = roundf(sr.get_center().y + 3.5)
		x = PAD
		for k in [["ENTER", "SEND"], ["SHIFT ENTER", "NEW LINE"], ["ESC", "PUT AWAY"]]:
			x += Dossier.words(self, Dossier.caps_font, Vector2(x, fb), String(k[0]), 8, Dossier.DIM) + 5.0
			x += Dossier.words(self, Dossier.caps_font, Vector2(x, fb), String(k[1]), 8, Dossier.FAINT) + 17.0
		Dossier.tab_glass(self, sr, hover == "send")
		var sw: = Dossier.width(Dossier.caps_font, "SEND", 9)
		Dossier.words(self, Dossier.caps_font, Vector2(roundf(sr.get_center().x - sw * 0.5), fb), "SEND", 9, 
			Dossier.INK if hover == "send" else Dossier.DIM)



class _Toast extends Control:
	var parts: Array = []
	var t: = 0.0

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func say(words: Array) -> void :
		parts = words.filter( func(s): return String(s) != "")
		t = TOAST_S
		visible = true

		Dossier.type()
		var w: = 22.0
		for i in parts.size():
			w += Dossier.width(Dossier.caps_font, String(parts[i]), 9) + (12.0 if i > 0 else 0.0)
		var room: = get_viewport().get_visible_rect().size
		position = Vector2(roundf((room.x - w) * 0.5), 64.0)
		queue_redraw()

	func _process(delta: float) -> void :
		if not visible:
			return
		t -= delta
		if t <= 0.0:
			visible = false
			return
		modulate.a = clampf(t / 0.5, 0.0, 1.0)

	func _draw() -> void :
		GLASS.tag(self, Vector2.ZERO, parts)
