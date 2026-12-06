class_name PauseMenu
extends CanvasLayer




































signal opened()

signal closed()

signal quit_pressed()

signal lab_pressed()

signal forfeit_pressed()

signal pause_all_pressed()


signal end_battle_pressed()

signal graphics_changed(preset: int)

signal display_toggled()

signal aa_changed(mode: int)

signal res_changed(full: bool)

signal cam_speed_changed(speed: float)


signal fps_changed(cap: int)


signal show_fps_changed(on: bool)

signal vsync_changed(on: bool)


signal cleanup_changed(idx: int)


signal markers_changed(idx: int)


signal marks_opacity_changed(level: float)


signal bubbles_changed(on: bool)





signal soldier_ui_changed(on: bool)


signal blood_changed(on: bool)

signal record_replays_changed(on: bool)



signal reflections_changed(on: bool)


signal voice_changed(level: float)






const ICON_SIZE: = 24.0
const ICON_W: = 62.0
const ICON_INSET: = 12.0

const ROW_W: = 372.0


const ACTION_W: = 340.0
const RULE_AIR: = 30.0
const COL_GAP: = 40.0
const SHEET_PAD: = 24.0
const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")
const HUD_SIZE: = preload("res://scripts/ui/hud_size.gd")

var graphics_preset: int = Quality.Preset.HIGH
var fullscreen: = true
var aa_mode: = -1
var full_res: = false
var cam_speed: = 1.0
var fps_cap: = 60
var show_fps_on: = false
var vsync: = true
var cleanup_idx: int = Game.CLEANUP_DEFAULT
var markers_idx: int = UnitBadge.Markers.OFF
var bubbles_on: = true
var soldier_ui_on: = true
var blood_on: = true
var record_replays_on: = false
var reflections_on: = true
var voice_level: float = RadioRig.DEFAULT_LEVEL
var marks_opacity: = 0.8
var is_open: = false



var forfeit_available: = true


var _forfeit_armed: = false


var end_battle: = false

var _icon: Button
var _screen: Control
var _gfx_row: Button
var _gfx_note: Label
var _forfeit_btn: Button
var _pause_all_btn: Button
var _pause_all_note: Label
var _forfeit_note: Label
var _report_btn: Button
var _report_note: Label
var _problem_btn: Button
var _problem_field: LineEdit
var _send_btn: Button
var _problem_note: Label

var _shot: Image = null
var _display_btn: Button
var _aa_btn: Button
var _res_btn: Button
var _cam_btn: Button
var _fps_btn: Button
var _show_fps_btn: Button
var _vsync_btn: Button
var _cleanup_btn: Button
var _markers_btn: Button
var _bubbles_btn: Button
var _soldier_ui_btn: Button
var _layout_btn: Button
var _blood_btn: Button
var _record_btn: Button
var _reflect_btn: Button
var _voice_row: Button
var _marks_opacity_row: Button
var _ui_size_row: Button
var _tutorial_btn: Button

var _sound: = SoundRows.new(self)
var _aa_note: Label
var _buttons: Array[Button] = []
var _focus: = 0


func _ready() -> void :


	layer = 46
	process_mode = Node.PROCESS_MODE_ALWAYS




	_icon = Button.new()
	_icon.name = "MenuButton"
	MenuStyle.chip(_icon, "MENU")
	_icon.position = Vector2(ICON_INSET, ICON_INSET)
	_icon.pressed.connect(open)
	add_child(_icon)

	_icon.size = Vector2(ICON_W, ICON_SIZE)

	TopRow.join(_icon, TopRow.MENU)



	_screen = Control.new()
	_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	_screen.visible = false
	add_child(_screen)



	_screen.add_child(MenuStyle.vignette(0.62))

	var centre: = CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(centre)

	var sheet: = TesterMenu.GlassSheet.new()
	sheet.solid = 0.62
	for side in ["left", "right"]:
		sheet.add_theme_constant_override("margin_" + side, int(SHEET_PAD))
	sheet.add_theme_constant_override("margin_top", 22)
	sheet.add_theme_constant_override("margin_bottom", 18)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centre.add_child(sheet)

	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.add_child(col)

	var head: = HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_indent(head))
	var title: = MenuStyle.heading("Paused", MenuStyle.INK)
	title.add_theme_font_override("font", MenuStyle.font(650, 14, 3.0))
	head.add_child(title)
	col.add_child(MenuStyle.gap(10))
	var top_rule: = MarginContainer.new()
	top_rule.add_theme_constant_override("margin_left", 14)
	top_rule.add_theme_constant_override("margin_right", 14)
	top_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_rule.add_child(MenuStyle.rule(0.0, Dossier.HAIR))
	col.add_child(top_rule)
	col.add_child(MenuStyle.gap(14))


	var cols: = HBoxContainer.new()
	cols.add_theme_constant_override("separation", 0)
	cols.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(cols)
	var acts: = _column(cols, ACTION_W)
	cols.add_child(_air(RULE_AIR))
	var vrule: = ColorRect.new()
	vrule.color = Dossier.HAIR
	vrule.custom_minimum_size = Vector2(1.0, 0.0)
	vrule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cols.add_child(vrule)
	cols.add_child(_air(RULE_AIR))
	var left: = _column(cols, ROW_W)
	cols.add_child(_air(COL_GAP))
	var right: = _column(cols, ROW_W)


	_make_button(acts, "RESUME", close)


	_pause_all_btn = _make_button(acts, "PAUSE FOR EVERYONE", func() -> void : pause_all_pressed.emit())
	_pause_all_btn.visible = false
	_pause_all_note = MenuStyle.note("", MenuStyle.MUTE, ACTION_W - 14.0)
	_pause_all_note.visible = false
	acts.add_child(_indent(_pause_all_note))



	_tutorial_btn = _make_button(acts, "TUTORIAL", _start_tutorial)
	_tutorial_btn.visible = false
	_forfeit_btn = _make_button(acts, "FORFEIT", _forfeit_press)
	_forfeit_note = MenuStyle.note("", MenuStyle.WARN, ACTION_W - 14.0)
	_forfeit_note.visible = false
	acts.add_child(_indent(_forfeit_note))
	_make_button(acts, "QUIT TO MAIN MENU", func() -> void : quit_pressed.emit())

	if PerfLab.enabled:
		_make_button(acts, "PERFORMANCE", func() -> void : lab_pressed.emit())




	_report_btn = _make_button(acts, "SAVE MATCH REPORT", _save_report)
	_report_note = MenuStyle.note("", MenuStyle.MUTE, ACTION_W - 14.0)
	acts.add_child(_indent(_report_note))


	if ClipShare.usable():
		_make_button(acts, "SHARE A CLIP", func() -> void : ClipSharePanel.open(self))



	_problem_btn = _make_button(acts, "REPORT A PROBLEM", _report_problem)
	_problem_field = MenuStyle.field("what happened?", ACTION_W)
	_problem_field.max_length = 300
	_problem_field.visible = false
	_problem_field.text_submitted.connect( func(_t: String) -> void : _send_problem())
	_problem_field.focus_entered.connect( func() -> void : PlayLog.typing = true)
	_problem_field.focus_exited.connect( func() -> void : PlayLog.typing = false)
	acts.add_child(_problem_field)
	_send_btn = _make_button(acts, "SEND", _send_problem)
	_send_btn.visible = false
	_problem_note = MenuStyle.note("", MenuStyle.DIM, ACTION_W - 14.0)
	_problem_note.visible = false
	acts.add_child(_indent(_problem_note))


	left.add_child(MenuStyle.section("Display"))


	_gfx_row = MenuStyle.stepper_row("Graphics", "", _nudge_graphics, ROW_W)
	_gfx_row.pressed.connect( func() -> void : _nudge_graphics(1))
	_gfx_row.focus_entered.connect( func() -> void : _focus = _buttons.find(_gfx_row))
	_gfx_row.mouse_entered.connect( func() -> void : _gfx_row.grab_focus())
	left.add_child(_gfx_row)
	_buttons.append(_gfx_row)
	_gfx_note = MenuStyle.note("", MenuStyle.DIM, ROW_W - 14.0)
	left.add_child(_indent(_gfx_note))
	left.add_child(_indent(MenuStyle.note("renderer " + Quality.renderer_label().to_lower(), 
		MenuStyle.MUTE, ROW_W - 14.0)))
	left.add_child(MenuStyle.gap(4))

	_display_btn = _option(left, "Display", TesterMenu.display_value(fullscreen), 
		func() -> void : display_toggled.emit())
	_res_btn = _option(left, "Resolution", TesterMenu.res_value(full_res), _toggle_res)
	_aa_btn = _option(left, "Anti-aliasing", TesterMenu.aa_value(aa_mode), _cycle_aa)

	_aa_note = MenuStyle.note("from the next match", MenuStyle.MUTE, ROW_W - 14.0)
	_aa_note.visible = false
	left.add_child(_indent(_aa_note))
	_fps_btn = _option(left, "Frame rate", TesterMenu.fps_value(fps_cap), _cycle_fps)
	_vsync_btn = _option(left, "Vsync", TesterMenu.on_off(vsync), _toggle_vsync)
	_cam_btn = _option(left, "Camera speed", "%d%%" % roundi(cam_speed * 100.0), _cycle_cam_speed)
	_show_fps_btn = _option(left, "Show FPS", TesterMenu.on_off(show_fps_on), _toggle_show_fps)
	_reflect_btn = _option(left, "Water reflections", TesterMenu.on_off(reflections_on), 
		_toggle_reflections)

	left.add_child(MenuStyle.gap(12))
	left.add_child(MenuStyle.section("Game"))
	_cleanup_btn = _option(left, "Bodies & wrecks", TesterMenu.cleanup_value(cleanup_idx), 
		_cycle_cleanup)
	_blood_btn = _option(left, "Blood", TesterMenu.on_off(blood_on), _toggle_blood)

	_record_btn = _option(left, "Record replays", TesterMenu.on_off(record_replays_on), _toggle_record_replays)
	_record_btn.visible = ReplayRec.allowed




	right.add_child(MenuStyle.section("Sound"))
	_sound.add(SoundRows.MASTER, _slider_on(right))
	_sound.add(SoundRows.EFFECTS, _slider_on(right))

	if SoundRows.shown(SoundRows.SHOUTS):
		_sound.add(SoundRows.SHOUTS, _slider_on(right))
	_sound.add(SoundRows.MUSIC, _slider_on(right))


	_voice_row = _slider(right, "Radio", voice_level, _drag_voice)


	if SoundRows.shown(SoundRows.HQ):
		_sound.add(SoundRows.HQ, _slider_on(right))




	right.add_child(MenuStyle.gap(12))
	right.add_child(MenuStyle.section("Interface"))
	if HUD_LOOK.on:
		_ui_size_row = HUD_SIZE.row(ROW_W)
		_ui_size_row.focus_entered.connect( func() -> void : _focus = _buttons.find(_ui_size_row))
		_ui_size_row.mouse_entered.connect( func() -> void : _ui_size_row.grab_focus())
		right.add_child(_ui_size_row)
		_buttons.append(_ui_size_row)

	if CommandLayout.READY:
		_layout_btn = _option(right, "Orders layout", CommandLayout.word(), _toggle_layout)
	_markers_btn = _option(right, "Unit markers", TesterMenu.markers_value(markers_idx), 
		_cycle_markers)

	_marks_opacity_row = _slider(right, "Marker opacity", marks_opacity, _drag_marks_opacity)
	_marks_opacity_row.visible = not UserArgs.args.has("--oldunitmarks")
	_soldier_ui_btn = _option(right, "Unit UI", TesterMenu.on_off(soldier_ui_on), 
		_toggle_soldier_ui)
	_bubbles_btn = _option(right, "Speech bubbles", TesterMenu.on_off(bubbles_on), 
		_toggle_bubbles)

	col.add_child(MenuStyle.gap(16))
	col.add_child(_indent(MenuStyle.hint("ESC resume      ←→ graphics      ↑↓ choose      ENTER select")))

	_apply_gfx_label()
	_wire_markers()



func _column(into: Node, w: float) -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.custom_minimum_size = Vector2(w, 0.0)
	v.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	into.add_child(v)
	return v



func _air(w: float) -> Control:
	var c: = Control.new()
	c.custom_minimum_size = Vector2(w, 0.0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func open() -> void :
	if is_open:
		return
	is_open = true
	_disarm_forfeit()
	if _forfeit_btn != null:
		_forfeit_btn.visible = forfeit_available
	if _tutorial_btn != null:
		_tutorial_btn.visible = HUD_LOOK.on and _guide() != null
	if _report_btn != null:
		_report_btn.visible = PlayLog.on
		_report_btn.text = "SAVE MATCH REPORT"
		_report_note.visible = PlayLog.on

		_report_note.text = "press L in the match to send a note about a moment"\
		if SkirmishNote.for_match(get_parent()) else "press M in a match to mark a moment for it"
		_report_note.add_theme_color_override("font_color", MenuStyle.MUTE)
	if _problem_btn != null:
		_problem_btn.visible = SentryReport.on
		_problem_btn.text = "REPORT A PROBLEM"
		_problem_field.visible = false
		_problem_field.text = ""
		_send_btn.visible = false
		_problem_note.visible = false
		if SentryReport.on and DisplayServer.get_name() != "headless":

			_shot = get_viewport().get_texture().get_image()
	_screen.visible = true
	_icon.visible = false
	_sound.refresh()
	_grab(0)
	opened.emit()



func _guide() -> Node:
	var g: = get_parent()
	var cl = g.get("command") if g != null else null
	var gd = cl.get("_guide") if cl != null and is_instance_valid(cl) else null
	return gd as Node if gd != null and is_instance_valid(gd) and (gd as Node).has_method(&"set_on") else null



func _start_tutorial() -> void :
	var gd: = _guide()
	close()
	if gd != null:
		gd.call(&"set_on", true)


func close() -> void :
	if not is_open:
		return
	is_open = false
	_disarm_forfeit()
	_screen.visible = false
	_icon.visible = true
	_shot = null


	var f: = get_viewport().gui_get_focus_owner()
	if f != null:
		f.release_focus()
	closed.emit()





func _save_report() -> void :
	_disarm_forfeit()
	var at: = PlayLog.save_report()
	if at != "":
		_report_btn.text = "REPORT SAVED"
		_report_note.text = "on your desktop: %s" % at.get_file()
		if not SentryReport.on:
			_report_note.text += "\nsend it to RBGames on Discord"
		_report_note.add_theme_color_override("font_color", MenuStyle.DIM)
	else:
		_report_note.text = "could not save it: %s" % PlayLog.last_report_error
		_report_note.add_theme_color_override("font_color", MenuStyle.WARN)



func _report_problem() -> void :
	_disarm_forfeit()
	_problem_field.visible = true
	_send_btn.visible = true
	_problem_note.visible = false
	_problem_field.grab_focus()


func _send_problem() -> void :
	var words: = _problem_field.text.strip_edges()
	if words == "":
		words = "(no words)"
	var went: = SentryReport.send_report(words, Array(PlayLog.record_paths()), _shot)
	_problem_field.visible = false
	_send_btn.visible = false
	_problem_note.visible = true
	if went:
		_problem_btn.text = "REPORTED"
		_problem_note.text = "sent to RBGames"
		_problem_note.add_theme_color_override("font_color", MenuStyle.DIM)
	else:
		_problem_note.text = "could not send it"
		_problem_note.add_theme_color_override("font_color", MenuStyle.WARN)
	_grab(0)




func set_forfeit_available(on: bool, battle: = false) -> void :
	forfeit_available = on
	end_battle = battle
	if _forfeit_btn != null:
		_forfeit_btn.visible = on
	_disarm_forfeit()




func set_pause_all(shown: bool, held: bool, left: int) -> void :
	if _pause_all_btn == null:
		return
	_pause_all_btn.visible = shown and (held or left > 0)
	_pause_all_btn.text = "RESUME FOR EVERYONE" if held else "PAUSE FOR EVERYONE"
	_pause_all_note.visible = shown
	if held:
		_pause_all_note.text = "starts after a count of three"
	elif left <= 0:
		_pause_all_note.text = "no pauses left for you this match"
	else:
		_pause_all_note.text = "stops the match for every player  ·  %d left" % left




func _forfeit_press() -> void :
	if not _forfeit_armed:
		_forfeit_armed = true
		_forfeit_btn.text = "CONFIRM END BATTLE" if end_battle else "CONFIRM FORFEIT"
		_forfeit_btn.add_theme_color_override("font_color", MenuStyle.WARN)
		_forfeit_btn.add_theme_color_override("font_focus_color", MenuStyle.WARN)
		_forfeit_btn.add_theme_color_override("font_hover_color", MenuStyle.WARN)
		_forfeit_note.text = "the fight stops here, judged on what each side has left"\
		if end_battle else "the match is handed to the enemy: they win, you lose"
		_forfeit_note.visible = true
		return
	_disarm_forfeit()
	if end_battle:
		end_battle_pressed.emit()
	else:
		forfeit_pressed.emit()


func _disarm_forfeit() -> void :
	_forfeit_armed = false
	if _forfeit_btn == null:
		return
	_forfeit_btn.text = "END BATTLE" if end_battle else "FORFEIT"
	_forfeit_btn.add_theme_color_override("font_color", MenuStyle.DIM)
	_forfeit_btn.add_theme_color_override("font_focus_color", MenuStyle.INK)
	_forfeit_btn.add_theme_color_override("font_hover_color", MenuStyle.INK)
	if _forfeit_note != null:
		_forfeit_note.visible = false


func set_graphics_preset(p: int) -> void :
	graphics_preset = clampi(p, TesterMenu.FIRST_PRESET, mini(TesterMenu.LAST_PRESET, CardMemory.ceiling()))
	_apply_gfx_label()


func set_fullscreen(on: bool) -> void :
	fullscreen = on
	MenuStyle.set_value(_display_btn, TesterMenu.display_value(fullscreen))


func set_cam_speed(s: float) -> void :
	cam_speed = s
	if _cam_btn != null:
		MenuStyle.set_value(_cam_btn, "%d%%" % roundi(cam_speed * 100.0))


func _cycle_cam_speed() -> void :
	var speeds: Array = Game.CAM_SPEEDS
	var i: = 0
	for k in speeds.size():
		if absf(float(speeds[k]) - cam_speed) < 0.01:
			i = k
	set_cam_speed(float(speeds[(i + 1) % speeds.size()]))
	cam_speed_changed.emit(cam_speed)


func set_full_res(on: bool) -> void :
	full_res = on
	if _res_btn != null:
		MenuStyle.set_value(_res_btn, TesterMenu.res_value(full_res))


func _toggle_res() -> void :
	set_full_res( not full_res)
	res_changed.emit(full_res)


func set_aa_mode(mode: int) -> void :
	aa_mode = clampi(mode, -1, Quality.AA_NAME.size() - 1)
	MenuStyle.set_value(_aa_btn, TesterMenu.aa_value(aa_mode))
	_apply_gfx_label()


func set_fps_cap(cap: int) -> void :
	fps_cap = maxi(cap, 0)
	MenuStyle.set_value(_fps_btn, TesterMenu.fps_value(fps_cap))


func set_vsync(on: bool) -> void :
	vsync = on
	MenuStyle.set_value(_vsync_btn, TesterMenu.on_off(vsync))


func _cycle_fps() -> void :
	var i: = MatchConfig.FPS_CAPS.find(fps_cap)
	set_fps_cap(int(MatchConfig.FPS_CAPS[(i + 1) % MatchConfig.FPS_CAPS.size()]))
	fps_changed.emit(fps_cap)


func set_show_fps(on: bool) -> void :
	show_fps_on = on
	MenuStyle.set_value(_show_fps_btn, TesterMenu.on_off(show_fps_on))


func _toggle_show_fps() -> void :
	set_show_fps( not show_fps_on)
	show_fps_changed.emit(show_fps_on)


func _toggle_vsync() -> void :
	set_vsync( not vsync)
	vsync_changed.emit(vsync)


func set_cleanup(idx: int) -> void :
	cleanup_idx = clampi(idx, 0, Game.CLEANUP_NAME.size() - 1)
	MenuStyle.set_value(_cleanup_btn, TesterMenu.cleanup_value(cleanup_idx))


func set_unit_markers(idx: int) -> void :
	markers_idx = clampi(idx, 0, UnitBadge.MARKER_NAME.size() - 1)
	MenuStyle.set_value(_markers_btn, TesterMenu.markers_value(markers_idx))


func _cycle_markers() -> void :
	set_unit_markers((markers_idx + 1) % UnitBadge.MARKER_NAME.size())
	markers_changed.emit(markers_idx)


func set_speech_bubbles(on: bool) -> void :
	bubbles_on = on
	MenuStyle.set_value(_bubbles_btn, TesterMenu.on_off(bubbles_on))


func _toggle_bubbles() -> void :
	set_speech_bubbles( not bubbles_on)
	bubbles_changed.emit(bubbles_on)


func set_soldier_ui(on: bool) -> void :
	soldier_ui_on = on
	MenuStyle.set_value(_soldier_ui_btn, TesterMenu.on_off(soldier_ui_on))



func _toggle_layout() -> void :
	CommandLayout.set_on( not CommandLayout.on)
	MenuStyle.set_value(_layout_btn, CommandLayout.word())


func _toggle_soldier_ui() -> void :
	set_soldier_ui( not soldier_ui_on)
	soldier_ui_changed.emit(soldier_ui_on)


func set_blood(on: bool) -> void :
	blood_on = on
	MenuStyle.set_value(_blood_btn, TesterMenu.on_off(blood_on))


func _toggle_blood() -> void :
	set_blood( not blood_on)
	blood_changed.emit(blood_on)


func set_record_replays(on: bool) -> void :
	record_replays_on = on
	MenuStyle.set_value(_record_btn, TesterMenu.on_off(record_replays_on))


func _toggle_record_replays() -> void :

	if not record_replays_on and ReplayWarnCard.enabled:
		ReplayWarnCard.put_up(self, _record_replays_answered)
		return
	set_record_replays( not record_replays_on)
	record_replays_changed.emit(record_replays_on)



func _record_replays_answered(yes: bool) -> void :
	if yes and not record_replays_on:
		set_record_replays(true)
		record_replays_changed.emit(true)


func set_reflections(on: bool) -> void :
	reflections_on = on
	MenuStyle.set_value(_reflect_btn, TesterMenu.on_off(reflections_on))


func _toggle_reflections() -> void :
	set_reflections( not reflections_on)
	reflections_changed.emit(reflections_on)




func _refresh_reflections() -> void :
	var g: = get_parent()
	if g != null and g.has_method("water_reflections"):
		set_reflections(bool(g.call("water_reflections")))


func set_voice_level(v: float) -> void :
	voice_level = clampf(v, 0.0, 1.0)
	MenuStyle.set_slider(_voice_row, voice_level)



func _drag_voice(v: float) -> void :
	voice_level = clampf(v, 0.0, 1.0)
	voice_changed.emit(voice_level)



func _nudge_voice(d: int) -> void :
	var was: = voice_level
	set_voice_level(snappedf(voice_level + 0.05 * d, 0.05))
	if voice_level != was:
		voice_changed.emit(voice_level)


func set_marks_opacity(v: float) -> void :
	marks_opacity = clampf(v, 0.0, 1.0)
	MenuStyle.set_slider(_marks_opacity_row, marks_opacity)



func _drag_marks_opacity(v: float) -> void :
	marks_opacity = clampf(v, 0.0, 1.0)
	marks_opacity_changed.emit(marks_opacity)



func _nudge_marks_opacity(d: int) -> void :
	var was: = marks_opacity
	set_marks_opacity(snappedf(marks_opacity + 0.05 * d, 0.05))
	if marks_opacity != was:
		marks_opacity_changed.emit(marks_opacity)




func _nudge(d: int) -> void :
	if _sound.nudge(d):
		return
	if _voice_row != null and _voice_row.has_focus():
		_nudge_voice(d)
	elif _marks_opacity_row != null and _marks_opacity_row.has_focus():
		_nudge_marks_opacity(d)
	elif _ui_size_row != null and _ui_size_row.has_focus():
		HUD_SIZE.nudge(_ui_size_row, d)
	else:
		_nudge_graphics(d)







func _wire_markers() -> void :
	var g: = get_parent()
	if g == null or not g.has_method("set_unit_markers"):
		return
	set_unit_markers(int(g.get("unit_markers")))
	markers_changed.connect(Callable(g, "set_unit_markers"))
	if g.has_method("set_marks_opacity"):
		set_marks_opacity(float(g.call("marks_opacity")))
		marks_opacity_changed.connect(Callable(g, "set_marks_opacity"))
	if g.has_method("set_speech_bubbles"):
		set_speech_bubbles(bool(g.speech_bubbles()))
		bubbles_changed.connect(Callable(g, "set_speech_bubbles"))
	if g.has_method("set_soldier_ui"):
		set_soldier_ui(bool(g.get("soldier_ui")))
		soldier_ui_changed.connect(Callable(g, "set_soldier_ui"))
	if g.has_method("set_blood"):
		set_blood(bool(g.call("blood_on")))
		blood_changed.connect(Callable(g, "set_blood"))
	if g.has_method("set_record_replays"):
		set_record_replays(bool(g.get("record_replays")))
		record_replays_changed.connect(Callable(g, "set_record_replays"))
	if g.has_method("set_water_reflections"):
		set_reflections(bool(g.call("water_reflections")))
		reflections_changed.connect(Callable(g, "set_water_reflections"))
	if g.has_method("set_voice_level"):
		set_voice_level(float(g.call("voice_level")))
		voice_changed.connect(Callable(g, "set_voice_level"))
	if g.has_method("set_show_fps"):
		set_show_fps(bool(g.get("show_fps")))
		show_fps_changed.connect(Callable(g, "set_show_fps"))
	_sound.refresh()




func _indent(c: Control) -> MarginContainer:
	var m: = MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	return m



func _make_button(into: Node, text: String, cb: Callable) -> Button:
	var b: = MenuStyle.item(text, ACTION_W)
	b.pressed.connect(cb)
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void : b.grab_focus())
	into.add_child(b)
	_buttons.append(b)
	return b


func _option(into: Node, label: String, value: String, cb: Callable) -> Button:
	var b: = MenuStyle.option_row(label, value, ROW_W)
	b.pressed.connect(cb)
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void : b.grab_focus())
	into.add_child(b)
	_buttons.append(b)
	return b




func _slider(into: Node, label: String, value: float, cb: Callable) -> Button:
	var b: = MenuStyle.slider_row(label, value, cb, ROW_W)
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void : b.grab_focus())
	into.add_child(b)
	_buttons.append(b)
	return b



func _slider_on(into: Node) -> Callable:
	return func(label: String, value: float, cb: Callable) -> Button:
		return _slider(into, label, value, cb)



func _ring() -> Array[Button]:
	var out: Array[Button] = []
	for b in _buttons:
		if b.visible:
			out.append(b)
	return out


func _grab(i: int) -> void :
	var ring: = _ring()
	if ring.is_empty():
		return
	var at: = wrapi(i, 0, ring.size())
	ring[at].grab_focus()
	_focus = _buttons.find(ring[at])


func _ring_focus() -> int:
	var ring: = _ring()
	var f: = get_viewport().gui_get_focus_owner()
	var at: = ring.find(f) if f is Button else -1
	if at < 0 and _focus >= 0 and _focus < _buttons.size():
		at = ring.find(_buttons[_focus])
	return maxi(at, 0)




func _nudge_graphics(d: int) -> void :
	var was: = graphics_preset
	graphics_preset = clampi(graphics_preset + d, TesterMenu.FIRST_PRESET, 
		mini(TesterMenu.LAST_PRESET, CardMemory.ceiling()))
	if graphics_preset != was:
		_apply_gfx_label()
		graphics_changed.emit(graphics_preset)
		_refresh_reflections()


func _apply_gfx_label() -> void :
	var i: = clampi(graphics_preset, 0, Quality.LEVELS - 1)
	MenuStyle.set_value(_gfx_row, Quality.PRESET_NAME[i], MenuStyle.ACCENT)
	if _gfx_note != null:
		_gfx_note.text = TesterMenu.preset_note(i, aa_mode)


func _cycle_aa() -> void :
	if Quality.is_compat():
		return
	set_aa_mode(Quality.aa_next(aa_mode))
	aa_changed.emit(aa_mode)
	if _aa_note != null:
		_aa_note.visible = true


func _cycle_cleanup() -> void :
	set_cleanup((cleanup_idx + 1) % Game.CLEANUP_NAME.size())
	cleanup_changed.emit(cleanup_idx)




func _unhandled_input(e: InputEvent) -> void :
	if not is_open or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	match (e as InputEventKey).keycode:
		KEY_ESCAPE:
			if _forfeit_armed:
				_disarm_forfeit()
			else:
				close()
		KEY_UP, KEY_W:
			_disarm_forfeit()
			_grab(_ring_focus() - 1)
		KEY_DOWN, KEY_S:
			_disarm_forfeit()
			_grab(_ring_focus() + 1)
		KEY_LEFT, KEY_A:
			_nudge(-1)
		KEY_RIGHT, KEY_D:
			_nudge(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:




			if get_viewport().gui_get_focus_owner() is Button:
				return
			var ring: = _ring()
			if not ring.is_empty():
				ring[_ring_focus()].pressed.emit()
		_:
			return
	get_viewport().set_input_as_handled()
