class_name ParliamentStage
extends RefCounted





















static var parl: Parliament = null


static var sent: Array = []
static var trace_on: = UserArgs.args.has("--parltrace")


static func run(game: Node, mode: String) -> void :
	if not Parliament.enabled:
		print("[parltest] --noparliament: none raised")
		return
	var arena: Arena = game.arena
	if arena == null:
		push_warning("[parltest] no arena")
		return
	if not ParlTiles.ready():
		push_warning("[parltest] no surfaces: python3 tools/bake_parliament.py, then --import")
		return
	var here: Vector3 = arena.spawns[0] if not arena.spawns.is_empty() else Vector3.ZERO
	for s in game.soldiers:
		if s.team == 0 and not s.dead:
			here = s.global_position
			break


	var face: = 0
	var site: = Rect2()
	if not Parliament.all.is_empty() and is_instance_valid(Parliament.all[0]):
		parl = Parliament.all[0]
		face = int(parl.face)
		site = parl.site
		print("[parltest] the map's own: %s at %v face %d" % [parl.summary(), parl.global_position.round(), face])


		if mode in ["", "climb", "inner", "towers", "click", "glass", "enemyglass", "blow", "stairfight"]:
			_bring(game, 0, 12)
	else:
		var pick: = _site(arena, here) if site_on else _old_site(arena, here)
		site = pick[0]
		face = pick[1]
		var at: Vector3 = pick[2]
		_clear(arena, site.grow(3.0))
		parl = Parliament.new()
		arena.add_child(parl)
		parl.raise(arena, at, face, arena.style, 4242)
		print("[parltest] %s at %v (site %s)" % [parl.summary(), at.round(), str(site)])
		if UserArgs.args.has("--parlwhat"):
			_what_is_on(game, site)
		await game.rebuild_terrain()

		var flag_at: Vector3 = parl.get_meta("flag_at")
		var post: = CapturePost.new()
		post.plain = true
		arena.add_child(post)
		await post.build(game, flag_at, (parl.get_meta("gate_at") as Vector3) - flag_at, "P", 9241)
	game.look_at_ground(parl.wp(Vector3(0.0, 0.0, 16.0)))



	var more: = 0
	for arg: String in UserArgs.args:
		if arg.begins_with("--parlturn="):
			more = int(arg.substr(11))
	if (face != 0 or more != 0) and game.get("_cam_yaw") != null:
		game.set("_cam_yaw", wrapf(float(game.get("DEFAULT_CAM_YAW")) + float(face + more) * 90.0, 0.0, 360.0))
		game.call("_apply_camera")
	if UserArgs.args.has("--parlwhat"):
		print("[parlwhat] -- after the ground was made again and the flag stood --")
		_what_is_on(game, site)
	match mode:
		"climb":
			_climb(game)
		"inner":
			_inner(game)
		"towers":
			_towers(game)
		"fight":
			_fight(game)
		"stairfight":
			_stair_fight(game)
		"front":


			var fs = load("res://scripts/world/parl_front_stage.gd").new()
			fs.game = game
			game.add_child(fs)
		"blow":
			_blow(game)
		"click":
			_click(game)
		"glass":
			_glass_show(game)
		"tabs":
			var tb: = TabShow.new()
			game.add_child(tb)
		"enemyglass":
			_enemy_glass(game)
		"hits", "fall", "dome", "level":
			var sh: = Shelling.new()
			sh.game = game
			sh.mode = mode
			game.add_child(sh)
		"domefilm", "slotfilm", "levelfilm", "courtfilm":
			var fm: = Film.new()
			fm.game = game
			fm.mode = mode
			game.add_child(fm)
	var w: = Watch.new()
	w.game = game
	game.add_child(w)










static var site_on: = not UserArgs.args.has("--oldparlsite")
const BASE_CLEAR: = 30.0

const COMPOUND_LO: = Vector2(-53.0, -31.5)
const COMPOUND_HI: = Vector2(53.0, 72.0)



static func _site(arena: Arena, here: Vector3) -> Array:
	var best: Array = []
	var best_score: = INF


	for dz: float in [0.0, 15.0, 30.0, 50.0, 75.0]:
		for dx: float in [0.0, -20.0, 20.0, -40.0, 40.0, -65.0, 65.0]:
			var at0: = Vector3(here.x + dx, 0.0, here.z - 86.0 - dz)
			var r0: = _site_rect(at0, 0)
			var sc0: = _site_score(arena, r0)
			if sc0 < 0.0:
				continue
			sc0 += absf(dx) + dz
			if sc0 < best_score:
				best_score = sc0
				best = [r0, 0, at0]
	if not best.is_empty() and best_score < 120.0:
		return best


	for ring: float in [80.0, 100.0, 125.0, 150.0]:
		for step in 24:
			var ang: = float(step) * TAU / 24.0
			var c: = Vector2(here.x + cos(ang) * ring, here.z + sin(ang) * ring)
			var at1: = Vector3(c.x, 0.0, c.y) - Vector3(0.0, 0.0, (COMPOUND_LO.y + COMPOUND_HI.y) * 0.5)
			if here.z - at1.z < -6.0:
				continue
			var r1: = _site_rect(at1, 0)
			var sc1: = _site_score(arena, r1)
			if sc1 < 0.0:
				continue
			sc1 += ring
			if sc1 < best_score:
				best_score = sc1
				best = [r1, 0, at1]
	if not best.is_empty() and best_score < 200.0:
		return best
	for ring: float in [70.0, 85.0, 100.0, 120.0, 145.0, 175.0]:
		for step in 24:
			var ang: = float(step) * TAU / 24.0
			var c: = Vector2(here.x + cos(ang) * ring, here.z + sin(ang) * ring)

			var to_him: = Vector2(here.x - c.x, here.z - c.y).normalized()
			var face: = posmod(int(round(atan2(to_him.x, to_him.y) / (PI * 0.5))), 4)
			var basis: = Basis(Vector3.UP, float(face) * PI * 0.5)
			var mid_l: = Vector3((COMPOUND_LO.x + COMPOUND_HI.x) * 0.5, 0.0, (COMPOUND_LO.y + COMPOUND_HI.y) * 0.5)
			var at: = Vector3(c.x, 0.0, c.y) - basis * mid_l
			var r: = Rect2()
			var first: = true
			for corner: Vector2 in [COMPOUND_LO, COMPOUND_HI, Vector2(COMPOUND_LO.x, COMPOUND_HI.y), Vector2(COMPOUND_HI.x, COMPOUND_LO.y)]:
				var w: = at + basis * Vector3(corner.x, 0.0, corner.y)
				if first:
					r = Rect2(Vector2(w.x, w.z), Vector2.ZERO)
					first = false
				else:
					r = r.expand(Vector2(w.x, w.z))
			if absf(r.position.x) > arena.half - 6.0 or absf(r.end.x) > arena.half - 6.0\
			or absf(r.position.y) > arena.half - 6.0 or absf(r.end.y) > arena.half - 6.0:
				continue
			if not arena.ground_free(r, 4.0, true):
				continue
			var near_base: = false
			for k in StartBase.sites:
				var b: Vector3 = StartBase.sites[k]
				if r.grow(BASE_CLEAR).has_point(Vector2(b.x, b.z)):
					near_base = true
			if near_base:
				continue
			var clutter: = 0
			for bx: Dictionary in arena.boxes:
				if bx.dead or bx.get("fixed", false):
					continue
				var bc: Vector3 = bx.center
				if r.has_point(Vector2(bc.x, bc.z)):
					clutter += 1
			var score: float = float(clutter) * 6.0 + ring
			if score < best_score:
				best_score = score
				best = [r, face, at]
		if not best.is_empty() and best_score < 200.0:
			break
	if best.is_empty():
		return _old_site(arena, here)
	return best




static func _site_rect(at: Vector3, face: int) -> Rect2:
	var basis: = Basis(Vector3.UP, float(face) * PI * 0.5)
	var r: = Rect2()
	var first: = true
	for corner: Vector2 in [COMPOUND_LO, COMPOUND_HI, Vector2(COMPOUND_LO.x, COMPOUND_HI.y), Vector2(COMPOUND_HI.x, COMPOUND_LO.y)]:
		var w: = at + basis * Vector3(corner.x, 0.0, corner.y)
		if first:
			r = Rect2(Vector2(w.x, w.z), Vector2.ZERO)
			first = false
		else:
			r = r.expand(Vector2(w.x, w.z))
	return r




static func _site_score(arena: Arena, r: Rect2) -> float:
	if absf(r.position.x) > arena.half - 6.0 or absf(r.end.x) > arena.half - 6.0\
	or absf(r.position.y) > arena.half - 6.0 or absf(r.end.y) > arena.half - 6.0:
		return -1.0
	if not arena.ground_free(r, 4.0, true):
		return -1.0
	for k in StartBase.sites:
		var b: Vector3 = StartBase.sites[k]
		if r.grow(BASE_CLEAR).has_point(Vector2(b.x, b.z)):
			return -1.0
	var clutter: = 0
	for bx: Dictionary in arena.boxes:
		if bx.dead or bx.get("fixed", false):
			continue
		var bc: Vector3 = bx.center
		if r.has_point(Vector2(bc.x, bc.z)):
			clutter += 1
	return float(clutter) * 6.0


static func _old_site(arena: Arena, here: Vector3) -> Array:
	var r: = _site_old_rect(arena, here)
	return [r, 0, Vector3(r.get_center().x, 0.0, r.position.y + 31.0)]


static func _site_old_rect(arena: Arena, here: Vector3) -> Rect2:
	var size: = Vector2(112.0, 104.0)
	for ring in [0.0, 60.0, 90.0, 130.0, 170.0]:
		for step in (1 if ring == 0.0 else 16):
			var ang: = float(step) * TAU / 16.0
			var c: = Vector2(here.x + cos(ang) * ring, here.z + sin(ang) * ring)
			var r: = Rect2(c - size * 0.5, size)
			if absf(r.position.x) > arena.half - 6.0 or absf(r.end.x) > arena.half - 6.0\
			or absf(r.position.y) > arena.half - 6.0 or absf(r.end.y) > arena.half - 6.0:
				continue
			if arena.ground_free(r, 4.0, true):
				return r
	return Rect2( - size * 0.5, size)



static func _what_is_on(game: Node, r: Rect2) -> void :
	var stack: Array = [game.get_tree().root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		if n is MultiMeshInstance3D:
			var mm: MultiMesh = (n as MultiMeshInstance3D).multimesh
			if mm == null:
				continue
			var inside: = 0
			var xf: Transform3D = (n as MultiMeshInstance3D).global_transform
			for i in mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count:
				var o: Vector3 = xf * mm.get_instance_transform(i).origin
				if r.has_point(Vector2(o.x, o.z)):
					inside += 1
			if inside > 0:
				print("[parlwhat] %s: %d of %d on the site" % [str(n.get_path()), inside, mm.instance_count])
		elif n is MeshInstance3D and (n as MeshInstance3D).visible and (n as MeshInstance3D).mesh != null:
			var mi: = n as MeshInstance3D
			var path: = str(n.get_path())
			if path.contains("Parliament") or path.contains("FOB0") or path.contains("DIGGER"):
				continue
			var ab: AABB = mi.global_transform * mi.mesh.get_aabb()
			var rr: = Rect2(Vector2(ab.position.x, ab.position.z), Vector2(ab.size.x, ab.size.z))
			if rr.intersects(r) and ab.size.y < 30.0:
				print("[parlwhat] mesh %s spans %s (%.0f x %.0f m, %.1f high)" % [path, str(rr), rr.size.x, rr.size.y, ab.size.y])




static func _court_scan(game: Node, p: Parliament) -> void :
	var lo: = p.wp(Vector3(-46.0, 0.0, 2.0))
	var hi: = p.wp(Vector3(46.0, 0.0, 64.0))
	var court: = Rect2(Vector2(minf(lo.x, hi.x), minf(lo.z, hi.z)), Vector2(absf(hi.x - lo.x), absf(hi.z - lo.z)))
	var stack: Array = [game.get_tree().root]
	var seen: = 0
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		if not (n is VisualInstance3D):
			continue
		var vi: = n as VisualInstance3D
		if not vi.is_visible_in_tree():
			continue
		var path: = str(n.get_path())
		if path.contains("Parliament") or path.contains("TownFlag") or path.contains("/sign"):
			continue
		var ab: AABB = vi.global_transform * vi.get_aabb()
		if ab.size.x > 40.0 or ab.size.z > 40.0:
			continue
		var rr: = Rect2(Vector2(ab.position.x, ab.position.z), Vector2(ab.size.x, ab.size.z))
		if not rr.intersects(court):
			continue
		seen += 1
		if seen <= 40:
			print("[parlwhat] in the courtyard: %s %s (%.1f x %.1f x %.1f m)" % [n.get_class(), path, ab.size.x, ab.size.y, ab.size.z])
	print("[parlwhat] %d drawn things in the courtyard" % seen)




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



		arena.growth.clear_within(r)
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




static func _bring(game: Node, team: int, n: int) -> void :
	var men: = _men(game, team, parl.wp(Vector3(0.0, 0.0, 120.0)), n)
	for i in men.size():
		var m = men[i]
		var at: Vector3 = parl.wp(Vector3((float(i % 6) - 2.5) * 2.0, 0.1, 118.0 + float(i / 6) * 2.2))
		m.global_position = at
		m.reset_physics_interpolation()
		m.brain.take_order(at, null, 1.0, true)
	print("[parltest] %d of side %d's men brought to the avenue before the forecourt" % [men.size(), team])


static func _section(game: Node, team: int, at: Vector3) -> Squad:
	var sq: = Squad.new()
	sq.name = "ParlTest_%d" % team
	sq.team = team
	sq.game = game
	sq.player = true
	sq.set_meta(&"wreck_crew", true)
	game.add_child(sq)
	game.squads.append(sq)
	sq.objective = at
	sq.cmd = Squad.Cmd.HOLD
	sq.cmd_at = at
	return sq



static func _upper_slots(z_lo: float, z_hi: float) -> Array:
	var out: Array = []
	for cp: CoverPoint in parl.slots:
		var q: = parl.lp(cp.position)
		if q.z >= z_lo and q.z <= z_hi:
			out.append(cp)
	return out


static func _climb(game: Node) -> void :
	var men: = _men(game, 0, parl.wp(Vector3(0, 0, 30)), 8)
	var sq: = _section(game, 0, parl.wp(Vector3(0, 5.6, 3)))
	var loggia: = _upper_slots(0.0, 6.0)
	var back: = _upper_slots(-31.0, -27.0)
	for i in men.size():
		game.transfer_man(men[i].brain, sq)
		var list: Array = loggia if i % 2 == 0 else back
		var cp: CoverPoint = list[(i / 2) % list.size()] if not list.is_empty() else null
		var to: Vector3 = cp.position if cp != null else parl.wp(Vector3(0, 5.6, -15))
		men[i].brain.hold_building(parl.building, to, cp)
		sent.append(men[i])
	print("[parltest] climb: %d men up the grand stair (%d loggia places, %d at the back windows)" % [men.size(), 
		loggia.size(), back.size()])


static func _inner(game: Node) -> void :
	var men: = _men(game, 0, parl.wp(Vector3(14, 0, 20)), 6)
	var sq: = _section(game, 0, parl.wp(Vector3(-28, 5.6, -15)))
	for i in men.size():
		game.transfer_man(men[i].brain, sq)
		var to: = parl.wp(Vector3(-30.0 + float(i) * 1.6, 5.6, -15.0 + float(i % 2) * 2.0))
		men[i].brain.take_order(to, null, 2.0, true)
		sent.append(men[i])
	print("[parltest] inner: %d men to the chamber (left wing, upstairs): the lower entrance, the inner stair or the grand one" % men.size())


static func _towers(game: Node) -> void :
	var men: = _men(game, 0, parl.wp(Vector3(0, 0, 60)), 8)
	var sq: = _section(game, 0, parl.wp(Vector3(0, 0, 60)))
	var towers: Array = [parl.get_meta("tower_gate_l"), parl.get_meta("tower_gate_r")]
	for i in men.size():
		game.transfer_man(men[i].brain, sq)
		var t = towers[i % 2]
		var cps: Array = t.upper_slots
		var cp: CoverPoint = cps[(i / 2) % cps.size()] if not cps.is_empty() else null
		men[i].brain.hold_building(t, cp.position if cp != null else t.stair_head, cp)
		sent.append(men[i])
	print("[parltest] towers: %d men onto the gate towers' decks" % men.size())








static var click_men: Array = []


static func _click(game: Node) -> void :
	var cl = game.get("command")
	var cam: Camera3D = game.view_camera()
	if cl == null or cam == null:
		print("[parlclick] no command layer or camera")
		return
	var b = parl.building
	var dir: = - cam.global_transform.basis.z

	Parliament.pick_floor(b, 2)
	var want_up: = parl.wp(Vector3(-30.0, Parliament.Y2, -15.0))
	var at_up: = Parliament.focus_point(want_up - dir * 200.0, dir)
	var up: = _men(game, 0, parl.wp(Vector3(0, 0, 40)), 4)
	cl.selected_men = up.map( func(s): return s.brain)
	var at_up_s: Vector3 = cl._storey_target(at_up) if at_up != Vector3.INF else Vector3.INF
	print("[parlclick] upstairs: the ray onto %s for %s (%.2f m off), walked into %s, the order at %s" % [
		str(parl.lp(at_up).snapped(Vector3(0.1, 0.1, 0.1))) if at_up != Vector3.INF else "nothing", 
		str(parl.lp(want_up).snapped(Vector3(0.1, 0.1, 0.1))), at_up.distance_to(want_up) if at_up != Vector3.INF else -1.0, 
		str(Parliament.walked_into(b, at_up)), str(parl.lp(at_up_s).snapped(Vector3(0.1, 0.1, 0.1)))])
	cl._order_men_to(at_up_s)

	Parliament.pick_floor(b, 1)
	var want_dn: = parl.wp(Vector3(30.0, 0.0, -15.0))
	var t: = (want_dn.y - (want_dn.y + 200.0)) / dir.y
	var at_dn: = want_dn
	var taken: = up.duplicate()
	var dn: Array = []
	for s in _men(game, 0, parl.wp(Vector3(0, 0, 40)), 8):
		if not taken.has(s) and dn.size() < 4:
			dn.append(s)
	cl.selected_men = dn.map( func(s): return s.brain)
	var at_dn_s: Vector3 = cl._storey_target(at_dn)
	print("[parlclick] downstairs: walked into %s, the order at %s (%s)" % [str(Parliament.walked_into(b, at_dn)), 
		str(parl.lp(at_dn_s).snapped(Vector3(0.1, 0.1, 0.1))), str(t)])
	cl._order_men_to(at_dn_s)
	cl.selected_men = []
	for s in up:
		click_men.append([s, at_up_s])
		sent.append(s)
	for s in dn:
		click_men.append([s, at_dn_s])
		sent.append(s)






static func _glass_show(game: Node) -> void :
	var men: = _men(game, 0, parl.wp(Vector3(0, 0, 30)), 6)
	var sq: = _section(game, 0, parl.wp(Vector3(0, 5.6, -2)))
	var front: = _upper_slots(-3.0, -1.0)
	front.sort_custom( func(a, b) -> bool: return absf(parl.lp(a.position).x) < absf(parl.lp(b.position).x))
	for i in men.size():
		game.transfer_man(men[i].brain, sq)
		var cp: CoverPoint = front[(i + 4) % front.size()] if not front.is_empty() else null
		var to: Vector3 = cp.position if cp != null else parl.wp(Vector3(-20.0 + 8.0 * float(i), 5.6, -2.5))
		men[i].brain.hold_building(parl.building, to, cp)
		sent.append(men[i])
	game.look_at_ground(parl.wp(Vector3(-14.0, 4.0, -2.0)))
	var gs: = GlassShow.new()
	gs.game = game
	game.add_child(gs)
	print("[parlglass] %d men to the upper front windows" % men.size())



class GlassShow extends Node:
	var game: Node = null
	var _t: = 0.0
	var _done: = false

	func _process(delta: float) -> void :
		_t += delta
		if _done or _t < 45.0:
			return
		_done = true
		var p: = ParliamentStage.parl
		if p == null or not is_instance_valid(p) or p.glass == null:
			return
		var g: = p.glass
		var space: = p.get_world_3d().direct_space_state
		var shot: = 0
		var thrown: = false
		for pid in g._piece_of:
			var c: = g.pane_at(pid)
			var q: = p.lp(c)

			if absf(q.z - (-0.4)) > 1.4 or absf(q.x) < 14.0 or absf(q.x) > 34.0:
				continue
			var cs: CollisionShape3D = g._shapes[pid]
			var n: = (g.global_transform.basis * cs.transform.basis).z.normalized()
			if q.y > 5.0 and shot < 5:
				IndGlass.test_round(space, c + n * 5.0, c - n * 5.0)
				shot += 1
			elif q.y < 5.0 and not thrown:
				p.take_blast(c + n * 2.5 - Vector3(0.0, c.y - p.transform.origin.y - 0.2, 0.0), 1.5, 1.2)
				thrown = true
		print("[parlglass] %d rounds through the front's upper windows, a grenade under a ground one: %d windows' glass broken" % [
			shot, p.glass_broken])




class TabShow extends Node:
	var _t: = 0.0
	var _step: = 0

	func _process(delta: float) -> void :
		_t += delta
		var p: = ParliamentStage.parl
		if p == null or not is_instance_valid(p) or p.building == null:
			return
		if _step == 0 and _t > 8.0:
			_step = 1
			Parliament.pick_floor(p.building, 2)
			print("[parltabs] tab 2: cut %d" % p.cut)
		elif _step == 1 and _t > 28.0:
			_step = 2
			Parliament.pick_floor(p.building, 1)
			print("[parltabs] tab 1: cut %d" % p.cut)
		elif _step == 2 and _t > 48.0:
			_step = 3
			Parliament.pick_floor(p.building, 1)
			print("[parltabs] tab 1 again (shut): cut %d" % p.cut)





static func _enemy_glass(game: Node) -> void :
	var theirs: = _men(game, 1, parl.wp(Vector3(0, 0, -10)), 6)
	var front: = _upper_slots(-3.0, -1.0)
	front = front.filter( func(c) -> bool: return parl.lp(c.position).x > 14.0 and parl.lp(c.position).x < 30.0)
	front.sort_custom( func(a, b) -> bool: return parl.lp(a.position).x < parl.lp(b.position).x)
	for i in mini(theirs.size(), front.size()):
		var m = theirs[i]
		var cp: CoverPoint = front[i]
		m.global_position = cp.position + Vector3(0, 0.1, 0)
		m.reset_physics_interpolation()
		m.brain.hold_building(parl.building, cp.position, cp)
		m.brain.suspended = true
	game.look_at_ground(parl.wp(Vector3(18.5, 6.0, 0.0)))
	var es: = EnemyGlass.new()
	game.add_child(es)
	print("[parlglass] %d of theirs at the upper front windows" % mini(theirs.size(), front.size()))


class EnemyGlass extends Node:
	var _t: = 0.0
	var _done: = false

	func _process(delta: float) -> void :
		_t += delta
		if _done or _t < 10.0:
			return
		_done = true
		var p: = ParliamentStage.parl
		if p == null or not is_instance_valid(p) or p.glass == null:
			return
		var g: = p.glass
		var space: = p.get_world_3d().direct_space_state
		var shot: = 0
		for pid in g._piece_of:
			var c: = g.pane_at(pid)
			var q: = p.lp(c)
			if absf(q.z - (-0.4)) > 1.4 or q.x < 14.0 or q.x > 24.0 or q.y < 5.0:
				continue
			var cs: CollisionShape3D = g._shapes[pid]
			var n: = (g.global_transform.basis * cs.transform.basis).z.normalized()
			IndGlass.test_round(space, c + n * 5.0, c - n * 5.0)
			shot += 1
		print("[parlglass] %d rounds through their windows: %d windows' glass broken" % [shot, p.glass_broken])


static func _fight(game: Node) -> void :
	var theirs: = _men(game, 1, parl.wp(Vector3(0, 0, -10)), 12)
	var ours: = _men(game, 0, parl.wp(Vector3(0, 0, 90)), 10)
	var sq_t: = _section(game, 1, parl.wp(Vector3(0, 5.6, -15)))
	var sq_o: = _section(game, 0, parl.wp(Vector3(0, 0, 90)))
	var spots: Array = []
	spots.append_array(_upper_slots(0.0, 6.0))
	spots.append_array(_upper_slots(-3.0, -1.0))
	var towers: Array = [parl.get_meta("tower_gate_l"), parl.get_meta("tower_gate_r")]
	for i in theirs.size():
		var m = theirs[i]
		game.transfer_man(m.brain, sq_t)
		if i < 4:
			var t = towers[i % 2]
			var cps: Array = t.upper_slots
			var cp: CoverPoint = cps[(i / 2) % cps.size()]
			m.global_position = cp.position + Vector3(0, 0.1, 0)
			m.reset_physics_interpolation()
			m.brain.hold_building(t, cp.position, cp)
		else:
			var cp2: CoverPoint = spots[(i - 4) % spots.size()] if not spots.is_empty() else null
			var to: Vector3 = cp2.position if cp2 != null else parl.wp(Vector3(0, 5.6, -5))
			m.global_position = to + Vector3(0, 0.1, 0)
			m.reset_physics_interpolation()
			m.brain.hold_building(parl.building, to, cp2)
	for m in theirs:
		sent.append(m)
	sq_t.set_physics_process(false)
	sq_t.set_process(false)

	sq_t.set_meta(&"stage_hold", true)
	var gate: Vector3 = parl.get_meta("gate_at")
	for i in ours.size():
		var m = ours[i]
		game.transfer_man(m.brain, sq_o)
		m.global_position = gate + Vector3((float(i) - 4.5) * 1.6, 0.1, 22.0)
		m.reset_physics_interpolation()
		m.brain.take_order(parl.wp(Vector3((float(i) - 4.5) * 3.0, 0.0, 40.0)), null, 2.0, true)
	print("[parltest] fight: %d of theirs on its towers, its loggia and upper floor; %d of ours at the gate" % [
		theirs.size(), ours.size()])









static func _stair_fight(game: Node) -> void :
	var foot_z: float = parl.get_meta("stair_foot_z", 16.2)
	var hold: = _men(game, 1, parl.wp(Vector3(0, 0, -10)), 10)
	var sq_t: = _section(game, 1, parl.wp(Vector3(0, Parliament.Y2, 3.0)))
	var spots: Array = _upper_slots(0.0, 6.0)
	for i in hold.size():
		var m = hold[i]
		game.transfer_man(m.brain, sq_t)
		if i < 6:
			var cp: CoverPoint = spots[i % spots.size()] if not spots.is_empty() else null
			var to: Vector3 = cp.position if cp != null else parl.wp(Vector3((float(i) - 2.5) * 2.5, Parliament.Y2, 2.5))
			m.global_position = to + Vector3(0, 0.1, 0)
			m.reset_physics_interpolation()
			m.brain.hold_building(parl.building, to, cp)
		else:

			var x: = (float(i - 6) - 1.5) * 3.0
			m.global_position = parl.wp(Vector3(x, Parliament.Y2 + 0.1, 3.0))
			m.reset_physics_interpolation()
			m.brain.take_order(parl.wp(Vector3(x, 0.0, foot_z + 14.0)), null, 2.0, true)
		sent.append(m)
	sq_t.set_meta(&"stage_hold", true)
	var ours: = _men(game, 0, parl.wp(Vector3(0, 0, foot_z + 4.0)), 8)
	var sq_o: = _section(game, 0, parl.wp(Vector3(0, 0, foot_z + 4.0)))
	for i in ours.size():
		var m = ours[i]
		game.transfer_man(m.brain, sq_o)
		m.global_position = parl.wp(Vector3((float(i % 4) - 1.5) * 3.2, 0.1, foot_z + 3.5 + float(i / 4) * 2.0))
		m.reset_physics_interpolation()
		m.brain.take_order(parl.wp(Vector3((float(i % 4) - 1.5) * 3.0, Parliament.Y2, 2.5)), null, 2.0, true)
		sent.append(m)
	var tr: = StairTrace.new()
	tr.game = game
	tr.foot_z = foot_z
	game.add_child(tr)
	print("[stairfight] %d of theirs (6 held on the loggia, the rest sent down), %d of ours sent up from the foot" % [
		hold.size(), ours.size()])


class StairTrace extends Node:
	var game: Node = null
	var foot_z: = 16.2
	var _t: = 0.0
	var _acc: = 0.0
	var _last: = {}
	var _men: = {}
	const STEP_S: = 0.25

	func _process(delta: float) -> void :
		_t += delta
		_acc += delta
		if _acc < STEP_S:
			return
		_acc = 0.0
		var p = ParliamentStage.parl
		if p == null or not is_instance_valid(p):
			return
		var rise: = Parliament.Y2 / 35.0
		var going: = 0.32
		for s in ParliamentStage.sent:
			if s == null or not is_instance_valid(s) or s.dead:
				continue
			var q: Vector3 = p.lp(s.global_position)
			var on: bool = absf(q.x) <= 8.9 and q.z >= 4.0 and q.z <= foot_z + 1.0
			var id: int = s.get_instance_id()
			var e: Dictionary = _men.get(id, {"team": int(s.team), "on_s": 0.0, "dy_max": 0.0, "dy_sum": 0.0, "n": 0, 
				"rev": 0, "still": 0.0, "still_max": 0.0, "jumps": 0, "stance": "", "changes": 0, "walk_s": 0.0, 
				"prone_s": 0.0, "crouch_s": 0.0, "dz_last": 0.0})
			if on:
				var steps_up: = clampf((foot_z - q.z) / going, 0.0, 35.0)
				var dy: float = q.y - steps_up * rise
				e.on_s += STEP_S
				e.n += 1
				e.dy_max = maxf(e.dy_max, absf(dy))
				e.dy_sum += absf(dy)
				var lying: bool = (s.prone != null and s.prone.lying()) or s.lying_on()
				var stance: = "prone" if lying else ("crouch" if float(s.crouch_amount) > 0.5 else "stand")
				if e.stance != "" and stance != e.stance:
					e.changes += 1
				e.stance = stance
				if lying:
					e.prone_s += STEP_S
				elif stance == "crouch":
					e.crouch_s += STEP_S
				if s.stairs != null:
					e.walk_s += STEP_S
				var was: Vector3 = _last.get(id, s.global_position)
				var mv: Vector3 = s.global_position - was
				var dz: float = (p.lp(s.global_position) - p.lp(was)).z

				if mv.length() > 2.0:
					e.jumps += 1
					print("[stairtrace] t=%.2f JUMP %s %.2f m at %s" % [_t, s.name, mv.length(), str(q.snapped(Vector3(0.1, 0.1, 0.1)))])
				if absf(dz) > 0.05 and absf(e.dz_last) > 0.05 and signf(dz) != signf(e.dz_last):
					e.rev += 1
				if absf(dz) > 0.05:
					e.dz_last = dz
				var sent_on: bool = s.brain != null and s.brain.order_at != Vector3.INF\
				and s.global_position.distance_to(s.brain.order_at) > 2.0

				if s.downed:
					e["downed"] = true
				if mv.length() < 0.05 and sent_on and not lying and not s.downed:
					e.still += STEP_S
					e.still_max = maxf(e.still_max, e.still)

					if e.still >= 3.0 and not e.has("why"):
						var w = s.stairs
						var cb = s.get("cqb_body")
						e["why"] = "walk %s at %s/%s; cover_entry %s; cqb_body %s; state %s; target %s; planar %.2f; path %d/%d; hold %s" % [
							str(w != null), str(w.i) if w != null else "-", str(w.pts.size()) if w != null else "-", 
							str(s.get("cover_entry")), str(cb != null and cb.has_method("owns") and cb.owns()), 
							str(s.brain.state) if s.brain != null else "-", str(s.brain.get("_target") != null) if s.brain != null else "-", 
							(s.get("_planar_velocity") as Vector3).length() if s.get("_planar_velocity") != null else -1.0, 
							int(s.path_index), (s.path as Array).size(), str(s.get("stair_hold"))]
						if w != null:
							e["why"] += "; grand %s; gap room %s; physics %s; speed %.2f; fold %s" % [str(w.get("grand")), 
								str(StairWalk.STAIR_GAP.room(s, w)), str(s.is_physics_processing()), float(w.speed), 
								str(s.get("tick_fold"))]
						print("[stairtrace] t=%.2f FROZEN %s: %s" % [_t, s.name, e["why"]])
				else:
					e.still = 0.0
				if absf(dy) > 0.35:
					print("[stairtrace] t=%.2f OFF THE STEPS %s by %.2f m (%s, walk %s) at %s" % [_t, s.name, dy, stance, 
						str(s.stairs != null), str(q.snapped(Vector3(0.1, 0.1, 0.1)))])
			_last[id] = s.global_position
			_men[id] = e
		if int(_t / 5.0) != int((_t - STEP_S) / 5.0):
			_summary(false)
		if _t >= 75.0 and not has_meta(&"done"):
			set_meta(&"done", true)
			_summary(true)

	func _summary(final: bool) -> void :
		var on_n: = 0
		var worst_dy: = 0.0
		var rev: = 0
		var jumps: = 0
		var still: = 0.0
		for id in _men:
			var e: Dictionary = _men[id]
			if e.n == 0:
				continue
			on_n += 1
			worst_dy = maxf(worst_dy, e.dy_max)
			rev += int(e.rev)
			jumps += int(e.jumps)
			still = maxf(still, e.still_max)
		print("[stairtrace] t=%.0f: %d men have been on the stair; worst off the steps %.2f m; reversals %d; jumps %d; longest frozen while sent %.1f s" % [
			_t, on_n, worst_dy, rev, jumps, still])
		if not final:
			return
		for id in _men:
			var e: Dictionary = _men[id]
			if e.n == 0:
				continue
			print("[stairtrace] man %d (side %d): %.1f s on it, off the steps max %.2f mean %.2f m, prone %.1f s crouched %.1f s, the stair's walk %.1f s, stance changes %d, reversals %d, frozen %.1f s, jumps %d%s" % [
				id % 100000, int(e.team), e.on_s, e.dy_max, e.dy_sum / maxf(float(e.n), 1.0), e.prone_s, e.crouch_s, e.walk_s, 
				int(e.changes), int(e.rev), e.still_max, int(e.jumps), ", DOWNED on it" if e.get("downed", false) else ""])


static func _blow(game: Node) -> void :
	var back: = parl.wp(Vector3(-22.0, 0.0, -36.0))
	var men: = _men(game, 0, back, 5)
	var sq: = _section(game, 0, back)
	for i in men.size():
		game.transfer_man(men[i].brain, sq)
		men[i].global_position = back + Vector3((float(i) - 2.0) * 1.5, 0.1, 0.0)
		men[i].reset_physics_interpolation()
	var wall_at: = parl.wp(Vector3(-22.0, 1.05, -30.0))
	var normal: = parl.wdir(Vector3(0, 0, -1))
	var ok: = DirectBlow.start(men, parl.building, wall_at, normal)
	print("[parltest] blow: %d men at the back wall, BLOW WALL %s" % [men.size(), "given" if ok else "REFUSED"])



class Shelling extends Node:
	var game: Node = null
	var mode: = "hits"
	var _t: = -2.0
	var _n: = 0
	var _shots: Array = []

	func _ready() -> void :
		var p: = ParliamentStage.parl
		var front_l: Array = []
		for x: float in [-30.0, -26.0, -22.0, -18.0]:
			front_l.append([Vector3(x, 1.2, 0.6), ExplosionFX.Kind.SHELL])
		match mode:
			"hits":
				_shots = [[Vector3(-26.0, 3.0, 0.8), ExplosionFX.Kind.ROCKET], [Vector3(22.0, 8.0, 0.8), 
					ExplosionFX.Kind.ROCKET], [Vector3(30.0, 18.0, -6.0), ExplosionFX.Kind.BOMB_SMALL], 
					[Vector3(-34.0, 19.0, -10.0), ExplosionFX.Kind.HEAVY_ARTILLERY], [Vector3(0.0, 30.0, -15.0), ExplosionFX.Kind.AIR_BOMB], 
					[Vector3(9.0, 14.0, 3.0), ExplosionFX.Kind.SHELL], [Vector3(-46.0, 3.0, -15.0), ExplosionFX.Kind.ROCKET]]
			"fall":
				_shots = front_l + front_l
			"dome":
				for k in 8:
					var a: = PI / 8.0 + TAU * float(k) / 8.0
					_shots.append([Vector3(cos(a) * 8.6, 15.0, -15.0 + sin(a) * 8.6), ExplosionFX.Kind.SHELL])
				_shots = _shots + _shots + _shots
			"level":
				for i in 70:
					var x: = randf_range(-46.0, 46.0)
					var z: = randf_range(-29.0, 0.0)
					var y: = 1.0 if randf() < 0.5 else 14.0
					_shots.append([Vector3(x, y, z), ExplosionFX.Kind.AIR_BOMB if randf() < 0.15 else ExplosionFX.Kind.SHELL])
		for s: Array in _shots:
			s[0] = p.wp(s[0])

	func _process(delta: float) -> void :
		_t += delta
		if _t < (0.9 if mode == "level" else 2.2) or _shots.is_empty():
			return
		_t = 0.0
		var s: Array = _shots.pop_front()
		var p: = ParliamentStage.parl
		var lost0: = p.pieces_lost
		game.on_explosion(s[0], 1, Vector3.UP, 1.0, int(s[1]))
		_n += 1
		print("[parltest] round %d (%s) at %v: %d pieces down (%d in all)" % [_n, ExplosionFX.Kind.keys()[int(s[1])], 
			p.lp(s[0]).round(), p.pieces_lost - lost0, p.pieces_lost])









class Film extends Node:
	var game: Node = null
	var mode: = "domefilm"
	var _t: = 0.0
	var _clock: = -1.0
	var _done: = false

	func _ready() -> void :
		var p: = ParliamentStage.parl
		var at: = p.wp(Vector3(0.0, 12.0, -15.0)) if mode == "domefilm" else p.wp(Vector3(-26.0, 5.0, 2.0))
		var zoom: = 95.0 if mode == "domefilm" else 62.0
		if mode == "levelfilm":
			at = p.wp(Vector3(0.0, 2.0, 4.0))
			zoom = 88.0
		elif mode == "courtfilm":
			at = p.wp(Vector3(-43.0, 1.5, 30.0))
			zoom = 40.0
		game.look_at_ground(at)
		game._zoom_to = zoom
		game._cam_zoom = game._zoom_to

	func _process(delta: float) -> void :


		if _clock < 0.0:
			_clock = SimClock.ms() * 0.001
		_clock += delta
		RenderingServer.global_shader_parameter_set(&"veh_clock", _clock)
		TreeBlast.clock_pin = _clock
		_t += delta


		var dfx = game.get("_collapse_dust_fx")
		if not _done and dfx != null:
			dfx.warm_one()
		if _done or _t < 2.5:
			return
		_done = true
		var p: = ParliamentStage.parl
		var ids: = PackedInt32Array()
		if mode == "domefilm":
			var piers: Array = p.get_meta("rotunda_piers")
			for k in [0, 1, 2, 3]:
				var pc: Vector3 = piers[1][k].aabb.get_center()
				game.on_explosion(p.wp(pc), 1, Vector3.UP, 1.0, ExplosionFX.Kind.AIR_BOMB)
				ids.append(piers[1][k].id)
		elif mode == "levelfilm":
			for x: float in [-36.0, -18.0, 0.0, 18.0, 36.0]:
				game.on_explosion(p.wp(Vector3(x, 1.0, 3.0)), 1, Vector3.UP, 1.0, ExplosionFX.Kind.AIR_BOMB)
			for q in p.pieces:
				if q.id > 1 and q.alive and q.aabb.position.y < 0.6:
					ids.append(q.id)
		elif mode == "courtfilm":
			game.on_explosion(p.wp(Vector3(-46.4, 1.2, 30.0)), 1, Vector3.UP, 1.0, ExplosionFX.Kind.HEAVY_ARTILLERY)
		else:
			var r = p._build.runs["front_l"]
			for i in [3, 4]:
				var c: Vector3 = r.tiers[0][i].aabb.get_center()
				game.on_explosion(p.wp(Vector3(c.x, 1.0, 0.3)), 1, Vector3(0, 0, 1), 1.0, ExplosionFX.Kind.SHELL)
				ids.append(r.tiers[0][i].id)
		var gone: = p.kill(ids, p.wp(Vector3(0.0, 1.0, 30.0)) if mode == "levelfilm" else Vector3.INF)
		print("[parltest] film %s: %d pieces down at once, the rest on their warning; dust takes warm %d; at frame %d" % [mode, 
			gone.size(), dfx.warm_count() if dfx != null else -1, Engine.get_frames_drawn()])



class Watch extends Node:
	var game: Node = null
	var _t: = 0.0
	var _scanned: = false
	var _born: = SimClock.ms() / 1000.0

	func _process(delta: float) -> void :
		_t += delta
		if _t < 1.0:
			return
		_t = 0.0
		var p: = ParliamentStage.parl
		if p == null or not is_instance_valid(p):
			return
		var up: = [0, 0]
		var ground: = [0, 0]
		var stairs: = [0, 0]
		var towers: = [0, 0]
		for s in game.soldiers:
			if s.dead or s.team < 0 or s.team > 1:
				continue
			var q: = p.lp(s.global_position)
			if s.stairs != null:
				stairs[s.team] += 1
			elif ParlRoute.upper(p, s.global_position):
				up[s.team] += 1
			elif ParlRoute.on_tower(p, s.global_position) != null:
				towers[s.team] += 1
			elif p._in_main(q):
				ground[s.team] += 1
		if UserArgs.args.has("--parlwhat") and not _scanned and SimClock.ms() / 1000.0 > _born + 8.0:
			_scanned = true
			ParliamentStage._court_scan(game, p)
		if not ParliamentStage.click_men.is_empty():
			var near_up: = 0
			var near_dn: = 0
			for e: Array in ParliamentStage.click_men:
				var s = e[0]
				var spot: Vector3 = e[1]
				if s == null or not is_instance_valid(s) or s.dead or spot == Vector3.INF or s.brain == null:
					continue


				var own: Vector3 = s.brain.order_at if s.brain.order_at != Vector3.INF else spot
				if s.global_position.distance_to(own) < 1.5 and absf(s.global_position.y - spot.y) < 1.2:
					if spot.y > p.global_position.y + 3.0:
						near_up += 1
					else:
						near_dn += 1
			print("[parlclick] at their places: upstairs %d/4, downstairs %d/4" % [near_up, near_dn])
		if ParliamentStage.trace_on:
			for s in ParliamentStage.sent:
				if s == null or not is_instance_valid(s) or s.dead or s.brain == null:
					continue
				var br = s.brain
				var body = s
				var end: = Vector3.INF
				if body.path.size() > 0:
					end = p.lp(body.path[body.path.size() - 1])
				var dest = br.get("order_at")
				var nxt: = ""
				for k in range(body.path_index, mini(body.path_index + 3, body.path.size())):
					nxt += str(p.lp(body.path[k]).snapped(Vector3(0.1, 0.1, 0.1)))
				print("[parltrace] %s at %s st=%s path %d/%d next %s end %s order %s fail %d stairs %s drill %s why %s" % [
					s.name, str(p.lp(s.global_position).snapped(Vector3(0.1, 0.1, 0.1))), 
					str(SoldierBrain.State.keys()[br.state]), body.path_index, body.path.size(), 
					nxt, 
					str(end.snapped(Vector3(0.1, 0.1, 0.1))) if end != Vector3.INF else "-", 
					str(p.lp(dest).snapped(Vector3(0.1, 0.1, 0.1))) if dest is Vector3 and dest != Vector3.INF else str(dest), 
					int(br._path_fail_streak), str(body.stairs != null), 
					str(br.squad != null and br.squad.drill != null and br.squad.drill.walks(br)), str(br._why)])
		print("[parltest] t=%.0f: upstairs %s, ground floor %s, on stairs %s, tower tops %s; %d pieces down; routes %d, grid made %d, by the gate %d (short %d); glass broken %d; stones thrown %d, plumes %d" % [
			SimClock.ms() / 1000.0, str(up), str(ground), str(stairs), str(towers), p.pieces_lost, ParlRoute.routes, 
			ParlRoute.rebuilt, ParlRoute.gate_routes, ParlRoute.gate_partial, p.glass_broken, BlockDebris.thrown, p.burns])
