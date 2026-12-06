class_name FightWarm
extends RefCounted














































static var enabled: bool = not SpeedSwitch.old("fightwarm")
const UNDER_M: = 3.0

const DEEP_M: = 30.0

const FRAMES: = 6
const AC: = preload("res://scripts/fx/ammo_cookoff.gd")



static var last: = PackedInt32Array([0, 0, 0, 0, 0, 0, 0])

static var compiled: = -1

static var last_spot: = Vector3.INF
static var log_on: bool = UserArgs.args.has("--log")













static var late_on: bool = not SpeedSwitch.old("fightlate")


const LATE_AGAIN: = 600
static var _late_frame: = -1
static var _late_game: = 0

static var last_hull: = 0


static func _pipes() -> int:
	return int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE))\
	+ int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW))



const BURSTS: = [[3, 1.3, false], [7, 1.35, false], [3, 2.0, false], [7, 2.2, false], [6, 1.7, false], 
	[3, 2.4, false], [7, 2.6, false], [2, 1.0, false], [1, 1.0, false], [1, 1.0, true], [0, 1.0, false], 
	[4, 1.0, false], [5, 1.0, false]]



class Count:
	extends RefCounted
	var h: Node3D = null
	var tree: SceneTree = null
	var left: = 0
	var debris: BlastDebris = null
	var lent: Array = []
	var trail_page: = -1

	var shown: Array = []
	var fx: ExplosionFX = null

	var pipes0: = 0
	var cam0: = Vector3.ZERO

	func tick() -> void :
		left -= 1
		if left > 0 and is_instance_valid(h):
			return
		if tree != null and tree.process_frame.is_connected(tick):
			tree.process_frame.disconnect(tick)
		FightWarm.compiled = FightWarm._pipes() - pipes0
		if FightWarm.log_on:
			print("[fightwarm] %s; %d pipelines compiled over its %d frames; the focus moved %.1f m meanwhile" % [
				str(FightWarm.last), FightWarm.compiled, FRAMES, (h.global_position - cam0).length() if is_instance_valid(h) else -1.0])

		for e: Array in shown:
			var gi = e[0]
			if not is_instance_valid(gi):
				continue
			var node: = gi as GeometryInstance3D
			if int(e[3]) >= 0 and node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
				(node as MultiMeshInstance3D).multimesh.visible_instance_count = int(e[3])
			if node.is_inside_tree():
				node.global_transform = e[2]
				node.reset_physics_interpolation()
			node.custom_aabb = e[4]
			node.visible = bool(e[1])

		if fx != null and is_instance_valid(fx):
			fx.clear()

		if debris != null and is_instance_valid(debris):
			for e: Array in lent:
				var fam: = int(e[0])
				var page: = int(e[1])
				debris._fill[fam][page] = int(e[2])
				var mmi: = debris._pages[fam][page] as MultiMeshInstance3D
				mmi.multimesh.visible_instance_count = int(e[2])
				mmi.visible = bool(e[3])
			if trail_page >= 0 and trail_page < debris._tpages.size():
				var tmi: MultiMeshInstance3D = debris._tpages[trail_page]
				tmi.multimesh.visible_instance_count = 0
				tmi.visible = false
		if is_instance_valid(h):
			h.queue_free()


static func warm(g: Node) -> void :
	_warm(g, false)








static func warm_sliced(g: Node) -> void :
	await _warm(g, true)


static func _warm(g: Node, sliced: bool) -> void :
	last = PackedInt32Array([0, 0, 0, 0, 0, 0, 0])
	if not enabled or not (g is Game) or not g.is_inside_tree() or DisplayServer.get_name() == "headless":
		return
	var game: = g as Game
	if game.arena == null:
		return
	var pivot: Node3D = game.get("_cam_pivot")
	var holder: = Node3D.new()
	holder.name = "FightWarm"
	holder.process_mode = Node.PROCESS_MODE_DISABLED
	(pivot if pivot != null else game).add_child(holder)
	var spot: = (pivot.global_position if pivot != null else Vector3.ZERO) - Vector3(0.0, UNDER_M, 0.0)
	holder.global_position = spot
	last_spot = spot
	var count: = Count.new()
	count.h = holder
	count.tree = game.get_tree()
	count.left = FRAMES
	count.pipes0 = _pipes()
	count.cam0 = holder.global_position

	var teams: int = maxi(int(game.cfg.teams) if game.cfg != null else 2, 2)
	var done: = {}
	for team in teams:
		var f: = Game.faction_of(team)
		var look: = crew_look(f)
		if look < 0 or done.has(Vector2i(f, look)):
			continue
		done[Vector2i(f, look)] = true
		var model: PackedScene = game.model_for(team, look)
		if model == null:
			continue
		var s: = Soldier.new()
		s.name = "FightWarmCrew%d" % team
		s.look = look
		s.winter_kit = -1
		holder.add_child(s)
		s.position = Vector3(float(team) * 1.6 - 1.6, 0.0, 0.0)
		s.setup(model, game.anims_for(team, look), team, game, SoldierClass.make(SoldierClass.Kind.CREW))
		last[0] += 1
		if sliced:
			await CampaignBuild.point(&"fightwarm_crew")
			if not is_instance_valid(holder):
				return

	var parts: = [[GradRocket._shared_body_mesh(), GradRocket._shared_body_material()], 
		[GradRocket._shared_flame_mesh(), GradRocket._shared_flame_material()], 
		[GradRocket._shared_core_mesh(), GradRocket._shared_core_material()]]
	for k in parts.size():
		var mi: = MeshInstance3D.new()
		mi.mesh = parts[k][0]
		mi.material_override = parts[k][1]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(mi)
		mi.position = Vector3(float(k) * 0.6, 0.5, 1.2)
		last[1] += 1

	var r: = SmokeRibbon.make(holder, SmokeRibbon.Kind.MISSILE, AC.TRAIL.x, AC.TRAIL.y, AC.TRAIL.z, AC.TRAIL.w)
	for k in 4:
		r.add(spot + Vector3(-1.5 + float(k) * 1.0, 0.6, -1.2))
	r._commit()
	last[2] += 1

	var c: Node3D = AC._make()
	c.name = "FightWarmStreaks"
	holder.add_child(c)
	c.at = spot
	c._drawn = true
	var mm: MultiMesh = c._streaks("Rounds", 4, AABB(spot - Vector3(6.0, 6.0, 6.0), Vector3(12.0, 12.0, 12.0)), 
		0.11, 0.1, 26.0, 48.0, Color(1.0, 0.86, 0.6), Color(1.0, 0.62, 0.28), Color(1.0, 0.45, 0.12), 
		Color(0.9, 0.2, 0.05))
	if mm != null:
		mm.visible_instance_count = 1
		mm.set_instance_transform(0, Transform3D(Basis(), spot + Vector3(0.0, 0.5, 0.0)))
		mm.set_instance_custom_data(0, Color(0.0, 0.0, 0.0, 1.0))
		last[3] += 1
	if sliced:
		await CampaignBuild.point(&"fightwarm_cookoff")
		if not is_instance_valid(holder):
			return


	var bd: = BlastDebris.of(game)
	if bd != null:
		count.debris = bd
		for shape in [0, 8, 12]:
			var fam: int = BlastDebris.FAMILY_OF[shape]
			var page: int = bd._page[fam]
			var mmi: = bd._pages[fam][page] as MultiMeshInstance3D
			count.lent.append([fam, page, int(bd._fill[fam][page]), mmi.visible])
			bd.lay(shape, spot + Vector3(0.0, 0.0, 2.0), 0.0, 1.0, Color(0.4, 0.4, 0.4))
			last[4] += 1
		if not bd._tpages.is_empty():
			var tmi: MultiMeshInstance3D = bd._tpages[0]
			if not tmi.visible and int(tmi.multimesh.visible_instance_count) == 0:
				count.trail_page = 0
				tmi.multimesh.visible_instance_count = 1
				tmi.multimesh.set_instance_transform(0, Transform3D(Basis(), spot + Vector3(0.0, 0.5, 2.0)))
				tmi.multimesh.set_instance_custom_data(0, Color(BlastDebris.now() - 0.2, 0.0, 0.0, 0.0))
				tmi.custom_aabb = AABB(spot - Vector3(4.0, 4.0, 4.0), Vector3(8.0, 8.0, 8.0))
				tmi.visible = true
	if sliced:
		await CampaignBuild.point(&"fightwarm_debris")
		if not is_instance_valid(holder):
			return


	var fx: ExplosionFX = game.get("_explosions") if not late_on else null
	if fx != null and is_instance_valid(fx) and fx.is_inside_tree():
		count.fx = fx


		TunnelNet.fx_layer_pin = 1
		var deep: = spot - Vector3(0.0, DEEP_M, 0.0)
		var k: = 0
		for b: Array in BURSTS:
			var at: = deep + Vector3(float(k % 4) * 3.0 - 4.5, 0.0, float(k / 4) * 3.0 - 3.0)
			TunnelNet.fx_layer_pin = 1
			fx.blast(at, at.y, float(b[1]), int(b[0]), bool(b[2]))
			TunnelNet.fx_layer_pin = -1
			k += 1
			last[5] += 1
			if sliced:
				await CampaignBuild.point(&"fightwarm_blast")
				if not is_instance_valid(holder) or not is_instance_valid(fx):
					return
		TunnelNet.fx_layer_pin = -1


	var roots: Array[Node] = []
	if not late_on:
		roots = _roots(game)
	for r0 in roots:
		if not UserArgs.args.has("--fightwarm-nowalk"):
			if sliced and not is_instance_valid(r0):
				continue
			_walk(r0, spot, count)
			if sliced:
				await CampaignBuild.point(&"fightwarm_walk")
				if not is_instance_valid(holder):
					return
	last[6] = count.shown.size()
	game.get_tree().process_frame.connect(count.tick)
	holder.set_meta(&"count", count)





static func _roots(game: Game) -> Array[Node]:
	var roots: Array[Node] = []
	for nm in [&"FX", &"BloodMist", &"CannonHitFX"]:
		var r0: = game.get_node_or_null(NodePath(String(nm)))
		if r0 != null:
			roots.append(r0)
	if game.collapse_fx != null and is_instance_valid(game.collapse_fx):
		roots.append(game.collapse_fx)
	for v in game.vehicles:
		if is_instance_valid(v):
			var dfx: = (v as Node).get_node_or_null(^"DamageFX")
			if dfx != null:
				roots.append(dfx)
	return roots








static func late(g: Node) -> void :
	_late(g, false)






static func late_sliced(g: Node) -> void :
	await _late(g, true)


const LATE_BURSTS: = 3
const LATE_SHOWN: = 80


const DRAIN_MS: = 12000










static func drain(tree: SceneTree) -> void :
	_reap()
	await _frame(tree)
	await _frame(tree)
	var id: = WorkerThreadPool.add_task( func() -> void : pass, true, "warm drain")
	_out.append(id)
	var t0: = Time.get_ticks_msec()
	while not WorkerThreadPool.is_task_completed(id) and Time.get_ticks_msec() - t0 < DRAIN_MS:
		await _frame(tree)
	_reap()







static var _out: Array[int] = []



static func _reap() -> void :
	var i: = _out.size() - 1
	while i >= 0:
		if WorkerThreadPool.is_task_completed(_out[i]):
			WorkerThreadPool.wait_for_task_completion(_out[i])
			_out.remove_at(i)
		i -= 1




static func wait_out() -> void :
	for id in _out:
		WorkerThreadPool.wait_for_task_completion(id)
	_out.clear()





static func _frame(tree: SceneTree) -> void :
	if LoadSlices.active:
		await CampaignBuild.next_frame()
	else:
		await tree.process_frame



static func _late(g: Node, sliced: bool) -> void :
	if not enabled or not late_on or not (g is Game) or not g.is_inside_tree() or DisplayServer.get_name() == "headless":
		return
	var game: = g as Game
	if game.arena == null or (game.cfg != null and game.cfg.backdrop):
		return
	var now: = Engine.get_process_frames()
	if _late_game == game.get_instance_id() and _late_frame >= 0 and now - _late_frame < LATE_AGAIN:
		return
	_late_frame = now
	_late_game = game.get_instance_id()
	var pivot: Node3D = game.get("_cam_pivot")
	var cam: = game.get_viewport().get_camera_3d() if game.get_viewport() != null else null
	var focus: = pivot.global_position if pivot != null else Vector3.ZERO
	var holder: = Node3D.new()
	holder.name = "FightWarmLate"
	holder.process_mode = Node.PROCESS_MODE_DISABLED
	(pivot if pivot != null else game).add_child(holder)
	var spot: = focus - Vector3(0.0, UNDER_M, 0.0)
	holder.global_position = spot
	var count: = Count.new()
	count.h = holder
	count.tree = game.get_tree()
	count.left = FRAMES
	count.pipes0 = _pipes()
	count.cam0 = holder.global_position
	last[5] = 0
	var tree: = game.get_tree()
	var fx: ExplosionFX = game.get("_explosions")
	if fx != null and is_instance_valid(fx) and fx.is_inside_tree():
		count.fx = fx

		var away: = ( - cam.global_transform.basis.z).normalized() if cam != null else Vector3.DOWN
		var deep: = focus + away * DEEP_M
		var k: = 0
		for b: Array in BURSTS:
			var at: = deep + Vector3(float(k % 4) * 3.0 - 4.5, 0.0, float(k / 4) * 3.0 - 3.0)
			TunnelNet.fx_layer_pin = 1
			fx.blast(at, at.y, float(b[1]), int(b[0]), bool(b[2]))
			TunnelNet.fx_layer_pin = -1
			k += 1
			last[5] += 1
			if sliced and k % LATE_BURSTS == 0:
				await drain(tree)
				if not is_instance_valid(holder) or not is_instance_valid(fx):
					return
	if sliced:
		await drain(tree)
		if not is_instance_valid(holder):
			return
	if not UserArgs.args.has("--fightwarm-nowalk"):
		var found: Array[GeometryInstance3D] = []
		for r0 in _roots(game):
			found.append_array(_walk_find(r0))
		var n: = 0
		for gi in found:
			if not is_instance_valid(gi):
				continue
			_show(gi, spot, count)
			n += 1
			if sliced and n % LATE_SHOWN == 0:
				await drain(tree)
				if not is_instance_valid(holder):
					return
	last[6] = count.shown.size()
	if sliced:
		await drain(tree)
		if not is_instance_valid(holder):
			return


	last_hull = HullDamageFX.warm(holder, game.vehicles)
	last_spot = spot

	if sliced:
		await drain(tree)
		if not is_instance_valid(holder):
			return
	tree.process_frame.connect(count.tick)
	holder.set_meta(&"count", count)
	if log_on:
		print("[fightwarm] late: %d explosion pictures along the look, %d hidden things shown, %d hulls' damage effects, %d of a burning hull's draws" % [
			int(last[5]), int(last[6]), game.vehicles.size(), last_hull])




static func _walk(r0: Node, spot: Vector3, count: Count) -> void :
	for gi in _walk_find(r0):
		_show(gi, spot, count)




static func _walk_find(r0: Node) -> Array[GeometryInstance3D]:
	var out: Array[GeometryInstance3D] = []
	var stack: Array[Node] = [r0]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Node3D and not (n as Node3D).visible and n != r0:

			if not (n is GeometryInstance3D):
				continue
		for c in n.get_children():
			stack.append(c)
		if not (n is GeometryInstance3D) or n is GPUParticles3D or n is CPUParticles3D:
			continue
		var gi: = n as GeometryInstance3D
		if gi.visible or not gi.is_inside_tree():
			continue
		var par: = gi.get_parent() as Node3D
		if par != null and not par.is_visible_in_tree():
			continue
		if gi is MultiMeshInstance3D:
			var mm: = (gi as MultiMeshInstance3D).multimesh
			if mm == null or mm.instance_count <= 0 or mm.mesh == null:
				continue
		elif gi is MeshInstance3D and (gi as MeshInstance3D).mesh == null:
			continue
		out.append(gi)
	return out




static func _show(gi: GeometryInstance3D, spot: Vector3, count: Count) -> void :
	if gi.visible or not gi.is_inside_tree():
		return
	var batch: = -1
	if gi is MultiMeshInstance3D:
		var mm: = (gi as MultiMeshInstance3D).multimesh
		if mm == null or mm.instance_count <= 0 or mm.mesh == null:
			return
		batch = mm.visible_instance_count
		if batch == 0:
			mm.visible_instance_count = 1
	count.shown.append([gi, false, gi.global_transform, batch, gi.custom_aabb])
	gi.global_position = spot + Vector3(0.0, 0.3, 0.0)

	gi.custom_aabb = AABB(Vector3(-40.0, -40.0, -40.0), Vector3(80.0, 80.0, 80.0))
	gi.visible = true





static func crew_look(f: int) -> int:
	var n: = Faction.looks(f)
	if n <= 1:
		return 0
	var only: = Faction.only_look(f)
	if only >= 0:
		return only
	if Faction.mix_on(f):
		return Faction.crew_look(f)
	var crew: int = Faction.CREW_LOOK[clampi(f, 0, Faction.CREW_LOOK.size() - 1)]
	if crew >= 0 and crew < n:
		return crew
	if not Faction.own_kit(f, 0):
		return 0
	return -1
