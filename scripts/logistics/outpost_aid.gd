class_name OutpostAid
extends RefCounted























static var on: bool = not UserArgs.args.has("--nooutpostaid")

const MEND_TIME: = 6.0
const EVERY: = 0.5

const ALONG: = 150.0


static var mended: = 0

var post: Outpost = null
var _t: = 0.0

var _seeing: = {}


func _init(p: Outpost) -> void :
	post = p



func tick(medics, delta: float) -> void :
	if not on or post == null or post.ruin or not post.built or post.game == null or medics == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = EVERY

	var there: = false
	for m in medics.men:
		var b = m.brain
		if b == null or not is_instance_valid(b) or b.body == null or not is_instance_valid(b.body):
			continue
		var ms: Soldier = b.body
		if not ms.dead and not ms.downed and post.contains(ms.global_position, 0.6):
			there = true
			break
	var g: Node = post.game
	if not there or not g.has_method("near"):
		if not _seeing.is_empty():
			_seeing.clear()
		return
	var seen: = {}
	var around: Array = g.call("near", post.centre, OutpostPlan.PIT_MAX + 2.0)
	for o in around:
		if o == null or not is_instance_valid(o):
			continue
		var s: Soldier = o
		if s.team != post.team or s.dead or s.downed or s.surrendered:
			continue
		var at: Vector3 = s.global_position
		if at.y > -0.5 or not post.contains(at, 0.15) or not MedicTent._hurt(s) or s.under_fire():
			continue
		var id: int = s.get_instance_id()
		var t: float = float(_seeing.get(id, 0.0)) + EVERY
		if t >= MEND_TIME:
			MedicTent.make_whole(s)
			mended += 1
			continue
		seen[id] = t
	_seeing = seen




static func widen(p: Outpost, around: Array, inside: float) -> Array:
	if not on or p == null or p.game == null:
		return around
	var g: Node = p.game
	var tr: TrenchNet = g.get("trench") as TrenchNet
	if tr == null or tr.runs == null or not g.has_method("near"):
		return around
	var sys: int = tr.runs.system_at(Vector2(p.centre.x, p.centre.z))
	if sys < 0:
		return around
	var out: Array = around
	var copied: = false
	var far: Array = g.call("near", p.centre, ALONG)
	for o in far:
		if o == null or not is_instance_valid(o):
			continue
		var c: Soldier = o
		if c.team != p.team or c.dead or not c.downed:
			continue
		var at: Vector3 = c.global_position

		if at.distance_to(p.centre) <= inside or around.has(c):
			continue
		if tr.runs.sdf(at.x, at.z) >= 0.0 or tr.runs.system_at(Vector2(at.x, at.z)) != sys:
			continue
		if not copied:
			out = around.duplicate()
			copied = true
		out.append(c)
	return out
