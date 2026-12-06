class_name NetAssaultTest
extends RefCounted







































static var on: = UserArgs.args.has("--nettest-assault")


static var _t: = 0.0
static var _state: = 0

static var _seen: = {"assault": false, "cols": 0, "limits": 0, "hold_side": -1, "lefts": [], "broke": false, 
	"plate": -1, "asked": false, 


	"zones": 0, "zones0": 0, "open": false, "morale": [], "graces": [], "bar": 0, 


	"zn": 0, "zlimit": 0, "zmine": 0, "rtrain": false, "rheld": false, "rsent": false, "rlift": false, "rlorry": false, 


	"rwait": 0, "rpick": -1, "rother": -1, "rleft": [], 


	"ropen": false, "rsat": 0, "raboard": 0, "roff": 0.0, 


	"purse": -1.0, "pool": -1.0, "purses": 0}

const STAGE_MORALE: = [77.5, 42.25]



static var _staged: Array = []
static var _hurry_t: = 0.0





static func _zone_stage(game: Node, c, fz: FrontZones, delta: float) -> void :
	if _t >= 8.0 and _state == 0:
		_state = 1
		c._sync()
		if FrontMorale.of(c.war) != null:
			(c.war.system("frontmorale") as FrontMorale).morale = STAGE_MORALE.duplicate()
		var home: Vector2 = c.war.front.depots[0]
		for z in fz.zones:

			var at: Vector2 = (z.pos as Vector2) + (home - (z.pos as Vector2)).normalized() * minf(30.0, float(z.r) * 0.5)
			var f: Dictionary = c.war.logistics._new_fob(0, at, 1.0)
			f.stock = 1.0
			c.war.fobs.append(f)
			_staged.append(int(f.id))
		print("[nettest] host: THE ZONES: a FOB of side 0's stood in each of %d zones at %.0f s" % [fz.zones.size(), _t])
	elif _t >= 20.0 and _state == 1:
		_state = 2
		c._sync()
		var gone: Dictionary = c.war.logistics.fob(int(_staged[0])) if not _staged.is_empty() else {}
		if not gone.is_empty():
			c.war.fobs.erase(gone)
		print("[nettest] host: THE ZONES: one FOB taken away at %.0f s" % _t)
	if _state >= 1:
		_hurry_t += delta
		if _hurry_t >= 1.0:
			_hurry_t = 0.0
			c._sync()
			var eco = c.war.system("economy")
			var di: = CampaignBook.i().unit_index("rifles")
			if eco != null:
				for e in eco.queue[0]:
					if int(e.def) == di and int(e.get("force", 0)) > 0:
						e.left = minf(float(e.left), 0.3)



static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	var cp = game.supply.points if game.get("supply") != null and game.supply != null else null
	if cp == null or not CityAssault.on:
		return
	var cz = game.get("campaign")
	if cz != null and FrontZones.of(cz.war) != null:
		_zone_stage(game, cz, FrontZones.of(cz.war), delta)
		return
	if _t >= 8.0 and _t < 20.0:
		var c = game.get("campaign")
		if _state == 0 and c != null and FrontMorale.of(c.war) != null:
			c._sync()
			(c.war.system("frontmorale") as FrontMorale).morale = STAGE_MORALE.duplicate()
		_state = 1
		for bp in cp.points:
			bp.holder = 0
			bp.capture_team = -1
			bp.capture_t = 0.0
		cp._sync_flags()
	elif _t >= 20.0 and _state == 1:
		_state = 2
		cp.points[0].holder = -1
		cp._sync_flags()
		print("[nettest] host: CITY ASSAULT: the hold let go at %.0f s" % _t)



static func client_tick(game: Node) -> void :
	var c = game.get("campaign")
	if c == null:
		return
	_seen.assault = CityAssault.on
	_seen.cols = int(c.front.cols) if c.front != null else 0
	var eco: Array = c.snap.get("economy", [])
	if not eco.is_empty():
		_seen.limits = ((eco[clampi(int(c.player_side), 0, eco.size() - 1)] as Dictionary).get("limits", []) as Array).size()

	var fr: Dictionary = c.snap.get("front", {})
	var staged: = false
	if not fr.is_empty():
		var zs: Array = fr.get("zones", [])
		var ours: = 0
		var nobody: = 0
		for z: Dictionary in zs:
			if int(z.holder) == 0:
				ours += 1
			elif int(z.holder) < 0:
				nobody += 1
		_seen.zones = zs.size()
		if ours == zs.size() and ours > 0:
			staged = true
			_seen.zones0 = ours
			_seen.morale = [float((fr.morale as Array)[0]), float((fr.morale as Array)[1])]
		elif int(_seen.zones0) > 0 and nobody > 0:
			_seen.open = true
		var graces: Array = _seen.graces
		var gr: = snappedf(float(fr.get("grace", 0.0)), 1.0)
		if graces.is_empty() or float(graces[graces.size() - 1]) != gr:
			graces.append(gr)
		var bar = c.find_child("FrontLineBar", true, false)
		if bar != null and not (bar.vm as Dictionary).is_empty():
			_seen.bar = ((bar.vm as Dictionary).get("zones", []) as Array).size()

	var zv: Dictionary = FrontZones.view(c.snap)
	var my_side: = int(c.player_side)
	if not zv.is_empty():
		_seen.zn = (zv.get("list", []) as Array).size()
		_seen.zlimit = int(zv.get("limit", 0))
		var zmine: = 0
		for z in zv.get("list", []):
			if int(z.holder) == my_side:
				zmine += 1
		_seen.zmine = maxi(int(_seen.zmine), zmine)
	if game.get("supply") != null and game.supply != null and my_side >= 0:
		_seen.purse = snappedf(float(game.supply.balance(my_side)), 1.0)
		_seen.pool = snappedf(float(game.supply.side_balance(my_side)), 1.0)
		_seen.purses = (game.supply.camp_purses.get(my_side, []) as Array).size()
	var rs: Dictionary = c.snap.get("reserve", {})
	if staged and not rs.is_empty() and not bool(_seen.rtrain):
		_seen.rtrain = true
		c.submit("train", {"def": "rifles"})

		c.submit("train", {"def": "rifles"})
	if not rs.is_empty() and my_side >= 0 and my_side < 2:
		var my_force: = int(c.player_force)
		var waits: Array = []
		for e in (rs.get("held", [[], []]) as Array)[my_side]:
			if int(e.force) == my_force:
				_seen.rheld = true
				waits.append(int(e.n))
		_seen.rwait = maxi(int(_seen.rwait), waits.size())
		if bool(_seen.rlift):
			_seen.rleft = waits
		if waits.size() >= 2 and not bool(_seen.rsent) and c.war != null and c.war.system("frontreserve") != null:
			_seen.rsent = true

			_seen.rpick = int(waits[1])
			_seen.rother = int(waits[0])
			c.reserve_pick = [int(waits[1])]
			c.reserve_armed = true
			var gate: Vector2 = (c.war.system("frontreserve") as FrontReserve).gate(my_side)
			var mid: Vector2 = c.front.extent() * 0.5
			c.deploy_reserve(c.front.local_of(c.live, gate + (mid - gate).normalized() * 110.0))
		for L in rs.get("lifts", []):
			if int(L.side) == my_side and int(L.force) == my_force:
				_seen.rlift = true
		if bool(_seen.rlift) and game.get("command") != null and game.command != null:
			for v in game.command.my_vehicles():
				if is_instance_valid(v) and v.kind == Vehicle.Kind.TRUCK:
					_seen.rlorry = true

					var open_here: bool = Vehicle.OPEN_LORRY.is_open(v)
					if open_here:
						_seen.ropen = true
					var aboard: = 0
					var sat: = 0
					var off: = 0.0
					var inv: Transform3D = v.ride_xf().affine_inverse()
					for s in game.soldiers:
						if not is_instance_valid(s) or s.dead or s.carrier != v:
							continue
						aboard += 1
						if open_here and s.on_hull and not s.bay_hidden and s.visible and s.ride_pose == Soldier.Ride.SEAT:
							var at: Vector3 = inv * s.global_position
							var near: = INF
							for r: Dictionary in Vehicle.OPEN_LORRY.seats(v):
								near = minf(near, Vector2(at.x - float(r.x), at.z - float(r.z)).length())

							if s.ride_seat_blend > 0.9:
								sat += 1
								off = maxf(off, near)
					_seen.raboard = maxi(int(_seen.raboard), aboard)
					if sat > int(_seen.rsat):
						_seen.rsat = sat
						_seen.roff = snappedf(off, 0.01)
	var hold: Dictionary = (c.snap.get("victory", {}) as Dictionary).get("hold", {})
	var side: = int(hold.get("side", -1))
	if side >= 0 or staged:
		if side >= 0:
			_seen.hold_side = side

		if not bool(_seen.asked):
			_seen.asked = true
			c.submit("train", {"def": "heli"})
			c.submit("train", {"def": "tanks"})
			c.submit("train", {"def": "tanks"})
	if side >= 0:
		var lefts: Array = _seen.lefts
		var left: = snappedf(float(hold.get("left", 0.0)), 1.0)
		if lefts.is_empty() or float(lefts[lefts.size() - 1]) != left:
			lefts.append(left)
		var plate = c.find_child("CityAssaultPlate", true, false)
		if plate != null:
			_seen.plate = int(plate.get("_side"))
	elif int(_seen.hold_side) >= 0:
		_seen.broke = true









static func city(game: Node) -> Dictionary:
	var ar = game.get("arena")
	var at: = PackedInt32Array()
	var n: = 0
	var works: = ""
	var sheds: = 0
	if ar != null:
		sheds = (ar.halls as Array).size()
		var farm = ar.plan.get("farm") if ar.plan != null else null
		if farm is CityPlan and (farm as CityPlan).industry != null:
			works = "%x" % int(((farm as CityPlan).industry as IndustrialTown.Layout).fingerprint())
		for pb in ar.blocks:
			if pb == null or pb.layout == null:
				continue
			var r: Rect2 = pb.layout.rect
			n += 1
			at.append(roundi(r.position.x))
			at.append(roundi(r.position.y))
			at.append(roundi(r.size.x))
			at.append(roundi(r.size.y))
	return {"soviet": SovietCity.on, "blocks": n, "print": "%x" % hash(at), 
		"industrial": IndustrialTown.on, "works": works, "sheds": sheds}


static func report(game: Node, r: Dictionary) -> void :
	if not Net.is_client():
		return

	if CityAssault.on:
		r["city"] = city(game)
	if on:
		r["assault"] = _seen.duplicate(true)





static func _finish_city(last: Dictionary, game: Node) -> int:
	if not CityAssault.on or (game.get("campaign") == null and not SovietCity.on and not IndustrialTown.on):
		return 0
	var h: = city(game)
	var j: Dictionary = last.get("city", {})
	var same: = bool(j.get("soviet", false)) == bool(h.soviet) and bool(j.get("industrial", false)) == bool(h.industrial)\
	and int(j.get("blocks", -1)) == int(h.blocks) and int(h.blocks) > 0 and String(j.get("print", "")) == String(h.print)
	print("[nettest] %s  CITY ASSAULT: the joiner's city is the host's, off the config: %s, %d panel blocks where the host's stand (the host's %s, %d)" % [
		"PASS" if same else "FAIL", _layout_word(j), int(j.get("blocks", -1)), _layout_word(h), int(h.blocks)])
	return (0 if same else 1) + _finish_works(j, h)



static func _layout_word(c: Dictionary) -> String:
	if bool(c.get("soviet", false)):
		return "SOVIET CITY's natural layout"
	return "INDUSTRIAL TOWN's works" if bool(c.get("industrial", false)) else "the grid"





static func _finish_works(j: Dictionary, h: Dictionary) -> int:
	if not bool(h.get("industrial", false)) and not bool(j.get("industrial", false)):
		return 0
	var same: = bool(j.get("industrial", false)) == bool(h.get("industrial", false))\
	and String(h.get("works", "")) != "" and String(j.get("works", "")) == String(h.get("works", ""))\
	and int(j.get("sheds", -1)) == int(h.get("sheds", 0))
	print("[nettest] %s  INDUSTRIAL TOWN: the joiner laid the host's works, off the config: %s, plan %s, %d sheds raised (the host's %s, plan %s, %d)" % [
		"PASS" if same else "FAIL", "a works" if bool(j.get("industrial", false)) else "no works", 
		String(j.get("works", "")) if String(j.get("works", "")) != "" else "none", int(j.get("sheds", -1)), 
		"a works" if bool(h.get("industrial", false)) else "no works", 
		String(h.get("works", "")) if String(h.get("works", "")) != "" else "none", int(h.get("sheds", 0))])
	return 0 if same else 1



static func finish(last: Dictionary, game: Node) -> int:
	var city_fails: = _finish_city(last, game)
	if not on:
		return city_fails
	if not CityAssault.on:
		print("[nettest] SKIP  CITY ASSAULT: not this war")
		return city_fails
	var j: Dictionary = last.get("assault", {})
	var lefts: Array = j.get("lefts", [])
	var part = game.net_game.campaign_part if game.get("net_game") != null else null
	var tr: Array = (part.kinds_in as Dictionary).get("train", [0, 0, ""]) if part != null else [0, 0, ""]
	var tanks: = -1
	if game.get("campaign") != null and game.campaign.war != null:
		tanks = CityAssault.count(game.campaign.war, 0, CityAssault.Hull.TANK)
	var lines: = [
		[bool(j.get("assault", false)) and int(j.get("cols", 0)) == CityAssault.GRID, 
			"the joiner's war is CITY ASSAULT on its own map, off the config (%d sectors a side)" % int(j.get("cols", 0))], 
		[int(j.get("limits", 0)) == CityAssault.LIMITS.size(), "the limits on its TRAIN cards off the snapshot (%d rows)" % int(j.get("limits", 0))], 
	]
	var by_morale: bool = game.get("campaign") != null and FrontMorale.of(game.campaign.war) != null
	if by_morale:
		var jm: Array = j.get("morale", [])
		var graces: Array = j.get("graces", [])
		lines.append_array([
			[int(j.get("zones", 0)) == CityAssault.flags_all(game.campaign.war) and int(j.get("zones0", 0)) == int(j.get("zones", 0)), 
				"THE LINE: the joiner has the host's zones and their holders off the snapshot (%d zones, %d seen side 0's)" % [int(j.get("zones", 0)), int(j.get("zones0", 0))]], 
			[jm.size() == 2 and absf(float(jm[0]) - float(STAGE_MORALE[0])) < 1.5 and absf(float(jm[1]) - float(STAGE_MORALE[1])) < 1.5, 
				"THE LINE: ...and the two armies' morale as the host has it (%s, the host gave %s)" % [str(jm), str(STAGE_MORALE)]], 
			[graces.size() >= 3 and float(graces[0]) > float(graces[graces.size() - 1]), 
				"THE LINE: ...and the opening's clock running down (%s)" % str(graces.slice(0, 4))], 
			[int(j.get("bar", 0)) == int(j.get("zones", -1)) and int(j.get("bar", 0)) > 0, "THE LINE: its strip is up and reads them (%d zones)" % int(j.get("bar", 0))], 
			[bool(j.get("open", false)), "THE LINE: ...and shows the flag the host let go"], 
			[int(j.get("hold_side", -1)) < 0, "THE LINE: no hold clock is sent under it"], 
		])
	else:
		lines.append_array([
		[int(j.get("hold_side", -1)) == 0 and lefts.size() >= 3 and float(lefts[0]) > float(lefts[lefts.size() - 1]), 
			"the host's hold on every flag ticks down on the joiner (%s)" % str(lefts.slice(0, 4))], 
		[int(j.get("plate", -1)) == 0, "...and its plate is up (%d)" % int(j.get("plate", -1))], 
		[bool(j.get("broke", false)), "...and goes when a flag is let go"], 
		])
	lines.append_array([
		[int(tr[1]) >= 2 and tanks <= 1, "its gunship and second tank refused by the host's door, the first tank made: %d carried out, %d refused, '%s'; %d tank on side 0" % [
			int(tr[0]), int(tr[1]), String(tr[2]), tanks]], 
	])

	var cw = game.campaign.war if game.get("campaign") != null and game.campaign != null else null
	var hz: FrontZones = FrontZones.of(cw) if cw != null else null
	if hz != null:
		lines.append_array([
			[int(j.get("zn", 0)) == hz.zones.size() and int(j.get("zlimit", 0)) == hz.limit() and int(j.get("zmine", 0)) == hz.zones.size(), 
				"THE ZONES: the joiner has the host's zones and the FOB limit off the snapshot, and saw every one its side's by the FOBs stood in them (%d zones, %d FOBs a side, %d seen ours; the host's %d and %d)"
				%[int(j.get("zn", 0)), int(j.get("zlimit", 0)), int(j.get("zmine", 0)), hz.zones.size(), hz.limit()]], 
		])
	var hr: FrontReserve = FrontReserve.of(cw) if cw != null else null
	if hr != null and hz != null:
		lines.append_array([
			[bool(j.get("rheld", false)) and bool(j.get("rsent", false)) and int(hr.deployed[0]) >= 1, 
				"THE RESERVE: the joiner's section waited in its reserve on its own screen, and its order to send for it was carried out by the host (%d sent for on side 0)"
				%int(hr.deployed[0])], 
			[bool(j.get("rlift", false)) and bool(j.get("rlorry", false)), 
				"THE RESERVE: ...it saw its lorry on the road off the snapshot (%s) and the lorry was its own to hold (%s)"
				%[str(bool(j.get("rlift", false))), str(bool(j.get("rlorry", false)))]], 
		])

		if Vehicle.OPEN_LORRY.on:
			lines.append([bool(j.get("ropen", false)) and int(j.get("rsat", 0)) >= 8 and float(j.get("roff", 9.0)) <= 0.75, 
				"THE OPEN LORRY: the joiner's copy of its lorry is the open one, and it saw its squad sat on its seats (%d sat at the most of %d aboard, the furthest %.2f m from a seat in its copy's frame)"
				%[int(j.get("rsat", 0)), int(j.get("raboard", 0)), float(j.get("roff", 9.0))]])
		else:
			lines.append([ not bool(j.get("ropen", false)) and int(j.get("rsat", 0)) == 0, 
				"THE OPEN LORRY (--oldlorryback): the joiner's lorry is the covered one, nobody seen in its back (%d aboard at the most)"
				%int(j.get("raboard", 0))])

		var still: Array = []
		for r in hr.held[0]:
			if int(r.force) > 0:
				still.append(int(r.n))
		var jleft: Array = j.get("rleft", [])

		var rother: = int(j.get("rother", -1))
		lines.append([int(j.get("rwait", 0)) >= 2 and int(j.get("rpick", -1)) >= 0 and rother >= 0
			and not still.has(int(j.get("rpick", -1))) and still.has(rother) and jleft.has(rother) and not jleft.has(int(j.get("rpick", -1))), 
			"THE RESERVE: ...of two waiting the joiner picked one (no. %d) and it went alone: the one beside it (no. %d) still waits on the host (%s) and on the joiner's screen (%s); %d sent for on side 0 in all"
			%[int(j.get("rpick", -1)), rother, str(still), str(jleft), int(hr.deployed[0])]])

	var eco_p = cw.system("economy") if cw != null else null
	if eco_p != null and SupplyNet.own_purse_on and eco_p.split(0):
		game.campaign._sync()
		var jf: = mini(1, eco_p.purses(0) - 1)
		var want_p: = float(eco_p.amount(0, "supply", jf))
		var side_p: = float(eco_p.amount(0, "supply"))
		var jp: = float(j.get("purse", -1.0))
		var jpool: = float(j.get("pool", -1.0))
		lines.append([int(j.get("purses", 0)) >= 2 and jp >= 0.0 and absf(jp - want_p) <= maxf(250.0, want_p * 0.15) and jp <= jpool + 1.0, 
			"THE PURSES: the joiner's build menu read its own purse (%.0f; the host's war has it at %.0f) and not its side's whole (%.0f there, %.0f on the host), %d purses on its side"
			%[jp, want_p, jpool, side_p, int(j.get("purses", 0))]])
	var fails: = city_fails
	for l in lines:
		print("[nettest] %s  CITY ASSAULT: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
