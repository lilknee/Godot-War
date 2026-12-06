extends RefCounted






















const ELEV_LO: = deg_to_rad(-6.0)
const ELEV_HI: = deg_to_rad(60.0)
const ELEV_RATE: = deg_to_rad(38.0)

const MAIN_RELOAD: = 7.5
const MAIN_REACH: = 125.0
const MAIN_MIN: = 16.0
const MAIN_LAY: = deg_to_rad(2.5)

const BLAST_K: = 0.72
const ARMOUR_K: = 0.34


const GROUP: = 7.0
const GROUP_MEN: = 2
const LOOK_EVERY: = 0.4

const RUN: = 0.3
const RUN_OUT: = 2.4
const ROCK: = 0.32


const REAR_ARC: = deg_to_rad(108.0)
const DECK_LIFT: = deg_to_rad(5.0)
const DECK_LIFT_MEN: = deg_to_rad(24.0)

const PKT_REACH: = 58.0
const PKT_INTERVAL: = 0.088
const PKT_BURST: = [10, 22]
const PKT_GAP: = [0.3, 0.8]
const PKT_BELT: = 250
const PKT_BELTS: = 8
const PKT_RELOAD: = 5.0

static var on: bool = not UserArgs.args.has("--oldbmpguns")

var v: Vehicle = null
var gun: Node3D = null
var barrel: Node3D = null
var muzzle_main: Marker3D = null
var muzzle_coax: Marker3D = null
var _rest: = Vector3.ZERO
var _run: = 0.0
var _main_t: = 0.0
var _look_t: = 0.0
var _pkt_left: = 0
var _pkt_cd: = 0.0
var _pkt_reload: = 0.0
var pkt_belt: = PKT_BELT
var pkt_stow: = PKT_BELT * (PKT_BELTS - 1)

var main_rounds: = 0
var pkt_rounds: = 0



static func make(hull_of: Vehicle, mount: Node3D) -> RefCounted:
	if not on or hull_of.kind != Vehicle.Kind.BMP or mount == null:
		return null
	var g: = mount.get_node_or_null("Gun") as Node3D
	if g == null:
		return null
	var c = load("res://scripts/vehicles/bmp3_guns.gd").new()
	c.v = hull_of
	c.gun = g
	c.barrel = g.get_node_or_null("Barrel") as Node3D
	c.muzzle_main = c.barrel.get_node_or_null("Muzzle100") as Marker3D if c.barrel != null else null
	c.muzzle_coax = g.get_node_or_null("MuzzleCoax") as Marker3D
	if c.barrel != null:
		c._rest = c.barrel.position
	return c



func masked() -> bool:
	return absf(v._mg_yaw) > REAR_ARC and v.bay != null and not v.bay.on_top.is_empty()



func main_point() -> Vector3:
	return muzzle_main.global_position if muzzle_main != null else v._mg_muzzle.global_position




func tick(delta: float, aim: Vector3, err: float) -> void :
	_main_t = maxf(0.0, _main_t - delta)
	_look_t = maxf(0.0, _look_t - delta)
	_pkt_cd = maxf(0.0, _pkt_cd - delta)
	_pkt_reload = maxf(0.0, _pkt_reload - delta)
	if pkt_belt <= 0 and _pkt_reload <= 0.0 and pkt_stow > 0:
		pkt_belt = mini(PKT_BELT, pkt_stow)
		pkt_stow -= pkt_belt
		_pkt_left = 0

	var want: = 0.0
	if aim != Vector3.INF and gun != null:
		var la: Vector3 = v.global_transform.basis.inverse() * (aim - gun.global_position)
		want = clampf(atan2(la.y, Vector2(la.x, la.z).length()), ELEV_LO, ELEV_HI)
	if absf(v._mg_yaw) > REAR_ARC:
		want = maxf(want, DECK_LIFT_MEN if masked() else DECK_LIFT)
	var perr: = want - v._mg_pitch
	if perr != 0.0:
		var step: = ELEV_RATE * delta
		v._mg_pitch += clampf(perr, - step, step)
		if gun != null:
			gun.rotation.x = v._mg_pitch
	_tick_run(delta)
	v._recoil = maxf(0.0, v._recoil - delta * 3.0)
	if aim == Vector3.INF or absf(err) > MAIN_LAY or absf(perr) > MAIN_LAY or masked():
		_pkt_left = 0
		return
	if _main_worth(aim):
		_fire_main(aim)
	_tick_pkt()




func net_tick(delta: float) -> void :
	if v._recoil > 0.85:
		_run = 1.0
	_tick_run(delta)


func _tick_run(delta: float) -> void :

	if barrel == null or _run <= 0.0:
		return
	_run = maxf(0.0, _run - delta * RUN_OUT)
	barrel.position = _rest + Vector3(0.0, 0.0, RUN * _run * _run * (3.0 - 2.0 * _run))



func _main_worth(aim: Vector3) -> bool:
	if _main_t > 0.0 or _look_t > 0.0:
		return false
	_look_t = LOOK_EVERY
	var d: = v.global_position.distance_to(aim)
	if d > MAIN_REACH or d < MAIN_MIN:
		return false
	var who: Soldier = v._mg_target if v._mg_target != null and is_instance_valid(v._mg_target) else null
	var worth: = false
	if v._ifv_hull != null and is_instance_valid(v._ifv_hull):

		worth = not v._ifv_hull.is_tank()
	elif who != null:
		var n: = 0
		for o in v.game.enemies_near(v.team, who.global_position, GROUP):
			var s: = o as Soldier
			if s != null and not s.dead and not s.downed and not s.surrendered:
				n += 1

		worth = n >= GROUP_MEN or (who.suppression > 0.45 and not who.is_moving())
	elif v.attack_wall is StructureDamage.Target:
		worth = true
	if not worth:
		return false
	if v.hull_ammo != null:
		return v.hull_ammo.may_main(v.attacking(), true)
	return true


func _fire_main(aim: Vector3) -> void :
	_main_t = MAIN_RELOAD * float(Veterancy.GUN_RELOAD_MUL[v.crew_grade])
	main_rounds += 1
	if v.hull_ammo != null:
		v.hull_ammo.spent_main()
	v._recoil = 1.0
	_run = 1.0
	var from: = main_point()
	var dir: = (aim - from).normalized()
	var sh: = Shell.new()
	sh.blast_k = BLAST_K
	sh.armour_k = ARMOUR_K
	v.game.add_child(sh)
	sh.launch(v.game, v, v.team, from, dir)
	v.game.shells_fired += 1
	v._reveal()
	if v.tactics != null:
		v.tactics.on_fired()
	v.game.gun_flash(from, dir, 1.9)
	v.game.flash_light(from, Color(1.0, 0.78, 0.42), 7.0)

	var blast: bool = VehicleGunSmoke.main_100(v, from, dir)\
	or (v.game.has_method("spawn_muzzle_blast") and v.game.spawn_muzzle_blast(from, dir, 1.35, &"cannon"))
	if blast:
		v.game.skip_gun_smoke(Vehicle.GUN_SMOKE_PUFFS)
	else:
		v.game.spawn_gun_smoke(from, dir, Vehicle.GUN_SMOKE_PUFFS, Vehicle.GUN_SMOKE_SIZE * 0.8, Vehicle.GUN_SMOKE_SPEED)

	v.game.on_sound(null, from, Game.Sfx.TANK_GUN, true, -1.5)
	v.shake_coat(VehicleSkin.SHAKE_FIRE * 0.7, from)

	var along: Vector3 = v.global_transform.basis.inverse() * dir
	v.ride_kick(ROCK * along.z, ROCK * along.x)


func _tick_pkt() -> void :
	var who: Soldier = v._mg_target if v._mg_target != null and is_instance_valid(v._mg_target) else null
	if who == null or pkt_belt <= 0 or v.global_position.distance_to(who.global_position) > PKT_REACH:
		_pkt_left = 0
		return

	if v._mg_left > 0 and v._mg_belt > 0:
		return
	if _pkt_cd > 0.0:
		return
	if _pkt_left <= 0:
		_pkt_left = randi_range(PKT_BURST[0], PKT_BURST[1])
		_pkt_cd = randf_range(PKT_GAP[0], PKT_GAP[1])
		if v.hull_ammo != null:
			_pkt_left = v.hull_ammo.burst(_pkt_left)
			_pkt_cd = v.hull_ammo.gap(_pkt_cd)
		return
	_pkt_left -= 1
	pkt_belt -= 1
	pkt_rounds += 1
	_pkt_cd = PKT_INTERVAL
	if pkt_belt <= 0:
		_pkt_reload = PKT_RELOAD
	v._mg_rounds += 1
	var from: Vector3 = muzzle_coax.global_position if muzzle_coax != null else v._mg_muzzle.global_position
	v._shoot_mg(from, who, Vehicle.MG_SMOKE_EVERY)



func rearmed() -> void :
	pkt_stow = PKT_BELT * (PKT_BELTS - 1)
	pkt_belt = PKT_BELT
