class_name DeckTiles
extends Node3D







































static var on: bool = not UserArgs.args.has("--olddeckstrips")


const BLOCK_CELLS: = 32

const LEAF_CELLS: = 4


var blocks_laid: = 0
var pieces: = 0
var last_ms: = 0.0


var laid_n: = 0

var _mat: Material = null
var _layers: = 0

var _sigs: = {}
var _nodes: = {}
var _counts: = {}
var _frame: = Rect2()





func lay(net: TrenchNet, own: Array, mat: Material, decal_layer: int) -> int:
	var t0: = Time.get_ticks_usec()
	var cell: = TrenchNet.CELL
	var lo: = maxf(net.origin, - net.half)
	var hi: = minf(net.origin + float(net.gn) * cell, net.half)
	var frame: = Rect2(lo, lo, hi - lo, hi - lo)
	var nb: = maxi(1, int(ceil(float(net.gn) / float(BLOCK_CELLS))))
	var bm: = float(BLOCK_CELLS) * cell

	if frame != _frame or mat != _mat or decal_layer != _layers:
		_clear()
		_frame = frame
		_mat = mat
		_layers = decal_layer


	var cuts: = {}
	var sigs: = {}
	for c: Vector2i in net.cells:
		var b: = Vector2i(c.x / BLOCK_CELLS, c.y / BLOCK_CELLS)
		if c.x < 0 or c.y < 0 or b.x >= nb or b.y >= nb:
			continue
		var r: = Rect2(net.origin + float(c.x) * cell, net.origin + float(c.y) * cell, cell, cell)
		if not cuts.has(b):
			cuts[b] = []
			sigs[b] = 0
		(cuts[b] as Array).append(r)
		sigs[b] = int(sigs[b]) + _sig(r)
	for list: Array in [net.carves, net.holes, own]:
		for r: Rect2 in list:
			var bx0: = clampi(int(floor((r.position.x - net.origin) / bm)), 0, nb - 1)
			var bx1: = clampi(int(floor((r.end.x - net.origin - 0.001) / bm)), 0, nb - 1)
			var bz0: = clampi(int(floor((r.position.y - net.origin) / bm)), 0, nb - 1)
			var bz1: = clampi(int(floor((r.end.y - net.origin - 0.001) / bm)), 0, nb - 1)
			for bz in range(bz0, bz1 + 1):
				for bx in range(bx0, bx1 + 1):
					var b: = Vector2i(bx, bz)
					if not cuts.has(b):
						cuts[b] = []
						sigs[b] = 0
					(cuts[b] as Array).append(r)
					sigs[b] = int(sigs[b]) + _sig(r)

	var laid: = 0
	for bz in nb:
		for bx in nb:
			var b: = Vector2i(bx, bz)

			var sig: int = int(sigs.get(b, 0)) + 1
			if _sigs.get(b, 0) == sig:
				continue
			_sigs[b] = sig
			var x0: = maxf(net.origin + float(bx) * bm, lo)
			var x1: = minf(net.origin + float(bx + 1) * bm, hi)
			var z0: = maxf(net.origin + float(bz) * bm, lo)
			var z1: = minf(net.origin + float(bz + 1) * bm, hi)
			var out: Array[Rect2] = []
			if x1 - x0 > 0.01 and z1 - z0 > 0.01:
				var mine: Array[Rect2] = []
				if cuts.has(b):
					mine.assign(cuts[b])
				_tile(Rect2(x0, z0, x1 - x0, z1 - z0), mine, float(LEAF_CELLS) * cell, net.origin, cell, out)
			_draw_block(b, Rect2(x0, z0, x1 - x0, z1 - z0), out)
			laid += 1
	blocks_laid = laid
	if laid > 0:
		laid_n += 1
	pieces = 0
	for b in _counts:
		pieces += int(_counts[b])
	last_ms = float(Time.get_ticks_usec() - t0) * 0.001
	return laid



func rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for b in _nodes:
		var mmi: MultiMeshInstance3D = _nodes[b]
		if mmi == null or not is_instance_valid(mmi):
			continue
		var buf: = mmi.multimesh.buffer
		for k in range(0, buf.size(), 12):
			out.append(Rect2(buf[k + 3] - buf[k] * 0.5, buf[k + 11] - buf[k + 10] * 0.5, buf[k], buf[k + 10]))
	return out


func _clear() -> void :
	for b in _nodes:
		var n = _nodes[b]
		if n != null and is_instance_valid(n):
			(n as Node).free()
	_nodes.clear()
	_sigs.clear()
	_counts.clear()



static func _sig(r: Rect2) -> int:
	return hash(r) & 70368744177663




func _draw_block(b: Vector2i, box: Rect2, out: Array[Rect2]) -> void :
	var old = _nodes.get(b)
	if old != null and is_instance_valid(old):
		(old as Node).free()
	_nodes.erase(b)
	_counts[b] = out.size()
	if out.is_empty():
		return
	var buf: = PackedFloat32Array()
	buf.resize(out.size() * 12)
	var k: = 0
	for r: Rect2 in out:
		buf[k] = r.size.x
		buf[k + 3] = r.position.x + r.size.x * 0.5
		buf[k + 5] = Arena.DECK_T
		buf[k + 7] = - Arena.DECK_T * 0.5
		buf[k + 10] = r.size.y
		buf[k + 11] = r.position.y + r.size.y * 0.5
		k += 12
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Arena.unit_box()
	mm.instance_count = out.size()
	mm.buffer = buf

	var aabb: = AABB(Vector3(box.position.x, - Arena.DECK_T, box.position.y), 
		Vector3(box.size.x, Arena.DECK_T, box.size.y))
	mm.custom_aabb = aabb
	var mmi: = MultiMeshInstance3D.new()
	mmi.name = "Block_%d_%d" % [b.x, b.y]
	mmi.multimesh = mm
	mmi.custom_aabb = aabb
	mmi.material_override = _mat

	mmi.layers |= _layers



	if Arena.piece_sort_layer:
		mmi.sorting_offset = - Arena.PIECE_SORT_OFFSET


	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	_nodes[b] = mmi




static func _tile(node: Rect2, cuts: Array[Rect2], leaf: float, origin: float, cell: float, 
		out: Array[Rect2]) -> void :


	if node.size.x <= 0.01 or node.size.y <= 0.01:
		return
	var mine: Array[Rect2] = []
	for c: Rect2 in cuts:
		if not c.intersects(node):
			continue
		if c.encloses(node):
			return
		mine.append(c)
	if mine.is_empty():
		out.append(node)
		return
	if maxf(node.size.x, node.size.y) <= leaf + 0.01:


		for r: Rect2 in _minus(node, mine):
			if r.size.x >= 0.01 and r.size.y >= 0.01:
				out.append(r)
		return
	var mx: = origin + roundf((node.position.x + node.size.x * 0.5 - origin) / cell) * cell
	var mz: = origin + roundf((node.position.y + node.size.y * 0.5 - origin) / cell) * cell
	if mx <= node.position.x + 0.01 or mx >= node.end.x - 0.01:
		mx = node.position.x + node.size.x * 0.5
	if mz <= node.position.y + 0.01 or mz >= node.end.y - 0.01:
		mz = node.position.y + node.size.y * 0.5
	for q in 4:
		var x0: = node.position.x if (q & 1) == 0 else mx
		var x1: = mx if (q & 1) == 0 else node.end.x
		var z0: = node.position.y if (q & 2) == 0 else mz
		var z1: = mz if (q & 2) == 0 else node.end.y
		_tile(Rect2(x0, z0, x1 - x0, z1 - z0), mine, leaf, origin, cell, out)



static func _minus(rect: Rect2, cuts: Array[Rect2]) -> Array[Rect2]:
	var rects: Array[Rect2] = [rect]
	for cut: Rect2 in cuts:
		var next: Array[Rect2] = []
		for r: Rect2 in rects:
			if not r.intersects(cut):
				next.append(r)
				continue
			var x0: = maxf(r.position.x, cut.position.x)
			var x1: = minf(r.end.x, cut.end.x)
			var z0: = maxf(r.position.y, cut.position.y)
			var z1: = minf(r.end.y, cut.end.y)
			if z0 - r.position.y > 0.01:
				next.append(Rect2(r.position.x, r.position.y, r.size.x, z0 - r.position.y))
			if r.end.y - z1 > 0.01:
				next.append(Rect2(r.position.x, z1, r.size.x, r.end.y - z1))
			if x0 - r.position.x > 0.01:
				next.append(Rect2(r.position.x, z0, x0 - r.position.x, z1 - z0))
			if r.end.x - x1 > 0.01:
				next.append(Rect2(x1, z0, r.end.x - x1, z1 - z0))
		rects = next
	return rects
