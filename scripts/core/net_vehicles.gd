class_name NetVehicles
extends NetPart















































enum Ev{SPAWN_V = 32, DESPAWN = 33, VDIE = 34, WBOX = 35, EXPIRE = 36, PROJ = 37, 
	SPAWN_G = 38, SPAWN_D = 39, SPAWN_M = 40, SMOKE = 41, HDOWN = 42, DCRASH = 43, 
	DKNOCK = 44, APS = 45, VHIT = 46, SPAWN_B = 47, SPAWN_S = 48, SAM_END = 49, 
	FLARES = 50, VDMG = 51, BDOWN = 52, BWRECK = 53, VFORCE = 54, MSMOKE = 55}
















enum K{VEHICLE = 2, GRENADE = 3, DRONE = 4, TUBE = 5, BOMBER = 6, MISSILE = 7}





enum P{SHELL = 1, ROCKET = 2, CANNON = 3, HELI_ROCKET = 4, GRAD = 5, MORTAR = 6, 
	HEAVY = 7, AIR_BOMB = 8, HELLFIRE = 9, SPIKE = 10, TOS = 11}

const RING: = 10

const HULL_READOUT: = preload("res://scripts/ui/hull_readout.gd")

const MISSILE_WARNING: = preload("res://scripts/vehicles/missile_warning.gd")

const NET_ROPE_TEST: = preload("res://scripts/core/net_rope_test.gd")

const NET_M113_TEST: = preload("res://scripts/core/net_m113_test.gd")

const NET_MECH_TEST: = preload("res://scripts/core/net_mech_test.gd")


const NET_UTILITY_TEST: = preload("res://scripts/core/net_utility_test.gd")


const NET_MRAP_TEST: = preload("res://scripts/core/net_mrap_test.gd")

const NET_JEEP_TEST: = preload("res://scripts/core/net_jeep_test.gd")

const NET_UGV_TEST: = preload("res://scripts/core/net_ugv_test.gd")

const NET_BOUGHT_TEST: = preload("res://scripts/core/net_bought_test.gd")

const NET_ORDERED_TEST: = preload("res://scripts/core/net_ordered_test.gd")

const NET_BLIND_TAKE_TEST: = preload("res://scripts/core/net_blind_take_test.gd")


const NET_SIGNS_TEST: = preload("res://scripts/core/net_signs_test.gd")

const NET_DROP_TAKE_TEST: = preload("res://scripts/core/net_drop_take_test.gd")

const NET_CLIMB_TAKE_TEST: = preload("res://scripts/core/net_climb_take_test.gd")
const NET_CARRIER_TEST: = preload("res://scripts/core/net_carrier_test.gd")

const NET_AMMO_COOK_TEST: = preload("res://scripts/core/net_ammo_cook_test.gd")

const NET_HESCO_TEST: = preload("res://scripts/core/net_hesco_test.gd")

const NET_OUTPOST_TEST: = preload("res://scripts/core/net_outpost_test.gd")


const NET_TOS_TEST: = preload("res://scripts/core/net_tos_test.gd")

const NET_GRAD_TEST: = preload("res://scripts/core/net_grad_test.gd")

const NET_BM13_TEST: = preload("res://scripts/core/net_bm13_test.gd")

const NET_PIT_TEST: = preload("res://scripts/core/net_pit_test.gd")

const NET_T90_TEST: = preload("res://scripts/core/net_t90_test.gd")


const NET_ZU_TEST: = preload("res://scripts/core/net_zu_test.gd")

const NET_BLOCK_FALL_TEST: = preload("res://scripts/core/net_block_fall_test.gd")

const NET_FLAGS_TEST: = preload("res://scripts/core/net_flags_test.gd")

const NET_DEPOTS_TEST: = preload("res://scripts/core/net_depots_test.gd")

const NET_FIRE_AT_WILL_TEST: = preload("res://scripts/core/net_fire_at_will_test.gd")

const NET_CAMPAIGN_NOTE_TEST: = preload("res://scripts/core/net_campaign_note_test.gd")

const NET_MASS_BLOW_TEST: = preload("res://scripts/core/net_mass_blow_test.gd")

const NET_REACH_TEST: = preload("res://scripts/core/net_reach_test.gd")

const NET_SKIRMISH_BALANCE_TEST: = preload("res://scripts/core/net_skirmish_balance_test.gd")
const NET_ASSAULT_TEST: = preload("res://scripts/core/net_assault_test.gd")

const NET_MAP_GEN_TEST: = preload("res://scripts/core/net_map_gen_test.gd")

const NET_FRONT_MODE_TEST: = preload("res://scripts/core/net_front_mode_test.gd")

const NET_FRONT_SIGHT_TEST: = preload("res://scripts/core/net_front_sight_test.gd")

const NET_REPAIR_TEST: = preload("res://scripts/core/net_repair_test.gd")

const NET_PAPER_TEST: = preload("res://scripts/core/net_paper_test.gd")

const NET_QUIET_TEST: = preload("res://scripts/core/net_quiet_test.gd")

const NET_DIRECT_TEST: = preload("res://scripts/core/net_direct_test.gd")

const NET_NEW_ORDERS_TEST: = preload("res://scripts/core/net_new_orders_test.gd")

const NET_CEASE_TEST: = preload("res://scripts/core/net_cease_test.gd")

const NET_MORTAR_SMOKE_TEST: = preload("res://scripts/core/net_mortar_smoke_test.gd")


const NET_DUG_PLACE_TEST: = preload("res://scripts/core/net_dug_place_test.gd")

const NET_SQUADS_TEST: = preload("res://scripts/core/net_squads_test.gd")

const NET_OWN_SQUADS_TEST: = preload("res://scripts/core/net_own_squads_test.gd")

const NET_CTRL_GROUPS_TEST: = preload("res://scripts/core/net_ctrl_groups_test.gd")

var _track: = {}
var _force_sent: = {}
var _rings: = {}
var _cid_next: = 0
var _last: = {}
var _wbox: = {}
var sent_rounds: = 0
var flown_rounds: = 0


var _bombers_flown: = 0



var _carriers_flown: = 0
var _bombers_seen: = 0


var _sams_flown: = 0
var _sams_seen: = 0
var _sam_ends: = 0
var _flares_sent: = 0

var _hellfires_sent: = 0
var _hellfires_seen: = 0
var _flares_seen: = 0
var _bombs_dropped: = 0
var _bombs_max: = 0


var _bombers_downed: = 0
var _bombers_downed_seen: = 0
var _wrecks_sent: = 0
var _wrecks_seen: = 0



var _aboard_max: = 0
var _orders_seen: = false



var _tumbles0: = -1
var _jams0: = -1
var _crash_orphans: = 0
var _dodges0: = -1


var _landings0: = -1
var _in_dir: = {}
var _landed_seen: = 0
var _dir_seen: = 0


var _dive_ended: = {}
var _landed_late: = 0




var _staged_men: = {}
var _staged_landed: = 0
var _staged_refused: = 0
var _dodged: = {}
var _dodges_seen: = 0



static var stage_drones: = UserArgs.args.has("--nettest-drones")



static var stage_dives: = UserArgs.args.has("--nettest-dives")
var _dive_stage_t: = 0.0
var _dive_stage_n: = 0





static var stage_damage: = UserArgs.args.has("--nettest-damage")
var _dmg_t: = 4.0
var _dmg_n: = 0






static var stage_hullfx: = UserArgs.args.has("--nettest-hullfx")
var _hfx_t: = 5.0
var _hfx_n: = 0





static var stage_crewstay: = UserArgs.args.has("--nettest-crewstay")
var _cs_t: = 5.0
var _cs_hulls: Array = []
var _cs_killed_ms: = -1
var _stage_t: = 3.0
var _stage_n: = 0


func event_range() -> Vector2i:

	return Vector2i(32, 59)


func kinds() -> Array[int]:
	return [K.VEHICLE, K.GRENADE, K.DRONE, K.TUBE, K.BOMBER, K.MISSILE]


func is_world(code: int) -> bool:
	return code == Ev.WBOX or code == Ev.EXPIRE or code == Ev.BWRECK




func reset_host() -> void :
	_track.clear()
	sent_rounds = 0
	_sams_flown = 0
	_flares_sent = 0
	_hellfires_sent = 0
	_aboard_max = 0
	_orders_seen = false


func host_scan() -> void :
	var seen: = {}
	for v in game.vehicles:
		if v != null and is_instance_valid(v) and not v.has_meta(&"net_map"):
			_see(v, K.VEHICLE, seen)
	for g in game.grenades:
		if g != null and is_instance_valid(g) and g.live:
			_see(g, K.GRENADE, seen)
	for d in game.drones:
		if d != null and is_instance_valid(d) and d.live:
			_see(d, K.DRONE, seen)

	for i in range(FPVDrone.falling.size() - 1, -1, -1):
		var f = FPVDrone.falling[i]
		if f == null or not is_instance_valid(f):
			FPVDrone.falling.remove_at(i)
		elif not (f as FPVDrone).net_puppet:
			_see(f, K.DRONE, seen)
	for t in game.mortars:
		if t != null and is_instance_valid(t) and t.tube != null\
		and is_instance_valid(t.tube):
			_see(t.tube, K.TUBE, seen)
	for bm in game.bombers:
		if bm != null and is_instance_valid(bm) and bm.live:
			_see(bm, K.BOMBER, seen)
	for m in SamMissile.live:
		if m != null and is_instance_valid(m) and m.flying and not m.net_cosmetic:
			_see(m, K.MISSILE, seen)
	for iid in _track.keys():
		if not seen.has(iid):
			var id: int = _track[iid][0]
			_track.erase(iid)
			_force_sent.erase(iid)
			_sent_ms.erase(iid)
			ng.forget_id(id)
			ng.rec([Ev.DESPAWN, id])


func _see(o: Object, kind: int, seen: Dictionary) -> int:
	var iid: = o.get_instance_id()
	seen[iid] = true
	if _track.has(iid):


		if kind == K.VEHICLE:
			var f: = int((o as Vehicle).force)
			if f != int(_force_sent.get(iid, 0)):
				_force_sent[iid] = f
				ng.rec([Ev.VFORCE, int(_track[iid][0]), f])
		return int(_track[iid][0])
	var id: = ng.assign_id(o)
	_track[iid] = [id, kind]
	if kind == K.VEHICLE and ng._test_s > 0.0:
		_sent_ms[iid] = Time.get_ticks_msec()
	if kind == K.VEHICLE:
		_force_sent[iid] = int((o as Vehicle).force)
	if kind == K.BOMBER:
		if (o as Bomber).nuke != null:
			_carriers_flown += 1
		else:
			_bombers_flown += 1
	elif kind == K.MISSILE:
		_sams_flown += 1
	ng.rec(_spawn_event(o, kind, id))
	return id


func _spawn_event(o: Object, kind: int, id: int) -> Array:
	match kind:
		K.VEHICLE:
			var v: Vehicle = o
			var d: = {"kind": v.kind, "team": v.team, "f": v.force, "name": String(v.name), 
				"cu": int(v.get_meta(&"campaign_unit", -1)) if CampaignSelCarry.on else -1, 
				"pos": v.global_position, "yaw": _yaw_of(v), "player": v.player, 
				"dead": v.dead, "var": v.variant}


			if v.has_meta(&"reserve_hull"):
				d["rl"] = int(v.get_meta(&"reserve_hull"))



			if v.foliage != null and v.foliage.torn(0) + v.foliage.torn(1) > 0:
				d["fol"] = v.foliage.gone_bits()
			return [Ev.SPAWN_V, id, d]
		K.GRENADE:
			var g: Grenade = o
			return [Ev.SPAWN_G, id, {"smoke": g is SmokeGrenade, "team": g.team, 
				"pos": g.global_position}]
		K.DRONE:
			var d: FPVDrone = o
			var sd: = {"team": d.team, "pos": d.global_position, 
				"area": d.area, "radius": d.area_radius}
			if d._crash:

				sd["crash"] = [d.crash_seed, d.crash_cause, d._t_hit_dir, d._crash_armed]
			return [Ev.SPAWN_D, id, sd]
		K.TUBE:
			var t: MortarEmplacement = o
			return [Ev.SPAWN_M, id, {"team": t.team, "pos": t.global_position, 
				"yaw": t._yaw}]
		K.BOMBER:
			var bm: Bomber = o
			return [Ev.SPAWN_B, id, {"team": bm.team, "from": bm.lane_from, "to": bm.lane_to, 
				"seed": bm.seed, "name": String(bm.name), "pos": bm.global_position, 
				"q": bm.global_basis.get_rotation_quaternion(), "state": int(bm.state), 
				"bay": bm._bay}]
		K.MISSILE:
			var m: SamMissile = o
			return [Ev.SPAWN_S, id, {"type": m.type, "team": m.team, 
				"target": ng.id_of(m.target), "by": ng.id_of(m.shooter), 
				"pos": m.global_position, "vel": m.velocity(), "t": m.flight_time()}]
	return []


static func _yaw_of(n: Node3D) -> float:
	var z: = n.global_basis.z
	return atan2(z.x, z.z)




func on_died(v: Vehicle) -> void :
	var id: = _see(v, K.VEHICLE, {})





	var d: = {"tv": v._turret_vel, "ts": v._turret_spin, 
		"cook": v._cook_left > 0.0, "axis": v._cook_axis, "dmg": v.net_damage(), 
		"tos": (v.launcher as TosLauncher).rounds if v.launcher is TosLauncher else 0}


	var ac: Array = load("res://scripts/fx/ammo_cookoff.gd").net_of(v) if v.ammo != null else []
	if not ac.is_empty():
		d["ac"] = ac
	ng.rec([Ev.VDIE, id, d])



func on_hit(v: Vehicle, surf: Vector3, zone: int, through: float) -> void :
	if not ng.is_live():
		return
	var id: = _see(v, K.VEHICLE, {})
	ng.rec([Ev.VHIT, id, surf, zone, through])
	hits_sent += 1





func on_crew(v: Vehicle) -> void :
	crew_changes += 1
	if v != null and is_instance_valid(v) and v.dead and ng.is_live():
		ng.rec([Ev.VDMG, _see(v, K.VEHICLE, {}), v.net_damage()])


var crew_changes: = 0

var hits_seen: = 0





var hits_sent: = 0



func on_wreck_box(v: Vehicle, at: Vector3, size: Vector3, walk: bool) -> void :
	if v.has_meta(&"net_map"):
		return
	var id: = _see(v, K.VEHICLE, {})
	ng.rec([Ev.WBOX, id, at, size, walk])




func on_expire(v: Vehicle) -> void :
	var iid: = v.get_instance_id()
	if not _track.has(iid):
		return
	var id: int = _track[iid][0]
	_track.erase(iid)
	ng.forget_id(id)
	ng.rec([Ev.EXPIRE, id])




static func drone_tumbled(g: Node, d: FPVDrone) -> void :
	if not Net.tells() or g == null:
		return
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live():
		return
	var part: NetVehicles = ngm.vehicles_part
	var id: = part._see(d, K.DRONE, {})
	ngm.rec([Ev.DCRASH, id, d.crash_seed, d.crash_cause, d._t_hit_dir, 
		d._crash_armed])



static func drone_bounced(g: Node, d: FPVDrone, at: Vector3, n: Vector3, 
		speed: float, kind: int) -> void :
	if not Net.tells() or g == null:
		return
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live():
		return
	var part: NetVehicles = ngm.vehicles_part
	var iid: = d.get_instance_id()
	if not part._track.has(iid):
		return
	ngm.rec([Ev.DKNOCK, int(part._track[iid][0]), at, n, speed, kind])



func on_hind_down(v: Vehicle, travel: Vector3) -> void :
	var id: = _see(v, K.VEHICLE, {})
	ng.rec([Ev.HDOWN, id, v.global_position, v.global_basis.get_rotation_quaternion(), 
		travel])





static func launched(g: Node, p: int, by: Node, team: int, from: Vector3, 
		v: Vector3, extra: = 0.0) -> void :


	QuietUnits.round_launched(p, from, v)


	MISSILE_WARNING.launched(g, p, by, team, from, v)
	if not Net.tells() or g == null:
		return
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live():
		return
	var part: NetVehicles = ngm.vehicles_part
	part.sent_rounds += 1
	if p == P.AIR_BOMB:
		part._bombs_dropped += 1
	elif p == P.HELLFIRE:
		part._hellfires_sent += 1
	ngm.rec([Ev.PROJ, p, ngm.id_of(by), team, from, v, extra])





static func aps(g: Node, truck: Vehicle, at: Vector3, side: int) -> void :
	if not Net.tells() or g == null:
		return
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live():
		return
	ngm.rec([Ev.APS, ngm.id_of(truck), at, side])




static func sam_ended(g: Node, m: SamMissile, at: Vector3, how: int) -> void :
	if not Net.tells() or g == null:
		return
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live():
		return
	var id: int = ngm.id_of(m)
	if id <= 0:
		return
	ngm.rec([Ev.SAM_END, id, at, how])



static func bomber_down(g: Node, b: Bomber) -> void :
	if not Net.tells() or g == null or b == null:
		return
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live():
		return
	var part: NetVehicles = ngm.vehicles_part
	var id: = part._see(b, K.BOMBER, {})
	part._bombers_downed += 1
	ngm.rec([Ev.BDOWN, id, b._fall_seed, b._fall_side, b._wing_off])




static func bomber_wrecked(g: Node, w: BomberWreck) -> void :
	if not Net.tells() or g == null or w == null:
		return
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live():
		return
	var part: NetVehicles = ngm.vehicles_part
	part._wrecks_sent += 1
	ngm.rec([Ev.BWRECK, 0, w.net_data()])




static func flares_fired(g: Node, v: Vehicle, s: int) -> void :
	if not Net.tells() or g == null or v == null:
		return
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live():
		return
	var id: int = ngm.id_of(v)
	if id <= 0:
		return
	(ngm.vehicles_part as NetVehicles)._flares_sent += 1
	ngm.rec([Ev.FLARES, id, s & 2147483647])




static func pair_smoke(g: Node, mt, n: int) -> void :
	if not Net.tells() or g == null or mt == null or not is_instance_valid(mt):
		return
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live() or mt.no1 == null or not is_instance_valid(mt.no1):
		return
	var id: int = ngm.id_of(mt.no1)
	if id <= 0:
		return
	if n > 0:
		ngm.rec([Ev.MSMOKE, id, mt.target, mt.sheaf, mt.smoke_axis, n])
	else:
		ngm.rec([Ev.MSMOKE, id, Vector3.ZERO, 0.0, Vector3.RIGHT, 0])



static func smoked(g: Node, at: Vector3, team: int, take: = -1) -> void :
	if not Net.tells() or g == null:
		return
	var ngm = g.get("net_game")
	if ngm == null or not ngm.is_live():
		return
	ngm.rec([Ev.SMOKE, at, team, take])


func host_pack(b: StreamPeerBuffer) -> int:
	var n: = 0
	for iid in _track:
		var e: Array = _track[iid]
		var o = ng.obj(e[0])
		if o == null:
			continue
		match int(e[1]):
			K.VEHICLE:
				var v: Vehicle = o


				if v.dead and (v.heli == null or v.heli.down()):
					continue
				b.put_u32(e[0])
				b.put_u8(K.VEHICLE)
				_pack_vehicle(v, b)
				n += 1
			K.GRENADE:
				b.put_u32(e[0])
				b.put_u8(K.GRENADE)
				NetGame.put_v3(b, (o as Node3D).global_position)
				n += 1
			K.DRONE:
				var d: FPVDrone = o
				b.put_u32(e[0])
				b.put_u8(K.DRONE)
				NetGame.put_v3(b, d.global_position)
				b.put_half(d._yaw)

				b.put_u8(int(d.state) | (128 if d._crash else 0))
				n += 1
			K.TUBE:
				b.put_u32(e[0])
				b.put_u8(K.TUBE)
				b.put_half((o as MortarEmplacement)._yaw)
				n += 1
			K.BOMBER:
				var bm: Bomber = o
				b.put_u32(e[0])
				b.put_u8(K.BOMBER)
				NetGame.put_v3(b, bm.global_position)
				var q: = bm.global_basis.get_rotation_quaternion()
				b.put_half(q.x)
				b.put_half(q.y)
				b.put_half(q.z)
				b.put_half(q.w)
				b.put_u8(int(bm.state))
				b.put_u8(_u8(bm._bay))
				b.put_u8(bm.fire_mask & 255)
				n += 1
			K.MISSILE:
				var m: SamMissile = o
				if not m.flying:
					continue
				b.put_u32(e[0])
				b.put_u8(K.MISSILE)
				NetGame.put_v3(b, m.global_position)
				NetGame.put_v3h(b, m.velocity())
				b.put_half(m.flight_time())
				n += 1
	return n


func _pack_vehicle(v: Vehicle, b: StreamPeerBuffer) -> void :


	var layout: = 0
	if v.heli != null:
		layout |= 1
	if v.launcher != null:
		layout |= 2
		if v.launcher is HeavyArtilleryLauncher:
			layout |= 4
	if v.ammo != null:
		layout |= 8
	if v.crates != null:
		layout |= 16
	if v.radar != null:
		layout |= 32





	if v.mg_elevates():
		layout |= 64


	if v.aad != null:
		layout |= 128
	b.put_u8(layout)
	NetGame.put_v3(b, v.global_position)
	if v.heli != null:
		var q: = v.global_basis.get_rotation_quaternion()
		b.put_half(q.x)
		b.put_half(q.y)
		b.put_half(q.z)
		b.put_half(q.w)
	else:
		b.put_u16(int(fposmod(_yaw_of(v), TAU) / TAU * 65536.0) & 65535)
	var f: = 0
	if v.dead:
		f |= 1
	if v.tracks_dead:
		f |= 2
	if v.heli != null:
		if v.heli.state == Helicopter.State.CRASHING:
			f |= 4
		if v.heli._damaged:
			f |= 8


	if v.bridger != null:
		f |= 16


	if v.heli != null and (v.heli.rockets_max > 31 or v.heli.hellfires_max > 0):
		f |= 32


	if v.heli != null and v.heli.door_gun != null:
		f |= 64


	if HULL_READOUT.wired(v, game):
		f |= 128
	b.put_u8(f)


	b.put_u8(v.net_damage())


	var held: = NetPause.holds()
	b.put_half(0.0 if held else v._speed)
	b.put_half(v._turret_yaw)
	b.put_half(v._mg_yaw)
	if layout & 64:
		b.put_half(v.gun_lay.elev if v.gun_lay != null else v._mg_pitch)
	b.put_u8(_u8(v._recoil))


	b.put_u8(clampi(roundi((0.0 if held else v._mg_flash) * 31.0), 0, 31)
		| ((v.hatch.net_bits() if v.hatch != null else 0) << 5))
	b.put_u8(_u8(v.hp / maxf(v.max_hp(), 1.0)))
	b.put_u8(v.bay.door_wire() if v.bay != null else 0)



	b.put_u8(clampi(v.bay.aboard(), 0, 255) if v.bay != null else 0)
	var ordered: = v.has_orders()
	var to: = v.order_point() if ordered else Vector3.INF
	var has_to: = to != Vector3.INF and to.is_finite()

	var nrq: int = mini(v.route_queue.size(), SoldierBrain.WAYPOINTS_MAX) if ordered else 0
	b.put_u8((1 if ordered else 0) | (2 if has_to else 0) | (4 if nrq > 0 else 0))
	if has_to:
		NetGame.put_v3(b, to)
	if nrq > 0:
		b.put_u8(nrq)
		for i in nrq:
			NetGame.put_v3(b, v.route_queue[i])
	if v.heli != null:
		b.put_u8(_u8(v.heli._rpm))


		b.put_u8(int(v.heli.state) | ((v.bay.rope_wire() if v.bay != null else 0) << 4))



		var rk: int = (v.heli.rockets & 31) if f & 32 else clampi(v.heli.rockets, 0, 31)
		b.put_u8(clampi(v.heli.flares, 0, 3) | (rk << 2)\
		| (128 if v.heli.rearm_short else 0))



		b.put_u8(clampi(int(ceil(v.heli.rearm_left())), 0, 127) | (128 if v.heli._going_home else 0))
		if f & 32:
			b.put_u8((clampi(v.heli.rockets, 0, 127) >> 5)\
			| (clampi(v.heli.hellfires, 0, 15) << 2))
	if v.launcher != null:
		b.put_half(v.launcher._yaw)
		b.put_half(v.launcher._elev)

		var sat: Vector3 = v.launcher.standing_at
		b.put_u8(1 if sat != Vector3.INF else 0)
		if sat != Vector3.INF:
			b.put_float(sat.x)
			b.put_float(sat.z)
			b.put_half(v.launcher.standing_r)

		b.put_u8(clampi(int(v.launcher.rounds), 0, 255))
		if v.launcher is HeavyArtilleryLauncher:
			b.put_u8(_u8((v.launcher as HeavyArtilleryLauncher)._deploy_f))

	if v.ammo != null:
		v.ammo.net_pack(b)
	if v.aad != null:
		v.aad.net_pack(b)

	if v.crates != null:
		b.put_u8(clampi(v.crates.stock, 0, 255))


	if v.radar != null:
		v.radar.net_pack(b)
	if v.bridger != null:
		v.bridger.net_pack(b)
	if f & 64:
		v.heli.door_gun.net_pack(b)
	if f & 128:
		HULL_READOUT.net_pack(v, b)


static func _u8(x: float) -> int:
	return clampi(roundi(x * 255.0), 0, 255)


func host_join_events() -> Array:
	var out: Array = []
	for iid in _track:
		var e: Array = _track[iid]
		var o = ng.obj(e[0])
		if o != null:
			out.append(_spawn_event(o, e[1], e[0]))
	for c in game.smokes:
		if is_instance_valid(c) and c.team >= 0:
			out.append([Ev.SMOKE, c.seat, c.team, c.take])
	return out




func reset_client() -> void :
	_bombers_seen = 0
	_sams_seen = 0
	_sam_ends = 0
	_flares_seen = 0
	_bombs_max = 0
	_dodged.clear()
	_rings.clear()
	_aboard_max = 0
	_orders_seen = false
	_last.clear()
	_wbox.clear()
	flown_rounds = 0


func client_unpack(kind: int, id: int, t: int, b: StreamPeerBuffer) -> void :
	var st: = {}
	match kind:
		K.VEHICLE:
			st = _unpack_vehicle(b)
		K.GRENADE:
			st[&"pos"] = NetGame.get_v3(b)
		K.DRONE:
			st[&"pos"] = NetGame.get_v3(b)
			st[&"yaw"] = b.get_half()
			st[&"state"] = b.get_u8()
		K.TUBE:
			st[&"yaw"] = b.get_half()
		K.BOMBER:
			st[&"pos"] = NetGame.get_v3(b)
			var qx: = b.get_half()
			var qy: = b.get_half()
			var qz: = b.get_half()
			var qw: = b.get_half()
			var q: = Quaternion(qx, qy, qz, qw)
			st[&"q"] = q.normalized() if q.length_squared() > 0.0001 else Quaternion.IDENTITY
			st[&"state"] = b.get_u8()
			st[&"bay"] = b.get_u8() / 255.0
			st[&"fires"] = b.get_u8()
		K.MISSILE:
			st[&"pos"] = NetGame.get_v3(b)
			st[&"vel"] = NetGame.get_v3h(b)
			st[&"ft"] = b.get_half()
	if not _rings.has(id):
		_rings[id] = []
	var ring: Array = _rings[id]


	var cid: = -1
	if NetGame.lean_tick and kind == K.VEHICLE and not ring.is_empty():
		var was: Array = ring[ring.size() - 1]
		var was_st: Dictionary = was[1]
		if (was_st[&"pos"] as Vector3) == (st[&"pos"] as Vector3):
			st[&"t"] = was_st[&"t"]
			if was_st == st:
				cid = int(was[2])
	st[&"t"] = t
	if cid < 0:
		_cid_next += 1
		cid = _cid_next
	ring.append([t, st, cid])
	if ring.size() > RING:
		ring.pop_front()


func _unpack_vehicle(b: StreamPeerBuffer) -> Dictionary:
	var st: = {}
	var layout: = b.get_u8()
	st[&"pos"] = NetGame.get_v3(b)
	if layout & 1:
		var qx: = b.get_half()
		var qy: = b.get_half()
		var qz: = b.get_half()
		var qw: = b.get_half()
		var q: = Quaternion(qx, qy, qz, qw)
		st[&"q"] = q.normalized() if q.length_squared() > 0.0001 else Quaternion.IDENTITY
	else:
		st[&"yaw"] = b.get_u16() / 65536.0 * TAU
	st[&"f"] = b.get_u8()
	st[&"dmg"] = b.get_u8()
	st[&"speed"] = b.get_half()
	st[&"ty"] = b.get_half()
	st[&"my"] = b.get_half()
	if layout & 64:
		st[&"mp"] = b.get_half()
	st[&"recoil"] = b.get_u8() / 255.0
	var fb: = b.get_u8()
	st[&"flash"] = float(fb & 31) / 31.0
	st[&"hatch"] = fb >> 5
	st[&"hp"] = b.get_u8() / 255.0
	st[&"door"] = b.get_u8()
	st[&"aboard"] = b.get_u8()
	var ob: = b.get_u8()
	st[&"orders"] = (ob & 1) != 0
	st[&"to"] = NetGame.get_v3(b) if (ob & 2) != 0 else Vector3.INF
	var rq: Array = []
	if (ob & 4) != 0:
		for i in b.get_u8():
			rq.append(NetGame.get_v3(b))
	st[&"rq"] = rq
	if layout & 1:
		st[&"rpm"] = b.get_u8() / 255.0
		st[&"hstate"] = b.get_u8()
		st[&"stores"] = b.get_u8()
		st[&"rearm"] = b.get_u8()
		if int(st[&"f"]) & 32:
			st[&"stores2"] = b.get_u8()
	if layout & 2:
		st[&"ly"] = b.get_half()
		st[&"le"] = b.get_half()
		if b.get_u8() == 1:
			st[&"sat"] = Vector2(b.get_float(), b.get_float())
			st[&"sr"] = b.get_half()
		else:
			st[&"sat"] = Vector2.INF
		st[&"lr"] = b.get_u8()
		if layout & 4:
			st[&"deploy"] = b.get_u8() / 255.0
	if layout & 8:
		st.merge(AmmoTruck.net_unpack(b))
	if layout & 16:
		st[&"crates"] = b.get_u8()
	if layout & 32:
		st.merge(RadarTruck.net_unpack(b))
	if layout & 128:
		st.merge(AirDefence.net_unpack(b))
	if int(st[&"f"]) & 16:
		BridgeLayer.net_read(b, st)

	if int(st[&"f"]) & 64:
		load(Helicopter.DOOR_GUN_PATH).net_read(b, st)
	if int(st[&"f"]) & 128:
		st[&"card"] = HULL_READOUT.net_unpack(b)
	return st


func host_physics(delta: float) -> void :
	if ng.test_running():
		_sample_ui()
		_test_drones_host(delta)
	if NET_ROPE_TEST.on and ng.is_live():
		NET_ROPE_TEST.host_tick(game, delta)
	if NET_M113_TEST.on and ng.is_live():
		NET_M113_TEST.host_tick(game, delta)
	if NET_MECH_TEST.on and ng.is_live():
		NET_MECH_TEST.host_tick(game, delta)
	if NET_UTILITY_TEST.on and ng.is_live():
		NET_UTILITY_TEST.host_tick(game, delta)
	if NET_MRAP_TEST.on and ng.is_live():
		NET_MRAP_TEST.host_tick(game, delta)
	if NET_JEEP_TEST.on and ng.is_live():
		NET_JEEP_TEST.host_tick(game, delta)
	if NET_UGV_TEST.on and ng.is_live():
		NET_UGV_TEST.host_tick(game, delta)
	if NET_BOUGHT_TEST.on and ng.is_live():
		NET_BOUGHT_TEST.host_tick(game, delta)
	if NET_ORDERED_TEST.on and ng.is_live():
		NET_ORDERED_TEST.host_tick(game, delta)
	if NET_BLIND_TAKE_TEST.on and ng.is_live():
		NET_BLIND_TAKE_TEST.host_tick(game, delta)
	if NET_SIGNS_TEST.on and ng.is_live():
		NET_SIGNS_TEST.host_tick(game, delta)
	if NET_DROP_TAKE_TEST.on and ng.is_live():
		NET_DROP_TAKE_TEST.host_tick(game, delta)
	if NET_CLIMB_TAKE_TEST.on and ng.is_live():
		NET_CLIMB_TAKE_TEST.host_tick(game, delta)
	if NET_CARRIER_TEST.on and ng.is_live():
		NET_CARRIER_TEST.host_tick(game, delta)
	if NET_AMMO_COOK_TEST.on and ng.is_live():
		NET_AMMO_COOK_TEST.host_tick(game, delta)
	if NET_HESCO_TEST.on and ng.is_live():
		NET_HESCO_TEST.host_tick(game, delta)
	if NET_OUTPOST_TEST.on:
		NET_OUTPOST_TEST.host_tick(game, delta, ng.is_live())
	if NET_TOS_TEST.on and ng.is_live():
		NET_TOS_TEST.host_tick(game, delta)
	if NET_GRAD_TEST.on and ng.is_live():
		NET_GRAD_TEST.host_tick(game, delta)
	if NET_BM13_TEST.on and ng.is_live():
		NET_BM13_TEST.host_tick(game, delta)
	if NET_PIT_TEST.on and ng.is_live():
		NET_PIT_TEST.host_tick(game, delta)
	if NET_T90_TEST.on and ng.is_live():
		NET_T90_TEST.host_tick(game, delta)
	if NET_ZU_TEST.on and ng.is_live():
		NET_ZU_TEST.host_tick(game, delta)
	if NET_BLOCK_FALL_TEST.on and ng.is_live():
		NET_BLOCK_FALL_TEST.host_tick(game, delta)
	if NET_FLAGS_TEST.on and ng.is_live():
		NET_FLAGS_TEST.host_tick(game, delta)
	if NET_MASS_BLOW_TEST.on and ng.is_live():
		NET_MASS_BLOW_TEST.host_tick(game, delta)
	if NET_DEPOTS_TEST.on and ng.is_live():
		NET_DEPOTS_TEST.host_tick(game, delta)
	if NET_ASSAULT_TEST.on and ng.is_live():
		NET_ASSAULT_TEST.host_tick(game, delta)
	if NET_FRONT_SIGHT_TEST.on and ng.is_live():
		NET_FRONT_SIGHT_TEST.host_tick(game, delta)
	if NET_PAPER_TEST.on and ng.is_live():
		NET_PAPER_TEST.host_tick(game, delta)
	if NET_REPAIR_TEST.on and ng.is_live():
		NET_REPAIR_TEST.host_tick(game, delta)
	if NET_QUIET_TEST.on and ng.is_live():
		NET_QUIET_TEST.host_tick(game, delta)
	if NET_DIRECT_TEST.on and ng.is_live():
		NET_DIRECT_TEST.host_tick(game, delta)
	if NET_NEW_ORDERS_TEST.on and ng.is_live():
		NET_NEW_ORDERS_TEST.host_tick(game, delta)
	if NET_CEASE_TEST.on and ng.is_live():
		NET_CEASE_TEST.host_tick(game, delta)
	if NET_MORTAR_SMOKE_TEST.on and ng.is_live():
		NET_MORTAR_SMOKE_TEST.host_tick(game, delta)
	if NET_DUG_PLACE_TEST.on and ng.is_live():
		NET_DUG_PLACE_TEST.host_tick(game, delta)
	if NET_SQUADS_TEST.on and ng.is_live():
		NET_SQUADS_TEST.host_tick(game, delta)
	if NET_CTRL_GROUPS_TEST.on and ng.is_live():
		NET_CTRL_GROUPS_TEST.host_tick(game, delta)
	if NET_OWN_SQUADS_TEST.on and ng.is_live():
		NET_OWN_SQUADS_TEST.host_tick(game, delta)




func _sample_ui() -> void :
	var n: = 0
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead:
			continue
		if v.bay != null:
			n += v.bay.aboard()
		if v.has_orders():
			_orders_seen = true
	_aboard_max = maxi(_aboard_max, n)


func client_physics(rt: int) -> void :
	if ng.test_running():
		_sample_ui()
		_test_drones_client()
	if NET_ROPE_TEST.on:
		NET_ROPE_TEST.client_tick(game)
	if NET_M113_TEST.on:
		NET_M113_TEST.client_tick(game)
	if NET_MECH_TEST.on:
		NET_MECH_TEST.client_tick(game)
	if NET_UTILITY_TEST.on:
		NET_UTILITY_TEST.client_tick(game)
	if NET_BOUGHT_TEST.on:
		NET_BOUGHT_TEST.client_tick(game)
	if NET_ORDERED_TEST.on:
		NET_ORDERED_TEST.client_tick(game)
	if NET_BLIND_TAKE_TEST.on:
		NET_BLIND_TAKE_TEST.client_tick(game)
	if NET_SIGNS_TEST.on:
		NET_SIGNS_TEST.client_tick(game)
	if NET_DROP_TAKE_TEST.on:
		NET_DROP_TAKE_TEST.client_tick(game)
	if NET_CLIMB_TAKE_TEST.on:
		NET_CLIMB_TAKE_TEST.client_tick(game)
	if NET_MRAP_TEST.on:
		NET_MRAP_TEST.client_tick(game)
	if NET_JEEP_TEST.on:
		NET_JEEP_TEST.client_tick(game)
	if NET_UGV_TEST.on:
		NET_UGV_TEST.client_tick(game)
	if NET_CARRIER_TEST.on:
		NET_CARRIER_TEST.client_tick(game)
	if NET_AMMO_COOK_TEST.on:
		NET_AMMO_COOK_TEST.client_tick(game)
	if NET_HESCO_TEST.on:
		NET_HESCO_TEST.client_tick(game)
	if NET_OUTPOST_TEST.on:
		NET_OUTPOST_TEST.client_tick(game)
	if NET_TOS_TEST.on:
		NET_TOS_TEST.client_tick(game)
	if NET_GRAD_TEST.on:
		NET_GRAD_TEST.client_tick(game)
	if NET_BM13_TEST.on:
		NET_BM13_TEST.client_tick(game)
	if NET_PIT_TEST.on:
		NET_PIT_TEST.client_tick(game)
	if NET_T90_TEST.on:
		NET_T90_TEST.client_tick(game)
	if NET_ZU_TEST.on:
		NET_ZU_TEST.client_tick(game)
	if NET_BLOCK_FALL_TEST.on:
		NET_BLOCK_FALL_TEST.client_tick(game)
	if NET_FLAGS_TEST.on:
		NET_FLAGS_TEST.client_tick(game)
	if NET_DEPOTS_TEST.on:
		NET_DEPOTS_TEST.client_tick(game)
	if NET_FIRE_AT_WILL_TEST.on:
		NET_FIRE_AT_WILL_TEST.client_tick(game)
	if NET_CAMPAIGN_NOTE_TEST.on:
		NET_CAMPAIGN_NOTE_TEST.client_tick(game)
	if NET_MASS_BLOW_TEST.on:
		NET_MASS_BLOW_TEST.client_tick(game)
	if NET_ASSAULT_TEST.on:
		NET_ASSAULT_TEST.client_tick(game)
	if NET_FRONT_SIGHT_TEST.on:
		NET_FRONT_SIGHT_TEST.client_tick(game)
	if NET_REPAIR_TEST.on:
		NET_REPAIR_TEST.client_tick(game)
	if NET_QUIET_TEST.on:
		NET_QUIET_TEST.client_tick(game, game.get_physics_process_delta_time())
	if NET_DIRECT_TEST.on:
		NET_DIRECT_TEST.client_tick(game, game.get_physics_process_delta_time())
	if NET_NEW_ORDERS_TEST.on:
		NET_NEW_ORDERS_TEST.client_tick(game, game.get_physics_process_delta_time())
	if NET_CEASE_TEST.on:
		NET_CEASE_TEST.client_tick(game, game.get_physics_process_delta_time())
	if NET_MORTAR_SMOKE_TEST.on:
		NET_MORTAR_SMOKE_TEST.client_tick(game, game.get_physics_process_delta_time())
	if NET_DUG_PLACE_TEST.on:
		NET_DUG_PLACE_TEST.client_tick(game, game.get_physics_process_delta_time())
	if NET_SQUADS_TEST.on:
		NET_SQUADS_TEST.client_tick(game)
	if NET_CTRL_GROUPS_TEST.on:
		NET_CTRL_GROUPS_TEST.client_tick(game)
	if NET_OWN_SQUADS_TEST.on:
		NET_OWN_SQUADS_TEST.client_tick(game)
	var lean: = NetGame.lean_tick
	for id in _rings:
		var o = ng.obj(id)
		if o == null:
			continue
		var ring: Array = _rings[id]
		if ring.is_empty():
			continue
		var ai: = 0
		if lean:

			var ri: = ring.size() - 1
			while ri > 0 and int(ring[ri][0]) > rt:
				ri -= 1
			ai = ri
		else:
			for i in ring.size():
				if int(ring[i][0]) <= rt:
					ai = i
				else:
					break
		var a: Dictionary = ring[ai][1]
		var bd: Dictionary = a
		var tt: = 0.0
		var next: = ai + 1 < ring.size() and int(ring[ai][0]) <= rt
		if next:
			bd = ring[ai + 1][1]
			var t0: = int(ring[ai][0])
			var t1: = int(ring[ai + 1][0])
			tt = clampf(float(rt - t0) / float(maxi(t1 - t0, 1)), 0.0, 1.0)
		if o is Vehicle:
			var v: Vehicle = o
			if lean and v.heli == null:


				var cid: = int(ring[ai][2])
				var same: = next and cid == int(ring[ai + 1][2])
				if same and v.net_cid == cid and v.transform == v.net_xf:
					ng.rest_skips += 1
					if NetGame.lean_audit:
						ng.rest_checked += 1
						if not is_equal_approx(v._turret_yaw, float(a[&"ty"])) or not is_equal_approx(v._mg_yaw, float(a[&"my"]))\
						or not is_equal_approx(v._speed, float(a[&"speed"])):
							ng.rest_diffs += 1
							ng._rest_said += 1
							if ng._rest_said <= 12:
								print("[leantick] hull %s at rest: its turret, its gun or its speed differs from its sample" % v.name)
					continue


				if v.kind == Vehicle.Kind.TRUCK and LorryBudget.level > 0 and not LorryBudget.far_turn(v):
					v.net_cid = -1
					continue
				_apply_vehicle(v, a, bd, tt, int(_last.get(id, -1)) != int(ring[ai][0]))
				_last[id] = int(ring[ai][0])
				if same:
					v.net_cid = cid
					v.net_xf = v.transform
				else:
					v.net_cid = -1
				continue
			_apply_vehicle(o, a, bd, tt, int(_last.get(id, -1)) != int(ring[ai][0]))
			_last[id] = int(ring[ai][0])
		elif o is Grenade:
			(o as Node3D).global_position = (a[&"pos"] as Vector3).lerp(bd[&"pos"], tt)


			(o as Grenade).sync_storey()
		elif o is FPVDrone:
			var d: FPVDrone = o
			d.global_position = (a[&"pos"] as Vector3).lerp(bd[&"pos"], tt)
			d._yaw = lerp_angle(float(a[&"yaw"]), float(bd[&"yaw"]), tt)
			d.state = int(a[&"state"]) & 127
		elif o is MortarEmplacement:
			var m: MortarEmplacement = o
			m._yaw = lerp_angle(float(a[&"yaw"]), float(bd[&"yaw"]), tt)
			m.rotation.y = m._yaw
			m.yaw_changed()
		elif o is SamMissile:
			var m: SamMissile = o
			if m.flying:
				m.net_state((a[&"pos"] as Vector3).lerp(bd[&"pos"], tt), 
					(a[&"vel"] as Vector3).lerp(bd[&"vel"], tt), 
					lerpf(float(a[&"ft"]), float(bd[&"ft"]), tt))
		elif o is Bomber:
			var bm: Bomber = o
			bm.puppet_apply((a[&"pos"] as Vector3).lerp(bd[&"pos"], tt), 
				(a[&"q"] as Quaternion).slerp(bd[&"q"], tt), int(bd[&"state"]), 
				lerpf(float(a[&"bay"]), float(bd[&"bay"]), tt), int(bd.get(&"fires", 0)))


func _apply_vehicle(v: Vehicle, a: Dictionary, bd: Dictionary, tt: float, 
		fresh: bool) -> void :
	var pos: Vector3 = (a[&"pos"] as Vector3).lerp(bd[&"pos"], tt)
	if a.has(&"q"):
		var q: Quaternion = (a[&"q"] as Quaternion).slerp(bd[&"q"], tt)
		v.global_transform = Transform3D(Basis(q), pos)
	else:
		v.global_position = pos
		v.global_basis = Basis(Vector3.UP, lerp_angle(float(a[&"yaw"]), float(bd[&"yaw"]), tt))
	v._turret_yaw = lerp_angle(float(a[&"ty"]), float(bd[&"ty"]), tt)
	v._mg_yaw = lerp_angle(float(a[&"my"]), float(bd[&"my"]), tt)
	if a.has(&"mp") and bd.has(&"mp"):
		var mp: = lerpf(float(a[&"mp"]), float(bd[&"mp"]), tt)

		if v.gun_lay != null:
			v.gun_lay.elev = mp
		else:
			v._mg_pitch = mp
	if v.launcher != null and a.has(&"ly"):
		v.launcher._yaw = lerp_angle(float(a[&"ly"]), float(bd[&"ly"]), tt)
		v.launcher._elev = lerpf(float(a[&"le"]), float(bd[&"le"]), tt)
		v.launcher._apply_lay()

		if bd.has(&"sat"):
			var sat: Vector2 = bd[&"sat"]
			if sat == Vector2.INF:
				v.launcher.standing_at = Vector3.INF
			else:
				v.launcher.standing_at = Vector3(sat.x, 0.0, sat.y)
				v.launcher.standing_r = float(bd.get(&"sr", 0.0))

		if v.launcher is TosLauncher and bd.has(&"lr"):
			(v.launcher as TosLauncher).net_rounds(int(bd[&"lr"]))

		elif v.launcher is Bm13Launcher and bd.has(&"lr"):
			(v.launcher as Bm13Launcher).net_rounds(int(bd[&"lr"]))

	if v.aad != null and a.has(&"aelev") and bd.has(&"aelev"):
		v.aad.net_apply(a, bd, tt)

	if v.heli != null and v.heli.door_gun != null and a.has(&"dgun"):
		v.heli.door_gun.net_apply(a, bd, tt)
	if v.heli != null and a.has(&"rpm"):
		v.heli._rpm = lerpf(float(a[&"rpm"]), float(bd[&"rpm"]), tt)
		var dt: = float(maxi(int(bd[&"t"]) - int(a[&"t"]), 1)) * 1e-06
		v.heli._vel = ((bd[&"pos"] as Vector3) - (a[&"pos"] as Vector3)) / dt\
		if bd != a else Vector3.ZERO
	if not fresh:
		return
	var f: int = a[&"f"]
	v._speed = a[&"speed"]
	v._recoil = maxf(v._recoil, float(a[&"recoil"]))
	v._mg_flash = maxf(v._mg_flash, float(a[&"flash"]))
	if v.hatch != null:
		v.hatch.net_apply(int(a.get(&"hatch", 0)))
	v.hp = float(a[&"hp"]) * v.max_hp()
	if (f & 2) != 0:
		v.tracks_dead = true




	if a.has(&"dmg") and not v.dead:
		v.net_apply_damage(int(a[&"dmg"]))
	if v.bay != null:
		v.bay.door_unwire(int(a[&"door"]))
	v.net_aboard = int(a.get(&"aboard", 0))
	v.net_orders = bool(a.get(&"orders", false))
	v.net_to = a.get(&"to", Vector3.INF)
	v.route_queue = a.get(&"rq", [])
	if v.heli != null and a.has(&"hstate"):
		v.heli.state = int(a[&"hstate"]) & 15
		if v.bay != null:
			v.bay.net_ropes = (int(a[&"hstate"]) >> 4) & 3
		v.heli._damaged = (f & 8) != 0
		if a.has(&"stores"):
			var sb: = int(a[&"stores"])
			v.heli.flares = sb & 3
			v.heli.rockets = (sb >> 2) & 31
			v.heli.rearm_short = (sb & 128) != 0
			if a.has(&"stores2"):
				var s2: = int(a[&"stores2"])
				v.heli.rockets |= (s2 & 3) << 5
				v.heli.hellfires = (s2 >> 2) & 15
		if a.has(&"rearm"):
			v.heli.net_rearm_left = float(int(a[&"rearm"]) & 127)
			v.heli._going_home = (int(a[&"rearm"]) & 128) != 0
	if a.has(&"deploy") and v.launcher is HeavyArtilleryLauncher:
		(v.launcher as HeavyArtilleryLauncher)._set_deployment(float(a[&"deploy"]))

	if a.has(&"card"):
		HULL_READOUT.net_apply(v, a[&"card"])
	if v.ammo != null and a.has(&"adoor"):
		v.ammo.net_apply(a)
	if v.radar != null and a.has(&"rstate"):
		v.radar.net_apply(a)
	if v.bridger != null and a.has(&"bstate"):
		v.bridger.net_apply(a)
	if v.crates != null and a.has(&"crates"):
		v.crates.net_apply(int(a[&"crates"]))


func apply_event(ev: Array) -> void :
	match int(ev[0]):
		Ev.SPAWN_V:
			_spawn_vehicle(int(ev[1]), ev[2])
		Ev.SPAWN_G:
			_spawn_grenade(int(ev[1]), ev[2])
		Ev.SPAWN_D:
			_spawn_drone(int(ev[1]), ev[2])
		Ev.SPAWN_M:
			_spawn_tube(int(ev[1]), ev[2])
		Ev.SPAWN_B:
			_spawn_bomber(int(ev[1]), ev[2])
		Ev.SPAWN_S:
			_spawn_sam(int(ev[1]), ev[2])
		Ev.SAM_END:
			var m = ng.obj(int(ev[1]))
			if m is SamMissile and (m as SamMissile).flying:
				_sam_ends += 1
				(m as SamMissile).net_end(ev[2], int(ev[3]))
		Ev.VDMG:
			var dv = ng.obj(int(ev[1]))
			if dv is Vehicle:
				(dv as Vehicle).net_apply_damage(int(ev[2]))
		Ev.FLARES:
			var hv = ng.obj(int(ev[1]))
			if hv is Vehicle:
				_flares_seen += 1
				HeliFlares.fire(game, hv, int(ev[2]))
				if (hv as Vehicle).heli != null:
					var h: Helicopter = (hv as Vehicle).heli
					h.flares = maxi(h.flares - 1, 0)
		Ev.DESPAWN:
			_despawn(int(ev[1]))
		Ev.VFORCE:
			var fv = ng.obj(int(ev[1]))
			if fv is Vehicle:
				(fv as Vehicle).force = int(ev[2])
		Ev.VDIE:
			var v = ng.obj(int(ev[1]))
			if v is Vehicle:
				(v as Vehicle).puppet_die(ev[2])
		Ev.WBOX:
			_wreck_box(ev)
		Ev.EXPIRE:
			_expire(int(ev[1]))
		Ev.PROJ:
			_fly(ev)
		Ev.SMOKE:
			var c: = SmokeCloud.new()
			game.add_child(c)
			c.ignite(ev[1], int(ev[2]), int(ev[3]) if ev.size() > 3 else -1)
			game.register_smoke(c)
		Ev.MSMOKE:

			var ms = ng.obj(int(ev[1]))
			if ms is Soldier and is_instance_valid(ms):
				var mst = (ms as Soldier).mortar_team
				if mst is MortarTeam and is_instance_valid(mst):
					(mst as MortarTeam).net_smoke(ev[2], float(ev[3]), ev[4], int(ev[5]))
		Ev.APS:
			var t = ng.obj(int(ev[1]))
			if t is Vehicle and (t as Vehicle).ammo != null:
				(t as Vehicle).ammo.net_intercept(ev[2], int(ev[3]))
			else:
				Rocket.intercept_burst(game, ev[2], -1)
		Ev.HDOWN:
			var h = ng.obj(int(ev[1]))
			if h is Vehicle and (h as Vehicle).heli != null:
				(h as Vehicle).global_transform = Transform3D(Basis(ev[3] as Quaternion), ev[2])
				(h as Vehicle).heli.net_impact(ev[4])
		Ev.VHIT:
			var hv = ng.obj(int(ev[1]))
			if hv is Vehicle:
				(hv as Vehicle).net_hit(ev[2], int(ev[3]), float(ev[4]))
				hits_seen += 1
		Ev.DCRASH:
			var dr = ng.obj(int(ev[1]))
			if dr is FPVDrone:
				(dr as FPVDrone).net_tumble(int(ev[2]), int(ev[3]), ev[4], bool(ev[5]))
			else:


				_crash_orphans += 1
		Ev.DKNOCK:
			var dk = ng.obj(int(ev[1]))
			if dk is FPVDrone:
				(dk as FPVDrone).net_knock(ev[2], ev[3], float(ev[4]), int(ev[5]))
		Ev.BDOWN:
			var bd = ng.obj(int(ev[1]))
			if bd is Bomber:
				_bombers_downed_seen += 1
				(bd as Bomber).net_shot_down(int(ev[2]), int(ev[3]), int(ev[4]))
		Ev.BWRECK:
			_wrecks_seen += 1
			BomberWreck.from_net(game, ev[2] if ev[2] is Dictionary else {})


func apply_world_silently(ev: Array) -> void :
	match int(ev[0]):
		Ev.WBOX:
			_wreck_box(ev)
		Ev.EXPIRE:
			_expire(int(ev[1]))
		Ev.BWRECK:
			BomberWreck.from_net(game, ev[2] if ev[2] is Dictionary else {}, true)



var _sent_ms: = {}

var _told_v: = PackedStringArray()
var _skipped_v: = PackedStringArray()


func _spawn_vehicle(id: int, d: Dictionary) -> void :
	if ng.obj(id) != null:
		if ng._test_child:
			_skipped_v.append(str(d.get("name", "?")))
		return
	if ng._test_child:
		_told_v.append(str(d.get("name", "?")))
	var v: = Vehicle.new()
	v.net_puppet = true
	v.name = "%s_n" % str(d.get("name", "Vehicle"))


	v.variant = int(d.get("var", -1))

	if d.has("rl"):
		Vehicle.OPEN_LORRY.mark(v, int(d.get("rl", 0)))
	game.add_child(v)
	var yaw: = float(d.get("yaw", 0.0))
	var at: Vector3 = d.get("pos", Vector3.ZERO)
	v.setup(game, int(d.get("kind", 0)), int(d.get("team", 0)), at, 
		Vector3( - sin(yaw), 0.0, - cos(yaw)))
	v.force = int(d.get("f", 0))
	if int(d.get("cu", -1)) >= 0:
		v.set_meta(&"campaign_unit", int(d.get("cu", -1)))
	v.global_position = at
	v.player = bool(d.get("player", false))



	if v.bay != null:
		v.bay.set_physics_process(false)
	if v.launcher != null:
		v.launcher.set_physics_process(false)
	v.reset_physics_interpolation()
	game.vehicles.append(v)
	ng.bind(id, v)
	if _wbox.has(id):
		v.wreck_boxed = true
		v.wreck_box_id = int(_wbox[id])
	if v.foliage != null and d.has("fol"):
		v.foliage.set_gone(d["fol"])
	if bool(d.get("dead", false)):

		v.puppet_die({"still": true, "cook": false})


func _spawn_grenade(id: int, d: Dictionary) -> void :
	if ng.obj(id) != null:
		return
	var g: Grenade = SmokeGrenade.new() if bool(d.get("smoke", false)) else Grenade.new()
	g.net_cosmetic = true
	game.add_child(g)
	g.launch(game, null, int(d.get("team", 0)), d.get("pos", Vector3.ZERO), Vector3.ZERO)
	ng.bind(id, g)


func _spawn_drone(id: int, d: Dictionary) -> void :
	if ng.obj(id) != null:
		return
	var dr: = FPVDrone.new()
	dr.net_puppet = true
	game.add_child(dr)
	dr.launch(game, null, int(d.get("team", 0)), d.get("pos", Vector3.ZERO), 
		d.get("area", Vector3.ZERO), float(d.get("radius", 26.0)))
	ng.bind(id, dr)
	var c = d.get("crash", null)
	if c is Array and (c as Array).size() >= 4:
		dr.net_tumble(int(c[0]), int(c[1]), c[2], bool(c[3]))





func _spawn_sam(id: int, d: Dictionary) -> void :
	if ng.obj(id) != null:
		return
	var m: = SamMissile.new()
	m.net_cosmetic = true
	_sams_seen += 1
	game.add_child(m)
	var tg = ng.obj(int(d.get("target", 0)))
	m.launch(game, null, int(d.get("team", 0)), int(d.get("type", 0)), 
		d.get("pos", Vector3.ZERO), d.get("vel", Vector3.UP), 
		tg if (tg is Vehicle or tg is Bomber) else null)
	m.net_state(d.get("pos", Vector3.ZERO), d.get("vel", Vector3.UP), 
		float(d.get("t", 0.0)))
	ng.bind(id, m)



	if float(d.get("t", 0.0)) < 0.3:
		var by = ng.obj(int(d.get("by", 0)))
		var dir: Vector3 = d.get("vel", Vector3.UP)
		dir = dir.normalized() if dir.length_squared() > 0.0001 else Vector3.UP
		if by is Vehicle and (by as Vehicle).aad != null:
			(by as Vehicle).aad.net_launched(d.get("pos", Vector3.ZERO), dir)
		elif by is Soldier and by.has_method("manpads_net_launched"):
			by.manpads_net_launched(d.get("pos", Vector3.ZERO), dir)




func _spawn_bomber(id: int, d: Dictionary) -> void :
	if ng.obj(id) != null:
		return
	var bm: = Bomber.new()
	bm.net_puppet = true
	_bombers_seen += 1
	bm.name = "%s_n" % str(d.get("name", "Strike"))
	game.add_child(bm)
	bm.launch(game, int(d.get("team", 0)), d.get("from", Vector3.ZERO), 
		d.get("to", Vector3.ZERO), int(d.get("seed", 0)))
	bm.set_physics_process(false)
	bm.puppet_apply(d.get("pos", bm.global_position), d.get("q", Quaternion.IDENTITY), 
		int(d.get("state", 0)), float(d.get("bay", 0.0)))
	game.bombers.append(bm)
	ng.bind(id, bm)


func _spawn_tube(id: int, d: Dictionary) -> void :
	if ng.obj(id) != null:
		return
	var t: = MortarEmplacement.new()
	game.add_child(t)
	t.setup(game, int(d.get("team", 0)), d.get("pos", Vector3.ZERO), null)
	t._yaw = float(d.get("yaw", 0.0))
	t.rotation.y = t._yaw


	t.place_box()
	ng.bind(id, t)


func _despawn(id: int) -> void :
	var o = ng.obj(id)
	_rings.erase(id)
	_last.erase(id)
	ng.unbind(id)
	if o == null:
		return
	if o is Vehicle:
		game.vehicles.erase(o)
		if not game._sinking.has(o):
			(o as Node).queue_free()
	elif o is FPVDrone:
		(o as FPVDrone)._end()
	elif o is Grenade:
		game.grenades.erase(o)
		(o as Node).queue_free()
	elif o is Bomber:
		game.bombers.erase(o)
		(o as Bomber).live = false
		(o as Node).queue_free()
	elif o is SamMissile:


		var m: SamMissile = o
		if m.flying:
			m.flying = false
			m._finish()
		else:
			m.queue_free()
	else:
		(o as Node).queue_free()


func _wreck_box(ev: Array) -> void :
	var box_id: = game.arena.add_box(ev[2], ev[3], null, 
		{"phantom": true, "walk": bool(ev[4])})
	_wbox[int(ev[1])] = box_id
	var v = ng.obj(int(ev[1]))
	if v is Vehicle:
		(v as Vehicle).wreck_boxed = true
		(v as Vehicle).wreck_box_id = box_id


func _expire(vid: int) -> void :
	var bid: = int(_wbox.get(vid, -1))
	if bid >= 0:
		game.arena.remove_box(bid)
	_wbox.erase(vid)
	var v = ng.obj(vid)
	_rings.erase(vid)
	_last.erase(vid)
	ng.unbind(vid)
	if v is Vehicle and not game._sinking.has(v):
		var hull: Vector3 = Vehicle.HULL[(v as Vehicle).kind]
		game.vehicles.erase(v)
		(v as Vehicle).set_physics_process(false)
		(v as Vehicle).collision_layer = 0
		game._sink_and_free(v, hull.y + 1.0, Game.CLEANUP_SINK_WRECK)



func _fly(ev: Array) -> void :
	var by = ng.obj(int(ev[2]))
	var team: = int(ev[3])
	var from: Vector3 = ev[4]
	var v: Vector3 = ev[5]
	var extra: = float(ev[6])
	match int(ev[1]):
		P.SHELL:
			var p: = Shell.new()
			p.net_cosmetic = true


			p.fuse_after = extra
			game.add_child(p)
			p.launch(game, by, team, from, v)
		P.ROCKET:
			var p: = Rocket.new()
			p.net_cosmetic = true
			game.add_child(p)
			p.launch(game, by, team, from, v, extra)



			if by is Soldier and game.has_method("rpg_launch_fx"):
				var man: = by as Soldier
				game.rpg_launch_fx(from, man.rpg_venturi_point(from, v.normalized()), 
					v.normalized(), man.global_position.y)
		P.CANNON:
			var p: = CannonShell.new()
			p.net_cosmetic = true
			game.add_child(p)
			p.launch(game, by, team, from, v)
		P.HELI_ROCKET:
			var p: = HeliRocket.new()
			p.net_cosmetic = true
			game.add_child(p)
			p.launch(game, by, team, from, v, extra)
		P.HELLFIRE:


			_hellfires_seen += 1
			var p = Helicopter.hellfire_script().new()
			p.net_cosmetic = true
			var to = ng.obj(int(extra)) if extra > 0.0 else null
			p.guide_to = to as Node3D if to is Node3D else null
			if by is Vehicle and (by as Vehicle).heli != null:
				var rail: MeshInstance3D = (by as Vehicle).heli.next_rail()
				if rail != null and rail.mesh != null:
					p.round_mesh = rail.mesh
			game.add_child(p)
			p.launch(game, by, team, from, v, 
				from.distance_to((to as Node3D).global_position) if to is Node3D else 0.0)
		P.SPIKE:




			var sm: = SpikeMissile.new()
			sm.net_cosmetic = true

			if extra < 0.0:
				sm.miss_side = -1 if fposmod( - extra, 1.0) < 0.5 else 1
				extra = floorf( - extra)
			var aim_at = ng.obj(int(extra)) if extra > 0.0 else null
			sm.guide_to = aim_at as Node3D if aim_at is Node3D else null
			game.add_child(sm)
			sm.launch(game, by, team, from, v, from.distance_to((aim_at as Node3D).global_position)
				if aim_at is Node3D else 0.0)
			var bore: = v.normalized() if v.length_squared() > 1e-06 else Vector3.FORWARD
			SpikeMissile.launch_fx(game, by, from, from - bore * 0.94, bore, from.y - 0.84, false)
			flown_rounds += 1
			return
		P.GRAD:
			var p: = GradRocket.new()
			p.net_cosmetic = true

			p.coast = extra > 0.0
			game.add_child(p)
			p.launch(game, by, team, from, v)
		P.TOS:


			var p: = TosRocket.new()
			p.net_cosmetic = true
			p.coast = extra > 0.0
			game.add_child(p)
			p.launch(game, by, team, from, v)
			if by is Vehicle and (by as Vehicle).launcher is TosLauncher:
				((by as Vehicle).launcher as TosLauncher).net_fired(from, v)
			flown_rounds += 1
			return
		P.MORTAR:
			var p: = MortarBomb.new()
			p.net_cosmetic = true


			p.smoke = extra > 0.0
			game.add_child(p)
			p.launch(game, by, team, from, v)
		P.HEAVY:
			var p: = HeavyArtilleryShell.new()
			p.net_cosmetic = true


			var code: = HowitzerFuze.net_decode(extra)
			p.air = code.y == 1

			p.air_take = code.z


			if code.x > 0:
				var on_unit = ng.obj(code.x)
				if on_unit is Node3D and is_instance_valid(on_unit):
					p.steer_to = on_unit
					p.steer_max = GunZeroing.STEER_MAX
			game.add_child(p)
			p.launch(game, by, team, from, v)

			if by is Vehicle and (by as Vehicle).launcher is HowitzerLauncher:
				((by as Vehicle).launcher as HowitzerLauncher).net_fired(from, v)
		P.AIR_BOMB:


			var p: = AirBomb.new()
			p.net_cosmetic = true
			game.add_child(p)
			p.launch(game, by, team, from, v)
			flown_rounds += 1
			var falling: = 0
			for c in game.get_children():
				if c is AirBomb and (c as AirBomb).live:
					falling += 1
			_bombs_max = maxi(_bombs_max, falling)
			return
		_:
			return
	flown_rounds += 1


	var dir: = v.normalized() if v.length_squared() > 0.0001 else Vector3.FORWARD
	if by is MortarEmplacement:
		(by as MortarEmplacement)._report(from)
	elif int(ev[1]) == P.MORTAR:




		var tube: = MortarEmplacement.nearest(from, 2.5)
		if tube != null:
			tube._report(from)
	elif by is Vehicle:
		(by as Vehicle)._recoil = 1.0
		game.gun_flash(from, dir, 2.4)



		if int(ev[1]) == P.SHELL or int(ev[1]) == P.ROCKET:
			(by as Vehicle)._reveal()






		if int(ev[1]) == P.SHELL and game.has_method("spawn_muzzle_blast") and (by as Vehicle).kind == Vehicle.Kind.BMP:
			if not VehicleGunSmoke.main_100(by as Vehicle, from, dir):
				game.spawn_muzzle_blast(from, dir, 1.35, &"cannon")
		elif int(ev[1]) == P.SHELL and game.has_method("spawn_muzzle_blast"):
			game.spawn_muzzle_blast(from, dir)
		elif int(ev[1]) == P.CANNON and (by as Vehicle).is_ifv() and game.has_method("spawn_muzzle_blast"):
			if not VehicleGunSmoke.cannon(by as Vehicle, from, dir):
				game.spawn_muzzle_blast(from, dir, 0.9 if (by as Vehicle).kind == Vehicle.Kind.BRADLEY else 1.0, 
					&"cannon")
	elif by is Soldier:
		game.gun_flash(from, dir, 1.6)




func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.SPAWN_V, Ev.SPAWN_G, Ev.SPAWN_D, Ev.SPAWN_M, Ev.SPAWN_B, Ev.SPAWN_S, Ev.VDIE, \
		Ev.BWRECK:
			b.put_u32(ev[1])
			b.put_var(ev[2], false)
		Ev.BDOWN:
			b.put_u32(ev[1])
			b.put_u32(ev[2])
			b.put_8(ev[3])
			b.put_8(ev[4])
		Ev.SAM_END:
			b.put_u32(ev[1])
			NetGame.put_v3(b, ev[2])
			b.put_u8(ev[3])
		Ev.FLARES:
			b.put_u32(ev[1])
			b.put_u32(ev[2])
		Ev.VFORCE:
			b.put_u32(ev[1])
			b.put_u8(ev[2])
		Ev.VDMG:
			b.put_u32(ev[1])
			b.put_u8(ev[2])
		Ev.DESPAWN, Ev.EXPIRE:
			b.put_u32(ev[1])
		Ev.WBOX:
			b.put_u32(ev[1])
			NetGame.put_v3(b, ev[2])
			NetGame.put_v3(b, ev[3])
			b.put_u8(1 if ev[4] else 0)
		Ev.PROJ:
			b.put_u8(ev[1])
			b.put_u32(ev[2])
			b.put_8(ev[3])
			NetGame.put_v3(b, ev[4])
			NetGame.put_v3(b, ev[5])
			b.put_float(ev[6])
		Ev.SMOKE:
			NetGame.put_v3(b, ev[1])
			b.put_8(ev[2])

			b.put_8(int(ev[3]) if ev.size() > 3 else -1)
		Ev.MSMOKE:
			b.put_u32(ev[1])
			NetGame.put_v3(b, ev[2])
			b.put_half(float(ev[3]))
			b.put_half((ev[4] as Vector3).x)
			b.put_half((ev[4] as Vector3).z)
			b.put_u8(clampi(int(ev[5]), 0, 255))
		Ev.APS:
			b.put_u32(ev[1])
			NetGame.put_v3(b, ev[2])
			b.put_u8(ev[3])
		Ev.DCRASH:
			b.put_u32(ev[1])
			b.put_u32(ev[2])
			b.put_u8(ev[3])
			NetGame.put_v3(b, ev[4])
			b.put_u8(1 if ev[5] else 0)
		Ev.DKNOCK:
			b.put_u32(ev[1])
			NetGame.put_v3(b, ev[2])
			NetGame.put_v3(b, ev[3])
			b.put_half(ev[4])
			b.put_u8(ev[5])
		Ev.HDOWN:
			b.put_u32(ev[1])
			NetGame.put_v3(b, ev[2])
			var q: Quaternion = ev[3]
			b.put_float(q.x)
			b.put_float(q.y)
			b.put_float(q.z)
			b.put_float(q.w)
			NetGame.put_v3(b, ev[4])
		Ev.VHIT:
			b.put_u32(ev[1])
			NetGame.put_v3(b, ev[2])
			b.put_u8(ev[3])
			b.put_half(ev[4])


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.SPAWN_V, Ev.SPAWN_G, Ev.SPAWN_D, Ev.SPAWN_M, Ev.SPAWN_B, Ev.SPAWN_S, Ev.VDIE, \
		Ev.BWRECK:
			var id: = b.get_u32()
			var d = b.get_var(false)
			return [code, id, d if d is Dictionary else {}]
		Ev.BDOWN:
			var id: = b.get_u32()
			var sd: = b.get_u32()
			var side: = b.get_8()
			var wing: = b.get_8()
			return [code, id, sd, side, wing]
		Ev.SAM_END:
			var id: = b.get_u32()
			var at: = NetGame.get_v3(b)
			var how: = b.get_u8()
			return [code, id, at, how]
		Ev.FLARES:
			var id: = b.get_u32()
			var sd: = b.get_u32()
			return [code, id, sd]
		Ev.VFORCE:
			return [code, b.get_u32(), b.get_u8()]
		Ev.VDMG:
			var id: = b.get_u32()
			return [code, id, b.get_u8()]
		Ev.DESPAWN, Ev.EXPIRE:
			return [code, b.get_u32()]
		Ev.WBOX:
			var id: = b.get_u32()
			var at: = NetGame.get_v3(b)
			var size: = NetGame.get_v3(b)
			var walk: = b.get_u8() != 0
			return [code, id, at, size, walk]
		Ev.PROJ:
			var p: = b.get_u8()
			var by: = b.get_u32()
			var team: = b.get_8()
			var from: = NetGame.get_v3(b)
			var v: = NetGame.get_v3(b)
			var extra: = b.get_float()
			return [code, p, by, team, from, v, extra]
		Ev.SMOKE:
			var at: = NetGame.get_v3(b)
			var team: = b.get_8()
			var take: = b.get_8()
			return [code, at, team, take]
		Ev.MSMOKE:
			var mid: = b.get_u32()
			var mat: = NetGame.get_v3(b)
			var mr: = b.get_half()
			var ax_x: = b.get_half()
			var ax_z: = b.get_half()
			var mn: = b.get_u8()
			return [code, mid, mat, mr, Vector3(ax_x, 0.0, ax_z), mn]
		Ev.APS:
			var id: = b.get_u32()
			var at: = NetGame.get_v3(b)
			var side: = b.get_u8()
			return [code, id, at, side]
		Ev.DCRASH:
			var id: = b.get_u32()
			var sd: = b.get_u32()
			var cause: = b.get_u8()
			var dir: = NetGame.get_v3(b)
			var armed: = b.get_u8() != 0
			return [code, id, sd, cause, dir, armed]
		Ev.DKNOCK:
			var id: = b.get_u32()
			var at: = NetGame.get_v3(b)
			var n: = NetGame.get_v3(b)
			var sp: = b.get_half()
			var kind: = b.get_u8()
			return [code, id, at, n, sp, kind]
		Ev.HDOWN:
			var id: = b.get_u32()
			var pos: = NetGame.get_v3(b)
			var qx: = b.get_float()
			var qy: = b.get_float()
			var qz: = b.get_float()
			var qw: = b.get_float()
			var travel: = NetGame.get_v3(b)
			return [code, id, pos, Quaternion(qx, qy, qz, qw).normalized(), travel]
		Ev.VHIT:
			var id: = b.get_u32()
			var surf: = NetGame.get_v3(b)
			var zone: = b.get_u8()
			var through: = b.get_half()
			return [code, id, surf, zone, through]
	return []






func _test_drones_host(delta: float) -> void :
	if _tumbles0 < 0:
		_tumbles0 = FPVDrone.tumbles_started
		_jams0 = FPVDrone.jams_started
		_dodges0 = Soldier.drone_dodges
	if _landings0 < 0:
		_landings0 = DiveTake.landings
	if stage_dives and ng.is_live() and ng._test_t0 >= 0:
		var left_ms: = int(ng._test_s * 1000.0) - (Time.get_ticks_msec() - ng._test_t0)

		if left_ms > 10000:
			_stage_dives(delta)
		_follow_staged_dives(left_ms)
	if stage_drones:
		_stage(delta)
	if stage_damage:
		_stage_damage(delta)
	if stage_hullfx:
		_stage_hullfx(delta)
	if stage_crewstay:
		_stage_crewstay(delta)


func _stage_crewstay(delta: float) -> void :


	if _cs_killed_ms >= 0 or not ng.is_live():
		return
	_cs_t -= delta
	if _cs_t > 0.0:
		return
	if _cs_hulls.is_empty():
		var spots: Array[Vector3] = []
		for team in maxi(int(game.cfg.teams), 2):
			if not game.human_team(team):
				continue
			var at: Vector3 = game._free_vehicle_spot(game._home(team) + game._inward(team) * 60.0, spots)
			spots.append(at)
			var v: Vehicle = game.spawn_rts_vehicle(team, at, Vehicle.Kind.TANK)
			if v != null:
				v.cancel_orders()
				_cs_hulls.append(v)

		_cs_t = 4.0
		if _cs_hulls.is_empty():
			_cs_killed_ms = 0
		return


	var was: = Vehicle.cook_never
	Vehicle.cook_never = true
	for v in _cs_hulls:
		if not is_instance_valid(v) or v.dead:
			continue
		var box: Vector3 = Vehicle.HULL[v.kind]
		var at: Vector3 = v.to_global(Vector3(0.1, box.y * 0.45, - (box.z * 0.5 + 0.25)))
		v.hp = 1.0
		game.on_explosion(at, 1 - v.team, (v.global_position - at).normalized(), 1.0, 
			ExplosionFX.Kind.ROCKET)
		game.apply_blast(at, 1 - v.team, null, Grenade.LETHAL * 1.3, Grenade.BLAST * 1.3, 
			Grenade.MAX_DAMAGE * 1.3, Vehicle.ROCKET_ARMOUR)
	Vehicle.cook_never = was
	_cs_killed_ms = Time.get_ticks_msec()





func crew_kept() -> Array:
	var n: = [0, 0]
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.retired or s.carrier != null or s.cls == null\
		or s.cls.kind != SoldierClass.Kind.CREW or s.team < 0 or s.team > 1:
			continue
		n[s.team] += 1
	return n


func _stage_hullfx(delta: float) -> void :
	if _hfx_n >= 2 or not ng.is_live():
		return
	_hfx_t -= delta
	if _hfx_t > 0.0:
		return
	_hfx_t = 6.0
	var tanks: Array[Vehicle] = []
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == 0 and v.is_tank() and v.heli == null:
			tanks.append(v)
	if tanks.size() < 2:


		var home: Vector3 = game._home(0) + game._inward(0) * 30.0
		var t: Vehicle = game.spawn_rts_vehicle(0, home + game._inward(0).cross(Vector3.UP)
			* 12.0 * float(tanks.size()), Vehicle.Kind.TANK)
		if t != null:
			t.cancel_orders()
		_hfx_t = 3.0
		return
	var target: Vehicle = tanks[0]
	var box: Vector3 = Vehicle.HULL[target.kind]
	var at: Vector3
	if _hfx_n == 0:

		target.hp = target.max_hp() * 0.75
		at = target.to_global(Vector3(box.x * 0.5 + 0.25, box.y * 0.45, 0.4))
	else:

		target = tanks[1]
		box = Vehicle.HULL[target.kind]
		at = target.to_global(Vector3(0.3, box.y * 0.45, box.z * 0.5 + 0.25))
		Vehicle.cook_always = true
	game.on_explosion(at, 1, (target.global_position - at).normalized(), 1.0, 
		ExplosionFX.Kind.ROCKET)
	game.apply_blast(at, 1, null, Grenade.LETHAL * 1.3, Grenade.BLAST * 1.3, 
		Grenade.MAX_DAMAGE * 1.3, Vehicle.ROCKET_ARMOUR * (1.0 if _hfx_n == 0 else 3.0))
	Vehicle.cook_always = false
	_hfx_n += 1


func _stage_damage(delta: float) -> void :
	_dmg_t -= delta
	if _dmg_t > 0.0 or _dmg_n >= 3:
		return
	_dmg_t = 6.0
	var target: Vehicle = null
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == 0 and v.is_tank()\
		and v.heli == null:
			target = v
			break
	if target == null:
		for v in game.vehicles:
			if is_instance_valid(v) and not v.dead and v.team == 0 and not v.is_logistics()\
			and v.heli == null:
				target = v
				break
	if target == null:


		var home: Vector3 = game._home(0) + game._inward(0) * 30.0
		target = game.spawn_rts_vehicle(0, home, Vehicle.Kind.TANK)
		if target == null:
			return
		target.cancel_orders()
		_dmg_t = 3.0
		return
	var box: Vector3 = Vehicle.HULL[target.kind]
	var at: Vector3
	if _dmg_n < 2:
		at = target.to_global(Vector3( - (box.x * 0.5 + 0.25), box.y * 0.2, 0.3))
	else:
		at = target.to_global(Vector3(0.1, box.y * 0.45, - (box.z * 0.5 + 0.25)))
	target.hp = target.max_hp()
	game.on_explosion(at, 1, (target.global_position - at).normalized(), 1.0, 
		ExplosionFX.Kind.ROCKET)
	game.apply_blast(at, 1, null, Grenade.LETHAL * 1.3, Grenade.BLAST * 1.3, 
		Grenade.MAX_DAMAGE * 1.3, Vehicle.ROCKET_ARMOUR)
	if _dmg_n == 2 and target.crew != null:


		target.crew.kill(VehicleCrew.DRIVER, at)
	_dmg_n += 1



func _stage_dives(delta: float) -> void :
	_dive_stage_t += delta
	if _dive_stage_t < 4.0:
		return
	_dive_stage_t = 0.0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.net_puppet or s.team != 0 or s.dead or s.downed or s.diving()\
		or s.is_prone():
			continue

		if s.brain != null and (s.brain as SoldierBrain).in_trench():
			continue
		var fwd: Vector3 = - s.global_transform.basis.z
		fwd.y = 0.0
		if fwd.length_squared() < 0.0001:
			continue
		var dir: = fwd.normalized().rotated(Vector3.UP, deg_to_rad(45.0 * float(_dive_stage_n % 8)))
		Soldier._dive_offer = 0
		s._dive_cool = 0.0
		if s.begin_dive(dir):
			_dive_stage_n += 1
			_staged_men[s.get_instance_id()] = s
			return




func _follow_staged_dives(left_ms: int) -> void :
	for iid in _staged_men.keys():
		var m = _staged_men[iid]
		if m == null or not is_instance_valid(m) or m.dead or m.downed:
			_staged_men.erase(iid)
			continue
		if m.diving():
			continue
		_staged_men.erase(iid)
		if m.prone != null and m.prone.lying():
			if left_ms > 6000:
				_staged_landed += 1
		else:
			_staged_refused += 1






func _test_drones_client() -> void :
	if _tumbles0 < 0:
		_tumbles0 = FPVDrone.tumbles_started
		_jams0 = FPVDrone.jams_started
	for s in game.soldiers:
		if not is_instance_valid(s):
			continue
		var iid: int = s.get_instance_id()
		if s.dodging():
			if not _dodged.has(iid):
				_dodged[iid] = true
				_dodges_seen += 1
		elif _dodged.has(iid):
			_dodged.erase(iid)


		if s.dive_clip != null and DiveTake.is_dir(s.dive_clip.key):
			if not _in_dir.has(iid):
				_dir_seen += 1
			_in_dir[iid] = true
			_dive_ended.erase(iid)
		elif _in_dir.has(iid):
			_in_dir.erase(iid)
			if s.prone_phase == ProneBody.Phase.DOWN:
				_landed_seen += 1
			else:
				_dive_ended[iid] = Time.get_ticks_msec()
		elif _dive_ended.has(iid):


			if s.prone_phase == ProneBody.Phase.DOWN:
				_landed_seen += 1
				_landed_late += 1
				_dive_ended.erase(iid)
			elif s.prone_phase != ProneBody.Phase.UP or Time.get_ticks_msec() - int(_dive_ended[iid]) > 300:
				_dive_ended.erase(iid)










var _staged: Array = []


func _stage(delta: float) -> void :
	for i in range(_staged.size() - 1, -1, -1):
		var e: Array = _staged[i]
		var d = e[0]
		if d == null or not is_instance_valid(d) or not d.live:
			_staged.remove_at(i)
			continue
		e[2] = float(e[2]) + delta
		var man = e[1]
		if int(e[3]) == 0:
			if float(e[2]) > 2.5:
				(d as FPVDrone).shoot_down(null)
		elif int(e[3]) == 2:
			if float(e[2]) > 2.5:
				(d as FPVDrone).jam()
		elif man != null and is_instance_valid(man) and not man.dead\
		and (d as Node3D).global_position.distance_to(man.global_position) < 22.0:



			man.begin_dodge((d as Node3D).global_position, (d as FPVDrone).velocity_now())
	_stage_t -= delta
	if _stage_t > 0.0:
		return
	_stage_t = 5.0
	var man: Soldier = null
	for s in game.soldiers:
		if is_instance_valid(s) and s.team == 0 and not s.dead and not s.downed\
		and not s.stowed() and s.carrier == null and not s.seated:
			man = s
			if _stage_n % 3 == 0 or randf() < 0.3:
				break
	if man == null:
		return
	var from: = man.global_position + Vector3(32.0, 0.0, 24.0)
	from.y = man.global_position.y + 10.0
	var d: = FPVDrone.new()
	d.name = "NetTestDrone"
	game.add_child(d)
	d.launch(game, null, 1, from, man.global_position, 11.0, man)
	game.register_drone(d)
	_staged.append([d, man, 0.0, _stage_n % 3])
	_stage_n += 1


func test_report(r: Dictionary) -> void :
	NET_ROPE_TEST.report(game, r)
	NET_M113_TEST.report(game, r)
	NET_MECH_TEST.report(game, r)
	NET_UTILITY_TEST.report(game, r)
	NET_BOUGHT_TEST.report(game, r)
	NET_ORDERED_TEST.report(game, r)
	NET_BLIND_TAKE_TEST.report(game, r)
	NET_SIGNS_TEST.report(game, r)
	NET_DROP_TAKE_TEST.report(game, r)
	NET_CLIMB_TAKE_TEST.report(game, r)
	NET_MRAP_TEST.report(game, r)
	NET_JEEP_TEST.report(game, r)
	NET_UGV_TEST.report(game, r)
	NET_CARRIER_TEST.report(game, r)
	NET_AMMO_COOK_TEST.report(game, r)
	NET_HESCO_TEST.report(game, r)
	NET_OUTPOST_TEST.report(game, r)
	NET_TOS_TEST.report(game, r)
	NET_GRAD_TEST.report(game, r)
	NET_BM13_TEST.report(game, r)
	NET_PIT_TEST.report(game, r)
	NET_PAPER_TEST.report(game, r)
	NET_REPAIR_TEST.report(game, r)
	NET_T90_TEST.report(game, r)
	NET_ZU_TEST.report(game, r)
	NET_BLOCK_FALL_TEST.report(game, r)
	NET_FLAGS_TEST.report(game, r)
	NET_DEPOTS_TEST.report(game, r)
	NET_FIRE_AT_WILL_TEST.report(game, r)
	NET_CAMPAIGN_NOTE_TEST.report(game, r)
	NET_MASS_BLOW_TEST.report(game, r)
	NET_REACH_TEST.report(game, r)
	NET_SKIRMISH_BALANCE_TEST.report(game, r)
	NET_ASSAULT_TEST.report(game, r)
	NET_MAP_GEN_TEST.report(game, r)
	NET_FRONT_MODE_TEST.report(game, r)
	NET_FRONT_SIGHT_TEST.report(game, r)
	NET_QUIET_TEST.report(game, r)
	NET_DIRECT_TEST.report(game, r)
	NET_NEW_ORDERS_TEST.report(game, r)
	NET_CEASE_TEST.report(game, r)
	NET_MORTAR_SMOKE_TEST.report(game, r)
	NET_DUG_PLACE_TEST.report(game, r)
	NET_SQUADS_TEST.report(game, r)
	NET_CTRL_GROUPS_TEST.report(game, r)
	NET_OWN_SQUADS_TEST.report(game, r)
	r["drone_tumbles"] = FPVDrone.tumbles_started - maxi(_tumbles0, 0)
	r["drone_jams"] = FPVDrone.jams_started - maxi(_jams0, 0)
	r["drone_orphans"] = _crash_orphans
	r["dodges_seen"] = _dodges_seen
	r["dive_landings_seen"] = _landed_seen
	r["dive_dirs_seen"] = _dir_seen
	r["dive_landed_late"] = _landed_late
	r["drones_option"] = bool(game.cfg.drones) if game.cfg != null else true
	var n: = 0
	var names: = PackedStringArray()
	for v in game.vehicles:
		if is_instance_valid(v) and v.net_puppet:
			n += 1
			var nm: = String(v.name)
			names.append(nm.substr(0, nm.length() - 2) if nm.ends_with("_n") else nm)
	r["hulls"] = n

	r["hull_names"] = names
	r["hulls_told"] = _told_v
	r["hulls_skipped"] = _skipped_v
	r["rounds"] = flown_rounds
	r["aboard_max"] = _aboard_max
	r["orders_seen"] = _orders_seen
	r["ammo"] = ammo_summary()
	r["damage"] = damage_summary()
	r["hits_seen"] = hits_seen
	r["lifts"] = _lifts_total()
	r["pitpose"] = pit_pose_summary()
	r["crew_kept"] = crew_kept()
	r["lorries"] = lorry_summary()
	r["radar"] = radar_summary()


	r["bombers"] = _bombers_seen
	r["bombs_max"] = _bombs_max


	r["bombers_down"] = _bombers_downed_seen
	r["wrecks"] = _wrecks_seen
	r["wreck_boxes"] = BomberWreck.box_ids()

	r["sams"] = _sams_seen
	r["sam_ends"] = _sam_ends
	r["flares"] = _flares_seen


	r["hellfires"] = _hellfires_seen
	r["helis"] = heli_summary()

	r["doorguns"] = doorgun_summary()







func pit_pose_summary() -> Dictionary:
	var out: = {}
	for v in game.vehicles:
		if not is_instance_valid(v) or v.has_meta(&"net_map"):
			continue
		if v.pit_pose_peak <= 0.0 and v.pit_thumps == 0 and v.pit_puffs == 0:
			continue
		var nm: = String(v.name)
		if v.net_puppet and nm.ends_with("_n"):
			nm = nm.substr(0, nm.length() - 2)
		out[nm] = [rad_to_deg(v.pit_pose_peak), v.pit_thumps, v.pit_puffs, 
			v.global_position.y]
	return out




func _lifts_total() -> int:
	var n: = 0
	for v in game.vehicles:
		if is_instance_valid(v):
			n += v.fire_lifts
	return n





func damage_summary() -> Dictionary:
	var out: = {}
	for v in game.vehicles:
		if not is_instance_valid(v) or v.has_meta(&"net_map"):
			continue
		var nm: = String(v.name)
		if v.net_puppet and nm.ends_with("_n"):
			nm = nm.substr(0, nm.length() - 2)




		var id: int = ng.id_of(v)
		if id > 0:
			nm = "v%d" % id
		var seats: int = v.crew.net_state() if v.crew != null else 0
		var chains: = 0
		for c in v.chains:
			if is_instance_valid(c):
				chains += 1


		var torn: = (v.foliage.torn(0) + v.foliage.torn(1)) if v.foliage != null else -1

		out[nm] = [v.track_gone[0], v.track_gone[1], int(v.tyres_gone[0]), int(v.tyres_gone[1]), 
			seats, chains, v.hits_taken, torn, HullDamageFX.net_state(v)]
	return out









func lorry_summary() -> Dictionary:
	var out: = {}
	for v in game.vehicles:
		if not is_instance_valid(v) or v.kind != Vehicle.Kind.TRUCK or v.variant < 0:
			continue
		var f: = Game.faction_of(v.team)
		var stem: = RebelLorry.stem_for(f, v.variant)
		if stem == "":
			continue
		var id: = ng.id_of(v)
		if id <= 0:
			continue
		var body: = v.get_node_or_null("Model/Body") as Node3D
		var loaded: bool = body != null and body.get_node_or_null("Load") != null
		out["v%d" % id] = [v.variant, stem, loaded, RebelLorry.colours_for(f, v.variant)[0].to_html()]
	return out







func ammo_summary() -> Dictionary:
	var out: = {}
	for v in game.vehicles:
		if not is_instance_valid(v) or v.ammo == null:
			continue
		var a: AmmoTruck = v.ammo

		var nm: = String(v.name)
		if v.net_puppet and nm.ends_with("_n"):
			nm = nm.substr(0, nm.length() - 2)
		out[nm] = [a.state, int(a.stock), a.tubes, roundi(a._door * 4.0), a.intercepts, 
			v.dead, a.hull_name()]
	return out






func heli_summary() -> Dictionary:
	var out: = {}
	for v in game.vehicles:
		if not is_instance_valid(v) or v.heli == null:
			continue
		var h: Helicopter = v.heli
		var nm: = String(v.name)
		if v.net_puppet and nm.ends_with("_n"):
			nm = nm.substr(0, nm.length() - 2)
		var drawn: = 0
		for r in h._rails:
			if is_instance_valid(r) and r.visible:
				drawn += 1
		out[nm] = [h.airframe_name, h.hellfires, h.rockets, drawn, v.dead]
	return out



func doorgun_summary() -> Dictionary:
	var out: = {}
	for v in game.vehicles:
		if not is_instance_valid(v) or v.heli == null or v.heli.door_gun == null:
			continue
		var nm: = String(v.name)
		if v.net_puppet and nm.ends_with("_n"):
			nm = nm.substr(0, nm.length() - 2)
		out[nm] = v.heli.door_gun.summary()
	return out





func radar_summary() -> Dictionary:
	var out: = {}
	for v in game.vehicles:
		if not is_instance_valid(v) or v.radar == null:
			continue
		var r: RadarTruck = v.radar
		var nm: = String(v.name)
		if v.net_puppet and nm.ends_with("_n"):
			nm = nm.substr(0, nm.length() - 2)
		out[nm] = [r.state, roundi(r._jack * 4.0), roundi(r._lift * 4.0), roundi(r._fold * 4.0), 
			r._rpm > 1.0, r.calls, r.arrived, v.dead]
	return out


func test_finish(last: Dictionary) -> int:
	var fails_extra: = 0
	var n: = 0
	for v in game.vehicles:
		if is_instance_valid(v) and not v.has_meta(&"net_map"):
			n += 1
	var got: = int(last.get("hulls", -1))
	var ok: = absi(got - n) <= 1
	print("[nettest] %s  hulls on the joiner: %d, host has %d" % ["PASS" if ok else "FAIL", got, n])




	if got != n and last.has("hull_names"):
		var theirs: PackedStringArray = last.hull_names
		for v in game.vehicles:
			if not is_instance_valid(v) or v.has_meta(&"net_map") or theirs.has(String(v.name)):
				continue
			var told: PackedStringArray = last.get("hulls_told", PackedStringArray())
			var skipped: PackedStringArray = last.get("hulls_skipped", PackedStringArray())
			var sent_ago: = -1.0
			if _sent_ms.has(v.get_instance_id()):
				sent_ago = float(Time.get_ticks_msec() - int(_sent_ms[v.get_instance_id()])) * 0.001
			print("[nettest]   the joiner lacks %s: %s, team %d, at (%.0f, %.0f), dead %s; told of it %s, passed over %s; host id %d, first sent %.1f s ago" % [
				String(v.name), Vehicle.KIND_NAME[v.kind], v.team, v.global_position.x, v.global_position.z, str(v.dead), 
				str(told.has(String(v.name))), str(skipped.has(String(v.name))), 
				int(_track.get(v.get_instance_id(), [-1])[0]), sent_ago])


	if stage_crewstay:
		var since: float = float(Time.get_ticks_msec() - _cs_killed_ms) * 0.001\
		if _cs_killed_ms > 0 else 0.0
		if since < VehicleCrew.AWAY_TIME + 4.0:
			print("[nettest] SKIP  THE CREW STAY: the wrecks are %.0f s old, under the %.0f s a crew would have taken to go -- a longer --nettest=" % [since, VehicleCrew.AWAY_TIME + 4.0])
		else:
			var mine: = crew_kept()
			var theirs: Array = last.get("crew_kept", [])
			for team in maxi(int(game.cfg.teams), 2):
				if not game.human_team(team):
					continue


				var clear: = 0
				var kept: = 0
				for v in _cs_hulls:
					if is_instance_valid(v) and v.team == team and v.crew != null:
						clear += v.crew.got_away
						kept += v.crew.stayed
				var j: = int(theirs[team]) if theirs.size() > team else -1
				if clear == 0:
					print("[nettest] SKIP  THE CREW STAY: nobody out of side %d's wreck lived to get clear" % team)
					continue
				var ok_c: bool = kept == clear and int(mine[team]) >= 1 and j == int(mine[team])
				fails_extra += 0 if ok_c else 1
				print("[nettest] %s  THE CREW STAY: side %d's crewmen out of a wreck %.0f s ago kept (%d of %d clear) and on the map: joiner draws %d, host has %d"
					%["PASS" if ok_c else "FAIL", team, since, kept, clear, j, int(mine[team])])


	if _bombers_flown > 0:
		var seen: = int(last.get("bombers", 0))
		var fell: = int(last.get("bombs_max", 0))
		var ok_b: = seen >= _bombers_flown + _carriers_flown and fell > 0
		print("[nettest] %s  the air strike on the joiner: %d of %d aircraft seen, up to %d bombs falling at once (host dropped %d)"
			%["PASS" if ok_b else "FAIL", seen, _bombers_flown, fell, _bombs_dropped])
		if not ok_b:
			fails_extra += 1
	elif _carriers_flown > 0:
		var seen_c: = int(last.get("bombers", 0))
		var ok_c: = seen_c >= _carriers_flown
		print("[nettest] %s  the nuke's carrier on the joiner: %d of %d aircraft seen (it drops no stick)"
			%["PASS" if ok_c else "FAIL", seen_c, _carriers_flown])
		if not ok_c:
			fails_extra += 1
	else:
		print("[nettest] SKIP  the air strike on the joiner: the host flew none (--airstriketest stages one)")


	if _bombers_downed > 0 or _wrecks_sent > 0:
		var down_seen: = int(last.get("bombers_down", 0))
		var wrecks: = int(last.get("wrecks", 0))
		var theirs: Array = last.get("wreck_boxes", [])
		var mine: = BomberWreck.box_ids()
		var ok_d: = down_seen >= _bombers_downed and wrecks >= _wrecks_sent\
		and str(theirs) == str(mine)
		print("[nettest] %s  a bomber shot down on the joiner: %d of %d falls drawn, %d of %d wrecks built, wreck boxes %s (host %s)"
			%["PASS" if ok_d else "FAIL", down_seen, _bombers_downed, wrecks, _wrecks_sent, 
			str(theirs), str(mine)])
		if not ok_d:
			fails_extra += 1
	elif _bombers_flown + _carriers_flown > 0:
		print("[nettest] SKIP  a bomber shot down on the joiner: none was (--airstriketest=down stages one)")


	if _sams_flown > 0:
		var seen_s: = int(last.get("sams", 0))
		var ends_s: = int(last.get("sam_ends", 0))
		var fl: = int(last.get("flares", 0))
		var ok_s: = seen_s >= _sams_flown - 1 and ends_s >= mini(seen_s, _sams_flown) - 1\
		and fl >= _flares_sent - 1
		print("[nettest] %s  the anti-air on the joiner: %d of %d missiles flown, %d ends drawn, %d of %d flare salvos"
			%["PASS" if ok_s else "FAIL", seen_s, _sams_flown, ends_s, fl, _flares_sent])
		if not ok_s:
			fails_extra += 1
	else:
		print("[nettest] SKIP  the anti-air on the joiner: the host flew no missile (--samtest stages one)")



	if _hellfires_sent > 0:
		var seen_h: = int(last.get("hellfires", 0))
		var ok_h: = seen_h >= _hellfires_sent - 1
		print("[nettest] %s  the Apache's Hellfires on the joiner: %d of %d flown"
			%["PASS" if ok_h else "FAIL", seen_h, _hellfires_sent])
		if not ok_h:
			fails_extra += 1
	else:
		print("[nettest] SKIP  the Apache's Hellfires on the joiner: the host fired none (--hindtest=armour stages it)")
	var helis_h: = heli_summary()
	if not helis_h.is_empty():
		var helis_j: Dictionary = last.get("helis", {})
		var bad_h: = 0
		for nm in helis_h:
			var hh: Array = helis_h[nm]
			if not helis_j.has(nm):
				bad_h += 1
				print("        no aircraft %s on the joiner" % nm)
				continue
			var jj: Array = helis_j[nm]

			if String(jj[0]) != String(hh[0]) or absi(int(jj[1]) - int(hh[1])) > 1\
			or ( not bool(jj[4]) and int(jj[3]) != int(jj[1])):
				bad_h += 1
				print("        %s: host %s, joiner %s" % [nm, str(hh), str(jj)])
		print("[nettest] %s  the aircraft on the joiner: %d of %d the host's airframe and stores"
			%["PASS" if bad_h == 0 else "FAIL", helis_h.size() - bad_h, helis_h.size()])
		if bad_h > 0:
			fails_extra += 1




	var dg_h: = doorgun_summary()
	var fired_h: = 0
	for nm in dg_h:
		fired_h += int((dg_h[nm] as Array)[2])
	if fired_h > 0:
		var dg_j: Dictionary = last.get("doorguns", {})
		var bad_d: = 0
		for nm in dg_h:
			var hd: Array = dg_h[nm]
			if not dg_j.has(nm):
				bad_d += 1
				print("        no door guns on %s on the joiner" % nm)
				continue
			var jd: Array = dg_j[nm]
			if int(jd[0]) != int(hd[0]) or int(jd[1]) != int(hd[1])\
			or int(jd[2]) < maxi(int(hd[2]) - 2, mini(int(hd[2]), 1))\
			or (float(hd[3]) > 10.0 and float(jd[3]) < float(hd[3]) * 0.5):
				bad_d += 1
			print("        %s door guns: host %s, joiner %s (guns, men, bursts, swing deg)"
				%[nm, str(hd), str(jd)])
		print("[nettest] %s  the door guns on the joiner: %d of %d aircraft with both guns manned, the bursts and the swing"
			%["PASS" if bad_d == 0 else "FAIL", dg_h.size() - bad_d, dg_h.size()])
		if bad_d > 0:
			fails_extra += 1
	else:
		print("[nettest] SKIP  the door guns on the joiner: the host fired none (--hindtest=doorgun stages it)")


	var mine: = ammo_summary()
	if not mine.is_empty():
		var theirs: Dictionary = last.get("ammo", {})
		var bad: = 0
		var saw: = 0
		for nm in mine:
			var h: Array = mine[nm]
			if not theirs.has(nm):
				bad += 1
				print("        no truck %s on the joiner" % nm)
				continue
			var j: Array = theirs[nm]



			if absi(int(h[1]) - int(j[1])) > 1 or absi(int(h[2]) - int(j[2])) > 1\
			or absi(int(h[3]) - int(j[3])) > 1 or bool(h[5]) != bool(j[5])\
			or (h.size() > 6 and j.size() > 6 and str(h[6]) != str(j[6])):
				bad += 1
				print("        host %s %s  joiner %s" % [nm, str(h), str(j)])
			if int(h[4]) > 0 and int(j[4]) >= int(h[4]) - 1:
				saw += 1
		var ok_t: = bad == 0
		print("[nettest] %s  ammunition trucks on the joiner match the host's: %d of %d (load, tubes, door, alive, hull)"
			%["PASS" if ok_t else "FAIL", mine.size() - bad, mine.size()])
		var caught: = 0
		for nm in mine:
			if int(mine[nm][4]) > 0:
				caught += 1
		if caught > 0:
			var ok_i: = saw == caught
			print("[nettest] %s  ...and the joiner saw the launchers' interceptions: %d of %d trucks that fired"
				%["PASS" if ok_i else "FAIL", saw, caught])
			if not ok_i:
				ok = false
		if not ok_t:
			ok = false



	var lm: = lorry_summary()
	if not lm.is_empty():
		var lt: Dictionary = last.get("lorries", {})
		var bad_l: = 0
		for nm in lm:
			if not lt.has(nm) or str(lt[nm]) != str(lm[nm]):
				bad_l += 1
				print("        host %s %s  joiner %s" % [nm, str(lm[nm]), str(lt.get(nm, "missing"))])
		var ok_l: = bad_l == 0
		fails_extra += 0 if ok_l else 1
		print("[nettest] %s  the joiner's lorries are the host's trucks: %d of %d (model, colour, boxes)"
			%["PASS" if ok_l else "FAIL", lm.size() - bad_l, lm.size()])


	var rm: = radar_summary()
	if not rm.is_empty():
		var rt: Dictionary = last.get("radar", {})
		var bad_r: = 0
		for nm in rm:
			var h: Array = rm[nm]
			if not rt.has(nm):
				bad_r += 1
				print("        no radar truck %s on the joiner" % nm)
				continue
			var j: Array = rt[nm]

			if absi(int(h[1]) - int(j[1])) > 1 or absi(int(h[2]) - int(j[2])) > 1\
			or absi(int(h[3]) - int(j[3])) > 1 or bool(h[7]) != bool(j[7])\
			or (bool(h[4]) != bool(j[4]) and int(h[0]) == int(j[0]))\
			or absi(int(h[5]) - int(j[5])) > 1 or absi(int(h[6]) - int(j[6])) > 1:
				bad_r += 1
				print("        host %s %s  joiner %s" % [nm, str(h), str(j)])
		var ok_r: = bad_r == 0
		fails_extra += 0 if ok_r else 1
		print("[nettest] %s  radar trucks on the joiner match the host's: %d of %d (state, phases, search, calls, alive)"
			%["PASS" if ok_r else "FAIL", rm.size() - bad_r, rm.size()])
	print("        (rounds flown on the joiner: %d; the host launched %d)"
		%[int(last.get("rounds", 0)), sent_rounds])



	var hd_mine: = damage_summary()
	var hd_theirs: Dictionary = last.get("damage", {})
	var damaged: = 0
	var matched: = 0
	var hits_host: = 0
	for nm in hd_mine:
		var h: Array = hd_mine[nm]
		hits_host += int(h[6])
		if not (bool(h[0]) or bool(h[1]) or int(h[2]) > 0 or int(h[3]) > 0 or int(h[4]) > 0):
			continue
		damaged += 1
		if not hd_theirs.has(nm):
			print("        no hull %s on the joiner" % nm)
			continue
		var j: Array = hd_theirs[nm]
		if bool(h[0]) == bool(j[0]) and bool(h[1]) == bool(j[1]) and int(h[2]) == int(j[2])\
		and int(h[3]) == int(j[3]) and int(h[4]) == int(j[4]) and int(h[5]) == int(j[5]):
			matched += 1
		else:
			print("        host %s %s  joiner %s" % [nm, str(h), str(j)])


	var torn_hulls: = 0
	var torn_same: = 0
	for nm in hd_mine:
		var h: Array = hd_mine[nm]
		if h.size() < 8 or int(h[7]) <= 0:
			continue
		torn_hulls += 1
		var j: Array = hd_theirs.get(nm, [])
		if j.size() >= 8 and int(j[7]) == int(h[7]):
			torn_same += 1
		else:
			print("        torn branches: host %s %d  joiner %s" % [nm, int(h[7]), 
				str(j[7]) if j.size() >= 8 else "-"])
	if torn_hulls == 0:
		print("[nettest] SKIP  a tank's torn branches on the joiner: none torn on the host (a grassland map, --nettest-damage)")
	else:
		var ok_f: = torn_same == torn_hulls
		fails_extra += 0 if ok_f else 1
		print("[nettest] %s  a tank's torn branches on the joiner match the host's: %d of %d hulls"
			%["PASS" if ok_f else "FAIL", torn_same, torn_hulls])


	var fx_hulls: = 0
	var fx_same: = 0
	for nm in hd_mine:
		var h: Array = hd_mine[nm]
		if h.size() < 9 or int(h[8]) == 0:
			continue
		fx_hulls += 1
		var j: Array = hd_theirs.get(nm, [])
		if j.size() >= 9 and int(j[8]) == int(h[8]):
			fx_same += 1
		else:
			print("        hull's smoke: host %s %d  joiner %s" % [nm, int(h[8]), 
				str(j[8]) if j.size() >= 9 else "-"])
	if fx_hulls == 0:
		print("[nettest] SKIP  a hit hull's smoke and fire on the joiner: none smoking, burning or wrecked on the host (--nettest-hullfx stages them)")
	else:
		var ok_s: = fx_same == fx_hulls
		fails_extra += 0 if ok_s else 1
		print("[nettest] %s  a hit hull's smoke and fire on the joiner match the host's: %d of %d hulls (smoking, burning, wreck, hole)"
			%["PASS" if ok_s else "FAIL", fx_same, fx_hulls])
	if damaged == 0:
		print("[nettest] SKIP  hulls' running gear and crews on the joiner: the host damaged none (--nettest-damage stages it)")
	else:
		var ok_g: = matched == damaged
		fails_extra += 0 if ok_g else 1
		print("[nettest] %s  hulls' running gear and crews on the joiner match the host's: %d of %d (tracks, tyres, seats, chains)"
			%["PASS" if ok_g else "FAIL", matched, damaged])


	if hits_sent > 0:
		var jh: = int(last.get("hits_seen", 0))
		var ok_h: = jh >= 1 and jh >= hits_sent - 1
		fails_extra += 0 if ok_h else 1
		print("[nettest] %s  a warhead's mark on a hull reaches the joiner: %d hits drawn there (host marked %d; %d hits in all)"
			%["PASS" if ok_h else "FAIL", jh, hits_sent, hits_host])



	var lifts_host: = _lifts_total()
	if lifts_host > 0:
		var jl: = int(last.get("lifts", 0))
		var ok_l: = jl >= 1 and jl >= lifts_host - 1
		fails_extra += 0 if ok_l else 1
		print("[nettest] %s  a T-90's lift on the shot reaches the joiner: %d lifts drawn there (host %d)"
			%["PASS" if ok_l else "FAIL", jl, lifts_host])
	else:
		print("[nettest] SKIP  a T-90's lift on the shot reaches the joiner: no T-90 fired on the host (--faction=red --structtest=t90 stages one)")




	var pp_mine: = pit_pose_summary()
	var pp_theirs: Dictionary = last.get("pitpose", {})
	var tipped: = 0
	var tipped_same: = 0
	for nm in pp_mine:
		var h: Array = pp_mine[nm]
		if float(h[0]) < 4.0:
			continue
		tipped += 1
		var j: Array = pp_theirs.get(nm, [])
		if j.size() >= 4 and absf(float(j[0]) - float(h[0])) <= 4.0\
		and int(j[1]) >= 1 and absf(float(j[3]) - float(h[3])) <= 0.25:
			tipped_same += 1
		else:
			print("        pit pose: host %s %s  joiner %s" % [nm, str(h), str(j)])
	if tipped == 0:
		print("[nettest] SKIP  a hull's pose over a tank pit on the joiner: none went into one on the host (--pittest=out stages it)")
	else:
		var ok_pp: = tipped_same == tipped
		fails_extra += 0 if ok_pp else 1
		print("[nettest] %s  a hull's pose over a tank pit on the joiner matches the host's: %d of %d (steepest, drops, depth)"
			%["PASS" if ok_pp else "FAIL", tipped_same, tipped])
	var ja: = int(last.get("aboard_max", 0))
	var ok_a: = _aboard_max == 0 or ja > 0
	print("[nettest] %s  men aboard hulls, as the joiner's interface counts them: most %d (host %d)"
		%["PASS" if ok_a else "FAIL", ja, _aboard_max])
	var jo: = bool(last.get("orders_seen", false))
	var ok_o: = ( not _orders_seen) or jo
	print("[nettest] %s  a hull's order reaches the joiner's interface: %s (host %s)"
		%["PASS" if ok_o else "FAIL", jo, _orders_seen])




	var fails: = (0 if ok else 1) + (0 if ok_a else 1) + (0 if ok_o else 1) + fails_extra
	fails += NET_ROPE_TEST.finish(last)
	fails += NET_M113_TEST.finish(last)
	fails += NET_MECH_TEST.finish(last)
	fails += NET_UTILITY_TEST.finish(last)
	fails += NET_BOUGHT_TEST.finish(last)
	fails += NET_ORDERED_TEST.finish(last, game)
	fails += NET_BLIND_TAKE_TEST.finish(last, game)
	fails += NET_SIGNS_TEST.finish(last, game)
	fails += NET_DROP_TAKE_TEST.finish(last, game)
	fails += NET_CLIMB_TAKE_TEST.finish(last, game)
	fails += NET_MRAP_TEST.finish(last)
	fails += NET_JEEP_TEST.finish(last)
	fails += NET_UGV_TEST.finish(last)
	fails += NET_CARRIER_TEST.finish(last)
	fails += NET_AMMO_COOK_TEST.finish(last)
	fails += NET_HESCO_TEST.finish(last)
	fails += NET_OUTPOST_TEST.finish(last)
	fails += NET_TOS_TEST.finish(last)
	fails += NET_GRAD_TEST.finish(last)
	fails += NET_BM13_TEST.finish(last)
	fails += NET_PIT_TEST.finish(last)
	fails += NET_PAPER_TEST.finish(game, last)
	fails += NET_REPAIR_TEST.finish(last)
	fails += NET_T90_TEST.finish(last)
	fails += NET_ZU_TEST.finish(last)
	fails += NET_BLOCK_FALL_TEST.finish(game, last)
	fails += NET_FLAGS_TEST.finish(last)
	fails += NET_DEPOTS_TEST.finish(last)
	fails += NET_FIRE_AT_WILL_TEST.finish(game, last)
	fails += NET_CAMPAIGN_NOTE_TEST.finish(game, last)
	fails += NET_MASS_BLOW_TEST.finish(game, last)
	fails += NET_REACH_TEST.finish(last)
	fails += NET_SKIRMISH_BALANCE_TEST.finish(game, last)
	fails += NET_ASSAULT_TEST.finish(last, game)
	fails += NET_MAP_GEN_TEST.finish(last, game)
	fails += NET_FRONT_MODE_TEST.finish(last, game)
	fails += NET_FRONT_SIGHT_TEST.finish(last)
	fails += NET_QUIET_TEST.finish(game, last)
	fails += NET_DIRECT_TEST.finish(last)
	fails += NET_NEW_ORDERS_TEST.finish(last)
	fails += NET_CEASE_TEST.finish(last)
	fails += NET_MORTAR_SMOKE_TEST.finish(last)
	fails += NET_DUG_PLACE_TEST.finish(last)
	fails += NET_SQUADS_TEST.finish(game, last)
	fails += NET_CTRL_GROUPS_TEST.finish(game, last)
	fails += NET_OWN_SQUADS_TEST.finish(game, last)
	var ht: = FPVDrone.tumbles_started - maxi(_tumbles0, 0)
	var jt: = int(last.get("drone_tumbles", 0))
	if ht <= 0:
		print("[nettest] SKIP  a drone's crash reaches the joiner: the host had none")
	else:
		var ok_t: = jt >= 1 and jt >= ht - 1
		fails += 0 if ok_t else 1
		print("[nettest] %s  a drone's crash reaches the joiner: %d crashes drawn there (host %d; %d arrived for aircraft the joiner never had)"
			%["PASS" if ok_t else "FAIL", jt, ht, int(last.get("drone_orphans", 0))])

	var hj: = FPVDrone.jams_started - maxi(_jams0, 0)
	var jj: = int(last.get("drone_jams", 0))
	if hj <= 0:
		print("[nettest] SKIP  a jammed drone's fall reaches the joiner: the host jammed none (--nettest-drones stages one)")
	else:
		var ok_j: = jj >= 1 and jj >= hj - 1
		fails += 0 if ok_j else 1
		print("[nettest] %s  a jammed drone's fall reaches the joiner as a jam: %d there (host %d)"
			%["PASS" if ok_j else "FAIL", jj, hj])


	var hopt: bool = bool(game.cfg.drones) if game.cfg != null else true
	var jopt: = bool(last.get("drones_option", true))
	fails += 0 if hopt == jopt else 1
	print("[nettest] %s  the match's drones option reaches the joiner: %s (host %s)"
		%["PASS" if hopt == jopt else "FAIL", "ON" if jopt else "OFF", "ON" if hopt else "OFF"])
	var hd: = Soldier.drone_dodges - maxi(_dodges0, 0)
	var jd: = int(last.get("dodges_seen", 0))
	if hd <= 0:
		print("[nettest] SKIP  a dodge reaches the joiner: nobody dodged on the host")
	else:
		var ok_d: = jd >= 1 and jd >= hd - 1
		fails += 0 if ok_d else 1
		print("[nettest] %s  a dodge reaches the joiner: %d men seen mid-dodge there (host %d dodges)"
			%["PASS" if ok_d else "FAIL", jd, hd])


	var hl: = _staged_landed
	var jl: = int(last.get("dive_landings_seen", 0))
	var late: = int(last.get("dive_landed_late", 0))
	if not DiveTake.on or hl <= 0:
		print("[nettest] SKIP  an eight-way dive's landing reaches the joiner: no staged dive landed on the host in time (--nettest-dives stages them; %d landings in all)"
			%(DiveTake.landings - maxi(_landings0, 0)))
	else:
		var ok_l: = jl >= 1 and jl >= hl - 1 and late == 0
		fails += 0 if ok_l else 1
		print("[nettest] %s  an eight-way dive's landing reaches the joiner: %d men seen landing flat there, %d of them a snapshot late (host: %d staged landed in time, %d up off the take; %d landings in all; %d dives seen there)"
			%["PASS" if ok_l else "FAIL", jl, late, hl, _staged_refused, DiveTake.landings - maxi(_landings0, 0), 
			int(last.get("dive_dirs_seen", 0))])
	return fails
