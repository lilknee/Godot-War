class_name RtsIed
extends RefCounted

























static var enabled: = not UserArgs.args.has("--noaiied")

const BAND_NEAR: = 22.0
const BAND_FAR: = 80.0

const SPREAD: = 11.0

const PLANT_REACH: = 24.0

const WIRE: = 5.0

const FIRE_R: = Ied.LETHAL * 0.75
const HULL_R: = 9.0
const SEEN_S: = 1.6
const FIRE_MEN: = 2

const OWN_PAD: = 5.0

const RETRY_S: = 12.0


const STALE_S: = 120.0


static var stats: = {}
static var _next: = {}

static var _staked_at: = {}
static var _rng: = RandomNumberGenerator.new()


static func _stat(team: int, k: String, n: = 1) -> void :
	var st: Dictionary = stats.get(team, {})
	st[k] = int(st.get(k, 0)) + n
	stats[team] = st



static func lays(team: int) -> bool:
	return enabled and IedField.enabled and Game.faction_of(team) == Faction.Kind.REBELS



static func answer(cmd, team: int, hold: float) -> bool:
	if cmd == null or cmd.game == null or not lays(team):
		return false
	var fired: = fire(cmd, team)
	_tend(cmd, team)
	var laid: = _lay(cmd, team, hold)
	return fired > 0 or laid



static func _tend(cmd, team: int) -> void :
	var f: = IedField.of(cmd.game)
	var tn = cmd.game.get("trench")
	if f == null or tn == null or f.pending.is_empty():
		return
	var now: = float(SimClock.ms()) * 0.001
	for id in f.pending.keys():
		var e: Dictionary = f.pending[id]
		if int(e.team) != team:
			continue
		var t0: = float(_staked_at.get(id, now))
		_staked_at[id] = t0
		var c: Vector2i = e.cell
		if not tn.works.has(c):
			continue
		var w: Dictionary = tn.works[c]
		var done: = float(w.get("done", 0.0))
		if done <= 0.0 and now - t0 > STALE_S:
			tn.unplan(c)
			IedField.unstake(cmd.game, int(id))
			cmd.net.credit(team, RtsSettings.cost(CommandLayer.Tool.IED))
			_staked_at.erase(id)
			_stat(team, "taken back")
			continue



static func fire(cmd, team: int) -> int:
	var f: = IedField.of(cmd.game)
	if f == null or f.bombs.is_empty():
		return 0
	var pic = cmd._pic(team)
	if pic == null:
		return 0
	var now: float = pic._now() if pic.has_method("_now") else float(SimClock.ms()) * 0.001
	var n: = 0
	for b in f.bombs.values():
		var bi: = b as Ied
		if bi == null or bi.blown or bi.team != team or bi.fuse >= 0.0:
			continue
		var c: = bi.centre()
		var men: = 0
		for id in pic.contacts:
			var k: Dictionary = pic.contacts[id]
			var e = k.get("enemy")
			if e == null or not is_instance_valid(e) or e.dead or now - float(k.time) > SEEN_S:
				continue
			if (k.pos as Vector3).distance_to(c) < FIRE_R:
				men += 1
		var hull: = false
		for hid in pic.hulls:
			var h: Dictionary = pic.hulls[hid]
			var v = h.get("v")
			if v == null or not is_instance_valid(v) or v.dead or bool(h.get("heli", false))\
			or now - float(h.get("when", -1000000000.0)) > SEEN_S or int(h.get("team", team)) == team:
				continue
			if (h.at as Vector3).distance_to(c) < HULL_R:
				hull = true
				break
		if men < FIRE_MEN and not hull:
			continue
		if not spares_own(cmd.game, team, c):
			continue
		if IedField.detonate(cmd.game, bi.id, team):
			n += 1
			_stat(team, "fired")
			if IedField.log_on:
				print("[ied] the general of side %d fires #%d on %s" % [team, bi.id, 
					"a hull" if hull else "%d men" % men])
	return n



static func spares_own(g, team: int, c: Vector3) -> bool:
	var r: = Ied.LETHAL + OWN_PAD
	for s in g.near(c, r):
		if s == null or not is_instance_valid(s) or s.dead or int(s.team) != team:
			continue
		if s.has_method("stowed") and s.stowed():
			continue
		if (s.global_position - c).length() < r:
			return false
	return true


static func _lay(cmd, team: int, hold: float) -> bool:
	var now: = float(SimClock.ms()) * 0.001
	if now < float(_next.get(team, 0.0)):
		return false
	var s: = RtsSettings.i()
	var most: = int(s.ai_ied_max)
	if most <= 0:
		return false
	var f: = IedField.of(cmd.game)
	var standing: = 0
	if f != null:
		for b in f.bombs.values():
			if (b as Ied).team == team and not (b as Ied).blown:
				standing += 1
		for e: Dictionary in f.pending.values():
			if int(e.team) == team:
				standing += 1
	if standing >= most:
		return false
	var cost: = RtsSettings.cost(CommandLayer.Tool.IED)
	if cmd.net.balance(team) - cost < hold:
		return false
	var spot: = spot_for(cmd, team)
	if spot.is_empty():
		_next[team] = now + RETRY_S
		_stat(team, "no ground")
		return false
	if not cmd.net.spend(team, cost):
		return false
	_rng.seed = hash([team, int(now * 10.0), standing])
	var at: Vector3 = spot.at
	var look: = IedLooks.pick(cmd.game, at, _rng)
	var id: = IedField.stake(cmd.game, team, at, spot.to, look, _rng.randf_range( - PI, PI))
	if id < 0:
		cmd.net.credit(team, cost)
		_next[team] = now + RETRY_S
		_stat(team, "refused")
		return false
	_next[team] = now + float(s.ai_ied_every)
	_stat(team, "staked")
	return true



static func spot_for(cmd, team: int) -> Dictionary:
	var g = cmd.game
	var base = cmd.forward_hub(team) if cmd.has_method("forward_hub") else null
	if base == null or not is_instance_valid(base):
		for fb in cmd.net.fobs:
			if is_instance_valid(fb) and int(fb.team) == team and fb.built:
				base = fb
				break
	if base == null:
		return {}
	var home: Vector3 = base.global_position
	var cands: Array = []
	var pic = cmd._pic(team)
	if cmd.ground != null and pic != null:
		var corr: Dictionary = cmd.ground.corridors(team, base, pic)
		var cells: Dictionary = corr.get("cells", {})
		var hull: Dictionary = corr.get("hull", {})
		for c in cells:
			var w: Vector3 = cmd.ground._centre(c)
			var d: = Vector2(w.x - home.x, w.z - home.z).length()
			if d < BAND_NEAR or d > BAND_FAR:
				continue
			cands.append({"at": w, "n": float(cells[c]) * (2.0 if hull.has(c) else 1.0)})
		cands.sort_custom( func(a, b): return float(a.n) > float(b.n))
	if cands.is_empty():

		var foe: = RtsFoe.pick(g, team)
		var their: Vector3 = g._home(foe) if g.has_method("_home") else Vector3.ZERO
		var out: = Vector3(their.x - home.x, 0.0, their.z - home.z)
		if out.length_squared() < 1.0:
			return {}
		out = out.normalized()
		for k in 9:
			var turn: = (float(k) - 4.0) * 0.16
			for r in [34.0, 48.0, 62.0]:
				cands.append({"at": home + out.rotated(Vector3.UP, turn) * float(r), "n": 0.0})
	var f: = IedField.of(g)
	for e: Dictionary in cands:
		var at: Vector3 = e.at
		at.y = 0.0
		if f != null and _near_own(f, team, at):
			continue
		if not _man_near(g, team, at):
			continue

		var to_base: = Vector3(home.x - at.x, 0.0, home.z - at.z)
		if to_base.length_squared() < 0.01:
			continue
		var across: = Vector3( - to_base.z, 0.0, to_base.x).normalized()
		for side in [1.0, -1.0]:
			var to: = at + across * WIRE * float(side)
			if IedField.place_error(g, at, to, team) == "":
				return {"at": at, "to": to}
	return {}


static func _near_own(f, team: int, at: Vector3) -> bool:
	for b in f.bombs.values():
		if (b as Ied).team == team and (b as Ied).global_position_or_at().distance_to(at) < SPREAD:
			return true
	for e: Dictionary in f.pending.values():
		if int(e.team) == team and (e.at as Vector3).distance_to(at) < SPREAD:
			return true
	return false





static func _man_near(g, team: int, at: Vector3) -> bool:
	for s in g.near(at, PLANT_REACH):
		if not IedField._idle_hand(s, team, true):
			continue
		if (s.global_position - at).length() < PLANT_REACH:
			return true
	return false



static func mind(team: int) -> String:
	var st: Dictionary = stats.get(team, {})
	if st.is_empty():
		return ""
	return "ied=%d/%d" % [int(st.get("staked", 0)), int(st.get("fired", 0))]
