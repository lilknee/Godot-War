class_name NetMortarSmokeTest
extends RefCounted


















static var on: = UserArgs.args.has("--nettest-mortarsmoke")
const START: = 50.0

const AHEAD: = 100.0
const HALF: = 14.0


static var _t: = 0.0
static var _staged: = false
static var _br: SoldierBrain = null
static var _mt: MortarTeam = null
static var _team: = 0
static var _missions0: = 0
static var _taken_t: = -1.0
static var _n: = 0
static var _fired0: = 0
static var _out0: = 0
static var _clouds0: = 0
static var _fired: = -1
static var _out: = -1
static var _clouds: = -1

static var _ct: = 0.0
static var _step: = 0
static var _seen: = {"found": false, "fire_ready": false, "offered": false, "pressed": false, "sent": false, 
	"laying": false, "marks": 0, "mid_off": -1.0, "rounds_seen": 0, "clouds": 0}
static var _jmt: MortarTeam = null
static var _at: = Vector3.INF
static var _bombs: = {}
static var _smokes0: Array = []



static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	if not _staged:
		if _t < START - 4.0:
			return
		_staged = true
		_team = 1 if UserArgs.args.has("--versus") else 0
		var home: Vector3 = game._home(_team)
		var inward: = - Vector3(home.x, 0.0, home.z).normalized()


		var on_front: bool = game.get("campaign") != null
		_br = game.spawn_rts_infantry(_team, game._free_spot(home + inward * (-40.0 if on_front else 40.0)), 
			SoldierClass.Kind.MORTAR)
		print("[nettest] host: mortarsmoke: a mortar pair put down for side %d: %s" % [_team, "yes" if _br != null else "NO"])
		return
	if _mt == null:
		if _br == null or not is_instance_valid(_br) or not is_instance_valid(_br.body):
			return
		_mt = MortarTeam.of_man(_br.body)
		if _mt == null:
			return

		_mt.auto_enabled = false
		if CampaignUnit.forces_of(_team) > 1:
			for m in [_mt.no1, _mt.no2]:
				if m != null and is_instance_valid(m):
					m.force = 1
		_missions0 = _mt.smoke_missions
		print("[nettest] host: mortarsmoke: the pair at (%.0f, %.0f), %d rounds" % [
			_mt.no1.global_position.x, _mt.no1.global_position.z, _mt.rounds])
		return
	if not is_instance_valid(_mt):
		return
	if _taken_t < 0.0 and _mt.smoke_missions > _missions0:
		_taken_t = _t
		_n = _mt.owed
		_fired0 = _mt.fired
		_out0 = MortarSmoke.rounds_out
		_clouds0 = MortarSmoke.clouds
		print("[nettest] host: mortarsmoke: the joiner's SMOKE SCREEN taken at %.1f s: %d rounds, %.0f m wide" % [
			_t, _n, _mt.sheaf * 2.0])


	if _taken_t >= 0.0 and _fired < 0 and _n > 0 and _t - _taken_t >= 8.0\
	and (MortarSmoke.clouds - _clouds0 >= _n or _t - _taken_t >= 60.0):
		_fired = _mt.fired - _fired0
		_out = MortarSmoke.rounds_out - _out0
		_clouds = MortarSmoke.clouds - _clouds0
		print("[nettest] host: mortarsmoke: %.0f s on: %d fired, %d of them smoke, %d clouds seated" % [_t - _taken_t, _fired, _out, _clouds])



static func client_tick(game: Node, delta: float) -> void :
	_ct += delta
	var cl = game.command
	if cl == null or cl.spectating:
		return
	if _step == 2:
		for c in game.get_children():
			if c is MortarBomb and (c as MortarBomb).smoke and (c as MortarBomb).net_cosmetic:
				_bombs[c.get_instance_id()] = true
	match _step:
		0:
			if _ct < START + 6.0:
				return
			for t in game.mortars:
				if t is MortarTeam and is_instance_valid(t) and int(t.team) == int(game.player_team)\
				and t.no1 != null and is_instance_valid(t.no1) and t.rounds > 0 and t.no1.brain != null:
					_jmt = t
					break
			if _jmt == null:
				if _ct > START + 40.0:
					print("[nettest] child: mortarsmoke: no mortar pair of ours on this screen")
					_step = 99
				return
			_seen.found = true
			_step = 1
		1:
			if not is_instance_valid(_jmt) or not is_instance_valid(_jmt.no1):
				_step = 99
				return
			cl.select_units([_jmt.no1.brain], [], false)
			_seen.fire_ready = bool((cl.fire_card() as Dictionary).get("ok", false))
			var sc: Dictionary = cl.smoke_card()
			_seen.offered = String(sc.get("word", "")) == "SMOKE SCREEN" and bool(sc.get("ok", false))
			_seen.pressed = cl.smoke_card_press() and cl._aim_smoke
			if _seen.pressed:
				var home: Vector3 = game._home(int(game.player_team))
				var inward: = - Vector3(home.x, 0.0, home.z).normalized()
				_at = game._free_spot(_jmt.gun_position() + inward * AHEAD)
				cl._aim_radius = HALF
				_smokes0 = game.smokes.duplicate()
				cl._commit_fire_mission(_at)
				_seen.sent = cl._aiming == null
			print("[nettest] child: mortarsmoke: FIRE MISSION ready %s, SMOKE SCREEN offered %s, pressed %s, sent %s" % [
				str(_seen.fire_ready), str(_seen.offered), str(_seen.pressed), str(_seen.sent)])
			_ct = START + 100.0
			_step = 2 if _seen.sent else 3
		2:
			if not bool(_seen.laying) and is_instance_valid(_jmt) and _jmt.laying_smoke():
				_seen.laying = true
				_seen.marks = _jmt.smoke_marks.size()

				var mid: = Vector3.ZERO
				for m in _jmt.smoke_marks:
					mid += m
				mid /= maxf(float(_jmt.smoke_marks.size()), 1.0)
				_seen.mid_off = Vector2(mid.x - _at.x, mid.z - _at.z).length() if _jmt.smoke_marks.size() > 0 else -1.0
			if _ct < START + 130.0:
				return
			var n: = 0
			for c in game.smokes:
				if is_instance_valid(c) and c.live and not _smokes0.has(c) and not (c is BlastSmoke)\
				and Vector2(c.seat.x - _at.x, c.seat.z - _at.z).length() < HALF + MortarSmoke.SCATTER + 8.0:
					n += 1


			if n < int(_seen.marks) and _ct < START + 160.0:
				return
			_seen.clouds = n
			_seen.rounds_seen = _bombs.size()
			print("[nettest] child: mortarsmoke: LAYING seen %s with %d marks (the middle %.1f m off), %d smoke rounds seen, %d clouds" % [
				str(_seen.laying), int(_seen.marks), float(_seen.mid_off), int(_seen.rounds_seen), n])
			_step = 3


static func report(_game: Node, r: Dictionary) -> void :
	if not on:
		return
	r["mortarsmoke"] = _seen.duplicate()
	r["mortarsmoke"]["step"] = _step


static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var d = last.get("mortarsmoke")
	if not (d is Dictionary) or int(d.get("step", 0)) < 3:
		print("[nettest] SKIP  THE MORTAR'S SMOKE: the stage did not finish (%s) -- a longer --nettest=" % str(d))
		return 0
	var fails: = 0
	fails += _check(bool(d.found), "THE MORTAR'S SMOKE: the joiner's mortar pair on its screen")
	fails += _check(bool(d.fire_ready), "...held, its FIRE MISSION strip reads ready (the stand-in has its men's brains)")
	fails += _check(bool(d.offered) and bool(d.pressed), "...SMOKE SCREEN's strip offered, and pressed its circle is up")
	fails += _check(bool(d.sent) and _taken_t >= 0.0, 
		"...the circle given, the host laid the screen (%s)" % ("at %.1f s" % _taken_t if _taken_t >= 0.0 else "never"))
	fails += _check(_n > 0 and _out == _n and _fired == _out, 
		"...on the host %d smoke rounds and no high explosive (%d fired, %d smoke)" % [_n, _fired, _out])
	fails += _check(bool(d.laying) and int(d.marks) == _n and float(d.mid_off) >= 0.0 and float(d.mid_off) < 1.5, 
		"...the joiner's card said LAYING, with the host's %d marks (%d, the middle %.1f m off its circle)" % [
			_n, int(d.marks), float(d.mid_off)])
	fails += _check(int(d.rounds_seen) >= _n, "...the joiner saw the smoke rounds fly (%d of %d)" % [int(d.rounds_seen), _n])
	fails += _check(_clouds == _n and int(d.clouds) == _clouds, 
		"...and as many clouds stand on the joiner's screen as the host seated (%d; the host %d)" % [int(d.clouds), _clouds])
	return fails


static func _check(ok: bool, what: String) -> int:
	print("[nettest] %s  %s" % ["PASS" if ok else "FAIL", what])
	return 0 if ok else 1
