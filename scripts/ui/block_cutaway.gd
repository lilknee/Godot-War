class_name BlockCutaway
extends RefCounted

















static var on: bool = not UserArgs.args.has("--noblockcut")
const EVERY: = 12
const HOLD_S: = 1.5
const SWITCH_S: = 1.0
const PIN_S: = 60.0
const FIRED_MS: = 4000
static var _frame: = 0

static var _state: = {}

static var passes: = 0
static var opened: = 0
static var closed: = 0



static func pin(blk) -> void :
	if blk == null:
		return
	var st: Dictionary = _state.get(blk.get_instance_id(), {})
	st["k"] = blk.focus
	st["seen"] = Time.get_ticks_msec()
	st["pinned_until"] = Time.get_ticks_msec() + int(PIN_S * 1000.0)
	st.erase("next")
	_state[blk.get_instance_id()] = st



static func pump(game) -> bool:
	if not on or game == null:
		return false
	_frame += 1
	if _frame % EVERY != 0:
		return false
	var arena = game.get("arena")
	if arena == null or game.get("roof_view") == null:
		return false
	var blocks = arena.get("blocks")
	if blocks == null or (blocks as Array).is_empty():
		return false
	var watcher: int = game.roof_view.watcher
	if watcher < 0:
		return false
	var now: = SimClock.ms()
	var counts: = {}
	for s in game.soldiers:
		if s.dead or s.team != watcher:
			continue
		var p: Vector3 = s.global_position
		var blk = BlockRoute.block_over(game, p)
		if blk == null or blk.layout == null:
			continue
		var id: int = blk.get_instance_id()
		var e: Dictionary = counts.get(id, {})
		if e.is_empty():
			var n: Array = []
			var f: Array = []
			n.resize(blk.storeys + 1)
			f.resize(blk.storeys + 1)
			n.fill(0)
			f.fill(0)
			e = {"blk": blk, "n": n, "fire": f}
			counts[id] = e
		var k: int = blk.layout.storey_of_y(p.y)
		e.n[k] += 1
		if now - int(s.fired_ms) < FIRED_MS:
			e.fire[k] += 1
	for id in counts:
		var e: Dictionary = counts[id]
		var blk = e.blk
		var want: = _want(e.n, e.fire)
		var st: Dictionary = _state.get(id, {})
		if st.is_empty():
			st = {"k": want, "seen": now, "pinned_until": 0}
			_state[id] = st
		st.seen = now
		if now < int(st.pinned_until):
			continue
		if want != int(st.k):
			if int(st.get("next", -2)) != want:
				st.next = want
				st.next_t = now
			elif now - int(st.next_t) >= int(SWITCH_S * 1000.0):
				st.k = want
				st.erase("next")
		else:
			st.erase("next")
		if blk.focus != int(st.k):
			BlockView.look(blk, int(st.k))
			opened += 1

	for id in _state.keys():
		if counts.has(id):
			continue
		var st: Dictionary = _state[id]
		if now < int(st.pinned_until) or now - int(st.seen) < int(HOLD_S * 1000.0):
			continue
		var blk = instance_from_id(id)
		if blk != null and is_instance_valid(blk) and blk.focus != BlockView.NONE:
			BlockView.look(blk, BlockView.NONE)
			closed += 1
		_state.erase(id)
	passes += 1
	return true




static func _want(n: Array, fire: Array) -> int:
	var top: int = n.size() - 1
	for k in range(top, -1, -1):
		if int(fire[k]) > 0:
			return k
	var best: = -1
	var most: = 0
	for k in range(top, -1, -1):
		if int(n[k]) > most:
			most = int(n[k])
			best = k
	return best
