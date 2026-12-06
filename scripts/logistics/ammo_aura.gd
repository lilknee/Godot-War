class_name AmmoAura
extends RefCounted




































const DECK_MOUNT: = preload("res://scripts/vehicles/deck_mount.gd")

static var on: bool = not UserArgs.args.has("--noammoradius")
static var cut_off_on: bool = not UserArgs.args.has("--nocutoff")

const RADIUS: = 35.0
const RADIUS_FOB: = 45.0
const EVERY_MS: = 1000

const SHARES: = 2

const COVER_MS: = 2600

const CUT_OFF_S: = 60.0
const CUT_OFF_ENEMY: = 45.0

static var _next_ms: = 0

static var _tab: = {}

static var _covered: = {}

static var _dry_since: = {}

static var handed: = 0
static var opened: = 0
static var gave_up: = 0



static func reset() -> void :
	_near_at.clear()
	_near_list.clear()
	_tab.clear()
	_covered.clear()
	_dry_since.clear()
	_next_ms = 0
	DECK_MOUNT.reset()



static func radius_of(src) -> float:

	return RADIUS_FOB if src is Fob and src.outpost == null else RADIUS






const NEAR_MS: = 500
static var _near_at: = {}
static var _near_list: = {}


static func near(game: Node, team: int, at: Vector3) -> bool:
	if not on or game == null or not is_instance_valid(game) or team < 0:
		return false
	var now: = SimClock.ms()
	if now - int(_near_at.get(team, -100000)) >= NEAR_MS:
		_near_at[team] = now
		var list: Array = []
		for src in sources(game, team, false):
			var p: Vector3 = src.global_position
			var r: = radius_of(src)
			list.append(Vector3(p.x, r * r, p.z))
		_near_list[team] = list
	for e: Vector3 in _near_list.get(team, []):
		var dx: = at.x - e.x
		var dz: = at.z - e.z
		if dx * dx + dz * dz <= e.y:
			return true
	return false



static func sources(game: Node, team: int, below: bool) -> Array:
	var out: Array = []
	if game == null:
		return out
	if not below:
		var net = game.get("supply")
		if net != null and is_instance_valid(net):
			for f in net.fobs:
				if is_instance_valid(f) and f.team == team and (f.can_issue() or _left(f) > 0):
					out.append(f)
	for p in SupplyNet.ammo_points_of(game, team, below):
		if p != null and is_instance_valid(p) and not out.has(p):
			out.append(p)


	if not below:
		for v in game.vehicles:
			if is_instance_valid(v) and not v.dead and int(v.team) == team and v.ammo != null and v.ammo.deployed()\
			and float(v.ammo.stock) >= 1.0 and not out.has(v.ammo):
				out.append(v.ammo)
	return out


static func _left(src) -> int:
	return int(_tab.get(src.get_instance_id(), 0))



static func _open(src) -> bool:
	var id: int = src.get_instance_id()
	var left: = int(_tab.get(id, 0))
	if left > 0:
		_tab[id] = left - 1
		return true

	if src is AmmoTruck and float(src.stock) < 1.0:
		return false
	if not src.can_issue() or not src.issue():
		return false
	opened += 1
	_tab[id] = maxi(AmmoCrate.full_charges(), 1) - 1
	return true



static func _mag_cap(s: Soldier) -> int:
	var gun = s.on_gun
	if gun != null and is_instance_valid(gun) and gun.has_method("_spare_cap"):
		return int(gun._spare_cap())
	return int(s.cls.mags)




static func gives_drones(src) -> bool:
	return src == null or src is AmmoTruck or (src is Fob and src.outpost == null)



static func short(s: Soldier, src = null) -> bool:
	if s.spare_mags < _mag_cap(s):
		return true
	if s.on_gun != null:
		return false
	if s.grenades < s.cls.grenades or s.kit_nades < s.cls.kit_extra():
		return true
	if SoldierClass.kit_on and s.smokes < s.smokes_issued:
		return true
	if Soldier.rocket_box_on and s.cls.rockets > 0 and s.rockets < s.cls.rockets:
		return true
	return s.drones_short() and gives_drones(src)



static func _need(s: Soldier) -> float:
	if s.dry():
		return 3.0
	var cap: = maxi(_mag_cap(s), 1)
	return 1.0 - clampf(float(s.spare_mags) / float(cap), 0.0, 1.0) + (0.5 if s.drones_short() else 0.0)\
	+ (0.5 if s.cls.rockets > 0 and s.rockets <= 0 else 0.0)



static func give(s: Soldier, src = null) -> bool:
	var took: = false
	if s.on_gun != null:

		var cap: = _mag_cap(s)
		if s.spare_mags < cap:
			s.spare_mags = mini(cap, s.spare_mags + AmmoCrate.MAGS_EACH)
			took = true
	elif Soldier.rocket_box_on and s.cls.rockets > 0 and s.rockets < s.cls.rockets:
		s.rockets += 1
		s._refresh_rocket_kit()
		took = true
	elif s.drones_short() and gives_drones(src):
		s.drone_op.drones_left = int(s.drone_op.drones_left) + 1
		took = true
	elif s.drones_short():

		if s.spare_mags < s.cls.mags:
			s.spare_mags = mini(s.cls.mags, s.spare_mags + AmmoCrate.MAGS_EACH)
			took = true
		if s.take_nades(AmmoCrate.NADES_EACH * (SoldierClass.KIT_GRENADES if SoldierClass.kit_on else 1)) > 0:
			took = true
	else:
		return s.resupply(AmmoCrate.MAGS_EACH, AmmoCrate.NADES_EACH)
	if took and s.game != null and is_instance_valid(s.game) and s.game.has_method("on_sound"):
		s.game.on_sound(s, s.global_position, Game.Sfx.RESUPPLY, false)
	return took



static func covers(s) -> bool:
	if not on or s == null:
		return false
	var at: = int(_covered.get(s.get_instance_id(), 0))
	return at > 0 and SimClock.ms() - at <= COVER_MS


static func _fit(s) -> bool:
	return s != null and is_instance_valid(s) and not s.dead and not s.downed and not s.retired\
	and not s.surrendered and s.carrier == null and not s.bay_hidden



static func pump(game: Node) -> bool:
	if game == null or Net.puppet():
		return false
	var now: = SimClock.ms()

	DECK_MOUNT.pump(game, now)
	if not on:
		return false
	if now < _next_ms:
		return false
	_next_ms = now + EVERY_MS
	var men: Array = [[], []]
	for s in game.soldiers:
		if _fit(s) and int(s.team) >= 0 and int(s.team) < 2:
			(men[int(s.team)] as Array).append(s)
	for team in 2:
		var mine: Array = men[team]
		if mine.is_empty():
			continue
		for below in [false, true]:
			var srcs: = sources(game, team, bool(below))
			if srcs.is_empty():
				continue
			for src in srcs:
				_ring(src, mine, bool(below), now)
	if cut_off_on:
		_cut_off(game, men, now)

	if _covered.size() > 600:
		for id in _covered.keys():
			if now - int(_covered[id]) > COVER_MS * 4:
				_covered.erase(id)
	return true



static func _ring(src, mine: Array, below: bool, now: int) -> void :
	var at: Vector3 = src.global_position
	var r: = radius_of(src)
	var r2: = r * r
	var want: Array = []
	for s: Soldier in mine:
		if bool(s.below) != below:
			continue
		var dx: float = s.global_position.x - at.x
		var dz: float = s.global_position.z - at.z
		if dx * dx + dz * dz > r2:
			continue
		_covered[s.get_instance_id()] = now
		if short(s, src):
			want.append([_need(s), s])
	if want.is_empty():
		return
	want.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var n: = 0
	for e: Array in want:
		if n >= SHARES:
			break
		var s: Soldier = e[1]
		if not _open(src):
			break
		if give(s, src):
			handed += 1
			n += 1
			_dry_since.erase(s.get_instance_id())
			var br = s.brain
			if br != null and is_instance_valid(br) and br.has_method("ring_fed"):
				br.ring_fed()
		else:

			var id: int = src.get_instance_id()
			_tab[id] = int(_tab.get(id, 0)) + 1



static func _cut_off(game: Node, men: Array, now: int) -> void :
	var sur = game.get("surrender")
	if sur == null or not is_instance_valid(sur):
		return
	for team in 2:
		var srcs_up: Array = []
		var srcs_dn: Array = []
		var asked: = false
		for s: Soldier in men[team]:
			var id: int = s.get_instance_id()
			if not s.dry() or s.on_gun != null or covers(s) or (s.cls.rockets > 0 and s.rockets > 0):
				_dry_since.erase(id)
				continue
			if not asked:
				asked = true
				srcs_up = sources(game, team, false)
				srcs_dn = sources(game, team, true)

			var near: = false
			for src in (srcs_dn if s.below else srcs_up):
				if Vector2(src.global_position.x - s.global_position.x, src.global_position.z - s.global_position.z).length()\
				<= AmmoRunner.RANGE:
					near = true
					break
			if near or s.carried_crate != null or game.nearest_crate(s) != null:
				_dry_since.erase(id)
				continue
			if not _dry_since.has(id):
				_dry_since[id] = now
				continue
			if float(now - int(_dry_since[id])) < CUT_OFF_S * 1000.0:
				continue
			var foe: = false
			var e2: = CUT_OFF_ENEMY * CUT_OFF_ENEMY
			for o: Soldier in men[1 - team]:
				if bool(o.below) == bool(s.below) and o.global_position.distance_squared_to(s.global_position) <= e2:
					foe = true
					break
			if foe and sur.force(s):
				gave_up += 1
				_dry_since.erase(id)
				if PlayLog.on:
					PlayLog.note("AMMO", "cut off and dry: a man of side %d gives up" % team)
