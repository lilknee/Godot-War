class_name FrontZones
extends CampaignSystem

























































static var on: bool = not UserArgs.args.has("--nofrontzones")
















const FRONT_NEW: = preload("res://scripts/logistics/front_new.gd")
static var flow_on: bool = not UserArgs.args.has("--oldfrontflow") and FRONT_NEW.live()
const FLOW_SUPPLY: = 120.0

const R_FLAG: = 85.0
const R_SHARE: = 0.48
const R_MIN: = 45.0

const TOWN_PAST: = 80.0
const R_TOWN_MIN: = 130.0
const R_TOWN_MAX: = 240.0

const PAY: = 80.0
const PAY_FAR_K: = 2.0
const PAY_EVERY: = 60.0

const DRY: = 0.03
const STEP: = 1.0

const FOBS_OF_7: = 3





const FOBS_LEAST: = 2
static var fair_limit_on: bool = not UserArgs.args.has("--oldzonelimit")




static var limit_on: bool = UserArgs.args.has("--zonelimit") and not UserArgs.args.has("--nozonelimit")




static var letters_by_ground: bool = not UserArgs.args.has("--oldzoneletters")

const AI_EVERY: = 20.0
const AI_KEEP_SUPPLY: = 900.0

const TAKE_ROLE: = "zonefob"
const TAKE_REACH: = 650.0
const TAKE_ON: = 22.0




const ROAD_ON: = 35.0
const ROAD_OFF: = 55.0
const ROAD_HOLD_S: = 20.0
const ROAD_CLEAR_S: = 15.0
const ROAD_SPARE: = 70.0
static var road_men_on: bool = not UserArgs.args.has("--oldroadcut")




static var take_every_step: bool = not UserArgs.args.has("--oldzonetake")
const TAKE_FOE_R: = 110.0
const TAKE_FOE_FRESH: = 120.0
const TAKE_ODDS: = 1.4

const AI_STUCK_S: = 120.0

const AI_NEAR: = 200.0


var zones: Array = []

var hold: Array = []
var paid: = [0.0, 0.0]

var men_paid: = [0.0, 0.0]

var turns: = 0
var ai_put: = [0, 0]

var ai_sent: = [0, 0]


var struck: = [0, 0]
var ai_gave_up: = [0, 0]

var _posted: = {}
var _pay_t: Array = []
var _t: = 0.0
var _ai_t: = [7.0, 13.0]
var _said: = {}


func _init() -> void :
	name = "frontzones"



func applies() -> bool:
	return on and CampaignVictory.onemap() and not CampaignVictory.conquest_on



static func of(w: CampaignWar) -> FrontZones:
	if w == null:
		return null
	var fz = w.system("frontzones")
	return fz if fz != null and (fz as FrontZones).applies() else null


func setup(w: CampaignWar) -> void :
	super.setup(w)
	zones.clear()
	hold.clear()
	_pay_t.clear()
	if applies():
		_lay()



func _lay() -> void :
	var tw = war.system("towns")
	if tw == null:
		return
	var out: Array = []
	if CityAssault.on:
		for i in (tw.points as Array).size():
			var p: Dictionary = tw.points[i]
			out.append({"key": "f" + String(p.letter), "letter": String(p.letter), "name": "ZONE " + String(p.letter), 
				"pos": p.pos, "r": R_FLAG, "pts": [i], "sector": int(p.sector)})
	else:
		var keys: Array = (tw._of as Dictionary).keys()
		keys.sort()
		for k in keys:
			var ids: Array = tw._of[k]
			if ids.is_empty():
				continue
			var sc: CampaignFront.Sector = war.front.sectors[int(k)]
			var far: = 0.0
			for i in ids:
				far = maxf(far, (tw.points[int(i)].pos as Vector2).distance_to(sc.centre))
			out.append({"key": "t%d" % int(k), "letter": String.chr(65 + out.size()), "name": String(sc.town).to_upper(), 
				"pos": sc.centre, "r": clampf(far + TOWN_PAST, R_TOWN_MIN, R_TOWN_MAX), "pts": ids.duplicate(), 
				"sector": int(k)})
		_letter_down_the_map(out)

	for a in out.size():
		var near: = INF
		for b in out.size():
			if a != b:
				near = minf(near, (out[a].pos as Vector2).distance_to(out[b].pos))
		if near < INF:
			out[a].r = maxf(minf(float(out[a].r), near * R_SHARE), R_MIN)
	zones = out
	while hold.size() < zones.size():
		hold.append({"holder": -1, "grey": false, "fob": [-1, -1], "taking": -1, "clock": 0.0, 
			"paying": [false, false], "why": ["", ""]})

		_pay_t.append(PAY_EVERY * fposmod(float(hold.size()) * 0.6180339, 1.0))
	if hold.size() > zones.size():
		hold.resize(zones.size())
		_pay_t.resize(zones.size())





func _letter_down_the_map(out: Array) -> void :
	if not letters_by_ground or out.size() < 2:
		return
	var from: Vector2 = war.front.depots[0]
	var along: Vector2 = (war.front.depots[1] as Vector2) - from
	if along.length() < 1.0:
		return
	along = along.normalized()
	out.sort_custom( func(x: Dictionary, y: Dictionary) -> bool:
		var dx: float = ((x.pos as Vector2) - from).dot(along)
		var dy: float = ((y.pos as Vector2) - from).dot(along)
		return dx < dy if absf(dx - dy) > 0.5 else int(x.sector) < int(y.sector))
	for i in out.size():
		out[i].letter = String(OneMapFlags.LETTERS[mini(i, OneMapFlags.LETTERS.size() - 1)])



func limit() -> int:
	return limit_of(zones.size())




static func limit_of(n: int) -> int:
	if not limit_on:
		return maxi(n, 1)
	var share: = int(floor(float(n) * float(FOBS_OF_7) / 7.0 + 0.001))
	if fair_limit_on and n >= 3:
		share = maxi(share, FOBS_LEAST)
	return clampi(share, 1, maxi(n - 1, 1))




func rows() -> Array:
	if zones.is_empty():
		_lay()
	var out: Array = []
	for zi in mini(zones.size(), hold.size()):
		var z: Dictionary = zones[zi]
		var h: Dictionary = hold[zi]
		out.append({"key": String(z.key), "letter": String(z.letter), "name": String(z.name), "pos": z.pos, 
			"holder": int(h.holder), "taking": int(h.taking), "clock": float(h.clock), "grey": bool(h.grey)})
	return out



func have(side: int) -> int:
	var n: = 0
	for f in war.fobs:
		if int(f.side) == side and int(f.kind) != CampaignLogistics.Kind.MAIN:
			n += 1
	return n



func zone_of_sector(k: int) -> int:
	var key: = "t%d" % k
	for zi in zones.size():
		if String(zones[zi].key) == key:
			return zi
	return -1



func zone_at(at: Vector2) -> int:
	for zi in zones.size():
		if (zones[zi].pos as Vector2).distance_to(at) <= float(zones[zi].r):
			return zi
	return -1



func fob_in(zi: int, side: int, standing: = false) -> Dictionary:
	var z: Dictionary = zones[zi]
	for f in war.fobs:
		if int(f.side) != side or int(f.kind) == CampaignLogistics.Kind.MAIN:
			continue
		if standing and float(f.built) < 1.0:
			continue
		if (f.pos as Vector2).distance_to(z.pos) <= float(z.r):
			return f
	return {}



func why_not(side: int, at: Vector2) -> String:
	if zones.is_empty():
		_lay()
	var zi: = zone_at(at)
	if zi < 0:
		return "not in a zone"
	if not fob_in(zi, side).is_empty():
		return "this zone has a FOB of yours"
	if have(side) >= limit():
		return "no FOBs left (%d of %d)" % [have(side), limit()]
	return ""




func pay_of(zi: int, side: int) -> float:

	if flow_on:
		return FLOW_SUPPLY
	var home: Vector2 = war.front.depots[side]
	var lo: = INF
	var hi: = 0.0
	for z in zones:
		var d: = (z.pos as Vector2).distance_to(home)
		lo = minf(lo, d)
		hi = maxf(hi, d)
	var t: = 0.0
	if hi - lo > 1.0:
		t = clampf(((zones[zi].pos as Vector2).distance_to(home) - lo) / (hi - lo), 0.0, 1.0)
	return roundf(PAY * (1.0 + (PAY_FAR_K - 1.0) * t) / 5.0) * 5.0



func hour(side: int) -> float:
	var n: = 0.0
	for zi in mini(zones.size(), hold.size()):
		if int(hold[zi].holder) == side and bool((hold[zi].paying as Array)[side]):
			n += pay_of(zi, side) * 60.0
	return n


func step(dt: float) -> void :
	if not applies():
		return
	_t += dt
	if _t < STEP:
		return
	var took: = _t
	_t = 0.0
	_lay()
	if zones.is_empty():
		return
	_strike_paper()
	_read()
	_pay(took)
	for side in 2:
		if war.ai_buys(side):
			_ai_t[side] = float(_ai_t[side]) + took
			if float(_ai_t[side]) >= AI_EVERY:
				_ai_give_up(side, AI_EVERY)
				_ai_t[side] = 0.0
				_ai_build(side)
				if not take_every_step:
					_ai_take(side)



			if take_every_step:
				_ai_take(side)






func _strike_paper() -> void :
	for k in range(war.fobs.size() - 1, -1, -1):
		var f: Dictionary = war.fobs[k]
		var side: = int(f.side)
		if int(f.kind) == CampaignLogistics.Kind.MAIN or float(f.built) >= 1.0 or side < 0 or side > 1\
		or not war.stood_down(side):
			continue
		if war.order(side, "fob_cancel", {"id": int(f.id)}) == "":
			struck[side] = int(struck[side]) + 1




func _units_in(zi: int, side: int, reach: = -1.0) -> int:
	var z: Dictionary = zones[zi]
	var r: = float(z.r) if reach < 0.0 else reach
	var n: = 0
	for u in war.units:
		if u.side == side and not u.empty() and not u.air and not u.broken and u.pos.distance_to(z.pos) <= r:
			n += 1
	return n






func road_cut(f: Dictionary) -> bool:
	var r: PackedVector2Array = f.route
	var was: = bool(f.get("road_cut", false))
	var dt: = clampf(war.clock - float(f.get("road_at", war.clock)), 0.0, CampaignWar.CONTROL_STEP * 3.0)
	f["road_at"] = war.clock
	var at: = _enemy_on(r, int(f.side), ROAD_OFF if was else ROAD_ON, ROAD_SPARE if float(f.built) >= 1.0 else 0.0)
	var t: = float(f.get("road_t", 0.0))
	if was == (at != Vector2.INF):

		t = 0.0
	else:
		t += dt
		if t >= (ROAD_CLEAR_S if was else ROAD_HOLD_S):
			was = not was
			t = 0.0
	if at != Vector2.INF:
		f["cut_at"] = at
	f["road_cut"] = was
	f["road_t"] = t
	var rv = war.system("rivers")
	if rv != null and rv.route_cut(r):
		return true
	return was





func _enemy_on(r: PackedVector2Array, side: int, reach: float, spare: float) -> Vector2:
	if r.size() < 2:
		return Vector2.INF
	var end: = r[r.size() - 1]
	var best: = Vector2.INF
	var best_d: = reach
	for u in war.units:
		if u.side == side or u.empty() or u.air or u.broken or u.ride != "":
			continue
		var p: Vector2 = u.pos
		if spare > 0.0 and p.distance_to(end) <= spare:
			continue
		for k in range(1, r.size()):
			var d: = Geometry2D.get_closest_point_to_segment(p, r[k - 1], r[k]).distance_to(p)
			if d <= best_d:
				best_d = d
				best = p
	return best





func _ai_give_up(side: int, dt: float) -> void :
	for k in range(war.fobs.size() - 1, -1, -1):
		var f: Dictionary = war.fobs[k]
		if int(f.side) != side or int(f.kind) == CampaignLogistics.Kind.MAIN or float(f.built) >= 1.0:
			continue
		if not bool(f.get("cut", false)):
			f["stuck_t"] = 0.0
			continue
		f["stuck_t"] = float(f.get("stuck_t", 0.0)) + dt
		if float(f.stuck_t) >= AI_STUCK_S and zone_at(f.pos) >= 0\
		and war.order(side, "fob_cancel", {"id": int(f.id)}) == "":
			ai_gave_up[side] = int(ai_gave_up[side]) + 1



func _read() -> void :
	var tw = war.system("towns")
	var need: = float(OneMapFlags.CAPTURE_S) if CityAssault.on\
	else float(CampaignBook.i().rule("towns.capture_s", 120.0))
	for zi in zones.size():
		var z: Dictionary = zones[zi]
		var h: Dictionary = hold[zi]
		var f0: = fob_in(zi, 0, true)
		var f1: = fob_in(zi, 1, true)
		var now: = -1
		var grey: = false
		if not f0.is_empty() and not f1.is_empty():
			grey = true
		elif not f0.is_empty():
			now = 0
		elif not f1.is_empty():
			now = 1
		var was: = int(h.holder)
		var was_grey: = bool(h.grey)
		h.holder = now
		h.grey = grey
		h.fob = [int(f0.get("id", -1)), int(f1.get("id", -1))]

		var taking: = -1
		var clock: = 0.0
		if now >= 0:
			var mine: Dictionary = f0 if now == 0 else f1
			if int(mine.get("take_side", -1)) == 1 - now and float(mine.get("take_k", 0.0)) > 0.0:
				taking = 1 - now
				clock = clampf(float(mine.take_k), 0.0, 1.0)
		h.taking = taking
		h.clock = clock

		for side in 2:
			var f: Dictionary = f0 if side == 0 else f1
			var w: = ""
			if now != side:
				w = "CONTESTED" if grey and not f.is_empty() else ""
			elif bool(f.get("cut", false)):

				w = "ENEMY ON ITS ROAD" if road_men_on and bool(f.get("road_cut", false)) else "CUT OFF"
			elif flow_on:

				if not bool(f.get("flow", false)):
					w = "LORRY LOST" if bool(f.get("lorry_lost", false)) else "NO LORRY YET"
			elif float(f.get("stock", 0.0)) < DRY:
				w = "OUT OF AMMUNITION"
			(h.why as Array)[side] = w
			(h.paying as Array)[side] = now == side and w == ""

		var goals: Array = [z.pos, z.pos]
		for side in 2:
			var his: Dictionary = f1 if side == 0 else f0
			var ours: Dictionary = f0 if side == 0 else f1
			if not his.is_empty():
				goals[side] = his.pos
			elif not ours.is_empty():
				goals[side] = ours.pos
		if tw != null:
			for i in z.pts:
				var p: Dictionary = tw.points[int(i)]
				var pw: = int(p.holder)
				p.holder = now
				p.taking = taking
				p.clock = clock * need
				p["grey"] = grey
				p["goals"] = goals
				if pw != now:
					tw._taken(p, pw)
		if was != now or was_grey != grey:
			turns += 1
			_say_turn(zi, was, now, grey)


func _say_turn(zi: int, was: int, now: int, grey: bool) -> void :
	var z: Dictionary = zones[zi]
	var nm: = String(z.name) if not CityAssault.on else "Zone %s" % String(z.letter)
	if grey:
		for side in 2:
			war.say(side, "%s is contested: both sides have a FOB in it. It pays nobody." % nm, z.pos)
	elif now >= 0:
		war.say(now, "%s is ours: our FOB stands in it." % nm, z.pos)
		war.say(1 - now, "The enemy holds %s: his FOB stands in it." % nm, z.pos)
	elif was >= 0:
		war.say(was, "%s is ours no longer: no FOB of ours stands in it." % nm, z.pos)
	war.post("zone", now, z.pos, {"zone": String(z.key), "letter": String(z.letter), "from": was, "grey": grey})



func _pay(dt: float) -> void :
	var eco = war.system("economy")
	var ts = war.system("townpay")
	for zi in zones.size():
		_pay_t[zi] = float(_pay_t[zi]) + dt
		if float(_pay_t[zi]) < PAY_EVERY:
			continue
		_pay_t[zi] = float(_pay_t[zi]) - PAY_EVERY
		var h: Dictionary = hold[zi]
		var side: = int(h.holder)
		if side < 0 or side > 1 or not bool((h.paying as Array)[side]):
			continue
		var n: = pay_of(zi, side)


		var whose: = int(fob_in(zi, side, true).get("force", -1))
		if ts != null:

			var before: float = float(ts.paid[side])
			ts._pay(side, int(zones[zi].sector), eco, n, whose)
			paid[side] = float(paid[side]) + float(ts.paid[side]) - before
		elif eco != null:
			var was: float = eco.amount(side, "supply")
			eco.earn(side, "supply", n, whose)
			paid[side] = float(paid[side]) + eco.amount(side, "supply") - was

		if flow_on and eco != null:
			var men: = float(CampaignBook.i().rule("towns.men_hour", 25.0)) / 60.0
			eco.earn(side, "manpower", men, whose)
			men_paid[side] = float(men_paid[side]) + men




func _ai_build(side: int) -> void :
	if have(side) >= limit():
		return
	var eco = war.system("economy")
	if eco != null and float(eco.amount(side, "supply")) < AI_KEEP_SUPPLY:
		return
	var order: Array = []
	for zi in zones.size():
		if fob_in(zi, side).is_empty():

			order.append([pay_of(zi, side) - (0.001 * (zones[zi].pos as Vector2).distance_to(war.front.depots[side])
				if flow_on else 0.0), zi])
	order.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var home: Vector2 = war.front.depots[side]
	for e: Array in order:
		var z: Dictionary = zones[int(e[1])]



		if road_men_on:
			if _units_in(int(e[1]), 1 - side) > 0:
				continue
			if _units_in(int(e[1]), side) == 0 and _units_in(int(e[1]), 1 - side, maxf(float(z.r) * 2.0, AI_NEAR)) > 0:
				continue
		var c: Vector2 = z.pos
		var r: = float(z.r)
		var sites: Array = [c]
		for ring: float in [0.4, 0.75]:
			for i in 8:
				sites.append(c + Vector2.from_angle(TAU * float(i) / 8.0) * r * ring)

		sites.sort_custom( func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(home) < b.distance_squared_to(home))

		sites = FobHouse.ai_first(side, sites, c, r)
		for q: Vector2 in sites:
			if war.logistics.why_not(side, q) == "" and war.order(side, "fob", {"at": q}) == "":
				ai_put[side] = int(ai_put[side]) + 1
				war.say(side, "A FOB is going up in %s." % (String(z.name) if not CityAssault.on else "zone %s" % String(z.letter)), q)
				return




func _seen_at(side: int, at: Vector2) -> float:
	var n: = 0.0
	for id in war.known[side]:
		var k: Dictionary = war.known[side][id]
		if war.clock - float(k.t) <= TAKE_FOE_FRESH and (k.pos as Vector2).distance_to(at) <= TAKE_FOE_R:
			n += float(k.n)
	return n








func _ai_take(side: int) -> void :
	if CityAssault.on:
		return
	var busy: = {}
	for id in _posted.keys():
		var u: = war.unit(int(id))
		if u == null or u.side != side:
			if u == null:
				_posted.erase(id)
			continue
		var f: = war.logistics.fob(int(_posted[id]))
		if u.empty() or f.is_empty() or int(f.side) == side or u.broken or not u.can_attack() or u.players()\
		or u.op != CampaignUnit.ERRAND or u.op_role != TAKE_ROLE:
			if u.op == CampaignUnit.ERRAND and u.op_role == TAKE_ROLE:
				u.op = 0
				u.op_role = ""
			_posted.erase(id)
			continue
		busy[int(f.id)] = true
		if u.goal == Vector2.INF and u.order == CampaignUnit.Order.HOLD and u.pos.distance_to(f.pos) > TAKE_ON:
			war.send(u, CampaignUnit.Order.ATTACK, f.pos)
	for zi in zones.size():
		var his: = fob_in(zi, 1 - side, true)
		if his.is_empty() or busy.has(int(his.id)):
			continue
		var best: CampaignUnit = null
		var best_d: = TAKE_REACH


		var foe: = _seen_at(side, his.pos) if take_every_step else 0.0
		for u in war.units:
			if u.side != side or u.empty() or u.men.is_empty() or u.area < 0 or u.op != 0\
			or u.players() or not u.can_attack()\
			or u.air or u.indirect() or u.ride != "" or not u.assaults():
				continue



			var idle: bool = u.order == CampaignUnit.Order.HOLD and u.goal == Vector2.INF
			var marching: bool = take_every_step and u.order == CampaignUnit.Order.MOVE
			if not idle and not marching:
				continue
			if foe > 0.0 and u.strength() < foe * TAKE_ODDS:
				continue
			var d: = u.pos.distance_to(his.pos)
			if d < best_d:
				best_d = d
				best = u
		if best == null:
			continue
		war.send(best, CampaignUnit.Order.ATTACK, his.pos)
		best.op = CampaignUnit.ERRAND
		best.op_role = TAKE_ROLE
		_posted[best.id] = int(his.id)
		busy[int(his.id)] = true
		ai_sent[side] = int(ai_sent[side]) + 1
		war.note(side, "expand", 1, his.pos)





func live(c, _delta: float) -> void :
	if not applies():
		CapturePoints.zone_held = false
		return
	CapturePoints.zone_held = true
	if c == null or c.game == null or c.game.supply == null:
		return
	var L: CampaignLogistics = c.war.logistics
	var need: = maxf(SupplyNet.base_capture_time(), 1.0)
	for lf in c.game.supply.fobs:
		if not is_instance_valid(lf) or not lf.has_meta(&"campaign_fob"):
			continue
		var f: = L.fob(int(lf.get_meta(&"campaign_fob")))
		if f.is_empty():
			continue
		var on_it: bool = int(lf.capture_team) >= 0 and float(lf.capture_t) > 0.0
		f["take_side"] = int(lf.capture_team) if on_it else -1
		f["take_k"] = clampf(float(lf.capture_t) / need, 0.0, 1.0) if on_it else 0.0




static func install(c) -> void :
	var wr: WeakRef = weakref(c)
	SupplyNet.zone_check = func(team: int, at: Vector3) -> String:
		return FrontZones.battle_why_not(team, at, wr.get_ref())
	SupplyNet.zone_limit = func() -> int:
		var cc = wr.get_ref()
		if cc == null or cc.war == null or FrontZones.of(cc.war) == null:
			return 0
		return int(FrontZones.view(cc.snap).get("limit", 0))




static func title(z: Dictionary) -> String:
	var nm: = String(z.get("name", ""))
	var lt: = String(z.get("letter", ""))
	if lt == "" or nm.begins_with("ZONE ") or not letters_by_ground:
		return nm
	return "%s  ·  %s" % [lt, nm]



static func view(snap: Dictionary) -> Dictionary:
	var z = snap.get("zones")
	return z if z is Dictionary else {}



static func row_at(v: Dictionary, at: Vector2) -> Dictionary:
	for z in v.get("list", []):
		if (z.pos as Vector2).distance_to(at) <= float(z.r):
			return z
	return {}




static func why_not_on(snap: Dictionary, side: int, at: Vector2) -> String:
	var v: = view(snap)
	if v.is_empty():
		return ""
	var z: = row_at(v, at)
	if z.is_empty():
		return "not in a zone"
	if bool((z.get("fobs", [false, false]) as Array)[side]):

		if not bool((z.get("up", [true, true]) as Array)[side]):
			return "this zone has a FOB of yours going up"
		return "this zone has a FOB of yours"
	var have_n: = int((v.get("have", [0, 0]) as Array)[side])
	if have_n >= int(v.get("limit", 99)):
		return "no FOBs left (%d of %d)" % [have_n, int(v.get("limit", 0))]
	return ""




static func battle_why_not(team: int, at: Vector3, c) -> String:
	if c == null or not is_instance_valid(c) or c.war == null or FrontZones.of(c.war) == null or team < 0 or team > 1:
		return ""
	var fat: Vector2 = c.front.front_of(c.live, at)
	var w: = why_not_on(c.snap, team, fat)
	if w == "":

		var z: = row_at(view(c.snap), fat)
		var sn = c.game.supply if c.game != null else null
		if not z.is_empty() and sn != null:
			for f in sn.fobs:
				if is_instance_valid(f) and int(f.team) == team and f.hp > 0.0\
				and (c.front.front_of(c.live, f.global_position) as Vector2).distance_to(z.pos) <= float(z.r):
					return "ZONE HAS OUR FOB"
		return ""
	if w.begins_with("not in"):
		return "NOT IN A ZONE"
	if w.ends_with("going up"):
		return "OUR FOB IS GOING UP HERE"
	if w.begins_with("this zone"):
		return "ZONE HAS OUR FOB"
	return w.to_upper()



static func ghost_words(c, team: int, at: Vector3) -> String:
	if c == null or not is_instance_valid(c) or c.war == null or team < 0 or team > 1:
		return ""
	var z: = row_at(view(c.snap), c.front.front_of(c.live, at))
	if z.is_empty():
		return ""
	return "%s  ·  +%d SUPPLY A MINUTE" % [title(z), roundi(float((z.pay as Array)[team]))]


func publish(snap: Dictionary) -> void :
	if not applies():
		return
	if zones.is_empty():
		_lay()
	var list: Array = []
	for zi in mini(zones.size(), hold.size()):
		var z: Dictionary = zones[zi]
		var h: Dictionary = hold[zi]
		list.append({"key": String(z.key), "letter": String(z.letter), "name": String(z.name), "pos": z.pos, "r": float(z.r), 
			"holder": int(h.holder), "grey": bool(h.grey), "taking": int(h.taking), "clock": float(h.clock), 
			"fobs": [ not fob_in(zi, 0).is_empty(), not fob_in(zi, 1).is_empty()], 
			"up": [ not fob_in(zi, 0, true).is_empty(), not fob_in(zi, 1, true).is_empty()], 
			"pay": [pay_of(zi, 0), pay_of(zi, 1)], "paying": (h.paying as Array).duplicate(), 
			"why": (h.why as Array).duplicate()})
	snap["zones"] = {"limit": limit(), "have": [have(0), have(1)], "list": list, "paid": paid.duplicate()}


func save() -> Dictionary:
	var posted: = {}
	for id in _posted:
		posted[str(id)] = int(_posted[id])
	return {"paid": paid, "pay_t": _pay_t, "turns": turns, "posted": posted}


func restore(d: Dictionary) -> void :
	if d.has("paid"):
		paid = [float(d.paid[0]), float(d.paid[1])]
	var pt: Array = d.get("pay_t", [])
	_lay()
	for i in mini(pt.size(), _pay_t.size()):
		_pay_t[i] = float(pt[i])
	turns = int(d.get("turns", 0))
	_posted.clear()
	for id in d.get("posted", {}):
		_posted[int(id)] = int(d.posted[id])


func ai_rows() -> PackedStringArray:
	return PackedStringArray(["FrontZones._ai_build", "FrontZones._ai_take", "FrontZones._ai_give_up", 
		"CityAssaultAI._wants", "CityAssaultAI._at"])
