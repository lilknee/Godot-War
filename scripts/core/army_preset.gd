class_name ArmyPreset
extends RefCounted



















const DIR: = "user://army_presets"




const NAME_MAX: = 40


static func _dir_ok() -> bool:
	if DirAccess.dir_exists_absolute(DIR):
		return true
	return DirAccess.make_dir_recursive_absolute(DIR) == OK






static func slug(name: String) -> String:
	var s: = ""
	for c in name.strip_edges().to_lower():
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			s += c
		elif c == " " or c == "-" or c == "_":
			s += "-"
	while s.contains("--"):
		s = s.replace("--", "-")
	s = s.strip_edges().lstrip("-").rstrip("-")
	return s.substr(0, NAME_MAX)









static func list() -> Array:
	var out: Array = []
	if not DirAccess.dir_exists_absolute(DIR):
		return out
	var d: = DirAccess.open(DIR)
	if d == null:
		return out
	for f in d.get_files():
		if not f.ends_with(".json"):
			continue
		var got: = _read_file(DIR.path_join(f))
		if got.is_empty():
			continue
		out.append(String(got.get("name", f.get_basename())))
	out.sort()
	return out


static func _read_file(path: String) -> Dictionary:
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var got: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	return got if got is Dictionary else {}





static func write(name: String, armies: Array) -> bool:
	var s: = slug(name)
	if s.is_empty() or armies.is_empty() or not _dir_ok():
		return false
	var payload: = {"name": name.strip_edges().substr(0, NAME_MAX), 
		"armies": []}
	for a: Army in armies:
		(payload["armies"] as Array).append(a.to_dict())
	var f: = FileAccess.open(DIR.path_join(s + ".json"), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	return true










static func read(name: String, sides: = 0) -> Array:
	var got: = _read_file(DIR.path_join(slug(name) + ".json"))
	var out: Array = []
	for d in got.get("armies", []):
		if d is Dictionary:
			out.append(Army.from_dict(d))
	if out.is_empty():
		return out
	while out.size() < sides:
		out.append((out[out.size() - 1] as Army).duplicate_army())
	return out


static func erase(name: String) -> bool:
	var s: = slug(name)
	if s.is_empty():
		return false
	var path: = DIR.path_join(s + ".json")
	if not FileAccess.file_exists(path):
		return false
	return DirAccess.remove_absolute(path) == OK
