class_name JeepHull
extends RefCounted





































static var enabled: bool = not UserArgs.args.has("--nojeep")
static var team_on: bool = not UserArgs.args.has("--nojeepteam")
static var smoke_on: bool = not UserArgs.args.has("--nojeepsmoke")




const TEAM: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.RIFLEMAN]




const CHAIR: = Vector4(0.4, 0.62, 0.03, deg_to_rad(5.0))







const RIDE: = {
	&"axles": [-1.498, 1.172], &"half": 0.82, &"pivot": Vector3(0.0, 0.94, -0.14), 
	&"roll_y": 0.6, &"hz": Vector3(2.05, 1.7, 1.55), &"zeta": Vector3(0.2, 0.22, 0.2), 
	&"full": 3.2, &"road": 1.45, &"squat": 0.009, &"dive": 0.014, &"lean": 0.0105, 
	&"max": Vector3(0.13, 0.095, 0.1)}



const DRIVER_AT: = Vector3(0.0, -0.314, 0.08)


const STEER_TURNS: = 4.0
const STEER_STOP: = deg_to_rad(135.0)


const GRIP_R: = 0.21
const GRIP_ANGLE: = deg_to_rad(58.0)






const SMOKE_EVERY: = Vector2(0.32, 0.045)
const SMOKE_SIZE: = Vector2(0.75, 1.65)
const SMOKE_LIFE: = Vector2(1.8, 1.3)
const SMOKE_ALPHA: = Vector2(0.14, 0.38)
const SMOKE_PUSH: = Vector2(1.1, 3.4)
const SMOKE_IDLE: = Color(0.37, 0.37, 0.39, 0.0)
const SMOKE_HARD: = Color(0.16, 0.16, 0.17, 0.0)
const SMOKE_SNOW: = Color(0.64, 0.66, 0.7, 0.0)
const SNOW_LIFE: = 1.5
const SNOW_ALPHA: = 1.15
const KICK: = 3
const KICK_ACCEL: = 3.0
const KICK_SLOW: = 2.5

var v: Vehicle = null

var driver: Soldier = null
var _seat: Node3D = null


var _wheel: Node3D = null
var _wheel_rest: = Transform3D.IDENTITY
var _turns: = false
var _axis: = Vector3.BACK
var _grip_l: Node3D = null
var _grip_r: Node3D = null

var _pipe: Node3D = null
var _smoke_t: = 0.0
var _kicked: = false

static var puffs: = 0
static var turned: = 0.0


static func is_kind(k: int) -> bool:
	return k == Vehicle.Kind.JEEP




func setup(hull: Vehicle, model: Node3D) -> void :
	v = hull
	_find_parts(model)
	_build_driver()



	call_deferred("_push_driver")


func _find_parts(model: Node3D) -> void :
	_seat = _part(model, "SeatL")
	_pipe = _part(model, "Exhaust")
	_wheel = _part(model, "SteeringWheel")
	_turns = _wheel != null
	if _wheel == null:
		_wheel = _part(model, "Steer")
	if _wheel != null:
		_wheel_rest = _wheel.transform
		_grip_l = _wheel.get_node_or_null("GripL") as Node3D
		_grip_r = _wheel.get_node_or_null("GripR") as Node3D

		var ax: = _wheel.get_node_or_null("Axis") as Node3D
		if ax != null and ax.position.length_squared() > 1e-06:
			_axis = ax.position.normalized()



static func _part(model: Node3D, nm: String) -> Node3D:
	var n: = model.get_node_or_null("Sprung/" + nm) as Node3D
	if n == null:
		n = model.get_node_or_null(nm) as Node3D
	return n




func _build_driver() -> void :
	var g = v.game
	if _seat == null or not (g is Game) or g._model == null or g._anims == null:
		return
	var man: = Soldier.new()
	man.name = "JeepDriver"
	_seat.add_child(man)
	var f: = Game.faction_of(v.team)
	var look: = Faction.crew_look(f)
	if look < 0:
		look = Faction.look_for_name(f, String(v.name) + "Driver")
	man.look = look
	man.setup(g.model_for(v.team, look), g.anims_for(v.team, look), v.team, g, 
		SoldierClass.make(SoldierClass.Kind.CREW))
	man.position = DRIVER_AT
	man.carrier = v
	man.on_hull = true
	man.collision_layer = 0
	man.collision_mask = 0
	for shape in man.find_children("*", "CollisionShape3D", true, false):
		(shape as CollisionShape3D).disabled = true
	man.set_weapon_hidden(true)
	man.stop_aiming()
	driver = man





func _push_driver() -> void :
	if _wheel == null:
		return
	var turn: = clampf( - v._steer * STEER_TURNS, - STEER_STOP, STEER_STOP)
	if _turns:
		_wheel.transform = _wheel_rest * Transform3D(Basis(_axis, turn), Vector3.ZERO)
		turned = maxf(turned, absf(turn))
	if driver == null or not is_instance_valid(driver) or driver._pose == null:
		return


	var there: bool = v.crew == null or v.crew.has(VehicleCrew.DRIVER)
	if driver.visible != there:
		driver.visible = there
	if not there:
		return
	var pose: = driver._pose
	var skel: = pose.get_skeleton()
	if skel == null:
		return
	var wx: = _wheel.global_transform
	var hl: Vector3
	var hr: Vector3
	if _grip_l != null and _grip_r != null:
		hl = _grip_l.global_position
		hr = _grip_r.global_position
	else:

		var b: = wx.basis.orthonormalized() * Basis(Vector3.BACK, 0.0 if _turns else turn)
		hl = wx.origin + b * Vector3( - sin(GRIP_ANGLE) * GRIP_R, cos(GRIP_ANGLE) * GRIP_R, 0.0)
		hr = wx.origin + b * Vector3(sin(GRIP_ANGLE) * GRIP_R, cos(GRIP_ANGLE) * GRIP_R, 0.0)
	var fwd: = - v.global_transform.basis.z
	driver.desired_facing = fwd
	var inv: = skel.global_transform.affine_inverse()
	pose.gun_w = 1.0
	pose.gun_stand = false
	pose.gun_grips = [inv * hl, inv * hr]
	pose.gun_mid = inv * wx.origin

	pose.gun_look = inv * (wx.origin + fwd * 14.0 + Vector3.UP * 0.2)
	pose.gun_shake = 0.0







func tick(delta: float) -> void :
	if v == null or v.dead:
		return
	_push_driver()
	_tick_smoke(delta)



func hull_dead() -> void :
	if driver != null and is_instance_valid(driver):
		driver.visible = false




func _tick_smoke(delta: float) -> void :
	if not smoke_on or _pipe == null or v.game == null or not v.game.has_method("_puff_batch"):
		return
	_smoke_t -= delta
	if _smoke_t > 0.0:
		return

	var top: = maxf(v.top_speed(), 0.1)
	var work: = clampf(absf(v._ride_v) / top, 0.0, 1.0) * 0.5\
	+ clampf(v._ride_a / float(Vehicle.ACCEL[v.kind]), 0.0, 1.0) * 0.8
	work = clampf(work, 0.0, 1.0)
	_smoke_t = lerpf(SMOKE_EVERY.x, SMOKE_EVERY.y, work) * randf_range(0.8, 1.25)

	var n: = 1
	if v._ride_a > KICK_ACCEL and absf(v._ride_v) < KICK_SLOW and not _kicked:
		n = KICK
		work = 1.0
		_kicked = true
	elif absf(v._ride_v) > KICK_SLOW * 2.0 or v._ride_a < 0.5:
		_kicked = false
	for _k in n:
		_puff(work)


func _puff(work: float) -> void :
	var g = v.game
	var snow: bool = g.cfg != null and g.cfg.style == MatchConfig.Style.SNOW
	var at: = _pipe.global_position + Vector3(randf_range(-0.04, 0.04), 0.0, randf_range(-0.04, 0.04))
	var back: = v.global_transform.basis.z
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 0.001 else Vector3.BACK
	var side: = Vector3( - back.z, 0.0, back.x)
	var size: = lerpf(SMOKE_SIZE.x, SMOKE_SIZE.y, work) * randf_range(0.85, 1.15)
	var life: = lerpf(SMOKE_LIFE.x, SMOKE_LIFE.y, work) * randf_range(0.85, 1.15)
	var alpha: = lerpf(SMOKE_ALPHA.x, SMOKE_ALPHA.y, work)
	var tint: = SMOKE_IDLE.lerp(SMOKE_HARD, work)
	if snow:
		tint = SMOKE_SNOW
		life *= SNOW_LIFE
		alpha = minf(alpha * SNOW_ALPHA, 0.42)
	var vel: = back * lerpf(SMOKE_PUSH.x, SMOKE_PUSH.y, work) * randf_range(0.8, 1.2)\
	+ side * randf_range(-0.25, 0.25) + Vector3.UP * randf_range(0.18, 0.5)
	var batch = g._puff_batch(at)
	var i: int = batch.claim(g._puff_cap)
	batch.configure(i, at + back * 0.06, size, life, alpha, 0.08, vel, tint, size * 0.22)
	puffs += 1






static func rides_jeep(sq: Node) -> bool:
	if sq == null or not is_instance_valid(sq) or not sq.has_meta(&"jeep_team"):
		return false
	for m in sq.alive():
		var b: Soldier = m.body
		if b != null and is_instance_valid(b) and b.carrier != null and is_instance_valid(b.carrier)\
		and b.carrier.is_jeep() and not b.carrier.dead:
			return true
	return false




static func crew_up(hull: Vehicle, g: Node) -> Squad:
	if not team_on or hull == null or hull.dead or hull.bay == null or hull.net_puppet\
	or not (g is Game):
		return null

	if not hull.bay.on_top.is_empty():
		return null
	var game: = g as Game
	var at: = hull.global_position + hull.global_transform.basis.x * 2.4
	var sq: Squad = game._spawn_squad(hull.team, game.squads.size(), at, TEAM.duplicate())
	if sq == null:
		return null
	sq.set_meta(&"jeep_team", hull.get_instance_id())
	sq.player = hull.player
	sq.objective = hull.global_position
	if not (sq.hulls as Array).has(hull):
		sq.hulls.append(hull)
	for m in sq.alive():
		if m.body != null:
			hull.bay.seat_now(m.body)
	return sq
