class_name TunnelFog
extends RefCounted






























































const SIGHT_CELLS: = 9

static var enabled: = not UserArgs.args.has("--notunnelfog")

var game: Node = null
var net: TunnelNet = null



var known: = {}


var version: = 0
var revealed: = false
var _drawn: = -1
var _was_on: = false


var _hid: = {}


func setup(g: Node, n: TunnelNet) -> void :
	game = g
	net = n



func on() -> bool:
	if not enabled or revealed or game == null or not is_instance_valid(game):
		return false
	var f = game.get("fog")
	return f != null and is_instance_valid(f)



func team() -> int:
	return int(game.get("player_team")) if game != null and is_instance_valid(game) else 0



func knows(c: Vector2i, t: = -1) -> bool:
	if not on():
		return true
	if t < 0:
		t = team()
	if t == team() and known.has(c):
		return true
	return net != null and net.team_of(c) == t




func hatch_known(e: TunnelEntrance, t: = -1) -> bool:
	if e == null or not is_instance_valid(e):
		return false
	if not on():
		return true
	if t < 0:
		t = team()
	if e.team == t:
		return true
	if t == team() and known.has(e.cell):
		return true
	return ground_known(e.surface_point())




func ground_known(p: Vector3) -> bool:
	var sh = game.get("shroud") if game != null else null
	if sh == null or not is_instance_valid(sh):
		return true
	return sh.explored_at(p) >= FogOfWar.EXPLORED_SHOW



func learn(c: Vector2i) -> void :
	if known.has(c) or net == null or not net.has(c):
		return
	known[c] = true
	version += 1



func touch() -> void :
	_drawn = -1





func opened(c: Vector2i, by: int) -> void :
	if by == team() and not known.has(c):
		known[c] = true
		version += 1
	_drawn = -1





func tick() -> void :
	if not on():


		if _was_on:
			_was_on = false
			apply(true)
		return
	_was_on = true
	var t: = team()
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != t or s.dead or s.downed or not s.below:
			continue
		look_from(net.cell_of(s.global_position))
	for e: TunnelEntrance in net.entrances:
		if not is_instance_valid(e) or e.team == t or not e.built or known.has(e.cell):
			continue
		if ground_known(e.surface_point()):
			learn(e.cell)
	apply(false)
	_gate_stretchers(t, false)






func _gate_stretchers(t: int, all: bool) -> void :
	var list = game.get("stretchers")
	if not (list is Array):
		return
	for st in list:
		if st == null or not is_instance_valid(st) or st.get("team") == t:
			continue
		var id: int = st.get_instance_id()
		if all or not TunnelNet.under_deck(st.global_position):
			if _hid.has(id):
				st.visible = true
				_hid.erase(id)
			continue
		var show: bool = knows(net.cell_of(st.global_position), t)
		st.visible = show
		if show:
			_hid.erase(id)
		else:
			_hid[id] = true





func look_from(c: Vector2i) -> void :
	if net == null or not net.has(c):
		return
	learn(c)
	for d: Vector2i in TrenchNet.DIRS:
		var n: = c
		for i in SIGHT_CELLS:
			n += d
			if not net.has(n):
				break
			learn(n)




func apply(force: bool) -> void :
	if net == null or not is_instance_valid(net):
		return
	if not force and _drawn == version:
		return
	_drawn = version
	var t: = team()
	var all: = not on()
	for c: Vector2i in net._cell_mesh:
		var mi = net._cell_mesh[c]
		if is_instance_valid(mi):
			mi.visible = all or knows(c, t)
	for c: Vector2i in net._lamp_at:
		var holder = net._lamp_at[c]
		if is_instance_valid(holder):
			holder.visible = all or knows(c, t)
	for c: Vector2i in net._rubble:
		var pair = net._rubble[c]
		if pair is Array and not pair.is_empty() and is_instance_valid(pair[0]):
			pair[0].visible = all or knows(c, t)
	for c: Vector2i in net.fixtures:
		var f = net.fixtures[c]
		if f == null or not is_instance_valid(f) or f is TunnelTrap:
			continue
		if f.get("team") == t:
			continue
		f.visible = all or knows(c, t)
	for e: TunnelEntrance in net.entrances:
		if is_instance_valid(e):
			e.set_known(all or hatch_known(e, t))
	if all:
		_gate_stretchers(t, true)



func reveal_all() -> void :
	revealed = true
	apply(true)



func reset() -> void :
	known.clear()
	_hid.clear()
	revealed = false
	version += 1
	_drawn = -1




func known_of_theirs() -> int:
	var n: = 0
	var t: = team()
	for c: Vector2i in known:
		if net != null and net.team_of(c) != t:
			n += 1
	return n
