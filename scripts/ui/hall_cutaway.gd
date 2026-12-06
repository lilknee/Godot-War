class_name HallCutaway
extends RefCounted














static var on: bool = not UserArgs.args.has("--nohallcut")
const EVERY: = 12

const OPEN_IN: = -0.6
const KEEP_OUT: = 1.2
const HOLD_S: = 1.5
static var _frame: = 0

static var _seen: = {}

static var passes: = 0
static var opened: = 0
static var closed: = 0



static func pump(game) -> bool:
	if not on or game == null:
		return false
	_frame += 1
	if _frame % EVERY != 0:
		return false
	var arena = game.get("arena")
	if arena == null or game.get("roof_view") == null:
		return false
	var halls: Array = arena.halls
	if halls.is_empty():
		return false
	var watcher: int = game.roof_view.watcher
	var now: = Time.get_ticks_msec()
	var found: = {}
	for s in game.soldiers:
		if s.dead or (watcher >= 0 and s.team != watcher):
			continue
		var p: Vector3 = s.global_position
		for h: IndHall in halls:
			if found.has(h.get_instance_id()):
				continue
			if h.contains(p, KEEP_OUT if h.open else OPEN_IN):
				found[h.get_instance_id()] = true
	for h: IndHall in halls:
		var id: = h.get_instance_id()
		if found.has(id):
			_seen[id] = now
			if not h.open:
				h.set_open(true)
				opened += 1
		elif h.open and now - int(_seen.get(id, 0)) >= int(HOLD_S * 1000.0):
			h.set_open(false)
			_seen.erase(id)
			closed += 1
	passes += 1
	return true



static func reset() -> void :
	_seen.clear()
