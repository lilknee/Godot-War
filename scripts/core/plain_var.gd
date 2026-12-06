class_name PlainVar
extends RefCounted
























const WORDS: PackedStringArray = ["SubResource", "ExtResource", "Resource", "Object"]





static func risky(text: String) -> String:
	var n: = text.length()
	for w: String in WORDS:
		var at: = text.find(w)
		while at != -1:
			var end: = at + w.length()
			if end >= n or not _name_char(text.unicode_at(end)):
				return w
			at = text.find(w, at + 1)
	return ""




static func parse(text: String, fallback: Variant = null, what: = "") -> Variant:
	if UserArgs.args.has("--noplainvar"):
		return str_to_var(text)
	var w: = risky(text)
	if w != "":
		_refused(what, w)
		return fallback
	return str_to_var(text)




static func load_config(cfg: ConfigFile, path: String) -> Error:
	if UserArgs.args.has("--noplainvar"):
		return cfg.load(path)
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return FileAccess.get_open_error()
	var text: = f.get_as_text()
	f.close()
	var w: = risky(text)
	if w != "":
		_refused(path, w)
		return ERR_FILE_CORRUPT
	return cfg.parse(text)


static func _name_char(c: int) -> bool:
	return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


static func _refused(what: String, word: String) -> void :
	print("[plain] refused %s: it names %s, which would make Godot build an object or load a file" % [
		what if what != "" else "a value", word])
