class_name MountTopTool
extends RefCounted


















const DECK_MOUNT: = preload("res://scripts/vehicles/deck_mount.gd")

static var PLATE_COL: = Color(0.62, 0.92, 0.7, 0.98)
static var FULL_COL: = Color(1.0, 0.62, 0.3, 0.98)

const WORLD_WORDS: = preload("res://scripts/ui/world_words.gd")

var cl = null
var up: = false


func _init(layer) -> void :
	cl = layer


func is_open() -> bool:
	return up


func close() -> void :
	up = false



func toggle() -> bool:
	if up:
		close()
		return false
	if launchers().is_empty():
		return false
	cl._end_placing()
	up = true
	return true



func launchers() -> Array:
	var out: Array = []
	if cl == null or not DECK_MOUNT.on:
		return out
	for m in cl.selected_men:
		if m == null or not is_instance_valid(m) or m.get("body") == null or not is_instance_valid(m.body):
			continue
		var s = m.body
		if s.dead or s.downed or s.carrier != null or int(s.team) != int(cl.team) or not DECK_MOUNT.launcher(s):
			continue
		out.append(m)
	return out



func hull_under() -> Vehicle:
	if cl == null or cl.game == null:
		return null
	var cam: Camera3D = cl.game.view_camera()
	if cam == null:
		return null
	var mp: Vector2 = cl.pointer()
	var best: Vehicle = null
	var best_d: float = CommandLayer.VEHICLE_PICK_PIXELS
	for v in cl.game.vehicles:
		if v == null or not is_instance_valid(v) or v.dead or int(v.team) != int(cl.team) or v.heli != null\
		or not cl._mine(v) or DECK_MOUNT.places_on(v) <= 0:
			continue
		var p: Vector3 = v.global_position + Vector3.UP * 1.2
		if cam.is_position_behind(p):
			continue
		var d: float = cam.unproject_position(p).distance_to(mp)
		if d < best_d:
			best_d = d
			best = v
	return best



func input(e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		close()
		return true
	cl._prune_selection()
	if launchers().is_empty():
		close()
		return false
	if not (e is InputEventMouseButton) or not e.pressed or e.shift_pressed:
		return false
	if e.button_index != MOUSE_BUTTON_LEFT and e.button_index != MOUSE_BUTTON_RIGHT:
		return false
	var v: = hull_under()
	close()
	if v != null:
		cl.mount_top(v)
	return true



func draw(ov: CanvasItem) -> void :
	if not up or ov == null or cl == null or cl.game == null or cl.spectating:
		return
	var v: = hull_under()
	var cam: Camera3D = cl.game.view_camera()
	if v == null or cam == null or cam.is_position_behind(v.global_position):
		return
	var cap: int = DECK_MOUNT.places_on(v)
	var free: int = DECK_MOUNT.room(v)
	var n: = mini(launchers().size(), free)
	var text: = "ON TOP %d, %d / %d PLACES" % [n, cap - free, cap]
	var col: = PLATE_COL
	if n <= 0:
		text = "NO ROOM ON TOP  %d / %d" % [cap - free, cap]
		col = FULL_COL

	elif DECK_MOUNT.racked(v):
		text += "   ROCKET RACK %d / %d" % [DECK_MOUNT.rounds(v), DECK_MOUNT.RACK]
	if WORLD_WORDS.on:
		var at: = cam.unproject_position(v.global_position)
		WORLD_WORDS.plate(ov, WORLD_WORDS.old_centre(at.x, at.y + 44.0), text.replace(", ", "  "), 
			WORLD_WORDS.Tone.WARN if n <= 0 else WORLD_WORDS.Tone.SAY)
		return
	var font: = ThemeDB.fallback_font
	var fs: = 15
	var w: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var mid: = cam.unproject_position(v.global_position)
	var p: = Vector2(mid.x - w * 0.5, mid.y + 44.0)
	ov.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), Vector2(w + 16.0, float(fs) + 11.0)), 
		Color(0.0, 0.0, 0.0, 0.62))
	ov.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
