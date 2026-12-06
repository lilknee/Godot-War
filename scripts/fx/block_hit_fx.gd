class_name BlockHitFX
extends Node3D










































enum Seat{NONE, WALL, INSIDE, ROOF, FOOT}

static var on: = not UserArgs.args.has("--oldblockhits")

static var seats: = [0, 0, 0, 0, 0]
static var _log: = UserArgs.args.has("--log")


const ON_FACE: = 1.8


const FOOT_H: = 1.7


const SAME_NEAR: = 2.2
const SAME_GAP: = 2.5

var game: Node = null
var debris: BlockDebris = null
var smoke: BlockSmokeFX = null
var _recent: Array[Vector4] = []




static func of(g: Node) -> BlockHitFX:
	if not on or g == null:
		return null
	var host = g.get("collapse_fx")
	if host == null or not is_instance_valid(host):
		return null
	var fx: = (host as Node).get_node_or_null(^"BlockHitFX") as BlockHitFX
	if fx != null:
		return fx
	fx = BlockHitFX.new()
	fx.name = "BlockHitFX"
	fx.game = g
	(host as Node).add_child(fx)
	fx.debris = BlockDebris.new()
	fx.debris.arena = g.get("arena")
	fx.add_child(fx.debris)
	fx.smoke = BlockSmokeFX.new()
	fx.add_child(fx.smoke)
	return fx






static func seat_of(arena: Node, at: Vector3, normal: Vector3) -> Dictionary:
	var none: = {"seat": Seat.NONE}
	if not on or arena == null or arena.get("blocks") == null:
		return none
	for blk in arena.blocks:
		if not is_instance_valid(blk):
			continue
		var L: PanelLayout = blk.layout
		if not L.rect.grow(ON_FACE).has_point(Vector2(at.x, at.z)):
			continue
		if at.y > L.roof_y() + L.hut_h() + 3.0:
			continue
		var q: = L.to_local(at)
		var inside: = q.x >= 0.0 and q.x <= L.length and q.y >= 0.0 and q.y <= PanelLayout.DEPTH
		if inside and at.y >= L.roof_y() - 0.25:
			return {"seat": Seat.ROOF, "blk": blk, "deck": L.roof_y(), "out": Vector3.UP, 
				"k": blk.storeys}
		if inside:
			var k: = clampi(L.storey_of_y(at.y), 0, blk.storeys - 1)
			return {"seat": Seat.INSIDE, "blk": blk, "deck": L.floor_y(k), "out": Vector3.ZERO, "k": k}

		var ex: = [ - q.y, q.y - PanelLayout.DEPTH, - q.x, q.x - L.length]
		var dirs: = [ - L.v_dir(), L.v_dir(), - L.u_dir(), L.u_dir()]
		var best: = 0
		for i in 4:
			if float(ex[i]) > float(ex[best]):
				best = i
		var out: Vector3 = dirs[best]
		var k2: = clampi(L.storey_of_y(at.y), 0, blk.storeys)
		if at.y < FOOT_H:
			return {"seat": Seat.FOOT, "blk": blk, "deck": NAN, "out": out, "k": 0}
		return {"seat": Seat.WALL, "blk": blk, "deck": at.y - 0.45, "out": out, "k": k2}
	return none




static func power_of(kind: int, size: float, grad: = false) -> float:
	var base: = 0.8
	match kind:
		ExplosionFX.Kind.ROCKET:
			base = 2.4 if grad else 1.3
		ExplosionFX.Kind.SHELL:
			base = 1.8
		ExplosionFX.Kind.VEHICLE:
			base = 2.0
		ExplosionFX.Kind.BOMB:
			base = 2.5
		ExplosionFX.Kind.BOMB_SMALL:
			base = 1.6
		ExplosionFX.Kind.HEAVY_ARTILLERY:
			base = 3.4
		ExplosionFX.Kind.AIR_BOMB:
			base = 4.5
	return base * size





func on_blast(at: Vector3, normal: Vector3, kind: int, size: float, grad: bool, 
		where: Dictionary, room: = false) -> void :
	var seat: int = where.get("seat", Seat.NONE)
	if seat == Seat.NONE:
		return
	seats[seat] += 1
	var blk: PanelBlock = where.blk
	var L: = blk.layout
	var power: = power_of(kind, size, grad)
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(at.x * 8.0), roundi(at.y * 8.0), roundi(at.z * 8.0)))
	var out: Vector3 = where.get("out", Vector3.UP)
	var from: = at
	var inside: = seat == Seat.INSIDE
	if inside:

		var vent: = _vent(blk, at, int(where.k))
		from = vent[0]
		out = vent[1]
	elif seat == Seat.ROOF:
		out = Vector3.UP

		if power >= 0.45:
			blk.hole_roof(at, 0.5 + 0.38 * power)

	var again: = _again(from)
	if debris != null:
		debris.spray(from, out, power, L.finish if not inside else 6, inside)


	if smoke == null or again or (inside and room):
		return
	var smoulder: = 6.0 if power < 0.5 else 12.0 + 9.0 * power
	var fire: = 0.0
	if power >= 0.5 and rng.randf() < clampf(0.08 + 0.15 * power, 0.0, 0.85):
		fire = rng.randf_range(70.0, 100.0) + 20.0 * power


	smoke.hit(game, from, out, from + (Vector3.DOWN * 0.5 if seat == Seat.WALL else Vector3.ZERO), 
		power, smoulder, fire, rng)
	if _log:
		print("[blockhit] %s on %s, storey %d: power %.1f, smoulder %.0f s%s" % [
			Seat.keys()[seat], L.summary(), int(where.get("k", 0)) + 1, power, smoulder, 
			", the room burning %.0f s" % fire if fire > 0.0 else ""])





func _vent(blk: PanelBlock, at: Vector3, k: int) -> Array:
	var L: = blk.layout
	var s: = blk.section_of(at)
	var best: = [at, Vector3.UP]
	var bd: = INF
	for wi in L.walls.size():
		var w: PanelLayout.Wall = L.walls[wi]
		if not w.exterior or w.section != s:
			continue
		var run0: = L.to_world(w.a.x, w.a.y)
		var dir: = (L.to_world(w.b.x, w.b.y) - run0).normalized()
		for o: Dictionary in L.openings(w, k):
			var p: = run0 + dir * float(o.at)
			p.y = L.floor_y(k) + (float(o.lo) + float(o.hi)) * 0.5
			var d: = p.distance_squared_to(at)
			if d < bd:
				bd = d
				best = [p + blk.outward(w) * 0.2, blk.outward(w)]
	for p: PanelPiece in blk.chunk_pieces(s, k):
		var w: PanelLayout.Wall = L.walls[p.wall]
		if p.alive or not w.exterior:
			continue
		var c: = p.aabb.get_center()
		var d: = c.distance_squared_to(at)
		if d < bd:
			bd = d
			best = [c + blk.outward(w) * (w.t * 0.5 + 0.2), blk.outward(w)]
	return best


func _again(at: Vector3) -> bool:
	var now: = BlockDebris.now()
	for r: Vector4 in _recent:
		if now - r.w < SAME_GAP and Vector3(r.x, r.y, r.z).distance_to(at) < SAME_NEAR:
			return true
	_recent.append(Vector4(at.x, at.y, at.z, now))
	if _recent.size() > 12:
		_recent.pop_front()
	return false
