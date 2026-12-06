class_name MortarSmoke
extends RefCounted


































const SPACING: = 11.0
const MIN_ROUNDS: = 2

const MAX_ROUNDS: = 7

const SCATTER: = 2.6


const CALL_R: = 11.0

const KEEP: = 4

static var on: bool = not UserArgs.args.has("--nomortarsmoke")
static var call_on: bool = not UserArgs.args.has("--nomortarsmoke") and not UserArgs.args.has("--nomortarsmokecall")



static var missions: = 0
static var rounds_out: = 0
static var clouds: = 0
static var asked: = 0
static var answered: = 0



static func rounds_for(r: float) -> int:
	return clampi(int(ceil(2.0 * maxf(r, 0.0) / SPACING)) + 1, MIN_ROUNDS, MAX_ROUNDS)



static func axis_for(from: Vector3, at: Vector3) -> Vector3:
	var d: = Vector3(at.x - from.x, 0.0, at.z - from.z)
	if from == Vector3.INF or d.length_squared() < 0.01:
		return Vector3.RIGHT
	d = d.normalized()
	return Vector3( - d.z, 0.0, d.x)





static func marks(at: Vector3, r: float, n: int, axis: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if n <= 0:
		return out
	var ax: = Vector3(axis.x, 0.0, axis.z)
	ax = ax.normalized() if ax.length_squared() > 1e-06 else Vector3.RIGHT
	var offs: Array[float] = []
	for i in n:
		offs.append(0.0 if n == 1 else lerpf( - r, r, float(i) / float(n - 1)))
	offs.sort_custom( func(a: float, b: float) -> bool:
		return absf(a) < absf(b) - 0.01 or (absf(absf(a) - absf(b)) <= 0.01 and a > b))
	for o in offs:
		out.append(at + ax * o)
	return out





static func burst(game: Node, at: Vector3, team: int, take: int) -> void :
	if game == null or not is_instance_valid(game) or not game.has_method("register_smoke"):
		return
	var c: = SmokeCloud.new()
	game.add_child(c)
	c.ignite(at, team, take)
	game.register_smoke(c)
	NetVehicles.smoked(game, at, team, take)
	if game.has_method("on_sound"):
		game.on_sound(null, at, Game.Sfx.NADE_LAND)
	clouds += 1





static func answer(game: Node, team: int, force: int, at: Vector3, axis: Vector3, r: = CALL_R) -> bool:
	asked += 1

	if not call_on or game == null or not is_instance_valid(game) or at == Vector3.INF or Net.puppet():
		return false
	var list = game.get("mortars")
	if list == null:
		return false
	var n: = rounds_for(r)
	var person: bool = game.has_method("human_team") and bool(game.call("human_team", team))
	var best: MortarTeam = null
	var best_d: = INF
	for t in list:
		if t == null or not is_instance_valid(t) or not (t is MortarTeam):
			continue
		var mt: = t as MortarTeam
		if mt.team != team or not mt.answers_smoke(n, person, force) or mt.refusal(at) != "":
			continue
		var d: = MortarTeam._flat_dist(mt.gun_position(), at)
		if d < best_d:
			best_d = d
			best = mt
	if best == null or not best.smoke_mission(at, r, axis):
		return false
	answered += 1
	return true
