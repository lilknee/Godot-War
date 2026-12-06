class_name PanelDamage
extends RefCounted
































const TOUGH: = [2.2, 0.9, 0.9, 3.0, 0.9, 2.6, 2.6]

const FAIL_AT: = 0.5
const WARN_S: = 3.4

const DIRECT: = 0.35

const ROOF_HP: = 3.2

const NEIGHBOUR_K: = 0.82






const SLAB_PASS: = 0.3

const ROOF_BITE: = 0.42
static var slab_shield: = not UserArgs.args.has("--oldblockhits")

const WHOLE_SHARE: = 0.5

var block = null


var w0: = PackedFloat32Array()
var wl: = PackedFloat32Array()
var roof_hp: = PackedFloat32Array()

var failing: = {}

var _puff: = {}
var _rng: = RandomNumberGenerator.new()

var _queue: Array = []
var _queue_t: = 0.0


var last_dirty: = PackedInt32Array()
var last_opened: Array = []

var pieces_lost: = 0
var falls: = 0


func setup(b) -> void :
	block = b
	_rng.seed = b.layout.seed ^ 27469
	var n: int = b.cell.size()
	w0.resize(n)
	w0.fill(0.0)
	wl.resize(n)
	wl.fill(0.0)
	for p: PanelPiece in b.pieces:
		if p.bearing:
			w0[b.chunk_index(p.section, p.k)] += p.weight
			if p.alive:
				wl[b.chunk_index(p.section, p.k)] += p.weight
	roof_hp.resize(b.layout.sections.size())
	roof_hp.fill(ROOF_HP)


func support(s: int, k: int) -> float:
	var ci: int = block.chunk_index(s, k)
	return 1.0 if w0[ci] <= 0.0 else wl[ci] / w0[ci]







func take_blast(at: Vector3, radius: float, power: float) -> Rect2:
	var L: PanelLayout = block.layout
	last_dirty = PackedInt32Array()
	last_opened = []
	if radius <= 0.0 or power <= 0.0:
		return Rect2()
	if not L.rect.grow(radius + 1.0).has_point(Vector2(at.x, at.z)):
		return Rect2()
	if at.y > L.roof_y() + L.hut_h() + radius:
		return Rect2()
	var ids: = PackedInt32Array()


	var within: = slab_shield and L.rect.has_point(Vector2(at.x, at.z))
	var kb: = L.storey_of_y(at.y)
	for p: PanelPiece in block.pieces:
		if not p.alive:
			continue
		var d: = (at.clamp(p.aabb.position, p.aabb.end) - at).length()
		if d >= radius:
			continue
		var dmg: = power * pow(1.0 - d / radius, 0.8) * (1.3 if d < DIRECT else 1.0)
		if within and p.k != kb:
			dmg *= _slab_pass(p.section, kb, p.k)
		p.hp -= dmg / float(TOUGH[p.role])
		if p.hp <= 0.0:
			ids.append(p.id)


	if not PanelBalcony.old:
		for b: Array in block.balconies_standing():
			var bx: AABB = PanelBalcony.box(L, int(b[0]), int(b[1]), int(b[2]))
			var d: = (at.clamp(bx.position, bx.end) - at).length()
			if d >= radius:
				continue
			var dmg: = power * pow(1.0 - d / radius, 0.8) * (1.3 if d < DIRECT else 1.0)
			if within and int(b[1]) != kb:
				dmg *= _slab_pass(int(b[0]), kb, int(b[1]))
			var bi: int = block.balcony_index(int(b[0]), int(b[1]), int(b[2]))
			if block.hurt_balcony(bi, dmg):
				ids.append(block.pieces.size() + bi)

	var roofs: = PackedInt32Array()
	var top: = L.roof_y()
	if at.y > top - 0.6 and at.y < top + radius * 0.7:
		var q: = L.to_local(at)
		for s in L.sections.size():
			if not block.roof_alive(s):
				continue
			var sec: = L.sections[s]
			var du: = maxf(0.0, maxf(sec.u0 - q.x, q.x - sec.u1))
			var dv: = maxf(0.0, maxf( - q.y, q.y - PanelLayout.DEPTH))
			var d2: = Vector2(du, dv).length() + maxf(0.0, at.y - top)
			if d2 >= radius:
				continue
			var bite: = power * pow(1.0 - d2 / radius, 0.7)



			if slab_shield:
				bite = minf(bite, ROOF_HP * ROOF_BITE)
			roof_hp[s] -= bite
			if roof_hp[s] <= 0.0:
				roofs.append(s)
	if ids.is_empty() and roofs.is_empty():
		return Rect2()
	var g = block.game()
	if g != null:
		NetWorks.note(g, [NetWorks.Ev.BLOCK_HIT, _index(g), ids, roofs])
	var changed: = kill(ids)
	for s in roofs:
		cave_roof(s)
	return changed




func _slab_pass(s: int, ka: int, kb: int) -> float:
	var f: = 1.0
	for b in range(mini(ka, kb) + 1, maxi(ka, kb) + 1):
		if b <= block.storeys and block.cell[block.chunk_index(s, b)] == 1:
			f *= SLAB_PASS
	return f


func _index(g) -> int:
	return g.arena.blocks.find(block) if g != null and g.arena != null else -1






func kill(ids: PackedInt32Array) -> Rect2:
	var changed: = Rect2()
	var cells: = {}
	var arena = block.arena


	var share: = clampf(4.0 / float(maxi(ids.size(), 1)), 0.2, 1.0)
	for id in ids:

		if id >= block.pieces.size():
			block.kill_balcony(id - block.pieces.size(), share)
			continue
		if id < 0:
			continue
		var p: PanelPiece = block.pieces[id]
		if not p.alive:
			continue
		p.alive = false
		p.hp = 0.0
		pieces_lost += 1
		if p.box_id >= 0 and arena != null:
			var r: Rect2 = arena.remove_box(p.box_id)
			if r.size.x > 0.0:
				changed = r if changed.size.x <= 0.0 else changed.merge(r)
				last_dirty.append(p.box_id)
				last_opened.append(r)
		if p.shape != null and is_instance_valid(p.shape):
			p.shape.queue_free()
		p.shape = null
		var ci: int = block.chunk_index(p.section, p.k)
		if p.bearing:
			wl[ci] = maxf(wl[ci] - p.weight, 0.0)
		cells[ci] = true
		block.redraw_later(p.section, p.k)
		if p.k + 1 <= block.storeys:
			block.redraw_later(p.section, p.k + 1)
		if p.k > 0:
			block.redraw_later(p.section, p.k - 1)
		block.debris(p, share)

	for ci in cells:
		block.drop_unheld_balconies(ci / (block.storeys + 1), ci % (block.storeys + 1), share)
	if not Net.puppet():
		for ci in cells:
			_check(ci)
	return changed


func _check(ci: int) -> void :
	if failing.has(ci) or block.cell[ci] == 0:
		return
	var s: int = ci / (block.storeys + 1)
	var k: int = ci % (block.storeys + 1)
	if k >= block.storeys:
		return
	if support(s, k) < FAIL_AT:
		condemn(s, k)




func condemn(s: int, k: int, warn: = WARN_S) -> void :
	var ci: int = block.chunk_index(s, k)
	if failing.has(ci) or block.cell[ci] == 0:
		return
	failing[ci] = warn
	_puff[ci] = 0.0
	block.set_process(true)
	var g = block.game()
	if g != null:
		var c: Vector3 = block.layout.landing_point(s, k)
		g.on_sound(null, c + Vector3(0, 1.2, 0), Game.Sfx.IMPACT, true, 8.0)
		if g.has_method("_evacuate"):
			g._evacuate(block.building)
	print("[block] %s: section %d storey %d failing (%.0f%% of its walls)" % [
		block.layout.summary(), s, k + 1, support(s, k) * 100.0])



func cave_roof(s: int) -> void :
	if not block.roof_alive(s):
		return
	block.fall_roof(s)






func tick(delta: float) -> bool:
	for ci in failing.keys():

		if not failing.has(ci):
			continue
		failing[ci] = float(failing[ci]) - delta
		_puff[ci] = float(_puff.get(ci, 0.0)) - delta
		var s: int = ci / (block.storeys + 1)
		var k: int = ci % (block.storeys + 1)
		if float(_puff[ci]) <= 0.0:
			_puff[ci] = _rng.randf_range(0.18, 0.42)
			block.distress(s, k, 1.0 - float(failing[ci]) / WARN_S)

		if float(failing[ci]) <= 0.0:
			if Net.puppet():
				failing[ci] = 0.001
				continue
			failing.erase(ci)
			_puff.erase(ci)
			if block.cell[ci] == 1:
				fall(s, k)
	if not _queue.is_empty():
		_queue_t -= delta
		if _queue_t <= 0.0:
			var s: int = _queue.pop_front()
			_queue_t = 0.65
			if block.cell[block.chunk_index(s, 0)] == 1:
				condemn(s, 0, 0.45)
	return not failing.is_empty() or not _queue.is_empty()




func _cascade(s: int, k: int) -> int:
	var k0: = k
	var mass: int = block.storeys - k
	while k0 > 0:
		var below: = support(s, k0 - 1)
		var p: = clampf(0.22 + 0.09 * float(mass) + (1.0 - below) * 0.6, 0.0, 0.92)
		if _rng.randf() >= p:
			break
		k0 -= 1
		mass += 1
	return k0




func fall(s: int, k: int) -> void :
	var k0: = _cascade(s, k)
	var g = block.game()
	if g != null:
		NetWorks.note(g, [NetWorks.Ev.BLOCK_FALL, _index(g), s, k0])
	fall_now(s, k0)


func fall_now(s: int, k0: int) -> void :
	for kk in range(k0, block.storeys + 1):
		var ci: int = block.chunk_index(s, kk)
		failing.erase(ci)
		_puff.erase(ci)
	falls += 1
	block.bring_down(s, k0)
	if Net.puppet():
		return


	for t in [s - 1, s + 1]:
		if t < 0 or t >= block.layout.sections.size():
			continue
		for kk in range(k0, block.storeys):
			var ci: int = block.chunk_index(t, kk)
			if block.cell[ci] == 0:
				continue
			wl[ci] *= NEIGHBOUR_K
			_check(ci)
	if k0 == 0:
		_whole_block()


func _whole_block() -> void :
	var n: int = block.layout.sections.size()
	var going: = 0
	for s in n:
		var ci: int = block.chunk_index(s, 0)
		if block.cell[ci] == 0 or failing.has(ci) or support(s, 0) < FAIL_AT + 0.15:
			going += 1
	if float(going) < ceilf(float(n) * WHOLE_SHARE):
		return
	print("[block] %s: the ground storeys are going (%d of %d sections) -- the whole block comes down" % [
		block.layout.summary(), going, n])
	for s in n:
		if block.cell[block.chunk_index(s, 0)] == 1 and not failing.has(block.chunk_index(s, 0))\
		and not _queue.has(s):
			_queue.append(s)
	_queue_t = 0.3
	block.set_process(true)
