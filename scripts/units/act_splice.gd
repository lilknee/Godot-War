class_name ActSplice
extends RefCounted



















const TOP: = &"dmix"


const STAND: = {
	&"hit": 0, &"imix": 10, &"wmix": 20, &"rmix": 30, &"bmix": 40, &"kmix": 50, &"tcmix": 60, &"gmix": 70, 
	&"lmix": 55, 


	&"amix": 65, 


	&"tsmix": 57, 


	&"rlmix": 15, 

	&"qmix": 75, 
	&"pmix": 80, 
}

const LIE: = {&"downclip": 0, &"hmix": 10, &"smix": 20}



static var stats: = {"in": 0, "out": 0, "refused": 0}
const TELL: = 3
static var _told: = {}



static func line_of(mix: StringName) -> Dictionary:
	if STAND.has(mix):
		return STAND
	if LIE.has(mix):
		return LIE
	return {}



static func feeder(root: AnimationNodeBlendTree, node: StringName, port: int) -> StringName:
	var c: Array = _links(root)
	for i in range(0, c.size() - 2, 3):
		if StringName(c[i]) == node and int(c[i + 1]) == port:
			return StringName(c[i + 2])
	return &""



static func fed(root: AnimationNodeBlendTree, out: StringName) -> Array:
	var c: Array = _links(root)
	for i in range(0, c.size() - 2, 3):
		if StringName(c[i + 2]) == out:
			return [StringName(c[i]), int(c[i + 1])]
	return [&"", -1]






static func insert(root: AnimationNodeBlendTree, mix: StringName, nodes: Array = []) -> bool:
	if not _insert(root, mix):
		if root != null:
			remove(root, mix, nodes)
		return false
	return true


static func _insert(root: AnimationNodeBlendTree, mix: StringName) -> bool:
	var line: = line_of(mix)
	if line.is_empty() or root == null or not root.has_node(mix) or not root.has_node(TOP):
		return _refuse("%s has no place in a man's tree" % mix)
	var into: = fed(root, mix)
	if into[0] != &"":

		return true
	var rank: int = line[mix]
	var at: = TOP
	var port: = 0 if line == STAND else 1
	var below: = feeder(root, at, port)
	for _i in 32:
		if below == &"" or not line.has(below) or int(line[below]) <= rank:
			break
		at = below
		port = 0
		below = feeder(root, at, port)
	if below == &"":
		return _refuse("%s: nothing feeds %s's input %d to splice it over" % [mix, at, port])
	if not line.has(below):
		return _refuse("%s: %s on the line under %s is not in ActSplice's table" % [mix, below, at])
	if int(line[below]) == rank:
		return _refuse("%s: %s already holds its rank" % [mix, below])
	root.disconnect_node(at, port)
	root.connect_node(mix, 0, below)
	root.connect_node(at, port, mix)
	if feeder(root, mix, 0) != below or feeder(root, at, port) != mix:

		root.disconnect_node(mix, 0)
		root.disconnect_node(at, port)
		root.connect_node(at, port, below)
		return _refuse("%s: the tree refused the connections over %s" % [mix, below])
	TickCrew.stat(stats, "in")
	return true




static func remove(root: AnimationNodeBlendTree, mix: StringName, nodes: Array) -> bool:
	if root == null:
		return false
	var into: = [&"", -1]
	var below: = &""
	if root.has_node(mix):
		into = fed(root, mix)
		below = feeder(root, mix, 0)
		if into[0] != &"":
			root.disconnect_node(into[0], into[1])
	for nm in nodes:
		if StringName(nm) != mix and root.has_node(nm):
			root.remove_node(nm)
	if root.has_node(mix):
		root.remove_node(mix)
	if into[0] == &"":
		return true
	if below == &"" or not root.has_node(into[0]) or not root.has_node(below):
		push_error("ActSplice: %s came out of the tree with nothing to give %s's input %d" % [mix, into[0], into[1]])
		return false
	root.connect_node(into[0], into[1], below)
	TickCrew.stat(stats, "out")
	return feeder(root, into[0], into[1]) == below




static func two_slots(p: String, mix: StringName) -> Array[StringName]:
	return [mix, StringName(p + "ab"), StringName(p + "seek0"), StringName(p + "seek1"), StringName(p + "hold0"), 
		StringName(p + "hold1"), StringName(p + "act0"), StringName(p + "act1")]





static func audit(root: AnimationNodeBlendTree) -> PackedStringArray:
	var bad: = PackedStringArray()
	if root == null:
		bad.append("no tree")
		return bad
	var c: Array = _links(root)
	if c.is_empty():
		bad.append("its connections cannot be read")
		return bad
	var feeds: = {}
	var uses: = {}
	for i in range(0, c.size() - 2, 3):
		var into: = StringName(c[i])
		var out: = StringName(c[i + 2])
		if not feeds.has(into):
			feeds[into] = {}
		feeds[into][int(c[i + 1])] = out
		uses[out] = int(uses.get(out, 0)) + 1
	for out in uses:
		if int(uses[out]) > 1:
			bad.append("%s feeds %d inputs" % [out, int(uses[out])])
	var seen: = {}
	var todo: Array[StringName] = [&"output"]
	while not todo.is_empty():
		var n: StringName = todo.pop_back()
		if seen.has(n):
			continue
		seen[n] = true
		if not root.has_node(n):
			bad.append("%s is connected but not in the tree" % n)
			continue
		var node: = root.get_node(n)
		var ins: Dictionary = feeds.get(n, {})
		for i in node.get_input_count():
			var f: StringName = ins.get(i, &"")
			if f == &"":
				bad.append("%s's input %d (%s) has nothing in it: the tree is invalid, his skeleton frozen" % [
					n, i, node.get_input_name(i)])
			else:
				todo.append(f)
	var lost: = PackedStringArray()
	for n in root.get_node_list():
		if not seen.has(StringName(n)):
			lost.append(String(n))
	if not lost.is_empty():
		lost.sort()
		bad.append("%d nodes reach nothing he is drawn with: %s%s" % [lost.size(), ", ".join(lost.slice(0, 8)), 
			", ..." if lost.size() > 8 else ""])
	for line in [STAND, LIE]:
		var names: = chain(root, line)
		var last: = 1 << 30
		for n in names:
			if not line.has(n):
				bad.append("%s is on the %s line but not in ActSplice's table" % [n, _line_name(line)])
				break
			if int(line[n]) >= last:
				bad.append("the %s line is out of order at %s: %s" % [_line_name(line), n, " > ".join(names)])
				break
			last = int(line[n])
	return bad



static func chain(root: AnimationNodeBlendTree, line: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	if root == null or not root.has_node(TOP):
		return out
	var n: = feeder(root, TOP, 0 if line == STAND else 1)
	for _i in 32:
		if n == &"":
			break
		out.append(n)
		if not line.has(n) or int(line[n]) == 0:
			break
		n = feeder(root, n, 0)
	return out


static func _links(root: AnimationNodeBlendTree) -> Array:
	if root == null:
		return []
	var c = root.get(&"node_connections")
	return c if c is Array else []


static func _line_name(line: Dictionary) -> String:
	return "standing" if line == STAND else "lying"


static func _refuse(why: String) -> bool:
	TickCrew.stat(stats, "refused")
	var n: int = int(_told.get(why, 0)) + 1
	_told[why] = n
	if n <= TELL:
		push_error("ActSplice: " + why + (" (said %d times: no more of these)" % TELL if n == TELL else ""))
	return false
