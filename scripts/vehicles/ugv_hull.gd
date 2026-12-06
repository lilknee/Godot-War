class_name UgvHull
extends RefCounted








































static var enabled: bool = not UserArgs.args.has("--nougv")

const HUNT: = preload("res://scripts/vehicles/ugv_hunt.gd")
static var cook_on: bool = not UserArgs.args.has("--nougvcook")
static var lamp_on: bool = not UserArgs.args.has("--nougvlamp")

static var log_on: bool = UserArgs.args.has("--log")






const RIDE: = {
	&"axles": [-0.358, 0.363], &"half": 0.58, &"pivot": Vector3(0.0, 0.3, 0.0), 
	&"roll_y": 0.22, &"hz": Vector3(3.4, 2.9, 2.6), &"zeta": Vector3(0.2, 0.22, 0.22), 
	&"full": 2.2, &"road": 1.7, &"squat": 0.02, &"dive": 0.026, &"lean": 0.016, 
	&"max": Vector3(0.045, 0.11, 0.1)}






const AIM_Y: = 0.49


const CLEARANCE: = 0.16
static var old_box: bool = UserArgs.args.has("--oldugvbox")

const CENTRE_Y: = 0.64







const SIZE_K: = 2.0
const BLAST_SIZE: = TosRocket.BLAST_SIZE * SIZE_K
const LETHAL: = TosRocket.T_LETHAL * SIZE_K
const BLAST: = TosRocket.T_BLAST * SIZE_K
const DAMAGE: = TosRocket.T_DAMAGE * SIZE_K
const ARMOUR: = TosRocket.T_ARMOUR * SIZE_K
const CARVE_SIZE: = TosRocket.CARVE_SIZE * SIZE_K
const SOUND_DB: = TosRocket.SOUND_DB + 1.5
const KICK: = TosRocket.KICK * SIZE_K



const DEATH_K: = 0.7
const DEATH_SIZE: = BLAST_SIZE * DEATH_K

const DEATH_DELAY: = 0.14




const ROUND_HITS: = 5.0


const LAMP_AT: = Vector3(0.035, 0.012, 0.0)
const LAMP_R: = 0.016
const LAMP_EVERY: = 1.1
const LAMP_ON: = 0.16


const PENNANT: = Vector3(0.006, 0.075, 0.16)
const PENNANT_AT: = Vector3(0.0, 0.47, 0.085)

var v: Vehicle = null

var hunt: HUNT = null
var _lamp: MeshInstance3D = null
var _lit: = false
var _phase: = 0.0

var blown: = false
static var _lamp_mat: StandardMaterial3D = null
static var _lamp_mesh: SphereMesh = null


static var detonations: = 0
static var cookoffs: = 0
static var vanished: = 0


static var blasts_drawn: = 0
static var deaths_drawn: = 0

static var last_blast: Array = []



static var live: Array = []

static var rounds_taken: = 0


static func is_kind(k: int) -> bool:
	return k == Vehicle.Kind.UGV


static func _gone(hull) -> void :
	live.erase(hull)




static func round_hit(hull: Vehicle, worth: float, from: Vector3, by: Node) -> void :
	if hull == null or not is_instance_valid(hull) or hull.dead or hull.net_puppet or worth <= 0.0:
		return
	if SandboxTest.on and SandboxTest.guarded(hull):
		return
	rounds_taken += 1
	hull.hp -= hull.max_hp() / ROUND_HITS * worth
	if by != null and is_instance_valid(by):
		hull.hit_by = by
		hull.hit_by_ms = SimClock.ms()
	if hull.hp > 0.0:
		return
	if log_on:
		print("[ugv] SHOT %s side %d at %s by %s" % [String(hull.name), hull.team, _where(hull.global_position), 
			String(by.name) if by != null and is_instance_valid(by) else "?"])
	hull._knocked_out(from)



func setup(hull: Vehicle, model: Node3D) -> void :
	v = hull
	if not hull.net_puppet:
		hunt = HUNT.new(hull)
	if not live.has(hull):
		live.append(hull)

	if not hull.tree_exiting.is_connected(_gone):
		hull.tree_exiting.connect(_gone.bind(hull))
	var whip: = _part(model, "AerialC")
	if whip != null:
		_build_lamp(whip)
	_phase = randf() * LAMP_EVERY



static func _part(model: Node3D, nm: String) -> Node3D:
	var n: = model.get_node_or_null("Sprung/" + nm) as Node3D
	if n == null:
		n = model.get_node_or_null(nm) as Node3D
	return n


func _build_lamp(whip: Node3D) -> void :
	if not lamp_on:
		return
	if _lamp_mat == null:
		_lamp_mat = StandardMaterial3D.new()
		_lamp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_lamp_mat.albedo_color = Color(1.0, 0.16, 0.1)
		_lamp_mesh = SphereMesh.new()
		_lamp_mesh.radius = LAMP_R
		_lamp_mesh.height = LAMP_R * 2.0
		_lamp_mesh.radial_segments = 8
		_lamp_mesh.rings = 4
	_lamp = MeshInstance3D.new()
	_lamp.name = "LinkLamp"
	_lamp.mesh = _lamp_mesh
	_lamp.material_override = _lamp_mat
	_lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lamp.position = LAMP_AT
	_lamp.visible = false
	whip.add_child(_lamp)




static func mark(hull: Vehicle, mat: Material, painted: Node3D) -> void :
	var whip: = _part(painted, "AerialC")
	if whip == null:
		whip = _part(hull, "AerialC")
	if whip == null:
		return
	hull._mark_plate(whip, Vehicle._shared_mark_mesh(PENNANT), mat, PENNANT_AT)



func tick(delta: float) -> void :
	if _lamp != null:
		_phase = fposmod(_phase + delta, LAMP_EVERY)
		var on: = _phase < LAMP_ON and not v.dead
		if on != _lit:
			_lit = on
			_lamp.visible = on
	if hunt != null and not v.dead and HUNT.drives(v):
		hunt.tick(delta)






static func detonate(hull: Vehicle) -> bool:
	if hull == null or not is_instance_valid(hull) or hull.dead or not is_kind(hull.kind) or hull.net_puppet:
		return false
	if hull.ugv != null:
		hull.ugv.blown = true
	else:
		hull.set_meta(&"ugv_blown", true)
	detonations += 1
	PlayLog.note("UGV", "DETONATE  %s of side %d at %s" % [String(hull.name), hull.team, _where(hull.global_position)])
	if log_on:
		print("[ugv] DETONATE %s side %d at %s (%d this match)" % [String(hull.name), hull.team, 
			_where(hull.global_position), detonations])


	hull.hp = 0.0
	hull._knocked_out(hull.global_position)
	return true


static func _where(p: Vector3) -> String:
	return "(%d, %d)" % [roundi(p.x), roundi(p.z)]



static func was_blown(hull: Vehicle) -> bool:
	if hull.ugv != null:
		return hull.ugv.blown
	return bool(hull.get_meta(&"ugv_blown", false))






static func burn(hull: Vehicle, net: Dictionary) -> bool:
	live.erase(hull)
	var host: = net.is_empty() and not hull.net_puppet
	var full: = was_blown(hull) or bool(net.get("ugv_blown", false))
	if not full and not cook_on:
		return false
	hull.cooked = true
	hull.visible = false
	hull.collision_layer = 0
	hull.collision_mask = 0
	if hull.cover != null and is_instance_valid(hull.cover):
		hull.cover.detach(hull)
	vanished += 1
	var g: Node = hull.game
	if not host or g == null:
		return true
	if g.has_method("expire_wreck"):
		g.call_deferred("expire_wreck", hull)
	var centre: = hull.global_position + Vector3.UP * CENTRE_Y
	var team: = hull.team
	var k: = 1.0 if full else DEATH_K
	if not full:
		cookoffs += 1
		if log_on:
			print("[ugv] KILLED %s side %d at %s: its bombs go up at %.1f" % [String(hull.name), hull.team, 
				_where(hull.global_position), DEATH_K])


	var delay: = 0.0 if full else DEATH_DELAY

	var gen: = Game.match_gen
	g.get_tree().create_timer(delay, false, true).timeout.connect( func() -> void :
		if is_instance_valid(g) and (Game.match_gen == gen or Game.old_restart_clear):
			go_off(g, centre, team, k))
	return true




static func go_off(g: Node, centre: Vector3, team: int, k: float) -> void :
	last_blast = [centre, k]
	var size: = BLAST_SIZE if k >= 0.999 else BLAST_SIZE * k
	if g.has_method("on_explosion"):
		g.on_explosion(centre, team, Vector3.UP, size, ExplosionFX.Kind.AIR_BOMB, SOUND_DB)
	if g.has_method("apply_blast"):
		g.apply_blast(centre, team, null, LETHAL * k, BLAST * k, DAMAGE * k, ARMOUR * k, 
			null, Soldier.FLING_BOMB)
	if g.has_method("kick_camera"):
		g.kick_camera(centre, KICK * k)



static func drawn(size: float) -> void :
	blasts_drawn += 1
	if absf(size - DEATH_SIZE) < 0.005:
		deaths_drawn += 1





static func carve_k(kind: int, size: float) -> float:
	if kind != ExplosionFX.Kind.AIR_BOMB:
		return 0.0
	if absf(size - BLAST_SIZE) < 0.005 or absf(size - DEATH_SIZE) < 0.005:
		return CARVE_SIZE / BLAST_SIZE
	return 0.0




static func spares_friends(hull: Vehicle, men: Array, margin: = 6.0) -> bool:
	var at: = hull.global_position
	var r: = LETHAL + margin
	for s in men:
		if s == null or not is_instance_valid(s) or s.dead or s.team != hull.team:
			continue
		if s.stowed():
			continue
		if (s.global_position - at).length() < r:
			return false
	return true
