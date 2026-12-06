class_name DefenceBrush
extends RefCounted














enum Phase{AIM, DRAW}
var phase: = Phase.AIM
var last_face: = Vector2.ZERO
var plan: = {}
var cost: = 0
var _aim_from: = Vector3.INF
var _pieces: Array = []
var _t: = 0.0



func tick(cl, delta: float) -> void :
	_t -= delta
	if not cl._dragging:
		_aim_from = Vector3.INF
		if _t <= 0.0:
			_t = cl.BRUSH_REMAKE
			cl._refresh_ghost()
		return
	var g: Vector3 = cl._ground_under_mouse()
	if cl._erasing:
		if g != Vector3.INF:
			var p: = Vector2(g.x, g.z)
			var path: PackedVector2Array = cl._erase_path
			if path.is_empty() or path[path.size() - 1].distance_to(p) >= cl.BRUSH_STEP:
				path.append(p)
				cl._erase_path = path
		if _t <= 0.0:
			_t = cl.BRUSH_REMAKE
			cl._refresh_ghost()
		return
	if phase == Phase.AIM:
		if _aim_from == Vector3.INF:
			_aim_from = g
			cl._defence_face = Vector2.ZERO
		elif g != Vector3.INF:
			var d: = Vector2(g.x - _aim_from.x, g.z - _aim_from.z)
			if d.length() >= DefenceLine.AIM_MIN:
				cl._defence_face = d.normalized()
		if _t <= 0.0:
			_t = cl.BRUSH_REMAKE
			cl._refresh_ghost()
		return
	if g != Vector3.INF:
		var p: = Vector2(g.x, g.z)
		var raw: PackedVector2Array = cl._defence_raw
		if raw.is_empty() or raw[raw.size() - 1].distance_to(p) >= cl.BRUSH_STEP:
			raw.append(p)
			cl._defence_raw = raw
	if _t <= 0.0:
		_t = cl.BRUSH_REMAKE
		_remake(cl)
		cl._refresh_ghost()


func _remake(cl) -> void :
	var raw: PackedVector2Array = cl._defence_raw

	cl._defence_kit = DefenceLine.KIT_ALL

	plan = ColdCode.alone(&"defence line", DefenceLine.plan.bind(raw, cl._defence_face, _key(cl, raw), 
		int(cl._defence_kit))) if raw.size() >= 2 else {}
	_pieces = DefenceLine.fire_pieces(plan, cl.trench) if not plan.is_empty() else []
	cost = DefenceLine.price(plan)



static func _key(cl, raw: PackedVector2Array) -> String:
	return "%d:%.0f,%.0f" % [int(cl.team), raw[0].x, raw[0].y] if not raw.is_empty() else "%d" % int(cl.team)





func aim_release(cl) -> bool:
	if cl.get("net_mouse") != null:
		return not cl._erasing and (cl._defence_raw as PackedVector2Array).size() < 2
	if cl._erasing or (cl._defence_raw as PackedVector2Array).size() >= 2:
		return false
	if phase != Phase.AIM:
		return false
	_aim_from = Vector3.INF
	if (cl._defence_face as Vector2) == Vector2.ZERO and last_face != Vector2.ZERO:
		cl._defence_face = last_face
	if (cl._defence_face as Vector2) != Vector2.ZERO:
		phase = Phase.DRAW
	cl._refresh_ghost()
	return true





func commit(cl) -> void :
	if cl._erasing:
		cl._brush_erase(cl._erase_path)
		cl._erase_path = PackedVector2Array()
		cl._refresh_ghost()
		return
	var raw: PackedVector2Array = cl._defence_raw
	var face: Vector2 = cl._defence_face
	var p: Dictionary = ColdCode.alone(&"defence line", DefenceLine.plan.bind(raw, face, _key(cl, raw), 
		int(cl._defence_kit))) if raw.size() >= 2 and face != Vector2.ZERO else {}
	var pieces: = DefenceLine.fire_pieces(p, cl.trench) if not p.is_empty() else []
	var price: = DefenceLine.price(p)
	if not p.is_empty() and not pieces.is_empty() and cl.budget() >= price and cl.charge(price):
		var t: = int(cl.team)
		cl.defence_works().add(p, t, refunder(cl, t))
		if PlayLog.on:
			var s: PackedVector2Array = p.stroke
			PlayLog.note("BUILD", "a defence line drawn, %.0f m from %.0f,%.0f, for %d" % [
				TrenchBrush.length_of(s), s[0].x, s[0].y, price])
	if cl.get("net_mouse") == null:
		drawn(cl)





static func refunder(cl, team: int) -> Callable:
	var g = cl.game



	var who: = -1
	if g != null and is_instance_valid(g) and g.get("supply") != null:
		who = SupplyNet.ordering_force if SupplyNet.ordering_force >= 0 else int(cl.force)
	return func(n: int) -> void :
		if g != null and is_instance_valid(g) and g.get("supply") != null:
			g.supply.credit(team, float(n), who)
		elif is_instance_valid(cl):
			cl.sandbags += n



func drawn(cl) -> void :
	if (cl._defence_face as Vector2) != Vector2.ZERO:
		last_face = cl._defence_face
	cl._defence_raw = PackedVector2Array()
	cl._defence_face = Vector2.ZERO
	plan = {}
	_pieces = []
	cost = 0
	phase = Phase.AIM
	cl._refresh_ghost()



func abort(cl) -> void :
	_aim_from = Vector3.INF
	cl._defence_raw = PackedVector2Array()
	plan = {}
	_pieces = []
	if phase == Phase.AIM:
		cl._defence_face = Vector2.ZERO



func status(cl) -> String:
	if phase == Phase.AIM:
		return "DEFENCE LINE · HOLD AND DRAG TO FACE IT" if last_face == Vector2.ZERO\
		else "DEFENCE LINE · DRAG TO FACE IT, OR CLICK TO KEEP THE LAST"
	var s: = "DEFENCE LINE · DRAW IT"
	if cl._dragging and cost > 0:
		s += " · %d" % cost
	return s



func ghost(cl, v: PackedVector3Array, n: PackedVector3Array, col: PackedColorArray) -> void :
	var tn: TrenchNet = cl.trench
	var soft: Color = cl.GRID_COL
	soft.a *= 0.8
	if cl._dragging and cl._erasing:
		for p in (cl._erase_path as PackedVector2Array):
			tn._push_box(v, n, col, Vector3(p.x, 0.12, p.y), Vector3(0.7, 0.04, 0.7), cl.GRID_BAD)
		return
	var face: Vector2 = cl._defence_face
	if phase == Phase.AIM:
		var at: Vector3 = _aim_from if _aim_from != Vector3.INF else cl._ground_under_mouse()
		if at == Vector3.INF:
			return
		var o: = Vector2(at.x, at.z)
		if face == Vector2.ZERO:
			face = last_face
		if face == Vector2.ZERO:
			tn._push_box(v, n, col, Vector3(o.x, 0.12, o.y), Vector3(0.6, 0.04, 0.6), soft)
			return

		for i in 6:
			var q: = o + face * (1.5 + float(i) * 1.6)
			tn._push_box(v, n, col, Vector3(q.x, 0.12, q.y), Vector3(0.45, 0.04, 0.45), soft)
		var tip: = o + face * 11.5
		var side: = Vector2( - face.y, face.x)
		cl._ghost_seg(v, n, col, tip, tip - face * 2.2 + side * 2.0, 0.35, soft)
		cl._ghost_seg(v, n, col, tip, tip - face * 2.2 - side * 2.0, 0.35, soft)
		return
	if plan.is_empty():
		var g: Vector3 = cl._ground_under_mouse()
		if g != Vector3.INF:
			tn._push_box(v, n, col, Vector3(g.x, 0.12, g.z), Vector3(1.0, 0.04, 1.0), soft)
		return
	var ok: bool = cl.budget() >= cost
	var good: Color = cl.GRID_COL if ok else cl.GRID_BAD


	var fire: PackedVector2Array = plan.fire
	var w: = TrenchBrush.width_of(FrontWorks.Kind.FIRE)
	if TrenchFit.old:
		for i in fire.size() - 1:
			cl._ghost_seg(v, n, col, fire[i], fire[i + 1], w * 0.6, cl.GRID_BAD)
	else:
		var fd: = TrenchBrush.dense(fire)
		for i in range(0, fd.size() - 1, 4):
			cl._ghost_seg(v, n, col, fd[i], fd[mini(i + 2, fd.size() - 1)], 0.26, cl.GHOST_GAP)
	for piece: PackedVector2Array in _pieces:
		for i in piece.size() - 1:
			cl._ghost_seg(v, n, col, piece[i], piece[i + 1], w, good)
	var faint: = good
	faint.a *= 0.55
	for piece: PackedVector2Array in plan.wire:
		for i in piece.size() - 1:
			cl._ghost_seg(v, n, col, piece[i], piece[i + 1], 0.5, faint)
	for piece: PackedVector2Array in plan.traps:
		var arc: = TrenchBrush.arc_of(piece)
		var d: = 0.0
		while d <= arc[arc.size() - 1]:
			var q: = TrenchBrush.point_at(piece, arc, d, 0.0)
			tn._push_box(v, n, col, Vector3(q.x, 0.14, q.y), Vector3(0.9, 0.05, 0.9), faint)
			d += TrapLine.PITCH
	for q in (plan.mines as PackedVector2Array):
		tn._push_box(v, n, col, Vector3(q.x, 0.12, q.y), Vector3(0.5, 0.04, 0.5), faint)
	for q in (plan.guns as PackedVector2Array):
		tn._push_box(v, n, col, Vector3(q.x, 0.18, q.y), Vector3(1.4, 0.06, 1.4), good)
	for q in (plan.bunkers as PackedVector2Array):
		tn._push_box(v, n, col, Vector3(q.x, 0.18, q.y), Vector3(3.0, 0.06, 2.0), good)
	for pit: Array in plan.pits:
		var q: Vector2 = pit[0]
		tn._push_box(v, n, col, Vector3(q.x, 0.12, q.y), Vector3(3.6, 0.04, 6.0), faint, 
			Basis(Vector3.UP, float(pit[1])))





static func stage(game, cmd, dist: float) -> bool:
	if game == null or cmd == null or game.get("trench") == null or game.trench == null\
	or game.trench.runs == null or game.arena == null or game.arena.spawns.is_empty():
		return false
	var team: = int(cmd.team)
	var sp: Vector3 = game.arena.spawns[clampi(team, 0, game.arena.spawns.size() - 1)]
	var front: = TrenchBrush.enemy_front(game.arena, team)
	var side: = Vector2( - front.y, front.x)
	var o: = Vector2(sp.x, sp.z) + front * dist
	var raw: = PackedVector2Array()
	for i in 61:
		raw.append(o + side * (float(i) * 0.5 - 15.0))
	cmd.build_mode = true
	cmd.tool = CommandLayer.Tool.DEFENCES
	cmd._erasing = false
	cmd._dragging = true
	cmd._defence_face = front
	cmd._defence.phase = Phase.DRAW
	cmd._defence_raw = raw
	cmd._defence_kit = DefenceLine.Kit.WIRE
	cmd._commit()
	cmd.build_mode = false
	return true
