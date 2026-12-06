class_name HallJamb
extends RefCounted


























static var on: bool = not UserArgs.args.has("--oldhalljambs")
static var hung: = 0
static var hung_ground: = 0


const JAMB_IN: = 0.42
const BACK: = 0.45


const STEP: = 0.62
const HALF_W: = 0.4



static func hang_all(blk) -> void :
	if not on or blk == null:
		return
	var L: PanelLayout = blk.layout
	if L == null:
		return
	for wi in L.walls.size():
		var w: PanelLayout.Wall = L.walls[wi]
		if w.exterior or w.doors.is_empty():
			continue

		if is_equal_approx(w.a.x, w.b.x):
			continue
		var run0: Vector3 = L.to_world(w.a.x, w.a.y)
		var run1: Vector3 = L.to_world(w.b.x, w.b.y)
		var dir: Vector3 = (run1 - run0).normalized()
		for k in range(0, int(blk.storeys)):
			if int(blk.cell[blk.chunk_index(w.section, k)]) == 0:
				continue
			for d: Dictionary in L.doorways(w, k):
				var pos_room: int = int(d.pos)
				var neg_room: int = int(d.neg)

				if pos_room != PanelLayout.Room.HALL and neg_room != PanelLayout.Room.HALL:
					continue
				if pos_room == PanelLayout.Room.STAIR or neg_room == PanelLayout.Room.STAIR:
					continue
				var into: Vector3 = L.v_dir() * (-1.0 if pos_room == PanelLayout.Room.HALL else 1.0)
				var mid: Vector3 = run0 + dir * float(d.at)
				var lat: float = maxf(float(d.w) * 0.5 - JAMB_IN, 0.0)
				for sg: float in [-1.0, 1.0]:
					var flat: Vector3 = mid + dir * sg * lat + into * (float(w.t) * 0.5 + BACK)
					var pos: = Vector3(flat.x, L.floor_y(k), flat.z)
					var cp: CoverPoint = null
					if k == 0:


						cp = CoverPoint.new()
						cp.position = pos
						cp.normal = - dir * sg
						cp.kind = CoverPoint.Kind.HIGH
						blk.slots.append(cp)
						hung_ground += 1
					else:
						cp = blk._slot(pos, - dir * sg, CoverPoint.Kind.HIGH, w.section, k)
					cp.lean_axis = - into
					cp.hall = true
					cp.half_width = HALF_W
					cp.step = STEP
					hung += 1
