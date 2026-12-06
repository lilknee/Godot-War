extends RefCounted






















static var on: = UserArgs.args.has("--nettest-blindtake") or UserArgs.args.has("--nettest-blindtake=3")


static var three: = UserArgs.args.has("--nettest-blindtake=3")
const BB: = preload("res://scripts/units/blind_body.gd")
const BT: = preload("res://scripts/units/blind_take.gd")


const START: = 50.0

const SPELL: = Vector2(4.0, 5.0)
const SPELLS: = 3
const SETTLE: = 3.0
const NAMES: = ["A, knelt in Kubold's set", "B, knelt", "C, stood", "D, round his right", "E, round his left (mirrored)"]


static var _t: = 0.0
static var _men: Array = []
static var _staged: = false

static var _host: = {}




static var _j: = {}
static var _prev: = {}



static func host_tick(game: Node, delta: float) -> void :
	if not BT.enabled or not BT.ready():
		return
	_t += delta
	if _t < START:
		return
	if not _staged:
		_staged = true
		_stage(game)
	var now: = _t - START
	for i in _men.size():
		var b: SoldierBrain = _men[i]
		if not is_instance_valid(b) or b.body == null or b.body.dead:
			continue
		var s: Soldier = b.body
		var fwd: = - s.global_transform.basis.z
		fwd.y = 0.0
		fwd = fwd.normalized()
		s.crouch_target = 0.0 if i == 2 else BB.KNEEL_STANCE
		s.blind_aim = s.global_position + fwd * 30.0 + Vector3.UP * 1.4
		var right: = Basis.looking_at(fwd, Vector3.UP).x
		var crest: = s.global_position + fwd * 0.6 + Vector3.UP * 0.98
		if i == 0 and s.cover_body != null:
			if not s.cover_body.mine:
				s.cover_body.deal_as(true)
			s.cover_body.say(1, false, 1.0, s.global_position, - fwd, Vector3.INF, crest)

		var ts: = now - SETTLE - 1.0 * float(i)
		var k: = int(floorf(ts / (SPELL.x + SPELL.y))) if ts >= 0.0 else -1
		var want: = ts >= 0.0 and k < SPELLS and fposmod(ts, SPELL.x + SPELL.y) < SPELL.x
		if i == 0 and s.blind_fire and not want and not s.reloading:
			s.ammo = mini(s.ammo, 2)
			s.start_reload()
		var was: = s.blind_fire


		if i >= 3:
			if want:
				s.set_lean(right if i == 3 else - right, SoldierBrain.TREE_BLIND_LEAN)
			else:
				s.set_lean(Vector3.ZERO, 0.0)
		s.blind_fire = want
		var rec: Dictionary = _host[i]
		var ng = game.get("net_game")
		if ng != null and int(rec.id) == 0:
			rec.id = int(ng.id_of(s))
		if want and not was:
			(rec.spells as Dictionary)[s.blind_spells] = [BB.set_for(BB._who(s), s.blind_spells), BB.wants_upper(s), 
				s._blind_started_msec, s.blind_side, s.blind_left]
		if s.ammo < 8:
			s.ammo = s.cls.mag_size



static func _stage(game: Node) -> void :
	var team: = int(game.player_team)
	var near: = Vector3.INF
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and not s.downed and int(s.team) == team and s.carrier == null:
			near = s.global_position
			break
	if near == Vector3.INF:
		print("[nettest] blindtake: no man of the host's to stage beside")
		return
	for i in (3 if three else NAMES.size()):
		var at: = near + Vector3(6.0 + 1.5 * float(i), 0.0, 6.0)
		var b: SoldierBrain = game.spawn_rts_infantry(team, at, SoldierClass.Kind.RIFLEMAN)
		if b == null or b.body == null:
			continue
		b.suspended = true
		b.body.hp = 100000.0
		b.body.halt()
		_host[_men.size()] = {"id": 0, "spells": {}}
		_men.append(b)
	print("[nettest] blindtake: %d riflemen of the host's staged at %s (A in Kubold's set: %s)" % [_men.size(), 
		str(near.snappedf(0.1)), str( not _men.is_empty() and (_men[0] as SoldierBrain).body.cover_body != null)])



static func client_tick(game: Node) -> void :
	var ng = game.get("net_game")
	if ng == null:
		return
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var nm: = str(ng.id_of(s))
		var b: = s.blind_body as BlindBody
		var firing: bool = s.blind_fire
		if not firing and not _j.has(nm):
			continue
		if not _j.has(nm):
			_j[nm] = {"fire": 0, "drew": 0, "knelt": 0, "upper": 0, "sets": {}, "started": {}, "over": 0, "back": 0, "out": 0, 
				"side": 0, "mirror": 0}
		var r: Dictionary = _j[nm]
		var act_on: bool = b != null and b.act != BB.Act.NONE
		if firing:
			r.fire = int(r.fire) + 1
			if act_on:
				r.drew = int(r.drew) + 1
				if b.upper:
					r.upper = int(r.upper) + 1
				else:
					r.knelt = int(r.knelt) + 1
				(r.sets as Dictionary)[s.blind_spells] = b.set_n

				if BB._side_of(s):
					r.side = int(r.side) + 1
				if b.mirror:
					r.mirror = int(r.mirror) + 1
			(r.started as Dictionary)[s.blind_spells] = s._blind_started_msec - NetSoldier.ms_shift



		var over_now: = false
		if act_on and b.hides_set() and s._tree != null:
			var km: Variant = s._tree.get(&"parameters/kmix/blend_amount")
			over_now = km != null and float(km) > 0.02
		if over_now and bool(_prev.get(nm, {}).get("over", false)):
			r.over = int(r.over) + 1

		var was: Dictionary = _prev.get(nm, {"act": false, "cover": 0.0})
		var cov: float = s._pose.cover_take_w if s._pose != null else 0.0
		if bool(was.act) and not act_on and s.reloading:
			r.back = int(r.back) + 1
		if not bool(was.act) and act_on and float(was.cover) > 0.3:
			r.out = int(r.out) + 1
		_prev[nm] = {"act": act_on, "cover": cov, "over": over_now}


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["blindtake"] = _j.duplicate(true)



static func finish(last: Dictionary, game: Node) -> int:
	if not on:
		return 0
	if not BT.enabled:
		print("[nettest] SKIP  THE BLIND FIRE TAKE: --blindtake is not on")
		return 0
	if _host.is_empty():
		print("[nettest] SKIP  THE BLIND FIRE TAKE: nothing staged -- a longer --nettest= (the stage is %d s after live)" % int(START))
		return 0
	var j: Dictionary = last.get("blindtake", {})
	var fails: = 0
	var drew_all: = true
	var drew_s: = ""
	var stance_ok: = true
	var stance_s: = ""
	var sets_n: = 0
	var sets_ok: = 0
	var start_worst: = 0
	var start_n: = 0
	var over: = 0
	var back: = 0
	var out: = 0
	var side_lines: = []
	for role in _host.keys():
		var h: Dictionary = _host[role]
		var r: Dictionary = j.get(str(int(h.id)), {})
		var fire: = int(r.get("fire", 0))
		var drew: = int(r.get("drew", 0))
		var share: = float(drew) / float(maxi(fire, 1))
		drew_all = drew_all and fire > 0 and share >= 0.7
		drew_s += "%s %d/%d; " % [String(NAMES[role]).get_slice(",", 0), drew, fire]
		var up_host: bool = int(role) == 2
		var up_j: = int(r.get("upper", 0)) > int(r.get("knelt", 0))
		stance_ok = stance_ok and drew > 0 and up_j == up_host
		stance_s += "%s %s; " % [String(NAMES[role]).get_slice(",", 0), "stood" if up_j else "knelt"]
		var hs: Dictionary = h.spells
		var js: Dictionary = r.get("sets", {})
		var jst: Dictionary = r.get("started", {})
		for n in hs.keys():
			var hrec: Array = hs[n]
			sets_n += 1
			if js.has(n) and int(js[n]) == int(hrec[0]):
				sets_ok += 1
			if jst.has(n):
				start_n += 1
				start_worst = maxi(start_worst, absi(int(jst[n]) - int(hrec[2])))
		over += int(r.get("over", 0))

		if int(role) >= 3:
			var left_host: bool = int(role) == 4
			var host_ok: = not hs.is_empty()
			for n in hs.keys():
				var hrec2: Array = hs[n]
				host_ok = host_ok and hrec2.size() > 4 and bool(hrec2[3]) and bool(hrec2[4]) == left_host
			var side_j: = int(r.get("side", 0))
			var mir_j: = int(r.get("mirror", 0))
			var drawn_ok: bool = drew > 0 and float(side_j) >= 0.7 * float(drew)\
			and (float(mir_j) >= 0.7 * float(drew) if left_host else float(mir_j) <= 0.1 * float(drew))
			side_lines.append([host_ok and drawn_ok, 
				"...%s: the host's spells round the side (%s hand), the joiner drew %d of %d frames round it, %d mirrored" % [
				String(NAMES[role]).get_slice(",", 0), "left" if left_host else "right", side_j, drew, mir_j]])
		if int(role) == 0:
			back = int(r.get("back", 0))
			out = int(r.get("out", 0))
	var a_set: bool = not _men.is_empty() and is_instance_valid(_men[0]) and (_men[0] as SoldierBrain).body.cover_body != null
	var lines: = [
		[drew_all, "the joiner drew the take on every staged man while he fired blind (frames drawn of frames firing: %s)" % drew_s], 
		[stance_ok, "...knelt and stood as on the host (%s)" % stance_s], 
		[sets_n > 0 and sets_ok == sets_n, "...the same of the take's two sets dealt each spell (%d of %d spells)" % [sets_ok, sets_n]], 
		[start_n > 0 and start_worst <= 60, "...each spell's start the host's, in the host's clock (%d spells, the worst %d ms off)" % [start_n, start_worst]], 
		[over == 0, "...Kubold's set never drawn over the take on the joiner (%d frames)" % over], 
	]
	lines.append_array(side_lines)
	if a_set:
		lines.append([back >= 1 and out >= 1, 
			"...A handed to the set's own reload and taken back out of it on the joiner (%d hand-backs, %d hand-ins out of the set)" % [back, out]])
	else:
		print("[nettest] SKIP  THE BLIND FIRE TAKE: A was not dealt Kubold's set (`--coverset`), no hand-back to check")
	for l in lines:
		print("[nettest] %s  THE BLIND FIRE TAKE: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
