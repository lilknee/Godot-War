class_name NetCeaseTest
extends RefCounted













static var on: = UserArgs.args.has("--nettest-cease")
const START: = 50.0


static var _t: = 0.0
static var _staged: = false
static var _bat: Vehicle = null
static var _ceases0: = 0
static var _ceased_t: = -1.0
static var _rounds_at: = -1
static var _rounds_after: = -1
static var _standing_after: = true

static var _ct: = 0.0
static var _step: = 0
static var _seen: = {"found": false, "standing": false, "offered": false, "asked": false, "cleared": false}
static var _v: Vehicle = null



static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	if not _staged:
		if _t < START - 4.0:
			return
		_staged = true
		var team: = 1 if UserArgs.args.has("--versus") else 0
		var home: Vector3 = game._home(team)
		var inward: = - Vector3(home.x, 0.0, home.z).normalized()
		var none: Array[Vector3] = []
		_bat = game.spawn_rts_vehicle(team, game._free_vehicle_spot(home + inward * 50.0, none), Vehicle.Kind.GRAD)
		if _bat == null or _bat.launcher == null:
			print("[nettest] host: cease: no battery could be put down for side %d" % team)
			return
		if CampaignUnit.forces_of(team) > 1:
			_bat.force = 1
		_bat.hp = 100000.0
		var l: GradLauncher = _bat.launcher
		var at: = Vector3.INF
		for d in [260.0, 340.0, 200.0, 450.0, 600.0]:
			var p: Vector3 = _bat.global_position + inward * d
			if l.refusal(p) == "":
				at = p
				break
		var took: = at != Vector3.INF and l.fire_mission(at, 40.0, 0, true)
		_ceases0 = int(game.command.ceases) if game.command != null else 0
		print("[nettest] host: cease: a %s for side %d at (%.0f, %.0f), its standing mission %s" % [
			Vehicle.KIND_NAME[_bat.kind], team, _bat.global_position.x, _bat.global_position.z, "given" if took else "REFUSED"])
		return
	if _bat == null or not is_instance_valid(_bat) or _bat.launcher == null or game.command == null:
		return
	var l: GradLauncher = _bat.launcher
	if _ceased_t < 0.0 and int(game.command.ceases) > _ceases0:
		_ceased_t = _t
		_rounds_at = int(l.rounds)
		print("[nettest] host: cease: the joiner's CEASE FIRE taken at %.1f s: standing %s, owed %d, %d rounds" % [
			_t, str(l.standing()), l.owed, l.rounds])
	if _ceased_t >= 0.0 and _rounds_after < 0 and _t - _ceased_t >= 15.0:
		_rounds_after = int(l.rounds)
		_standing_after = l.standing()



static func client_tick(game: Node, delta: float) -> void :
	_ct += delta
	var cl = game.command
	if cl == null or cl.spectating:
		return
	match _step:
		0:
			if _ct < START + 6.0:
				return
			for v in game.vehicles:
				if is_instance_valid(v) and not v.dead and int(v.team) == int(game.player_team) and v.launcher is GradLauncher\
				and not (v.launcher is TosLauncher) and v.launcher.standing():
					_v = v
					break
			if _v == null:
				if _ct > START + 40.0:
					print("[nettest] child: cease: no battery of ours standing on a circle")
					_step = 99
				return
			_seen.found = true
			_seen.standing = true
			_step = 1
		1:
			if not is_instance_valid(_v):
				_step = 99
				return
			cl.select_units([], [_v], false)
			var card: Dictionary = cl.fire_card()
			_seen.offered = bool(card.get("cease", false))
			_seen.asked = cl.fire_card_cease()
			_ct = START + 100.0
			_step = 2
		2:
			if _ct < START + 108.0:
				return
			_seen.cleared = is_instance_valid(_v) and _v.launcher != null and not _v.launcher.standing()
			_step = 3


static func report(_game: Node, r: Dictionary) -> void :
	if not on:
		return
	r["cease"] = _seen.duplicate()
	r["cease"]["step"] = _step


static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var d = last.get("cease")
	if not (d is Dictionary) or int(d.get("step", 0)) < 3:
		print("[nettest] SKIP  CEASE FIRE: the stage did not finish (%s) -- a longer --nettest=" % str(d))
		return 0
	var fails: = 0
	fails += _check(bool(d.found) and bool(d.standing), "CEASE FIRE: the joiner's battery standing on its circle, on its screen")
	fails += _check(bool(d.offered), "...its strip offers CEASE FIRE")
	fails += _check(bool(d.asked) and _ceased_t >= 0.0, "...pressed, the host took it (%s)" % ("at %.1f s" % _ceased_t if _ceased_t >= 0.0 else "never"))
	fails += _check(_rounds_after >= 0 and not _standing_after and _rounds_after >= _rounds_at, 
		"...on the host the mission is over and nothing more fired in 15 s (%d rounds then, %d after, standing %s)" % [
			_rounds_at, _rounds_after, str(_standing_after)])
	fails += _check(bool(d.cleared), "...and the joiner saw its circle go")
	return fails


static func _check(ok: bool, what: String) -> int:
	print("[nettest] %s  %s" % ["PASS" if ok else "FAIL", what])
	return 0 if ok else 1
