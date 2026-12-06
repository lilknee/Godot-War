class_name PauseHands
extends RefCounted





































static var enabled: bool = not UserArgs.args.has("--nopausehands")

static var awake_in: PauseHands = null

var game: Game = null
var awake: = false

var wakes: = 0
var sleeps: = 0

var _was: Array = []



static func make(g: Game) -> PauseHands:
	if not enabled or g == null:
		return null
	var h: = PauseHands.new()
	h.game = g
	return h




static func still(g) -> bool:
	var h: = awake_in
	return h != null and h.awake and is_instance_valid(g) and h.game == g and g.is_inside_tree()\
	and g.get_tree().paused



func _sandbox():
	var sb = game.sandbox if is_instance_valid(game) else null
	return sb if sb != null and is_instance_valid(sb) else null



func hands() -> Array:
	var out: Array = []
	if is_instance_valid(game) and game.command != null and is_instance_valid(game.command):
		out.append(game.command)
	var sb = _sandbox()
	if sb != null:
		out.append(sb)
	return out



func set_awake(on: bool) -> void :
	if on == awake:
		return
	if on:
		_was.clear()
		for n: Node in hands():
			_was.append([n, n.process_mode])
			n.process_mode = Node.PROCESS_MODE_ALWAYS

		var sb = _sandbox()
		var gen = sb.general if sb != null else null
		if gen != null and is_instance_valid(gen):
			_was.append([gen, gen.process_mode])
			gen.process_mode = Node.PROCESS_MODE_PAUSABLE
		awake = true
		awake_in = self
		wakes += 1
	else:

		var cl = game.command if is_instance_valid(game) else null
		if cl != null and is_instance_valid(cl) and cl.is_inside_tree():
			cl.release_stuck_input()
		for i in range(_was.size() - 1, -1, -1):
			var n = _was[i][0]
			if is_instance_valid(n):
				(n as Node).process_mode = int(_was[i][1])
		_was.clear()
		awake = false
		if awake_in == self:
			awake_in = null
		sleeps += 1
	print("[pausehands] %s" % ("awake: orders and units wait for the battle" if on else "asleep"))
