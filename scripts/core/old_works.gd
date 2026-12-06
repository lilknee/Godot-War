class_name OldWorks
extends RefCounted


















static var on: bool = not UserArgs.args.has("--oldworksorder")

static var released: = 0
static var last: = 0



static func release(g) -> void :
	last = 0
	if not on or g == null or g.get("arena") == null or not is_instance_valid(g.arena):
		return

	for p in g.pits:
		if is_instance_valid(p):
			p.release()
			p.queue_free()
			last += 1
	g.pits.clear()
	last += g.towers.size()
	g.clear_towers()
	last += g.bunkers.size()
	g.clear_bunkers()
	last += g.forts.size()
	g.clear_forts()
	released += last
