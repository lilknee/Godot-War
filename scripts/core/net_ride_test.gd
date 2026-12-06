class_name NetRideTest
extends NetPart














const SEATS_INSIDE: = 10
const ROOF: = 6
const DECK: = 6

const MEAN_OFF: = 0.35
const MOST_OFF: = 1.0

static var test_on: bool = UserArgs.args.has("--nettest-ride")

var _t: = 0.0
var _stage: = 0
var _car: Vehicle = null
var _tank: Vehicle = null
var _said: = PackedStringArray()
var _h_top: = 0
var _h_in: = 0
var _h_deck: = 0
var _h_from: = Vector3.INF
var _h_moved: = 0.0

var _c_off_sum: = 0.0
var _c_off_n: = 0
var _c_off_most: = 0.0
var _c_roof: = 0
var _c_deck: = 0
var _c_hidden: = 0
var _c_moved: = 0.0
var _c_from: = {}


func host_physics(delta: float) -> void :
	if not test_on or not ng.is_live() or game.arena == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 6.0:
				return
			var none: Array[Vector3] = []
			var a_in: Vector3 = game._inward(0)
			var side: = Vector3(a_in.z, 0.0, - a_in.x)
			var at: Vector3 = game._free_vehicle_spot(game._home(0) + a_in * 45.0 + side * 30.0, none)
			_car = game.spawn_rts_vehicle(0, at, Vehicle.Kind.BTR if Game.faction_of(0) == Faction.Kind.RED else Vehicle.Kind.STRYKER)
			var at2: Vector3 = game._free_vehicle_spot(at + side * 9.0, none)
			_tank = game.spawn_rts_vehicle(0, at2, Vehicle.Kind.TANK)
			if _car == null or _tank == null or _car.bay == null or _tank.bay == null:
				_said.append("no carrier and tank could be put down")
				_stage = 9
				return
			for v: Vehicle in [_car, _tank]:
				v.hp = 100000.0
				v.cancel_orders()



			var k: = 0
			for n in 2:
				var kinds: Array = []
				for i in (SEATS_INSIDE + ROOF) / 2:
					kinds.append(SoldierClass.Kind.RIFLEMAN)
				var sq: Squad = game._spawn_squad(0, game.squads.size(), game._free_spot(at + side * 4.0), kinds)
				if sq != null:
					for m in sq.alive():
						if m.body != null:
							_car.bay.embark(m.body, k >= SEATS_INSIDE, false)
							k += 1
			var dk: Array = []
			for i in mini(DECK, _tank.bay.top_capacity()):
				dk.append(SoldierClass.Kind.RIFLEMAN)
			var sq2: Squad = game._spawn_squad(0, game.squads.size(), game._free_spot(at2 + side * 4.0), dk)
			if sq2 != null:
				for m in sq2.alive():
					if m.body != null:
						_tank.bay.embark(m.body, true, false)
			_stage = 1
			_t = 0.0
		1:
			if _t < 3.0:
				return
			_h_in = _car.bay.inside.size()
			_h_top = _car.bay.on_top.size()
			_h_deck = _tank.bay.on_top.size()
			_h_from = _car.global_position
			var a_in2: Vector3 = game._inward(0)
			_car.order_to(_car.global_position + a_in2 * 70.0)
			_tank.order_to(_tank.global_position + a_in2 * 70.0)
			_stage = 2
			_t = 0.0
		2:
			if _car != null and is_instance_valid(_car):
				_h_moved = maxf(_h_moved, Vector2(_car.global_position.x - _h_from.x, _car.global_position.z - _h_from.z).length())
			if _t > 40.0:
				_stage = 3


func client_physics(_rt: int) -> void :
	if not test_on:
		return
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or int(v.team) != 0 or v.bay == null:
			continue
		var top: Array = []
		var hidden: = 0
		for s in game.soldiers:
			if not is_instance_valid(s) or s.dead or s.carrier != v:
				continue
			if s.on_hull and not s.bay_hidden and s.visible:
				top.append(s)
			elif s.bay_hidden:
				hidden += 1
		if top.is_empty() and hidden == 0:
			continue
		var vid: int = v.get_instance_id()
		if not _c_from.has(vid):
			_c_from[vid] = v.global_position
		var moved: = Vector2(v.global_position.x - (_c_from[vid] as Vector3).x, v.global_position.z - (_c_from[vid] as Vector3).z).length()
		_c_moved = maxf(_c_moved, moved)
		if v.is_tank():
			_c_deck = maxi(_c_deck, top.size())
		else:
			_c_roof = maxi(_c_roof, top.size())
			_c_hidden = maxi(_c_hidden, hidden)
		if absf(float(v._speed)) < 1.0:
			continue
		var inv: Transform3D = v.ride_xf().affine_inverse()
		var box: Vector3 = Vehicle.HULL[v.kind]
		for s in top:
			if float(s.ride_seat_blend) < 0.9:
				continue
			var at: Vector3 = inv * s.global_position
			var near: = INF
			for seat: Dictionary in v.bay.plan():
				var f: Vector3 = seat["at"]
				near = minf(near, Vector3(f.x * box.x - at.x, f.y * box.y - at.y, f.z * box.z - at.z).length())
			if near < INF:
				_c_off_sum += near
				_c_off_n += 1
				_c_off_most = maxf(_c_off_most, near)


func test_report(r: Dictionary) -> void :
	if not test_on:
		return
	r["ride"] = {"roof": _c_roof, "deck": _c_deck, "hidden": _c_hidden, "moved": _c_moved, "n": _c_off_n, 
		"mean": _c_off_sum / maxf(float(_c_off_n), 1.0), "most": _c_off_most}


func test_finish(last: Dictionary) -> int:
	if not test_on:
		return 0
	var fails: = 0
	for line in _said:
		fails += ng._test_check(false, "THE CARRIER'S ROOF: %s" % line)
	var deck_want: int = mini(DECK, _tank.bay.top_capacity()) if _tank != null and is_instance_valid(_tank) and _tank.bay != null else DECK
	fails += ng._test_check(_h_in >= SEATS_INSIDE - 1 and _h_top >= ROOF - 1 and _h_deck >= deck_want - 1 and _h_moved > 30.0, 
		"THE CARRIER'S ROOF: on the host the carrier holds %d inside and %d on its roof, the tank %d on its deck, and it drove %.0f m"
		%[_h_in, _h_top, _h_deck, _h_moved])
	var tr: Dictionary = last.get("ride", {})
	if tr.is_empty():
		return fails + ng._test_check(false, "THE CARRIER'S ROOF: the joiner's report holds nothing of it")
	fails += ng._test_check(int(tr.get("roof", 0)) >= _h_top - 1 and int(tr.get("deck", 0)) >= _h_deck - 1, 
		"THE CARRIER'S ROOF: the joiner sees the men on top (%d on the roof, %d on the deck; the host's %d and %d)" % [
		int(tr.get("roof", 0)), int(tr.get("deck", 0)), _h_top, _h_deck])
	fails += ng._test_check(int(tr.get("hidden", 0)) >= _h_in - 1, 
		"THE CARRIER'S ROOF: the men inside are inside on the joiner's screen too (%d hidden; the host's %d)" % [
		int(tr.get("hidden", 0)), _h_in])
	fails += ng._test_check(float(tr.get("moved", 0.0)) > 30.0 and int(tr.get("n", 0)) > 50
			and float(tr.get("mean", 99.0)) <= MEAN_OFF and float(tr.get("most", 99.0)) <= MOST_OFF, 
		"THE CARRIER'S ROOF: on the joiner's screen they sit on their seats as it drives (%.2f m off on average, %.2f at worst, over %d looks; the hulls drove %.0f m)"
		%[float(tr.get("mean", 99.0)), float(tr.get("most", 99.0)), int(tr.get("n", 0)), float(tr.get("moved", 0.0))])
	return fails
