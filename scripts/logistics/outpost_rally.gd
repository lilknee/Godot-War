class_name OutpostRally
extends RefCounted














static var on: bool = not UserArgs.args.has("--nooutpostrally")

const ON_IT: = 7.0
const WORTH: = 1.9
const SPARE: = 30.0

const MOUTH: = 3.0


static var sent: = 0



static func post_at(g: Node, at: Vector3, team: int) -> Outpost:
	if not on or not Outpost.on or Outpost.live.is_empty():
		return null
	var o: = Outpost.at(g, at, ON_IT)
	if o == null or o.team != team or not OutpostFight.connected(o):
		return null
	return o




static func send(g: Node, m: SoldierBrain, at: Vector3, k: int) -> bool:
	if not on or m == null or m.body == null:
		return false
	var o: = post_at(g, at, m.body.team)
	if o == null:
		return false
	var l: = o.link
	var q: = l.point(MOUTH)
	var mouth: = Vector3(q.x, - TrenchNet.DEPTH, q.y)
	var here: = m.body.global_position
	var straight: = Vector2(here.x - o.centre.x, here.z - o.centre.z).length()
	var round_by: = Vector2(here.x - q.x, here.z - q.y).length() + l.length()
	if round_by > straight * WORTH + SPARE:
		return false
	m.take_order(mouth, null, SoldierBrain.ORDER_COVER_RADIUS, true)
	var deg: = float((k * 137) % 360) - 180.0
	var r: = maxf(o.plan.radius(deg) - 1.0, 0.8)
	m.waypoints.append([o.plan.w3(OutpostPlan.dir_at(deg) * r, Outpost.FLOOR_Y), null])
	sent += 1
	return true
