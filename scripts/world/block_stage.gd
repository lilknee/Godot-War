class_name BlockStage
extends RefCounted











































static var blocks: Array = []

const ROOF_FIGHT: = preload("res://scripts/world/roof_fight_stage.gd")


static func run(game: Node, mode: String) -> void :
	blocks.clear()
	var arena: Arena = game.arena
	if arena == null:
		push_warning("[blocktest] no arena")
		return
	var here: Vector3 = arena.spawns[0] if not arena.spawns.is_empty() else Vector3.ZERO
	for s in game.soldiers:
		if s.team == 0 and not s.dead:
			here = s.global_position
			break
	for want: Array in [[3, 5, 1501], [2, 9, 1502]]:
		var site: = _site(arena, here, PanelLayout.length_of(want[0]))
		if site.size.x <= 0.0:
			push_warning("[blocktest] no clear ground near %v for a block of %d sections" % [here, want[0]])
			continue
		_clear(arena, site.grow(2.0))
		var blk: PanelBlock = await arena.raise_block(site, want[1], want[2], true)
		blocks.append(blk)
		print("[blocktest] %s at %v" % [blk.summary(), blk.building.centre.round()])
	if blocks.is_empty():
		return

	await BlockGround.lay_all(arena)
	await game.rebuild_terrain()
	var first: PanelBlock = blocks[0]
	game.look_at_ground(first.building.centre)
	match mode:
		"climb":
			_climb(game, first)
		"hall":
			_hall(game, first)
		"cqb":
			_cqb(game, first)
		"garrison":
			_garrison(game, first)
		"rooffight":
			var rf: Node = ROOF_FIGHT.new()
			rf.blk = first
			rf.game = game
			game.add_child(rf)
		"roof":
			var rs: = RoofStage.new()
			rs.blk = first
			rs.game = game
			game.add_child(rs)
		"rope":
			var tall: PanelBlock = blocks[blocks.size() - 1]
			var ps: = RopeStage.new()
			ps.blk = tall
			ps.game = game
			for a in UserArgs.args:
				if String(a).begins_with("--ropewatch="):
					ps.watch_s = float(String(a).get_slice("=", 1))
			game.add_child(ps)
			game.look_at_ground(tall.building.centre)
		"fall", "whole", "top":
			var sh: = Shelling.new()
			sh.blk = first
			sh.game = game
			sh.mode = mode
			game.add_child(sh)
		"hits", "roofhits", "wallhits":
			var hs: = HitStage.new()
			hs.blk = first
			hs.game = game
			hs.mode = mode
			game.add_child(hs)



static func _site(arena: Arena, here: Vector3, length: float) -> Rect2:
	for ring in [24.0, 34.0, 46.0, 60.0, 76.0, 94.0, 116.0]:
		for step in 16:
			var ang: = float(step) * TAU / 16.0
			var c: = Vector2(here.x + cos(ang) * ring, here.z + sin(ang) * ring)
			var r: = Rect2(c.x - length * 0.5, c.y - 6.0, length, 12.0)
			if absf(c.x) + length * 0.5 > arena.half - 10.0 or absf(c.y) + 12.0 > arena.half - 10.0:
				continue
			var taken: = false
			for b in blocks:
				if (b.layout.rect as Rect2).grow(14.0).intersects(r):
					taken = true
			if taken or not arena.ground_free(r, 9.0, true):
				continue
			return r
	return Rect2()






static func _clear(arena: Arena, r: Rect2) -> void :
	for i in arena.boxes.size():
		var b: Dictionary = arena.boxes[i]
		if b.dead or b.get("fixed", false):
			continue
		var c: Vector3 = b.center
		if r.has_point(Vector2(c.x, c.z)):
			arena.remove_box(i)
	var inside: = func(p: Vector3) -> bool: return r.has_point(Vector2(p.x, p.z))
	if arena.growth != null:
		arena.growth.cull_within(r, inside)
	if arena.skin != null:
		arena.skin.cull_shrubs_within(r, inside)
		arena.skin.cull_shrubs_flush()


static func _men(game: Node, team: int, near: Vector3, n: int) -> Array:
	var out: Array = []
	for s in game.soldiers:
		if s.team == team and not s.dead and not s.downed and s.brain != null:
			out.append(s)
	out.sort_custom( func(a, b) -> bool:
		return a.global_position.distance_squared_to(near) < b.global_position.distance_squared_to(near))
	return out.slice(0, n)


static func _climb(game: Node, blk: PanelBlock) -> void :
	var men: = _men(game, 0, blk.building.centre, 6)
	var k: = mini(3, blk.storeys - 1)
	var slots: Array = []
	for cp: CoverPoint in blk.slots:
		if blk.layout.storey_of_y(cp.position.y) == k and cp.kind == CoverPoint.Kind.LOW:
			slots.append(cp)
	for i in men.size():
		var cp: CoverPoint = slots[i % slots.size()] if not slots.is_empty() else null
		var to: Vector3 = cp.position if cp != null else blk.layout.hall_point(0, k)
		men[i].brain.take_order(to, cp, 2.0, true)
	BlockView.look(blk, k)
	print("[blocktest] climb: %d men to storey %d" % [men.size(), k + 1])


static func _hall(game: Node, blk: PanelBlock) -> void :
	var L: = blk.layout
	var k: = 1
	var theirs: = _men(game, 1, blk.building.centre, 5)
	var ours: = _men(game, 0, blk.building.centre, 5)
	var far_end: = L.to_world(L.length - 2.0, (PanelLayout.YARD_V + PanelLayout.HALL_V) * 0.5, L.floor_y(k))
	var near_end: = L.to_world(2.0, (PanelLayout.YARD_V + PanelLayout.HALL_V) * 0.5, L.floor_y(k))



	var sq_theirs: = _own_section(game, 1, far_end)
	var sq_ours: = _own_section(game, 0, near_end)
	for m in theirs:
		game.transfer_man(m.brain, sq_theirs)
	for m in ours:
		game.transfer_man(m.brain, sq_ours)


	var jambs: Array = []
	for cp: CoverPoint in blk.slots:
		if cp.kind == CoverPoint.Kind.HIGH and L.storey_of_y(cp.position.y) == k\
		and L.to_local(cp.position).x > L.length * 0.6:
			jambs.append(cp)
	for i in theirs.size():
		var p: = far_end - L.u_dir() * float(i) * 1.6 + L.v_dir() * (0.5 if i % 2 == 0 else -0.5)
		var cp: CoverPoint = jambs[i] if i < jambs.size() else null
		if cp != null:
			p = cp.position
		theirs[i].global_position = p + Vector3(0, 0.1, 0)
		theirs[i].brain.hold_building(blk.building, p, cp, true)
	for i in ours.size():
		ours[i].brain.take_order(near_end + L.u_dir() * float(i) * 1.6, null, 2.0, true)
	BlockView.look(blk, k)
	print("[blocktest] hall: %d of theirs at the far end of storey %d's hall, %d of ours sent to the near end" % [
		theirs.size(), k + 1, ours.size()])
	var watch: = Watch.new()
	watch.blk = blk
	watch.men = ours + theirs
	game.add_child(watch)








static func _cqb(game: Node, blk: PanelBlock) -> void :
	var L: = blk.layout
	var b = blk.building
	var door = null
	for o in b.doors:
		door = o
		break
	if door == null:
		print("[blocktest] cqb: the block has no lobby door")
		return
	var dp: Vector3 = door.stack_point()
	var n: Vector3 = (dp - door.inside_point())
	n.y = 0.0
	n = n.normalized()
	var street: Vector3 = dp + n * 13.0
	var ours: = _men(game, 0, street, 8)
	var theirs: = _men(game, 1, b.centre, 8)
	var sq_ours: = _own_section(game, 0, street)
	var sq_theirs: = _own_section(game, 1, b.centre)
	for m in ours:
		game.transfer_man(m.brain, sq_ours)
	for m in theirs:
		game.transfer_man(m.brain, sq_theirs)
	var side: = n.cross(Vector3.UP)
	for i in ours.size():
		ours[i].global_position = street + side * (float(i) - 3.5) * 1.5 + Vector3(0, 0.1, 0)
		ours[i].reset_physics_interpolation()

	var jambs: Array = []
	for cp: CoverPoint in blk.slots:
		if cp.kind == CoverPoint.Kind.HIGH and L.storey_of_y(cp.position.y) == 1:
			jambs.append(cp)
	for i in theirs.size():
		var m: Soldier = theirs[i]



		if i < 4:
			var p: Vector3 = L.hall_point(0, 0) + L.u_dir() * (float(i) - 1.5) * 1.4
			m.global_position = p + Vector3(0, 0.1, 0)
			m.reset_physics_interpolation()
			m.brain.take_order(p, null)
		else:
			var cp: CoverPoint = jambs[(i - 4) % jambs.size()] if not jambs.is_empty() else null
			var p: Vector3 = cp.position if cp != null else L.hall_point(0, 1)
			m.global_position = p + Vector3(0, 0.1, 0)
			m.reset_physics_interpolation()
			m.brain.hold_building(b, p, cp)




	sq_theirs.cmd = Squad.Cmd.HOLD
	sq_theirs.cmd_at = L.hall_point(0, 0)
	sq_theirs.objective = sq_theirs.cmd_at
	sq_theirs.set_physics_process(false)
	sq_theirs.set_process(false)
	sq_ours.cmd = Squad.Cmd.ASSAULT
	sq_ours.cmd_at = door.inside_point()
	sq_ours.objective = sq_ours.cmd_at
	sq_ours.breach = Squad.Breach.NONE
	sq_ours.breach_at = dp
	sq_ours.breach_into = door.inside_point()
	print("[blocktest] cqb: %d of ours in the street %d m off the lobby door, %d of theirs inside (4 in the ground hall, %d at the first storey's jambs)" % [
		ours.size(), 13, theirs.size(), theirs.size() - 4])
	var watch: = CqbWatch.new()
	watch.blk = blk
	watch.sq = sq_ours
	watch.ours = ours
	watch.theirs = theirs
	game.add_child(watch)




class CqbWatch extends Node:
	var blk: PanelBlock = null
	var sq: Squad = null
	var ours: Array = []
	var theirs: Array = []
	var _t: = 4.0
	var _n: = 0

	func _by_storey(men: Array) -> String:
		var d: = {}
		for m in men:
			if not is_instance_valid(m) or m.dead or m.downed:
				continue
			var k: int = blk.storey_of(m.global_position)
			var w: String = "out" if k < 0 else ("roof" if k >= blk.storeys else "s%d" % k)
			d[w] = int(d.get(w, 0)) + 1
		return str(d)

	func _rounds(men: Array) -> int:
		var r: = 0
		for m in men:
			if is_instance_valid(m):
				r += m._rounds_out
		return r

	func _process(delta: float) -> void :
		_t += delta
		if _t < 5.0:
			return
		_t = 0.0
		_n += 1
		if _n > 48 or sq == null or not is_instance_valid(sq):
			queue_free()
			return
		var stage: String = Squad.BREACH_NAME[sq.breach] if sq.cmd == Squad.Cmd.ASSAULT else Squad.CMD_NAME[sq.cmd]
		var step: String = sq.block_clear.describe() if sq.block_clear != null else "-"
		print("[cqb] t%3d  %s %s | ours %s theirs %s | rounds %d/%d | cut at %d" % [_n * 5, stage, step, 
			_by_storey(ours), _by_storey(theirs), _rounds(ours), _rounds(theirs), blk.focus])





static func _own_section(game: Node, team: int, at: Vector3) -> Squad:
	var sq: = Squad.new()
	sq.name = "BlockTest_%d" % team
	sq.team = team
	sq.game = game
	sq.player = true
	sq.set_meta(&"wreck_crew", true)
	game.add_child(sq)
	game.squads.append(sq)
	sq.objective = at
	return sq




class Shelling extends Node:
	var blk: PanelBlock = null
	var game: Node = null
	var mode: = "fall"
	var _t: = -1.5
	var _n: = 0
	var _targets: Array = []

	func _ready() -> void :
		var L: = blk.layout
		var secs: Array = [1 if L.sections.size() > 2 else 0]
		var k: = 0
		if mode == "whole":
			secs = range(L.sections.size())
		elif mode == "top":
			k = blk.storeys - 2
		for s in secs:
			for p: PanelPiece in blk.chunk_pieces(s, k):
				if p.bearing:
					_targets.append(p)
		_targets.shuffle()

	func _process(delta: float) -> void :
		_t += delta
		if _t < 0.55 or _targets.is_empty():
			return
		_t = 0.0
		var p: PanelPiece = _targets.pop_back()
		if not p.alive:
			return
		_n += 1
		var at: = p.aabb.get_center()
		var kind: = ExplosionFX.Kind.AIR_BOMB if mode == "top" else ExplosionFX.Kind.SHELL
		game.on_explosion(at, 1, Vector3.UP, 1.0, kind)
		if mode == "top":
			_targets.clear()
		var s: = p.section
		print("[blocktest] shell %d on section %d storey %d: its walls %.0f%%" % [_n, s, p.k + 1, 
			blk.damage.support(s, p.k) * 100.0])
		if blk.damage.failing.size() > 0 and mode == "fall":
			_targets.clear()










class HitStage extends Node:
	var blk: PanelBlock = null
	var game: Node = null
	var mode: = "hits"
	var _t: = 0.0
	var _shots: Array = []
	var _clock: = -1.0
	var _lost0: = 0

	func _ready() -> void :
		var L: = blk.layout

		var cam: = game.get_viewport().get_camera_3d()
		var fwd: = - cam.global_transform.basis.z if cam != null else Vector3(-1, 0, -1).normalized()
		var side: = 1.0 if L.v_dir().dot(fwd) < 0.0 else -1.0
		var face_v: = PanelLayout.DEPTH if side > 0.0 else 0.0
		var out: = L.v_dir() * side
		var secs: = L.sections.size()
		var wall: = func(s: int, k: int, along: float) -> Vector3:
			var sec: = L.sections[mini(s, secs - 1)]
			return L.to_world(lerpf(sec.u0, sec.u1, along), face_v, L.floor_y(k) + 1.5)
		var roof: = func(s: int, along: float, across: float) -> Vector3:
			var sec: = L.sections[mini(s, secs - 1)]
			return L.to_world(lerpf(sec.u0, sec.u1, along), PanelLayout.DEPTH * across, L.roof_y())
		var walls: = [
			[2.0, "rpg", wall.call(0, 2, 0.32)], 
			[5.5, "tank", wall.call(1, 1, 0.71)], 
			[9.0, "grad", wall.call(2, 3, 0.45)], 
		]
		var roofs: = [
			[12.5, "mortar", roof.call(2, 0.3, 0.62)], 
			[16.0, "2s35", roof.call(1, 0.55, 0.4)], 
			[20.0, "mortar", roof.call(0, 0.7, 0.75)], 
		]


		var one: = ""
		var where: = Vector3.INF
		for a in UserArgs.args:
			if String(a).begins_with("--blockhit="):
				one = String(a).get_slice("=", 1)
		if one.contains("@"):
			var nums: = one.get_slice("@", 1).split(",")
			one = one.get_slice("@", 0)
			if nums.size() >= 3:
				where = wall.call(int(nums[0]), int(nums[1]), float(nums[2]))
		if one != "":
			var aim: Vector3 = where
			if aim == Vector3.INF:
				aim = roof.call(1, 0.55, 0.45) if one in ["mortar", "2s35", "airbomb"]\
				else wall.call(1, 2, 0.5)
			_shots = [[1.0, one, aim]]
			_frame(aim)
		elif mode == "roofhits":
			for r in roofs:
				r[0] = float(r[0]) - 10.5
			_shots = roofs
		elif mode == "wallhits":
			_shots = walls
		else:
			_shots = walls + roofs
		for sh in _shots:
			sh.append(out)
		_lost0 = blk.damage.pieces_lost
		print("[blocktest] hits: %d rounds at %s, its %s facade toward the camera" % [
			_shots.size(), L.summary(), "street" if side > 0.0 else "yard"])


	func _frame(p: Vector3) -> void :
		var cam: = game.get_viewport().get_camera_3d()
		if cam == null:
			game.look_at_ground(p)
			return
		var fwd: = - cam.global_transform.basis.z
		var g: = p + fwd * (p.y / maxf( - fwd.y, 0.2))
		game.look_at_ground(g)

	func _process(delta: float) -> void :
		if _clock < 0.0:
			_clock = SimClock.ms() * 0.001
		_clock += delta
		RenderingServer.global_shader_parameter_set(&"veh_clock", _clock)
		TreeBlast.clock_pin = _clock
		_t += delta
		while not _shots.is_empty() and _t >= float(_shots[0][0]):
			var sh: Array = _shots.pop_front()
			_fire(String(sh[1]), sh[2], sh[3])

	func _fire(what: String, at: Vector3, out: Vector3) -> void :
		var round_: Node3D = null
		match what:
			"rpg":
				var r: = Rocket.new()
				game.add_child(r)
				var from: = at + out * 70.0 + Vector3(0, 0.6, 0)
				r.launch(game, null, 1, from, (at - from).normalized())
				round_ = r
			"tank":
				var s: = Shell.new()
				game.add_child(s)
				var from: = at + out * 90.0 + out.cross(Vector3.UP) * 14.0 + Vector3(0, 1.0, 0)
				s.launch(game, null, 1, from, (at - from).normalized())
				round_ = s
			"grad":
				var g: = GradRocket.new()
				game.add_child(g)
				var from: = at + out * 160.0 + Vector3.UP * 2.0
				g.launch(game, null, 1, from, GradRocket.solve(from, at, deg_to_rad(22.0)))
				round_ = g
			"mortar":
				var b: = MortarBomb.new()
				game.add_child(b)
				var from: = at + out * 110.0 + Vector3.UP
				b.launch(game, null, 1, from, MortarBomb.solve(from, at))
				round_ = b
			"2s35":
				var h: = HeavyArtilleryShell.new()
				game.add_child(h)
				var from: = at + out * 140.0 + Vector3.UP * 2.0
				h.launch(game, null, 1, from, GradRocket.solve(from, at, deg_to_rad(68.0)))
				round_ = h
			"airbomb":
				var a: = AirBomb.new()
				game.add_child(a)
				a.launch(game, null, 1, at + Vector3.UP * 60.0 + out * 8.0, Vector3(0, -30.0, 0) - out * 4.0)
				round_ = a
		if round_ == null:
			return
		print("[blocktest] hits: %s fired at (%.1f, %.1f, %.1f)" % [what, at.x, at.y, at.z])
		if round_.has_signal(&"detonated"):
			round_.detonated.connect( func(where: Vector3, n: Vector3) -> void :
				call_deferred(&"_told", what, at, where, n))

	func _told(what: String, aimed: Vector3, where: Vector3, n: Vector3) -> void :
		print("[blocktest] hits: %s went off at (%.1f, %.1f, %.1f), %.1f m off the aim, normal (%.2f, %.2f, %.2f); the block has lost %d pieces, %d storeys failing" % [
			what, where.x, where.y, where.z, where.distance_to(aimed), n.x, n.y, n.z, 
			blk.damage.pieces_lost - _lost0, blk.damage.failing.size()])




class Watch extends Node:
	var blk: PanelBlock = null
	var men: Array = []
	var _t: = 0.0
	var _n: = 0

	func _process(delta: float) -> void :
		_t += delta
		if _t < 4.0:
			return
		_t = 0.0
		_n += 1
		if _n > 30:
			queue_free()
			return
		var line: = PackedStringArray()
		for m in men:
			if not is_instance_valid(m):
				continue
			var q: = blk.layout.to_local(m.global_position)
			var k: = blk.layout.storey_of_y(m.global_position.y)
			var tgt: bool = m.brain != null and m.brain.get("_target") != null
			line.append("%s%d k%d u%.0f %s%d%s" % ["B" if m.team == 0 else "R", m.get_instance_id() % 100, 
				k + 1, q.x, "dead" if m.dead else ("down" if m.downed else "hp%d" % int(m.hp)), 
				int(m.ammo), " T" if tgt else ""])
		print("[blockhall] t%d  %s" % [_n * 4, "  ".join(line)])


static func _garrison(game: Node, blk: PanelBlock) -> void :
	var men: = _men(game, 0, blk.building.centre, 10)

	var brains: Array = []
	for s in men:
		brains.append(s.brain)
	var cl = game.command
	cl._block_look = blk.focus
	cl._block_click = blk.building.centre
	cl._garrison_block(blk.building, brains)
	var up: = 0
	for s in men:
		var cp = s.brain.cp
		if cp != null and blk.layout.storey_of_y(cp.position.y) >= blk.storeys:
			up += 1
	print("[blocktest] garrison: %d men, %d given a place on the roof" % [men.size(), up])









static func city_block(arena: Arena) -> PanelBlock:
	var best: PanelBlock = null
	var best_d: = INF
	for b in arena.blocks:
		if not is_instance_valid(b):
			continue
		var d: float = Vector2(b.building.centre.x, b.building.centre.z).length()\
		+ (0.0 if b.layout.sections.size() == 3 else 4000.0) + (0.0 if b.storeys == 5 else 400.0)
		if d < best_d:
			best_d = d
			best = b
	return best





static func garrison_new(game: Node, blk: PanelBlock, team: int, n: int) -> Array:
	var men: Array = []
	var guard: = 0
	while men.size() < n and guard < 8:
		guard += 1
		var sq: Squad = game._spawn_squad(team, game.squads.size(), 
			blk.building.centre - blk.layout.v_dir() * 18.0, 
			[SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, 
				SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.RIFLEMAN, 
				SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN])
		if sq == null:
			break
		for br in sq.members:
			if is_instance_valid(br) and br.body != null and men.size() < n:
				men.append(br.body)
	var slots: = BlockView.garrison_slots(blk, men.size(), team, men)
	var held: Array = []
	for i in mini(men.size(), slots.size()):
		var cp: CoverPoint = slots[i]
		men[i].global_position = cp.position + Vector3(0, 0.1, 0)
		men[i].brain.hold_building(blk.building, cp.position, cp, true)
		held.append(men[i])
	return held







static func tos_on(game: Node, blk: PanelBlock, team: int, off: float) -> Vehicle:
	var L: = blk.layout
	var c: Vector3 = blk.building.centre
	off = clampf(off, TosLauncher.tos_min_range() + 8.0, TosLauncher.tos_max_range() - 8.0)
	var none: Array[Vector3] = []
	var spot: Vector3 = game._free_vehicle_spot(c + L.v_dir() * off, none)
	var v: Vehicle = game.spawn_rts_vehicle(team, spot, Vehicle.Kind.TOS)
	if v == null or not (v.launcher is TosLauncher):
		return null
	v.look_at(Vector3(c.x, v.global_position.y, c.z), Vector3.UP)
	v.cancel_orders()
	v.player = true
	v.hp = 100000.0
	var pts: Array = []
	for f in [0.2, 0.5, 0.8]:
		pts.append_array(TosLauncher.around(L.to_world(L.length * f, PanelLayout.DEPTH * 0.5, 0.0), 8, 
			4.0))
	return v if (v.launcher as TosLauncher).fire_plan(pts) else null





static func keep_loaded(v: Vehicle) -> bool:
	if v == null or not is_instance_valid(v) or v.dead:
		return false
	var l: = v.launcher as TosLauncher
	if l != null and l.rounds <= 0:
		v.cancel_orders()
		l.state = GradLauncher.State.IDLE
		l.rounds = TosLauncher.TOS_ROUNDS
		l._sync_noses()
	return true






class RoofStage extends Node:
	var blk: PanelBlock = null
	var game: Node = null
	var _t: = 0.0
	var _said: = -1
	var _men: Array = []
	var _at: = Vector3.INF

	func _process(delta: float) -> void :
		_t += delta
		var fv = game.get("floor_view")
		var cam: Camera3D = game.view_camera()
		if cam == null:
			return
		var L: = blk.layout
		if _at == Vector3.INF and _t > 1.0:
			var want: = L.to_world(L.length * 0.62, PanelLayout.HALL_V + 2.5, L.roof_y())
			var sp: = cam.unproject_position(want)
			_at = BlockView.roof_point(game, cam.project_ray_origin(sp), cam.project_ray_normal(sp))
			var brains: Array = []
			for m in BlockStage._men(game, 0, blk.building.centre, 8):
				brains.append(m.brain)
				_men.append(m)
			print("[blocktest] roof: the cursor at %v meets the roof at %v (garrison cue: %s)" % [
				sp.round(), _at, "none" if _at != Vector3.INF else "the block"])
			if _at != Vector3.INF:
				game.command._apply_plan(game.command._men_plan(_at, brains))
		if fv != null and _t > 2.0:
			var hits: Array = fv.get("_block_hits")
			var col: Dictionary = {}
			for bt: Dictionary in hits:
				if bt.block == blk:
					col = bt
			if _t < 3.0 or col.is_empty():
				fv.cursor_at = cam.unproject_position(blk.building.centre + Vector3(0, L.roof_y() * 0.5, 0))
			else:
				fv.cursor_at = (col.rects[0] as Rect2).get_center()
		var s: = int(_t)
		if s == _said:
			return
		_said = s
		var on_roof: = 0
		for m in _men:
			if is_instance_valid(m) and not m.dead and L.storey_of_y(m.global_position.y) == blk.storeys\
			and blk.storey_of(m.global_position) == blk.storeys:
				on_roof += 1
		var shown: = false
		if fv != null:
			for bt: Dictionary in fv.get("_block_hits"):
				shown = shown or bt.block == blk
		print("[blocktest] roof t%d: %d of %d on the roof, the tabs %s" % [s, on_roof, _men.size(), 
			"shown" if shown else "hidden"])
		if s > 90:
			queue_free()










class RopeStage extends Node:
	var blk: PanelBlock = null
	var game: Node = null
	var hind: Vehicle = null
	var _t: = 0.0
	var _said: = -1
	var _men: Array = []
	var _at: = Vector3.INF
	var _armed: = false
	var _given: = false


	var low_over: = INF
	var _done_t: = -1.0

	var _landed: = {}

	var _ropes_t: = -1.0


	var _post: = {}



	var watch_s: = 12.0

	func _process(delta: float) -> void :
		_t += delta
		var L: = blk.layout
		if hind == null and _t > 0.5:
			_spawn()
			return
		if hind == null or not is_instance_valid(hind):
			return
		var cmd = game.get("command")
		if not _armed and _t > 1.5 and cmd != null:
			cmd.selected_men.clear()
			cmd.selected_vehicles = [hind]
			cmd.squad_held = false
			_armed = cmd._drop_click(hind)
			print("[blocktest] rope: the right-click on %s arms the drop: %s" % [hind.name, _armed])
		if _armed and not _given and _t > 2.5:
			_given = true
			var want: = L.to_world(L.length * 0.5, PanelLayout.DEPTH * 0.5, L.roof_y())
			var cam: Camera3D = game.view_camera()
			if cam != null and not cam.is_position_behind(want):
				var sp: = cam.unproject_position(want)
				_at = BlockView.roof_point(game, cam.project_ray_origin(sp), cam.project_ray_normal(sp))
			if _at == Vector3.INF:
				_at = want
			var took: bool = cmd._commit_drop(_at)
			print("[blocktest] rope: the second click meets the roof at %v (roof %.1f m): taken=%s, sent to %v" % [
				_at, L.roof_y(), took, hind.heli.dest])
		var hp: Vector3 = hind.global_position
		var disc: float = hind.heli.rotor_r
		for m in _men:
			if not is_instance_valid(m):
				continue
			if m.carrier == null and _landed.has(m) and m.brain != null:
				var oa: Vector3 = m.brain.order_at
				if not _post.has(m):
					_post[m] = oa
				elif (_post[m] as Vector3) != Vector3.INF and (oa == Vector3.INF\
				or oa.distance_to(_post[m]) > 0.5):
					var sq = m.brain.squad
					print("[blocktest] rope: %s's place on the roof %v given up at %.1f s for %v (%s), direct %s; his section %s cmd %s at %v, objective %v, %d of its men alive" % [
						m.name, (_post[m] as Vector3).round(), _t, oa.round() if oa != Vector3.INF else oa, 
						"on the roof" if oa != Vector3.INF and absf(oa.y - L.roof_y()) < 0.4 else "off it", 
						m.brain.order_direct, sq.name if sq != null else "-", 
						Squad.Cmd.keys()[sq.cmd] if sq != null else "-", 
						(sq.cmd_at as Vector3).round() if sq != null and sq.cmd_at != Vector3.INF else Vector3.INF, 
						(sq.objective as Vector3).round() if sq != null and sq.objective != Vector3.INF else Vector3.INF, 
						sq.alive().size() if sq != null else 0])
					_post[m] = oa
			if m.carrier == null and not _landed.has(m):
				_landed[m] = m.global_position

				var off: = INF
				for d: Vector3 in hind.bay._rope_doors():
					var w: Vector3 = hind.global_transform * d
					off = minf(off, Vector2(w.x - m.global_position.x, w.z - m.global_position.z).length())
				print("[blocktest] rope: a man down at %.1f s, %.2f m from the line under his door, %.2f m from the parapet or a head-house" % [
					_t, off, _edge(m.global_position)])
		if _ropes_t < 0.0 and hind.bay.rope_active():
			_ropes_t = _t
			var sp: Vector3 = hind.heli.roof.hover if hind.heli.roof != null else _at
			print("[blocktest] rope: ropes out at %.1f s, %.1f m off the spot, %.1f m over the roof, heading %.0f deg (the block's long way %.0f)" % [
				_t, Vector2(hp.x - sp.x, hp.z - sp.z).length(), hp.y - L.roof_y(), 
				rad_to_deg(hind.heli._yaw), rad_to_deg(atan2( - L.u_dir().x, - L.u_dir().z))])
		if (L.rect as Rect2).grow(disc).has_point(Vector2(hp.x, hp.z)):
			low_over = minf(low_over, hp.y - L.roof_y())
		var s: = int(_t)
		if s == _said:
			return
		_said = s
		var where: = _where()
		print("[blocktest] rope t%d: %s alt %.1f over %.1f, y-roof %+.1f, %s, to drop %.1f m; in %d, ropes %d; roof %d, hut/edge %d, storey %d, street %d" % [
			s, Helicopter.State.keys()[hind.heli.state], hind.heli._alt, hind.heli.ground_here(), 
			hp.y - L.roof_y(), "over the block" if (L.rect as Rect2).has_point(Vector2(hp.x, hp.z)) else "off it", 
			Vector2(hp.x - _at.x, hp.z - _at.z).length() if _at != Vector3.INF else -1.0, 
			hind.bay.aboard(), hind.bay.on_ropes(), where[0], where[1], where[2], where[3]])
		var out: int = where[0] + where[1] + where[2] + where[3]
		if _given and out == _men.size() and hind.bay.on_ropes() == 0 and _done_t < 0.0:
			_done_t = _t
		if (_done_t >= 0.0 and _t - _done_t > watch_s) or s > 150 + watch_s:
			var posted: = 0
			for m in _men:
				if is_instance_valid(m) and m.brain != null and m.brain.order_at != Vector3.INF\
				and absf(m.brain.order_at.y - L.roof_y()) < 0.4:
					posted += 1
			print("[blocktest] rope DONE t%d: %d of %d on the roof, %d on a head-house or the parapet, %d on another storey, %d in the street; %d ordered to a place on the roof; the aircraft's lowest over the roof with its disc over the block %+.1f m; landings: %s" % [
				s, where[0], _men.size(), where[1], where[2], where[3], posted, low_over, _margins()])
			queue_free()

	func _spawn() -> void :
		var arena: Arena = game.arena
		var c: Vector3 = blk.building.centre
		var away: = Vector3(1, 0, 0)
		var here: Vector3 = arena.spawns[0] if not arena.spawns.is_empty() else Vector3.ZERO
		if Vector2(here.x - c.x, here.z - c.z).length() > 1.0:
			away = Vector3(here.x - c.x, 0.0, here.z - c.z).normalized()
		var at: = c + away * 110.0
		var half: float = arena.half - 20.0
		at.x = clampf(at.x, - half, half)
		at.z = clampf(at.z, - half, half)
		hind = game.spawn_helicopter(0, Vector3(at.x, 0.0, at.z), Vector3.INF, Vehicle.Kind.HIND)
		var men: Array = BlockStage._men(game, 0, hind.global_position, 8)
		for m in men:
			m.global_position = hind.bay.door_point()
			if hind.bay.embark(m):
				_men.append(m)
		print("[blocktest] rope: %s on its pad at %v, %d of %d men in the cabin; the block %s, roof %.1f m" % [
			hind.name, hind.global_position.round(), hind.bay.aboard(), men.size(), blk.summary(), 
			blk.layout.roof_y()])

	func _edge(p: Vector3) -> float:
		var L: = blk.layout
		var pt: = PanelLayout.FACADE_T * 0.5
		var q: = L.to_local(p)
		var e: = minf(minf(q.x - pt, L.length - pt - q.x), minf(q.y - pt, PanelLayout.DEPTH - pt - q.y))
		var sec: = clampi(int(floor(q.x / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)
		var uw: float = L.sections[sec].u0 + PanelLayout.FLAT_W
		var ue: float = uw + PanelLayout.STAIR_W
		if q.x > uw - 3.0 and q.x < ue + 3.0:
			e = minf(e, maxf(maxf(uw - q.x, q.x - ue), q.y - PanelLayout.YARD_V))
		return e




	func _margins() -> String:
		var L: = blk.layout
		var pt: = PanelLayout.FACADE_T * 0.5
		var on: = 0
		var worst: = INF
		for m in _landed:
			var p: Vector3 = _landed[m]
			if absf(p.y - L.roof_y()) > 0.5:
				continue
			on += 1
			var q: = L.to_local(p)
			var e: = minf(minf(q.x - pt, L.length - pt - q.x), minf(q.y - pt, PanelLayout.DEPTH - pt - q.y))
			var sec: = clampi(int(floor(q.x / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)
			var uw: float = L.sections[sec].u0 + PanelLayout.FLAT_W
			var ue: float = uw + PanelLayout.STAIR_W
			if q.x > uw - 3.0 and q.x < ue + 3.0:
				var hut: = maxf(maxf(uw - q.x, q.x - ue), q.y - PanelLayout.YARD_V)
				e = minf(e, hut)
			worst = minf(worst, e)
		return "%d of %d at the roof's height, nearest the parapet or a head-house %.2f m" % [on, _landed.size(), worst]



	func _where() -> Array:
		var out: = [0, 0, 0, 0]
		var L: = blk.layout
		for m in _men:
			if not is_instance_valid(m) or m.carrier != null:
				continue
			var p: Vector3 = m.global_position
			var q: = L.to_local(p)
			var inside: = q.x > 0.3 and q.x < L.length - 0.3 and q.y > 0.3 and q.y < PanelLayout.DEPTH - 0.3
			if p.y < 1.5 or not inside:
				out[3 if p.y < 1.5 else 1] += 1
				continue
			var k: = L.storey_of_y(p.y)
			if k < blk.storeys:
				out[2] += 1
				continue
			var sec: = clampi(int(floor(q.x / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)
			if p.y > L.roof_y() + 0.6 or BlockView._in_hut(L, sec, q):
				out[1] += 1
			else:
				out[0] += 1
		return out
