class_name HescoTake
extends RefCounted














static var on: bool = not UserArgs.args.has("--oldhescotake")

const INSIDE: = 1.5

static var sent_n: = 0



static func take(cl: Object, f: Fob) -> bool:
	if not on or f == null or not is_instance_valid(f) or f.hesco == null or not f.hesco.built:
		return false
	var h: HescoFob = f.hesco
	var c: Vector3 = h.centre
	if Net.puppet():
		cl.call("_order_men_to", c)
		return true
	cl.call("_prune_selection")
	var men: Array = cl.get("selected_men")
	if men.is_empty():
		return false
	var plan: Array = cl.call("_men_plan", c, men, Vector3.ZERO)
	var r: float = maxf(float(h.plan.line) - INSIDE, 1.0)
	var k: = 0
	for e: Array in plan:
		var p: Vector3 = e[2]
		if h.contains(p, - INSIDE):
			continue
		var q: Vector3 = cl.call("_open_spot", c, k)
		k += 1
		q.x = clampf(q.x, c.x - r, c.x + r)
		q.z = clampf(q.z, c.z - r, c.z + r)
		e[1] = null
		e[2] = q
	cl.call("_apply_plan", plan)
	sent_n += plan.size()
	return true
