class_name LostCard
extends RefCounted





























const FILE: = "user://lost_card.cfg"
const SECTION: = "lost"

const PREFS: = "user://tester.cfg"

const LOWEST: = Quality.Preset.MEDIUM


const RDNA1: = "(?i)\\b(RX|Pro)\\s*5[0-9]{3}"

static var on: bool = not UserArgs.args.has("--nolostcard")

static var _closed: = true
static var _lock: = Mutex.new()

static var _card: = ""

static var wrote: = ""
static var did: = ""


static func _arg(prefix: String) -> String:
	for a in UserArgs.args:
		var s: = String(a)
		if s.begins_with(prefix):
			return s.substr(prefix.length())
	return ""



static func path() -> String:
	var p: = _arg("--lostcardfile=")
	return p if p != "" else FILE



static func prefs_path() -> String:
	var p: = _arg("--lostcardprefs=")
	return p if p != "" else PREFS



static func card_name() -> String:
	var g: = _arg("--lostcardgpu=")
	return g if g != "" else RenderingServer.get_video_adapter_name()



static func vulkan() -> bool:
	if UserArgs.args.has("--lostcardvulkan"):
		return true
	return not Quality.is_compat() and RenderingServer.get_current_rendering_driver_name() == "vulkan"



static func rdna1(card: String) -> bool:
	var r: = RegEx.new()
	r.compile(RDNA1)
	return r.search(card) != null



static func lost_line(message: String) -> bool:
	if message.contains("Vulkan device was lost") or message.contains("VK_EXT_device_fault")\
	or message.contains("vkGetDeviceFaultInfoEXT"):
		return true
	var at: = message.find("VkResult error ")
	if at < 0:
		return false

	var i: = at + 15
	var n: = message.length()
	var digits: = ""
	while i < n and (message[i] == "-" or (message[i] >= "0" and message[i] <= "9")):
		digits += message[i]
		i += 1
	return digits == "-4"



static func engine_said(message: String) -> void :
	if _closed:
		return
	if not lost_line(message):
		return
	_lock.lock()
	if not _closed:
		_closed = true
		var cfg: = ConfigFile.new()
		PlainVar.load_config(cfg, path())
		cfg.set_value(SECTION, "count", int(cfg.get_value(SECTION, "count", 0)) + 1)
		cfg.set_value(SECTION, "pending", true)
		cfg.set_value(SECTION, "why", message.left(120))
		cfg.set_value(SECTION, "when", Time.get_datetime_string_from_system(false, true))
		cfg.set_value(SECTION, "card", _card)
		if cfg.save(path()) == OK:
			wrote = message
	_lock.unlock()



static func boot() -> void :
	did = ""
	wrote = ""
	_closed = true
	if not on:
		return
	_card = card_name()
	var cfg: = ConfigFile.new()
	if PlainVar.load_config(cfg, path()) == OK and bool(cfg.get_value(SECTION, "pending", false)):
		var count: = int(cfg.get_value(SECTION, "count", 1))
		var card: = str(cfg.get_value(SECTION, "card", _card))
		if card == "":
			card = _card
		var why: = str(cfg.get_value(SECTION, "why", ""))
		var when : = str(cfg.get_value(SECTION, "when", "?"))
		var gf: GDScript = load("res://scripts/core/graphics_fallback.gd")

		var step: = "" if count >= 2 or rdna1(card) or gf.chip_weak() else _step_down()
		if step == "":
			gf.ask("the graphics card stopped answering: " + why, "lost")
			did = "older"
		else:
			did = step
		cfg.set_value(SECTION, "pending", false)
		cfg.set_value(SECTION, "did", did)
		cfg.save(path())
		print("[graphics] the last game ended when the graphics card stopped answering (%s, %s, loss %d): %s" % [
			card, when , count, "the older-PCs start" if did == "older" else did])
	_closed = not vulkan()



static func _step_down() -> String:
	var prefs: = ConfigFile.new()
	PlainVar.load_config(prefs, prefs_path())
	var at: = Quality.PRESET_NAME.find(String(prefs.get_value("graphics", "preset", "")))
	if at < 0:
		var m: = Quality.machine_default()
		at = m if m >= 0 else Quality.Preset.HIGH
	if at <= LOWEST:
		return ""
	prefs.set_value("graphics", "preset", Quality.PRESET_NAME[at - 1])
	if prefs.save(prefs_path()) != OK:
		return ""
	return "level %s to %s" % [Quality.PRESET_NAME[at], Quality.PRESET_NAME[at - 1]]



static func note() -> String:
	return "; one level down after the graphics card stopped answering" if did.begins_with("level") else ""



static func tag() -> String:
	var cfg: = ConfigFile.new()
	if PlainVar.load_config(cfg, path()) != OK:
		return "0"
	return str(int(cfg.get_value(SECTION, "count", 0)))
