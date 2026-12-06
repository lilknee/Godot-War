class_name PostClick
extends RefCounted






























static var on: bool = not UserArgs.args.has("--oldpostclick")



const RIM: = 1.6

const WIRE_PAD: = 0.7



const ARC_PAD: = 7.0

const ROW_2_ARC: = 56.0




static func on_post(plan: OutpostPlan, q: Vector2) -> bool:
	if plan == null:
		return false
	var d: = q - Vector2(plan.centre.x, plan.centre.z)
	var far: = OutpostPlan.PIT_MAX + OutpostPlan.WIRE_OUT_2 + WIRE_PAD
	if d.length_squared() > far * far:
		return false
	var l: = Vector2(d.dot(plan.right), d.dot(plan.front))
	var s: = plan.sdf(l)
	if s <= RIM:
		return true
	var deg: = absf(OutpostPlan.angle_of(l))
	if deg <= OutpostPlan.WIRE_ARC + ARC_PAD and s <= OutpostPlan.WIRE_OUT + WIRE_PAD:
		return true
	return deg <= ROW_2_ARC + ARC_PAD and s <= OutpostPlan.WIRE_OUT_2 + WIRE_PAD



static func post_of_gun(g: Node, n: Node) -> Outpost:
	if n == null or not is_instance_valid(n) or not (n is Node3D):
		return null
	var p: Vector3 = (n as Node3D).global_position
	for o in Outpost.live:
		if o == null or o.game != g or o.ruin or o.plan == null:
			continue
		if o.guns.has(n) or on_post(o.plan, Vector2(p.x, p.z)):
			return o
	return null




static func post_under(cl, p: Vector3) -> Fob:
	var g = cl.game
	if g == null:
		return null
	if p != Vector3.INF:
		var q: = Vector2(p.x, p.z)
		for o in Outpost.live:
			if _ours(cl, o) and on_post(o.plan, q):
				return o.fob


	var n = cl._nest_under_mouse()
	if n != null:
		var o2: = post_of_gun(g, n)
		if _ours(cl, o2):
			return o2.fob
	return null


static func _ours(cl, o) -> bool:
	return o != null and o.game == cl.game and not o.ruin and o.team == int(cl.team) and o.fob != null\
	and is_instance_valid(o.fob) and o.fob.hp > 0.0
