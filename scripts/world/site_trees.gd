class_name SiteTrees
extends RefCounted







static var on: bool = not UserArgs.args.has("--oldsitetrees")

const PAD: = 0.8

static var cleared: = 0



static func clear(game: Node, rect: Rect2) -> int:
	if not on or game == null:
		return 0
	var arena = game.get("arena")


	if arena != null and arena.get("city_props") != null and is_instance_valid(arena.city_props):
		cleared += arena.city_props.clear_in(rect.grow(PAD))
	if arena == null or arena.get("growth") == null:
		return 0
	var gone: Array = arena.growth.clear_in(rect, PAD)
	if gone.is_empty():
		return 0
	var dirty: = PackedInt32Array()
	var opened: Array = []
	for e in gone:
		if int(e.box) >= 0:
			dirty.append(int(e.box))
		var r: Rect2 = e.rect
		if r.size.x > 0.0:
			opened.append(r)
	if not dirty.is_empty() and game.has_method("_queue_geometry_spread"):
		game._queue_geometry_spread(dirty, opened)
	cleared += gone.size()
	return gone.size()
