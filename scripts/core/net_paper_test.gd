class_name NetPaperTest
extends RefCounted










static var on: = UserArgs.args.has("--nettest-paper")
const STAGE: = 6.0

static var _t: = 0.0
static var _done: = false
static var moved: = 0
static var laid: = 0


static func _counts(game: Node) -> Array:
	var tr = game.get("trench")
	if tr == null:
		return [0, 0, 0, 0, 0]
	var sum: = 0
	for id in tr.lines:
		sum += int(id)
	return [tr.strokes.size(), tr.lines.size(), sum, game.pits.size(), game.bunkers.size()]


static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	if _done or _t < STAGE:
		return
	var c = game.get("campaign")
	if c == null or c.war == null or c.war.lines == null:
		return
	_done = true
	var before: = _counts(game)
	for p in c.war.lines.positions:
		if bool(p.get("lost", false)) or not p.has("layout"):
			continue
		var stages: Dictionary = (p.layout as Dictionary).get("stages", {})
		var top: = int(p.stage)
		for k in stages:
			top = maxi(top, int(k))
		if top > int(p.stage):
			if not p.has("map_stage"):
				p.map_stage = int(p.stage)
			p.stage = top
			moved += 1
	print("[nettest] paper: %d positions moved on to their last stage; before them %s" % [moved, str(before)])


static func report(game: Node, r: Dictionary) -> void :
	if on:
		r["paper"] = _counts(game)


static func finish(game: Node, last: Dictionary) -> int:
	if not on:
		return 0
	var mine: = _counts(game)
	var his: Array = last.get("paper", [])
	print("[nettest] paper: the host's strokes, lines, sum of line ids, pits, bunkers %s; the joiner's %s; the joiner's refusals %d" % [str(mine), str(his), int(last.get("w_err", -1))])
	if his.size() == 5:
		var tr = game.get("trench")
		var late: = PackedStringArray()
		for id in tr.lines:
			if int(id) > int(his[1]):
				var L = tr.lines[id]
				late.append("%d %s team %d %d spans at %s" % [int(id), str(L.job), int(L.team), L.spans.size(), str(L.line[0])])
		if not late.is_empty():
			print("[nettest] paper: past the joiner's last report: %s" % ", ".join(late))
	var fails: = 0
	var lines: = [
		[moved > 0, "the stage ran: %d positions moved on" % moved], 
		[his.size() == 5 and int(his[3]) == int(mine[3]), "the joiner has the host's tank pits: %s of %d" % [str(his[3]) if his.size() == 5 else "?", int(mine[3])]], 
		[his.size() == 5 and int(his[4]) == int(mine[4]), "the joiner has the host's bunkers: %s of %d" % [str(his[4]) if his.size() == 5 else "?", int(mine[4])]], 
		[his.size() == 5 and int(his[2]) == int(mine[2]), "the joiner's lines are numbered the host's"], 
		[int(last.get("w_err", -1)) == 0, "the joiner refused nothing of it: %d" % int(last.get("w_err", -1))], 
	]
	for e in lines:
		print("[nettest] %s  paper: %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
