class_name NetDeckMount
extends NetPart


























const DECK: = preload("res://scripts/vehicles/deck_mount.gd")
const ROOF_ROCKETS: = preload("res://scripts/vehicles/roof_rockets.gd")
const KIND_STATE: = 82
const EVERY_MS: = 500

static var test_on: bool = UserArgs.args.has("--nettest-deckmount")

var _sent_at: = -1000000


var _t: = 0.0
var _stage: = 0
var _hull: Vehicle = null
var _men: Array = []
var _foe: Vehicle = null
var _said: = PackedStringArray()
var _h_had_bay: = false
var _h_on_top: = 0
var _h_drawn0: = 0
var _h_drawn: = 0
var _h_rack_min: = DECK.RACK
var _h_fired0: = 0
var _h_fired: = 0
var _h_off: = false
var _h_mount_t: = -1.0

var _c_hull: Vehicle = null
var _c_men: = {}
var _c_t0: = 0
var _c_step: = 0
var _c_offer: = false
var _c_sent: = false
var _c_riders: = 0
var _c_poses: = {}
var _c_bay: = false
var _c_rack_min: = DECK.RACK
var _c_states: = 0
var _c_room0: = -1
var _c_off_offer: = false
var _c_off_sent: = false
var _c_down: = false


func kinds() -> Array[int]:
	return [KIND_STATE]


func reset_host() -> void :
	_sent_at = -1000000


func reset_client() -> void :
	_c_men.clear()
	_c_hull = null


func host_pack(b: StreamPeerBuffer) -> int:
	if not DECK.on or game == null:
		return 0

	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	var staged: bool = test_on and _stage == 1 and _hull != null and is_instance_valid(_hull) and not _men.is_empty()
	if DECK._racks.is_empty() and not staged and not _any_deck_bay():
		return 0
	var n: = 0
	for v in game.vehicles:
		if v == null or not is_instance_valid(v) or v.dead or v.heli != null:
			continue
		var touched: bool = DECK._racks.has(v.get_instance_id())
		var deck: bool = v.bay != null and v.bay.deck_only
		var named: bool = staged and v == _hull
		if not touched and not deck and not named:
			continue
		var id: int = ng.id_of(v)
		if id <= 0:
			continue
		b.put_u32(id)
		b.put_u8(KIND_STATE)

		b.put_u8(clampi(DECK.rounds(v), 0, 15) | (16 if deck else 0) | (128 if named else 0))
		if named:
			var ids: = PackedInt32Array()
			for m in _men:
				if is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
					var mid: int = ng.id_of(m.body)
					if mid > 0:
						ids.append(mid)
			b.put_u8(ids.size())
			for mid2 in ids:
				b.put_u32(mid2)
		n += 1
	return n


func _any_deck_bay() -> bool:
	for v in game.vehicles:
		if v != null and is_instance_valid(v) and not v.dead and v.bay != null and v.bay.deck_only:
			return true
	return false


func client_unpack(kind: int, id: int, _t2: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var bits: = b.get_u8()
	var named: Array = []
	if (bits & 128) != 0:
		var n: = b.get_u8()
		for _i in n:
			named.append(b.get_u32())
	var hull = ng.obj(id)
	if hull == null or not is_instance_valid(hull) or not (hull is Vehicle) or hull.dead:
		return
	DECK.set_rounds(hull, bits & 15)

	if (bits & 16) != 0 and hull.bay == null:
		DECK.bay_of(hull, game)
	_c_states += 1
	if not test_on:
		return
	if not named.is_empty():
		if _c_hull == null:
			_c_t0 = Time.get_ticks_msec()
		_c_hull = hull
		for mid in named:
			var s = ng.obj(int(mid))
			if s != null and is_instance_valid(s) and s is Soldier and not s.dead:
				_c_men[s] = true
	if hull == _c_hull:
		_c_rack_min = mini(_c_rack_min, bits & 15)
		_c_bay = _c_bay or hull.bay != null


func client_physics(_rt: int) -> void :
	if not test_on or _c_hull == null or not is_instance_valid(_c_hull) or _c_men.is_empty():
		return
	var cl = game.command
	if cl == null or cl.spectating:
		return
	var now: = Time.get_ticks_msec()
	var men: Array = []
	var riding: = 0
	for s in _c_men:
		if not is_instance_valid(s) or s.dead:
			continue
		if s.carrier == _c_hull and s.on_hull:
			riding += 1
			_c_poses[int(s.ride_pose)] = true
		if s.brain is SoldierBrain:
			men.append(s.brain)
	_c_riders = maxi(_c_riders, riding)
	match _c_step:
		0:
			if now - _c_t0 < 3000 or men.size() < 2:
				return
			cl.selected_vehicles = []
			cl.selected_men = men
			cl.squad_held = false
			_c_room0 = DECK.room(_c_hull)
			_c_offer = cl.mount_top_offered() and CommandRows.state_of(cl).get("unit", []).has(StanceMenu.MOUNT_TOP)\
			if CommandLayout.on else cl.mount_top_offered()
			_c_sent = cl.mount_top(_c_hull)
			print("[nettest] child: MOUNT ON TOP for %d men on its %s through the command layer (offered on its screen %s, %d places free there, sent %s)"
				%[men.size(), str(Vehicle.KIND_NAME[_c_hull.kind]), str(_c_offer), _c_room0, str(_c_sent)])
			_c_step = 1
			_c_t0 = now
		1:
			if now - _c_t0 < 20000 or men.is_empty():
				return
			cl.selected_vehicles = []
			cl.selected_men = men
			cl.squad_held = false
			_c_off_offer = not (cl.launchers_on_top() as Array).is_empty()
			_c_off_sent = cl.get_off_top()
			print("[nettest] child: GET OFF for the %d it has on that hull's top (%d riding on its screen at most; offered %s, sent %s)"
				%[riding, _c_riders, str(_c_off_offer), str(_c_off_sent)])
			_c_step = 2
			_c_t0 = now
		2:
			if now - _c_t0 > 2500 and riding == 0:
				_c_down = true
				_c_step = 3


func host_physics(delta: float) -> void :
	if not test_on or not ng.is_live() or game.arena == null:
		return
	_t += delta
	var jteam: = 1 if UserArgs.args.has("--versus") else 0
	match _stage:
		0:
			if _t < 6.0:
				return
			if not DECK.side(jteam):
				_said.append("the joiner's side is %s, not the REBELS: run it with --faction=rebels (--enemy=rebels under --versus)"
					%Faction.NAME[Game.faction_of(jteam)])
				_stage = 9
				return
			var inw: Vector3 = game._inward(jteam)
			var none: Array[Vector3] = []

			var at: Vector3 = game._free_vehicle_spot(game._home(jteam) + inw * 42.0 + Vector3(inw.z, 0.0, - inw.x) * -52.0, none)


			_hull = game.spawn_rts_vehicle(jteam, at, Vehicle.Kind.BM13)
			if _hull == null:
				_said.append("no Katyusha could be put down")
				_stage = 9
				return
			_hull.hp = 100000.0
			_hull.cancel_orders()
			_h_had_bay = _hull.bay != null
			var shared: bool = CampaignUnit.forces_of(jteam) > 1
			if shared:
				_hull.set("force", 1)
			var side: Vector3 = _hull.global_transform.basis.x
			side.y = 0.0
			var sq: Squad = game._spawn_squad(jteam, game.squads.size(), at + side.normalized() * 7.0, 
				[SoldierClass.Kind.ROCKET, SoldierClass.Kind.MANPADS])
			if sq == null:
				_said.append("no launcher men could be put down")
				_stage = 9
				return
			sq.player = game.human_team(jteam)
			sq.objective = at + side.normalized() * 7.0
			for m in sq.members:
				if m != null and is_instance_valid(m) and m.body != null:
					m.body.hp = 100000.0
					if shared:
						m.body.force = 1
					_men.append(m)
			_h_drawn0 = DECK.drawn
			_h_fired0 = ROOF_ROCKETS.fired
			_stage = 1
			_t = 0.0
		1, 2, 3:
			var on_top: = 0
			for m in _men:
				if is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and not m.body.dead:
					m.body.hp = 100000.0
					if m.body.carrier == _hull and m.body.on_hull:
						on_top += 1
			_h_on_top = maxi(_h_on_top, on_top)
			_h_drawn = DECK.drawn - _h_drawn0
			_h_fired = ROOF_ROCKETS.fired - _h_fired0
			if is_instance_valid(_hull):
				_h_rack_min = mini(_h_rack_min, DECK.rounds(_hull))
			if _stage == 1 and (on_top >= mini(_men.size(), 2) or (on_top >= 1 and _t > 22.0)):


				_h_mount_t = _t
				for m in _men:
					if is_instance_valid(m) and m.body != null and m.body.cls.kind == SoldierClass.Kind.ROCKET\
					and m.body.carrier == _hull:
						m.body.rockets = 0
						m.body._refresh_rocket_kit()


				DECK.set_rounds(_hull, 3)
				var none2: Array[Vector3] = []
				var out: Vector3 = _hull.global_transform.basis.x
				out.y = 0.0
				var fat: Vector3 = game._free_vehicle_spot(_hull.global_position - out.normalized() * 44.0, none2)
				_foe = game.spawn_rts_vehicle(1 - jteam, fat, Faction.hull_for(Game.faction_of(1 - jteam), Vehicle.Kind.APC))
				if _foe != null:
					_foe.hp = 100000.0
					_foe.cancel_orders()
				_stage = 2
				_t = 0.0
			elif _stage == 2 and _h_on_top >= 1 and on_top == 0 and _t > 6.0:
				_h_off = true
				_stage = 3
				print("[nettest] host: the joiner's launchers: %d on its %s's top at most (a bay of its own before: %s), %d rounds off its rack (%d left at the least), %d rockets off its roof, down again after %.1f s"
					%[_h_on_top, str(Vehicle.KIND_NAME[_hull.kind]), str(_h_had_bay), _h_drawn, _h_rack_min, _h_fired, _t])
			if _stage == 2 and _foe != null and is_instance_valid(_foe):
				_foe.hp = maxf(_foe.hp, 1000.0)



			if _stage >= 2 and _h_drawn >= 2 and _h_fired >= 1:
				for m in _men:
					if is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
					and m.body.cls.kind == SoldierClass.Kind.ROCKET and not m.body.firing_rpg:
						m.body.rockets = 0
						DECK._drew_at[m.body.get_instance_id()] = SimClock.ms()


func test_report(r: Dictionary) -> void :
	if not test_on:
		return
	r["deckmount"] = {"states": _c_states, "offer": _c_offer, "sent": _c_sent, "room0": _c_room0, 
		"riders": _c_riders, "poses": _c_poses.keys(), "bay": _c_bay, "rack_min": _c_rack_min, 
		"off_offer": _c_off_offer, "off_sent": _c_off_sent, "down": _c_down, "step": _c_step}


func test_finish(last: Dictionary) -> int:
	if not test_on:
		return 0
	var fails: = 0
	for line in _said:
		fails += ng._test_check(false, "THE LAUNCHERS ON TOP: %s" % line)
	var tr: Dictionary = last.get("deckmount", {})
	if tr.is_empty():
		return fails + ng._test_check(false, "THE LAUNCHERS ON TOP: the joiner's report holds nothing of it")
	fails += ng._test_check(bool(tr.get("offer", false)) and bool(tr.get("sent", false)) and int(tr.get("room0", 0)) >= 2, 
		"THE LAUNCHERS ON TOP: MOUNT ON TOP is offered on the joiner's screen for its launcher men and sent (offered %s, %d places free on its copy of the hull, sent %s)"
		%[str(tr.get("offer", false)), int(tr.get("room0", 0)), str(tr.get("sent", false))])
	fails += ng._test_check(_h_on_top >= 2 and not _h_had_bay, 
		"THE LAUNCHERS ON TOP: the host carries it out on a hull that had no bay (%d of %d men on its top; a bay of its own before: %s)"
		%[_h_on_top, _men.size(), str(_h_had_bay)])
	fails += ng._test_check(int(tr.get("riders", 0)) >= 2 and bool(tr.get("bay", false))
			and not (tr.get("poses", []) as Array).is_empty(), 
		"THE LAUNCHERS ON TOP: on the joiner's screen they ride its top, sat, and its copy of the hull has the bay (%d riding, poses %s, bay %s)"
		%[int(tr.get("riders", 0)), str(tr.get("poses", [])), str(tr.get("bay", false))])
	fails += ng._test_check(_h_drawn >= 2 and _h_rack_min <= 3 and int(tr.get("rack_min", DECK.RACK)) <= _h_rack_min + 2
			and int(tr.get("states", 0)) > 10, 
		"THE LAUNCHERS ON TOP: the rocket man re-arms off the hull's rack and the joiner is told the count (%d rounds drawn, %d left at the least on the host, %d on the joiner's card, %d states)"
		%[_h_drawn, _h_rack_min, int(tr.get("rack_min", DECK.RACK)), int(tr.get("states", 0))])
	fails += ng._test_check(_h_fired >= 1, 
		"THE LAUNCHERS ON TOP: he fires from the roof at a carrier in his reach (%d rockets)" % _h_fired)
	fails += ng._test_check(bool(tr.get("off_offer", false)) and bool(tr.get("off_sent", false)) and _h_off
			and bool(tr.get("down", false)), 
		"THE LAUNCHERS ON TOP: the joiner's GET OFF is offered, carried out on the host and seen on its screen (offered %s, sent %s, down on the host %s, on its screen %s)"
		%[str(tr.get("off_offer", false)), str(tr.get("off_sent", false)), str(_h_off), str(tr.get("down", false))])
	return fails
