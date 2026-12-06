class_name NetColours
extends NetPart








func test_report(r: Dictionary) -> void :
	r["colours"] = [PlayerColour.picks_text(PlayerColour.picked), tapes(game)]



static func tapes(g: Game) -> Dictionary:
	var out: = {}
	for s in g.soldiers:
		if not is_instance_valid(s) or s.dead or s.retired:
			continue
		var k: = "%d:%d" % [int(s.team), int(s.force)]
		var c: Color = s.get("_tape_was")
		if not out.has(k) and c.a > 0.0:
			out[k] = c.to_html(false)
	return out


func test_finish(last: Dictionary) -> int:
	if not UserArgs.args.has("--nettest-colours"):
		return 0
	var c: Array = last.get("colours", ["", {}])
	var fails: = 0
	var mine: = PlayerColour.picks_text(PlayerColour.picked)
	var ok: = str(c[0]) == mine and mine != ""
	print("[nettest] %s colours: the joiner read the host's seats' colours (%s; host %s)" % ["PASS" if ok else "FAIL", 
		str(c[0]), mine])
	if not ok:
		fails += 1
	var host_t: = tapes(game)
	var theirs: Dictionary = c[1] if c[1] is Dictionary else {}
	var same: = 0
	var off: = PackedStringArray()
	for k in theirs:
		if host_t.has(k):
			if str(host_t[k]) == str(theirs[k]):
				same += 1
			else:
				off.append("%s %s against %s" % [k, theirs[k], host_t[k]])
	ok = same >= 2 and off.is_empty()
	print("[nettest] %s colours: the joiner's men wear the host's tape, %d sides' players alike%s" % ["PASS" if ok else "FAIL", 
		same, (": " + ", ".join(off)) if not off.is_empty() else ""])
	if not ok:
		fails += 1
	var want: = 0
	for k in host_t:
		var sf: = str(k).split(":")
		var p: = PlayerColour.pick_of(int(sf[0]), int(sf[1]))
		if p >= 0 and str(host_t[k]) == PlayerColour.tape(int(sf[0]), int(sf[1]), Color.BLACK).to_html(false):
			want += 1
	print("[nettest] %s colours: the host's own men wear their seats' colours (%d)" % ["PASS" if want >= 1 else "FAIL", want])
	if want < 1:
		fails += 1
	return fails
