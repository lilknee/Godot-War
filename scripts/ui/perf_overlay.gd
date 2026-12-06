class_name PerfOverlay
extends CanvasLayer






























const REFRESH: = 0.25

var game: Node = null


var always: = false

var _label: Label
var _bg: PanelContainer


var _box: StyleBoxFlat
var _bare: StyleBoxEmpty
var _frames: PackedFloat32Array = PackedFloat32Array()
var _t: = 0.0
var _armed: = false

var _full: = false



var _hush: = false
var _was_full: = false


func _ready() -> void :
	layer = 45
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bg = PanelContainer.new()
	_box = StyleBoxFlat.new()
	_box.bg_color = Color(0.0, 0.0, 0.0, 0.62)
	_box.content_margin_left = 8
	_box.content_margin_right = 8
	_box.content_margin_top = 4
	_box.content_margin_bottom = 5


	if HudLook.on and HudLook.u2_rest:
		_box.bg_color = Color(HudLook.SMOKE, 0.74)
		_box.set_corner_radius_all(HudLook.R_PANE)
		_box.corner_detail = 6
		_box.set_border_width_all(1)
		_box.border_color = Color(1.0, 1.0, 1.0, 0.14)
		_box.content_margin_left = 10
		_box.content_margin_right = 10
		_box.content_margin_top = 6
		_box.content_margin_bottom = 7
	_bare = StyleBoxEmpty.new()
	_bare.content_margin_left = 4
	_bg.position = Vector2(8.0, 8.0)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	_label.add_theme_constant_override("shadow_offset_x", 1)
	_label.add_theme_constant_override("shadow_offset_y", 1)
	_bg.add_child(_label)
	_dress()
	visible = always and not _hush




func set_top(y: float) -> void :
	_top = y
	_place()




var _top: = 8.0


func _place() -> void :
	if _bg == null:
		return
	var y: = _top
	if TopRow.on:
		var b: = TopRow.bottom()
		if b > 0.0:
			y = maxf(y, b + TopRow.GAP)
	if not is_equal_approx(_bg.position.y, y):
		_bg.position.y = y



func set_always(on: bool) -> void :
	always = on
	visible = (always and not _hush) or _full
	_t = 0.0
	if _label != null:
		_dress()




func set_hush(on: bool) -> void :
	if on == _hush:
		return
	_hush = on
	if on:
		_was_full = _full
		if _full:
			toggle()
	elif _was_full and not _full:
		_was_full = false
		toggle()
	visible = (always and not _hush) or _full
	_t = 0.0


func toggle() -> void :
	_full = not _full
	visible = (always and not _hush) or _full
	_frames.clear()
	_t = 0.0
	var rid: = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, _full)
	_armed = _full
	_dress()


func _process(delta: float) -> void :
	if not visible:
		return
	if _full:
		_frames.append(delta * 1000.0)
		if _frames.size() > 240:
			_frames = _frames.slice(_frames.size() - 240)
	_t -= delta
	if _t > 0.0:
		return
	_t = REFRESH
	_label.text = _text() if _full else _compact()
	_place()





func _compact() -> String:
	var fps: = "%d FPS" % Engine.get_frames_per_second()
	return fps if BuildStamp.STAMP == "" else "%s   %s" % [BuildStamp.label(), fps]





func _dress() -> void :
	_bg.add_theme_stylebox_override("panel", _box if _full else _bare)
	if _full:
		_label.remove_theme_font_override("font")
		_label.add_theme_font_size_override("font_size", 13)
		_label.add_theme_color_override("font_color", Color(0.92, 0.95, 0.88))
		if HudLook.on and HudLook.u2_rest:
			Dossier.type()
			_label.add_theme_font_override("font", Dossier.num_font)
			_label.add_theme_font_size_override("font_size", 12)
			_label.add_theme_color_override("font_color", Dossier.INK)
		_label.remove_theme_constant_override("outline_size")
	else:


		_label.add_theme_font_override("font", MenuStyle.font(600, 14, 1.0))
		_label.add_theme_font_size_override("font_size", 14)
		_label.add_theme_color_override("font_color", MenuStyle.INK)
		_label.add_theme_constant_override("outline_size", 4)
		_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.6))
	_label.text = _text() if _full else _compact()


func _text() -> String:
	var sorted: = _frames.duplicate()
	sorted.sort()
	var n: = sorted.size()
	var med: float = sorted[n / 2] if n > 0 else 0.0
	var p95: float = sorted[mini(n - 1, int(n * 0.95))] if n > 0 else 0.0
	var proc: = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var phys: = FramePacer.physics_ms()
	var draws: = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var vp: = get_viewport()
	var rid: = vp.get_viewport_rid()
	var gpu: = RenderThread.render_time_gpu(rid)
	var rcpu: = RenderThread.render_time_cpu(rid)
	var rt: = Quality.target_px(vp)
	var sc: = vp.scaling_3d_scale
	var preset: = ""
	if game != null and game.get("quality") != null:
		preset = String(Quality.PRESET_NAME[clampi(game.quality.preset, 0, Quality.LEVELS - 1)])
	var lines: = [
		BuildStamp.label(), 
		"%d fps   frame %.1f ms  (p95 %.1f)" % [Engine.get_frames_per_second(), med, p95], 
		"cpu  process %.1f  physics %.1f ms" % [proc, phys], 
		"render  cpu %.1f  gpu %s" % [rcpu, ("%.1f ms" % gpu) if gpu > 0.0 else "n/a"], 
		"draws %d   3D %dx%d of %dx%d" % [draws, int(rt.x * sc), int(rt.y * sc), rt.x, rt.y], 
		"%s   %s   %s" % [preset, Quality.renderer_label(), 
			RenderingServer.get_video_adapter_name()], 
	]


	if game != null and game.get("camera") != null:
		lines.append("zoom %d   men %d px tall" % [roundi(game.camera.size), roundi(float(game.soldier_px))])
	return "\n".join(lines)
