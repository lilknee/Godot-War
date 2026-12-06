class_name RockGuard
extends RefCounted











static var on: bool = not UserArgs.args.has("--norockguard")

const UNDER: = 1.2
const ASK_EVERY: = 15
static var lifted: = 0



static func out_of_rock(s: Soldier, p: Vector3) -> bool:
	if not on or p.y < -0.3:
		return false
	var top: = Terraces.y_at(p)
	if top < 1.0 or p.y > top - UNDER:
		return false
	if not TickCrew.phase or TickCrew.tally(&"RockGuard.lifted"):
		lifted += 1
	var why: = "%s %s under the rock at %.0f,%.1f,%.0f (top %.1f), %s: lifted onto it" % [
		Game.TEAM_NAME[s.team % Game.TEAM_NAME.size()], s.name, p.x, p.y, p.z, top, 
		s.brain.state_name() if s.brain != null else "no brain"]
	print("[pushed] " + why)
	PlayLog.note("STUCK", why)
	s.global_position.y = top + 0.03
	s.velocity = Vector3.ZERO
	s.reset_physics_interpolation()
	return true
