class_name NetDigger
extends NetPart



























enum K{ARM = 45, AUTO = 49}
enum Ev{FELL = 60}

static var live: NetDigger = null
var sent_fells: = 0
var applied_fells: = 0
var _tree_hull = null
var _tree_from: = Vector3.INF
var _tree_to: = Vector3.INF
const TAIL_MS: = 1500
const SEND_MS: = 66
const AUTO_MS: = 1000
var _last_auto: = 0

static var stage: = UserArgs.args.has("--nettest-digger")


var _active: = {}
var _sent: = 0
var _t: = 6.0
var _staged: = false
var _hull = null
var _stroke: = 0
var _traps: = 0
var _last_send: = 0
var _say_t: = 0.0

var applied: = 0
var autos_seen: = 0
var _joiner_hull = null
var _seen_phases: = {}
var _click_t: = 10.0
var _clicked: = false
var _bought: = false
var _max_boom_move: = 0.0
var _boom0: = INF
var _load_seen: = 0.0
var _kind_ok: = false
var _cut0: = -1


func kinds() -> Array[int]:
	return [K.ARM, K.AUTO]


func setup(n: NetGame) -> void :
	super.setup(n)
	live = self


func event_range() -> Vector2i:
	return Vector2i(60, 63)




static func rec_fell(centre: Vector3, lead: Vector3, ahead: float) -> void :
	if live == null or live.ng == null:
		return
	live.sent_fells += 1
	live.ng.rec([Ev.FELL, centre, lead, ahead])


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	if int(ev[0]) != Ev.FELL:
		return
	var c: Vector3 = ev[1]
	var d: Vector3 = ev[2]
	b.put_float(c.x)
	b.put_float(c.z)
	b.put_float(d.x)
	b.put_float(d.z)
	b.put_float(float(ev[3]))


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	if code != Ev.FELL:
		return []
	var x: = b.get_float()
	var z: = b.get_float()
	var dx: = b.get_float()
	var dz: = b.get_float()
	var ahead: = b.get_float()
	return [code, Vector3(x, 0.0, z), Vector3(dx, 0.0, dz), ahead]


func is_world(code: int) -> bool:
	return code == Ev.FELL


func apply_event(ev: Array) -> void :
	if int(ev[0]) == Ev.FELL:
		DiggerTrees.fell(game, ev[1], ev[2], float(ev[3]), true)
		applied_fells += 1


func apply_world_silently(ev: Array) -> void :
	if int(ev[0]) == Ev.FELL:
		DiggerTrees.fell(game, ev[1], ev[2], float(ev[3]), true, true)
		applied_fells += 1


func reset_host() -> void :
	_active.clear()
	_sent = 0
	_t = 6.0
	_staged = false
	_hull = null
	_stroke = 0
	_tree_staged = false
	_tree_hull = null
	_tree_from = Vector3.INF
	_tree_to = Vector3.INF


func reset_client() -> void :
	applied = 0
	_seen_phases.clear()
	_clicked = false
	_bought = false
	_click_t = 10.0
	_boom0 = INF
	_max_boom_move = 0.0
	_load_seen = 0.0
	_kind_ok = false


func host_pack(b: StreamPeerBuffer) -> int:
	var now: = Time.get_ticks_msec()
	if now - _last_send < SEND_MS:
		return 0
	_last_send = now
	var n: = 0
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.digger_rig == null:
			continue
		var r: DiggerRig = v.digger_rig
		var id: int = ng.assign_id(v)
		if r.phase != DiggerRig.Ph.REST or r.moving():
			_active[id] = now
		elif now - int(_active.get(id, -100000)) > TAIL_MS:
			continue
		b.put_u32(id)
		b.put_u8(K.ARM)
		b.put_half(r.slew_t)
		b.put_half(r.boom_t)
		b.put_half(r.stick_t)
		b.put_half(r.bucket_t)
		b.put_u8(int(r.phase))
		b.put_u8(int(clampf(r.load_k, 0.0, 1.0) * 255.0))
		n += 1
		_sent += 1
	if DiggerWork.auto_on and now - _last_auto >= AUTO_MS:
		_last_auto = now
		for v in game.vehicles:
			if not is_instance_valid(v) or v.dead or v.digger_rig == null:
				continue
			b.put_u32(ng.assign_id(v))
			b.put_u8(K.AUTO)
			b.put_u8(1 if DiggerWork.auto_of(v) else 0)
			n += 1
	return n


func client_unpack(kind: int, id: int, _t2: int, b: StreamPeerBuffer) -> void :
	if kind == K.AUTO:
		var on: = b.get_u8() == 1
		var hv = ng.obj(id)
		if hv is Vehicle:
			DiggerWork.net_auto(hv, on)
			autos_seen += 1
		return
	if kind != K.ARM:
		return
	var q: = b.get_half()
	var a: = b.get_half()
	var s: = b.get_half()
	var k: = b.get_half()
	var ph: = b.get_u8()
	var l: = float(b.get_u8()) / 255.0
	var v = ng.obj(id)
	if v is Vehicle and v.digger_rig != null:
		v.digger_rig.net_state(q, a, s, k, ph, l)
		applied += 1
		_seen_phases[ph] = true
		_load_seen = maxf(_load_seen, l)
		if _boom0 == INF:
			_boom0 = a
		_max_boom_move = maxf(_max_boom_move, absf(a - _boom0))




func host_physics(delta: float) -> void :
	if not stage:
		return


	if _staged and not _tree_staged and is_instance_valid(_hull) and _hull.digger != null\
	and _hull.digger.state != DiggerWork.State.IDLE:
		_stage_trees()
	if _staged:
		_say_t -= delta
		if _say_t <= 0.0 and is_instance_valid(_hull) and _hull.digger != null:
			_say_t = 8.0
			var w: DiggerWork = _hull.digger
			print("[nettest] digger: the host's hull %s at %v: %s, order %v, %d bites, %d cut, %d sent, %d refused" % [_hull.name, _hull.global_position, 
				w.status_words(), w.order_key, w.bites, w.cut_sections, _sent, w._refused.size()])
		return
	_t -= delta
	if _t > 0.0 or game.trench == null:
		return
	_staged = true

	var side: int = 1 if UserArgs.args.has("--versus") else 0
	var home: Vector3 = game._home(side)
	var to_mid: = Vector3( - home.x, 0.0, - home.z).normalized()
	var flank: = Vector3( - to_mid.z, 0.0, to_mid.x)
	var at: = home + to_mid * 62.0 + flank * 34.0
	_hull = game.spawn_rts_vehicle(side, at, Vehicle.Kind.EXCAVATOR)
	var a: = at + to_mid * 10.0 - flank * 12.0
	var c: = at + to_mid * 10.0 + flank * 12.0
	_stroke = game.trench.plan_stroke(PackedVector2Array([Vector2(a.x, a.z), Vector2(c.x, c.z)]), FrontWorks.Kind.FIRE, 
		Vector2(to_mid.x, to_mid.z), side)
	print("[nettest] digger staged at %v, stroke %d of %d sections" % [at, _stroke, 
		game.trench.strokes[_stroke].spans.size() if game.trench.strokes.has(_stroke) else 0])

	if game.trench.strokes.has(_stroke):
		var st: TrenchNet.Stroke = game.trench.strokes[_stroke]
		for k in st.spans.size():
			var sec: = TrenchNet.section_key(_stroke, k)
			if game.trench.works.has(sec):
				(game.trench.works[sec].meta as Dictionary)["chosen"] = true

	if DiggerWork.lays_on and DiggerWork.auto_on:
		var ta: = at + to_mid * 4.0 - flank * 30.0
		var tb: = at + to_mid * 4.0 - flank * 14.0
		_traps = game.trench.plan_line(PackedVector2Array([Vector2(ta.x, ta.z), Vector2(tb.x, tb.z)]), TrenchNet.JOB_TRAPS, side)
		var TL = game.trench.lines.get(_traps)
		if TL != null:
			for k in TL.spans.size():
				var lk: = TrenchNet.line_key(_traps, k)
				if game.trench.works.has(lk):
					(game.trench.works[lk].meta as Dictionary)["chosen"] = true
		print("[nettest] digger: a tank-trap line %d of %d sections staked for AUTO BUILD" % [_traps, TL.spans.size() if TL != null else 0])


var _tree_staged: = false
var _tree_felled0: = 0




func _stage_trees() -> void :
	_tree_staged = true
	if not DiggerTrees.on or game.arena == null or game.arena.growth == null:
		return
	var side: int = int(_hull.team)
	var home: Vector3 = game._home(side)
	var run: Array = DiggerTrees.test_run(game, home + Vector3( - home.x, 0.0, - home.z).normalized() * 40.0, 240.0)
	if run.is_empty():
		print("[nettest] digger: no run through trees near the joiner's home on this map")
		return
	_tree_from = run[0]
	_tree_to = run[1]
	_tree_felled0 = int(game.arena.growth.hull_felled)
	_tree_hull = game.spawn_rts_vehicle(side, _tree_from, Vehicle.Kind.EXCAVATOR)
	if _tree_hull != null:
		_tree_hull.order_to(_tree_to)
	print("[nettest] digger: a second digger of side %d sent through trees, %v -> %v" % [side, _tree_from, _tree_to])



func client_physics(_rt: int) -> void :
	if not stage or game.command == null or game.trench == null:
		return
	_click_t -= get_physics_dt()
	if _click_t > 0.0:
		return
	var cl: CommandLayer = game.command
	if _clicked:
		_buy_at_base(cl)
		return
	var mine: Vehicle = null
	for v in game.vehicles:
		if is_instance_valid(v) and v.is_digger() and int(v.team) == int(game.player_team) and not v.dead:
			if mine == null or v.global_position.distance_to(_work_near(v)) < mine.global_position.distance_to(_work_near(mine)):
				mine = v
	var key: = TrenchNet.NONE
	for c: Vector2i in game.trench.works:
		if TrenchNet.is_section(c) and int(game.trench.works[c].get("team", -1)) == int(game.player_team):
			key = c
			break
	if mine == null or key == TrenchNet.NONE:
		return
	_clicked = true
	_kind_ok = int(mine.kind) == Vehicle.Kind.EXCAVATOR
	cl.selected_vehicles.clear()
	cl.selected_vehicles.append(mine)
	var sent: = cl._build_click(key)
	print("[nettest] digger: the joiner held %s and clicked the line: %s" % [mine.name, str(sent)])

	if DiggerWork.auto_on:
		_joiner_hull = mine
		print("[nettest] digger: the joiner turns AUTO BUILD on: %s" % str(cl.set_digger_auto(mine, 1)))
	_buy_at_base(cl)



func _buy_at_base(cl: CommandLayer) -> void :
	if _bought or game.supply == null:
		return
	for f in game.supply.fobs:
		if is_instance_valid(f) and int(f.team) == int(game.player_team) and f.built:
			print("[nettest] digger: the joiner buys one at %s: budget %d, price %d, %s" % [f.name, cl.budget(), int(cl.price_of(CommandLayer.Tool.EXCAVATOR)), 
				DiggerBook.error(game.supply, int(game.player_team), f)])
			cl._fob_buy_digger(f)
			_bought = true
			return


func _work_near(v: Vehicle) -> Vector3:
	return v.global_position


func get_physics_dt() -> float:
	return 1.0 / float(Engine.physics_ticks_per_second)


func test_report(r: Dictionary) -> void :
	if not stage:
		return
	var cut: = 0
	var fob_book: = 0
	if game.trench != null:
		for id: int in game.trench.strokes:
			cut += (game.trench.strokes[id] as TrenchNet.Stroke).dug_count()
	if game.supply != null:
		for f in game.supply.fobs:
			if is_instance_valid(f) and f.digger_train_t >= 0.0:
				fob_book += 1
	var diggers: = 0
	for v in game.vehicles:
		if is_instance_valid(v) and v.is_digger():
			diggers += 1
	var bases: = 0
	if game.supply != null:
		for f in game.supply.fobs:
			if is_instance_valid(f) and int(f.team) == int(game.player_team):
				bases += 1
	r["digger"] = {"applied": applied, "phases": _seen_phases.size(), "load": _load_seen, "boom": _max_boom_move, 
		"kind": _kind_ok, "clicked": _clicked, "bought": _bought, "cut": cut, "book": fob_book, "hulls": diggers, "bases": bases, 
		"autos": autos_seen, "auto": DiggerWork.auto_of(_joiner_hull), "traps": _traps_laid(), 
		"fells": applied_fells, "felled": _felled_words()}



func _felled_words() -> String:
	if game.arena == null or game.arena.growth == null:
		return ""
	var keys: PackedStringArray = game.arena.growth.hull_felled_log.duplicate()
	keys.sort()
	return "%d:%d" % [keys.size(), hash(",".join(keys))]



func _traps_laid() -> int:
	var n: = 0
	if game.trench != null:
		for id: int in game.trench.lines:
			var L: TrenchNet.Line = game.trench.lines[id]
			if L.job == TrenchNet.JOB_TRAPS:
				n += L.laid_count()
	return n


func test_finish(last: Dictionary) -> int:
	if not stage:
		return 0
	var d: Dictionary = last.get("digger", {})
	var fails: = 0
	var cut: = 0
	if game.trench != null:
		for id: int in game.trench.strokes:
			cut += (game.trench.strokes[id] as TrenchNet.Stroke).dug_count()
	var line: = func(ok: bool, words: String) -> void :
		print("[nettest] %s  digger: %s" % ["PASS" if ok else "FAIL", words])
		if not ok:
			fails += 1
	line.call(bool(d.get("kind", false)), "the joiner's copy is the excavator")
	line.call(bool(d.get("clicked", false)), "the joiner held it and clicked the line")
	line.call(int(d.get("applied", 0)) > 20, "the arm reached the joiner: %d states from the host's %d" % [int(d.get("applied", 0)), _sent])
	line.call(int(d.get("phases", 0)) >= 4, "the joiner saw it work: %d phases" % int(d.get("phases", 0)))
	line.call(float(d.get("boom", 0.0)) > 0.3, "the boom moved on the joiner: %.2f rad" % float(d.get("boom", 0.0)))
	line.call(float(d.get("load", 0.0)) > 0.5, "the bucket came up full on the joiner: %.2f" % float(d.get("load", 0.0)))
	line.call(cut > 0 and int(d.get("cut", 0)) == cut, "the line cut on both screens: host %d, joiner %d sections" % [cut, int(d.get("cut", 0))])

	if _tree_staged and _tree_from != Vector3.INF:
		var host_felled: = int(game.arena.growth.hull_felled) - _tree_felled0 if game.arena != null and game.arena.growth != null else 0
		var mine: = _felled_words()
		line.call(host_felled > 0, "TREES: the second digger pushed trees over on the host: %d, in %d pushes sent" % [host_felled, sent_fells])
		line.call(int(d.get("fells", 0)) >= sent_fells and sent_fells > 0, 
			"TREES: every push reached the joiner: %d of %d" % [int(d.get("fells", 0)), sent_fells])
		line.call(str(d.get("felled", "")) == mine and not mine.begins_with("0:"), 
			"TREES: the same trees down on both screens: host %s, joiner %s" % [mine, str(d.get("felled", ""))])
	elif _tree_staged:
		print("[nettest] note  digger: TREES: no run through trees on this map, nothing to compare")
	if DiggerWork.auto_on and DiggerWork.lays_on:

		var side: int = int(_hull.team) if is_instance_valid(_hull) else (1 if UserArgs.args.has("--versus") else 0)
		var host_auto: = false
		var by_it: = 0
		for hv in game.vehicles:
			if is_instance_valid(hv) and hv.digger != null and int(hv.team) == side:
				host_auto = host_auto or DiggerWork.auto_of(hv)
				by_it += hv.digger.laid
		line.call(host_auto, "AUTO BUILD: the joiner's switch reached the host's digger: %s" % str(host_auto))
		line.call(int(d.get("autos", 0)) > 3 and bool(d.get("auto", false)), 
			"AUTO BUILD: the joiner's card has the host's word: %d words, it reads %s" % [int(d.get("autos", 0)), str(d.get("auto", false))])
		var laid_h: = _traps_laid()
		line.call(by_it > 0 and laid_h > 0 and int(d.get("traps", -1)) == laid_h, 
			"AUTO BUILD: the digger took the sited tank traps by itself and laid them: %d pieces by it, host %d laid, joiner %d" % [by_it, 
			laid_h, int(d.get("traps", -1))])

	if int(d.get("bases", 0)) <= 0:
		print("[nettest] note  digger: no base of its side on the joiner's screen, so no base panel to buy at")
	else:
		line.call(bool(d.get("bought", false)) and (int(d.get("book", 0)) > 0 or int(d.get("hulls", 0)) >= 2), 
			"the joiner's base panel put one on the book or out: asked %s, book %d, hulls %d, its side's bases on its screen %d" % [str(d.get("bought", false)), 
				int(d.get("book", 0)), int(d.get("hulls", 0)), int(d.get("bases", 0))])
	return fails
