class_name UserDirMove
extends RefCounted


















const OLD_NAME: = "AI Cover System"
const MARK: = ".moved_from_ai_cover_system"
const SKIP: = ["logs", "play_logs", "shader_cache", "vulkan", "thumbnails", 
	"report-files.zip"]


static var moved: = 0


static func run() -> void :
	moved = 0
	var now: = OS.get_user_data_dir()
	if now.get_file() == OLD_NAME:
		return
	if FileAccess.file_exists(now.path_join(MARK)):
		return
	var old: = ""
	for parent in ["Godot", "godot"]:
		var p: = OS.get_data_dir().path_join(parent).path_join("app_userdata").path_join(OLD_NAME)
		if DirAccess.dir_exists_absolute(p):
			old = p
			break
	if old == "":
		return
	DirAccess.make_dir_recursive_absolute(now)
	moved = _copy(old, now, true)
	var f: = FileAccess.open(now.path_join(MARK), FileAccess.WRITE)
	if f != null:
		f.store_string("%s: %d files from %s\n" % [Time.get_datetime_string_from_system(), 
			moved, old])
		f.close()
	if moved > 0:
		print("[userdir] %d saved files carried over from %s" % [moved, old])


static func _copy(src: String, dst: String, top: bool) -> int:
	var d: = DirAccess.open(src)
	if d == null:
		return 0
	var n: = 0
	for name in d.get_files():
		if top and SKIP.has(name):
			continue
		var to: = dst.path_join(name)
		if FileAccess.file_exists(to):
			continue
		if DirAccess.copy_absolute(src.path_join(name), to) == OK:
			n += 1
	for sub in d.get_directories():
		if top and SKIP.has(sub):
			continue
		DirAccess.make_dir_recursive_absolute(dst.path_join(sub))
		n += _copy(src.path_join(sub), dst.path_join(sub), false)
	return n
