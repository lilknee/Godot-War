class_name ManpadsGunner
extends RefCounted





























const MODEL: = "res://Assets/models/verba.glb"

const MISSILES: = 2







const REACH: = 160.0
const REACH_BEFORE: = 190.0
static var old_range: = UserArgs.args.has("--oldmanpadsrange")
const MIN_RANGE: = 26.0






const ROOF_BONUS: = 1.3
const ROOF_MIN_Y: = 2.6
static var old_reach: = UserArgs.args.has("--oldmanpadsreach")
const _ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")

const _ROOF_ROCKETS: = preload("res://scripts/vehicles/roof_rockets.gd")
const LOOK_EVERY: = 0.6


const AIM_FIRE: = 1.95
const AIM: = 2.4

const LAY_PITCH: = deg_to_rad(68.0)
const LAY_YAW: = deg_to_rad(40.0)

const REST: = 2.5


const PAIR_GAP: = 2.2

var man: Soldier = null

var target = null

var locks: = 0
var fired: = 0

var _look_t: = 0.0
var _rest_t: = 0.0
var _ray: = PhysicsRayQueryParameters3D.new()


func _init(s: Soldier) -> void :
	man = s




func tick(delta: float) -> void :


	if man == null or man.dead or man.downed or not AirDefence.enabled or Net.puppet():
		return
	_rest_t = maxf(0.0, _rest_t - delta)
	if man.firing_rpg:
		if _valid(target):
			man.rpg_at = lead(target)
		return
	_look_t -= delta
	if _look_t > 0.0:
		return
	_look_t = LOOK_EVERY * randf_range(0.8, 1.2)
	if man.rockets <= 0 or _rest_t > 0.0 or man.below or AirDefence.stage_hold:
		return
	var v = pick()
	if v == null:
		return


	for m: SamMissile in SamMissile.live:
		if m.team == man.team and m.target == v and m.flying and m.flight_time() < PAIR_GAP:
			return
	for s: Soldier in man.game.soldiers if "soldiers" in man.game else []:
		if s != man and s.team == man.team and s.manpads != null and s.firing_rpg\
		and s.manpads.target == v:
			return


	if man.on_hull and man.carrier != null and is_instance_valid(man.carrier) and man.carrier.get("bay") != null\
	and not _ROOF_ROCKETS.blast_clear(man, man.carrier, lead(v), man.game):
		return
	target = v
	if man.start_rocket(lead(v)):
		locks += 1
		_rest_t = REST


func _valid(v) -> bool:
	return AirTarget.hostile(v, man.team)




func pick() -> Node3D:
	var g = man.game
	if g == null or not ("vehicles" in g):
		return null
	var eye: = man.eye_position()
	var best: Node3D = null
	var best_d: = INF
	var k: = bonus_of(man)
	for v: Node3D in AirTarget.all(g, man.team):
		var d: = man.global_position.distance_to(v.global_position)
		if d > base_for(v) * k or d < MIN_RANGE or d >= best_d:
			continue
		if _sees(eye, v):
			best = v
			best_d = d
	return best



func reach() -> float:
	return reach_of(man)



static func reach_of(s) -> float:
	return base_for(null) * bonus_of(s)



func reach_at(v) -> float:
	return base_for(v) * bonus_of(man)




static func base_for(v) -> float:
	if old_range:
		return REACH_BEFORE
	if v != null and is_instance_valid(v) and v is Vehicle:
		var h = (v as Vehicle).heli
		if h != null and int(h.rockets_max) > 0:
			return float(h.rocket_max)
	return REACH



static func bonus_of(s) -> float:
	if old_reach or s == null or not is_instance_valid(s):
		return 1.0
	if _ROOF_REACH.reach_k(s) > 1.0:
		return ROOF_BONUS
	var p: Vector3 = s.global_position
	if p.y < ROOF_MIN_Y or s.get("on_hull") == true or s.get("carrier") != null:
		return 1.0
	var b = s.get("brain")
	if b != null and b.has_method("_aloft") and b._aloft():
		return ROOF_BONUS
	return 1.0


func _sees(eye: Vector3, v) -> bool:
	var space: = man.get_world_3d().direct_space_state
	_ray.from = eye
	_ray.to = v.air_centre()
	_ray.collision_mask = Soldier.LAYER_WORLD
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true

	var ex: Array[RID] = []
	if man.carrier != null and is_instance_valid(man.carrier):
		ex.append(man.carrier.get_rid())
	_ray.exclude = ex
	var hit: = space.intersect_ray(_ray)
	return hit.is_empty() or hit.get("collider") == v



func lead(v) -> Vector3:
	var at: = SamMissile.aim_on(v, SamMissile.Seeker.IR)
	var tof: = man.global_position.distance_to(at) / 70.0
	return at + AirTarget.velocity(v) * tof






func release(from: Vector3, dir: Vector3, venturi: Vector3) -> bool:
	var g = man.game
	if g == null or not _valid(target):
		return false
	var m: = SamMissile.new()
	g.add_child(m)
	m.launch(g, man, man.team, SamMissile.Type.MANPADS, from, dir, target)
	fired += 1
	fx(g, from, venturi, dir, man.global_position.y)
	if g.has_method("on_sound"):
		g.on_sound(man, from, Game.Sfx.SAM)
	return true





static func fx(g: Node, from: Vector3, venturi: Vector3, dir: Vector3, ground_y: float) -> void :
	BackblastFX.fire(g, from, venturi, dir, ground_y)
