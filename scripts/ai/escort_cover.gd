class_name EscortCover
extends RefCounted


































static var fire_on: = not UserArgs.args.has("--oldescortfire")
static var smoke_on: = not UserArgs.args.has("--noescortsmoke")

const GAIN: = 4.0


const SMOKE_SIDE: = 4.0
const SMOKE_LIFE: = 12.0

static var why_not: = {}





static func gain(sq: Squad, m: SoldierBrain) -> float:
	var walks: bool = sq.escort.has(m)
	if fire_on and walks:
		return GAIN
	return Squad.COVER_SUPPRESS_BONUS




static func into_smoke(b: SoldierBrain, at: Vector3) -> bool:
	if not fire_on or b.state != SoldierBrain.State.ESCORT:
		return false
	var g: Node = b.game
	if g == null:
		return false
	var eye: Vector3 = b.body.eye_position()
	var screened: bool = g.smoke_blocks(eye, at)
	if not screened:
		return false
	return b._clear(b.body.get_world_3d().direct_space_state, eye, at)




static func call_smoke(sq: Squad, e: SoldierBrain, c: SoldierBrain) -> void :
	if not smoke_on or not Squad.rescue_smoke_on or not is_instance_valid(e) or not is_instance_valid(c):
		return
	var table: Dictionary = sq.escort_smoke



	var gone: Array = []
	for k in table:
		var kept = table[k]
		if not is_instance_valid(k) or not (kept is Dictionary) or not is_instance_valid(kept.get("c", null)):
			gone.append(k)
	for k in gone:
		table.erase(k)
	if table.has(e):
		var had: Dictionary = table[e]
		var had_c = had.get("c", null)
		if is_instance_valid(had_c):
			var hc: Object = had_c
			if hc == c:
				return


	for m in sq.rescue_smoke:
		var rs: Dictionary = sq.rescue_smoke[m]
		var rs_by = rs.get("by", null)
		if not is_instance_valid(rs_by):
			continue
		var rb: Object = rs_by
		var rs_thrown: float = rs.get("thrown", - INF)
		if rb == e and is_inf(rs_thrown):
			TickCrew.count(why_not, "throwing the rescue's own screen")
			return
	if not sq.in_contact() and not sq._rescue_exposed(c):
		TickCrew.count(why_not, "no fight, nothing sees him")
		return
	var danger: Vector3 = sq._rescue_danger(c, true)
	if danger == Vector3.INF:
		TickCrew.count(why_not, "no danger known")
		return
	var base: Vector3 = c.body.global_position
	var to: Vector3 = danger - base
	to.y = 0.0
	var dist: float = to.length()
	if dist < Squad.RESCUE_SMOKE_RANGE.x or dist > Squad.RESCUE_SMOKE_RANGE.y:
		TickCrew.count(why_not, "danger too near or too far")
		return
	var dir: Vector3 = to / dist
	var side: float = 1.0 if e._escort_side >= 0 else -1.0
	var flank: Vector3 = dir.cross(Vector3.UP) * side
	var near_out: float = minf(Squad.RESCUE_SMOKE_OUT_MIN, dist * Squad.RESCUE_SMOKE_OUT_SHARE)
	var out: float = clampf(Squad.RESCUE_SMOKE_OUT, near_out, maxf(near_out, dist * Squad.RESCUE_SMOKE_OUT_SHARE))
	var at: Vector3 = base + dir * out + flank * SMOKE_SIDE
	at.y = base.y

	if sq._smoke_between(at + Vector3.UP * 0.6, at + Vector3.UP * 1.6):
		TickCrew.count(why_not, "a cloud already there")
		return

	var issued: bool = false
	if e.body.smokes <= 0:
		e.body.smokes += 1
		issued = true
		TickCrew.count(why_not, "(handed the rescue's canister)")
	table[e] = {"c": c, "at": at, "since": sq._now(), "thrown": - INF, "issued": issued}
	sq.escort_smokes_called += 1



static func task(sq: Squad, who: SoldierBrain) -> Vector3:
	var table: Dictionary = sq.escort_smoke
	if not table.has(who):
		return Vector3.INF
	var s: Dictionary = table[who]
	var thrown_t: float = s.get("thrown", - INF)
	if not is_inf(thrown_t):
		return Vector3.INF
	var since: float = s.get("since", 0.0)
	if sq._now() - since > SMOKE_LIFE:

		var issued: bool = s.get("issued", false)
		if issued and who.body != null and who.body.smokes > 0:
			who.body.smokes -= 1
			s["issued"] = false
		return Vector3.INF
	var at: Vector3 = s.get("at", Vector3.INF)
	return at



static func thrown(sq: Squad, who: SoldierBrain) -> bool:
	var table: Dictionary = sq.escort_smoke
	if not table.has(who):
		return false
	var s: Dictionary = table[who]
	var thrown_t: float = s.get("thrown", - INF)
	var since: float = s.get("since", 0.0)
	if not is_inf(thrown_t) or sq._now() - since > SMOKE_LIFE:
		return false
	s["thrown"] = sq._now()
	sq.escort_smokes_thrown += 1
	return true
