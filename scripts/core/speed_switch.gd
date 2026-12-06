class_name SpeedSwitch
extends RefCounted





















































const ENV: = "DEFILADE_OLD"




static func old(name: String) -> bool:
	if UserArgs.args.has("--old" + name):
		return true
	var e: = OS.get_environment(ENV).strip_edges().to_lower()
	if e.is_empty():
		return false
	for part in e.replace(";", ",").replace(" ", ",").split(",", false):
		var p: = part.strip_edges()
		if p == name or p == "all":
			return true
	return false
