class_name MetalCacheGuard
extends RefCounted


























const FULL_BYTES: = 1000 * 1024 * 1024

static var on: = not UserArgs.args.has("--nometalguard")

static var full_bytes: = _line()

static var last_removed: = 0



static func check() -> int:
	last_removed = 0
	if not on or OS.get_name() != "macOS" or DisplayServer.get_name() == "headless":
		return 0

	if RenderingServer.get_rendering_device() == null:
		return 0
	var folder: = own_folder()
	if folder == "":
		return 0
	var most: = biggest(folder)
	last_removed = sweep(folder, full_bytes)
	if last_removed > 0:
		print("[metalcache] the Mac's shader cache was full (its biggest file %d MB): %d file(s) removed, the next launch compiles its shaders once" % [
			most / 1048576, last_removed])
	else:
		print("[metalcache] the Mac's shader cache: its biggest file %d MB of %d" % [most / 1048576, full_bytes / 1048576])
	return last_removed










static func strategy() -> String:
	return "lazy" if OS.get_environment("GODOT_MTL_SHADER_LOAD_STRATEGY") == "lazy" else "immediate"




static func log_strategy() -> void :
	if OS.get_name() != "macOS" or DisplayServer.get_name() == "headless":
		return

	if RenderingServer.get_rendering_device() == null or RenderingServer.get_current_rendering_driver_name() != "metal":
		return
	if strategy() == "lazy":
		print("[metal] shaders compiled when first drawn (lazy)")
	else:
		print("[metal] every shader variant compiled as it is made (the engine's default)")


static func _line() -> int:
	for a in UserArgs.args:
		if a.begins_with("--metalguard-mb="):
			return maxi(1, int(a.substr(16))) * 1024 * 1024
	return FULL_BYTES



static func biggest(folder: String) -> int:
	var most: = 0
	if not DirAccess.dir_exists_absolute(folder):
		return 0
	for sub in DirAccess.get_directories_at(folder):
		var d: = folder.path_join(sub)
		for name in DirAccess.get_files_at(d):
			if name.ends_with(".data") and (name.begins_with("libraries") or name.begins_with("functions")):
				most = maxi(most, FileAccess.get_size(d.path_join(name)))
	return most



static func own_folder() -> String:
	var out: Array = []
	if OS.execute("/usr/bin/getconf", PackedStringArray(["DARWIN_USER_CACHE_DIR"]), out) != 0 or out.is_empty():
		return ""
	var root: = String(out[0]).strip_edges()
	if not root.begins_with("/"):
		return ""
	var id: = bundle_id(OS.get_executable_path())
	if id == "?":
		return ""
	return root.path_join(id).path_join("com.apple.metal") if id != "" else root.path_join("com.apple.metal")




static func bundle_id(exe: String) -> String:
	var plist: = exe.get_base_dir().get_base_dir().path_join("Info.plist")
	if not FileAccess.file_exists(plist):
		return ""
	var text: = FileAccess.get_file_as_string(plist)
	var at: = text.find("<key>CFBundleIdentifier</key>")
	if at < 0:
		return "?"
	var a: = text.find("<string>", at)
	var b: = text.find("</string>", a)
	if a < 0 or b < 0:
		return "?"
	var id: = text.substr(a + 8, b - a - 8).strip_edges()
	return id if id != "" and not id.contains("/") and not id.contains("..") else "?"




static func sweep(folder: String, full_bytes: int) -> int:
	var removed: = 0
	if not DirAccess.dir_exists_absolute(folder):
		return 0
	for sub in DirAccess.get_directories_at(folder):
		var d: = folder.path_join(sub)
		for name in DirAccess.get_files_at(d):
			if not name.ends_with(".data"):
				continue
			if not (name.begins_with("libraries") or name.begins_with("functions")):
				continue
			var path: = d.path_join(name)
			if FileAccess.get_size(path) < full_bytes:
				continue
			if DirAccess.remove_absolute(path) == OK:
				removed += 1
				var index: = path.trim_suffix(".data") + ".list"
				if FileAccess.file_exists(index):
					DirAccess.remove_absolute(index)
	return removed
