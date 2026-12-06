extends Node3D






















static var enabled: = not UserArgs.args.has("--nodumpedge")


const REACH: = 70.0

const IN_FROM_EDGE: = 8.0

const STACK: = 3

var game: Node = null
var team: = -1

var fob_id: = -1

var issued: = 0
var _stack: Array = []




func aim(g: Node, side: int, at: Vector3) -> bool:
	game = g
	team = side
	fob_id = -1
	if not enabled or g == null:
		return false
	var c = g.get("campaign")
	if c == null or int(c.get("live")) < 0 or c.get("war") == null or c.get("front") == null:
		return false
	var here: Vector2 = c.front.front_of(c.live, at)
	var half: float = CampaignBorder.map_half() - 24.0
	var best: Dictionary = {}
	var best_d: = INF
	for f in c.war.fobs:
		if int(f.side) != side or float(f.built) < 1.0:
			continue
		if int(f.kind) != CampaignLogistics.Kind.MAIN and float(f.stock) < _crate():
			continue

		var l: Vector3 = c.front.local_of(c.live, f.pos)
		if absf(l.x) <= half and absf(l.z) <= half:
			continue
		var d: = (f.pos as Vector2).distance_to(here)
		if d < best_d:
			best_d = d
			best = f
	if best.is_empty():
		return false
	fob_id = int(best.id)
	var to: Vector3 = c.front.local_of(c.live, best.pos)
	var p: = _point(g, at, to)
	if g.has_method(&"_deck_under"):
		p.y = float(g._deck_under(p + Vector3.UP))
	global_position = p
	_dress()
	return true




static func _point(g: Node, at: Vector3, to: Vector3) -> Vector3:
	var d: = Vector2(to.x - at.x, to.z - at.z)
	var p: = Vector2(at.x, at.z)
	var h: = CampaignFront.SECTOR * 0.5 - IN_FROM_EDGE
	if d.length() > 0.01:
		var dir: = d.normalized()
		var t: = REACH


		if absf(p.x) <= h and absf(p.y) <= h:
			if absf(dir.x) > 0.001:
				t = minf(t, ((h if dir.x > 0.0 else - h) - p.x) / dir.x)
			if absf(dir.y) > 0.001:
				t = minf(t, ((h if dir.y > 0.0 else - h) - p.y) / dir.y)
		p += dir * maxf(t, 0.0)
	p = Vector2(clampf(p.x, - h, h), clampf(p.y, - h, h))
	var out: = Vector3(p.x, 0.0, p.y)
	var m = g.get("map")
	if m != null:
		var fc: Vector2i = m.nearest_free(out)
		var w: Vector3 = m.fine_to_world(fc.x, fc.y)
		out = Vector3(w.x, 0.0, w.z)
	return out


func _crate() -> float:
	return 1.0 / maxf(Fob.ammo_max(), 0.001)


func _fob() -> Dictionary:
	if fob_id < 0 or game == null:
		return {}
	var c = game.get("campaign")
	if c == null or c.get("war") == null or c.war.logistics == null:
		return {}
	return c.war.logistics.fob(fob_id)




func issue_point(_from: Vector3) -> Vector3:
	return global_position


func can_issue() -> bool:
	var f: = _fob()
	if f.is_empty() or int(f.side) != team:
		return false
	return int(f.kind) == CampaignLogistics.Kind.MAIN or float(f.stock) >= _crate()


func issue() -> bool:
	if not can_issue():
		return false
	var f: = _fob()
	if int(f.kind) != CampaignLogistics.Kind.MAIN:
		f.stock = maxf(float(f.stock) - _crate(), 0.0)
	issued += 1
	return true



func _dress() -> void :
	if not _stack.is_empty() or DisplayServer.get_name() == "headless":
		return

	for i in STACK:
		var cr: = AmmoCrate.dress(team, Barrow.CRATE_SIZE)
		if cr == null:
			break
		var top: = i >= 2
		cr.position = Vector3(0.0 if top else -0.24 + 0.48 * float(i), 
			(Barrow.CRATE_SIZE.y + 0.02) if top else 0.0, 0.0)
		cr.rotation.y = 0.12 * float(i) - 0.1
		add_child(cr)
		_stack.append(cr)
