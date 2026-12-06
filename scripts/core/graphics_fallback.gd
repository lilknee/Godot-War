class_name GraphicsFallback
extends RefCounted








































const FILE: = "user://graphics_fallback.cfg"
const SECTION: = "fallback"

const MAX_TRIES: = 2
const GOOD_S: = 20.0

const ARGS: = ["--rendering-method", "gl_compatibility", "--rendering-driver", "opengl3", "--render-thread", "safe"]

static var on: bool = not UserArgs.args.has("--nographicsfallback")


static var _closed: = true
static var _lock: = Mutex.new()

static var _active: = false

static var wrote: = ""

static var _kind: = "memory"

static var at_once: bool = not UserArgs.args.has("--oldfallbackwait")

static var spawned: = PackedStringArray()

static var match_begun: = false



static func path() -> String:
	for a in UserArgs.args:
		var s: = String(a)
		if s.begins_with("--gfxfile="):
			return s.substr(10)
	return FILE



static func chip_weak() -> bool:
	for a in UserArgs.args:
		var s: = String(a)
		if s.begins_with("--weakgpu="):
			return s.substr(10) == "integrated"
	var kind: = RenderingServer.get_video_adapter_type()
	if kind != RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU and kind != RenderingDevice.DEVICE_TYPE_CPU:
		return false
	return not RenderingServer.get_video_adapter_vendor().to_lower().contains("apple")




static func refusal(message: String) -> bool:
	var at: = message.find("VkResult error ")
	if at < 0:
		return false

	var i: = at + 15
	var n: = message.length()
	var digits: = ""
	while i < n and (message[i] == "-" or (message[i] >= "0" and message[i] <= "9")):
		digits += message[i]
		i += 1
	return digits == "-2" or digits == "-10"




static func boot(tree: SceneTree) -> bool:
	_closed = true
	_active = false
	if not on or CardMemory.off():
		return false
	var compat: = Quality.is_compat()
	var cfg: = ConfigFile.new()
	var asked: = PlainVar.load_config(cfg, path()) == OK and bool(cfg.get_value(SECTION, "wanted", false))
	_kind = str(cfg.get_value(SECTION, "kind", "memory")) if asked else "memory"
	if compat:
		if asked:
			_active = true
			print("[graphics] the older-PCs start: %s on %s (%s)" % [
				"the graphics card stopped answering in the standard picture" if _kind == "lost"
					else "this PC's chip refused the standard picture", 
				str(cfg.get_value(SECTION, "when", "?")), str(cfg.get_value(SECTION, "why", "?"))])
			if not bool(cfg.get_value(SECTION, "good", false)) and tree != null:
				tree.create_timer(GOOD_S, true, false, true).timeout.connect(_mark_good)
		return false
	if asked:
		var tries: = int(cfg.get_value(SECTION, "tries", 0))
		if tries >= MAX_TRIES and not bool(cfg.get_value(SECTION, "good", false)):
			print("[graphics] the older-PCs start did not live %d times: starting as before" % tries)
			return false
		cfg.set_value(SECTION, "tries", tries + 1)
		cfg.save(path())
		var args: = restart_args()
		print("[graphics] %s on %s: starting again in the older-PCs mode (%s)" % [
			"the graphics card stopped answering" if _kind == "lost" else "this PC's chip refused the standard picture", 
			str(cfg.get_value(SECTION, "when", "?")), " ".join(args)])
		OS.set_restart_on_exit(true, args)
		if tree != null:
			tree.quit()
		return true

	_closed = not chip_weak()
	return false



static func restart_args() -> PackedStringArray:
	var a: = PackedStringArray()
	if not OS.has_feature("template"):

		a.append("--path")
		a.append(ProjectSettings.globalize_path("res://"))
	for s: String in ARGS:
		a.append(s)
	var user: = OS.get_cmdline_user_args()
	if not user.is_empty():
		a.append("--")
		a.append_array(user)
	return a



static func match_started() -> void :
	_closed = true
	match_begun = true



static func engine_said(message: String) -> void :
	if _closed:
		return
	if not refusal(message):
		return
	_lock.lock()
	if not _closed:
		_closed = true
		var cfg: = ConfigFile.new()
		PlainVar.load_config(cfg, path())
		cfg.set_value(SECTION, "wanted", true)
		cfg.set_value(SECTION, "why", message.left(120))
		cfg.set_value(SECTION, "when", Time.get_datetime_string_from_system(false, true))
		cfg.set_value(SECTION, "kind", "memory")
		if not cfg.has_section_key(SECTION, "tries"):
			cfg.set_value(SECTION, "tries", 0)
		cfg.set_value(SECTION, "good", false)
		if cfg.save(path()) == OK:
			wrote = message
			if at_once:
				_start_again_now(cfg)
	_lock.unlock()





static func _start_again_now(cfg: ConfigFile) -> void :
	var tries: = int(cfg.get_value(SECTION, "tries", 0))
	if tries >= MAX_TRIES:
		return
	var args: = restart_args()
	if UserArgs.args.has("--gfxnospawn"):
		cfg.set_value(SECTION, "tries", tries + 1)
		cfg.save(path())
		spawned = args
		return
	if OS.create_process(OS.get_executable_path(), args) <= 0:
		return
	cfg.set_value(SECTION, "tries", tries + 1)
	cfg.save(path())
	OS.kill(OS.get_process_id())


static func _mark_good() -> void :
	var cfg: = ConfigFile.new()
	if PlainVar.load_config(cfg, path()) != OK:
		return
	cfg.set_value(SECTION, "good", true)
	cfg.save(path())
	print("[graphics] the older-PCs start lived %d s: kept for this PC" % int(GOOD_S))



static func active() -> bool:
	return _active



static func note() -> String:
	if not _active:
		return ""
	if _kind == "lost":
		return "; older PCs mode, the graphics card stopped answering in the standard one"
	return "; older PCs mode, this graphics chip could not run the standard one"




static func ask(why: String, kind: String) -> void :
	var cfg: = ConfigFile.new()
	PlainVar.load_config(cfg, path())
	cfg.set_value(SECTION, "wanted", true)
	cfg.set_value(SECTION, "why", why.left(160))
	cfg.set_value(SECTION, "when", Time.get_datetime_string_from_system(false, true))
	cfg.set_value(SECTION, "kind", kind)
	cfg.set_value(SECTION, "tries", 0)
	cfg.set_value(SECTION, "good", false)
	cfg.save(path())
