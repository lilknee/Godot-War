class_name RaiseOwed
extends RefCounted































































static var enabled: = not UserArgs.args.has("--noraiseowed")\
and not UserArgs.args.has("--nobuildhitch")

const BUDGET_US: = 4000



static var until_us: = 0

var game: Node = null


var _owed: Array = []



var _took: = {}

var paid: = 0


func _init(g: Node = null) -> void :
	game = g




static func on(g: Node) -> bool:
	return enabled and g != null and g.get("raise_owed") != null


func owe(label: StringName, step: Callable) -> void :
	_owed.append([label, step])


func owed() -> bool:
	return not _owed.is_empty()





func pay(budget_us: = BUDGET_US) -> int:
	if _owed.is_empty():
		return 0
	var start: = Time.get_ticks_usec()
	until_us = start + budget_us
	var done: = 0
	var ran: = 0
	while not _owed.is_empty():
		if ran > 0:
			var now: = Time.get_ticks_usec()
			if now + int(_took.get(_owed[0][0], 0)) > until_us or _spent():
				break
		if _step(_owed[0]):
			_owed.pop_front()
			done += 1
		ran += 1
	return done



func flush() -> void :
	if _owed.is_empty():
		return
	until_us = 1 << 62
	while not _owed.is_empty():
		var e: Array = _owed.pop_front()


		for i in 64:
			if _step(e):
				break



func clear() -> void :
	_owed.clear()




func _step(e: Array) -> bool:
	var step: Callable = e[1]
	if not step.is_valid():
		return true
	var prof: bool = game != null and game.has_method("_prof_begin")
	var t: int = game._prof_begin() if prof else 0
	var t0: = Time.get_ticks_usec()
	var r = step.call()
	_took[e[0]] = Time.get_ticks_usec() - t0
	if prof:
		game._prof_end(e[0], t)
	paid += 1
	return not (r is bool and r == false)


func _spent() -> bool:
	return game != null and game.has_method("_idle_spent") and game._idle_spent()









const COVER_CHUNK: = 12










func owe_cover_within(rect: Rect2) -> void :
	var arena = game.get("arena") if game != null else null
	var cover = game.get("cover") if game != null else null
	if arena == null or cover == null:
		return
	var mid: = Vector3(rect.get_center().x, 0.0, rect.get_center().y)
	var reach: = maxf(rect.size.x, rect.size.y) * 0.5 + 1.0
	var found: = PackedInt32Array()
	var seen: = {}
	for i: int in arena._near_boxes(mid, reach, arena.boxes.size()):
		if seen.has(i):
			continue
		seen[i] = true
		var at: Vector3 = arena.boxes[i].center
		if rect.has_point(Vector2(at.x, at.z)):
			found.append(i)
	if found.is_empty():
		return
	found.sort()
	var hit: Array[Dictionary] = []
	for i in found:
		hit.append(arena.boxes[i])
	cover.set_solids(hit)
	for k in range(0, hit.size(), COVER_CHUNK):
		var part: Array[Dictionary] = hit.slice(k, k + COVER_CHUNK)
		var ids: = PackedInt32Array()
		for b in part:
			ids.append(int(b.id))
		owe(&"owe_fob_cover", _cover_chunk.bind(part, ids))





func _cover_chunk(boxes: Array[Dictionary], ids: PackedInt32Array) -> void :
	var cover = game.get("cover") if game != null else null
	if cover == null:
		return
	var prof: bool = game.has_method("_prof_begin")
	var t: int = game._prof_begin() if prof else 0
	var lost: Array = cover.rebuild_boxes(boxes, ids)
	if prof:
		game._prof_end(&"rb_cover", t)
	if lost.is_empty():
		return
	var gone: = {}
	for cp: CoverPoint in lost:
		gone[cp] = true
		cp.reserved_by = null
	for s in game.soldiers:
		if s.brain != null and is_instance_valid(s.brain) and gone.has(s.brain.cp):
			s.brain.cp = null





func refile_trench() -> void :
	var trench = game.get("trench") if game != null else null
	var cover = game.get("cover") if game != null else null
	if trench == null or cover == null:
		return
	var seats: Array = game._release_trench_slots()
	cover.update_trench(trench.blockers, trench.slots.duplicate())
	game._reseat_trench(seats)





func renav_hulls(region: Rect2) -> void :
	var map = game.get("map") if game != null else null
	if map == null:
		return
	map.rebuild_vehicle_patch(region)
	game._reroute_through(region, false, true)
