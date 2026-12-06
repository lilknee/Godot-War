class_name BridgeWreck
extends RefCounted







static var on: bool = not UserArgs.args.has("--oldbridgewreck")


const AFTER: = 40.0
const EVERY: = 2.0

static var cleared: = 0

static var _next: = 0.0
static var _clock: = 0.0

static var _seen: = {}



static func tick(g) -> void :
	if not on or Net.puppet() or g.arena == null or g.arena.bridges.is_empty():
		return
	_clock += g.get_physics_process_delta_time()
	if _clock < _next:
		return
	_next = _clock + EVERY
	for i in g._wreck_q.size():
		var w: Array = g._wreck_q[i]
		var v = w[0]
		if not is_instance_valid(v) or not v.dead or g._sinking.has(v):
			continue
		var at: Vector3 = v.global_position
		for b in g.arena.bridges:
			if is_instance_valid(b) and b.on_bridge(at):
				if not _seen.has(v):
					_seen[v] = _clock
				elif _clock - float(_seen[v]) >= AFTER:
					_seen.erase(v)
					g._wreck_q.remove_at(i)
					cleared += 1
					g.expire_wreck(v)
					return
				break

	if _seen.size() > 64:
		_seen.clear()
