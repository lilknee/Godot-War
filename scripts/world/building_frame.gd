class_name BuildingFrame
extends RefCounted





































enum State{
	SOUND, 
	FAILING, 
	FALLEN, 
}
































const FAIL_AT: = 0.55








const WARN_TIME: = 5.0










const WEAR_WORTH: = 0.45




const PARTITION_WORTH: = 0.7



var building = null










var groups: Array = []

var weight: = PackedFloat32Array()




var area0: = PackedFloat32Array()











var foot0: Array[Rect2] = []

var full: = 0.0


var _owner: = {}






var owned: = PackedInt32Array()





var props: Array[Node] = []


var wings: Array[Rect2] = []

var debris: Array[Node] = []

var state: int = State.SOUND


var fail_at: = FAIL_AT
var warn_t: = 0.0

var last: = 1.0













func own(id: int) -> void :
	if id >= 0:
		owned.append(id)






func add_support(id: int, area: float, exterior: bool, 
		foot: = Rect2()) -> void :
	if id < 0 or area <= 0.0:
		return
	var w: float = area * (1.0 if exterior else PARTITION_WORTH)
	_owner[id] = groups.size()
	groups.append(PackedInt32Array([id]))
	weight.append(w)
	area0.append(area)
	foot0.append(foot)
	full += w









func adopt(parent_id: int, child_id: int) -> void :
	var g: int = _owner.get(parent_id, -1)
	if g < 0 or _owner.has(child_id):
		return
	(groups[g] as PackedInt32Array).append(child_id)
	_owner[child_id] = g









func integrity(boxes: Array) -> float:
	if full <= 0.0:
		return 1.0
	var standing: = 0.0
	var n: = groups.size()
	for i in n:
		var area: = 0.0
		var hp: = 0.0
		var ids: PackedInt32Array = groups[i]
		for id in ids:
			if id < 0 or id >= boxes.size():
				continue
			var b: Dictionary = boxes[id]
			if b.get("dead", false):
				continue
			var s: Vector3 = b.size



			var a: float = maxf(s.x, s.z) * s.y
			area += a
			hp += a * clampf(b.get("hp", 1.0), 0.0, 1.0)
		if area <= 0.0:
			continue



		var frac: = minf(area / maxf(area0[i], 0.01), 1.0)




		var wear: float = WEAR_WORTH + (1.0 - WEAR_WORTH) * (hp / area)
		standing += weight[i] * frac * wear
	last = clampf(standing / full, 0.0, 1.0)
	return last







func poll(boxes: Array) -> bool:
	if state != State.SOUND:
		integrity(boxes)
		return false
	if integrity(boxes) >= fail_at:
		return false
	state = State.FAILING
	warn_t = WARN_TIME
	return true







func tick(delta: float) -> bool:
	if state != State.FAILING:
		return false
	warn_t -= delta
	if warn_t > 0.0:
		return false
	state = State.FALLEN
	warn_t = 0.0
	return true






func hasten(seconds: float) -> void :
	if state != State.FAILING:
		return
	warn_t = minf(warn_t, maxf(seconds, 0.0))







func fail_from_ram(boxes: Array, warning: float) -> bool:
	if state == State.FALLEN:
		return false
	integrity(boxes)
	if state == State.FAILING:
		hasten(warning)
		return false
	state = State.FAILING
	warn_t = maxf(warning, 0.0)
	return true




func distress() -> float:
	if state != State.FAILING:
		return 0.0
	return clampf(1.0 - warn_t / WARN_TIME, 0.0, 1.0)















const ROOF_BAY: = 4.8

func failure_point(boxes: Array) -> Vector3:
	var damage: = _damage_centre(boxes)
	var best: = damage
	var best_score: = 1000000000.0
	var best_damage_d: = 1000000000.0
	for wing0 in wings:
		var wing: Rect2 = wing0
		var long_x: bool = wing.size.x >= wing.size.y
		var span: float = wing.size.x if long_x else wing.size.y
		var bays: = maxi(1, int(ceil(span / ROOF_BAY)))
		var bay_span: = span / float(bays)
		var lo: float = wing.position.x if long_x else wing.position.y
		for bay in bays:
			var a: = lo + bay_span * bay
			var bb: = a + bay_span
			var possible: = 0.0
			var standing: = 0.0
			for i in groups.size():
				var relevance: = _support_in_bay(i, boxes, wing, long_x, a, bb)
				if relevance <= 0.0:
					continue
				possible += weight[i] * relevance
				standing += weight[i] * relevance * _support_survival(i, boxes)
			var score: = standing / possible if possible > 0.001 else 0.0
			var along: = (a + bb) * 0.5
			var across: = clampf(damage.z if long_x else damage.x, 
				wing.position.y if long_x else wing.position.x, 
				wing.end.y if long_x else wing.end.x)
			var p: = Vector3(along, 0.0, across) if long_x\
			else Vector3(across, 0.0, along)
			var damage_d: = Vector2(p.x - damage.x, p.z - damage.z).length_squared()
			if score < best_score - 0.001\
			or (absf(score - best_score) <= 0.001 and damage_d < best_damage_d):
				best_score = score
				best_damage_d = damage_d
				best = p
	return best





func _damage_centre(boxes: Array) -> Vector3:
	var sum: = Vector3.ZERO
	var total: = 0.0
	for i in groups.size():
		var area: = 0.0
		var at: = Vector3.ZERO
		var ids: PackedInt32Array = groups[i]
		for id in ids:
			if id < 0 or id >= boxes.size():
				continue
			var b: Dictionary = boxes[id]
			if at == Vector3.ZERO:
				at = b.center
			if b.get("dead", false):
				continue
			var s: Vector3 = b.size
			area += maxf(s.x, s.z) * s.y
		var lost: float = clampf(1.0 - area / maxf(area0[i], 0.01), 0.0, 1.0)
		if lost <= 0.01:
			continue
		sum += at * (weight[i] * lost)
		total += weight[i] * lost
	if total <= 0.0:
		var c: = Vector3.ZERO
		for w in wings:
			c += Vector3((w as Rect2).get_center().x, 0.0, (w as Rect2).get_center().y)
		return c / maxf(float(wings.size()), 1.0)
	return sum / total



func _support_in_bay(i: int, boxes: Array, wing: Rect2, long_x: bool, 
		a: float, bb: float) -> float:
	var relevance: = 0.0
	for id in (groups[i] as PackedInt32Array):
		if id < 0 or id >= boxes.size():
			continue
		var b: Dictionary = boxes[id]
		var c: Vector3 = b.center
		var s: Vector3 = b.size
		var foot: = Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)
		if not foot.intersects(wing.grow(0.8)):
			continue
		var wall_long_x: bool = s.x >= s.z
		var run_same_axis: bool = wall_long_x == long_x
		var centre: float = c.x if long_x else c.z
		var extent: float = s.x if long_x else s.z
		if run_same_axis:
			var overlap: = maxf(0.0, 
				minf(centre + extent * 0.5, bb) - maxf(centre - extent * 0.5, a))
			relevance += overlap / maxf(extent, 0.01)
		elif centre >= a - 0.55 and centre <= bb + 0.55:


			relevance += 1.0
	return minf(relevance, 1.0)



func _support_survival(i: int, boxes: Array) -> float:
	var area: = 0.0
	var hp: = 0.0
	for id in (groups[i] as PackedInt32Array):
		if id < 0 or id >= boxes.size():
			continue
		var b: Dictionary = boxes[id]
		if b.get("dead", false):
			continue
		var s: Vector3 = b.size
		var ar: float = maxf(s.x, s.z) * s.y
		area += ar
		hp += ar * clampf(b.get("hp", 1.0), 0.0, 1.0)
	if area <= 0.0:
		return 0.0
	var frac: = minf(area / maxf(area0[i], 0.01), 1.0)
	var wear: float = WEAR_WORTH + (1.0 - WEAR_WORTH) * (hp / area)
	return frac * wear




















var roof_seen: = PackedFloat64Array()
var roof_seen_n: = -1


func survivals(boxes: Array) -> PackedFloat64Array:
	var out: = PackedFloat64Array()
	out.resize(groups.size())
	for i in groups.size():
		out[i] = _support_survival(i, boxes)
	return out




func support_under_read(sv: PackedFloat64Array, foot: Rect2) -> float:
	var reach: = foot.grow(0.6)
	var possible: = 0.0
	var standing: = 0.0
	for i in groups.size():
		if i >= foot0.size():
			continue
		var f: Rect2 = foot0[i]
		if f.size.x <= 0.0 or f.size.y <= 0.0:
			continue
		var cut: = f.intersection(reach)
		if cut.size.x <= 0.0 or cut.size.y <= 0.0:
			continue
		var rel: = clampf(cut.get_area() / maxf(f.get_area(), 0.01), 0.0, 1.0)
		if rel <= 0.02:
			continue
		possible += weight[i] * rel
		standing += weight[i] * rel * sv[i]
	if possible <= 0.001:
		return 1.0
	return clampf(standing / possible, 0.0, 1.0)


func support_under(boxes: Array, foot: Rect2) -> float:



	var reach: = foot.grow(0.6)
	var possible: = 0.0
	var standing: = 0.0
	for i in groups.size():
		if i >= foot0.size():
			continue
		var f: Rect2 = foot0[i]
		if f.size.x <= 0.0 or f.size.y <= 0.0:
			continue
		var cut: = f.intersection(reach)
		if cut.size.x <= 0.0 or cut.size.y <= 0.0:
			continue


		var rel: = clampf(cut.get_area() / maxf(f.get_area(), 0.01), 0.0, 1.0)
		if rel <= 0.02:
			continue
		possible += weight[i] * rel
		standing += weight[i] * rel * _support_survival(i, boxes)
	if possible <= 0.001:
		return 1.0
	return clampf(standing / possible, 0.0, 1.0)


















const SCRAP: = 0.16

func rebase(boxes: Array) -> bool:
	var keep_g: Array = []
	var keep_w: = PackedFloat32Array()
	var keep_a: = PackedFloat32Array()
	var keep_f: Array[Rect2] = []
	_owner.clear()
	full = 0.0
	for i in groups.size():
		var area: = 0.0
		var live: = PackedInt32Array()
		for id in (groups[i] as PackedInt32Array):
			if id < 0 or id >= boxes.size() or boxes[id].get("dead", false):
				continue
			var sz: Vector3 = boxes[id].size
			area += maxf(sz.x, sz.z) * sz.y
			live.append(id)
		if area <= 0.01 or live.is_empty():
			continue



		var worth: float = weight[i] * (area / maxf(area0[i], 0.01))
		for id in live:
			_owner[id] = keep_g.size()
		keep_g.append(live)
		keep_w.append(worth)
		keep_a.append(area)




		keep_f.append(foot0[i] if i < foot0.size() else Rect2())
		full += worth
	var was: = 0.0
	for w in weight:
		was += w
	groups = keep_g
	weight = keep_w
	area0 = keep_a
	foot0 = keep_f
	state = State.SOUND
	warn_t = 0.0
	last = 1.0
	return full > was * SCRAP














func condemn() -> void :
	if state != State.SOUND:
		return
	state = State.FAILING
	warn_t = WARN_TIME
