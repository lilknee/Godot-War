class_name NetTunnel
extends NetPart
























enum Ev{KIT_SPAWN = 200, KIT_DESPAWN = 201, TRAP_SEEN = 202, TRAP_SPRING = 203, 
	COLLAPSE = 204}





enum K{KIT = 31, DUMP = 32, QUARTERS = 33}

const RING: = 8
const KEEPALIVE_MS: = 1000

var _track: = {}
var _dumps: = {}
var _quarters: = {}
var _rings: = {}
var _dump_rings: = {}
var _quarters_rings: = {}


func event_range() -> Vector2i:
	return Vector2i(200, 207)


func kinds() -> Array[int]:
	return [K.KIT, K.DUMP, K.QUARTERS]


func is_world(code: int) -> bool:
	return code == Ev.COLLAPSE




func reset_host() -> void :
	_track.clear()
	_dumps.clear()
	_quarters.clear()











var _latch_on: = -1
var _latch_t: = 0.0
var _entry_below_max: = 0



var _hatch_base: Array = []


func _latch_entry() -> void :
	if _latch_on < 0:
		_latch_on = 0
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--nettest"):
				_latch_on = 1
	if _latch_on == 0 or ng == null or not ng.has_method("team_of_peer"):
		return
	var now: = float(Time.get_ticks_msec()) * 0.001
	if now - _latch_t < 0.5:
		return
	_latch_t = now
	if _hatch_base.is_empty() and ng.has_method("is_live") and ng.is_live():
		var o0: = 0
		var s0: = 0
		var tn0 = game.get("tunnels")
		if tn0 != null:
			for e0 in tn0.entrances:
				if is_instance_valid(e0):
					o0 += int(e0.lid_opens)
					s0 += int(e0.lid_shuts)
		_hatch_base = [o0, s0]


	NetDigTest.host_tick(game, ng.has_method("is_live") and ng.is_live())
	var jt: int = ng.team_of_peer(2)
	if jt < 0:
		return
	var n: = 0
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and int(s.team) == jt and s.brain is SoldierBrain\
		and s.brain.has_order() and s.brain.order_at.y < TunnelNet.BELOW_Y:
			n += 1
	_entry_below_max = maxi(_entry_below_max, n)


func host_scan() -> void :
	_latch_entry()
	var seen: = {}
	for kit in game.porter_kits:
		if kit == null or not is_instance_valid(kit):
			continue
		var iid: int = kit.get_instance_id()
		seen[iid] = true
		if _track.has(iid):
			continue
		var id: = ng.assign_id(kit)
		_track[iid] = {"id": id, "last": [], "at": 0}
		ng.rec([Ev.KIT_SPAWN, id, {"team": kit.team, "porter": _ref(kit.porter), 
			"state": kit.state()}])
	for iid in _track.keys():
		if not seen.has(iid):
			var id: int = _track[iid].id
			_track.erase(iid)
			ng.forget_id(id)
			ng.rec([Ev.KIT_DESPAWN, id])


	var tn = game.get("tunnels")
	var tr = game.get("trench")
	var dseen: = {}
	var pools: Array = []
	if tn != null:
		pools.append(tn.fixtures)
	if tr != null:
		pools.append(tr.fixtures)
	for pool: Dictionary in pools:
		for c: Vector2i in pool:
			var d = pool[c]
			if not (d is TunnelDump) or not is_instance_valid(d):
				continue
			var iid2: int = d.get_instance_id()
			dseen[iid2] = true
			if not _dumps.has(iid2):
				_dumps[iid2] = {"id": ng.assign_id(d), "last": [], "at": 0}
	for iid2 in _dumps.keys():
		if not dseen.has(iid2):
			ng.forget_id(int(_dumps[iid2].id))
			_dumps.erase(iid2)
	if tn == null:
		return

	var qseen: = {}
	for c: Vector2i in tn.fixtures:
		var q = tn.fixtures[c]
		if not (q is TunnelQuarters) or not is_instance_valid(q):
			continue
		var iid3: int = q.get_instance_id()
		qseen[iid3] = true
		if not _quarters.has(iid3):
			_quarters[iid3] = {"id": ng.assign_id(q), "last": [], "at": 0}
	for iid3 in _quarters.keys():
		if not qseen.has(iid3):
			ng.forget_id(int(_quarters[iid3].id))
			_quarters.erase(iid3)


func _ref(o) -> int:
	return ng.id_of(o) if o != null and is_instance_valid(o) else 0


func host_pack(b: StreamPeerBuffer) -> int:
	var n: = 0
	var now: = Time.get_ticks_msec()
	for iid in _track:
		var e: Dictionary = _track[iid]
		var kit = ng.obj(e.id)
		if kit == null or not is_instance_valid(kit):
			continue
		var s: Array = kit.state()
		if s == e.last and now - int(e.at) < KEEPALIVE_MS:
			continue
		e.last = s
		e.at = now
		b.put_u32(e.id)
		b.put_u8(K.KIT)
		_put_kit(b, s)
		n += 1
	for iid in _dumps:
		var e: Dictionary = _dumps[iid]
		var d = ng.obj(e.id)
		if d == null or not is_instance_valid(d):
			continue
		var s2: Array = [d.cell, snappedf(d.stock, 0.05), d.built, d.below]
		if s2 == e.last and now - int(e.at) < KEEPALIVE_MS:
			continue
		e.last = s2
		e.at = now
		b.put_u32(e.id)
		b.put_u8(K.DUMP)
		b.put_32(d.cell.x)
		b.put_32(d.cell.y)
		b.put_half(d.stock)
		b.put_u8(1 if d.built else 0)
		b.put_u8(1 if d.below else 0)
		n += 1
	for iid in _quarters:
		var e: Dictionary = _quarters[iid]
		var q = ng.obj(e.id)
		if q == null or not is_instance_valid(q):
			continue
		var s3: Array = [q.cell, q.queued(), snappedf(q.progress(), 0.02), q.built]
		if s3 == e.last and now - int(e.at) < KEEPALIVE_MS:
			continue
		e.last = s3
		e.at = now
		b.put_u32(e.id)
		b.put_u8(K.QUARTERS)
		b.put_32(q.cell.x)
		b.put_32(q.cell.y)
		b.put_u8(mini(int(s3[1]), 255))
		b.put_half(float(s3[2]))
		b.put_u8(1 if q.built else 0)
		n += 1
	return n


func host_join_events() -> Array:
	var out: Array = []
	for iid in _track:
		var e: Dictionary = _track[iid]
		var kit = ng.obj(e.id)
		if kit != null and is_instance_valid(kit):
			out.append([Ev.KIT_SPAWN, e.id, {"team": kit.team, "porter": _ref(kit.porter), 
				"state": kit.state()}])

	var tn = game.get("tunnels")
	if tn != null:
		for c: Vector2i in tn.fixtures:
			var t = tn.fixtures[c]
			if not (t is TunnelTrap) or not is_instance_valid(t):
				continue
			for team in t.spotted_by:
				out.append([Ev.TRAP_SEEN, c, int(team)])
			if t.sprung:
				out.append([Ev.TRAP_SPRING, c])
	return out



func ev_trap_seen(cell: Vector2i, team: int) -> void :
	ng.rec([Ev.TRAP_SEEN, cell, team])


func ev_trap_spring(cell: Vector2i) -> void :
	ng.rec([Ev.TRAP_SPRING, cell])


func ev_collapse(cells: Array, team: int) -> void :
	var out: Array = []
	for c in cells:
		out.append(c)
	ng.rec([Ev.COLLAPSE, out, team])




func reset_client() -> void :
	_quarters_rings.clear()
	_rings.clear()
	_dump_rings.clear()


func client_unpack(kind: int, id: int, t: int, b: StreamPeerBuffer) -> void :
	if kind == K.KIT:
		var s: = _get_kit(b)
		if not _rings.has(id):
			_rings[id] = []
		var ring: Array = _rings[id]
		ring.append([t, s])
		if ring.size() > RING:
			ring.pop_front()
	elif kind == K.DUMP:
		var cell: = Vector2i(b.get_32(), b.get_32())
		var stock: = b.get_half()
		var built: = b.get_u8() == 1
		var below: = b.get_u8() == 1
		_dump_rings[id] = [t, [cell, stock, built, below]]
	elif kind == K.QUARTERS:
		var cell2: = Vector2i(b.get_32(), b.get_32())
		var queued: = int(b.get_u8())
		var progress: = b.get_half()
		var built2: = b.get_u8() == 1
		_quarters_rings[id] = [t, [cell2, queued, progress, built2]]


func client_physics(rt: int) -> void :
	for id in _rings:
		var kit = ng.obj(id)
		if not (kit is PorterKit):
			continue
		var ring: Array = _rings[id]
		var pick = null
		while not ring.is_empty() and int(ring[0][0]) <= rt:
			pick = ring.pop_front()
		if pick != null:
			kit.apply_state(pick[1])
	var tn = game.get("tunnels")
	var tr = game.get("trench")
	for id in _dump_rings.keys():
		var e: Array = _dump_rings[id]
		var s: Array = e[1]
		var d = null
		if bool(s[3]):
			d = tn.fixture_at(s[0]) if tn != null else null
		else:
			d = tr.fixture_at(s[0]) if tr != null else null
		if not (d is TunnelDump):
			continue
		if ng.obj(id) == null:
			ng.bind(id, d)
		d.stock = float(s[1])
		if bool(s[2]) and not d.built:
			d.raise()
		d._refresh_stack()
		_dump_rings.erase(id)
	if tn == null:
		return
	for id in _quarters_rings.keys():
		var e2: Array = _quarters_rings[id]
		var s2: Array = e2[1]
		var q = tn.fixture_at(s2[0])
		if not (q is TunnelQuarters):
			continue
		if ng.obj(id) == null:
			ng.bind(id, q)
		q.net_queued = int(s2[1])
		q.net_progress = float(s2[2])
		if bool(s2[3]) and not q.built:
			q.raise()
		_quarters_rings.erase(id)


func apply_event(ev: Array) -> void :
	match int(ev[0]):
		Ev.KIT_SPAWN:
			var id: = int(ev[1])
			if ng.obj(id) != null:
				return
			var d: Dictionary = ev[2]
			var kit: = PorterKit.new()
			kit.team = int(d.get("team", 0))
			var p = ng.obj(int(d.get("porter", 0)))
			kit.porter = p if p is Soldier else null
			game.add_child(kit)
			game.porter_kits.append(kit)
			ng.bind(id, kit)
			if d.has("state"):
				kit.apply_state(d.state)
		Ev.KIT_DESPAWN:
			var id: = int(ev[1])
			var o = ng.obj(id)
			ng.unbind(id)
			_rings.erase(id)
			if o != null and is_instance_valid(o):
				game.porter_kits.erase(o)
				if o.has_method("shutdown"):
					o.shutdown()
				(o as Node).queue_free()
		Ev.TRAP_SEEN:
			var t = _trap(ev[1])
			if t != null:
				t.spotted_by[int(ev[2])] = true
				t._refresh_visible()
		Ev.TRAP_SPRING:
			var t2 = _trap(ev[1])
			if t2 != null:
				t2.spring(null, false)
		Ev.COLLAPSE:
			apply_world_silently(ev)


func apply_world_silently(ev: Array) -> void :
	if int(ev[0]) != Ev.COLLAPSE:
		return
	var tn = game.get("tunnels")
	if tn == null:
		return
	var cells: Array = []
	for c in ev[1]:
		cells.append(c)
	tn.collapse(cells, int(ev[2]), false)


func _trap(cell) -> TunnelTrap:
	var tn = game.get("tunnels")
	if tn == null or not (cell is Vector2i):
		return null
	var t = tn.fixture_at(cell)
	return t if t is TunnelTrap else null




func _put_kit(b: StreamPeerBuffer, s: Array) -> void :
	b.put_u8(int(s[0]))
	b.put_u8(int(s[1]))
	NetGame.put_v3(b, s[2])
	_put_q(b, s[3])
	b.put_u8(int(s[4]))
	b.put_u8(int(s[5]))
	NetGame.put_v3(b, s[6])
	_put_q(b, s[7])
	b.put_u8(int(s[8]))
	b.put_u8(int(s[9]))
	b.put_u8(clampi(roundi(float(s[10]) * 255.0), 0, 255))
	var at: Vector3 = s[11]
	b.put_u8(1 if at != Vector3.INF else 0)
	if at != Vector3.INF:
		NetGame.put_v3(b, at)


func _get_kit(b: StreamPeerBuffer) -> Array:
	var hand: = b.get_u8()
	var um: = b.get_u8()
	var uo: = NetGame.get_v3(b)
	var uq: = _get_q(b)
	var uc: = b.get_u8()
	var dm: = b.get_u8()
	var dop: = NetGame.get_v3(b)
	var dq: = _get_q(b)
	var dc: = b.get_u8()
	var hc: = b.get_u8()
	var hu: = b.get_u8() / 255.0
	var has_at: = b.get_u8() == 1
	var at: = NetGame.get_v3(b) if has_at else Vector3.INF
	return [hand, um, uo, uq, uc, dm, dop, dq, dc, hc, hu, at]


static func _put_q(b: StreamPeerBuffer, q: Quaternion) -> void :
	b.put_half(q.x)
	b.put_half(q.y)
	b.put_half(q.z)
	b.put_half(q.w)


static func _get_q(b: StreamPeerBuffer) -> Quaternion:
	var q: = Quaternion(b.get_half(), b.get_half(), b.get_half(), b.get_half())
	return q.normalized() if q.length_squared() > 0.0001 else Quaternion.IDENTITY


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.KIT_SPAWN:
			b.put_u32(ev[1])
			b.put_var(ev[2], false)
		Ev.KIT_DESPAWN:
			b.put_u32(ev[1])
		Ev.TRAP_SEEN:
			var c: Vector2i = ev[1]
			b.put_32(c.x)
			b.put_32(c.y)
			b.put_u8(int(ev[2]))
		Ev.TRAP_SPRING:
			var c2: Vector2i = ev[1]
			b.put_32(c2.x)
			b.put_32(c2.y)
		Ev.COLLAPSE:
			var cells: Array = ev[1]
			b.put_u16(cells.size())
			for c3 in cells:
				b.put_32((c3 as Vector2i).x)
				b.put_32((c3 as Vector2i).y)
			b.put_u8(int(ev[2]))


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.KIT_SPAWN:
			var id: = b.get_u32()
			var d = b.get_var(false)
			return [code, id, d if d is Dictionary else {}]
		Ev.KIT_DESPAWN:
			return [code, b.get_u32()]
		Ev.TRAP_SEEN:
			return [code, Vector2i(b.get_32(), b.get_32()), b.get_u8()]
		Ev.TRAP_SPRING:
			return [code, Vector2i(b.get_32(), b.get_32())]
		Ev.COLLAPSE:
			var n: = b.get_u16()
			var cells: Array = []
			for i in n:
				cells.append(Vector2i(b.get_32(), b.get_32()))
			return [code, cells, b.get_u8()]
	return [code]





func summary() -> String:
	var hands: = [0, 0, 0]
	var hoisting: = 0
	var crates: = 0
	for kit in game.porter_kits:
		if kit == null or not is_instance_valid(kit):
			continue
		hands[clampi(int(kit.hand), 0, 2)] += 1
		if kit.hoist_crates > 0:
			hoisting += 1
		crates += kit.up.crates + kit.down.crates + kit.hoist_crates
	var dumps: = ""
	var tn = game.get("tunnels")
	if tn != null:
		var list: Array = tn.dumps_of(-1)
		list.sort_custom( func(x, y): return x.cell < y.cell)
		for d in list:
			dumps += " d%d:%d" % [d.team, int(d.stock)]

		var qs: Array = tn.quarters_of(-1)
		qs.sort_custom( func(x, y): return x.cell < y.cell)
		for q in qs:
			dumps += " q%d:%d/%.0f%%" % [q.team, q.queued(), q.progress() * 100.0]
		var posts: Array = tn.aid_posts_of(-1)
		posts.sort_custom( func(x, y): return x.cell < y.cell)
		for pst in posts:
			dumps += " a%d:%d" % [pst.team, pst.patient_count()]

	for td in _trench_dumps():
		dumps += " t%d:%d" % [td.team, int(td.stock)]
	return "kits none %d up %d down %d | hoisting %d crates %d |%s" % [
		hands[0], hands[1], hands[2], hoisting, crates, dumps]













var _entry: = {}


func _test_entry() -> void :
	if not _entry.is_empty() or not Net.is_client():
		return
	var cl = game.command
	var tn = game.get("tunnels")
	if cl == null or cl.spectating or tn == null or not cl.has_method("_hatch_click"):
		return





	var nc = ng.command if ng != null else null
	if nc != null and nc.get("_test_step") != null and int(nc._test_step) < 2:
		return
	var hatch = null
	for e in tn.entrances:
		if is_instance_valid(e) and e.built and int(e.team) != int(cl.team) and cl.hatch_known(e):
			hatch = e
			break
	if hatch == null:
		return
	var men: Array = []
	for sq in cl.my_squads():
		for m in sq.alive():
			if m.body.carrier == null and not m.body.below and not m.body.downed:
				men.append(m)
		if men.size() >= 2:
			break
	if men.size() < 2:
		return
	var keep: Array = cl.selected_men
	cl.selected_men = men
	cl.selected_vehicles = []
	cl.squad_held = false
	cl.net_mouse = [hatch.global_position, tn.cell_of(hatch.global_position)]
	var under = cl._hatch_under_mouse()
	var cue: Array = cl._hover_hatch_target()
	var went: bool = cl._hatch_click(under)
	cl.net_mouse = null
	cl.selected_men = keep
	_entry = {"sent": men.size() if went else 0, "team": int(hatch.team), "under": under == hatch, 
		"cue": cue.size() == 2 and bool(cue[1]), "at": hatch.floor_point()}
	print("[nettest] child: %d men of team %d right-clicked down team %d's hatch at %v (under %s, cue %s, spent %s)"
		%[men.size(), int(cl.team), int(hatch.team), hatch.global_position.round(), 
			str(under == hatch), str(_entry.cue), str(went)])



func _trench_dumps() -> Array:
	var tr = game.get("trench")
	if tr == null or not tr.has_method("dumps_of"):
		return []
	var list: Array = tr.dumps_of(-1)
	list.sort_custom( func(x, y): return x.cell < y.cell)
	return list



func _trench_dump_words() -> Array:
	var out: Array = []
	for td in _trench_dumps():
		out.append([td.cell.x, td.cell.y, td.team, int(round(td.stock))])
	return out






var _hatch_bad: = 0


func _hatch_words() -> Array:
	var tn = game.get("tunnels")
	var opens: = 0
	var shuts: = 0
	if tn != null:
		for e in tn.entrances:
			if is_instance_valid(e):
				opens += int(e.lid_opens)
				shuts += int(e.lid_shuts)
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or not HatchClimb.is_on(s) or s.ladder == Soldier.Ladder.WAIT:
			continue
		var deck: = float(s.ladder_line.get("rim", 0.0))
		for mi in Soldier._all_meshes(s):
			if ((mi as MeshInstance3D).layers & TunnelNet.LAYER) != 0\
			and s.global_position.y > deck - TunnelEntrance.TRUNK + 0.3:
				_hatch_bad += 1
			break


	var per: Array = []
	if tn != null:
		for i in tn.entrances.size():
			var e2 = tn.entrances[i]
			if is_instance_valid(e2) and (int(e2.lid_opens) > 0 or int(e2.lid_shuts) > 0):
				per.append([i, int(e2.team), 1 if e2.known else 0, int(e2.lid_opens), int(e2.lid_shuts)])
	return [opens, shuts, HatchClimb.puppet_ticks, _hatch_bad, per]


func test_report(r: Dictionary) -> void :
	_test_entry()
	r["tun_sum"] = summary()
	r["tun_kits"] = game.porter_kits.size()
	r["tun_tdumps"] = _trench_dump_words()
	if not _entry.is_empty():
		r["tun_entry"] = _entry



	r["tun_hatch"] = _hatch_words()

	r["tun_dig"] = NetDigTest.words(game)


func test_finish(last: Dictionary) -> int:
	var fails: = 0
	var host_n: = 0
	for kit in game.porter_kits:
		if kit != null and is_instance_valid(kit):
			host_n += 1
	if host_n == 0 and int(last.get("tun_kits", 0)) == 0:
		print("[nettest] SKIP  porter kits: no supply dump in this run (--tunneltest=dump, --dumptest)")
	else:
		var ok: = int(last.get("tun_kits", -1)) == host_n
		print("[nettest] %s  porter kits on the joiner: %d, host %d (joiner's last: %s)" % [
			"PASS" if ok else "FAIL", int(last.get("tun_kits", -1)), host_n, str(last.get("tun_sum", ""))])
		if not ok:
			fails += 1


	var mine: Array = _trench_dump_words()
	var theirs = last.get("tun_tdumps", [])
	if mine.is_empty() and ( not (theirs is Array) or (theirs as Array).is_empty()):
		print("[nettest] SKIP  trench dumps: none built in this run (--dumptest)")
	else:
		var ok3: bool = theirs is Array and (theirs as Array).size() == mine.size()
		if ok3:
			for i in mine.size():
				var a: Array = mine[i]
				var bb = (theirs as Array)[i]
				if not (bb is Array) or (bb as Array).size() < 4 or int(bb[0]) != int(a[0])\
				or int(bb[1]) != int(a[1]) or int(bb[2]) != int(a[2])\
				or absi(int(bb[3]) - int(a[3])) > 1:
					ok3 = false
		print("[nettest] %s  trench dumps on the joiner: %s, host %s" % [
			"PASS" if ok3 else "FAIL", str(theirs), str(mine)])
		if not ok3:
			fails += 1



	var hw = last.get("tun_hatch")
	var mine_h: Array = _hatch_words()
	if not HatchClimb.on or HatchClimb.passages == 0:
		print("[nettest] SKIP  THROUGH THE HATCH: nobody went through a hatch on the host in this run (--tunneltest)")
	elif not (hw is Array) or (hw as Array).size() < 4:
		print("[nettest] FAIL  THROUGH THE HATCH: the joiner sent no word of its hatches (%s)" % str(hw))
		fails += 1
	else:


		var b_o: int = int(_hatch_base[0]) if _hatch_base.size() > 1 else 0
		var b_s: int = int(_hatch_base[1]) if _hatch_base.size() > 1 else 0
		var okh: bool = absi(int(hw[0]) - (int(mine_h[0]) - b_o)) <= 1 and absi(int(hw[1]) - (int(mine_h[1]) - b_s)) <= 1\
		and int(hw[0]) > 0 and int(hw[2]) > 0 and int(hw[3]) == 0
		print("[nettest] %s  THROUGH THE HATCH: the joiner's lids opened %d times and shut %d (the host's %d and %d since the joiner was live, %d passages in all), its copies of the men spent %d ticks on the hatch's act, %d samples of one drawn on the storey below above the trunk; by hatch [index, side, known, opened, shut] the joiner %s, the host %s"
			%["PASS" if okh else "FAIL", int(hw[0]), int(hw[1]), int(mine_h[0]) - b_o, int(mine_h[1]) - b_s, HatchClimb.passages, 
				int(hw[2]), int(hw[3]), str(hw[4]) if (hw as Array).size() > 4 else "-", str(mine_h[4])])
		if not okh:
			fails += 1

	fails += NetDigTest.finish(game, last.get("tun_dig"))


	var entry = last.get("tun_entry")
	if not (entry is Dictionary) or (entry as Dictionary).is_empty():
		print("[nettest] SKIP  the joiner into the other side's tunnel: no built hatch of another side the joiner knew (--versus --tunneltest --noshroud, 60 s or more)")
		return fails
	var jt: int = ng.team_of_peer(2) if ng.has_method("team_of_peer") else -1
	var sent: = int(entry.get("sent", 0))
	var below: = 0
	var asked: = 0


	var dead: = 0
	var down: = 0
	var under: = 0
	var alive: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.brain == null or int(s.team) == int(entry.get("team", -1)):
			continue
		if jt >= 0 and s.team != jt:
			continue
		if s.dead:
			dead += 1
			continue
		alive += 1
		if s.downed:
			down += 1
		if s.below:
			under += 1
		if not (s.brain is SoldierBrain) or not s.brain.has_order():
			continue
		asked += 1
		if s.brain.order_at.y < TunnelNet.BELOW_Y:
			below += 1
	var ok2: bool = sent >= 2 and bool(entry.get("under", false)) and bool(entry.get("cue", false))\
	and (below >= sent or _entry_below_max >= sent)
	print("[nettest] %s  the joiner into team %d's tunnel: %d men right-clicked down its hatch (under the cursor %s, cue %s); on the host %d of that side's men held an order below the deck at once (%d of its %d ordered men at the finish; that side: %d alive, %d dead, %d down, %d below)"
		%["PASS" if ok2 else "FAIL", int(entry.get("team", -1)), sent, str(entry.get("under", false)), 
			str(entry.get("cue", false)), maxi(_entry_below_max, below), below, asked, alive, dead, down, under])
	if not ok2:
		fails += 1
	return fails
