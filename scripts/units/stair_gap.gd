class_name StairGap
extends RefCounted












static var on: bool = not UserArgs.args.has("--nostairgap")


const GAP: = 1.2




static func room(s, w) -> float:
	if not on or w == null or w.pts.size() < 2:
		return INF
	var br = s.get("brain")
	if br == null or not is_instance_valid(br) or br.squad == null:
		return INF
	var end: Vector3 = w.pts[w.pts.size() - 1]
	var mine: float = left(w, s.global_position)
	var out: float = INF
	for m in br.squad.members:
		if m == null or not is_instance_valid(m) or m == br:
			continue
		var o = m.body
		if o == null or not is_instance_valid(o) or o == s or o.dead or o.downed:
			continue
		var ow = o.stairs
		if ow == null or ow.pts.size() < 2:
			continue

		if (ow.pts[ow.pts.size() - 1] as Vector3).distance_squared_to(end) > 0.25:
			continue
		var theirs: float = left(ow, o.global_position)
		if theirs > mine + 0.01 or (absf(theirs - mine) <= 0.01 and o.get_instance_id() > s.get_instance_id()):
			continue
		out = minf(out, mine - theirs - GAP)
	return out



static func left(w, p: Vector3) -> float:
	var d: = 0.0
	var at: = p
	for j in range(int(w.i), w.pts.size()):
		var q: Vector3 = w.pts[j]
		d += at.distance_to(q)
		at = q
	return d
