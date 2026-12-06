class_name TunnelDump
extends Node3D







































































const BUILD_WORK: = 90.0
const BUILD_CREW: = 2

const MAX: = 8.0
const INITIAL: = 2.0

const RESERVE: = 3.0

const PORTERS: = 2

const ISSUE_REACH: = 1.9
const WALK: = 1.55
const ROUTE_EVERY: = 1.2
const ARRIVE: = 0.9

const DRAW_T: = 2.6
const DELIVER_T: = 1.7
const IDLE_LOOK: = 2.0



const STUCK_FOR: = 2.5
const STUCK_NEAR: = 1.8
const STUCK_MAX: = 3

const SHELF_W: = 1.6
const SHELF_D: = 0.62
const SHELF_H: = 0.55
const LAMP_COL: = Color(1.0, 0.86, 0.62)

enum Phase{IDLE, TO_SOURCE, DRAW, TO_HATCH_UP, HOIST, DOWN_LADDER, LOAD, TO_DUMP, 
	DELIVER, TO_HATCH_DOWN, UP_LADDER, TO_BARROW}

const PHASE_NAME: = ["IDLE", "TO SOURCE", "DRAW", "TO HATCH", "HOIST", "DOWN", "LOAD", 
	"TO DUMP", "DELIVER", "TO HATCH", "UP", "TO BARROW"]


class Job extends RefCounted:
	var brain: SoldierBrain = null
	var kit: PorterKit = null
	var phase: int = Phase.IDLE
	var carried: = 0

	var source: Node = null
	var source_above: = false
	var hatch: TunnelEntrance = null
	var goal: = Vector3.INF
	var route_t: = 0.0
	var wait_t: = 0.0

	var stuck_t: = 0.0
	var stuck_n: = 0
	var trips: = 0

	var resume: int = Phase.IDLE

var game: Node = null
var net: TunnelNet = null

var trench: TrenchNet = null


var below: = true
var team: = 0
var cell: = Vector2i(-9999, -9999)
var built: = false
var stock: = 0.0
var jobs: Array[Job] = []
var _squad: Squad = null
var _mesh: MeshInstance3D = null
var _crates: Array[Node3D] = []
var _light: OmniLight3D = null
var _anchor: = {}


const EDGE: = preload("res://scripts/logistics/dump_edge_source.gd")
var _edge: Node3D = null

var delivered: = 0.0
var issued: = 0
var hoists: = 0


func setup(g: Node, n: TunnelNet, in_team: int, c: Vector2i) -> void :
	game = g
	net = n
	trench = n.trench if n != null else null
	team = in_team
	cell = c
	_anchor = n.fixture_anchor(c)
	var at: Vector3 = _anchor.at
	global_position = at
	name = "Dump_%d_%d" % [c.x, c.y]





func setup_trench(g: Node, tr: TrenchNet, in_team: int, c: Vector2i, anchor: Dictionary) -> void :
	game = g
	trench = tr
	net = g.get("tunnels") if g != null else null
	below = false
	team = in_team
	cell = c
	_anchor = {"at": anchor.at, "dir": anchor.dir}
	global_position = _anchor.at
	name = "TrenchDump_%d_%d" % [c.x, c.y]




func issue_point(_from: Vector3) -> Vector3:
	var dir: Vector3 = _anchor.dir
	return global_position - dir * 1.05


func issue_gap(p: Vector3) -> float:
	var ip: = issue_point(p)
	return Vector2(p.x - ip.x, p.z - ip.z).length() - 0.35


func can_issue() -> bool:
	return built and stock >= 1.0


func issue() -> bool:
	if not can_issue():
		return false
	stock -= 1.0
	issued += 1
	_refresh_stack()
	return true


func deliver(n: float) -> void :
	stock = clampf(stock + n, 0.0, MAX)
	delivered += n
	_refresh_stack()



func wants() -> bool:
	return built and stock <= MAX - float(Barrow.CAPACITY)




func squad() -> Squad:
	if _squad == null or not is_instance_valid(_squad):
		_squad = Squad.new()
		_squad.name = "PorterSection"
		_squad.team = team
		_squad.game = game
		_squad.medical = true
		_squad.objective = global_position
		add_child(_squad)
	return _squad






func raise() -> void :
	if built:
		return
	built = true
	_build_meshes()
	stock = INITIAL
	_refresh_stack()
	if not Net.puppet() and game != null and game.has_method("spawn_porter"):
		for i in PORTERS:
			var b = game.spawn_porter(self, i)
			if b != null:
				take_man(b)




func take_man(brain: SoldierBrain) -> void :
	if brain == null:
		return
	brain.lend_body()
	var job: = Job.new()
	job.brain = brain
	var kit: = PorterKit.new()
	kit.team = team
	kit.porter = brain.body
	game.add_child(kit)
	if game.get("porter_kits") != null:
		game.porter_kits.append(kit)
	job.kit = kit
	jobs.append(job)


func _build_meshes() -> void :
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var dir: Vector3 = _anchor.dir
	var across: = Vector3( - dir.z, 0.0, dir.x)
	var basis: = Basis(across, Vector3.UP, - dir)
	var timber: = TunnelNet.COL_TIMBER


	var draw_layer: int = TunnelNet.LAYER if below else 1
	var shadow: = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if below\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var mat: Material = null
	if below:
		mat = net.material() if net != null else null
	elif trench != null:
		mat = trench.material()

	for sx in [ - SHELF_W * 0.5 + 0.12, SHELF_W * 0.5 - 0.12]:
		for sz in [ - SHELF_D * 0.5 + 0.06, SHELF_D * 0.5 - 0.06]:
			TunnelNet.push_box(v, n, cl, Vector3(sx, SHELF_H * 0.5, sz), Vector3(0.07, SHELF_H, 0.07), 
				timber * 0.9, TrenchNet.KIND_TIMBER, basis)
	for sz in [ - SHELF_D * 0.5 + 0.15, SHELF_D * 0.5 - 0.15]:
		TunnelNet.push_box(v, n, cl, Vector3(0.0, SHELF_H + 0.02, sz), Vector3(SHELF_W, 0.04, 0.26), 
			timber, TrenchNet.KIND_TIMBER, basis)


	TunnelNet.push_box(v, n, cl, Vector3(0.0, 1.45, SHELF_D * 0.5 + 0.3), Vector3(0.7, 0.28, 0.03), 
		Color(0.36, 0.33, 0.27), TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(0.0, 1.45, SHELF_D * 0.5 + 0.315), Vector3(0.52, 0.1, 0.01), 
		Color(0.42, 0.1, 0.08), TrenchNet.KIND_TIMBER, basis)

	TunnelNet.push_box(v, n, cl, Vector3(SHELF_W * 0.5 + 0.25, 0.17, 0.0), Vector3(0.18, 0.34, 0.34), 
		Color(0.3, 0.33, 0.24), TrenchNet.KIND_TIMBER, basis)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_mesh = MeshInstance3D.new()
	_mesh.name = "Shelf"
	_mesh.mesh = am
	_mesh.material_override = mat
	_mesh.layers = draw_layer
	_mesh.cast_shadow = shadow
	add_child(_mesh)



	var k: = 0
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(cell)
	for layer in 2:
		for sx in [-0.5, 0.0, 0.5]:
			for sz in [-0.17, 0.17]:
				if k >= int(MAX):
					break


				var real: = AmmoCrate.dress(team, Barrow.CRATE_SIZE)
				if real != null:
					real.name = "Crate%d" % k
					var tw: = Basis(Vector3.UP, rng.randf_range(-0.14, 0.14))
					real.transform = Transform3D(basis * tw, basis * Vector3(
						sx + rng.randf_range(-0.02, 0.02), SHELF_H + 0.04 + float(layer)
						* (Barrow.CRATE_SIZE.y + 0.03), sz))
					for mi in real.find_children("*", "MeshInstance3D", true, false):
						(mi as MeshInstance3D).layers = draw_layer
						(mi as MeshInstance3D).cast_shadow = shadow
					add_child(real)
					_crates.append(real)
					k += 1
					continue
				var c: = MeshInstance3D.new()
				c.name = "Crate%d" % k
				var bm: = BoxMesh.new()
				bm.size = Barrow.CRATE_SIZE
				c.mesh = bm
				c.material_override = Barrow._crate_material()
				var skew: = Basis(Vector3.UP, rng.randf_range(-0.14, 0.14))
				c.transform = Transform3D(basis * skew, basis * Vector3(sx + rng.randf_range(-0.02, 0.02), 
					SHELF_H + 0.04 + Barrow.CRATE_SIZE.y * 0.5 + float(layer) * (Barrow.CRATE_SIZE.y + 0.03), sz))
				c.layers = draw_layer
				c.cast_shadow = shadow
				var lid: = MeshInstance3D.new()
				var lm: = BoxMesh.new()
				lm.size = Vector3(Barrow.CRATE_SIZE.x + 0.02, 0.04, Barrow.CRATE_SIZE.z + 0.02)
				lid.mesh = lm
				lid.material_override = Barrow._lid_material(team)
				lid.position = Vector3(0.0, Barrow.CRATE_SIZE.y * 0.5 + 0.01, 0.0)
				lid.layers = draw_layer
				c.add_child(lid)
				add_child(c)
				_crates.append(c)
				k += 1

	if not below:
		return


	_light = OmniLight3D.new()
	_light.name = "Light"
	_light.set_script(TunnelNet.DOUSED)
	_light.light_color = LAMP_COL
	_light.light_energy = 1.5
	_light.omni_range = 4.8
	_light.omni_attenuation = 1.3
	_light.shadow_enabled = false
	_light.light_cull_mask = TunnelNet.LAYER
	_light.layers = TunnelNet.LAYER
	_light.position = Vector3(0.0, TunnelNet.WALL_H - 0.45, 0.0) - dir * 0.3
	add_child(_light)
	if net != null:
		net.register_light(_light)


func _refresh_stack() -> void :
	var show: = int(ceil(stock - 0.001))
	for k in _crates.size():
		_crates[k].visible = k < show




func _physics_process(delta: float) -> void :
	if Net.puppet() or not built or game == null or jobs.is_empty():
		return
	var prof: bool = game.has_method("_prof_begin")
	var t0: int = game._prof_begin() if prof else 0
	for job in jobs:
		_tick_job(job, delta)
	if prof:
		game._prof_end(&"tunnel_dump", t0)


func _tick_job(job: Job, delta: float) -> void :
	var m: = job.brain
	if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
		return
	var s: Soldier = m.body
	if s.dead or s.downed:


		if m.suspended:
			m.suspended = false
		if job.kit != null and is_instance_valid(job.kit):
			job.kit.park()
		return
	if not m.suspended:
		m.lend_body()


	_place_kit(job, s)
	match job.phase:
		Phase.IDLE:
			_tick_idle(job, s, delta)
		Phase.TO_SOURCE:
			if not _source_ok(job):
				job.phase = Phase.IDLE
				job.wait_t = IDLE_LOOK
				return
			if _arrive(job, s, job.source.issue_point(s.global_position), delta, ISSUE_REACH):
				job.phase = Phase.DRAW
				job.wait_t = DRAW_T
				_stop(s)
				s.face(job.source.global_position - s.global_position)
		Phase.DRAW:
			job.wait_t -= delta
			if job.wait_t <= 0.0:
				var got: = 0
				if _source_ok(job):
					for i in Barrow.CAPACITY:
						if job.source.issue():
							got += 1
				if got == 0:
					job.phase = Phase.IDLE
					job.wait_t = IDLE_LOOK
					return
				job.carried = got
				var held: = job.kit.held()
				if held != null:
					held.crates = got
				if job.source_above:
					job.hatch = _hatch_for(s.global_position)
					if job.hatch == null:
						job.phase = Phase.IDLE
						return
					job.phase = Phase.TO_HATCH_UP
				else:
					job.phase = Phase.TO_DUMP
				if game.get("audio") != null:
					game.audio.play("crate", s.global_position, 1.0, -4.0)
		Phase.TO_HATCH_UP:
			if job.hatch == null or not is_instance_valid(job.hatch) or not job.hatch.built:
				job.hatch = _hatch_for(s.global_position)
				if job.hatch == null:
					job.phase = Phase.IDLE
					return
			if _arrive(job, s, _rim_point(job.hatch), delta, 0.7):
				_stop(s)
				job.kit.park()
				job.kit.begin_hoist(job.hatch.global_position, job.carried)
				job.phase = Phase.HOIST
				job.wait_t = PorterKit.HOIST_T
				hoists += 1
				s.face(job.hatch.global_position - s.global_position)
				s.set_stance(1.0)
		Phase.HOIST:
			job.wait_t -= delta
			job.kit.hoist_u = 1.0 - clampf(job.wait_t / PorterKit.HOIST_T, 0.0, 1.0)
			if job.wait_t <= 0.0:
				job.kit.hoist_u = 1.0
				s.set_stance(0.0)
				job.phase = Phase.DOWN_LADDER
				if game.get("audio") != null:
					game.audio.play("crate", job.hatch.ladder_foot(), 0.9, -6.0)
		Phase.DOWN_LADDER:
			if _arrive(job, s, job.hatch.floor_point(), delta, 1.1) and s.below:
				_stop(s)
				job.phase = Phase.LOAD
				job.wait_t = PorterKit.LOAD_T
				s.face(job.kit.hoist_at - s.global_position)
		Phase.LOAD:
			job.wait_t -= delta
			if job.wait_t <= 0.0:
				job.kit.end_hoist()
				job.phase = Phase.TO_DUMP
		Phase.TO_DUMP:
			if _arrive(job, s, issue_point(s.global_position), delta, ISSUE_REACH):
				_stop(s)
				s.face(global_position - s.global_position)
				job.phase = Phase.DELIVER
				job.wait_t = DELIVER_T
		Phase.DELIVER:
			job.wait_t -= delta
			if job.wait_t <= 0.0:
				deliver(float(job.carried))
				job.carried = 0
				job.trips += 1
				var held2: = job.kit.held()
				if held2 != null:
					held2.crates = 0
				if game.get("audio") != null:
					game.audio.play("crate", global_position, 1.0, -4.0)
				if job.source_above and job.hatch != null and is_instance_valid(job.hatch):
					job.phase = Phase.TO_HATCH_DOWN
				else:
					job.phase = Phase.IDLE
		Phase.TO_HATCH_DOWN:
			if job.hatch == null or not is_instance_valid(job.hatch) or not job.hatch.built:
				job.phase = Phase.IDLE
				return

			if _arrive(job, s, _rim_point(job.hatch), delta, 0.9) and not s.below:
				_stop(s)
				job.phase = Phase.IDLE
				job.wait_t = 0.0
		Phase.TO_BARROW:


			pass
		_:
			job.phase = Phase.IDLE




func _tick_idle(job: Job, s: Soldier, delta: float) -> void :
	job.wait_t -= delta
	if job.wait_t > 0.0:
		return
	job.wait_t = IDLE_LOOK
	if not wants():
		return
	var src: = _pick_source(s)
	if src == null:
		return
	job.source = src



	job.source_above = below and not (src is TunnelDump and src.below)
	job.phase = Phase.TO_SOURCE
	job.route_t = 0.0






func _pick_source(s: Soldier) -> Node:
	if not below:
		return _pick_surface_source()
	var best: Node = null
	var best_cost: = INF
	var dist: Dictionary = net._distances_from(cell)
	if game.supply != null:
		for f in game.supply.fobs:
			if not is_instance_valid(f) or f.team != team or not f.can_issue():
				continue



			if f.ammo < float(Barrow.CAPACITY) + AmmoTruck.LOAD_KEEP:
				continue
			var e: TunnelEntrance = net.entrance_for(cell, f.global_position)
			if e == null:
				continue
			var cost: float = float(dist.get(e.cell, 999)) * TunnelNet.CELL\
			+ Vector2(e.global_position.x - f.global_position.x, 
				e.global_position.z - f.global_position.z).length()
			if cost < best_cost:
				best_cost = cost
				best = f
	for d in net.dumps_of(team):
		if d == self or d.stock < RESERVE + float(Barrow.CAPACITY):
			continue
		if not dist.has(d.cell):
			continue
		var cost2: float = float(dist[d.cell]) * TunnelNet.CELL
		if cost2 < best_cost:
			best_cost = cost2
			best = d



	if trench != null:
		for td in trench.dumps_of(team):
			if td.stock < RESERVE + float(Barrow.CAPACITY):
				continue
			var e2: TunnelEntrance = net.entrance_for(cell, td.global_position)
			if e2 == null:
				continue
			var cost3: float = float(dist.get(e2.cell, 999)) * TunnelNet.CELL\
			+ Vector2(e2.global_position.x - td.global_position.x, 
				e2.global_position.z - td.global_position.z).length()
			if cost3 < best_cost:
				best_cost = cost3
				best = td
	return best





func _pick_surface_source() -> Node:
	var best: Node = null
	var best_cost: = INF
	var here: = global_position
	if game.supply != null:
		for f in game.supply.fobs:
			if not is_instance_valid(f) or f.team != team or not f.can_issue():
				continue
			if f.ammo < float(Barrow.CAPACITY) + AmmoTruck.LOAD_KEEP:
				continue
			var cost: = Vector2(f.global_position.x - here.x, f.global_position.z - here.z).length()
			if cost < best_cost:
				best_cost = cost
				best = f
	if trench != null:
		for d in trench.dumps_of(team):
			if d == self or d.stock < RESERVE + float(Barrow.CAPACITY):
				continue
			var cost2: = Vector2(d.global_position.x - here.x, d.global_position.z - here.z).length()
			if cost2 < best_cost:
				best_cost = cost2
				best = d
	if best == null:
		best = _edge_source()
	return best




func _edge_source() -> Node:
	if not EDGE.enabled:
		return null
	if _edge == null or not is_instance_valid(_edge):
		_edge = EDGE.new()
		_edge.name = "Stores"
		add_child(_edge)
	return _edge if _edge.aim(game, team, global_position) else null


func _source_ok(job: Job) -> bool:
	var src: = job.source
	if src == null or not is_instance_valid(src):
		return false
	if src is TunnelDump:
		return src.built and src.stock >= 1.0
	return src.can_issue()




func _hatch_for(near: Vector3) -> TunnelEntrance:
	return net.entrance_for(cell, near)




func _rim_point(h: TunnelEntrance) -> Vector3:
	return h.rim_point()





func _place_kit(job: Job, s: Soldier) -> void :
	var kit: = job.kit
	if kit == null or not is_instance_valid(kit):
		return


	if s.traversing_ladder() or job.phase == Phase.HOIST\
	or (job.phase == Phase.DOWN_LADDER and not s.below):
		if kit.hand != PorterKit.Hand.NONE:
			kit.park()
		return
	var want: int = PorterKit.Hand.DOWN if s.below else PorterKit.Hand.UP
	if kit.hand == want:
		return
	var b: Barrow = kit.down if want == PorterKit.Hand.DOWN else kit.up
	if b.mode == Barrow.Mode.HIDDEN:
		b.lay(Transform3D(s.global_transform.basis, s.global_position))


	var d: = Vector2(b.rest.origin.x - s.global_position.x, b.rest.origin.z - s.global_position.z).length()
	if d > 2.6:


		if job.phase != Phase.TO_BARROW:
			job.resume = job.phase
			job.phase = Phase.TO_BARROW
			job.goal = Vector3.INF
		if _arrive(job, s, b.rest.origin, game.get_physics_process_delta_time(), 2.0):
			kit.take(want)
			job.phase = job.resume
			job.goal = Vector3.INF
		return
	kit.take(want)
	if job.phase == Phase.TO_BARROW:
		job.phase = job.resume
		job.goal = Vector3.INF





func _arrive(job: Job, s: Soldier, to: Vector3, delta: float, reach: float) -> bool:








	if not below and trench != null and to.y > -0.5 and trench.contains_point(to):
		if trench.runs != null:
			var mid: Vector2 = trench.runs.ridge_point(Vector2(to.x, to.z), 1.6)
			if mid != Vector2.INF:
				to = Vector3(mid.x, to.y, mid.y)
		to.y = - TrenchNet.DEPTH
	var flat: = Vector2(s.global_position.x - to.x, s.global_position.z - to.z).length()
	var same_storey: bool = (s.global_position.y < TunnelNet.BELOW_Y) == (to.y < TunnelNet.BELOW_Y)
	if flat <= reach and same_storey and not s.traversing_ladder():
		job.goal = Vector3.INF
		job.stuck_t = 0.0
		job.stuck_n = 0
		return true
	if s.traversing_ladder():
		return false




	var still: bool = s.is_moving() and not s.traversing_trench()\
	and Vector2(s.velocity.x, s.velocity.z).length_squared() < 0.0025
	job.stuck_t = job.stuck_t + delta if still else 0.0
	if job.stuck_t > STUCK_FOR:
		job.stuck_t = 0.0
		job.stuck_n += 1
		if flat <= reach * STUCK_NEAR and same_storey:
			job.goal = Vector3.INF
			job.stuck_n = 0
			return true
		s.halt()
		job.goal = Vector3.INF
		if job.stuck_n >= STUCK_MAX:
			job.stuck_n = 0
			job.phase = Phase.TO_DUMP if job.carried > 0 and job.phase != Phase.TO_DUMP else Phase.IDLE
			job.wait_t = IDLE_LOOK
			return false
	job.route_t -= delta
	if job.goal.distance_to(to) > 0.6 or job.route_t <= 0.0 or not s.is_moving():
		job.route_t = ROUTE_EVERY
		job.goal = to
		job.brain.errand_path(to, WALK)
	return false


func _stop(s: Soldier) -> void :
	if s.is_moving():
		s.halt()



func shutdown() -> void :
	for job in jobs:
		if job.kit != null and is_instance_valid(job.kit):
			job.kit.shutdown()
			if game != null and game.get("porter_kits") != null:
				game.porter_kits.erase(job.kit)
			job.kit.queue_free()
	jobs.clear()



func words() -> String:
	var out: = "%s %d/%d" % ["dump" if below else "trench dump", int(stock), int(MAX)]
	for job in jobs:
		out += " | %s %d" % [PHASE_NAME[job.phase], job.carried]
	return out
