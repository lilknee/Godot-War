extends RefCounted





























static var enabled: = not UserArgs.args.has("--nomassfire")


const FROM: = 3

const STEP: = 0.15

const MAX: = 2.0

const REACH: = 25.0

const FIRED_MS: = 4000

const EVERY_MS: = 500


const CELL: = 25.0

static var _next_ms: = 0

static var _gained: Array = []



static func gain(n: int) -> float:
	if n < FROM:
		return 1.0
	return minf(1.0 + STEP * float(n - 2), MAX)




static func in_open(s: Soldier) -> bool:
	var b = s.brain
	if b == null:
		return true
	if b.in_trench() or b.holds_a_house():
		return false
	var cp = b.cp
	return cp == null or s.global_position.distance_to(cp.position) > 1.5



static func pump(game) -> bool:
	if not enabled:
		return false
	var now: = SimClock.ms()
	if now < _next_ms:
		return false
	_next_ms = now + EVERY_MS
	for s in _gained:
		if is_instance_valid(s):
			s.line_gain = 1.0
	_gained.clear()
	var firing: Array = []
	var bins: = {}
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.downed or s.retired:
			continue
		if now - s.fired_ms > FIRED_MS or s.brain == null or not s.brain.in_trench():
			continue
		firing.append(s)
		var key: = Vector3i(s.team, int(floor(s.global_position.x / CELL)), 
			int(floor(s.global_position.z / CELL)))
		if not bins.has(key):
			bins[key] = []
		bins[key].append(s)
	for s: Soldier in firing:
		var cx: = int(floor(s.global_position.x / CELL))
		var cz: = int(floor(s.global_position.z / CELL))
		var n: = 0
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var near: Array = bins.get(Vector3i(s.team, cx + dx, cz + dz), [])
				for o: Soldier in near:
					if o.global_position.distance_to(s.global_position) <= REACH:
						n += 1
		var k: = gain(n)
		if k > 1.0:
			s.line_gain = k
			_gained.append(s)
	return true



static func reset() -> void :
	_gained.clear()
	_next_ms = 0
