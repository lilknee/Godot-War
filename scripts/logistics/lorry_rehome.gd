class_name LorryRehome
extends RefCounted














static var on: bool = not UserArgs.args.has("--oldlostlorries")



static func hand_on(net: SupplyNet, f: Fob, runs: Array, team: int, force: int) -> void :
	if not on or Net.puppet():
		return
	for run: Dictionary in runs:
		if int(run.get("state", -1)) == SupplyNet.Run.LOST:
			continue
		var truck = run.get("truck")
		var alive: bool = truck != null and is_instance_valid(truck) and not (truck as Vehicle).dead
		var to: = _base_with_room(net, f, team, force)
		if to != null:
			_take_on(net, to, team, truck if alive else null, f, int(run.state))
			continue
		if alive:
			_head_home(net, truck as Vehicle, f, int(run.state))
			net._going_home.append(truck)



static func _base_with_room(net: SupplyNet, f: Fob, team: int, force: int) -> Fob:
	var best: Fob = null
	var best_d: = INF
	var room: = SupplyNet.extra_lorries()
	for o in net.fobs:
		if not is_instance_valid(o) or o == f or o.team != team or not o.built or o.hp <= 0.0:
			continue
		if force >= 0 and not net._side_owns(team) and o.force >= 0 and o.force != force:
			continue
		if not net._runs.has(o.get_instance_id()) or not net.is_live(o) or net.fob_trucks(o) >= room:
			continue
		var d: float = o.global_position.distance_squared_to(f.global_position)
		if d < best_d:
			best_d = d
			best = o
	return best


static func _take_on(net: SupplyNet, to: Fob, team: int, truck, f: Fob, state: int) -> void :
	var id: = to.get_instance_id()
	net._fob_trucks[id] = net.fob_trucks(to) + 1
	if team >= 0 and team < net.extra_trucks.size():
		net.extra_trucks[team] += 1
	var runs: Array = net._runs[id]
	var fresh: Dictionary = net._new_run(runs.size())
	if truck != null:
		_head_home(net, truck as Vehicle, f, state)
		fresh.truck = truck
		fresh.state = SupplyNet.Run.RETURNING
		fresh.t = RtsSettings.i().delivery_interval
	runs.append(fresh)
	moved += 1
	if PlayLog.on:
		PlayLog.note("LORRY", "%s supply lorry goes on to the base at %s" % [PlayLog.side(team), PlayLog.at(to)])



static func _head_home(net: SupplyNet, v: Vehicle, f: Fob, state: int) -> void :
	if state == SupplyNet.Run.RETURNING:
		return
	v.follow_path(net._way_back(v, f, true), true)



static var moved: = 0



static func tick(net: SupplyNet) -> void :
	for i in range(net._going_home.size() - 1, -1, -1):
		var v = net._going_home[i]
		if v == null or not is_instance_valid(v):
			net._going_home.remove_at(i)
		elif (v as Vehicle).dead:
			net._retire_wreck(v)
			net._going_home.remove_at(i)
		elif (v as Vehicle).team >= 0 and (v as Vehicle).team < net.gates.size()\
		and (v as Vehicle).global_position.distance_to(net.gates[(v as Vehicle).team]) < SupplyNet.ARRIVE * 1.6:
			net._despawn(v)
			net._going_home.remove_at(i)
