extends RefCounted






































const PLAYER_ENV: = "DEFILADE_PLAY"

const STAGED: = "scripts/vehicles/helicopter.gd, line 1799: Identifier \"DISC_CLEAR\" not declared in the current scope."




static func caught(tree: SceneTree, whole: bool) -> bool:
	var args: = _args()
	if args.has("--nobootguard"):
		return false
	var staged: = args.has("--bootguardtest")
	if whole and not staged:
		return false
	var what: = STAGED if staged else broken_script()
	print("[boot] the game's code did not all compile%s -- %s" % [
		" (staged by --bootguardtest)" if staged else "", 
		what if what != "" else "this run's log does not say which script"])
	if OS.get_environment(PLAYER_ENV) != "1" or DisplayServer.get_name() == "headless":
		return false
	OS.alert(words(what), "Defilade")
	tree.quit(3)
	return true



static func words(what: String) -> String:
	var s: = "Some of the game's code didn't compile when it started, so parts of it wouldn't work. A session was probably halfway through saving a change."
	if what != "":
		s += "\n\n" + what
	return s + "\n\nClose this and start the game again in a minute."





static func broken_script() -> String:
	var path: = str(ProjectSettings.get_setting("debug/file_logging/log_path", "user://logs/godot.log"))
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return first_failure(f.get_as_text())





static func first_failure(text: String) -> String:
	var lines: = text.split("\n")
	for i in lines.size():
		var l: = lines[i]
		var at: = l.find("SCRIPT ERROR: ")
		if at < 0 or l.contains("Failed to compile depended scripts"):
			continue
		var kind: = l.find("Parse Error: ", at)
		if kind < 0:
			kind = l.find("Compile Error: ", at)
		if kind < 0:
			continue
		var why: = l.substr(l.find(": ", kind) + 2).strip_edges()
		var where: = ""
		if i + 1 < lines.size():
			var nx: = lines[i + 1]
			var a: = nx.find("GDScript::reload (")
			var b: = nx.rfind(")")
			if a >= 0 and b > a + 18:
				where = nx.substr(a + 18, b - a - 18).trim_prefix("res://")
		if where == "":
			return why
		var c: = where.rfind(":")
		if c > 0 and where.substr(c + 1).is_valid_int():
			return "%s, line %s: %s" % [where.substr(0, c), where.substr(c + 1), why]
		return "%s: %s" % [where, why]
	return ""




static func _args() -> PackedStringArray:
	if not OS.has_feature("devflags") and (OS.has_feature("template") or OS.has_feature("tester")):
		return PackedStringArray()
	return OS.get_cmdline_user_args()
