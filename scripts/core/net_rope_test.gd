class_name NetRopeTest
extends RefCounted

















static var on: = UserArgs.args.has("--nettest-roofdrop")


static var _t: = 0.0
static var _stage: = 0
static var _hind: Vehicle = null
static var _men: Array = []
static var _block = null
static var _given: = 0.0
static var ropes_host: = 0
static var on_roof: = 0
static var landed: = 0
static var _said: = PackedStringArray()

static var _ropes_seen: = 0



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 6.0:
				return
			_stage = 1
			_begin(game)
		1:
			if _hind == null or not is_instance_valid(_hind) or _hind.dead:
				_said.append("the Hind was lost before its men were down")
				_stage = 2
				return
			if _hind.bay.rope_active():
				ropes_host += 1
			landed = 0
			on_roof = 0
			for m in _men:
				if not is_instance_valid(m) or m.carrier != null:
					continue
				landed += 1
				if _block != null and _block.storey_of(m.global_position) == _block.storeys:
					on_roof += 1
			if (landed >= _men.size() and _t - _given > 40.0) or _t - _given > 110.0:
				print("[nettest] host: rope drop: %d of %d down, %d on the roof, the ropes out %d ticks" % [
					landed, _men.size(), on_roof, ropes_host])
				_stage = 2


static func _begin(game: Node) -> void :
	var here: Vector3 = game.arena.spawns[0] if not game.arena.spawns.is_empty() else Vector3.ZERO
	var best = null
	var best_d: = INF
	for b in game.arena.blocks:
		if not is_instance_valid(b) or b.building == null or b.building.fallen:
			continue
		var d: float = (b.building.centre as Vector3).distance_to(here)
		if d < best_d:
			best_d = d
			best = b
	_block = best
	var pad: = here
	if _block != null:
		var c: Vector3 = _block.building.centre
		var away: = Vector3(here.x - c.x, 0.0, here.z - c.z)
		away = away.normalized() if away.length_squared() > 1.0 else Vector3.RIGHT
		pad = c + away * 90.0
	var half: float = game.arena.half - 20.0
	pad.x = clampf(pad.x, - half, half)
	pad.z = clampf(pad.z, - half, half)
	if game.map != null and game.map.covers(pad):
		pad = game.map.nearest_free_vehicle(pad)
	_hind = game.spawn_helicopter(0, Vector3(pad.x, 0.0, pad.z), Vector3.INF, Vehicle.Kind.HIND)
	if _hind == null or _hind.bay == null:
		_said.append("no Hind")
		_stage = 2
		return



	var kinds: Array = []
	for i in 8:
		kinds.append(SoldierClass.Kind.RIFLEMAN)
	var sq = game._spawn_squad(0, game.squads.size(), _hind.bay.door_point(), kinds)
	if sq == null:
		_said.append("no section for the Hind")
		_stage = 2
		return
	for m in sq.alive():
		m.body.global_position = _hind.bay.door_point()
		if _hind.bay.embark(m.body):
			_men.append(m.body)
	var to: Vector3
	if _block != null:
		var L: PanelLayout = _block.layout
		to = L.to_world(L.length * 0.5, PanelLayout.DEPTH * 0.5, L.roof_y())
	else:
		var flat: = Vector3(pad.x, 0.0, pad.z)
		var inward: = - flat.normalized() if flat.length_squared() > 1.0 else Vector3.FORWARD
		to = pad + inward * 70.0
	var took: bool = _hind.deliver(to)
	_given = _t
	print("[nettest] host: rope drop: %s with %d aboard told to put them down on %s at (%.0f, %.0f): %s" % [
		_hind.name, _men.size(), "the roof of %s" % _block.summary() if _block != null else "open ground", 
		to.x, to.z, "taken" if took else "REFUSED"])
	if not took:
		_said.append("the drop order was refused")
		_stage = 2



static func client_tick(game: Node) -> void :
	for v in game.vehicles:
		if is_instance_valid(v) and v.net_puppet and v.heli != null and v.bay != null\
		and v.bay.rope_active():
			_ropes_seen += 1
			return




static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["rd_ropes"] = _ropes_seen
	var up: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != 0 or s.dead:
			continue
		var b = BlockRoute.block_over(game, s.global_position)
		if b != null and b.storey_of(s.global_position) == b.storeys:
			up += 1
	r["rd_up"] = up



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  rope drop: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	var seen: = int(last.get("rd_ropes", -1))
	var ok: = ropes_host > 0 and seen >= mini(30, ropes_host / 2)
	print("[nettest] %s  the ropes drawn on the joiner: %d ticks, out on the host %d" % [
		"PASS" if ok else "FAIL", seen, ropes_host])
	fails += 0 if ok else 1
	if _block != null:
		var up: = int(last.get("rd_up", -1))
		var ok2: = on_roof >= _men.size() - 1 and up >= on_roof - 1
		print("[nettest] %s  the men on the roof: %d of %d on the host, %d on the joiner's screen" % [
			"PASS" if ok2 else "FAIL", on_roof, _men.size(), up])
		fails += 0 if ok2 else 1
	else:
		var ok3: = landed >= _men.size() - 1
		print("[nettest] %s  the men down the ropes on open ground (no block on this map): %d of %d" % [
			"PASS" if ok3 else "FAIL", landed, _men.size()])
		fails += 0 if ok3 else 1
	return fails
