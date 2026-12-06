class_name BackgroundCap
extends RefCounted



















const PAUSED_FPS: = 10


static var on: = false
static var disabled: = UserArgs.args.has("--nobgcap")
static var OLD_LOAD: bool = UserArgs.args.has("--oldbgcapload")
static var _focused: = true
static var _quality: Quality = null



static func again(tree: SceneTree) -> void :
	if OLD_LOAD or tree == null:
		return
	update(_focused, tree.paused, _quality)



static func update(focused: bool, paused: bool, quality: Quality) -> void :
	_focused = focused
	_quality = quality
	if disabled or FramePacer.holds_cap() or quality == null:
		return







	var want: = not focused and paused and (OLD_LOAD or not LoadSlices.active)
	if want == on:
		return
	on = want
	Engine.max_fps = PAUSED_FPS if want\
	else FramePacer.engine_cap(quality.fps_cap, quality.vsync)
