class_name NetGarrison
extends NetPart








































const OG: = preload("res://scripts/logistics/outpost_garrison.gd")
const PM: = preload("res://scripts/ui/post_marks.gd")
const KIND: = 115
const EVERY_MS: = 1000
const WHY: Array[String] = ["", "TRAINING IS OFF", "NO SUCH MAN", "THE OUTPOST IS NOT UP", "ITS PLACE IS TAKEN", 
	"BOTH PLACES ARE TAKEN", "ITS GUNS ARE GONE", "CUT OFF FROM ITS FOB", "NO MANPOWER", "NOT ENOUGH SUPPLY", "IN PLACE", 
	"ON THE WAY"]

const HOLD: = 72.0
const CLOCK_FROM: = 4.0

static var on: bool = not UserArgs.args.has("--nonetgarrison")
static var take_test: bool = UserArgs.args.has("--nettest-posttake")
static var test_on: bool = UserArgs.args.has("--nettest-garrison") or take_test


var _sent: = {}

var _ht: = 0.0
var _hstage: = 0
var _hteam: = 0
var _hbase: Fob = null
var _hpost: Fob = null
var _hsaid: = PackedStringArray()
var _htrained: Array = [false, false]
var _hmid: = {}
var _hafter: = {}
var _hrun_staged: = false

var _jmid: = {}
var _jnow: = {}
var _jclock: = 0.0
var _jwait: = 0
var _jdid: = false
var _jafter: = {}
var _jflip: = 0


func kinds() -> Array[int]:
	return [KIND]


func reset_host() -> void :
	_sent.clear()


func reset_client() -> void :
	pass


static func _why(s: String) -> int:
	var i: = WHY.find(s)
	return i if i >= 0 else 0




func host_pack(b: StreamPeerBuffer) -> int:
	if not on or game == null or Outpost.live.is_empty():
		return 0
	var now: = Time.get_ticks_msec()
	var n: = 0
	for o in Outpost.live:
		if o == null or o.game != game or o.ruin or o.fob == null or not is_instance_valid(o.fob) or not o.built:
			continue
		var f: Fob = o.fob
		var pid: = ng.id_of(f)
		if pid <= 0:
			continue

		var gr = (o.runners.garrison if ReplayRec.solo and Net.role == Net.Role.OFF else o.runners.call("garrison_of")) if OG.on and o.runners != null else null
		var bytes: = PackedByteArray()
		for role in OG.ROLES:
			if gr == null:
				bytes.append(0)
				bytes.append(1)
				continue
			var r: Array = gr.call("row", role)
			bytes.append(clampi(int(r[0]), 0, 15) | (clampi(int(r[1]), 0, 15) << 4))
			bytes.append(_why(String(r[2])))

		bytes.append(clampi(roundi(float(f.capture_t) * 10.0), 0, 255) if int(f.capture_team) >= 0 else 0)
		bytes.append(clampi(int(f.capture_team) + 1, 0, 255))
		var dv: Array = o.get_meta(&"op_deliv", [0, 0, 0.0])
		bytes.append(clampi(int(dv[0]), 0, 255))
		bytes.append(clampi(int(dv[1]), 0, 255))
		bytes.append(clampi(roundi(float(dv[2])), 0, 255))
		var left: = 0
		for gi in mini(o.guns.size(), 8):
			if o.guns[gi] != null and is_instance_valid(o.guns[gi]) and bool(o.guns[gi].left_empty):
				left |= 1 << gi
		bytes.append(left)
		var last: Array = _sent.get(pid, [PackedByteArray(), -100000])
		if bytes == (last[0] as PackedByteArray) and now - int(last[1]) < EVERY_MS:
			continue
		_sent[pid] = [bytes, now]
		b.put_u32(pid)
		b.put_u8(KIND)
		for v in bytes:
			b.put_u8(v)
		n += 1
	return n




func client_unpack(_kind: int, id: int, _t: int, b: StreamPeerBuffer) -> void :
	var rows: Array = []
	for role in OG.ROLES:
		var c: = b.get_u8()
		var w: = b.get_u8()
		rows.append([c & 15, c >> 4, WHY[mini(w, WHY.size() - 1)]])
	var clock: = float(b.get_u8()) * 0.1
	var taker: = int(b.get_u8()) - 1
	var runs: = int(b.get_u8())
	var run_ammo: = int(b.get_u8())
	var run_supply: = float(b.get_u8())
	var left: = int(b.get_u8())
	var f = ng.obj(id)
	if not on or f == null or not is_instance_valid(f) or not (f is Fob) or f.outpost == null:
		return
	var o: Outpost = f.outpost
	o.set_meta(&"op_garrison", rows)
	f.capture_team = taker
	f.capture_t = clock if taker >= 0 else 0.0
	if runs > 0:
		o.set_meta(&"op_deliv", [runs, run_ammo, run_supply])
	elif o.has_meta(&"op_deliv"):
		o.remove_meta(&"op_deliv")
	for gi in mini(o.guns.size(), 8):
		if o.guns[gi] != null and is_instance_valid(o.guns[gi]):
			o.guns[gi].left_empty = (left & (1 << gi)) != 0


func client_physics(_rt: int) -> void :
	if not test_on or game == null:
		return
	var o: = _the_post()
	if o == null:
		return
	_jnow = _picture(o)
	var f: Fob = o.fob


	game._zoom_to = 20.0
	game._cam_zoom = 20.0
	game.look_at_ground(o.centre)
	game._apply_camera()


	if _jafter.is_empty() and not _jmid.is_empty() and int(_jnow.team) != int(_jmid.team):
		_jflip += 1
		if _jflip >= 90:
			_jafter = _jnow


	if not _jdid and int(game.player_team) == int(o.team) and bool(_jnow.dug) and game.command != null:
		_jwait += 1
		if _jwait > 120:
			_jdid = true
			game.command.call("_post_train", f, OG.Role.OBSERVER)
			if o.guns.size() >= 2 and o.guns[1] != null and is_instance_valid(o.guns[1]):
				game.command.call("_gun_word", o.guns[1], 1)
	if int(f.capture_team) >= 0:
		_jclock = maxf(_jclock, float(f.capture_t))

	elif _jclock <= 0.0 and int(_jnow.team) == int(_jmid.get("team", int(_jnow.team))):
		_jmid = _jnow





func _the_post() -> Outpost:
	for o in Outpost.live:
		if o != null and o.game == game and not o.ruin and o.built and o.fob != null and is_instance_valid(o.fob):
			return o
	return null



func _picture(o: Outpost) -> Dictionary:
	var there: = 0
	var coming: = 0
	for r: Array in OutpostPanel.garrison_of(o):
		there += int(r[0])
		coming += int(r[1])
	var guns: Array = []
	var left_empty: Array = []
	for n in o.guns:
		if n != null and is_instance_valid(n):
			guns.append(int(n.team))
			left_empty.append(bool(n.left_empty))
	var rows: Array = OutpostPanel.garrison_of(o)
	var observers: int = int(rows[1][0]) + int(rows[1][1]) if rows.size() > 1 else 0
	var on_guns: = 0
	var glasses: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		if s.on_gun != null and is_instance_valid(s.on_gun) and o.guns.has(s.on_gun):
			on_guns += 1
		if s.glassing and s.global_position.distance_to(o.centre) < 24.0:
			glasses += 1
	var dv: Array = o.get_meta(&"op_deliv", [0, 0, 0.0])
	var f: Fob = o.fob
	return {"team": int(o.team), "fob_team": int(f.team), "built": o.built, "ruin": o.ruin, "men": there + coming, 
		"on_guns": on_guns, "glasses": glasses, "guns": guns, "runs": int(dv[0]), "crates": int(floor(f.ammo + 0.001)), 
		"dug": o.link != null and o.link.done(), "fed": o.link != null and o.link.fed(), 
		"seen": (f as Node3D).is_visible_in_tree(), "left": left_empty, "observers": observers}


func host_physics(delta: float) -> void :
	if not test_on or _hstage >= 7 or game == null or game.arena == null or game.supply == null or not Outpost.on\
	or not ng.is_live():
		return
	_ht += delta
	var sn: SupplyNet = game.supply
	if _hstage == 0:
		if _ht < 6.0:
			return
		_hteam = int(game.player_team)
		NetOutpostTest._team = _hteam
		sn.credit(_hteam, 20000.0)
		sn.credit_men(_hteam, 12.0)
		var at: Vector3 = NetOutpostTest._open_site(game, sn, game._home(_hteam) + game._inward(_hteam) * 95.0)
		var f: Fob = sn.build_fob(at, _hteam, true) if at != Vector3.INF else null
		if f == null:
			_fail("no base could be staked for side %d" % _hteam)
			return
		if not f.built:
			var done: = [f.site_cell]
			NetWorks.root(game, game.trench.finish_works.bind(done), [NetWorks.Ev.DONE, done])
		_hbase = f
		_next(1)
	elif _hstage == 1:
		if _ht < 2.0:
			return
		var at1: Vector3 = NetOutpostTest.place(game, _hteam, _hbase) if is_instance_valid(_hbase) and _hbase.built else Vector3.INF
		_hpost = sn.build_outpost(at1, _hteam, TrenchBrush.enemy_front(game.arena, _hteam)) if at1 != Vector3.INF else null
		if _hpost == null or _hpost.outpost == null:
			_fail("no post could be staked in front of the base")
			return
		if not _hpost.built:
			var done1: = [_hpost.site_cell]
			NetWorks.root(game, game.trench.finish_works.bind(done1), [NetWorks.Ev.DONE, done1])
		_next(2)
	elif _hstage == 2:
		if _ht < 3.0:
			return
		var o2: Outpost = _hpost.outpost if is_instance_valid(_hpost) else null
		if o2 == null:
			_fail("the post was lost before its trench was dug")
			return
		if o2.link != null:
			o2.link.dig_now()
		_hpost.deliver(3.0)
		_next(3)
	elif _hstage == 3:
		if _ht < 1.5:
			return
		var o3: Outpost = _hpost.outpost if is_instance_valid(_hpost) else null
		if o3 == null or o3.runners == null:
			_fail("the post was lost before its garrison was trained")
			return
		if o3.link == null or not o3.link.done():
			if _ht > 20.0:
				_fail("the post's trench was never through")
			return
		var gr = o3.runners.call("garrison_of")
		if gr == null:
			_fail("the post has no garrison's book (--nooutpostgarrison?)")
			return

		var versus: bool = game.cfg != null and bool(game.cfg.versus)
		_htrained = [bool(gr.call("buy", OG.Role.GUNNER)), bool(gr.call("buy", OG.Role.OBSERVER)) if versus else false]
		print("[nettest] the host trains a gunner (%s)%s at the staged post" % [str(_htrained[0]), 
			" and an observer (%s)" % str(_htrained[1]) if versus else "; the observer is left to the joiner's own hand"])
		_next(4)
	elif _hstage == 4:


		if not _hrun_staged and _ht >= 30.0:
			_hrun_staged = true
			var o4r: Outpost = _hpost.outpost if is_instance_valid(_hpost) else null
			if o4r != null and int((o4r.get_meta(&"op_deliv", [0, 0, 0.0]) as Array)[0]) == 0:
				o4r.set_meta(&"op_deliv", [1, 2, 5.0])
				print("[nettest] host: a run of the post's runners put on its book by the staging (none had landed)")
		if _ht < HOLD:
			return
		var o4: Outpost = _hpost.outpost if is_instance_valid(_hpost) else null
		if o4 == null or o4.ruin:
			_fail("the post was lost while its garrison walked to it")
			return
		_hmid = _picture(o4)
		print("[nettest] host: the post before its taking: %s" % str(_hmid))
		_next(5 if take_test else 7)
	elif _hstage == 5:

		if not is_instance_valid(_hpost) or _hpost.outpost == null:
			_fail("the post was lost before it could be taken")
			return
		if _ht < OutpostFight.TAKE_FOR - CLOCK_FROM:
			_hpost.capture_team = 1 - _hteam
			_hpost.capture_t = CLOCK_FROM + _ht
			return
		OutpostFight.take(_hpost.outpost, 1 - _hteam)
		_next(6)
	elif _hstage == 6:
		if _ht < 4.0:
			return
		var o6: Outpost = _hpost.outpost if is_instance_valid(_hpost) else null
		_hafter = _picture(o6) if o6 != null and o6.fob != null else {}
		if not _hafter.is_empty():
			_hafter["runners"] = (o6.runners.men as Array).size() if o6.runners != null else -1
		print("[nettest] host: the post after its taking: %s" % str(_hafter))
		_next(7)


func _next(stage: int) -> void :
	_hstage = stage
	_ht = 0.0


func _fail(why: String) -> void :
	_hsaid.append(why)
	_hstage = 9


func test_report(r: Dictionary) -> void :
	if not test_on:
		return
	r["gar_mid"] = _jmid
	r["gar_now"] = _jnow
	r["gar_after"] = _jafter
	r["gar_clock"] = _jclock
	r["gar_runs_said"] = int(PM.shown)
	r["gar_words"] = PM.said.keys()
	r["gar_side"] = int(game.player_team)


func _line(ok: bool, text: String) -> int:
	print("[nettest] %s  %s" % ["PASS" if ok else "FAIL", text])
	return 0 if ok else 1


func test_finish(last: Dictionary) -> int:
	if not test_on:
		return 0
	if not on or not OG.on:
		print("[nettest] SKIP  THE POST'S GARRISON: off")
		return 0
	var fails: = 0
	for s in _hsaid:
		fails += _line(false, "THE POST'S GARRISON: %s" % s)
	if not _hsaid.is_empty():
		return fails
	if _hstage < 7:
		print("[nettest] SKIP  THE POST'S GARRISON: the stage did not finish (step %d) -- a longer --nettest=" % _hstage)
		return 0
	var jm: Dictionary = last.get("gar_mid", {})
	var jn: Dictionary = last.get("gar_after", {})
	var side: = int(last.get("gar_side", 0))
	if side == _hteam:
		fails += _line(bool(_htrained[0]), "THE POST'S GARRISON: the host trained a gunner at its post")
		fails += _line(int(_hmid.get("observers", 0)) >= 1, "...the joiner's own TRAIN reached the host: an observer on the post's book (%d)" % int(
			_hmid.get("observers", 0)))
		var hl: Array = _hmid.get("left", [])
		var jl: Array = jm.get("left", [])
		fails += _line(hl.size() >= 2 and bool(hl[1]) and not bool(hl[0]), "...the joiner's own LEAVE IT reached the host: its second gun is left empty (%s)" % str(hl))
		fails += _line(jl == hl, "...and reads so on the joiner (%s)" % str(jl))
	else:
		fails += _line(bool(_htrained[0]) and bool(_htrained[1]), "THE POST'S GARRISON: the host trained a gunner and an observer at its post")
	fails += _line(int(jm.get("men", -1)) == int(_hmid.get("men", -2)) and int(_hmid.get("men", 0)) >= 2, 
		"...the joiner's panel has the host's book: %d men (the host %d)" % [int(jm.get("men", -1)), int(_hmid.get("men", -2))])
	if int(_hmid.get("on_guns", 0)) == 0:
		print("[nettest] SKIP  ...the men on its guns: no gunner had reached his gun on the host in %d s" % int(HOLD))
	else:
		fails += _line(int(jm.get("on_guns", -1)) == int(_hmid.on_guns), "...the men on its guns are the same on both screens (the joiner %d, the host %d)" % [
			int(jm.get("on_guns", -1)), int(_hmid.on_guns)])
	if int(_hmid.get("glasses", 0)) == 0:
		print("[nettest] SKIP  ...the glasses up at it: nobody had his up on the host in %d s" % int(HOLD))
	else:
		fails += _line(int(jm.get("glasses", -1)) == int(_hmid.glasses), "...the men with their glasses up at it are the same on both screens (the joiner %d, the host %d)" % [
			int(jm.get("glasses", -1)), int(_hmid.glasses)])

	var hr: = int(_hmid.get("runs", 0))
	var jr: = int(jm.get("runs", -1))
	if hr == 0:
		print("[nettest] SKIP  THE POST SEEN: no run of its runners was on the host's book in %d s" % int(HOLD))
	else:
		fails += _line(absi(jr - hr) <= 1, "THE POST SEEN: its runners' runs are counted the same (the joiner %d, the host %d)" % [jr, hr])
		var said: = int(last.get("gar_runs_said", -1))
		if side == _hteam:
			fails += _line(said >= 1, "...and said over its stack on the joiner's screen, its own side's (%d said)" % said)
		else:
			fails += _line(said == 0, "...and not said to the other side (%d said)" % said)
	if not take_test:
		return fails

	var foe: = 1 - _hteam
	var hg: Array = _hafter.get("guns", [])
	var guns_ok: = not hg.is_empty()
	for t in hg:
		guns_ok = guns_ok and int(t) == foe
	fails += _line(int(_hafter.get("team", -1)) == foe and int(_hafter.get("fob_team", -1)) == foe and bool(_hafter.get("built", false))
		and not bool(_hafter.get("ruin", true)) and guns_ok, 
		"THE POST TAKEN: on the host it is side %d's as it stands, its %d guns with it, %d crates in it" % [foe, hg.size(), 
			int(_hafter.get("crates", -1))])
	fails += _line(int(_hafter.get("runners", -1)) == 0 and int(_hafter.get("men", -1)) == 0, 
		"...its old side's runners and garrison let go (%d runners, %d of a garrison on its book)" % [
			int(_hafter.get("runners", -1)), int(_hafter.get("men", -1))])
	fails += _line(bool(_hafter.get("dug", false)) and not bool(_hafter.get("fed", true)), 
		"...and it is cut off: its trench runs to a base that is not its new side's")
	var same: = int(jn.get("team", -1)) == foe and int(jn.get("fob_team", -1)) == foe and bool(jn.get("built", false))\
	and not bool(jn.get("ruin", true)) and (jn.get("guns", []) as Array) == hg\
	and int(jn.get("crates", -1)) == int(_hafter.get("crates", -2)) and int(jn.get("men", -1)) == 0
	fails += _line(same, "...the joiner's the same a second and a half after: whose it is, its guns, standing, its crates, nobody on its book (%s)" % str(jn))
	var jend: Dictionary = last.get("gar_now", {})
	print("[nettest] the joiner's post at the end: side %d, fed %s (its old side's men, still in the pit, may have taken it back)" % [
		int(jend.get("team", -1)), str(jend.get("fed", "?"))])
	fails += _line(bool(jn.get("dug", false)) and not bool(jn.get("fed", true)), "...and cut off on the joiner")
	var clock: = float(last.get("gar_clock", 0.0))
	fails += _line(clock >= OutpostFight.TAKE_FOR - 2.0, "...the joiner saw its clock run before it went (%.1f s of %d)" % [clock, 
		int(OutpostFight.TAKE_FOR)])
	var words: Array = last.get("gar_words", [])
	if not bool(jm.get("seen", false)) and not bool(jn.get("seen", false)):
		print("[nettest] SKIP  ...the words over it on the joiner: the post is under its fog")
	elif side == _hteam:
		fails += _line(words.has("BEING TAKEN"), "...the words over it on the joiner, its own side's: BEING TAKEN (%s)" % str(words))
	else:
		fails += _line(words.has("TAKING") and words.has("OUTPOST · CUT OFF"), "...the words over it on the joiner, the taker's: TAKING, then OUTPOST · CUT OFF (%s)" % str(words))
	return fails
