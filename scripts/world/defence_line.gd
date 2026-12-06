class_name DefenceLine
extends RefCounted






















enum Step{TRENCH, FURNITURE, WIRE, TRAPS, PITS, MINES}
const STEP_NAME: = ["FIRE TRENCH", "SANDBAGS, NETS, GUNS, BUNKER", "WIRE", "TANK TRAPS", "TANK TRENCHES", 
	"MINES"]



enum Kit{NETS = 1, GUNS = 2, BUNKERS = 4, WIRE = 8, TRAPS = 16, PITS = 32, MINES = 64, SANDBAGS = 128, NO_TRENCH = 256}
const KIT_ALL: = 255











const KIT_INFANTRY: int = Kit.WIRE | Kit.MINES
const KIT_VEHICLE: int = Kit.NO_TRENCH | Kit.WIRE | Kit.TRAPS | Kit.MINES
const KIT_MINEFIELD: int = Kit.NO_TRENCH | Kit.MINES
static var presets_on: bool = not UserArgs.args.has("--olddefencekits")
const BLOCK_WIRE_OUT: = 9.0
const BLOCK_MINE_EVERY: = Vector2(7.0, 12.0)
const BLOCK_MINE_OUT: = Vector2(3.8, 5.2)
const FIELD_HALF: = 14.0
const FIELD_EVERY: = Vector2(9.0, 13.0)
const FIELD_PER: = Vector2i(3, 6)
const KIT_ORDER: = [Kit.SANDBAGS, Kit.NETS, Kit.GUNS, Kit.BUNKERS, Kit.WIRE, Kit.TRAPS, Kit.PITS, 
	Kit.MINES]
const KIT_NAME: = {Kit.NETS: "NETS", Kit.GUNS: "MACHINE GUNS", Kit.BUNKERS: "BUNKERS", Kit.WIRE: "WIRE", 
	Kit.TRAPS: "TANK TRAPS", Kit.PITS: "TANK TRENCHES", Kit.MINES: "MINES", Kit.SANDBAGS: "SANDBAGS"}


const SANDBAG_EVERY: = 14.0
const SANDBAG_END: = 6.0

static var kit: = KIT_ALL


const MIN_LEN: = 12.0
const AIM_MIN: = 2.0

const WIRE_OUT: = 16.0
const WIRE_LANE: = 5.0
const TRAPS_OUT: = 30.0
const MINES_NEAR: = 42.0
const MINES_FAR: = 66.0
const MINES_EVERY: = 24.0
const MINES_PER: = Vector2i(3, 5)
const PIT_BACK: = 28.0
const PIT_EVERY: = 110.0
const PIT_CHANCE: = 0.55

const NET_LEN: = Vector2(16.0, 26.0)
const NET_GAP: = Vector2(40.0, 80.0)

const BUNKER_EVERY: = 140.0
const BUNKER_MIN: = 60.0

const GUN_IN: = [4.0, 5.5, 3.0, 7.0, 8.5]






static func plan(raw: PackedVector2Array, face: Vector2, seed_key: String, k: = -1) -> Dictionary:
	if k < 0:
		k = kit
	var stroke: = TrenchBrush.smooth(raw)
	if stroke.size() < 2 or TrenchBrush.length_of(stroke) < MIN_LEN:
		return {}
	var f: = face.normalized() if face.length_squared() > 1e-06 else Vector2(0.0, 1.0)
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(seed_key)
	var style: = TrenchBrush.style_for(seed_key)

	var trench: = not (k & Kit.NO_TRENCH)
	if not trench:
		k &= ~ (Kit.NETS | Kit.GUNS | Kit.BUNKERS | Kit.SANDBAGS | Kit.PITS)
	var fire: = TrenchBrush.lay_line(stroke, style, f, rng) if trench else PackedVector2Array()
	var spine: = TrenchBrush.resample(stroke, 2.0)
	var arc: = TrenchBrush.arc_of(spine)
	var total: float = arc[arc.size() - 1]
	var out: = {"stroke": stroke, "fire": fire, "style": style, "face": f, "kit": k, "nets": [], 
		"guns": PackedVector2Array(), "bunkers": PackedVector2Array(), "wire": [], "traps": [], 
		"pits": [], "mines": PackedVector2Array(), "sandbags": PackedVector2Array()}

	var farc: = TrenchBrush.arc_of(fire)
	var ftotal: float = farc[farc.size() - 1] if not farc.is_empty() else 0.0
	if k & Kit.NETS:
		var d: = rng.randf_range(8.0, 24.0)
		while d < ftotal - NET_LEN.x:
			var len_net: = rng.randf_range(NET_LEN.x, NET_LEN.y)
			var piece: = TrenchBrush.piece(fire, farc, d, minf(d + len_net, ftotal - 2.0))
			if piece.size() >= 2:
				(out.nets as Array).append(piece)
			d += len_net + rng.randf_range(NET_GAP.x, NET_GAP.y)

	var guns: = PackedVector2Array()
	if k & Kit.GUNS:
		for end: float in [0.0, ftotal]:
			var inward: = 1.0 if end == 0.0 else -1.0
			guns.append(TrenchBrush.point_at(fire, farc, 
				clampf(end + inward * float(GUN_IN[0]), 0.0, ftotal), 0.0))
	out.guns = guns
	var bunkers: = PackedVector2Array()
	if k & Kit.BUNKERS and ftotal >= BUNKER_MIN:
		var n: = maxi(1, int(ftotal / BUNKER_EVERY))
		for i in n:
			bunkers.append(TrenchBrush.point_at(fire, farc, ftotal * (float(i) + 0.5) / float(n), 0.0))
	out.bunkers = bunkers


	var bags: = PackedVector2Array()
	if k & Kit.SANDBAGS:
		var d: = SANDBAG_END
		while d <= ftotal - SANDBAG_END:
			bags.append(TrenchBrush.point_at(fire, farc, d, 0.0))
			d += SANDBAG_EVERY
	out.sandbags = bags

	if k & Kit.WIRE and not trench:

		var bwire: = offset(spine, f, BLOCK_WIRE_OUT if k & Kit.TRAPS else 0.0)
		if bwire.size() >= 2:
			(out.wire as Array).append(bwire)
	elif k & Kit.WIRE:
		var wire: = offset(spine, f, WIRE_OUT)
		var warc: = TrenchBrush.arc_of(wire)
		var wtotal: float = warc[warc.size() - 1]
		if wtotal > WIRE_LANE * 4.0:
			var mid: = wtotal * 0.5
			for ab: Vector2 in [Vector2(0.0, mid - WIRE_LANE * 0.5), Vector2(mid + WIRE_LANE * 0.5, wtotal)]:
				var piece: = TrenchBrush.piece(wire, warc, ab.x, ab.y)
				if piece.size() >= 2:
					(out.wire as Array).append(piece)
		elif wire.size() >= 2:
			(out.wire as Array).append(wire)
	if k & Kit.TRAPS:
		var traps: = offset(spine, f, TRAPS_OUT) if trench else TrenchBrush.smooth(spine)
		if traps.size() >= 2:
			(out.traps as Array).append(traps)
	if k & Kit.PITS:
		var d: = rng.randf_range(20.0, PIT_EVERY * 0.6)
		var yaw: = atan2(f.x, f.y)
		while d < total - 10.0:
			if rng.randf() < PIT_CHANCE:
				var q: = _off_at(spine, arc, d, f, - PIT_BACK)
				(out.pits as Array).append([q, yaw])
			d += rng.randf_range(PIT_EVERY * 0.8, PIT_EVERY * 1.2)
	var mines: = PackedVector2Array()
	if k & Kit.MINES and not trench and k & Kit.TRAPS:


		var d: = rng.randf_range(2.0, BLOCK_MINE_EVERY.x)
		while d < total:
			mines.append(_off_at(spine, arc, d, f, rng.randf_range(BLOCK_MINE_OUT.x, BLOCK_MINE_OUT.y)))
			d += rng.randf_range(BLOCK_MINE_EVERY.x, BLOCK_MINE_EVERY.y)
	elif k & Kit.MINES and not trench:

		var d: = rng.randf_range(2.0, FIELD_EVERY.x)
		while d < total:
			var n: = rng.randi_range(FIELD_PER.x, FIELD_PER.y)
			for i in n:
				var along: = clampf(d + rng.randf_range(-4.5, 4.5), 0.0, total)
				mines.append(_off_at(spine, arc, along, f, rng.randf_range( - FIELD_HALF, FIELD_HALF)))
			d += rng.randf_range(FIELD_EVERY.x, FIELD_EVERY.y)
	elif k & Kit.MINES:
		var d: = rng.randf_range(4.0, MINES_EVERY)
		while d < total:
			var n: = rng.randi_range(MINES_PER.x, MINES_PER.y)
			for i in n:
				var along: = clampf(d + rng.randf_range(-6.0, 6.0), 0.0, total)
				mines.append(_off_at(spine, arc, along, f, rng.randf_range(MINES_NEAR, MINES_FAR)))
			d += rng.randf_range(MINES_EVERY * 0.8, MINES_EVERY * 1.25)
	out.mines = mines
	return out




static func offset(pts: PackedVector2Array, face: Vector2, by: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	if pts.size() < 2:
		return out
	for i in pts.size():
		var a: = pts[maxi(i - 1, 0)]
		var b: = pts[mini(i + 1, pts.size() - 1)]
		var t: = (b - a).normalized()
		var n: = Vector2( - t.y, t.x)
		if n.dot(face) < 0.0:
			n = - n
		out.append(pts[i] + n * by)
	return TrenchBrush.smooth(out)



static func _off_at(pts: PackedVector2Array, arc: PackedFloat32Array, d: float, face: Vector2, 
		by: float) -> Vector2:
	var a: = TrenchBrush.point_at(pts, arc, maxf(d - 1.0, 0.0), 0.0)
	var b: = TrenchBrush.point_at(pts, arc, minf(d + 1.0, arc[arc.size() - 1]), 0.0)
	var t: = (b - a).normalized()
	var n: = Vector2( - t.y, t.x)
	if n.dot(face) < 0.0:
		n = - n
	return TrenchBrush.point_at(pts, arc, d, 0.0) + n * by




static func fire_pieces(p: Dictionary, trench: TrenchNet) -> Array:
	var out: Array = []
	if p.is_empty() or trench == null or trench.runs == null:
		return out
	var dense: = TrenchBrush.dense(p.fire)
	if dense.size() < 2:
		return out
	var flags: = TrenchBrush.check_line(dense, FrontWorks.Kind.FIRE, trench, trench.runs, trench.half, 
		false, false)
	if TrenchBrush.all_ok(flags):
		out.append(p.fire)
		return out

	var round_it: = TrenchFit.planned(p.fire, dense, flags, FrontWorks.Kind.FIRE, trench, false, false)
	if round_it.size() >= 2:
		dense = TrenchBrush.dense(round_it)
		flags = TrenchBrush.check_line(dense, FrontWorks.Kind.FIRE, trench, trench.runs, trench.half, 
			false, false)
		if TrenchBrush.all_ok(flags):
			out.append(round_it)
			return out
	for r: Vector2i in TrenchBrush.ok_runs(flags, dense):
		var piece: = dense.slice(r.x, r.y + 1)
		var again: = TrenchBrush.check_line(piece, FrontWorks.Kind.FIRE, trench, trench.runs, trench.half, 
			false, false)
		if TrenchBrush.all_ok(again):
			out.append(CommandLayer._corners(piece))
		else:
			for r2: Vector2i in TrenchBrush.ok_runs(again, piece):
				out.append(CommandLayer._corners(piece.slice(r2.x, r2.y + 1)))
	return out




static func line_pieces(trench: TrenchNet, job: String, raw: PackedVector2Array, team: int, 
		opts: Dictionary) -> Array:
	var out: Array = []
	if trench == null or raw.size() < 2:
		return out
	var h = trench.line_handler(job)
	if h == null:
		return out
	var lay: Dictionary = h.layout(raw, team, opts) if trench._argc(h, &"layout") >= 3\
	else h.layout(raw, team)
	var dense: PackedVector2Array = lay.get("dense", PackedVector2Array())
	if dense.size() < 2:
		return out
	var copts: = opts.duplicate()
	for key in ["snap_a", "snap_b", "click"]:
		if lay.has(key):
			copts[key] = lay[key]
	var flags: PackedByteArray = h.check(dense, team, copts) if trench._argc(h, &"check") >= 3\
	else h.check(dense, team)
	for r: Vector2i in TrenchBrush.ok_runs(flags, dense, FieldLines.RUN_MIN):
		var piece: = CommandLayer._corners(dense.slice(r.x, r.y + 1))
		if piece.size() >= 2:
			out.append({"line": piece, "meta": opts.duplicate(), 
				"sections": TrenchBrush.sections(piece).size()})
	return out






static func price(p: Dictionary, from_step: = 0) -> int:
	if p.is_empty():
		return 0
	var c: = 0.0
	if from_step <= Step.TRENCH:
		c += float(TrenchBrush.sections(p.fire).size()) * RtsSettings.cost(CommandLayer.Tool.TRENCH)
	if from_step <= Step.FURNITURE:
		for piece: PackedVector2Array in p.nets:
			c += TrenchBrush.sections(piece).size() * RtsSettings.cost(CommandLayer.Tool.NETTING)
		c += (p.guns as PackedVector2Array).size() * RtsSettings.cost(CommandLayer.Tool.HMG)
		c += (p.bunkers as PackedVector2Array).size() * RtsSettings.cost(CommandLayer.Tool.BUNKER)
		c += (p.get("sandbags", PackedVector2Array()) as PackedVector2Array).size()\
		* RtsSettings.cost(CommandLayer.Tool.SANDBAGS)
	if from_step <= Step.WIRE:
		for piece: PackedVector2Array in p.wire:
			c += TrenchBrush.sections(piece).size() * RtsSettings.cost(CommandLayer.Tool.WIRE)
	if from_step <= Step.TRAPS:
		for piece: PackedVector2Array in p.traps:
			c += TrenchBrush.sections(piece).size() * RtsSettings.cost(CommandLayer.Tool.TANKTRAP)
	if from_step <= Step.PITS:
		c += (p.pits as Array).size() * RtsSettings.cost(CommandLayer.Tool.TANKPIT)
	if from_step <= Step.MINES:
		c += (p.mines as PackedVector2Array).size() * RtsSettings.cost(CommandLayer.Tool.MINE)
	return int(ceil(c))







static func paper_stages(p: Dictionary, side: int, centre: Vector2) -> Dictionary:
	var stages: = {}
	for n in range(1, CampaignLines.LAST + 1):
		stages[n] = {"strokes": [], "lines": [], "mines": [], "nests": [], "pits": [], "bunker_sites": [], 
			"ditches": []}
	if p.is_empty():
		return {}
	var f: Vector2 = p.face
	var fire: PackedVector2Array = p.fire
	var spans: = TrenchBrush.sections(fire).size()
	var dug: = PackedByteArray()
	dug.resize(spans)
	dug.fill(1)
	var done: = PackedFloat32Array()
	done.resize(spans)
	done.fill(-1.0)

	if fire.size() >= 2:
		stages[1].strokes.append([FrontWorks.Kind.FIRE, side, f, fire, dug, done, -1, -1])
	for piece: PackedVector2Array in p.nets:
		stages[2].lines.append([TrenchNet.JOB_NET, side, piece, PackedByteArray(), {"gen": true}, 
			PackedFloat32Array()])
	for q in (p.guns as PackedVector2Array):
		stages[2].nests.append([Vector3(q.x, 0.0, q.y), side, Vector3(f.x, 0.0, f.y), Vector3.ZERO])
	for q in (p.bunkers as PackedVector2Array):
		stages[2].bunker_sites.append([Vector3(q.x, 0.0, q.y), side])
	for piece: PackedVector2Array in p.wire:
		stages[2].lines.append([TrenchNet.JOB_WIRE, side, piece, PackedByteArray(), {"gen": true}, 
			PackedFloat32Array()])
	for piece: PackedVector2Array in p.traps:
		stages[3].lines.append([TrenchNet.JOB_TRAPS, side, piece, PackedByteArray(), {"gen": true, "rows": 1}, 
			PackedFloat32Array()])
	for pit: Array in p.pits:
		var q: Vector2 = pit[0]
		stages[3].pits.append([Vector3(q.x, 0.0, q.y), side, float(pit[1]), -1, true])
	for q in (p.mines as PackedVector2Array):
		stages[4].mines.append([q, side, false])
	var trace: Array = [_moved(fire if fire.size() >= 2 else (p.stroke as PackedVector2Array), centre)]
	var wire: Array = []
	for piece: PackedVector2Array in p.wire:
		wire.append(_moved(piece, centre))
	var traps: Array = []
	for piece: PackedVector2Array in p.traps:
		traps.append(_moved(piece, centre))
	var mines: = PackedVector2Array()
	for q in (p.mines as PackedVector2Array):
		if mines.size() < 24:
			mines.append(q + centre)

	var last: = 1
	for n in range(1, CampaignLines.LAST + 1):
		for key in stages[n]:
			if not (stages[n][key] as Array).is_empty():
				last = n
	return {"stages": stages, "trace": trace, "wire": wire, "mines": mines, "traps": traps, "ditch": [], 
		"player": true, "last": last}


static func _moved(pts: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for q in pts:
		out.append(q + by)
	return out
