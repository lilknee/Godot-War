class_name FieldLines
extends RefCounted






























enum Bad{OK, EDGE, BUILT, CHANNEL, CROWD, SELF, NOT_DUG}


const MIN_LEN: = 1.2

const SNAP: = 2.5

const RUN_MIN: = 1.8

const EDGE: = 6.0


static var _old: = -1


static func old() -> bool:
	if _old < 0:
		_old = 1 if UserArgs.args.has("--oldlinetools") else 0
	return _old == 1


static var _owh: = -1

static func old_wire_hazard() -> bool:
	if _owh < 0:
		_owh = 1 if UserArgs.args.has("--oldwirehazard") else 0
	return _owh == 1







static func wire_hazard_owner() -> int:
	return 0 if old_wire_hazard() else -1









static func check_ground(dense: PackedVector2Array, hw: float, trench, job: String, 
		crowd: float, skip_a: = 0.0, skip_b: = 0.0) -> PackedByteArray:
	var n: = dense.size()
	var out: = PackedByteArray()
	out.resize(n)
	if n == 0 or trench == null:
		return out
	var half: float = trench.half
	var runs = trench.runs
	var arc: = TrenchBrush.arc_of(dense)
	var total: = arc[n - 1]
	for i in n:
		var p: = dense[i]
		var bad: = Bad.OK
		if absf(p.x) > half - EDGE or absf(p.y) > half - EDGE:
			bad = Bad.EDGE
		elif trench.blocked_at(Vector3(p.x, 0.0, p.y), hw + 0.15):
			bad = Bad.BUILT
		elif _in_channel(trench, runs, p, hw):
			bad = Bad.CHANNEL
		elif crowd > 0.0 and arc[i] >= skip_a and total - arc[i] >= skip_b\
		and trench.line_crowds(p, crowd, job):
			bad = Bad.CROWD
		out[i] = bad
	return out






static func _in_channel(trench, runs, p: Vector2, hw: float) -> bool:
	if runs != null and runs.sdf(p.x, p.y) < hw + TrenchNet.RUNS_SURFACE_CLEAR:
		return true
	var c: Vector2i = trench.cell_of(Vector3(p.x, 0.0, p.y))
	if trench.cells.has(c):
		return true
	if trench.works.has(c) and String(trench.job_at(c)) == ""\
	and (trench.works[c].get("meta", {}) as Dictionary).is_empty():
		return true
	return trench.section_near(Vector3(p.x, 0.0, p.y), hw + 1.2) != TrenchNet.NONE




static func check_self(dense: PackedVector2Array, reach: float, out: PackedByteArray) -> void :
	var n: = dense.size()
	if n < 3:
		return
	var arc: = TrenchBrush.arc_of(dense)
	var skip: = reach * 2.0 + 1.5
	var grid: = {}
	for i in n:
		var k: = Vector2i(floori(dense[i].x / 4.0), floori(dense[i].y / 4.0))
		if not grid.has(k):
			grid[k] = []
		(grid[k] as Array).append(i)
	for i in n:
		if out[i] != Bad.OK:
			continue
		var k: = Vector2i(floori(dense[i].x / 4.0), floori(dense[i].y / 4.0))
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				for j: int in grid.get(Vector2i(k.x + dx, k.y + dz), []):
					if absf(arc[i] - arc[j]) < skip:
						continue
					if dense[i].distance_to(dense[j]) < reach:
						out[i] = Bad.SELF






static func snap_end(trench, end: Vector2, job: String, team: int) -> Vector2:
	if trench == null:
		return Vector2.INF
	var best: = Vector2.INF
	var best_d: = SNAP
	for id: int in trench.lines:
		var L = trench.lines[id]
		if L.job != job or L.team != team or L.line.size() < 2:
			continue
		for q: Vector2 in [L.line[0], L.line[L.line.size() - 1]]:
			var d: = q.distance_to(end)
			if d < best_d:
				best_d = d
				best = q
	return best






static func lay_stroke(raw: PackedVector2Array, trench, job: String, team: int, 
		front: Vector2, click_len: float) -> Dictionary:
	var out: = {"line": PackedVector2Array(), "dense": PackedVector2Array(), 
		"snap_a": Vector2.INF, "snap_b": Vector2.INF, "click": false}
	if raw.is_empty():
		return out
	var line: = TrenchBrush.smooth(raw) if raw.size() >= 2 else PackedVector2Array([raw[0]])
	if line.size() < 2 or TrenchBrush.length_of(line) < MIN_LEN:
		var c: = raw[raw.size() - 1] if raw.size() > 0 else Vector2.ZERO
		if raw.size() >= 2:
			c = (raw[0] + raw[raw.size() - 1]) * 0.5
		var f: = front.normalized() if front.length_squared() > 1e-06 else Vector2(0.0, 1.0)
		var al: = Vector2( - f.y, f.x)
		line = PackedVector2Array([c - al * click_len * 0.5, c + al * click_len * 0.5])
		out.click = true
	else:
		var sa: = snap_end(trench, line[0], job, team)
		if sa != Vector2.INF:
			line[0] = sa
			out.snap_a = sa
		var sb: = snap_end(trench, line[line.size() - 1], job, team)
		if sb != Vector2.INF and sb != sa:
			line[line.size() - 1] = sb
			out.snap_b = sb
		line = TrenchBrush.resample(line, TrenchBrush.STEP)
	out.line = line
	out.dense = TrenchBrush.dense(line)
	return out






static func stage_line(game, cmd, tool: int, dist: float) -> bool:
	if game == null or cmd == null or game.trench == null or game.arena == null\
	or game.arena.spawns.is_empty():
		return false
	var tr = game.trench
	var team: int = cmd.team
	var job: = String(CommandLayer.TOOL_JOB.get(tool, ""))
	var h = tr.line_handler(job)
	if h == null:
		return false
	var sp: Vector3 = game.arena.spawns[clampi(team, 0, game.arena.spawns.size() - 1)]
	var front: = TrenchBrush.enemy_front(game.arena, team)
	var side: = Vector2( - front.y, front.x)
	for d: float in [dist, dist + 8.0, dist + 16.0, dist + 26.0]:
		for lat: float in [0.0, -14.0, 14.0, -28.0, 28.0, -42.0, 42.0]:
			var o: = Vector2(sp.x, sp.z) + front * d + side * lat
			var raw: = PackedVector2Array()
			for i in 17:
				raw.append(o + side * (float(i) - 8.0))
			var opts: = {"front": front, "rows": 1}
			var lay: Dictionary = h.layout(raw, team, opts)
			var dense: PackedVector2Array = lay.get("dense", PackedVector2Array())
			if dense.size() < 2 or not TrenchBrush.all_ok(h.check(dense, team, lay)):
				continue
			if h.has_method("preview"):
				var all_ok: = true
				for it in (h.preview(lay.line, team, opts) as Dictionary).items:
					all_ok = all_ok and bool(it.get("ok", true))
				if not all_ok:
					continue
			cmd.build_mode = true
			cmd.tool = tool
			cmd._line_rows = 1
			cmd._erasing = false
			cmd._dragging = true
			cmd._brush_raw = raw
			cmd._commit()
			cmd.build_mode = false
			return true
	return false
