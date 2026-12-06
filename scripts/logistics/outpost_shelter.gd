class_name OutpostShelter
extends RefCounted






























static var on: bool = not UserArgs.args.has("--nooutpostshelter")

const NEAR: = 42.0
const WITHIN: = 6.0
const LASTS: = 7.0
const ROOM_R: = 14.0
const CAP: = 6
const UP: = Vector2(1.0, 2.5)

const TRY: Array[float] = [9.0, 11.0, 13.0, 15.5, 18.0, 21.0, 24.0]

const BITE: = 0.45

enum In{GOING, UNDER, RISING}

var post: Outpost = null
var runners: OutpostRunners = null
var stroke: = 0
var centre: = Vector2.ZERO

var along: = Vector2.RIGHT
var into: = Vector2.DOWN
var tried: = false

var _hits: = PackedInt64Array()
var _until: = 0

var _men: Array = []
var _walk: = {}

var sheltered: = 0
var shelled: = 0


static var live: Array = []


func _init(p: Outpost, r: OutpostRunners) -> void :
	post = p
	runners = r
	live = live.filter( func(o): return o != null and o.post != null and o.post.game != null and is_instance_valid(o.post.game))
	live.append(self)


func _tr() -> TrenchNet:
	return post.game.get("trench") as TrenchNet if post != null and post.game != null else null


func dug() -> bool:
	var tr: = _tr()
	if tr == null or stroke == 0 or not tr.strokes.has(stroke):
		return false
	var s: TrenchNet.Stroke = tr.strokes[stroke]
	return s.dug_count() == s.spans.size()



func site() -> void :
	if not on or tried or post == null or not post.built or post.link == null or not post.link.done():
		return
	tried = true
	var tr: = _tr()
	if tr == null or tr.runs == null or Net.puppet():
		return
	var l: = post.link
	var r: = FrontWorks.DUGOUT_SIZE.length() * 0.5
	for back: float in TRY:
		var d: = l.length() - back
		if d < 14.0:
			break
		var shut: = false
		for pk: Vector2 in l.planks:
			if d > pk.x - 4.5 and d < pk.y + 4.5:
				shut = true

		var bk: = OutpostBlock.of(post)
		if bk != null and absf(d - bk.d) < 3.4:
			shut = true
		if shut:
			continue
		var a: = l.point(d - 0.6)
		var b: = l.point(d + 0.6)
		var al: = (b - a).normalized()
		if al.length_squared() < 0.5:
			continue
		var mid: = l.point(d)
		for side: float in [1.0, -1.0]:
			var n: = Vector2( - al.y, al.x) * side
			var c: = mid + n * (TrenchBrush.width_of(OutpostLink.KIND) * 0.5 + FrontWorks.DUGOUT_SIZE.x * 0.5 - BITE)
			if absf(c.x) > tr.half - TrenchBrush.EDGE or absf(c.y) > tr.half - TrenchBrush.EDGE:
				continue
			if tr.blocked_at(Vector3(c.x, 0.0, c.y), r + 0.15):
				continue

			var deep: = tr.runs.sdf(c.x, c.y)
			if deep >= r - 0.4 or deep < 0.2:
				continue
			var far: = c + n * (FrontWorks.DUGOUT_SIZE.x * 0.5 + 0.3)
			if tr.runs.sdf(far.x, far.y) < TrenchBrush.EARTH * 0.6:
				continue
			var pts: = TrenchBrush.dugout_box(c, al)
			var id: int = tr.plan_stroke(pts, FrontWorks.Kind.DUGOUT, - n, post.team, {"op_dug": c})
			if id == 0:
				continue
			stroke = id
			centre = c
			along = al
			into = n
			return





static func blast(g: Node, at: Vector3, kind: int) -> void :
	if not on or live.is_empty() or Net.puppet():
		return
	if kind == ExplosionFX.Kind.GRENADE or kind == ExplosionFX.Kind.VEHICLE:
		return
	for o in live:
		if o != null and o.post != null and o.post.game == g:
			o._hit(at, kind)


func _hit(at: Vector3, kind: int) -> void :
	if stroke == 0 or post.ruin or not post.built:
		return
	if Vector2(at.x - post.centre.x, at.z - post.centre.z).length() > NEAR:
		return
	var now: = SimClock.ms()
	_hits.append(now)
	var kept: = PackedInt64Array()
	for h in _hits:
		if now - h < int(WITHIN * 1000.0):
			kept.append(h)
	_hits = kept
	if kept.size() >= 2 or kind == ExplosionFX.Kind.HEAVY_ARTILLERY or kind == ExplosionFX.Kind.AIR_BOMB\
	or kind == ExplosionFX.Kind.BOMB:
		if now > _until:
			shelled += 1
		_until = now + int(LASTS * 1000.0)


func under_fire() -> bool:
	return SimClock.ms() < _until



func _spot(i: int) -> Vector3:
	var row: = i % 2
	var k: = float(i / 2) - 1.0
	var q: = centre + along * (k * 1.05) + into * (0.15 + 0.62 * float(row))
	return Vector3(q.x, - TrenchNet.DEPTH, q.y)



func think() -> void :
	if not on or post == null or post.game == null:
		return
	site()
	if stroke == 0 or not dug() or not under_fire() or runners == null or runners.alert():
		return
	if _men.size() >= CAP or not post.game.has_method("near"):
		return
	var around: Array = post.game.call("near", post.centre, ROOM_R)
	for x in around:
		if _men.size() >= CAP:
			break
		if x == null or not is_instance_valid(x):
			continue
		var s: Soldier = x
		if s.team != post.team or s.dead or s.downed or s.surrendered or s.on_gun != null or s.carrier != null\
		or s.seated or s.in_melee or s.being_dragged or s.being_healed or s.evac_job != null:
			continue
		if s.global_position.distance_to(post.centre) > ROOM_R:
			continue
		var b = s.brain
		if b == null or not is_instance_valid(b) or b.suspended or bool(b.get("direct_on")):
			continue
		if s.traversing_trench() or s.traversing_ladder() or s.drag_target != null or s.heal_target != null:
			continue
		b.lend_body()
		_men.append({"brain": b, "spot": _spot(_men.size()), "act": In.GOING, "t": 0.0, 
			"up": randf_range(UP.x, UP.y), "order": b.get("order_at"), "walk": OutpostRunners.Man.new()})
		sheltered += 1


func tick(delta: float) -> void :
	if _men.is_empty():
		return
	var over: = not under_fire() or runners == null or runners.alert() or post.ruin
	for i in range(_men.size() - 1, -1, -1):
		var e: Dictionary = _men[i]
		var b = e.brain
		if b == null or not is_instance_valid(b) or b.body == null or not is_instance_valid(b.body) or b.body.dead\
		or b.body.downed:
			if b != null and is_instance_valid(b):
				b.suspended = false
			_men.remove_at(i)
			continue
		var s: Soldier = b.body
		e.t = float(e.t) + delta

		if b.get("order_at") != e.order:
			_out(b, s)
			_men.remove_at(i)
			continue
		match int(e.act):
			In.GOING:
				if over:
					_out(b, s)
					_men.remove_at(i)
					continue
				var w: OutpostRunners.Man = e.walk
				w.brain = b
				if runners._arrive(w, s, e.spot, Soldier.RUN_SPEED, 0.45, delta, OutpostRunners.ROUTE_EVERY)\
				or float(e.t) > 12.0:
					s.halt()
					s.face(Vector3( - into.x, 0.0, - into.y), true)
					s.set_stance(1.0)
					e.act = In.UNDER
					e.t = 0.0
			In.UNDER:
				if s.is_moving():
					s.halt()
				if over:
					e.act = In.RISING
					e.t = 0.0
			In.RISING:
				if under_fire() and not (runners == null or runners.alert() or post.ruin):
					e.act = In.UNDER
				elif float(e.t) >= float(e.up):
					_out(b, s)
					_men.remove_at(i)


func _out(b, s: Soldier) -> void :
	if s != null and is_instance_valid(s) and not s.dead:
		s.set_stance(0.0)
	b.suspended = false



func inside() -> int:
	var n: = 0
	for e: Dictionary in _men:
		if int(e.act) == In.UNDER:
			n += 1
	return n


func shutdown() -> void :
	for e: Dictionary in _men:
		var b = e.brain
		if b != null and is_instance_valid(b) and b.body != null and is_instance_valid(b.body):
			_out(b, b.body)
	_men.clear()
	live.erase(self)
	runners = null


func words() -> String:
	if stroke == 0:
		return "NO DUGOUT" if tried else ""
	if not dug():
		return "DUGOUT BEING DUG"
	return "DUGOUT %d IN" % inside() if inside() > 0 else "DUGOUT"
