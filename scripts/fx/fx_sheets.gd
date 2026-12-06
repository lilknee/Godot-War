class_name FxSheets
extends RefCounted






















const ROOT: = "res://Assets/"
const HALF_ROOT: = "res://Assets/FX half/"


static var half: = false


static var pin: = 0 if UserArgs.args.has("--fullfx") else (1 if UserArgs.args.has("--halffx") else -1)



static func half_for(preset: int) -> bool:
	if pin >= 0:
		return pin == 1


	return bool(Quality.HALF_FX[clampi(preset, 0, Quality.LEVELS - 1)]) or CardMemory.tight()




static var _answer: = {}









static var nuke_tight: = false
const TIGHT_VIDEO_BYTES: = 6500 * 1048576
const TIGHT_RAM_BYTES: = 4096 * 1048576
const TIGHT_DISK_BYTES: = 2048 * 1048576
static var _nuke_forced: bool = UserArgs.args.has("--nuketight")
static var _nuke_never: bool = UserArgs.args.has("--oldnuketier")

static var nuke_why: = ""



static func judge_nuke() -> void :
	nuke_why = ""
	if _nuke_never:
		nuke_tight = false
		return
	if _nuke_forced:
		nuke_why = "forced"
	else:
		var video: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)
		if video > TIGHT_VIDEO_BYTES:
			nuke_why = "%d MB of video memory in use" % (video / 1048576)
		var mem: Dictionary = OS.get_memory_info()
		if int(mem.get("available", -1)) >= 0 and int(mem.available) < TIGHT_RAM_BYTES:
			nuke_why = "%d MB of memory free" % (int(mem.available) / 1048576)
		var d: = DirAccess.open("user://")
		if d != null and d.get_space_left() >= 0 and d.get_space_left() < TIGHT_DISK_BYTES:
			nuke_why = "%d MB left on the disk" % (d.get_space_left() / 1048576)
	nuke_tight = nuke_why != ""
	_answer.clear()
	if nuke_tight:
		PlayLog.note("NUKE", "the take at half size: %s" % nuke_why)










static var tank_full_old: bool = UserArgs.args.has("--oldtankfull")
static var tank_small: = false


static func path(p: String) -> String:

	if MatchSheets.recording:
		MatchSheets.note(p)
	if not (half or (nuke_tight and p.contains("exp_xg_nuke_"))) or not p.begins_with(ROOT) or p.begins_with(HALF_ROOT):
		return p
	if (tank_full_old or not tank_small) and p.contains("exp_xg_tank_"):
		return p
	var got: Variant = _answer.get(p)
	if got == null:
		var h: = HALF_ROOT + p.trim_prefix(ROOT)
		got = h if ResourceLoader.exists(h) else p
		_answer[p] = got
	return got
