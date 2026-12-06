class_name HighCommandPosts
extends RefCounted










































const LOW: = 2
const LOW_AGAIN: = 5
const FULL_AGAIN: = 6
const EMPTY_AGAIN: = 2

const DRY_ROOM: = 2


static var _posts: = {}

static var _seen: = {}

static var raised: = {}


static func reset() -> void :
	_posts.clear()
	_seen.clear()



static func watch(g: Node, now: int, warm: bool) -> void :
	if not Outpost.on or g == null:
		return
	var sides: Array = HighCommand._sides(g)
	var fog: bool = StrikeEyes.required(g)
	var live: = {}
	for o in Outpost.live:
		if o == null or o.game != g:
			continue
		var id: int = o.get_instance_id()
		live[id] = true
		var s: Dictionary = _posts.get(id, {})
		if s.is_empty():
			s = _fresh(o)
			_posts[id] = s

			if warm and not o.ruin and not o.built:
				_raise(o, o.team, HighCommand.PostNews.GOING_UP)
		else:
			_look(o, s, now, sides)
		if not o.ruin:
			_watch_seen(g, o, id, sides, warm, fog)
	for id in _posts.keys():
		if not live.has(id):
			_posts.erase(id)
			_seen.erase(id)



static func _fresh(o: Outpost) -> Dictionary:
	var s: = {"team": o.team, "first": o.team, "built": o.built, "ruin": o.ruin, "hit_at": - HighCommand.HIT_AGAIN_MS, 
		"taken_at": - HighCommand.TAKEN_AGAIN_MS, "theirs_at": - HighCommand.TAKEN_AGAIN_MS}
	_rebase(o, s)
	return s



static func _rebase(o: Outpost, s: Dictionary) -> void :
	var f: Fob = o.fob if o.fob != null and is_instance_valid(o.fob) else null
	s.hp = f.hp if f != null else 0.0
	s.stamp = _stamp(f)
	s.through = o.link != null and o.link.through
	s.antenna = o.antenna_down
	s.block_up = _block_up(o)
	s.taking = false
	s.taking_told = false
	s.fed = _fed(o)
	s.cut_told = not s.fed
	var n: = _crates(o)
	s.full_armed = n < Outpost.MAX_CRATES
	s.low_armed = n > LOW
	s.empty_armed = n > 0
	s.dry_armed = true
	var r: = o.runners
	s.book = r.get_instance_id() if r != null else 0
	s.lost = r.lost if r != null else 0
	s.made = r.made if r != null else 0
	s.had_men = r != null and r.count() > 0
	s.none_told = false
	var m = r.medics if r != null else null
	s.medics_made = int(m.get("made")) if m != null else 0
	s.posted = {}
	var gr = r.garrison if r != null else null
	if gr != null:
		for u in gr.get("units"):
			if u != null and bool(u.get("posted")):
				s.posted[u.get_instance_id()] = true


static func _look(o: Outpost, s: Dictionary, now: int, sides: Array) -> void :
	var N: = HighCommand.PostNews

	if o.ruin:
		if not bool(s.ruin):
			s.ruin = true
			if o.destroyed and bool(s.built):
				_raise(o, int(s.team), N.LOST)
				for t in sides:
					if t != int(s.team):
						_raise(o, t, N.THEIRS_LOST)
		return

	if o.team != int(s.team):
		var old: = int(s.team)
		s.team = o.team
		_rebase(o, s)
		s.built = o.built
		_raise(o, old, N.TAKEN)
		if o.team == int(s.first):
			_raise(o, o.team, N.RETAKEN)
			if not bool(s.fed):
				_raise(o, o.team, N.CUT)
		else:
			_raise(o, o.team, N.CAPTURED)
			_raise(o, o.team, N.CAPTURED_LINKED if bool(s.fed) else N.CAPTURED_CUT)

		var by: Dictionary = _seen.get(o.get_instance_id(), {})
		by[old] = true
		_seen[o.get_instance_id()] = by
		return
	var team: = o.team
	var f: Fob = o.fob if o.fob != null and is_instance_valid(o.fob) else null

	var through: bool = o.link != null and o.link.through
	if through and not bool(s.through):
		_raise(o, team, N.DUG)
	s.through = through

	if o.built and not bool(s.built):
		s.built = true
		_raise(o, team, N.UP)
		var n0: = _crates(o)
		s.full_armed = n0 < Outpost.MAX_CRATES
		s.low_armed = n0 > LOW
		s.empty_armed = n0 > 0
		s.fed = _fed(o)
		s.cut_told = not bool(s.fed)
	if f != null and o.built:
		_look_fight(o, f, s, now)
		_look_link(o, s)
		_look_stock(o, s)
	_look_men(o, s)



static func _look_fight(o: Outpost, f: Fob, s: Dictionary, now: int) -> void :
	var N: = HighCommand.PostNews
	var team: = o.team
	var stamp: = _stamp(f)
	if (f.hp < float(s.hp) - HighCommand.HP_STEP or stamp > int(s.stamp)) and now - int(s.hit_at) >= HighCommand.HIT_AGAIN_MS:
		_raise(o, team, N.HIT)
		s.hit_at = now
	s.hp = f.hp
	s.stamp = stamp
	if o.antenna_down and not bool(s.antenna):
		_raise(o, team, N.DAMAGED)
	s.antenna = o.antenna_down
	var up: = _block_up(o)
	if bool(s.block_up) and not up and o.block != null and is_instance_valid(o.block) and o.block.blown:
		_raise(o, team, N.BLOCK_BLOWN)
	s.block_up = up
	var by: int = f.capture_team
	var taking: bool = by >= 0 and by != team and f.capture_t > 0.0
	if taking and not bool(s.taking):
		s.taking_told = false
		if now - int(s.taken_at) >= HighCommand.TAKEN_AGAIN_MS:
			_raise(o, team, N.TAKING)
			s.taken_at = now
			s.taking_told = true
		if now - int(s.theirs_at) >= HighCommand.TAKEN_AGAIN_MS:
			_raise(o, by, N.TAKING_THEIRS)
			s.theirs_at = now
	elif not taking and bool(s.taking) and bool(s.taking_told):
		_raise(o, team, N.HELD)
		s.taking_told = false
	s.taking = taking



static func _look_link(o: Outpost, s: Dictionary) -> void :
	var N: = HighCommand.PostNews
	var fed: = _fed(o)
	if bool(s.fed) and not fed and not bool(s.cut_told):
		_raise(o, o.team, N.CUT)
		s.cut_told = true
	elif fed and not bool(s.fed) and bool(s.cut_told):
		_raise(o, o.team, N.RELINKED if o.team == int(s.first) else N.CAPTURED_LINKED)
		s.cut_told = false
	s.fed = fed



static func _look_stock(o: Outpost, s: Dictionary) -> void :
	var N: = HighCommand.PostNews
	var n: = _crates(o)
	if n <= 0 and bool(s.empty_armed):
		_raise(o, o.team, N.EMPTY)
		s.empty_armed = false
		s.low_armed = false
	elif n <= LOW and bool(s.low_armed):
		_raise(o, o.team, N.LOW)
		s.low_armed = false
	elif n >= Outpost.MAX_CRATES and bool(s.full_armed):
		_raise(o, o.team, N.FULL)
		s.full_armed = false
	if n >= EMPTY_AGAIN:
		s.empty_armed = true
	if n >= LOW_AGAIN:
		s.low_armed = true
	if n <= Outpost.MAX_CRATES - FULL_AGAIN:
		s.full_armed = true

	var r: = o.runners
	var base: Fob = o.link.to if o.link != null and o.link.to != null and is_instance_valid(o.link.to) else null
	if r == null or base == null or base.outpost != null or not bool(s.fed) or not bool(s.through):
		return
	var spare: = int(floor(base.ammo - OutpostRunners.KEEP_BASE + 0.001))
	var room: = Outpost.MAX_CRATES - n
	if spare <= 0 and room >= DRY_ROOM and not r.men.is_empty() and bool(s.dry_armed):
		_raise(o, o.team, N.BASE_DRY)
		s.dry_armed = false
	elif spare >= 2 or room < DRY_ROOM:
		s.dry_armed = true




static func _look_men(o: Outpost, s: Dictionary) -> void :
	var N: = HighCommand.PostNews
	var r: = o.runners
	if r == null:
		return
	if r.get_instance_id() != int(s.book):

		s.book = r.get_instance_id()
		s.lost = r.lost
		s.made = r.made
		s.had_men = r.count() > 0
		s.none_told = false
		s.medics_made = 0
		s.posted = {}
		return
	if r.lost > int(s.lost):
		_raise(o, o.team, N.RUNNER_LOST)
	s.lost = r.lost
	if r.made > int(s.made) and r.made > 1:
		_raise(o, o.team, N.RUNNER_READY)
	s.made = r.made
	var have: = r.count()
	if have > 0:
		s.had_men = true
		s.none_told = false
	elif bool(s.had_men) and not bool(s.none_told):
		_raise(o, o.team, N.NO_RUNNERS)
		s.none_told = true
	var m = r.medics
	if m != null:
		var made: = int(m.get("made"))
		var men: Array = m.get("men")
		if made > int(s.medics_made) and not men.is_empty():
			var there: = true
			for x in men:

				there = there and x != null and int(x.get("act")) != 0
			if there:
				_raise(o, o.team, N.MEDEVACS_READY)
				s.medics_made = made
	var gr = r.garrison
	if gr == null:
		return
	var posted: Dictionary = s.posted
	for u in gr.get("units"):
		if u == null or not bool(u.get("posted")):
			continue
		var uid: int = u.get_instance_id()
		if posted.has(uid):
			continue
		posted[uid] = true
		var role: = int(u.get("role"))
		var code: int = [N.GUN_MANNED, N.OBSERVER, N.MORTAR, N.PILOT][clampi(role, 0, 3)]
		_raise(o, o.team, code)



static func _watch_seen(g: Node, o: Outpost, id: int, sides: Array, warm: bool, fog: bool) -> void :
	var by: Dictionary = _seen.get(id, {})
	for t in sides:
		if t == o.team or by.has(t):
			continue
		if not warm:
			by[t] = true
			continue
		if fog and not StrikeEyes.sees(g, t, o.centre):
			continue
		by[t] = true
		_raise(o, t, HighCommand.PostNews.SEEN)
	_seen[id] = by


static func _raise(o: Outpost, team: int, code: int) -> void :
	if team < 0:
		return
	raised[code] = int(raised.get(code, 0)) + 1
	HighCommand.raise(HighCommand.Kind.POST_NEWS, team, o.centre, null, code)


static func _fed(o: Outpost) -> bool:
	return o.link != null and o.link.fed()


static func _crates(o: Outpost) -> int:
	return int(floor(o.fob.ammo + 0.001)) if o.fob != null and is_instance_valid(o.fob) else 0


static func _stamp(f: Fob) -> int:
	return int(f.get("last_hit_ms")) if f != null and f.get("last_hit_ms") != null else 0


static func _block_up(o: Outpost) -> bool:
	return o.block != null and is_instance_valid(o.block) and o.block.up
