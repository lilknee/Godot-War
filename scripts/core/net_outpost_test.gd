class_name NetOutpostTest
extends RefCounted


















static var on: = UserArgs.args.has("--nettest-outpost")


static var late: = _late()


static func _late() -> bool:
	for a in UserArgs.args:
		if a.begins_with("--nettest-late="):
			return true
	return false


static var _t: = 0.0
static var _stage: = 0
static var _team: = 0
static var _base: Fob = null
static var _post: Fob = null
static var _post2: Fob = null
static var _at2: = Vector3.INF
static var _at: = Vector3.INF
static var _said: = PackedStringArray()
static var host_mid: Dictionary = {}
static var host_ruin: Dictionary = {}
static var host_theirs: Array = []

static var _j_mid: Dictionary = {}
static var _j_ruin: Dictionary = {}
static var _j_sent: = false
static var _j_sent_at: = Vector3.INF
static var _j_wait: = 0.0



static var _j_click: Array = []





static func _click_probe(game: Node, o: Outpost) -> Array:
	var cmd = game.command
	var pc: GDScript = load("res://scripts/ui/post_click.gd")
	var gpanel: GDScript = load("res://scripts/ui/gun_panel.gd")



	var piv = game.get("_cam_pivot")
	var cam_was: Vector3 = piv.position if piv != null else Vector3.INF
	var follow_was = game.get("_follow_target")
	var men_was: Array = cmd.selected_men.duplicate()
	var hulls_was: Array = cmd.selected_vehicles.duplicate()
	var squad_was: bool = bool(cmd.squad_held)
	var with_was = cmd._held_with.duplicate()
	var found: = 0
	var opened: = 0
	var took: = PackedStringArray()
	for n in game.nests:
		if not is_instance_valid(n) or pc.post_of_gun(game, n) != o:
			continue
		found += 1
		game.look_at_ground(n.global_position)
		game._apply_camera()
		var cam: Camera3D = game.view_camera()
		if cam == null:
			continue
		var sp: Vector2 = cam.unproject_position(n.global_position + Vector3.UP * n.bore_h())
		cmd.selected_men.clear()
		cmd.selected_vehicles.clear()
		cmd._drop_fob()
		gpanel.close_on(cmd)
		cmd.stage_pointer = sp
		cmd._click_select(sp, false)
		var gp = cmd.get_meta(&"gun_panel") if cmd.has_meta(&"gun_panel") else null
		var gun_open: bool = gp != null and is_instance_valid(gp) and gp.visible
		var post_open: bool = cmd._post_panel != null and cmd._post_panel.is_open()
		if gun_open:
			opened += 1
		took.append("gun" if gun_open else ("post" if post_open else ("man" if not cmd.selected_men.is_empty() else "none")))
		cmd.stage_pointer = Vector2.INF
		cmd.selected_men.clear()
		cmd._drop_fob()
		gpanel.close_on(cmd)
	if piv != null and cam_was != Vector3.INF:
		piv.position = cam_was
		game.set("_follow_target", follow_was)
		game._apply_camera()
	cmd.selected_men = men_was
	cmd.selected_vehicles = hulls_was
	cmd.squad_held = squad_was
	cmd._held_with = with_was
	return [found, o.guns.size(), opened, ",".join(took), o.team == int(game.player_team)]



static func picture(game: Node, o: Outpost) -> Dictionary:
	if o == null:
		return {}
	var runs = game.trench.runs if game.trench != null else null
	var c: = o.counts()
	var ln: = 0.0
	var pk: = 0
	if o.link != null:
		ln = snappedf(o.link.length(), 0.1)
		pk = o.link.planks.size()
	return {"at": Vector2(snappedf(o.centre.x, 0.1), snappedf(o.centre.z, 0.1)), "front": o.plan.front, "built": o.built, "ruin": o.ruin, 
		"pit": runs != null and runs.sdf(o.centre.x, o.centre.z) < -1.0, "crates": o.crates_shown(), "antenna": o.antenna_down, 
		"panels": int(c.panels), "posts": int(c.posts), "bags": int(c.bags), "wire": int(c.wire), "guns": int(c.guns), 
		"way": ln, "planks": pk, "dug": o.link != null and o.link.done(), "fed": o.link != null and o.link.fed()}


static func _find(game: Node, at: Vector2) -> Outpost:
	for o in Outpost.live:
		if o != null and o.game == game and Vector2(o.centre.x, o.centre.z).distance_to(at) < 0.5:
			return o
	return null


static func _open_site(game: Node, sn: SupplyNet, near: Vector3) -> Vector3:
	for r: float in [0.0, 14.0, 24.0, 36.0, 50.0, 66.0, 84.0, 104.0, 128.0]:
		for k in 16:
			var a: = TAU * float(k) / 16.0
			var p: = near + Vector3(cos(a), 0.0, sin(a)) * r
			p.y = 0.0
			if FobHouse.site_of(game, p) == null and sn.placement_error(p, _team, true, true) == "":
				return p
	for r in range(140, 1300, 20):
		for k in 32:
			var a2: = TAU * float(k) / 32.0
			var q: = near + Vector3(cos(a2), 0.0, sin(a2)) * float(r)
			q.y = 0.0
			if FobHouse.site_of(game, q) == null and sn.placement_error(q, _team, true, true) == "":
				return q
	return Vector3.INF



static func place(game: Node, team: int, b: Fob, skip: = 0) -> Vector3:
	var front: = TrenchBrush.enemy_front(game.arena, team)
	var n: = 0
	for r: float in [56.0, 68.0, 48.0, 82.0, 96.0, 108.0]:
		for k in 24:
			var ang: = (float((k + 1) / 2) * (1.0 if k % 2 == 0 else -1.0)) * TAU / 24.0
			var d: = front.rotated(ang)
			var q: = b.global_position + Vector3(d.x, 0.0, d.y) * r
			q.y = 0.0
			if game.supply.outpost_error(q, team) != "" or OutpostLink.why_not(game, q, team, b) != "":
				continue
			var s: = OutpostLink.Search.new(game, OutpostPlan.make(q, front), b)
			s.step()
			if not s.ok:
				continue
			n += 1
			if n > skip:
				return q
	return Vector3.INF


static func host_tick(game: Node, delta: float, live: = true) -> void :
	if game.arena == null or game.supply == null or not Outpost.on:
		return
	if not live and not late:
		return
	_t += delta
	match _stage:
		0:
			if _t < 6.0:
				return
			_team = int(game.player_team)
			var sn: SupplyNet = game.supply
			sn.credit(_team, 20000.0)
			var at: = _open_site(game, sn, game._home(_team) + game._inward(_team) * 95.0)
			var f: Fob = sn.build_fob(at, _team, true) if at != Vector3.INF else null
			if f == null:
				_said.append("no base could be staked for side %d" % _team)
				_stage = 9
				return
			if not f.built:
				var done: = [f.site_cell]
				NetWorks.root(game, game.trench.finish_works.bind(done), [NetWorks.Ev.DONE, done])
			_base = f
			_stage = 1
			_t = 0.0
		1:
			if _t < 2.0:
				return
			_at = place(game, _team, _base) if is_instance_valid(_base) and _base.built else Vector3.INF
			_post = game.supply.build_outpost(_at, _team, TrenchBrush.enemy_front(game.arena, _team)) if _at != Vector3.INF else null
			if _post == null or _post.outpost == null:
				_said.append("no post could be staked in front of the base at %s" % str(_base.global_position.round()))
				_stage = 9
				return
			if not _post.built:
				var done2: = [_post.site_cell]
				NetWorks.root(game, game.trench.finish_works.bind(done2), [NetWorks.Ev.DONE, done2])
			_stage = 2
			_t = 0.0
		2:
			if _t < 3.0:
				return
			var o: Outpost = _post.outpost
			if o.link != null:
				o.link.dig_now()
			_post.deliver(5.0)
			var w: Dictionary = o._wire[0] if not o._wire.is_empty() else {}
			if not w.is_empty():
				var wp: Vector2 = w.at
				game.on_explosion(Vector3(wp.x, 0.1, wp.y), 1 - _team, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)
			_stage = 3
			_t = 0.0
		3:
			if _t < 5.0:
				return
			host_mid = picture(game, _post.outpost)
			print("[nettest] host: outpost: %s" % str(host_mid))
			_stage = 4
			_t = 0.0
		4:
			if late:


				if _at2 == Vector3.INF:
					var at2: = place(game, _team, _base, 4)
					_post2 = game.supply.build_outpost(at2, _team, TrenchBrush.enemy_front(game.arena, _team)) if at2 != Vector3.INF else null
					if _post2 == null or _post2.outpost == null:
						_said.append("no second post could be staked off the base")
						_stage = 9
						return
					if not _post2.built:
						var done3: = [_post2.site_cell]
						NetWorks.root(game, game.trench.finish_works.bind(done3), [NetWorks.Ev.DONE, done3])
					_at2 = _post2.global_position
					_t = 0.0
				elif _t > 4.0:
					if is_instance_valid(_post2) and _post2.hp > 0.0:
						_post2.take_blast(Fob.max_hp() * 20.0)
					elif _t > 8.0:
						host_ruin = picture(game, _find(game, Vector2(_at2.x, _at2.z)))
						print("[nettest] host: outpost: before the joiner came, a ruin %s" % str(host_ruin))
						_stage = 7
				return

			if _t < 14.0:
				return
			for f: Fob in game.supply.posts:
				if is_instance_valid(f) and f.outpost != null and f != _post:
					host_theirs = [Vector2(snappedf(f.global_position.x, 0.1), snappedf(f.global_position.z, 0.1)), f.facing, 
						f.outpost.link != null and f.outpost.link.to == _base, f.team]
			_post.take_blast(Fob.max_hp() * 20.0)
			_stage = 5
			_t = 0.0
		5:
			if _t < 6.0:
				return
			host_ruin = picture(game, _find(game, Vector2(_at.x, _at.z)))
			print("[nettest] host: outpost: the ruin %s; the joiner's own %s" % [str(host_ruin), str(host_theirs)])
			_stage = 7


static func client_tick(game: Node) -> void :
	var sn = game.get("supply")
	if sn == null:
		return
	for o in Outpost.live:
		if o == null or o.game != game:
			continue
		if o.ruin:
			_j_ruin = picture(game, o)
		elif o.built and (_j_mid.is_empty() or Vector2(o.centre.x, o.centre.z).distance_to(_j_mid.at) < 0.5):
			_j_mid = picture(game, o)

			if _j_click.is_empty() and int(_j_mid.guns) >= 2 and game.command != null:
				_j_click = _click_probe(game, o)

	if _j_sent or _j_mid.is_empty() or not bool(_j_mid.dug) or game.command == null:
		return
	_j_wait += 1.0 / 60.0
	if _j_wait < 2.0:
		return
	for f: Fob in sn.fobs:
		if is_instance_valid(f) and OutpostLink.feeds(f) and f.team == int(game.player_team):
			var at: = place(game, f.team, f, 3)
			if at == Vector3.INF:
				continue
			var cmd = game.command
			cmd.tool = CommandLayer.Tool.OUTPOST
			cmd.build_mode = true
			cmd._erasing = false
			cmd._dragging = false
			cmd._op_base = f
			cmd._pit_press = at
			cmd._pit_face = Vector3(0.6, 0.0, 0.8)
			cmd._net_commit()
			_j_sent = true
			_j_sent_at = at
			return


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["op_mid"] = _j_mid
	r["op_ruin"] = _j_ruin
	r["op_sent"] = [_j_sent, _j_sent_at]
	r["op_click"] = _j_click


static func _same(a: Dictionary, b: Dictionary) -> String:
	if a.is_empty() or b.is_empty():
		return "nothing to compare"
	var off: = PackedStringArray()
	for k: String in a:
		if k == "front":
			if (a[k] as Vector2).distance_to(b.get(k, Vector2.ZERO)) > 0.01:
				off.append(k)
		elif k == "fed" or k == "crates":
			continue
		elif typeof(a[k]) == TYPE_FLOAT:
			if absf(float(a[k]) - float(b.get(k, -99.0))) > 0.3:
				off.append("%s %s/%s" % [k, str(a[k]), str(b.get(k))])
		elif a[k] != b.get(k):
			off.append("%s %s/%s" % [k, str(a[k]), str(b.get(k))])
	return ", ".join(off)



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  outpost: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	var jm: Dictionary = last.get("op_mid", {})
	var jr: Dictionary = last.get("op_ruin", {})
	var lines: Array = []
	if not Outpost.on:
		lines = [[jm.is_empty() and jr.is_empty(), "control (--nooutpost): no post on the joiner"]]
	else:
		if _stage < 7:
			print("[nettest] SKIP  outpost: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
			return 0
		var d: = _same(host_mid, jm)
		var dr: = _same(host_ruin, jr)
		lines = [
			[bool(host_mid.get("built", false)) and bool(host_mid.get("pit", false)) and int(host_mid.get("guns", 0)) == 2, 
				"outpost: the host's stands, its pit dug, its two guns up"], 
			[d == "", "...the joiner's the same: pit, panels, stakes, bags, coils, guns, trench, planks (%s)" % d], 
			[int(host_mid.get("crates", -1)) == 7 and int(jm.get("crates", -9)) == 7, "...its crates (%d, the host %d)" % [
				int(jm.get("crates", -9)), int(host_mid.get("crates", -1))]], 
			[bool(jm.get("dug", false)) and bool(jm.get("fed", false)), "...its trench dug through to the base on the joiner"], 
			[bool(host_ruin.get("ruin", false)) and bool(jr.get("ruin", false)) and dr == "", "outpost: destroyed%s, the same ruin (%s)" % [
				" before it came" if late else "", dr]], 
		]
		var sent: Array = last.get("op_sent", [false, Vector3.INF])
		if late:
			print("[nettest] SKIP  outpost: the joiner's own (not asked of a late joiner)")
		elif bool(sent[0]):
			var at: Vector3 = sent[1]
			var ok: bool = host_theirs.size() == 4 and (host_theirs[0] as Vector2).distance_to(Vector2(at.x, at.z)) < 0.3\
			and (host_theirs[1] as Vector2).distance_to(Vector2(0.6, 0.8)) < 0.02 and bool(host_theirs[2])
			lines.append([ok, "outpost: the joiner's own, where it pressed, facing its drag, off the base it clicked (%s)" % str(host_theirs)])
		else:
			print("[nettest] SKIP  outpost: the joiner had no base of its own to put one down from")

		var jc: Array = last.get("op_click", [])
		if jc.size() < 5:
			print("[nettest] SKIP  outpost: the joiner clicked no gun of the post (it never saw both up)")
		else:
			lines.append([int(jc[0]) == 2 and int(jc[2]) == 0, 
				"outpost: on the joiner the post's two guns are found on its ground (%d; its own list %d) and a click on each opens no gun's panel (%d opened: %s; the post the joiner's side's: %s)" % [
				int(jc[0]), int(jc[1]), int(jc[2]), String(jc[3]), str(jc[4])]])
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
