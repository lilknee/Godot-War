class_name TunnelExit
extends RefCounted













static var on: = not UserArgs.args.has("--oldexitinside")

static var staked_n: = 0



static func cell_under(g: Node, at: Vector3, team: int) -> Vector2i:
	if not on or g == null or g.get("tunnels") == null or g.tunnels == null or g.get("trench") == null:
		return TrenchNet.NONE
	var tn: TunnelNet = g.tunnels
	var c: Vector2i = tn.cell_of(at)
	if c == TrenchNet.NONE:
		return TrenchNet.NONE
	if tn.cells.has(c) and int(tn.cells[c].get("team", -1)) == team:
		return c
	if staked_ours(g, c, team):
		return c
	return TrenchNet.NONE



static func staked_ours(g: Node, c: Vector2i, team: int) -> bool:
	if g == null or g.get("tunnels") == null or g.tunnels == null or g.get("trench") == null or g.trench == null:
		return false
	var k: = TunnelNet.key_of(c)
	if not g.trench.works.has(k):
		return false
	var w: Dictionary = g.trench.works[k]
	var meta: Dictionary = w.get("meta", {})
	return bool(meta.get("tunnel", false)) and int(w.get("team", meta.get("team", -1))) == team






const SNAP: = 2


static func site(g: Node, at: Vector3, team: int) -> Vector2i:
	if cell_under(g, at, team) == TrenchNet.NONE:
		return TrenchNet.NONE
	var tn: TunnelNet = g.tunnels
	var c0: Vector2i = tn.cell_of(at)
	var best: = TrenchNet.NONE
	var best_d: = INF
	for dz in range( - SNAP, SNAP + 1):
		for dx in range( - SNAP, SNAP + 1):
			var c: = c0 + Vector2i(dx, dz)
			if not ((tn.cells.has(c) and int(tn.cells[c].get("team", -1)) == team) or staked_ours(g, c, team)):
				continue
			if _taken(tn, c) or TunnelEntrance.exit_error(g, c, team) != "":
				continue
			var w: = tn.centre_of(c)
			var d: = Vector2(w.x - at.x, w.z - at.z).length()
			if d < best_d:
				best_d = d
				best = c
	return best


static func _taken(tn: TunnelNet, c: Vector2i) -> bool:
	for e: TunnelEntrance in tn.entrances:
		if is_instance_valid(e) and e.cell == c:
			return true
	return false



static func error(g: Node, at: Vector3, team: int) -> String:
	var c: = cell_under(g, at, team)
	if c == TrenchNet.NONE:
		return "NOT A TUNNEL"
	if site(g, at, team) != TrenchNet.NONE:
		return ""
	if _taken(g.tunnels, c):
		return "A HATCH IS THERE"
	var why: = TunnelEntrance.exit_error(g, c, team)
	return why if why != "" else "NO ROOM"



static func place(g: Node, at: Vector3, team: int) -> TunnelEntrance:
	var c: = site(g, at, team)
	if c == TrenchNet.NONE:
		return null
	var e: TunnelEntrance = g.tunnels.build_exit(c, team)
	if e != null:
		staked_n += 1
	return e



static func waits(g: Node, k: Vector2i) -> bool:
	if not on or g == null or g.get("tunnels") == null or g.tunnels == null:
		return false
	return k.x < TunnelNet.KEY_X and g.tunnels.dig_from_below(k) and not g.tunnels.cells.has(k)
