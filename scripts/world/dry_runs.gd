extends RefCounted



















static var enabled: = not UserArgs.args.has("--olddryruns")



const PAD: = 3.0

const MIN_LEN: = 5.0

const STEP: = 1.0




static func keep_dry(runs: Array, water: WaterNet) -> Array:
	if not enabled or water == null or water.rivers.is_empty():
		return runs
	var out: Array = []
	for r: FrontWorks.Run in runs:
		var pad: = PAD + (0.0 if r.closed else r.width * 0.5)
		if r.closed:
			if not _any_wet(r.pts, water, pad):
				out.append(r)
			continue
		if not _any_wet(_walk(r.pts), water, pad):
			out.append(r)
			continue
		for piece in _dry_pieces(r.pts, water, pad):
			var n: = FrontWorks.Run.new()
			n.pts = piece
			n.width = r.width
			n.kind = r.kind
			n.team = r.team
			n.front = r.front
			n.closed = false
			out.append(n)
	return out



static func wet_count(runs: Array, water: WaterNet) -> int:
	var n: = 0
	if water == null or water.rivers.is_empty():
		return 0
	for r: FrontWorks.Run in runs:

		var pad: = PAD + (0.0 if r.closed else r.width * 0.5) - 0.5
		if _any_wet(r.pts if r.closed else _walk(r.pts), water, pad):
			n += 1
	return n


static func _any_wet(pts: PackedVector2Array, water: WaterNet, pad: float) -> bool:
	for p in pts:
		if water.wet(p, pad):
			return true
	return false



static func _walk(pts: PackedVector2Array) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for i in pts.size() - 1:
		var a: = pts[i]
		var b: = pts[i + 1]
		var n: = maxi(1, int(ceil(a.distance_to(b) / STEP)))
		for k in n:
			out.append(a.lerp(b, float(k) / float(n)))
	if not pts.is_empty():
		out.append(pts[pts.size() - 1])
	return out




static func _dry_pieces(pts: PackedVector2Array, water: WaterNet, pad: float) -> Array:
	var pieces: Array = []
	var cur: = PackedVector2Array()
	var walked: = _walk(pts)
	for p in walked:
		if water.wet(p, pad):
			_close(pieces, cur)
			cur = PackedVector2Array()
		else:
			cur.append(p)
	_close(pieces, cur)
	return pieces


static func _close(pieces: Array, cur: PackedVector2Array) -> void :
	if cur.size() < 2:
		return
	var l: = 0.0
	for i in cur.size() - 1:
		l += cur[i].distance_to(cur[i + 1])
	if l < MIN_LEN:
		return
	pieces.append(FrontWorks._thin(cur, 0.05) if cur.size() > 2 else cur)
