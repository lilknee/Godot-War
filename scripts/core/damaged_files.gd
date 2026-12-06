class_name DamagedFiles
extends RefCounted





















const GFX_FALLBACK: = preload("res://scripts/core/graphics_fallback.gd")

static var on: bool = not UserArgs.args.has("--nodamagedfiles")

static var _told: = false
static var _lock: = Mutex.new()

static var file: = ""
static var said: = ""



static func damaged_line(message: String) -> bool:
	return message.contains("File corrupt") and message.contains("pack")



static func file_of(message: String) -> String:
	var at: = message.find("res://")
	if at < 0:
		return ""
	var end: = message.find("\"", at)
	return message.substr(at, end - at) if end > at else message.substr(at, 80)



static func words() -> String:
	return "Some of the game's files on this PC are damaged, so the game cannot run properly.\n\n"\
	+ "To mend them, in Steam: right-click the game, then Properties, then Installed Files, "\
	+ "then \"Verify integrity of game files\". Steam fetches the damaged files again."



static func engine_said(message: String) -> void :
	if _told or not on:
		return
	if not damaged_line(message):
		return
	_lock.lock()
	if not _told:
		_told = true
		file = file_of(message)

		_tell.call_deferred()
	_lock.unlock()



static func _tell() -> void :
	said = words()
	if GFX_FALLBACK.match_begun or UserArgs.args.has("--damagedquiet"):
		return
	OS.alert(said, "Defilade")
	var tree: = Engine.get_main_loop() as SceneTree
	if tree != null:
		tree.quit()
