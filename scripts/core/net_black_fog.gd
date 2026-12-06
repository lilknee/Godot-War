class_name NetBlackFog
extends NetPart


















const KIND_FOUND: = 60

const KIND_SIGHT: = 61
const SIGHT_MS: = 250

const CELL_K: = 4

const RESEND_S: = 5.0
const EVERY_MS: = 500

const AGREE: = 0.02

const TEST_N: = 96

static var i: NetBlackFog = null
static var test_on: bool = UserArgs.args.has("--nettest-black")


var _books: = {}
var _send_until: = 0
var _sent_at: = -1000000
var _sent_n: = 0
var _sight_at: = -1000000
var _t_sights: = 0

var _got: = 0
var _applied: = 0
var _looks: = 0
var _drawn: = 0
var _bad_sight: = 0
var _bad_black: = 0
var _tick: = 0

var _flag_prev: = {}


var _pass_seen: = -1

var _notes: Array = []




class Book:
	var team: = 0
	var origin: = Vector2.ZERO
	var cell: = 8.0
	var n: = 0
	var img: Image = null
	var _last: = {}
	var _brushes: = {}

	func setup(o: Vector2, span: float, shroud_cell: float) -> void :
		origin = o
		cell = shroud_cell * float(CELL_K)
		n = maxi(int(ceil(span / cell - 0.001)), 8)
		img = Image.create(n, n, false, Image.FORMAT_LA8)
		img.fill(Color(0.0, 0.0, 0.0, 0.0))

	func _stamp(id: int, at: Vector3, r: float) -> void :
		var px: = Vector2i(int(floor((at.x - origin.x) / cell)), int(floor((at.z - origin.y) / cell)))
		var fd: = FogSight.found_disc(r, cell, cell)
		if _last.has(id) and _last[id] == Vector3i(px.x, px.y, fd.x):
			return
		_last[id] = Vector3i(px.x, px.y, fd.x)
		var k: = fd.x * 1000 + fd.y
		if not _brushes.has(k):
			_brushes[k] = FogSight.disc(fd.x, fd.y)
		var b: Image = _brushes[k]
		img.blend_rect(b, Rect2i(0, 0, b.get_width(), b.get_height()), px - Vector2i(fd.x + fd.y, fd.x + fd.y))


	func stamp_all(game) -> void :
		for s in game.soldiers:
			if not is_instance_valid(s) or s.team != team or s.dead or s.downed or s.surrendered\
			or s.get("below") == true:
				continue
			_stamp(s.get_instance_id(), s.global_position, FogEyes.man(s))
		for v in game.vehicles:
			if is_instance_valid(v) and v.team == team and not v.dead:
				_stamp(v.get_instance_id(), v.global_position, FogEyes.hull(v))
		var net = game.get("supply")
		if net != null:
			for f in net.fobs:
				if is_instance_valid(f) and f.team == team and f.hp > 0.0:
					_stamp(f.get_instance_id(), f.global_position, FogEyes.BASE)
			for fac in net.facilities:
				if is_instance_valid(fac) and fac.team == team and fac.hp > 0.0:
					_stamp(fac.get_instance_id(), fac.global_position, FogEyes.FACILITY)
		for d in BlackFog.drones_of(game, team):
			_stamp(d.get_instance_id(), d.global_position, FogEyes.DRONE)


	func payload() -> PackedByteArray:
		return img.get_data().compress(FileAccess.COMPRESSION_ZSTD)


func setup(net: NetGame) -> void :
	super.setup(net)
	i = self


func kinds() -> Array[int]:
	return [KIND_FOUND, KIND_SIGHT]


func reset_host() -> void :
	_books.clear()
	_teams.clear()
	_sent_at = -1000000
	_send_until = 0


func reset_client() -> void :
	_got = 0
	_applied = 0
	_looks = 0
	_drawn = 0
	_bad_sight = 0
	_bad_black = 0



func host_join_events() -> Array:
	_send_until = Time.get_ticks_msec() + int(RESEND_S * 1000.0)
	return []


var _teams: Array = []
var _teams_at: = -1000000



func _all_teams(game) -> Array:
	var now: = Time.get_ticks_msec()
	if now - _teams_at < 5000 and not _teams.is_empty():
		return _teams
	_teams_at = now
	var seen: = {}
	for list in [game.soldiers, game.vehicles]:
		for u in list:
			if is_instance_valid(u):
				seen[int(u.team)] = true
	_teams = seen.keys()
	return _teams



func _joiner_teams() -> Array:

	if ReplayRec.solo and Net.role == Net.Role.OFF and game != null:
		return [int(game.player_team)]
	var out: Array = []
	if Net.session == null:
		return out
	for id in Net.session.clients:
		var t: int = ng.team_of_peer(int(id))
		if t >= 0 and not out.has(t):
			out.append(t)
	return out




static func step_host(game) -> void :
	if i == null or not Net.is_host() or not BlackFog.on:
		return
	var sh = BlackFog.shroud()
	if sh == null:
		return
	for t in i._all_teams(game):
		var bk: Book = i._books.get(t)
		if bk == null:
			bk = Book.new()
			bk.team = t
			var r: Rect2 = sh.world_rect()
			bk.setup(r.position, r.size.x, float(sh._cell))
			i._books[t] = bk
		bk.stamp_all(game)


func host_pack(b: StreamPeerBuffer) -> int:
	if not BlackFog.on:
		return 0
	var now: = Time.get_ticks_msec()
	var n_s: = 0
	if now - _sight_at >= SIGHT_MS:
		_sight_at = now
		for t in _joiner_teams():
			var ids: = PackedInt32Array()
			for e in BlackFog.sightings(game, t):
				var eid: = ng.id_of(e)
				if eid != 0:
					ids.append(eid)
			b.put_u32(0)
			b.put_u8(KIND_SIGHT)
			b.put_u8(t)
			b.put_u16(ids.size())
			for eid in ids:
				b.put_u32(eid)
			n_s += 1
	return n_s + _pack_found(b, now)



func _pack_found(b: StreamPeerBuffer, now: int) -> int:

	if now > _send_until and not test_on:
		return 0
	if now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	var sh = BlackFog.shroud()
	if sh == null:
		return 0
	var n: = 0
	for t in _joiner_teams():
		if not _books.has(t):
			continue
		var bk: Book = _books[t]
		var packed: = bk.payload()
		b.put_u32(0)
		b.put_u8(KIND_FOUND)
		b.put_u8(t)
		b.put_u16(bk.n)
		b.put_u32(packed.size())
		b.put_data(packed)
		n += 1
		_sent_n += 1
	return n


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind == KIND_SIGHT:
		var st: = b.get_u8()
		var cnt: = b.get_u16()
		var objs: Array = []
		for k in cnt:
			var o = ng.obj(b.get_u32())
			if o != null and is_instance_valid(o):
				objs.append(o)
		if st == int(game.player_team):
			BlackFog.net_sight = objs
			_t_sights += 1
		return
	if kind != KIND_FOUND:
		return
	var t: = b.get_u8()
	var bn: = b.get_u16()
	var size: = b.get_u32()
	var got: Array = b.get_data(size)
	_got += 1
	if int(got[0]) != OK or t != int(game.player_team):
		return
	var sh = BlackFog.shroud()
	if sh == null:
		return
	var raw: PackedByteArray = (got[1] as PackedByteArray).decompress(bn * bn * 2, FileAccess.COMPRESSION_ZSTD)
	if sh.add_found(bn, CELL_K, raw):
		_applied += 1




func client_physics(_rt: int) -> void :
	if not test_on or not BlackFog.on:
		return
	_tick += 1
	if _tick % 4 != 0:
		return
	var sh = BlackFog.shroud()
	var fog = game.get("fog")
	if sh == null or fog == null or not is_instance_valid(fog):
		return
	if int(fog.black_passes) == _pass_seen:
		return
	_pass_seen = int(fog.black_passes)
	_looks += 1
	var flag_now: = {}
	for list in [game.soldiers, game.vehicles]:
		for u in list:
			if not is_instance_valid(u) or u.team == game.player_team or u.get("dead") == true\
			or u.get("below") == true:
				continue
			var drawn: bool = u.visible if u is Vehicle else not u.fog_hidden
			if not drawn or BlackFog.arrivals.has(u.get_instance_id()):
				continue
			_drawn += 1
			var p: Vector3 = u.global_position
			var id: int = u.get_instance_id()

			if sh.found_at(p) < BlackFog.BLACK_BELOW:
				_bad_black += 1
				_note(u, "black", sh, p)
			elif sh.sight_at(p) < BlackFog.KEEP_AT - 0.05:
				flag_now[id] = true
				if _flag_prev.has(id):
					_bad_sight += 1
					_note(u, "out of sight", sh, p)
	_flag_prev = flag_now


func _note(u, what: String, sh, p: Vector3) -> void :
	if _notes.size() >= 6:
		return
	_notes.append("%s %s team %d at (%.0f, %.0f) sight %.2f found %.2f%s%s" % [what, 
		"hull" if u is Vehicle else "man", int(u.team), p.x, p.z, sh.sight_at(p), sh.found_at(p), 
		" aboard" if u.get("carrier") != null else "", " on a hull" if u.get("on_hull") == true else ""])




func test_report(r: Dictionary) -> void :
	if not test_on:
		return
	var sh = BlackFog.shroud()
	r["blackfog"] = {"on": BlackFog.on, "team": int(game.player_team), 
		"grid": sh.found_grid(TEST_N) if sh != null else PackedByteArray(), "found": sh.explored_fraction() if sh != null else -1.0, 
		"got": _got, "applied": _applied, "looks": _looks, "drawn": _drawn, "bad_sight": _bad_sight, "bad_black": _bad_black, 
		"sights": _t_sights, "notes": _notes}


func test_finish(last: Dictionary) -> int:
	if not test_on:
		return 0
	var br: Dictionary = last.get("blackfog", {})
	if br.is_empty():
		return ng._test_check(false, "BLACK FOG: the joiner's report holds no BLACK FOG")
	var fails: = 0
	fails += ng._test_check(bool(br.get("on", false)) and BlackFog.on, 
		"BLACK FOG: BLACK on both screens (host %s, joiner %s)" % [str(BlackFog.on), str(br.get("on"))])
	var sh = BlackFog.shroud()
	var jt: = int(br.get("team", -1))
	var mine: = PackedByteArray()
	var against: = "the host's own screen"
	if sh != null and jt == int(sh.team):
		mine = sh.found_grid(TEST_N)
	elif _books.has(jt):
		mine = FogShroud.grid_of((_books[jt] as Book).img, 1, TEST_N)
		against = "the host's book of side %d" % jt
	var theirs: PackedByteArray = br.get("grid", PackedByteArray())
	var differ: = 0
	var found_h: = 0
	var found_j: = 0
	if mine.size() == theirs.size() and not mine.is_empty():
		for k in mine.size():
			if mine[k] != theirs[k]:
				differ += 1
			found_h += mine[k]
			found_j += theirs[k]
	var share: = float(differ) / maxf(float(mine.size()), 1.0)
	fails += ng._test_check( not mine.is_empty() and mine.size() == theirs.size() and share <= AGREE, 
		"BLACK FOG: the joiner's found ground agrees with %s on %.1f%% of the map (%d of %d cells differ; found %d / %d; within %.0f%%)" % [
			against, 100.0 * (1.0 - share), differ, mine.size(), found_h, found_j, AGREE * 100.0])
	fails += ng._test_check(int(br.get("got", 0)) > 0 and int(br.get("applied", 0)) > 0, 
		"BLACK FOG: the found ground came over the wire (%d entries read, %d applied; %d sent)" % [
			int(br.get("got", 0)), int(br.get("applied", 0)), _sent_n])
	fails += ng._test_check(int(br.get("sights", 0)) > 0, 
		"BLACK FOG: the joiner's side's sightings came over the wire (%d entries)" % int(br.get("sights", 0)))
	for nline in br.get("notes", []):
		print("        (joiner's miss: %s)" % String(nline))
	fails += ng._test_check(int(br.get("looks", 0)) > 20 and int(br.get("bad_black", 0)) == 0 and int(br.get("bad_sight", 0)) == 0, 
		"BLACK FOG: the joiner drew %d of theirs over %d looks, none on its black (%d) or out of its sight (%d)" % [
			int(br.get("drawn", 0)), int(br.get("looks", 0)), int(br.get("bad_black", 0)), int(br.get("bad_sight", 0))])
	return fails
