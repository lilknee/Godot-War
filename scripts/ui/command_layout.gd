class_name CommandLayout
extends RefCounted























const PREFS: = "user://display.cfg"


const READY: = true




static var on: bool:
	get:
		if _state < 0:
			_state = 1 if _initial() else 0
		return _state == 1
	set(value):
		_state = 1 if value else 0

static var _state: = -1


static func _initial() -> bool:
	if UserArgs.args.has("--oldcommandui"):
		return false
	if UserArgs.args.has("--newcommandui"):
		return true
	if not READY:
		return false




	var loop: = Engine.get_main_loop()
	if loop != null and loop.get_script() != null:
		return false
	var prefs: = ConfigFile.new()
	if PlainVar.load_config(prefs, PREFS) == OK and prefs.has_section_key("ui", "commandlayout"):
		return String(prefs.get_value("ui", "commandlayout", "NEW")) != "CLASSIC"

	return true


static func set_on(turn_on: bool) -> void :
	on = turn_on
	var prefs: = ConfigFile.new()
	PlainVar.load_config(prefs, PREFS)
	prefs.set_value("ui", "commandlayout", "NEW" if turn_on else "CLASSIC")
	prefs.save(PREFS)



static func word() -> String:
	return "NEW" if on else "CLASSIC"
