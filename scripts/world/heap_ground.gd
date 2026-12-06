class_name HeapGround
extends RefCounted






























static var slope_on: bool = not (UserArgs.args.has("--oldheapground") or UserArgs.args.has("--oldheapslope"))
static var floor_on: bool = not (UserArgs.args.has("--oldheapground") or UserArgs.args.has("--oldheapfloor"))
static var settle_on: bool = not (UserArgs.args.has("--oldheapground") or UserArgs.args.has("--oldheapsettle"))



const EDGE: = 0.64

static var eased: = 0
static var eased_heaps: = 0
static var settled: = 0






static func ease(hs: PackedFloat32Array, nu: int, nv: int, du: float, dv: float) -> int:
	var w: = nu + 1
	if hs.size() != w * (nv + 1) or nu < 1 or nv < 1 or du <= 0.0 or dv <= 0.0:
		return 0
	var lu: = EDGE * du
	var lv: = EDGE * dv
	var ld: = EDGE * sqrt(du * du + dv * dv)
	var lowered: = 0

	for j in nv + 1:
		var row: = j * w
		for i in w:
			var k: = row + i
			var h: = hs[k]
			if h <= 0.0:
				continue
			var was: = h
			if i > 0:
				var a: = hs[k - 1] + lu
				if a < h:
					h = a
			if j > 0:
				var b: = hs[k - w] + lv
				if b < h:
					h = b
				if i > 0:
					var c: = hs[k - w - 1] + ld
					if c < h:
						h = c
				if i < nu:
					var d: = hs[k - w + 1] + ld
					if d < h:
						h = d
			if h < was - 0.0005:
				hs[k] = h
				lowered += 1

	for j in range(nv, -1, -1):
		var row: = j * w
		for i in range(nu, -1, -1):
			var k: = row + i
			var h: = hs[k]
			if h <= 0.0:
				continue
			var was: = h
			if i < nu:
				var a: = hs[k + 1] + lu
				if a < h:
					h = a
			if j < nv:
				var b: = hs[k + w] + lv
				if b < h:
					h = b
				if i < nu:
					var c: = hs[k + w + 1] + ld
					if c < h:
						h = c
				if i > 0:
					var d: = hs[k + w - 1] + ld
					if d < h:
						h = d
			if h < was - 0.0005:
				hs[k] = h
				lowered += 1
	eased += lowered
	eased_heaps += 1
	return lowered





static func floor_under(b, p: Vector3) -> bool:
	var L: PanelLayout = b.layout
	var s: int = b.section_of(p)
	var k: int = L.storey_of_y(p.y)
	for j in range(k, -1, -1):
		if b.cell[b.chunk_index(s, j)] == 1:
			return true
	return false





static func settle(g, block, heap) -> int:
	if not settle_on or g == null or heap == null or Net.puppet() or not bool(heap.on_ground):
		return 0
	var n: = 0
	var reach: Rect2 = (heap.reach as Rect2).grow(0.3)
	for s in g.soldiers:
		if not is_instance_valid(s) or s.dead or s.stowed() or s.carrier != null:
			continue
		var p: Vector3 = s.global_position

		if p.y < -0.6 or not reach.has_point(Vector2(p.x, p.z)):
			continue
		var top: float = heap.top_at(p)
		if top == - INF or top <= 0.12 or top <= p.y + 0.03:
			continue

		if (block.layout.rect as Rect2).has_point(Vector2(p.x, p.z)) and floor_under(block, Vector3(p.x, 400.0, p.z)):
			continue

		s.global_position = Vector3(p.x, top + 0.14, p.z)
		s.velocity.y = 0.0
		s.reset_physics_interpolation()
		n += 1
	settled += n
	if n > 0 and PlayLog.on:
		PlayLog.note("HEAP", "%d men stood on %s's heap as it came down" % [n, block.name])
	return n



static func heap_at(g, p: Vector3, slack: = 0.6):
	if g == null or g.get("arena") == null or g.arena == null:
		return null
	var q: = Vector2(p.x, p.z)
	for blk in g.arena.blocks:
		if not is_instance_valid(blk) or blk.get("rubbles") == null:
			continue
		for heap in blk.rubbles:
			if heap == null or not bool(heap.on_ground) or not (heap.reach as Rect2).has_point(q):
				continue
			var top: float = heap.top_at(p)
			if top != - INF and top > 0.12 and absf(p.y - top) <= slack:
				return heap
	return null





static func under_at(g, p: Vector3, by: float) -> Array:
	if g == null or g.get("arena") == null or g.arena == null:
		return []
	var q: = Vector2(p.x, p.z)
	for blk in g.arena.blocks:
		if not is_instance_valid(blk) or blk.get("rubbles") == null or (blk.rubbles as Array).is_empty():
			continue
		var inside: bool = (blk.layout.rect as Rect2).has_point(q)
		for heap in blk.rubbles:
			if heap == null or not bool(heap.on_ground) or not (heap.reach as Rect2).has_point(q):
				continue
			var top: float = heap.top_at(p)
			if top == - INF or top <= 0.12 or top - p.y < by:
				continue
			if inside and floor_under(blk, Vector3(p.x, 400.0, p.z)):
				continue
			return [top]
	return []
