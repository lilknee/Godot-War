class_name NetDigTest
extends RefCounted













const STAGE: = 6

static var staged: = 0
static var peak_total: = 0
static var peak_hands: = 0
static var saw_done: = false
static var bad: = 0
static var samples: = 0



static func host_tick(game: Node, live: bool) -> void :
	if not DigParty.on or game == null or game.get("tunnels") == null or game.tunnels == null:
		return
	if staged == 0 and live:
		staged = _stage(game)
		if staged != 0:
			print("[nettest] host: %d tunnel cells staked for team 0 with nobody sent (THE DIG PARTY)" % maxi(staged, 0))
	if staged > 0:
		watch(game)




static func _stage(game: Node) -> int:
	var tn: TunnelNet = game.tunnels
	for c: Vector2i in tn.cells:
		if int(tn.cells[c].team) != 0:
			continue
		for d: Vector2i in TrenchNet.DIRS:
			var pending: = {}
			var ok: = true
			for i in range(1, STAGE + 1):
				if not tn.can_plan(c + d * i, 0, pending):
					ok = false
					break
				pending[c + d * i] = true
			if not ok:
				continue
			var n: = 0
			for i in range(1, STAGE + 1):
				if tn.plan_cell(c + d * i, 0):
					n += 1
			return n if n > 0 else -1
	return 0 if tn.cells.is_empty() else -1



static func watch(game: Node) -> void :
	var tn = game.get("tunnels")
	if tn == null or tn.dig == null:
		return
	var st: Dictionary = tn.dig.status(0)
	if st.is_empty():
		return
	samples += 1
	var hands: = DigTag.hands(st)
	peak_total = maxi(peak_total, int(st.total))
	peak_hands = maxi(peak_hands, hands)
	if bool(st.done):
		saw_done = true
	if int(st.dug) + int(st.left) != int(st.total):
		bad += 1




static func words(game: Node) -> Array:
	watch(game)
	var left: = 0
	var tr = game.get("trench")
	if tr != null:
		for c: Vector2i in tr.works:
			if DigParty.is_job(tr, c) and int(tr.works[c].get("team", -1)) == 0:
				left += 1
	return [peak_total, peak_hands, 1 if saw_done else 0, bad, left, samples]



static func finish(game: Node, theirs) -> int:
	if not DigParty.on or staged <= 0:
		print("[nettest] SKIP  THE DIG PARTY: no tunnel of team 0's to stake a run off in this run (--tunneltest)")
		return 0
	var mine: Array = words(game)
	if not (theirs is Array) or (theirs as Array).size() < 6:
		print("[nettest] FAIL  THE DIG PARTY: the joiner sent no word of the dig (%s)" % str(theirs))
		return 1
	var t: Array = theirs

	var ok: bool = int(t[0]) >= staged and int(t[0]) <= int(mine[0])\
	and int(t[3]) == 0 and int(mine[3]) == 0\
	and absi(int(t[4]) - int(mine[4])) <= 1\
	and int(t[1]) <= DigParty.SIZE and int(mine[1]) <= DigParty.SIZE\
	and (int(mine[1]) == 0 or int(t[1]) >= 1)\
	and (int(mine[2]) == 0 or int(t[2]) == 1 or int(t[4]) > 0)
	print("[nettest] %s  THE DIG PARTY: %d cells staked with nobody sent; the joiner's tag counted %d works (the host's %d), most hands at the face %d (the host's %d, never past %d), %d left (the host's %d), DUG seen %s (the host %s), %d of its %d looks out of step (the host's %d of %d)"
		%["PASS" if ok else "FAIL", staged, int(t[0]), int(mine[0]), int(t[1]), int(mine[1]), DigParty.SIZE, 
			int(t[4]), int(mine[4]), "yes" if int(t[2]) == 1 else "no", "yes" if int(mine[2]) == 1 else "no", 
			int(t[3]), int(t[5]), int(mine[3]), int(mine[5])])
	return 0 if ok else 1
