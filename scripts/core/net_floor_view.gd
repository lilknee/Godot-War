class_name NetFloorView
extends NetPart

































static var stage: = UserArgs.args.has("--nettest-floorview")

const FLOOR_OUTLINE: = preload("res://scripts/ui/floor_outline.gd")

const WALL_CUT: = preload("res://scripts/world/wall_cut.gd")
const ROOM_LIGHTS: = preload("res://scripts/fx/room_lights.gd")


var _staged: = false
var _why: = ""

var _held: Array = []

var _phase: = 0
var _read: = {}
var _after: = -1




func _pick() -> Dictionary:
	if game == null or game.arena == null:
		return {}
	var blocks = game.arena.get("blocks")
	if blocks != null:
		for blk in blocks:
			if is_instance_valid(blk) and blk.building != null and not blk.building.fallen and int(blk.storeys) >= 2:
				return {"blk": blk, "storeys": int(blk.storeys), "at": blk.building.centre}
	for b in game.arena.buildings:
		if b.has_upper and b.block == null and not b.fallen and b.roof != null and is_instance_valid(b.roof)\
		and (b.stair_head as Vector3) != Vector3.ZERO:
			return {"house": b, "storeys": 2, "at": b.centre}
	return {}



static func _looked(p: Dictionary) -> int:
	return 0 if p.has("house") else mini(1, int(p.storeys) - 1)


func _storey(p: Dictionary, q: Vector3) -> int:
	if p.has("blk"):
		return int(p.blk.layout.storey_of_y(q.y))
	return 0 if q.y < float(p.house.upper_y) - 0.9 else 1


func _inside(p: Dictionary, q: Vector3) -> bool:
	if p.has("blk"):
		return (p.blk.layout.rect as Rect2).grow(-0.1).has_point(Vector2(q.x, q.z))
	return p.house.contains(q, -0.2)



func _spot(p: Dictionary, k: int, i: int) -> Vector3:
	if p.has("blk"):
		var L = p.blk.layout
		return L.hall_point(i % int(L.sections.size()), k) + Vector3(0.7 * float(i % 3) - 0.7, 0.05, 0.0)
	var h = p.house
	if k >= 1:
		return (h.stair_head as Vector3) + Vector3(0.0, 0.05, 0.0)
	var r: Rect2 = (h.rect as Rect2).grow(-1.5)
	return Vector3(r.position.x + r.size.x * (0.3 + 0.2 * float(i % 3)), 0.06, r.position.y + r.size.y * 0.5)



func _joiner_team() -> int:
	var cl = game.get("command")
	var mine: int = int(cl.team) if cl != null and is_instance_valid(cl) else 0
	return 1 - mine if UserArgs.args.has("--versus") else mine


func host_physics(_delta: float) -> void :
	if not stage or game == null:
		return
	if _staged:
		for e: Array in _held:
			var b = e[0]
			if not is_instance_valid(b) or b.dead:
				continue
			b.hp = maxf(b.hp, 100000.0)
			if (b.global_position as Vector3).distance_to(e[1]) > 0.3:
				b.global_position = e[1]
			b.velocity = Vector3.ZERO
		return
	if ng._test_reports < 1 or _why != "" or game.arena == null or not game.has_method(&"_spawn_squad"):
		return
	var p: = _pick()
	if p.is_empty():
		_why = "no panel block and no two-storey house with a stair on this map"
		print("[nettest] host: floor view: %s" % _why)
		return
	_staged = true
	var top: int = int(p.storeys) - 1
	var jt: = _joiner_team()
	var look: = _looked(p)


	var plan: Array = []
	if p.has("blk"):
		plan = [[jt, look], [jt, look], [jt, top], [1 - jt, mini(look + 1, top)], [1 - jt, mini(look + 1, top)], [1 - jt, 0]]
	else:
		plan = [[jt, 0], [jt, 0], [1 - jt, 1]]
	var said: = PackedStringArray()
	var i: = 0
	for e: Array in plan:
		var at: = _spot(p, int(e[1]), i)
		var sq = game._spawn_squad(int(e[0]), game.squads.size(), at, [SoldierClass.Kind.RIFLEMAN])
		i += 1
		if sq == null or sq.members.is_empty():
			continue
		var body = sq.members[0].body
		if body == null or not is_instance_valid(body):
			continue
		if body.brain != null:
			body.brain.suspended = true
		body.halt()
		body.global_position = at
		body.reset_physics_interpolation()

		SandboxTest.set_guard(body, true)
		_held.append([body, at, int(e[1])])
		said.append("side %d on storey %d" % [int(e[0]), int(e[1]) + 1])
	print("[nettest] host: floor view: %d men stood in the %s at (%.0f, %.0f), %d storeys, for the joiner (side %d) to cut to storey %d: %s" % [
		_held.size(), "block" if p.has("blk") else "house", (p.at as Vector3).x, (p.at as Vector3).z, int(p.storeys), jt, 
		look + 1, ", ".join(said)])


func test_report(r: Dictionary) -> void :
	var fv = game.get("floor_view")
	var rv = game.get("roof_view")
	var out: = {"up": fv != null and is_instance_valid(fv) and rv != null and is_instance_valid(rv), 
		"click": FloorView.click_on, "line": FLOOR_OUTLINE.on, "team": int(game.player_team), 
		"watch": int(rv.watcher) if rv != null and is_instance_valid(rv) else -9}
	if stage and bool(out.up):
		_stage_read(fv, rv)
		out["phase"] = _phase
		out["read"] = _read
		out["after"] = _after
	r["floor_view"] = out



func _stage_read(fv, rv) -> void :
	var p: = _pick()
	if p.is_empty():
		_phase = -1
		return
	var look: = _looked(p)
	match _phase:
		0:
			var here: = 0
			for s in game.soldiers:
				if not s.dead and _inside(p, s.global_position):
					here += 1
			if here < (3 if p.has("house") else 5):
				return
			game.look_at_ground(p.at)
			if p.has("blk"):
				BlockView.look(p.blk, look)
				BlockCutaway.pin(p.blk)
			else:
				p.house.focus_floor = look + 1
				rv.pin(p.house)
			_phase = 1
		1:
			var men: = {}
			var mine: Array = []
			var theirs: Array = []
			mine.resize(int(p.storeys) + (1 if p.has("blk") else 0))
			theirs.resize(mine.size())
			mine.fill(0)
			theirs.fill(0)
			var home: int = int(rv.watcher) if int(rv.watcher) >= 0 else 0
			for s in game.soldiers:
				if s.dead or not _inside(p, s.global_position):
					continue
				var k: int = clampi(_storey(p, s.global_position), 0, mine.size() - 1)
				var out_of_it: bool = bool(s.downed) or bool(s.surrendered)
				men[str(ng.id_of(s))] = [k, 1 if s.line_worn() else 0, FLOOR_OUTLINE.tint_of(s).to_html(false), 
					int(s.team), 1 if s.fog_hidden else 0, 1 if out_of_it else 0, _meshes_in_line(s)]
				if int(s.team) == home:
					mine[k] += 1
				elif not s.fog_hidden and not out_of_it:
					theirs[k] += 1


			game.look_at_ground(p.at)

			if FloorView.one():
				game.set("_cam_zoom", 26.0)
				game.set("_zoom_to", 26.0)
				fv.set_clicked(p.blk if p.has("blk") else p.house)
			if game.has_method(&"_apply_camera"):
				game._apply_camera()


			var lamps = game.get("room_lights")
			if lamps != null and is_instance_valid(lamps):
				for i in ROOM_LIGHTS.EVERY * 2:
					lamps.pump()
			fv.refresh()
			fv._count(true)
			var ty = fv.tally_of(p.blk if p.has("blk") else p.house)
			_read = {"k": look, "men": men, "want_mine": mine, "want_theirs": theirs, 
				"mine": Array(ty.mine) if ty != null else [], "theirs": Array(ty.theirs) if ty != null else [], 
				"at": [(p.at as Vector3).x, (p.at as Vector3).z], "house": p.has("house"), 
				"up": [fv._block_hits.size(), fv._house_drawn.size()]}

			_read["walls"] = _walls_read(p, look)

			_read["rooms"] = _rooms_read(p)
			if p.has("blk"):
				BlockView.look(p.blk, BlockView.NONE)
				BlockCutaway.pin(p.blk)
			_phase = 2
		2:
			if p.has("blk"):
				_after = 0
				for s in game.soldiers:
					if not s.dead and _inside(p, s.global_position) and s.line_worn():
						_after += 1
			else:
				_after = -2
			_phase = 3






func _rooms_read(p: Dictionary) -> Dictionary:
	var audio = game.get("audio")
	var gf = audio.gunfire if audio != null and is_instance_valid(audio) else null
	if gf == null or gf.get("cqb") == null or not gf.cqb.live():
		return {"on": false}
	var cqb = gf.cqb
	var keep_at: Vector3 = audio.listener_at
	var keep_z: float = audio.zoom
	audio.zoom = 14.0
	var men: = {}
	var fired: = {}
	for s in game.soldiers:
		if s.dead or not _inside(p, s.global_position):
			continue
		var q: Vector3 = s.global_position + Vector3(0.0, 1.4, 0.0)
		audio.listener_at = Vector3(q.x, 0.0, q.z)
		var fam: int = gf.fam_for(s)
		var w: Array = cqb.weight(fam, q)
		var where: Array = cqb.indoors(q)
		men[str(ng.id_of(s))] = [int(where[0]) if not where.is_empty() else -1, 
			int(where[1]) if not where.is_empty() else -1, float(w[0])]
		if fired.is_empty() and not where.is_empty() and int(where[1]) == 0 and float(w[0]) >= CqbGunfire.ALONE:
			var before: = {}
			for i in audio._gp.size():
				before[i] = audio._ggen[i]
			gf._start_shot([Gunfire.Ev.SHOT, fam, q, 0.0, 9191])
			var streams: = {}
			for key in cqb._groups:
				for st in cqb._groups[key]["streams"]:
					streams[st] = true
			fired = {"room": 0, "field": 0}
			for i in audio._gp.size():
				if int(audio._ggen[i]) != int(before[i]) and audio._t < audio._gend[i]:
					if streams.has(audio._gp[i].stream):
						fired.room += 1
					else:
						fired.field += 1
	audio.listener_at = keep_at
	audio.zoom = keep_z
	return {"on": true, "men": men, "fired": fired}





func _walls_read(p: Dictionary, look: int) -> Dictionary:
	var out: = {"on": WALL_CUT.on, "lamps": ROOM_LIGHTS.on, "lit": ROOM_LIGHTS.lit, "cast": ROOM_LIGHTS.casting}
	if p.has("blk"):
		var blk = p.blk
		var n: = 0
		var cut: = 0
		var cm: Material = PanelBlock.cut_material(blk.style, look)
		for s in blk.layout.sections.size():
			var mi = blk._mesh[blk.chunk_index(s, look)]
			if mi != null and is_instance_valid(mi):
				n += 1
				if mi.material_override == cm:
					cut += 1
		out["down"] = n > 0 and cut == n
		out["note"] = "%d of the storey's %d sections in its cut" % [cut, n]
	else:
		out["down"] = WALL_CUT.is_down(p.house)
		out["note"] = "%d pieces of houses in their cut copies this process" % WALL_CUT.pieces_worn
	return out




func _meshes_in_line(s: Node) -> Array:
	var n: = [0, 0]
	_count_line(s, s.get(&"_ring"), s.get(&"_contact"), n)
	return n


func _count_line(node: Node, skip_a, skip_b, n: Array) -> void :
	if node is MeshInstance3D and node != skip_a and node != skip_b:
		n[0] += 1
		if FLOOR_OUTLINE.is_line((node as MeshInstance3D).material_override):
			n[1] += 1
	for c in node.get_children():
		_count_line(c, skip_a, skip_b, n)



static func _by_id(d: Dictionary, id: int):
	return d.get(str(id), d.get(id, d.get(float(id))))


func test_finish(last: Dictionary) -> int:
	var j: Dictionary = last.get("floor_view", {})
	var fails: = 0
	var same: bool = bool(j.get("up", false)) and bool(j.get("click", not FloorView.click_on)) == FloorView.click_on\
	and bool(j.get("line", not FLOOR_OUTLINE.on)) == FLOOR_OUTLINE.on
	print("[nettest] %s  FLOOR VIEW: the joiner's building view is up, its line %s and its numbers %s, as the host's" % [
		"PASS" if same else "FAIL", "on" if bool(j.get("line", false)) else "off", 
		"by men or click" if bool(j.get("click", false)) else "by the pointer"])
	if not same:
		fails += 1
	if not stage:
		return fails
	if not _staged:
		print("[nettest] SKIP  FLOOR VIEW: nothing staged (%s)" % (_why if _why != "" else "the joiner never reported"))
		return fails
	var rd: Dictionary = j.get("read", {})
	if rd.is_empty():
		print("[nettest] FAIL  FLOOR VIEW: the joiner never read its building view (its step %d)" % int(j.get("phase", -9)))
		return fails + 1
	var look: = int(rd.get("k", -1))
	var men: Dictionary = rd.get("men", {})
	var lines_ok: = 0
	var lines_bad: = PackedStringArray()
	var tint_bad: = PackedStringArray()
	var seen: = 0
	var hidden: = 0
	var meshes: = 0
	for e: Array in _held:
		var b = e[0]
		if not is_instance_valid(b) or b.dead:
			continue
		var got = _by_id(men, ng.id_of(b))
		if got == null:
			lines_bad.append("a man of side %d not in the building on the joiner's screen" % int(b.team))
			continue
		seen += 1
		var k: = int(got[0])
		var line: = int(got[1]) == 1
		if int(got[4]) == 1:
			hidden += 1


		var ms: Array = got[6] if got.size() > 6 else [0, 0]
		meshes += int(ms[0])
		if k != int(e[2]):
			lines_bad.append("side %d stood on storey %d, storey %d on the joiner" % [int(b.team), int(e[2]) + 1, k + 1])
		elif line != (k != look):
			lines_bad.append("side %d on storey %d: %s" % [int(b.team), k + 1, "a line" if line else "no line"])
		elif FLOOR_OUTLINE.on and int(ms[1]) != (int(ms[0]) if line else 0):
			lines_bad.append("side %d on storey %d: %d of his %d meshes in the line" % [int(b.team), k + 1, int(ms[1]), int(ms[0])])
		else:
			lines_ok += 1
		if line and String(got[2]) != FLOOR_OUTLINE.tint_of(b).to_html(false):
			tint_bad.append("side %d: #%s on the joiner, #%s on the host" % [int(b.team), String(got[2]), 
				FLOOR_OUTLINE.tint_of(b).to_html(false)])
	var alive: = 0
	for e: Array in _held:
		if is_instance_valid(e[0]) and not e[0].dead:
			alive += 1
	var one: = lines_bad.is_empty() and lines_ok > 0 and seen == alive and alive * 2 > _held.size()
	print("[nettest] %s  FLOOR VIEW: on the joiner's screen, cut to storey %d, every staged man on another storey is a line and none on it is (%d of the %d still alive as they should be, of %d staged, read mesh by mesh: %d meshes; %d of them hidden by its fog%s)" % [
		"PASS" if one else "FAIL", look + 1, lines_ok, alive, _held.size(), meshes, hidden, 
		("; " + "; ".join(lines_bad)) if not lines_bad.is_empty() else ""])
	if not one:
		fails += 1
	var two: = tint_bad.is_empty() and lines_ok > 0 and FLOOR_OUTLINE.on
	print("[nettest] %s  FLOOR VIEW: each line's colour is its man's player's own%s" % ["PASS" if two else "FAIL", 
		("; " + "; ".join(tint_bad)) if not tint_bad.is_empty() else ("" if FLOOR_OUTLINE.on else " -- NOT: the wash (--oldfloorfill)")])
	if not two:
		fails += 1
	if not FloorView.click_on:
		print("[nettest] SKIP  FLOOR VIEW: the numbers' count (--oldfloorhover: the pointer's rule, nothing counted by side)")
	else:
		var wm: Array = rd.get("want_mine", [])
		var wt: Array = rd.get("want_theirs", [])
		var gm: Array = rd.get("mine", [])
		var gt: Array = rd.get("theirs", [])
		var three: = gm.size() == wm.size() and gt.size() == wt.size() and not gm.is_empty()
		var tot_m: = 0
		var tot_t: = 0
		if three:
			for i in gm.size():
				tot_m += int(gm[i])
				tot_t += int(gt[i])
				if int(gm[i]) != int(wm[i]) or int(gt[i]) != int(wt[i]):
					three = false

		var jt: = _joiner_team()
		var own: = 0
		for e: Array in _held:
			if is_instance_valid(e[0]) and not e[0].dead and int(e[0].team) == jt:
				own += 1
		three = three and int(j.get("watch", -9)) == jt and tot_m >= own and own > 0
		print("[nettest] %s  FLOOR VIEW: the joiner's numbers count its own side (%d) as yours and of the others only the men its fog shows: yours %s, theirs %s (wanted %s and %s; %d of its own staged; numbers up on its screen: %s)" % [
			"PASS" if three else "FAIL", jt, str(gm), str(gt), str(wm), str(wt), own, str(rd.get("up", []))])
		if not three:
			fails += 1

	var w: Dictionary = rd.get("walls", {})
	if w.is_empty():
		print("[nettest] FAIL  WALLS DOWN AND LAMPS: the joiner read nothing of them")
		fails += 1
	elif not bool(w.get("on", false)) or not bool(w.get("lamps", false)):
		print("[nettest] SKIP  WALLS DOWN AND LAMPS: --nowallcut or --noroomlights on the joiner")
	else:
		var five: bool = bool(w.get("down", false)) and int(w.get("lit", 0)) > 0
		print("[nettest] %s  WALLS DOWN AND LAMPS: on the joiner's screen the building it looked into has its walls down (%s) and %d of its rooms' lamps lit, %d casting" % [
			"PASS" if five else "FAIL", String(w.get("note", "")), int(w.get("lit", 0)), int(w.get("cast", 0))])
		if not five:
			fails += 1

	var rm: Dictionary = rd.get("rooms", {})
	if rm.is_empty():
		print("[nettest] FAIL  THE ROOM'S OWN REPORT: the joiner read nothing of it")
		fails += 1
	elif not bool(rm.get("on", false)):
		print("[nettest] SKIP  THE ROOM'S OWN REPORT: --nocqbgunfire (or no rooms' bank) on the joiner")
	else:
		var rmen: Dictionary = rm.get("men", {})
		var good: = 0
		var bad: = PackedStringArray()
		var rooms_heard: = {}
		for e: Array in _held:
			var b = e[0]
			if not is_instance_valid(b) or b.dead:
				continue
			var got = _by_id(rmen, ng.id_of(b))
			if got == null:
				continue

			var off: int = 0 if bool(rd.get("house", false)) else absi(int(e[2]) - look)
			var ok: bool = (int(got[0]) >= 0 and int(got[1]) == off and float(got[2]) >= 0.97) if off <= 1\
			else (int(got[0]) < 0 and float(got[2]) == 0.0)
			if int(got[0]) >= 0:
				rooms_heard[String(CqbGunfire.ROOM_NAMES[int(got[0])]) + (" through the wall" if int(got[1]) == 1 else "")] = true
			if ok:
				good += 1
			else:
				bad.append("side %d on storey %d (%d off the cut): room %d, off %d, weight %.2f" % [int(b.team), int(e[2]) + 1, 
					off, int(got[0]), int(got[1]), float(got[2])])
		var fired: Dictionary = rm.get("fired", {})

		var six: = bad.is_empty() and good > 0 and int(fired.get("room", 0)) >= 1 and int(fired.get("field", -1)) == 0
		print("[nettest] %s  THE ROOM'S OWN REPORT: on the joiner's screen, zoomed in on the building it cut, each staged man's round is heard as its room -- the storey cut to in the room's own take, a storey off through the wall, further off the field's (%d as they should be: %s); one real round on the cut storey started %d of the room's voices and %d of the field's%s" % [
			"PASS" if six else "FAIL", good, ", ".join(PackedStringArray(rooms_heard.keys())), int(fired.get("room", 0)), 
			int(fired.get("field", 0)), ("; " + "; ".join(bad)) if not bad.is_empty() else ""])
		if not six:
			fails += 1
	var after: = int(j.get("after", -1))
	if after == -2:
		print("[nettest] SKIP  FLOOR VIEW: the cut put back (a house the joiner's own man is in stays open)")
	else:
		var four: = after == 0
		print("[nettest] %s  FLOOR VIEW: the cut put back on the joiner's screen: nobody is a line (%d)" % [
			"PASS" if four else "FAIL", after])
		if not four:
			fails += 1
	return fails
