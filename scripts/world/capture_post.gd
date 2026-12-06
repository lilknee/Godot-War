class_name CapturePost
extends Node3D













































const WALL_R: = 7.2

const THICK: = 0.66



const COURSES: = 6


const PITCH: = 0.17

const ARCS: = 6
const ARC_FILL: = 0.7

const RUN: = 1.8

const COVER_MIN: = 2

const BLAST_K: = 1.25

const REACH_K: = 1.35

const SPILL_KEEP: = 0.55

const NUKE_KEEP: = 0.33

const SPILL_BURST: = 0.4


const LID_PROUD: = 0.01
const BAND_PROUD: = 0.006

const PLINTH_BAG: = 0.9

const HEAP_PITCH: = 0.185

const CAN: = Vector3(0.17, 0.47, 0.35)
const CAN_R: = 0.26

const PLACE_TRIES: = 6


const PRESS: = 0.015



const FOOT_R: = 9.6


class Run:
	var a: = Vector3.ZERO
	var b: = Vector3.ZERO

	var out: = Vector3.ZERO
	var courses: = COURSES

	var hp: = float(COURSES)


	var built: = COURSES
	var rake_a: = false
	var rake_b: = false
	var box: = -1
	var seed: = 0

	var spill: Array = []

	func mid() -> Vector3:
		return (a + b) * 0.5

	func height() -> float:
		return 0.05 + float(maxi(courses - 1, 0)) * PITCH + SandbagMesh.SIZE.y * 0.65



class Crate:
	var at: = Vector3.ZERO
	var yaw: = 0.0
	var size: = Vector3.ZERO
	var box: = -1
	var node: Node3D = null
	var smashed: = false

	var on: = -1


var game: Node = null

var letter: = "A"

var facing: = Vector3.FORWARD
var runs: Array[Run] = []
var crates: Array[Crate] = []
var flag: TownFlag = null

var hits: = 0
var breached: = 0


var bare: = false



var plain: = false


var _sign: Node3D = null
var _sign_down: = false
var _cans: Array[Node3D] = []
var _bags: Array[MultiMeshInstance3D] = []
var _dress_bags: Array = []

var _reach: = WALL_R
var _rng: = RandomNumberGenerator.new()








func build(g: Node, at: Vector3, toward: Vector3, letter_: String, seed_: int, 
		kind: = -1, keep: = 0.0) -> void :
	game = g
	letter = letter_
	position = Vector3(at.x, 0.0, at.z)
	var f: = Vector3(toward.x, 0.0, toward.z)
	facing = f.normalized() if f.length_squared() > 0.01 else Vector3.FORWARD
	_rng.seed = seed_





	bare = PointSites.look and (kind == PointSites.Kind.TRENCH or kind == PointSites.Kind.ROCKS)
	var t0: = Time.get_ticks_usec()
	if plain:
		pass
	elif FlagCover.on:



		if kind != PointSites.Kind.ROCKS:
			FlagCover.lay(self, kind)
			for r in runs:
				r.box = _register_run(r)
				_reach = maxf(_reach, maxf(_v2(r.a - position).length(), _v2(r.b - position).length()) + THICK)
		_lay_loose(kind)
	elif bare:
		_lay_loose(kind)
	else:
		_lay_ring()
		_lay_dressing()
	var t1: = Time.get_ticks_usec()
	_raise_flag()
	_put_sign()
	_redraw()
	if kind != PointSites.Kind.TOWN and not bare and not plain:
		_scar_ground(keep)



	if CampaignBuild.timing:
		await CampaignBuild.point(&"post_dress")
	var t2: = Time.get_ticks_usec()


	var ids: = PackedInt32Array()
	for r in runs:
		if r.box >= 0:
			ids.append(r.box)
	for c in crates:
		if c.box >= 0:
			ids.append(c.box)
	if not ids.is_empty():
		var foot: = Rect2(at.x - WALL_R - 2.0, at.z - WALL_R - 2.0, 
			(WALL_R + 2.0) * 2.0, (WALL_R + 2.0) * 2.0)

		if _reach > WALL_R:
			foot = Rect2(at.x - _reach - 2.0, at.z - _reach - 2.0, (_reach + 2.0) * 2.0, (_reach + 2.0) * 2.0)
		Sandbags.announce(game, foot, ids)
	if UserArgs.args.has("--log"):
		print("[points] post %s: laid %.1f, dressed %.1f, announced %.1f ms (%d boxes)" % [letter, 
			(t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (Time.get_ticks_usec() - t2) / 1000.0, ids.size()])




func _lay_ring() -> void :
	var base: = atan2(facing.x, facing.z)
	var sixth: = TAU / float(ARCS)
	var span: = sixth * ARC_FILL
	for k in ARCS:


		var mid_a: = base + sixth * float(k)
		var a0: = mid_a - span * 0.5
		var length: = span * WALL_R
		var n: int = maxi(1, int(ceil(length / RUN)))
		for i in n:
			var t0: = a0 + span * float(i) / float(n)
			var t1: = a0 + span * float(i + 1) / float(n)
			var r: = Run.new()
			r.a = position + Vector3(sin(t0), 0.0, cos(t0)) * WALL_R
			r.b = position + Vector3(sin(t1), 0.0, cos(t1)) * WALL_R
			var tm: = (t0 + t1) * 0.5
			r.out = Vector3(sin(tm), 0.0, cos(tm))
			r.seed = _rng.randi()


			if not _run_clear(r):
				continue

			if FlagWorks.on and not _dry(r.mid(), THICK * 0.5 - 0.3):
				continue
			runs.append(r)
	for r in runs:
		r.box = _register_run(r)





func _run_clear(r: Run) -> bool:
	if game == null or game.get("arena") == null:
		return true
	var half_len: = (r.b - r.a).length() * 0.5
	if not game.arena.solids_near(r.mid() + Vector3.UP * 0.5, half_len + THICK * 0.5, 
			0.25).is_empty():
		return false



	if _box_by(_v2(r.a), _v2(r.b), r.mid(), half_len + THICK * 0.5, THICK * 0.5 + 0.05):
		return false
	var rect: = _run_rect(r)
	for building in game.arena.buildings:
		if not building.fallen and building.rect.intersects(rect):
			return false
	return true






func _register_run(r: Run) -> int:
	if game == null or game.get("arena") == null or r.courses < COVER_MIN:
		return -1
	var d: = r.b - r.a
	d.y = 0.0
	var length: = d.length()
	if length < 0.05:
		return -1
	var yaw: = atan2(d.x, d.z)
	var h: = r.height()
	var size: = Vector3(absf(sin(yaw)) * length + absf(cos(yaw)) * THICK, h, 
		absf(cos(yaw)) * length + absf(sin(yaw)) * THICK)
	var mid: = r.mid()
	mid.y = 0.0
	return game.arena.add_box(mid, size, StructureMat.mat("sandbag"), {
		"dress": false, 
		"walk": true, 
		"slots": true, 
		"fixed": false, 
		"frail": true, 
		"rammable": true, 
	})




func _run_bags(r: Run, out: Array) -> void :

	if FlagCover.on:
		FlagCover.run_bags(r, out)
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = r.seed
	var d: = r.b - r.a
	d.y = 0.0
	var length: = d.length()
	if length < 0.05:
		return
	var along: = d / length
	var across: = Vector3(along.z, 0.0, - along.x)
	if across.dot(r.out) < 0.0:
		across = - across


	var yaw: = atan2(along.x, along.z) + PI * 0.5
	var bag: = SandbagMesh.SIZE
	for c in COURSES:


		var header: = c % 2 == 1
		var y: = 0.05 + float(c) * PITCH
		var standing: = c < r.courses
		if header:

			var per: = maxi(1, int(round(length / (bag.z * 0.93))))
			var step: = length / float(per)
			for i in per:
				var jx: = rng.randf_range(-0.03, 0.03)
				var jz: = rng.randf_range(-0.035, 0.035)
				var jyaw: = rng.randf_range(-0.1, 0.1)
				var tilt: = rng.randf_range(-0.05, 0.05)
				var sc: = Vector3(rng.randf_range(0.97, 1.05), rng.randf_range(0.92, 1.06), 
					rng.randf_range(0.96, 1.04))
				var mat: = rng.randi() % 2
				if not standing:
					continue
				var p: = r.a + along * (step * (float(i) + 0.5) + jx) + across * jz
				p.y = y
				out.append([_bag_xf(p, yaw + PI * 0.5 + jyaw, tilt, sc), false, mat])
		else:


			var per: = maxi(1, int(round(length / (bag.x * 0.9))))
			var step: = length / float(per)
			for row in 2:
				var off: = (float(row) - 0.5) * THICK * 0.5
				var lap: = step * 0.5 * float((row + c / 2) % 2)
				for i in per:
					var jx: = rng.randf_range(-0.03, 0.03)
					var jz: = rng.randf_range(-0.03, 0.03)
					var jyaw: = rng.randf_range(-0.08, 0.08)
					var tilt: = rng.randf_range(-0.04, 0.04)
					var sc: = Vector3(rng.randf_range(0.96, 1.04), rng.randf_range(0.92, 1.06), 
						rng.randf_range(0.95, 1.05))
					var mat: = rng.randi() % 2
					if not standing:
						continue
					var s: = clampf(step * (float(i) + 0.5) + lap + jx - step * 0.25, 
						bag.x * 0.45, length - bag.x * 0.45)
					var p: = r.a + along * s + across * (off + jz)
					p.y = y
					out.append([_bag_xf(p, yaw + jyaw, tilt, sc), false, mat])


static func _bag_xf(p: Vector3, yaw: float, tilt: float, sc: Vector3) -> Transform3D:
	var basis: = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt * 0.5)\
	* Basis(Vector3.FORWARD, tilt)
	return Transform3D(basis.scaled_local(sc), p)




func _lay_dressing() -> void :
	var sixth: = TAU / float(ARCS)
	var base: = atan2(facing.x, facing.z)


	for k: int in [1, 3, 5]:
		var ang: = base + sixth * float(k) + _rng.randf_range(-0.18, 0.18)
		var inward: = - Vector3(sin(ang), 0.0, cos(ang))
		var at: = position - inward * (WALL_R - THICK * 0.5 - 0.75)
		var along: = Vector3(inward.z, 0.0, - inward.x)
		var n: = 1 + _rng.randi() % 2


		if not _ground_free(at, 1.2):
			continue
		for i in n:
			var c: = Crate.new()
			c.size = Vector3(0.92, 0.42, 0.5)
			c.at = at + along * (float(i) - float(n - 1) * 0.5) * 1.02
			c.at.y += _bank_under(c.at)
			c.yaw = atan2(along.x, along.z) + _rng.randf_range(-0.08, 0.08)
			crates.append(c)
		if _rng.randf() < 0.6:



			var under: = crates.size() - n + _rng.randi() % n
			var below: Crate = crates[under]
			var top: = Crate.new()
			top.size = Vector3(0.92, 0.42, 0.5)
			top.at = below.at + Vector3.UP * (below.size.y + LID_PROUD + BAND_PROUD + 0.002)\
			+ along * _rng.randf_range(-0.03, 0.03)
			top.yaw = below.yaw + _rng.randf_range(-0.1, 0.1)
			top.on = under
			crates.append(top)



		var cans_at: = at + along * (float(n) * 0.5 + 0.55)
		if k == 3 and _ground_free(cans_at + along * 0.2, 0.75):
			_jerrycans(cans_at, along)
	for c in crates:
		_make_crate(c)


	var ang2: = base + sixth * 4.0 + _rng.randf_range(-0.2, 0.2)
	var inward2: = - Vector3(sin(ang2), 0.0, cos(ang2))
	var heap: = position - inward2 * (WALL_R - THICK * 0.5 - 0.8)
	var yaw2: = atan2(inward2.z, - inward2.x) + PI * 0.5



	var layout: = [Vector2(-0.31, 0), Vector2(0.31, 0), Vector2(0.0, 0.4), 
		Vector2(-0.31, 0.0), Vector2(0.31, 0.0), Vector2(0.0, 0.0)]

	var heap_ok: = _ground_free(heap, 1.0)
	for i in layout.size():
		var course: = 0 if i < 3 else (1 if i < 5 else 2)
		var v: Vector2 = layout[i]
		var p: = heap + Vector3(cos(yaw2), 0.0, - sin(yaw2)) * v.x\
		+ inward2 * (v.y - 0.15)
		p.y = 0.05 + float(course) * HEAP_PITCH
		var bag: = [_bag_xf(p, yaw2 + _rng.randf_range(-0.04, 0.04), 
			_rng.randf_range(-0.02, 0.02), Vector3.ONE), false, _rng.randi() % 2]
		if heap_ok:
			_dress_bags.append(bag)
	_plinth_bags()








func _lay_loose(kind: int) -> void :
	var farm: = kind == PointSites.Kind.ROCKS
	var used: Array[Vector3] = []


	var at: = _loose_spot(used, 1.5)
	if at != Vector3.INF:
		var yaw: = _rng.randf() * TAU
		var along: = Vector3(sin(yaw), 0.0, cos(yaw))
		var n: = 2
		for i in n:
			var c: = Crate.new()
			c.size = Vector3(0.92, 0.42, 0.5)
			c.at = at + along * (float(i) - 0.5) * 1.02
			c.at.y += _bank_under(c.at)
			c.yaw = yaw + _rng.randf_range(-0.08, 0.08)
			crates.append(c)
		if _rng.randf() < 0.65:
			var under: = crates.size() - n + _rng.randi() % n
			var below: Crate = crates[under]
			var top: = Crate.new()
			top.size = below.size
			top.at = below.at + Vector3.UP * (below.size.y + LID_PROUD + BAND_PROUD + 0.002)\
			+ along * _rng.randf_range(-0.03, 0.03)
			top.yaw = below.yaw + _rng.randf_range(-0.12, 0.12)
			top.on = under
			crates.append(top)

		var cans_at: = at + along * 1.6 + Vector3(along.z, 0.0, - along.x) * 0.2
		if _ground_free(cans_at, 0.6) and _dry(cans_at, 0.4):
			_jerrycans(cans_at, Vector3(along.z, 0.0, - along.x))
	if not farm:

		var at2: = _loose_spot(used, 0.9)
		if at2 != Vector3.INF:
			var c: = Crate.new()
			c.size = Vector3(0.92, 0.42, 0.5)
			c.at = at2
			c.at.y += _bank_under(c.at)
			c.yaw = _rng.randf() * TAU
			crates.append(c)

		var heap: = _loose_spot(used, 1.2)
		if heap != Vector3.INF:
			var yaw2: = _rng.randf() * TAU
			var x2: = Vector3(cos(yaw2), 0.0, - sin(yaw2))
			var z2: = Vector3(sin(yaw2), 0.0, cos(yaw2))
			var layout: = [Vector2(-0.31, 0), Vector2(0.31, 0), Vector2(0.0, 0.4), 
				Vector2(-0.31, 0.0), Vector2(0.31, 0.0), Vector2(0.0, 0.0)]
			var keep_n: = 3 + _rng.randi() % 4
			for i in keep_n:
				var course: = 0 if i < 3 else (1 if i < 5 else 2)
				var v: Vector2 = layout[i]
				var p: = heap + x2 * v.x + z2 * (v.y - 0.15)

				p.y = 0.05 + float(course) * (0.222 if FlagCover.on else HEAP_PITCH)


				_dress_bags.append([_bag_xf(p, yaw2 + _rng.randf_range(-0.04, 0.04), 
					_rng.randf_range(-0.02, 0.02), Vector3.ONE), false, _rng.randi() % 2])
	for c in crates:
		_make_crate(c)
	_plinth_bags()






func _loose_spot(used: Array[Vector3], r: float) -> Vector3:
	var clear_of_plinth: = plinth_foot() * 0.5 + r + 0.6
	for attempt in 14:
		var b: = _rng.randf() * TAU
		var d: = _rng.randf_range(clear_of_plinth, clear_of_plinth + 2.6)
		var p: = position + Vector3(sin(b), 0.0, cos(b)) * d
		var far: = true
		for q in used:
			if q.distance_to(p) < r + 1.8:
				far = false
				break
		if far and _ground_free(p, r) and _dry(p, r) and _off_road(p, r) and _off_cover(p, r):
			used.append(p)
			return p
	return Vector3.INF




func _off_cover(p: Vector3, r: float) -> bool:
	for run in runs:
		if _run_gap(run, p) < THICK * 0.5 + r + 0.25:
			return false
	var shape: = [_v2(p), _v2(p), r]
	for e in _dress_bags:
		if _clear(shape, _bag_cap(e[0], e[1])) < 0.1:
			return false
	return true









const BANK_SET: = 0.015

func _bank_under(p: Vector3, r: = 0.55) -> float:
	if FaceFix.old or game == null or game.get("arena") == null:
		return 0.0
	var w = game.arena.water
	if w == null:
		return 0.0
	for k in 9:
		var q: = Vector2(p.x, p.z)
		if k > 0:
			q += Vector2(sin(TAU * float(k) / 8.0), cos(TAU * float(k) / 8.0)) * r
		if w.apron_at(q):
			return - BANK_SET
	return 0.0



func _off_road(p: Vector3, r: float) -> bool:
	if game == null or game.get("arena") == null or game.arena.plan == null:
		return true
	return game.arena.plan.rect_clear_of_roads(Rect2(p.x - r, p.z - r, r * 2.0, r * 2.0), 0.3)





func _dry(p: Vector3, r: float) -> bool:
	if game == null or game.get("arena") == null:
		return true
	var tr = game.arena.get("runs")
	if tr == null:
		return true
	return float(tr.sdf(p.x, p.z)) > r + 1.6









func _plinth_bags() -> void :
	if not TownFlag.enabled:
		return
	var half: = TownFlag.PLINTH * 0.5
	var sc: = Vector3(PLINTH_BAG, PLINTH_BAG, PLINTH_BAG)
	var out_d: = half + SandbagMesh.SIZE.z * PLINTH_BAG * 0.5 * 1.05 + 0.025
	var i: = 0
	for side in 4:
		var n: = Vector3(float(side == 0) - float(side == 2), 0.0, 
			float(side == 1) - float(side == 3))
		var along: = Vector3(n.z, 0.0, - n.x)
		for k: float in [-1.0, 1.0]:
			var p: = position + n * out_d + along * (k * 0.27)


			p.y = 0.05 * PLINTH_BAG - 0.004
			var yaw: = atan2(along.x, along.z) + PI * 0.5
			_dress_bags.append([_bag_xf(p, yaw, 0.0, sc), false, i % 2])
			i += 1




func _ground_free(at: Vector3, r: float) -> bool:
	if game == null or game.get("arena") == null:
		return true


	for bb: AABB in game.arena.solids_near(at + Vector3.UP * 0.4, r, 0.25):
		if not _ours(bb):
			return false

	return not _box_by(_v2(at), _v2(at), at, r, r)




func _ours(bb: AABB) -> bool:
	var c: = bb.get_center()
	for run in runs:
		var m: = run.mid()
		if absf(c.x - m.x) < 0.05 and absf(c.z - m.z) < 0.05:
			return true
	return false





func _box_by(a: Vector2, b: Vector2, at: Vector3, r: float, gap: float) -> bool:
	for bb: AABB in game.arena.solids_near(at + Vector3.UP * 0.5, r + 2.6, 0.25):
		if _ours(bb):
			continue
		var rect: = [Vector2(bb.position.x + bb.size.x * 0.5, bb.position.z + bb.size.z * 0.5), 
			Vector2.RIGHT, bb.size.x * 0.5, bb.size.z * 0.5]
		if _seg_rect_gap(a, b, rect) < gap:
			return true
	return false





func _crate_team() -> int:
	return posmod(letter.unicode_at(0) - 65, 2) if letter != "" else 0


func _make_crate(c: Crate) -> void :
	var holder: = Node3D.new()
	holder.name = "crate"
	add_child(holder)
	holder.global_position = c.at + Vector3.UP * c.size.y * 0.5
	holder.rotation.y = c.yaw


	var real: = AmmoCrate.dress(_crate_team(), c.size, true)
	if real != null:
		real.position = Vector3(0.0, - c.size.y * 0.5, 0.0)
		holder.add_child(real)



	if real == null:
		var body: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = c.size
		body.mesh = bm
		body.material_override = StructureMat.mat("plank")
		holder.add_child(body)


	for sx: float in ([] if real != null else [-0.3, 0.3]):
		var band: = MeshInstance3D.new()
		var bb: = BoxMesh.new()
		bb.size = Vector3(0.05, c.size.y + 0.012, c.size.z + 0.012)
		band.mesh = bb
		band.position.x = sx
		band.material_override = StructureMat.mat("steel")
		holder.add_child(band)
	if real == null:
		var lid: = MeshInstance3D.new()
		var lm: = BoxMesh.new()
		lm.size = Vector3(c.size.x + 0.02, 0.04, c.size.z + 0.02)
		lid.mesh = lm
		lid.position.y = c.size.y * 0.5 - 0.01
		lid.material_override = StructureMat.mat("beam")
		holder.add_child(lid)
	c.node = holder


	if c.at.y < 0.1 and game != null and game.get("arena") != null:
		var foot: = Vector3(c.size.x, c.size.y, c.size.z)
		var yaw: = c.yaw
		var aa: = Vector3(absf(cos(yaw)) * foot.x + absf(sin(yaw)) * foot.z, foot.y, 
			absf(sin(yaw)) * foot.x + absf(cos(yaw)) * foot.z)
		c.box = game.arena.add_box(Vector3(c.at.x, 0.0, c.at.z), aa, 
			StructureMat.mat("plank"), {"dress": false, "walk": true, "slots": false, 
			"fixed": false, "frail": true, "rammable": true})






func _jerrycans(at: Vector3, along: Vector3) -> void :
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.23, 0.14)
	m.roughness = 0.74
	m.metallic = 0.0
	for i in 2:
		var can: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = CAN
		can.mesh = bm
		can.material_override = m
		add_child(can)
		can.global_position = at + along * float(i) * (CAN.x + 0.04)\
		+ Vector3.UP * (CAN.y * 0.5 + 0.002)
		can.rotation.y = atan2(along.x, along.z) + PI * 0.5 + _rng.randf_range(-0.05, 0.05)
		_cans.append(can)
		var handle: = MeshInstance3D.new()
		var hm: = BoxMesh.new()
		hm.size = Vector3(0.05, 0.06, 0.22)
		handle.mesh = hm
		handle.material_override = m
		handle.position.y = 0.26
		can.add_child(handle)




func _raise_flag() -> void :
	if not TownFlag.enabled or game == null or game.get("arena") == null:
		return
	flag = TownFlag.new()
	add_child(flag)
	var snowy: bool = game.cfg != null and game.cfg.style == MatchConfig.Style.SNOW
	flag.build(Weather.dir(), snowy)


	var side: = plinth_foot()
	var id: int = game.arena.add_box(position, Vector3(side, TownFlag.PLINTH_H, side), 
		null, {"dress": false, "slots": false, "sight": false})
	if id >= 0:
		var foot: = Rect2(position.x - side * 0.5, position.z - side * 0.5, side, side)
		Sandbags.announce(game, foot.grow(1.0), PackedInt32Array([id]))



static func plinth_foot() -> float:
	return TownFlag.PLINTH + 2.0 * (SandbagMesh.SIZE.z * PLINTH_BAG * 1.05 + 0.025 + 0.01)




func _put_sign() -> void :
	var sixth: = TAU / float(ARCS)
	var base: = atan2(facing.x, facing.z)
	var cam: = atan2(1.0, 1.0)



	var gaps: Array = []
	for k in ARCS:
		var g: = base + sixth * (float(k) + 0.5)
		gaps.append([absf(wrapf(g - cam, - PI, PI)), g])
	gaps.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var best: float = gaps[0][1]
	for e: Array in gaps:
		var o: = Vector3(sin(float(e[1])), 0.0, cos(float(e[1])))
		if _ground_free(position + o * (WALL_R + 1.1) + Vector3(o.z, 0.0, - o.x) * 1.55, 0.8):
			best = float(e[1])
			break
	var out: = Vector3(sin(best), 0.0, cos(best))
	var side: = Vector3(out.z, 0.0, - out.x)
	var at: = position + out * (WALL_R + 1.1) + side * 1.55
	if bare or FlagCover.on:


		var taken: = _taken()
		var found: = false
		for k in 12:
			var bb: = cam + float((k + 1) >> 1) * 0.42 * (1.0 if k % 2 == 0 else -1.0)
			var o: = Vector3(sin(bb), 0.0, cos(bb))
			for dist: float in [3.6, 4.4, 5.2]:
				var q: = position + o * dist
				if _ground_free(q, 0.8) and _dry(q, 0.5)\
				and not _hits([_v2(q), _v2(q), 0.7], taken):
					out = o
					at = q
					found = true
					break
			if found:
				break
	var sign: = Node3D.new()
	sign.name = "sign"
	add_child(sign)
	_sign = sign
	sign.global_position = at
	sign.rotation.y = atan2(out.x, out.z)
	for sx: float in [-0.36, 0.36]:
		var post: = MeshInstance3D.new()
		var pm: = BoxMesh.new()
		pm.size = Vector3(0.08, 1.25, 0.08)
		post.mesh = pm
		post.position = Vector3(sx, 0.62, 0.0)
		post.material_override = StructureMat.mat("beam")
		sign.add_child(post)
	var board: = Node3D.new()
	board.position = Vector3(0.0, 1.0, 0.02)
	board.rotation.x = deg_to_rad(-24.0)
	sign.add_child(board)
	var plank: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(0.96, 0.62, 0.05)
	plank.mesh = bm
	plank.material_override = StructureMat.mat("plank")
	board.add_child(plank)
	var paint: = Label3D.new()
	paint.text = letter
	var font: = SystemFont.new()
	font.font_names = PackedStringArray(["DIN Condensed", "Oswald", "Arial Narrow", 
		"Helvetica Neue", "Arial"])
	font.font_weight = 800
	paint.font = font
	paint.font_size = 220
	paint.pixel_size = 0.0024
	paint.modulate = Color(0.93, 0.9, 0.8, 0.94)
	paint.outline_size = 0
	paint.shaded = true
	paint.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	paint.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	paint.position = Vector3(0.0, 0.0, 0.03)
	board.add_child(paint)





func _scar_ground(keep: = 0.0) -> void :
	if game == null or game.get("arena") == null or game.arena.craters == null:
		return
	if bool(game.get("_no_craters")):
		return


	var n: = 3 + _rng.randi() % 2
	var ang0: = _rng.randf() * TAU
	var lo: = maxf(WALL_R + 9.0, keep + 5.0)
	for i in n:
		var ang: = ang0 + TAU * float(i) / float(n) + _rng.randf_range(-0.5, 0.5)
		var d: = _rng.randf_range(lo, lo + 10.0)
		var at: = position + Vector3(sin(ang), 0.0, cos(ang)) * d
		game.arena.craters.stamp(at, _rng.randf_range(3.2, 4.6), 1.0)






func _redraw() -> void :
	var lists: Array = [[], [], []]
	var all: Array = []
	for r in runs:
		_run_bags(r, all)
		all.append_array(r.spill)
	all.append_array(_dress_bags)

	if FlagCover.on:
		FlagCover.draw(self, all, _reach + 6.0)
		return
	for e in all:
		var burst: bool = e[1]
		lists[2 if burst else int(e[2])].append(e[0])
	var meshes: = [SandbagMesh.get_mesh(0), SandbagMesh.get_mesh(1), 
		SandbagMesh.get_mesh(2, true)]
	var mats: = [StructureMat.mat("sandbag"), StructureMat.mat("sandbag_2"), 
		StructureMat.mat("sandbag")]
	for i in 3:
		if _bags.size() <= i:
			var mmi: = MultiMeshInstance3D.new()
			mmi.name = "bags%d" % i
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			add_child(mmi)
			_bags.append(mmi)
		var list: Array = lists[i]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[i]
		mm.instance_count = list.size()
		var inv: = global_transform.affine_inverse()
		for j in list.size():
			mm.set_instance_transform(j, inv * (list[j] as Transform3D))



		mm.custom_aabb = AABB(Vector3( - WALL_R - 5.0, -0.5, - WALL_R - 5.0), 
			Vector3((WALL_R + 5.0) * 2.0, 3.0, (WALL_R + 5.0) * 2.0))
		_bags[i].multimesh = mm
		_bags[i].material_override = mats[i]









func blast(at: Vector3, radius: float, power: float, ramming: bool, out: Array) -> void :
	if radius <= 0.0 or game == null:
		return
	var reach: = radius * (1.0 if ramming else REACH_K)


	if at.y < -0.8 or at.y > reach + 1.2:
		return
	var flat: = Vector2(at.x - position.x, at.z - position.z)
	if flat.length() > _reach + THICK + reach + 2.0:
		return
	var any: = false
	var hit_rng: = RandomNumberGenerator.new()
	hit_rng.seed = hash(Vector3i(roundi(at.x * 10.0), roundi(at.y * 10.0), 
		roundi(at.z * 10.0)))
	for r in runs:
		if r.courses <= 0:
			continue
		var d: = maxf(_run_gap(r, at) - THICK * 0.5, 0.0)

		var over: = maxf(at.y - r.height(), 0.0)
		d = sqrt(d * d + over * over)
		if d > reach:
			continue
		var stand: = r.courses
		if ramming:
			stand = 0
		else:
			var f: = 1.0 - d / reach
			r.hp -= power * BLAST_K * f * sqrt(f)
			stand = clampi(int(ceil(r.hp - 0.001)), 0, r.built)
		if stand >= r.courses:
			continue
		any = true
		if r.courses >= COVER_MIN and stand < COVER_MIN:
			breached += 1
		_knock(r, stand, at, ramming, hit_rng)
		if r.box >= 0:
			var gone: Rect2 = game.arena.remove_box(r.box)
			out.append({"box": r.box, "rect": gone})
			r.box = -1
		if r.courses >= COVER_MIN:
			r.box = _register_run(r)
			if r.box >= 0:
				out.append({"box": r.box, "rect": _run_rect(r)})
	for c in crates:
		if c.smashed:
			continue
		var dc: = Vector2(at.x - c.at.x, at.z - c.at.z).length()


		var fell: = c.on >= 0 and (crates[c.on] as Crate).smashed
		if dc > reach * (1.0 if ramming else 0.8) and not fell:
			continue
		any = true
		_smash(c, at, hit_rng)
		if c.box >= 0:
			var gone2: Rect2 = game.arena.remove_box(c.box)
			out.append({"box": c.box, "rect": gone2})
			c.box = -1


	if _sign != null and not _sign_down:
		var ds: = Vector2(at.x - _sign.global_position.x, at.z - _sign.global_position.z)
		if ds.length() < reach * 0.85:
			_sign_down = true
			any = true
			var away: = Vector3( - ds.x, 0.0, - ds.y).normalized() if ds.length() > 0.01\
			else Vector3.RIGHT




			var taken: = _taken(_sign)
			var was_at: = _sign.global_position
			var was_rot: = _sign.rotation
			_sign.global_position += away * hit_rng.randf_range(0.3, 0.9) + Vector3.UP * 0.05
			var tip: = signf(away.dot(_sign.global_transform.basis.z) + 0.001)
			_sign.rotation = Vector3(-1.35 * tip, _sign.rotation.y
				+ hit_rng.randf_range(-0.4, 0.4), hit_rng.randf_range(-0.2, 0.2))
			if _hits(_sign_cap(), taken):
				_sign.global_position = was_at
				_sign.rotation = Vector3(-0.3 * tip, was_rot.y, was_rot.z)
	for can in _cans:
		if not can.visible:
			continue
		var dcn: = Vector2(at.x - can.global_position.x, at.z - can.global_position.z).length()
		if dcn < reach * 0.9:
			any = true
			if dcn < reach * 0.45:
				can.visible = false
			else:
				var away2: = Vector3(can.global_position.x - at.x, 0.0, 
					can.global_position.z - at.z).normalized()
				var from: = Vector3(can.global_position.x, 0.0, can.global_position.z)
				var taken2: = _near(_taken(can), from, 3.5)
				var landed: = false
				for attempt in PLACE_TRIES:




					var to: = from + away2 * hit_rng.randf_range(0.8, 2.2)\
					+ Vector3(hit_rng.randf_range(-0.4, 0.4), 0.0, 
						hit_rng.randf_range(-0.4, 0.4))
					if _hits([_v2(to), _v2(to), CAN_R], taken2):
						continue
					can.global_position = Vector3(to.x, CAN.z * 0.5 + 0.002, to.z)
					can.rotation = Vector3(PI * 0.5, hit_rng.randf() * TAU, 0.0)
					landed = true
					break
				if not landed:
					can.visible = false
	if any:
		hits += 1
		_redraw()





func _knock(r: Run, stand: int, at: Vector3, ramming: bool, rng: RandomNumberGenerator) -> void :
	var before: Array = []
	_run_bags(r, before)
	var was: = r.courses
	r.courses = stand
	r.hp = minf(r.hp, float(stand))
	var after: Array = []
	_run_bags(r, after)
	var lost: = before.size() - after.size()
	if lost <= 0:
		return
	var away: = Vector3(r.mid().x - at.x, 0.0, r.mid().z - at.z)
	if away.length_squared() < 0.01:
		away = r.out
	away = away.normalized()
	var d: = r.b - r.a
	d.y = 0.0
	var length: = maxf(d.length(), 0.01)
	var along: = d / length
	var keep: = SPILL_KEEP if not ramming else 0.8


	if Game.in_nuke_ring and not ramming:
		keep *= NUKE_KEEP




	var taken: = _near(_taken(), r.mid(), length * 0.5 + 3.0)
	for i in lost:
		if rng.randf() > keep:
			continue
		var burst: = ramming or rng.randf() < SPILL_BURST
		var mat: = rng.randi() % 2
		for attempt in PLACE_TRIES:
			var s: = rng.randf_range(0.1, length - 0.1)
			var fly: = rng.randf_range(0.35, 1.8) * (0.35 if ramming else 1.0)
			var p: = r.a + along * s + away * (THICK * 0.5 + fly)\
			+ Vector3(rng.randf_range(-0.2, 0.2), 0.0, rng.randf_range(-0.2, 0.2))
			var yaw: = rng.randf() * TAU
			var tilt: = rng.randf_range(-0.08, 0.08) if not burst\
			else rng.randf_range(-0.04, 0.04)
			var sc: = Vector3.ONE * rng.randf_range(0.95, 1.05)


			var half: = SandbagMesh.SIZE * 0.5 * sc.x
			var under: = half.y * (0.46 if burst else 1.0) * 0.5
			var reach_x: = half.x * (1.08 if burst else 1.0)
			p.y = under + reach_x * absf(sin(tilt)) - 0.006
			var xf: = _bag_xf(p, yaw, tilt, sc)
			var cap: = _bag_cap(xf, burst)
			if _hits(cap, taken):
				continue
			taken.append(cap)
			r.spill.append([xf, burst, mat])
			break

	if game.has_method("spawn_dust") and was - stand >= 2:
		game.spawn_dust(r.mid() + Vector3.UP * 0.4, away + Vector3.UP * 0.6, 5, 1.0)


func _smash(c: Crate, at: Vector3, rng: RandomNumberGenerator) -> void :
	c.smashed = true
	if c.node == null or not is_instance_valid(c.node):
		return

	var away: = Vector3(c.at.x - at.x, 0.0, c.at.z - at.z)
	if away.length_squared() < 0.01:
		away = Vector3.RIGHT
	away = away.normalized()
	var sc: = Vector3(1.0, 0.45, 0.85)
	var taken: = _near(_taken(c), c.at, 3.0)
	var side: = Vector3(away.z, 0.0, - away.x)
	for attempt in PLACE_TRIES:
		var rot: = Vector3(rng.randf_range(-0.16, 0.16), rng.randf() * TAU, 
			rng.randf_range(-0.26, 0.26))



		var b: = Basis.from_euler(rot)
		var h: = Vector3(c.size.x * 0.5 * sc.x, (c.size.y * 0.5 + 0.006) * sc.y, 
			(c.size.z * 0.5 + 0.006) * sc.z)
		var low: = absf(b.x.y) * h.x + absf(b.y.y) * h.y + absf(b.z.y) * h.z
		var at2: = Vector3(c.at.x, 0.0, c.at.z) + away * rng.randf_range(0.2, 0.9)\
		+ side * rng.randf_range(-0.5, 0.5) * float(attempt > 0) + Vector3.UP * (low - 0.01)
		var xf: = Transform3D(b * Basis.from_scale(sc), at2)
		if _hits(_box_cap(xf, c.size), taken):
			continue
		c.node.global_position = at2
		c.node.rotation = rot
		c.node.scale = sc
		for ch in c.node.get_children():
			if ch is MeshInstance3D and (ch as MeshInstance3D).position.y > 0.1:
				ch.visible = false
		return

	c.node.visible = false









func _taken(skip: Object = null) -> Array:
	var out: Array = []
	for r in runs:
		if r.courses > 0:

			out.append([_v2(r.a), _v2(r.b), THICK * 0.5 + 0.03])
		for e in r.spill:
			out.append(_bag_cap(e[0], e[1]))
	for e in _dress_bags:
		out.append(_bag_cap(e[0], e[1]))
	if flag != null:
		out.append([_v2(position), _v2(position), TownFlag.PLINTH * 0.71])
	for c in crates:
		if c == skip or c.node == null or not is_instance_valid(c.node)\
		or not c.node.visible:
			continue
		out.append(_box_cap(c.node.global_transform, c.size))
	for can in _cans:
		if can != skip and can.visible:
			out.append([_v2(can.global_position), _v2(can.global_position), CAN_R])
	if _sign != null and _sign != skip:
		out.append(_sign_cap())
	return out




static func _near(list: Array, at: Vector3, r: float) -> Array:
	var out: Array = []
	var o: = _v2(at)
	for q: Array in list:
		if q.size() == 4:
			if o.distance_to(q[0]) < r + float(q[2]) + float(q[3]):
				out.append(q)
		elif _seg_gap(o, o, q[0], q[1]) < r + float(q[2]):
			out.append(q)
	return out





static func _bag_cap(xf: Transform3D, burst: bool) -> Array:
	var hx: = (SandbagMesh.SIZE.x * 0.5 * (1.08 if burst else 1.0) + 0.02) * xf.basis.x.length()
	var hz: = (SandbagMesh.SIZE.z * 0.5 * (1.22 if burst else 1.0) * 1.05 + 0.02)\
	* xf.basis.z.length()
	var ax: = Vector2(xf.basis.x.x, xf.basis.x.z)
	ax = ax.normalized() if ax.length_squared() > 1e-08 else Vector2.RIGHT
	return [_v2(xf.origin), ax, hx, hz]





static func _box_cap(xf: Transform3D, size: Vector3) -> Array:
	var ax: = Vector2(xf.basis.x.x, xf.basis.x.z)
	ax = ax.normalized() if ax.length_squared() > 1e-08 else Vector2.RIGHT
	var az: = Vector2( - ax.y, ax.x)





	var h: = Vector3(size.x * 0.5 + LID_PROUD, size.y * 0.5, size.z * 0.5 + LID_PROUD)
	var hx: = 0.0
	var hz: = 0.0
	for i in 3:
		var e: Vector3 = xf.basis[i] * h[i]
		hx += absf(Vector2(e.x, e.z).dot(ax))
		hz += absf(Vector2(e.x, e.z).dot(az))
	return [_v2(xf.origin), ax, hx, hz]



func _sign_cap() -> Array:
	var o: = _v2(_sign.global_position)
	if not _sign_down:
		return [o, o, 0.55]
	var up: = _sign.global_transform.basis.y
	var tip: = o + Vector2(up.x, up.z) * 1.25
	return [o, tip, 0.45]



static func _hits(shape: Array, list: Array) -> bool:
	for q: Array in list:
		if _clear(shape, q) < - PRESS:
			return true
	return false




static func _clear(s1: Array, s2: Array) -> float:
	var r1: = s1.size() == 4
	var r2: = s2.size() == 4
	if not r1 and not r2:
		return _seg_gap(s1[0], s1[1], s2[0], s2[1]) - float(s1[2]) - float(s2[2])


	if r1 and r2:
		var far: = (s1[0] as Vector2).distance_to(s2[0])\
		- Vector2(s1[2], s1[3]).length() - Vector2(s2[2], s2[3]).length()
		return far if far > 0.0 else _rect_gap(s1, s2)
	var cap: Array = s2 if r1 else s1
	var rect: Array = s1 if r1 else s2
	var far2: = _seg_gap(cap[0], cap[1], rect[0], rect[0]) - float(cap[2])\
	- Vector2(rect[2], rect[3]).length()
	return far2 if far2 > 0.0 else _seg_rect_gap(cap[0], cap[1], rect) - float(cap[2])



static func _corners(r: Array) -> Array[Vector2]:
	var c: Vector2 = r[0]
	var u: Vector2 = r[1]
	var v: = Vector2( - u.y, u.x)
	var hx: float = r[2]
	var hz: float = r[3]
	return [c + u * hx + v * hz, c - u * hx + v * hz, c - u * hx - v * hz, c + u * hx - v * hz]



static func _in_rect(p: Vector2, r: Array) -> bool:
	var d: Vector2 = p - (r[0] as Vector2)
	var u: Vector2 = r[1]
	return absf(d.dot(u)) <= float(r[2]) and absf(d.dot(Vector2( - u.y, u.x))) <= float(r[3])



static func _seg_rect_gap(a: Vector2, b: Vector2, r: Array) -> float:
	if _in_rect(a, r) or _in_rect(b, r):
		return 0.0
	var k: = _corners(r)
	var best: = INF
	for i in 4:
		best = minf(best, _seg_gap(a, b, k[i], k[(i + 1) % 4]))
	return best




static func _rect_gap(r1: Array, r2: Array) -> float:
	var k1: = _corners(r1)
	var k2: = _corners(r2)
	for p in k1:
		if _in_rect(p, r2):
			return -1.0
	for p in k2:
		if _in_rect(p, r1):
			return -1.0
	var best: = INF
	for i in 4:
		for j in 4:
			best = minf(best, _seg_gap(k1[i], k1[(i + 1) % 4], k2[j], k2[(j + 1) % 4]))

	return best if best > 1e-05 else -1.0



static func _seg_gap(p1: Vector2, q1: Vector2, p2: Vector2, q2: Vector2) -> float:
	var d1: = q1 - p1
	var d2: = q2 - p2
	var r: = p1 - p2
	var a: = d1.dot(d1)
	var e: = d2.dot(d2)
	var f: = d2.dot(r)
	var s: = 0.0
	var t: = 0.0
	if a <= 1e-09 and e <= 1e-09:
		return p1.distance_to(p2)
	if a <= 1e-09:
		t = clampf(f / e, 0.0, 1.0)
	else:
		var c: = d1.dot(r)
		if e <= 1e-09:
			s = clampf( - c / a, 0.0, 1.0)
		else:
			var b: = d1.dot(d2)
			var den: = a * e - b * b
			s = clampf((b * f - c * e) / den, 0.0, 1.0) if den > 1e-09 else 0.0
			t = (b * s + f) / e
			if t < 0.0:
				t = 0.0
				s = clampf( - c / a, 0.0, 1.0)
			elif t > 1.0:
				t = 1.0
				s = clampf((b - c) / a, 0.0, 1.0)
	return (p1 + d1 * s).distance_to(p2 + d2 * t)


static func _v2(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)



func _run_gap(r: Run, at: Vector3) -> float:
	var p: = Vector2(at.x, at.z)
	var a: = Vector2(r.a.x, r.a.z)
	var b: = Vector2(r.b.x, r.b.z)
	var ab: = b - a
	var t: = clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _run_rect(r: Run) -> Rect2:
	var lo: = Vector2(minf(r.a.x, r.b.x), minf(r.a.z, r.b.z))
	var hi: = Vector2(maxf(r.a.x, r.b.x), maxf(r.a.z, r.b.z))
	return Rect2(lo, hi - lo).grow(THICK * 0.5 + 0.1)




func integrity() -> float:
	if bare:

		if crates.is_empty():
			return 1.0
		var up: = 0
		for c in crates:
			up += int( not c.smashed)
		return float(up) / float(crates.size())
	if runs.is_empty():
		return 0.0
	var n: = 0
	var of: = 0
	for r in runs:
		n += r.courses
		of += r.built
	return float(n) / float(maxi(of, 1))



func box_ids() -> PackedInt32Array:
	var ids: = PackedInt32Array()
	for r in runs:
		if r.box >= 0:
			ids.append(r.box)
	for c in crates:
		if c.box >= 0:
			ids.append(c.box)
	return ids
