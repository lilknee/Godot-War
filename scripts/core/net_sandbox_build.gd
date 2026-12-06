class_name NetSandboxBuild
extends NetPart


















enum K{STATE = 48}
const QUIET_MS: = 2000

var _sent_at: = -1000000
var _sent: = -1
var applied: = 0
var _stage: = UserArgs.args.has("--nettest-sbuild")
var _stage_t: = 0.0
var _staged: = false
var _stroke_id: = 0

var _j_t: = 0.0
var _j_step: = 0
var _j_nest: Array = []
var _j_why: = ""

static var layers_asked: = 0


func kinds() -> Array[int]:
	return [K.STATE]


func reset_host() -> void :
	_sent_at = -1000000
	_sent = -1


func reset_client() -> void :
	applied = 0
	SandboxBuild.host_instant = -1


func host_pack(b: StreamPeerBuffer) -> int:
	var sb = game.sandbox if game != null else null
	if sb == null or not is_instance_valid(sb) or sb.build == null:
		return 0
	var v: = 1 if SandboxBuild.instant() else 0
	var now: = Time.get_ticks_msec()
	if v == _sent and now - _sent_at < QUIET_MS:
		return 0
	_sent = v
	_sent_at = now
	b.put_u32(0)
	b.put_u8(K.STATE)
	b.put_u8(v)
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != K.STATE:
		return
	var v: = b.get_u8()
	applied += 1
	SandboxBuild.host_instant = 1 if (v & 1) != 0 else 0




func host_physics(delta: float) -> void :
	if not _stage or _staged:
		return
	var sb = game.sandbox
	if sb == null or not is_instance_valid(sb) or not sb.fighting() or game.trench == null:
		return
	_stage_t += delta
	if _stage_t < 4.0:
		return
	_staged = true
	SandboxBuild.persist = false
	SandboxBuild.set_instant(true)
	var p0: Vector3 = game.cfg.sandbox_spawn(0)
	var p1: Vector3 = game.cfg.sandbox_spawn(1)
	var toward: = Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
	toward = toward.normalized() if toward.length_squared() > 1.0 else Vector3.FORWARD
	var across: = Vector3( - toward.z, 0.0, toward.x)
	var mid: = p0 + toward * 22.0
	var a: = mid - across * 9.0
	var c: = mid + across * 9.0
	_stroke_id = game.trench.plan_stroke(PackedVector2Array([Vector2(a.x, a.z), Vector2(c.x, c.z)]), 
		TrenchBrush.kind_named("fire"), Vector2(toward.x, toward.z), 0, {"hand": 1})
	var made: Array = []
	for card in AutoBattle.cards(Game.faction_of(0), true):
		if int(card.tool) == CommandLayer.Tool.EXCAVATOR:
			var was: int = sb.side
			sb.side = 0
			made = sb.hand.drop(0, card, p0 - toward * 10.0 + across * 12.0, 1)
			sb._release_live(made)
			sb.side = was
	print("[nettest] host: SANDBOX BUILD -- INSTANT on, a trench staked (stroke %d), %d digger put down"
		%[_stroke_id, made.size()])



func client_physics(_rt: int) -> void :
	if not _stage or _j_step >= 2:
		return
	var sb = game.sandbox
	if sb == null or not is_instance_valid(sb) or sb.fighting() or sb.build == null or not sb.joiner_hands():
		return
	var mine: = 0
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and s.team == game.player_team:
			mine += 1
	if mine == 0:
		return
	_j_t += 1.0 / maxf(float(Engine.physics_ticks_per_second), 1.0)
	if _j_step == 0 and _j_t > 1.0:
		_j_step = 1
		sb.build.show_panel(true)
		print("[nettest] joiner: BUILD on the deployment (%s, its layer %s)" % [sb.build.panel_shown(), 
			"made" if game.command != null else "not made"])
		return
	if _j_step == 1 and _j_t > 1.6:
		_j_step = 2
		_place_gun()
		sb.build.show_panel(false)


func _place_gun() -> void :
	var cl = game.command
	if cl == null or not is_instance_valid(cl) or cl.spectating or game.trench == null:
		_j_why = "no order layer on the joiner"
		return
	var c: = Vector3.ZERO
	var k: = 0
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and s.team == game.player_team:
			c += s.global_position
			k += 1
	c /= float(maxi(k, 1))
	var dir: = Vector3( - c.x, 0.0, - c.z).normalized() if Vector2(c.x, c.z).length() > 1.0 else Vector3.FORWARD
	var cell: = TrenchNet.NONE
	for r in [18.0, 26.0, 34.0, 12.0]:
		for j in 12:
			var p: Vector3 = c + dir.rotated(Vector3.UP, float(j) * 0.4 * (1.0 if j % 2 == 0 else -1.0)) * float(r)
			var q: Vector2i = game.trench.cell_of(p)
			if game.trench.can_place_nest(q):
				cell = q
				break
		if cell != TrenchNet.NONE:
			break
	if cell == TrenchNet.NONE:
		_j_why = "no ground ahead takes a gun"
		return
	var face: = dir.rotated(Vector3.UP, 0.4)
	var keep: = [cl.tool, cl.build_mode, cl._from, cl._dragging, cl._nest_face]
	cl.tool = CommandLayer.Tool.HMG
	cl.build_mode = true
	cl._from = cell
	cl._dragging = true
	cl._erasing = false
	cl._nest_face = face
	cl._commit()
	cl.tool = keep[0]
	cl.build_mode = keep[1]
	cl._from = keep[2]
	cl._dragging = keep[3]
	cl._nest_face = keep[4]
	_j_nest = [cell.x, cell.y]
	print("[nettest] joiner: a machine gun put down on the deployment at (%d, %d), team %d" % [cell.x, cell.y, 
		int(cl.team)])


static func _dug(tr) -> Vector2i:
	var dug: = 0
	var all: = 0
	if tr == null or not is_instance_valid(tr):
		return Vector2i.ZERO
	for id in tr.strokes:
		var s = tr.strokes[id]
		for d in s.dug:
			all += 1
			dug += int(d)
	return Vector2i(dug, all)


static func _diggers(g) -> int:
	var n: = 0
	for v in g.vehicles:
		if is_instance_valid(v) and not v.dead and v.is_digger():
			n += 1
	return n


func test_report(r: Dictionary) -> void :
	if game.sandbox == null:
		return
	r["sbuild_applied"] = applied
	r["sbuild_seen"] = SandboxBuild.host_instant
	var d: = _dug(game.trench)
	r["sbuild_dug"] = d.x
	r["sbuild_sections"] = d.y
	r["sbuild_diggers"] = _diggers(game)
	r["sbuild_jnest"] = _j_nest
	r["sbuild_jwhy"] = _j_why
	var standing: = false
	if _j_nest.size() == 2 and game.trench != null:
		var n = game.trench.nests.get(Vector2i(int(_j_nest[0]), int(_j_nest[1])))
		standing = n != null and is_instance_valid(n)
	r["sbuild_jnest_up"] = standing


func test_finish(last: Dictionary) -> int:
	var sb = game.sandbox
	if sb == null or not is_instance_valid(sb):
		return 0
	if sb.build == null:
		print("[nettest] SKIP  SANDBOX BUILD: off (--nosandboxbuild)")
		return 0
	var fails: = 0
	var seen: = int(last.get("sbuild_seen", -1))
	var want: = 1 if SandboxBuild.instant() else 0
	fails += ng._test_check(int(last.get("sbuild_applied", 0)) > 0 and seen == want, 
		"SANDBOX BUILD: the joiner reads the host's INSTANT BUILD switch (%d, the host's %d, %d entries)" % [seen, want, 
			int(last.get("sbuild_applied", 0))])
	if not _stage:
		return fails

	var jn: Array = last.get("sbuild_jnest", [])
	fails += ng._test_check(layers_asked > 0, 
		"SANDBOX BUILD: the joiner's BUILD on the deployment made the host's order layer (%d asked)" % layers_asked)
	if jn.size() != 2:
		fails += ng._test_check(false, "SANDBOX BUILD: the joiner's gun on the deployment: %s" % String(last.get("sbuild_jwhy", "none placed")))
	else:
		var hn = game.trench.nests.get(Vector2i(int(jn[0]), int(jn[1]))) if game.trench != null else null
		var jt: = 1 - game.player_team if game.cfg.versus else game.player_team
		fails += ng._test_check(hn != null and is_instance_valid(hn) and int(hn.team) == jt and bool(last.get("sbuild_jnest_up", false)), 
			"SANDBOX BUILD: the joiner's machine gun, put down before START, stands on the host for its side and on the joiner (%d, %d)"
				%[int(jn[0]), int(jn[1])])
	var mine: = _dug(game.trench)
	var st = game.trench.strokes.get(_stroke_id) if game.trench != null else null
	var whole: = st != null and not (st.dug as PackedByteArray).has(0)
	fails += ng._test_check(_staged and whole, 
		"SANDBOX BUILD: the trench staked under INSTANT dug whole on the host (%d sections)"
			%((st.dug as PackedByteArray).size() if st != null else 0))
	fails += ng._test_check(int(last.get("sbuild_dug", -1)) == mine.x and mine.x > 0, 
		"SANDBOX BUILD: ...and as far on the joiner (%d of %d sections dug there, %d of %d here)" % [
			int(last.get("sbuild_dug", -1)), int(last.get("sbuild_sections", -1)), mine.x, mine.y])
	var here: = _diggers(game)
	fails += ng._test_check(here > 0 and int(last.get("sbuild_diggers", -1)) == here, 
		"SANDBOX BUILD: the digger put down off the tray stands on the joiner (%d there, %d here)"
			%[int(last.get("sbuild_diggers", -1)), here])
	return fails
