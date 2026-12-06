extends RefCounted







































static var old: = UserArgs.args.has("--oldrooftake")




static func storey_of(b, look: int) -> int:
	if look < 0 or look >= b.storeys:
		return b.storeys
	return look







static func slots(b, n: int, keep: Array, look: int, at: Vector3) -> Array:
	var want: = storey_of(b, look)
	var order: Array = [want]
	if want == b.storeys:
		for k in range(b.storeys - 1, 0, -1):
			order.append(k)
	var by: = _free_by_storey(b, keep)
	var out: Array = []
	for k in order:
		if out.size() >= n:
			break
		for cp: CoverPoint in _nearest(by.get(k, []), at):
			out.append(cp)
			if out.size() >= n:
				break
	return out





static func storey_slots(game: Node, to: Vector3, keep: Array):
	if old or to.y < BlockRoute.UPPER_Y:
		return null
	var b = BlockRoute.block_at(game, to)
	if b == null or b.building == null or b.building.fallen:
		return null
	var k: int = b.layout.storey_of_y(to.y)
	return _free_by_storey(b, keep).get(k, [])




static func cue_height(b, look: int) -> float:
	var k: = storey_of(b, look)
	if k >= b.storeys:
		return b.layout.roof_y() + b.layout.hut_h() + 1.6
	return b.layout.floor_y(k) + PanelLayout.STOREY_H + 1.4





static func parapet_places(run: float) -> int:
	if old:
		return maxi(1, int(floor((run - 1.2) / 2.6)))
	return maxi(1, int(floor((run - 0.6) / 2.4)))


static func _free_by_storey(b, keep: Array) -> Dictionary:
	var by: = {}
	for cp: CoverPoint in b.slots:
		var r: Node = cp.reserved_by
		if r != null and is_instance_valid(r) and not (r in keep):
			continue
		var k: int = b.layout.storey_of_y(cp.position.y)
		if not by.has(k):
			by[k] = []
		(by[k] as Array).append(cp)
	return by




static func _nearest(list: Array, at: Vector3) -> Array:
	var keyed: Array = []
	for cp: CoverPoint in list:
		var d: = Vector2(cp.position.x - at.x, cp.position.z - at.z).length()
		if cp.kind != CoverPoint.Kind.LOW:
			d += 1000.0
		keyed.append([d, cp])
	keyed.sort_custom( func(x, y) -> bool: return x[0] < y[0])
	var out: Array = []
	for e in keyed:
		out.append(e[1])
	return out
