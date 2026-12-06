class_name QuitGuard
extends Node



















static var on: bool = not UserArgs.args.has("--oldquitnow")






static var let_go_translations: bool = not UserArgs.args.has("--oldtranslationquit")

const WAIT_S: = 30.0

static var held: = 0
static var held_s: = 0.0

var _asked_ms: = -1


func _init() -> void :
	name = "QuitGuard"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)


func _enter_tree() -> void :
	get_tree().auto_accept_quit = false


func _exit_tree() -> void :

	var t: = get_tree()
	if t != null:
		t.auto_accept_quit = true

	if let_go_translations:
		TranslationServer.clear()



static func busy() -> bool:
	return LoadSlices.active or CampaignBuild.in_flight() > 0


func _notification(what: int) -> void :
	if what != NOTIFICATION_WM_CLOSE_REQUEST or _asked_ms >= 0:
		return
	if not busy():
		get_tree().quit()
		return
	_asked_ms = Time.get_ticks_msec()
	held += 1
	print("[quit] close asked during a load (%d job(s) on a worker): held till the load is through" % CampaignBuild.in_flight())
	_away()
	set_process(true)


func _process(_dt: float) -> void :
	if _asked_ms < 0:
		return
	var waited: = float(Time.get_ticks_msec() - _asked_ms) * 0.001
	var still: = busy()
	if still and waited < WAIT_S:
		return
	held_s = waited
	print("[quit] %s: closed %.1f s after it was asked" % [("the load still going after %.0f s" % WAIT_S) if still else "the load is through", waited])
	_asked_ms = -1
	set_process(false)
	get_tree().quit()



func _away() -> void :
	if DisplayServer.get_name() == "headless":
		return
	AudioServer.set_bus_mute(0, true)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
