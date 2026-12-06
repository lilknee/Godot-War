class_name IdleLife
extends RefCounted


























const IDLE_POSE: = preload("res://scripts/units/idle_pose.gd")

const PER_PUMP: = 3


const MIN_PX: = 26.0
const MAX_ACTS: = 24
const START_GAP: = 0.4
const NEAR: = 6.0
const RADIO_NEAR: = 14.0

const CALM_SUPPRESSION: = 0.03

static var fast: bool = UserArgs.args.has("--idlefast")
static var log_on: bool = UserArgs.args.has("--idlelog")


static var acting: Array[IdleBody] = []
static var stats: = {"begun": 0, "done": 0, "cut": 0, "spliced": 0, "bodies": 0, "held": 0}
static var _cursor: = 0
static var _next_start: = 0.0



static func reset() -> void :
	acting.clear()
	_cursor = 0
	_next_start = 0.0



static func pump(game) -> bool:
	if not IdleTake.enabled or not IdleTake.ready():
		return false
	var now: float = game.sim_time
	var px: float = game.soldier_px
	var did: = false
	var i: = acting.size() - 1
	while i >= 0:
		var b: IdleBody = acting[i]
		if b.man_gone():
			acting.remove_at(i)
		else:

			if b.phase != IdleBody.Phase.NONE and ( not b.man._anim_on or px < MIN_PX):
				b.cut_now()


			if (b.man.dead or b.man.downed) and b.radio_on:
				b.radio_on = false
				if b.radio_node != null and is_instance_valid(b.radio_node):
					b.radio_node.visible = false
			if b.phase == IdleBody.Phase.NONE:
				b.finish(now)
				acting.remove_at(i)
				did = true
		i -= 1
	var men: Array = game.soldiers
	var n: = men.size()
	if n == 0 or px < MIN_PX:
		return did
	for k in mini(PER_PUMP, n):
		_cursor = (_cursor + 1) % n

		var who = men[_cursor]
		if not is_instance_valid(who):
			continue
		var s: Soldier = who
		if _look(s, now):
			did = true
	return did



static func _look(s: Soldier, now: float) -> bool:
	var b: IdleBody = s.idle_body
	if b != null and b.phase != IdleBody.Phase.NONE:
		return false
	if not s._anim_on or not at_ease(s) or not _calm(s):
		if b != null:
			b.ease_since = -1.0
		return false
	if b == null:
		b = IdleBody.new().setup(s)
		s.idle_body = b
		TickCrew.stat(stats, "bodies")
	if b.ease_since < 0.0:
		b.ease_since = now
		b.next_at = now + spell(b)
		return false
	if now < b.next_at or now < _next_start or acting.size() >= MAX_ACTS or b.ended:
		return false
	var r: = b.deal_row()
	if r == null:
		return false

	var at: = s.global_position
	for o in acting:
		if o.man_gone() or o.row == null:
			continue
		var d: = o.man.global_position.distance_to(at)
		if (o.row.group == r.group and d < NEAR) or (o.row.radio and r.radio and d < RADIO_NEAR):
			b.next_at = now + 2.0 + 3.0 * b._deal(9)
			TickCrew.stat(stats, "held")
			return false
	if not b.begin(r):
		b.next_at = now + 20.0
		return false
	acting.append(b)
	_next_start = now + START_GAP
	TickCrew.stat(stats, "begun")
	if log_on:
		print("[idle] %s at %.0f,%.0f begins %s (%.1f s at x%.2f) after %.0f s at ease" % [s.name, at.x, at.z, r.key, 
			b.length, b.rate, now - b.ease_since])
	return true



static func spell(b: IdleBody) -> float:
	var sp: = b.deal_spell()
	return lerpf(4.0, 8.0, (sp - IdleBody.SPELL.x) / (IdleBody.SPELL.y - IdleBody.SPELL.x)) if fast else sp




static func at_ease(s: Soldier) -> bool:
	if s.dead or s.downed or s.reloading or s.aiming or s.crouch_amount > 0.04 or s.carrier != null:
		return false
	if s.velocity.length_squared() > 0.01 or s.is_moving():
		return false
	var p: = s._pose
	return p != null and IDLE_POSE.at_ease(p)



static func _calm(s: Soldier) -> bool:
	if s.suppression > CALM_SUPPRESSION or s.under_fire():
		return false
	var br = s.brain
	if br != null and is_instance_valid(br):
		var sq = br.get(&"squad")
		if sq != null and is_instance_valid(sq) and sq.in_contact():
			return false
	return true
