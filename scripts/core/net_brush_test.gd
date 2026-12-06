class_name NetBrushTest
extends RefCounted










static var on: = UserArgs.args.has("--nettest-brush")
static var _step: = 0
static var _made: Array = []
static var _seen: = {}
static var _ring_seen: = false
static var _said: Array[String] = []



static func digest(game: Node) -> String:
	var tr = game.get("trench")
	if tr == null:
		return ""
	var ids: Array = tr.strokes.keys()
	ids.sort()
	var parts: = PackedStringArray()
	for id: int in ids:
		var s = tr.strokes[id]
		var sum: = Vector2.ZERO
		for p: Vector2 in s.line:
			sum += p
		parts.append("%d:%d:%d:%d:%d,%d" % [id, s.kind, s.team, s.line.size(), roundi(sum.x), roundi(sum.y)])
	return str(hash(",".join(parts))) + "/%d" % ids.size()


static func _hand_strokes(game: Node, team: int) -> Array:
	var tr = game.trench
	var out: Array = []
	for id: int in tr.strokes:
		var s = tr.strokes[id]
		if int(s.team) != team:
			continue
		for k in s.spans.size():
			var w = tr.works.get(TrenchNet.section_key(id, k))
			if w != null and (w.meta as Dictionary).has("hand"):
				out.append(id)
				break
	return out



static func _spot(game: Node, team: int, half_len: float, row: int) -> Vector2:
	var sp: Vector3 = game.arena.spawns[team % game.arena.spawns.size()]
	var front: = TrenchBrush.enemy_front(game.arena, team)
	var side: = Vector2( - front.y, front.x)
	var tr = game.trench
	var scale: = clampf(float(game.arena.half) / 120.0, 0.25, 1.0)
	for dist: float in [24.0, 34.0, 44.0, 54.0, 64.0, 74.0, 84.0]:
		for lat: float in [0.0, -24.0, 24.0, -48.0, 48.0, -72.0, 72.0]:
			var o: = Vector2(sp.x, sp.z) + (front * (dist + float(row) * 14.0) + side * lat) * scale
			var ok: = true
			var d: = - half_len
			while d <= half_len and ok:
				var p: = o + side * d
				ok = not tr.blocked_at(Vector3(p.x, 0.0, p.y), 4.0) and tr.runs.sdf(p.x, p.y) >= TrenchRuns.BAND - 0.01
				d += 3.0
			if ok:
				return o
	return Vector2.INF


static func _raw(a: Vector2, b: Vector2) -> PackedVector2Array:
	var raw: = PackedVector2Array()
	var n: = maxi(int(a.distance_to(b) / 0.5), 1)
	for i in n + 1:
		raw.append(a.lerp(b, float(i) / float(n)))
	return raw




static func _let_go(cl, style: int, raw: PackedVector2Array) -> void :
	cl.build_mode = true
	cl.tool = CommandLayer.Tool.TRENCH
	cl._erasing = false
	cl._dragging = true
	cl._brush_kind = FrontWorks.Kind.FIRE
	cl._brush_style = style
	cl._brush_flip = false
	cl._brush_raw = raw
	cl._commit()
	cl.build_mode = false
	cl._dragging = false



static func client_tick(game: Node, since_ms: int) -> void :
	if not on:
		return
	var cl = game.command
	if cl == null or cl.spectating or game.get("trench") == null or game.trench.runs == null:
		return
	var team: = int(cl.team)
	var front: = TrenchBrush.enemy_front(game.arena, team)
	var side: = Vector2( - front.y, front.x)
	var tr = game.trench
	match _step:
		0:
			if since_ms < 24000:
				return
			_step = 1
			var o: = _spot(game, team, 20.0, 0)
			if o == Vector2.INF:
				print("[nettest] joiner: no ground for the brush's lines")
				_step = 99
				return
			_let_go(cl, CommandLayer.BRUSH_STYLE_ORDER[1], _raw(o - side * 18.0, o + side * 18.0))
			_made.append(o)
			print("[nettest] joiner: SAWTOOTH let go at (%.0f, %.0f)" % [o.x, o.y])
		1:
			if since_ms < 27000:
				return
			_step = 2
			var o: Vector2 = _spot(game, team, 12.0, 2)
			if o == Vector2.INF:
				o = (_made[0] as Vector2) + front * 22.0
			_let_go(cl, CommandLayer.BRUSH_RING, _raw(o, o + side * 8.0))
			_made.append(o)
			print("[nettest] joiner: RING let go at (%.0f, %.0f)" % [o.x, o.y])
		2:
			if since_ms < 30000:
				return
			_step = 3
			var o: Vector2 = _spot(game, team, 12.0, 4)
			if o == Vector2.INF:
				o = (_made[0] as Vector2) - front * 16.0
			_let_go(cl, CommandLayer.BRUSH_STRAIGHT, _raw(o - side * 10.0, o + side * 10.0))
			print("[nettest] joiner: STRAIGHT let go at (%.0f, %.0f)" % [o.x, o.y])
		3:
			if since_ms < 34000:
				return
			_step = 4
			print("[nettest] joiner: UNDO, the last line %s" % ("sent" if cl.undo_stroke() else "NOT SENT"))
		4:
			if since_ms < 38000:
				return
			_step = 5

			var o: Vector2 = _made[0]
			var key: = TrenchNet.NONE
			var best: = INF
			for id: int in tr.strokes:
				var s = tr.strokes[id]
				if int(s.team) != team or s.spans.is_empty():
					continue
				var d: = (s.mid(0) as Vector2).distance_to(o)
				if d < best and tr.works.has(TrenchNet.section_key(id, 0)):
					best = d
					key = TrenchNet.section_key(id, 0)
			print("[nettest] joiner: CANCEL on the sawtooth's marker %s" % ("sent" if key != TrenchNet.NONE and cl.cancel_stake(key) >= 0 else "NOT SENT"))
		5:
			if since_ms < 42000:
				return
			_step = 6
			var c: Vector2 = _made[1]
			cl.erase_stakes(_raw(c - side * 12.0, c + side * 12.0))
			print("[nettest] joiner: a right-drag across the ring sent")



static func host_tick(game: Node, _delta: float) -> void :
	if not on or game.get("trench") == null or game.command == null:
		return
	for team in 2:
		for id: int in _hand_strokes(game, team):
			if _seen.has(id):
				continue
			var s = game.trench.strokes[id]
			_seen[id] = team
			var ring: bool = (s.line[0] as Vector2).distance_to(s.line[s.line.size() - 1]) < 0.5
			_ring_seen = _ring_seen or ring
			_said.append("%s of %.0f m for side %d" % ["a ring" if ring else "a line", TrenchBrush.length_of(s.line), team])
			print("[nettest] host: the joiner's hand staked %s" % _said[_said.size() - 1])



static func report(game: Node, r: Dictionary) -> void :
	if on and Net.is_client():
		r["brush_sum"] = digest(game)



static func finish(game: Node, last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	var ok_a: = _seen.size() >= 3 and _ring_seen
	print("[nettest] %s  brush: the joiner's strokes staked here, in its presets (%d: %s)" % ["PASS" if ok_a else "FAIL", _seen.size(), str(_said)])
	fails += 0 if ok_a else 1



	var left: = 0
	var ring_whole: = false
	for team in 2:
		for id: int in _hand_strokes(game, team):
			var s = game.trench.strokes[id]
			left += 1
			if (s.line[0] as Vector2).distance_to(s.line[s.line.size() - 1]) < 0.5:
				var n: = 0
				for k in s.spans.size():
					if game.trench.works.has(TrenchNet.section_key(id, k)):
						n += 1
				ring_whole = ring_whole or n == s.spans.size()
	var ok_b: = left <= _seen.size() - 2 and not ring_whole
	print("[nettest] %s  brush: UNDO, CANCEL and the right-drag each took theirs back (%d of %d lines left, the ring %s)" % ["PASS" if ok_b else "FAIL", left, _seen.size(), "whole" if ring_whole else "cut"])
	fails += 0 if ok_b else 1
	var h: = digest(game)
	var j: = str(last.get("brush_sum", ""))
	var ok_c: = h != "" and h == j
	print("[nettest] %s  brush: every stroke the same on both machines (host %s, joiner %s)" % ["PASS" if ok_c else "FAIL", h, j])
	fails += 0 if ok_c else 1
	return fails
