class_name OwnJob
extends RefCounted











static var on: = not UserArgs.args.has("--oldownjob")

static var kept_n: = 0



static func open(game: Node, br) -> bool:
	if not on or game == null or br == null or not is_instance_valid(br) or not bool(br.build_ordered):
		return false
	var at: Vector3 = br.build_job_at
	if not at.is_finite():
		return false
	var tr = game.get("trench")
	if tr == null:
		return false
	var c: Vector2i = tr.cell_of(at)
	if tr.works.has(c):
		return true
	for d: Vector2i in TrenchNet.DIRS:
		if tr.works.has(c + d):
			return true
	return false



static func keep(sq) -> Dictionary:
	var out: = {}
	if not on or sq == null or not is_instance_valid(sq) or sq.sent_alone.is_empty():
		return out
	for m in sq.sent_alone:
		if is_instance_valid(m) and open(sq.game, m):
			out[m] = true
	kept_n += out.size()
	return out
