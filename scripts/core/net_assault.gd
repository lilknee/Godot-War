class_name NetAssault
extends NetPart




































const KIND_STATE: = 80
const EVERY_MS: = 400
const KEEP_MS: = 2000
const MAX: = 48

const NONE: = 255

var _sent_at: = -1000000
var _sent_sig: = "[]"

var _sums: Array = []

var _told: = {}
var _t_states: = 0
var _t_sum: = 0
var _t_rows: = 0

var _asked_id: = 0
var _asked_pick: = -1
var _live_ms: = 0


const CLICK_1_MS: = 47000
const CLICK_2_MS: = 54000
const CLICK_READ_MS: = 4500
var _clicks: Array = [[0, Vector3.INF, -1, 0], [0, Vector3.INF, -1, 0]]
var _click_step: = 0
var _click_id: = 0





const CLICK_REACH: = 250.0
static var click_far_on: bool = UserArgs.args.has("--nettest-click")

var _click_far: = -1.0

var _h_named: = {}
var _h_struck: = {}



const DEFAULT_MS: = 60000
const DEFAULT_WAIT_MS: = 2500
var _dm: Array = [0, false, false, false]
var _dm_step: = 0
var _dm_ms: = 0


func kinds() -> Array[int]:
	return [KIND_STATE]


func reset_host() -> void :
	_sent_at = -1000000
	_sent_sig = "[]"
	_sums.clear()
	_h_named.clear()
	_h_struck.clear()


func reset_client() -> void :
	_told.clear()
	_t_states = 0
	_t_sum = 0
	_t_rows = 0
	_asked_id = 0
	_asked_pick = -1
	_live_ms = 0
	_clicks = [[0, Vector3.INF, -1, 0], [0, Vector3.INF, -1, 0]]
	_click_step = 0
	_click_id = 0
	_click_far = -1.0
	_dm = [0, false, false, false]
	_dm_step = 0
	_dm_ms = 0


func _on() -> bool:
	return Squad.ASSAULT_PLAY.on and game != null



func _rows() -> Array:
	var out: Array = []
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.assault == null:
			continue
		var ap = sq.assault

		if not ap.active() and (int(ap.pick) == 0 or not ap.picked):
			continue
		var id: int = ng.id_of(sq)
		if id == 0:
			continue
		out.append([id, int(ap.pick), int(ap.play) if ap.active() else NONE, int(ap.phase)])
		if out.size() >= MAX:
			break
	return out


static func _sum(rows: Array) -> int:
	var s: = 0
	for r: Array in rows:
		s = (s * 31 + int(r[0]) * 7 + int(r[1]) * 131 + int(r[2]) * 17 + int(r[3])) & 1073741823
	return s


func host_pack(b: StreamPeerBuffer) -> int:
	if not _on():
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS:
		return 0
	var rows: = _rows()
	var sig: = str(rows)
	if sig == _sent_sig and (rows.is_empty() or now - _sent_at < KEEP_MS):
		return 0
	_sent_sig = sig
	_sent_at = now
	_sums.append(_sum(rows))
	if _sums.size() > 40:
		_sums.pop_front()
	b.put_u32(0)
	b.put_u8(KIND_STATE)
	b.put_u8(rows.size())
	for r: Array in rows:
		b.put_u32(int(r[0]))
		b.put_u8(int(r[1]))
		b.put_u8(int(r[2]))
		b.put_u8(int(r[3]))
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var n: = b.get_u8()
	var seen: = {}
	var rows: Array = []
	for i in n:
		var id: = b.get_u32()
		var pick: = b.get_u8()
		var shown: = b.get_u8()
		var phase: = b.get_u8()
		rows.append([id, pick, shown, phase])
		seen[id] = true
		_tell(id, pick, shown, phase)

	for id in _told:
		if not seen.has(id):
			_tell(int(id), 0, NONE, 0)
	_told = seen
	_t_states += 1
	_t_sum = _sum(rows)
	_t_rows = n


func _tell(id: int, pick: int, shown: int, phase: int) -> void :
	var sq = ng.obj(id)
	if not (sq is Squad):
		return
	if sq.assault == null:
		sq.assault = Squad.ASSAULT_PLAY.new(sq)
	var ap = sq.assault
	if Time.get_ticks_msec() >= int(ap.pick_hold_ms):
		ap.pick = clampi(pick, 0, Squad.ASSAULT_PLAY.NAME.size() - 1)
	if shown == NONE:
		ap.phase = 0
	else:
		ap.play = clampi(shown, 0, Squad.ASSAULT_PLAY.NAME.size() - 1)
		ap.phase = clampi(phase, 0, Squad.ASSAULT_PLAY.PHASE_NAME.size() - 1)




func client_physics(_rt: int) -> void :
	if not _on() or not ng.test_running() or game.command == null:
		return
	var now: = Time.get_ticks_msec()
	if _live_ms == 0:
		_live_ms = now
	if _asked_pick >= 0:
		_test_clicks(now - _live_ms)
		_test_default(now - _live_ms)
		return
	if now - _live_ms < 20000:
		return
	for sq in game.squads:
		if not is_instance_valid(sq) or int(sq.team) != int(game.command.team) or sq.members.is_empty():
			continue
		var id: int = ng.id_of(sq)
		if id == 0:
			continue
		if game.command.set_assault_play(sq, Squad.ASSAULT_PLAY.Play.PINCER):
			_asked_id = id
			_asked_pick = Squad.ASSAULT_PLAY.Play.PINCER
		return





func _own_squad():
	if ng.command == null:
		return null
	for sq in ng.command._joiner_squads():
		if sq is Squad and is_instance_valid(sq) and not sq.alive().is_empty():
			return sq
	return null



func _test_clicks(up: int) -> void :
	if not CommandLayer.attack_shows_on or _click_step >= 5:
		return
	var cl = game.command
	var sq = _own_squad()
	if sq == null or cl.spectating:
		return
	match _click_step:
		0:


			if up >= CLICK_1_MS - 3000:
				var near: Array = _nearest_foe(sq)
				if near[0] == null or (float(near[1]) > CLICK_REACH and not click_far_on):
					_click_far = float(near[1]) if near[0] != null else 1000000000.0
					_click_step = 5
					return
				cl.set_assault_play(sq, Squad.ASSAULT_PLAY.Play.PINCER)
				_click_step = 1
		1:
			if up >= CLICK_1_MS and _click(0, sq):
				_click_step = 2
		2:
			if _read(0, sq):

				cl.set_assault_play(sq, Squad.ASSAULT_PLAY.Play.DEFAULT)
				_click_step = 3
		3:
			if up >= CLICK_2_MS and _click(1, sq):
				_click_step = 4
		4:
			if _read(1, sq):
				_click_step = 5




func _test_default(up: int) -> void :
	if _dm_step >= 3 or up < DEFAULT_MS:
		return
	var cl = game.command
	var sq = _own_squad()
	if sq == null or cl.spectating:
		return
	var now: = Time.get_ticks_msec()
	match _dm_step:
		0:

			if cl.set_standing(sq, StandingOrder.Kind.ATTACK):
				_dm_ms = now
				_dm_step = 1
		1:
			if now - _dm_ms >= DEFAULT_WAIT_MS:

				_dm[1] = now >= int(sq.standing_until) and int(sq.standing) == StandingOrder.Kind.ATTACK
				cl.set_assault_play(sq, Squad.ASSAULT_PLAY.Play.DEFAULT)
				_dm[2] = int(sq.standing) == StandingOrder.Kind.MOVE
				_dm[0] = now
				_dm_ms = now
				_dm_step = 2
		2:
			if now - _dm_ms >= DEFAULT_WAIT_MS:
				_dm[3] = now >= int(sq.standing_until) and int(sq.standing) == StandingOrder.Kind.MOVE
				_dm_step = 3



func _nearest_foe(sq) -> Array:
	var cl = game.command
	var from: Vector3 = sq.centre()
	var best: Soldier = null
	var best_d: = INF
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.downed or int(s.team) == int(cl.team):
			continue
		var d: float = s.global_position.distance_squared_to(from)
		if d < best_d:
			best_d = d
			best = s
	return [best, sqrt(best_d) if best != null else INF]



func _click(i: int, sq) -> bool:
	var cl = game.command
	var near: Array = _nearest_foe(sq)
	var best: Soldier = near[0]
	var best_d: float = float(near[1]) * float(near[1])
	if best == null:
		return false

	cl.select_squad(sq, false, false)
	if cl.held_squads().is_empty():
		return false
	_click_id = ng.id_of(sq)
	var c: Array = _clicks[i]
	c[0] = Time.get_ticks_msec()
	c[1] = Vector3(best.global_position.x, 0.0, best.global_position.z)
	cl._attack_click(best)
	print("[nettest] child: THE CLICK'S ATTACK %d: squad %d held (%d squads), the click on a man of theirs %.0f m off, its pick %s" % [
		i + 1, int(sq.callsign), cl.held_squads().size(), sqrt(best_d), 
		Squad.ASSAULT_PLAY.NAME[int(sq.assault.pick)] if sq.assault != null else "none"])
	return true




func _read(i: int, sq) -> bool:
	var c: Array = _clicks[i]
	if Time.get_ticks_msec() - int(c[0]) < CLICK_READ_MS:
		return false
	var at: Vector3 = c[1]
	var n: = 0
	var men: = 0
	for m in sq.alive():
		men += 1
		var a: Vector3 = CommandLayer.attack_goal_of(m)
		if a != Vector3.INF and Vector2(a.x - at.x, a.z - at.z).length() < 12.0:
			n += 1
	c[2] = n
	c[3] = men
	return true




func host_physics(_delta: float) -> void :
	if not _on() or not ng.test_running():
		return
	for sq in game.squads:
		if not is_instance_valid(sq) or not sq.formed:
			continue
		var fo = sq.field_order
		if fo != null and fo.kind == FieldOrder.Kind.ATTACK and fo.named != null:
			_h_named[ng.id_of(sq)] = true
		elif fo == null and sq.struck_at != Vector3.INF and sq.cmd == Squad.Cmd.ASSAULT\
		and sq.cmd_at.distance_squared_to(sq.struck_at) < 1.0:
			_h_struck[ng.id_of(sq)] = true


func test_report(r: Dictionary) -> void :
	r["as_clicks"] = [[int(_clicks[0][0]), int(_clicks[0][2]), int(_clicks[0][3])], 
		[int(_clicks[1][0]), int(_clicks[1][2]), int(_clicks[1][3])]]
	r["as_click_id"] = _click_id
	r["as_click_far"] = _click_far
	r["as_states"] = _t_states
	r["as_sum"] = _t_sum
	r["as_rows"] = _t_rows
	r["as_asked_id"] = _asked_id
	r["as_asked_pick"] = _asked_pick
	r["as_default"] = [int(_dm[0]), bool(_dm[1]), bool(_dm[2]), bool(_dm[3])]


func test_finish(last: Dictionary) -> int:
	if not _on():
		return 0
	var fails: = 0
	var states: = int(last.get("as_states", 0))
	var sent: = _sums.size()


	var ok: bool = (sent == 0 and states == 0) or (states > 0 and _sums.has(int(last.get("as_sum", -1))))
	print("[nettest] %s THE ASSAULT PLAYS: the joiner's cards read the host's plays (%d lists sent, %d read, %d squads in the last)"
		%["PASS" if ok else "FAIL", sent, states, int(last.get("as_rows", 0))])
	if not ok:
		fails += 1
	var aid: = int(last.get("as_asked_id", 0))
	var want: = int(last.get("as_asked_pick", -1))
	if want >= 0:
		var sq = ng.obj(aid)
		var got: int = int(sq.assault.pick) if sq is Squad and sq.assault != null else -1
		var ok2: = got == want
		print("[nettest] %s THE ASSAULT PLAYS: the joiner's pick is the host's squad's (asked %s, the host has %s)"
			%["PASS" if ok2 else "FAIL", Squad.ASSAULT_PLAY.NAME[want], 
				Squad.ASSAULT_PLAY.NAME[got] if got >= 0 else "none"])
		if not ok2:
			fails += 1
	else:
		print("[nettest] PASS THE ASSAULT PLAYS: the joiner made no pick (no squad of its own in the test)")
	return fails + _finish_clicks(last) + _finish_default(last)



func _finish_default(last: Dictionary) -> int:
	var d: Array = last.get("as_default", [])
	if d.size() < 4 or int(d[0]) == 0:
		print("[nettest] SKIP  THE ASSAULT PLAYS: DEFAULT back to the plain move not reached (its pick is %d s into the match: --nettest=80 reaches it)" % ((DEFAULT_MS + DEFAULT_WAIT_MS) / 1000))
		return 0
	var ok: bool = bool(d[1]) and bool(d[2]) and bool(d[3])
	print("[nettest] %s  THE ASSAULT PLAYS: DEFAULT ASSAULT picked by the joiner puts its squad back on the plain MOVE (on ATTACK MOVE by the host's word before: %s; MOVE on its own card at once: %s; MOVE by the host's word after: %s)" % [
		"PASS" if ok else "FAIL", str(bool(d[1])), str(bool(d[2])), str(bool(d[3]))])
	return 0 if ok else 1




func _finish_clicks(last: Dictionary) -> int:
	var aid: = int(last.get("as_click_id", 0))
	var cs: Array = last.get("as_clicks", [])
	if cs.size() < 2 or int(cs[0][0]) == 0:
		var far: = float(last.get("as_click_far", -1.0))
		if far >= 0.0:
			print("[nettest] SKIP  THE CLICK'S ATTACK: nobody of theirs within %d m of the joiner's squad to click (the nearest %s; --nettest-click makes the stage anyway)" % [
				int(CLICK_REACH), ("%d m off" % int(far)) if far < 100000000.0 else "nowhere"])
		else:
			print("[nettest] SKIP  THE CLICK'S ATTACK: not reached (its first click is %d s into the match: --nettest=70 reaches it)" % (CLICK_1_MS / 1000))
		return 0
	var fails: = 0
	var lines: = [
		[_h_named.has(aid), "the joiner's click on a man with a formation picked is the order ATTACK MOVE is on the host, naming him"], 
		[int(cs[0][1]) > 0 and int(cs[0][1]) == int(cs[0][2]), "...and its men's red lines are on its screen (%d of %d)" % [int(cs[0][1]), int(cs[0][2])]], 
	]
	if int(cs[1][0]) != 0:
		lines.append([_h_struck.has(aid), "back on DEFAULT ASSAULT its click is the click's own assault on the host"])
		lines.append([int(cs[1][1]) > 0 and int(cs[1][1]) == int(cs[1][2]), "...and its men's red lines are on its screen (%d of %d)" % [int(cs[1][1]), int(cs[1][2])]])
	else:
		print("[nettest] SKIP  THE CLICK'S ATTACK: its second click not reached")
	for l in lines:
		print("[nettest] %s  THE CLICK'S ATTACK: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
