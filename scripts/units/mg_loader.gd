extends RefCounted





























static var enabled: = not UserArgs.args.has("--noloader")


const RELOAD: = 0.35

const EXTRA_BELT: = 1

const KEEP: = 3

const REACH: = 16.0
const LOOK: = 2.0


const SIDE: = 0.78
const TOWARD: = 0.18

const ARRIVE: = 0.7
const WALK_GIVE_UP: = 20.0

const STANCE: = 0.72

var nest = null
var man: Soldier = null
var brain: SoldierBrain = null

var on: = false
var _walk_t: = 0.0
var _look_t: = 0.0
var _seen_reload: = false


var _brought: = {}


func _init(n) -> void :
	nest = n



func at_gun() -> bool:
	return on and man != null and is_instance_valid(man)



func tick(delta: float) -> void :

	if not enabled or Net.puppet():
		return
	if man != null:
		if not _keep():
			release()
			return
		if on:
			_hold(delta)
			_feed()
			_maybe_run()
		else:
			_walk(delta)
		return
	_look_t -= delta
	if _look_t > 0.0:
		return
	_look_t = LOOK
	_recruit()



func release() -> void :
	if man != null and is_instance_valid(man):
		man.set_brace(Vector3.INF, false)
		man.set_stance(0.0)
	if brain != null and is_instance_valid(brain):
		brain.suspended = false
	man = null
	brain = null
	on = false
	_walk_t = 0.0
	_seen_reload = false



func take_over() -> bool:
	if not at_gun() or man.dead or man.downed or man.blast_helpless():
		return false
	var s: = man
	var b: = brain
	release()
	return nest.mount(s, b)



func _section() -> Array:
	var g = nest.brain
	if g == null or not is_instance_valid(g) or g.squad == null:
		return []
	return g.squad.alive()


func _keep() -> bool:
	if not nest.manned() or man == null or not is_instance_valid(man) or man.dead\
	or man.downed or man.blast_helpless() or man.surrendered:
		return false
	if brain == null or not is_instance_valid(brain):
		return false



	if brain.has_order() and brain.order_at.distance_to(_spot()) > 1.5\
	and ( not on or (MgNest.move_off_on and brain.order_posted)):
		return false
	return _section().size() - 2 >= KEEP


func _recruit() -> void :
	var men: = _section()
	if men.size() - 2 < KEEP:
		return
	var spot: = _spot()
	if spot == Vector3.INF:
		return
	var best: SoldierBrain = null
	var best_d: = REACH
	for m in men:
		if m == nest.brain or not is_instance_valid(m) or m.body == null:
			continue
		var s: Soldier = m.body
		if s.dead or s.downed or s.blast_helpless() or s.surrendered or m.suspended:
			continue
		if s.on_gun != null or m.gun_walk != null or m.gun_run != null:
			continue
		if m.has_order() or s.drag_target != null or s.heal_target != null\
		or s.carried_crate != null:
			continue
		var d: = s.global_position.distance_to(spot)
		if d < best_d:
			best_d = d
			best = m
	if best == null:
		return
	man = best.body
	brain = best
	on = false
	_walk_t = 0.0
	brain.take_order(spot, null, 0.4, true)


func _walk(delta: float) -> void :
	_walk_t += delta
	if _walk_t > WALK_GIVE_UP:
		release()
		return
	var spot: = _spot()
	if spot == Vector3.INF:
		release()
		return
	if Vector2(man.global_position.x - spot.x, man.global_position.z - spot.z).length() > ARRIVE:
		return
	if MgNest.mid_act(man):
		return
	on = true
	brain.clear_order()
	brain.suspended = true
	man.halt()
	man.stop_aiming()
	if not _brought.has(man.get_instance_id()):
		_brought[man.get_instance_id()] = true
		if nest.ammo_on() and nest.gunner != null:
			nest.gunner.spare_mags = mini(nest.gunner.spare_mags + EXTRA_BELT, nest._spare_cap())



func _hold(delta: float) -> void :
	var spot: = _spot()
	if spot != Vector3.INF:
		var p: = man.global_position
		var flat: = Vector3(spot.x, p.y, spot.z)
		man.global_position = p.move_toward(flat, delta * 0.6)
	var at: Vector3 = nest.charge_point(0.0)
	var to: = at - man.global_position
	to.y = 0.0
	if to.length_squared() > 0.01:
		man.face(to.normalized())
	man.set_stance(STANCE)
	man.set_brace(at, true)



func _feed() -> void :
	var g: Soldier = nest.gunner
	if g == null:
		return
	if g.reloading:
		if not _seen_reload:
			_seen_reload = true
			g._reload_t *= RELOAD
	else:
		_seen_reload = false



func _maybe_run() -> void :
	if not nest.ammo_on() or nest._runner_out() or nest.gunner == null:
		return
	if nest.gunner.spare_mags > 0:
		return
	var src = brain.gun_ammo_source()
	if src == null:
		return
	var s: = man
	var b: = brain
	release()
	if not nest.send_loader(s, b, src):

		man = s
		brain = b
		on = false
		_walk_t = 0.0




func _spot() -> Vector3:
	var st: Vector3 = nest.station()
	var f: = Vector3(sin(nest.home_yaw), 0.0, cos(nest.home_yaw))
	var side: = Vector3(f.z, 0.0, - f.x)
	for sgn: float in [-1.0, 1.0]:
		var p: = st + side * (SIDE * sgn) + f * TOWARD
		if nest.lip:
			if nest._in_channel(p, 0.25):
				return p
		elif nest.game == null or nest.game.map == null or not nest.game.map.is_solid_world(p):
			return p
	return Vector3.INF
