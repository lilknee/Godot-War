class_name BarnInside
extends RefCounted
















const TWINE: = Color(0.2, 0.16, 0.1)
const IRON: = Color(0.11, 0.1, 0.095)
const RUST: = Color(0.3, 0.17, 0.09)
const BURLAP: = [Color(0.56, 0.46, 0.32), Color(0.5, 0.42, 0.3), Color(0.6, 0.52, 0.38), Color(0.47, 0.4, 0.29)]
const BALE_TINT: = [Color(1.0, 0.95, 0.78), Color(0.92, 0.9, 0.8), Color(0.98, 1.0, 0.8), Color(1.04, 0.94, 0.74), 
	Color(0.86, 0.84, 0.76)]

const BALE: = Vector3(0.92, 0.36, 0.46)


static var made: = {}




static func build(kit: MeshKit, ctx: Dictionary, kind: String, la: float, lc: float, h: float) -> void :
	var r: RandomNumberGenerator = ctx.r
	match kind:
		"hay":
			_stack(kit, ctx, r, la, lc, h, true)
			_fork(kit, ctx, r, la, lc, h)
		"hay_row":
			_stack(kit, ctx, r, la, lc, h, false)
		"partition":
			_partition(kit, ctx, r, la, lc, h)
		"manger":
			_manger(kit, ctx, r, la, lc, h)
		"bench":
			_bench(kit, ctx, r, la, lc, h)
		"sacks":
			_sacks(kit, ctx, r, la, lc, h)
		"barrels":
			_barrels(kit, ctx, r, la, lc, h)
	made[kind] = int(made.get(kind, 0)) + 1




static func _bx(kit: MeshKit, m: Material, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, 
		tint: = Color.WHITE) -> void :
	if x1 - x0 < 0.004 or y1 - y0 < 0.004 or z1 - z0 < 0.004:
		return
	kit.box(m, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, y1 - y0, z1 - z0), 
		Basis.IDENTITY, tint)



static func _g(tint: Color, axis: int) -> Color:
	return Color(tint.r, tint.g, tint.b, [1.0, 0.5, 0.0][axis])






static func _stack(kit: MeshKit, ctx: Dictionary, r: RandomNumberGenerator, la: float, lc: float, h: float, 
		tall: bool) -> void :
	var straw: Material = ctx.straw
	var tw: Material = ctx.iron
	var courses: = maxi(1, int(round(h / BALE.y)))
	var ch: = h / float(courses)
	for k in courses:
		var y0: = float(k) * ch
		var along_x: = (k % 2) == 0

		var bl: = BALE.x if along_x else BALE.z
		var bw: = BALE.z if along_x else BALE.x
		var nx: = maxi(1, int(round(la / bl)))
		var nz: = maxi(1, int(round(lc / bw)))
		var sx: = la / float(nx)
		var sz: = lc / float(nz)
		var top: = k == courses - 1
		for ix in nx:
			for iz in nz:
				var seen: = top or iz == 0 or iz == nz - 1 or ix == 0 or ix == nx - 1
				if not seen:
					continue

				if top and tall and iz >= nz - 1 and r.randf() < 0.18:
					continue
				var jx: = r.randf_range(-0.03, 0.03)
				var jz: = r.randf_range(-0.025, 0.025)
				var x0: = float(ix) * sx + 0.012 + jx
				var x1: = float(ix + 1) * sx - 0.012 + jx
				var z0: = float(iz) * sz + 0.01 + jz
				var z1: = float(iz + 1) * sz - 0.01 + jz
				x0 = clampf(x0, 0.0, la)
				x1 = clampf(x1, 0.0, la)
				z0 = clampf(z0, 0.0, lc)
				z1 = clampf(z1, 0.0, lc)
				var y1: = y0 + ch - 0.006 + (r.randf_range(-0.025, 0.02) if top else 0.0)
				var tint: Color = BALE_TINT[r.randi() % BALE_TINT.size()]
				_bx(kit, straw, x0, x1, y0 + 0.004, y1, z0, z1, tint)

				for f: float in [0.28, 0.72]:
					if along_x:
						var tx: = lerpf(x0, x1, f)
						_bx(kit, tw, tx - 0.008, tx + 0.008, y0 + 0.002, y1 + 0.006, z0 - 0.006, z1 + 0.006, TWINE)
					else:
						var tz: = lerpf(z0, z1, f)
						_bx(kit, tw, x0 - 0.006, x1 + 0.006, y0 + 0.002, y1 + 0.006, tz - 0.008, tz + 0.008, TWINE)



static func _fork(kit: MeshKit, ctx: Dictionary, r: RandomNumberGenerator, la: float, lc: float, h: float) -> void :
	var tim: Material = ctx.timber
	var ir: Material = ctx.iron
	var foot: = Vector3(r.randf_range(la * 0.3, la * 0.7), h - 0.05, lc - 0.35)
	var lean: = Vector3(r.randf_range(-0.35, 0.35), 1.0, 0.45).normalized()
	var top: = foot + lean * 1.45
	BuildingGen._beam(kit, tim, Color(1, 1, 1, 1), foot, top, Vector3(0, 0, 1), 0.035, 0.035)

	for t: float in [-0.07, 0.0, 0.07]:
		var a: = foot + Vector3(t, 0.0, 0.0)
		BuildingGen._beam(kit, ir, IRON, a, a - lean * 0.32, Vector3(0, 0, 1), 0.012, 0.012)






static func _partition(kit: MeshKit, ctx: Dictionary, r: RandomNumberGenerator, la: float, lc: float, h: float) -> void :
	var tim: Material = ctx.timber
	var wd: Material = ctx.wood
	var along_x: = la >= lc
	var run: = la if along_x else lc
	var post: = 0.13
	var rails: = 3
	for e: float in [0.0, run - post]:
		if along_x:
			_bx(kit, tim, e, e + post, 0.0, h + 0.08, lc * 0.5 - post * 0.5, lc * 0.5 + post * 0.5, _g(Color.WHITE, 0))
		else:
			_bx(kit, tim, la * 0.5 - post * 0.5, la * 0.5 + post * 0.5, 0.0, h + 0.08, e, e + post, _g(Color.WHITE, 0))
	for k in rails:
		var y0: = 0.22 + float(k) * (h - 0.36) / float(rails)
		var tint: = Color(r.randf_range(0.85, 1.05), r.randf_range(0.85, 1.0), r.randf_range(0.8, 0.95))
		if along_x:
			_bx(kit, wd, post - 0.01, run - post + 0.01, y0, y0 + 0.2, lc * 0.5 - 0.022, lc * 0.5 + 0.022, _g(tint, 1))
		else:
			_bx(kit, wd, la * 0.5 - 0.022, la * 0.5 + 0.022, y0, y0 + 0.2, post - 0.01, run - post + 0.01, _g(tint, 2))
	if along_x:
		_bx(kit, tim, 0.0, la, h - 0.07, h, lc * 0.5 - 0.06, lc * 0.5 + 0.06, _g(Color.WHITE, 1))
	else:
		_bx(kit, tim, la * 0.5 - 0.06, la * 0.5 + 0.06, h - 0.07, h, 0.0, lc, _g(Color.WHITE, 2))



static func _manger(kit: MeshKit, ctx: Dictionary, r: RandomNumberGenerator, la: float, lc: float, h: float) -> void :
	var tim: Material = ctx.timber
	var wd: Material = ctx.wood
	var along_x: = la >= lc
	var b0: = h * 0.45
	if along_x:
		for z0: float in [0.0, lc - 0.06]:
			_bx(kit, wd, 0.0, la, b0, h, z0, z0 + 0.06, _g(Color.WHITE, 1))
		for e: float in [0.0, la - 0.06]:
			_bx(kit, wd, e, e + 0.06, b0, h, 0.06, lc - 0.06, _g(Color.WHITE, 2))
		for lx: float in [0.08, la - 0.16]:
			_bx(kit, tim, lx, lx + 0.08, 0.0, b0, lc * 0.5 - 0.04, lc * 0.5 + 0.04, _g(Color.WHITE, 0))
	else:
		for x0: float in [0.0, la - 0.06]:
			_bx(kit, wd, x0, x0 + 0.06, b0, h, 0.0, lc, _g(Color.WHITE, 2))
		for e2: float in [0.0, lc - 0.06]:
			_bx(kit, wd, 0.06, la - 0.06, b0, h, e2, e2 + 0.06, _g(Color.WHITE, 1))
		for lz: float in [0.08, lc - 0.16]:
			_bx(kit, tim, la * 0.5 - 0.04, la * 0.5 + 0.04, 0.0, b0, lz, lz + 0.08, _g(Color.WHITE, 0))
	_bx(kit, wd, 0.06, la - 0.06, b0, b0 + 0.05, 0.06, lc - 0.06, _g(Color.WHITE, 1))

	_bx(kit, ctx.straw, 0.07, la - 0.07, b0 + 0.05, h + 0.05, 0.07, lc - 0.07, BALE_TINT[r.randi() % 3])




static func _bench(kit: MeshKit, ctx: Dictionary, r: RandomNumberGenerator, la: float, lc: float, h: float) -> void :
	var tim: Material = ctx.timber
	var wd: Material = ctx.wood
	var ir: Material = ctx.iron

	var pl: = (lc - 0.04) / 3.0
	for k in 3:
		_bx(kit, wd, 0.0, la, h - 0.06, h, 0.02 + float(k) * pl, 0.02 + float(k + 1) * pl - 0.008, 
			_g(Color(r.randf_range(0.9, 1.05), 0.95, 0.9), 1))
	_bx(kit, tim, 0.06, la - 0.06, h - 0.16, h - 0.06, 0.06, 0.12, _g(Color.WHITE, 1))
	for lx: float in [0.06, la - 0.14]:
		for lz: float in [0.06, lc - 0.14]:
			_bx(kit, tim, lx, lx + 0.08, 0.0, h - 0.06, lz, lz + 0.08, _g(Color.WHITE, 0))
	_bx(kit, wd, 0.08, la - 0.08, 0.16, 0.2, 0.08, lc - 0.08, _g(Color(0.85, 0.82, 0.78), 1))

	var w0: bool = bool(ctx.get("wall_z0", false))
	var room_z: = lc + 0.14 if w0 else -0.14
	var near_room: = lc - 0.18 if w0 else 0.02

	_bx(kit, ir, 0.04, 0.22, h, h + 0.12, near_room, near_room + 0.16, IRON)
	_bx(kit, ir, 0.1, 0.16, h + 0.02, h + 0.06, minf(room_z, near_room), maxf(room_z, near_room + 0.16), IRON)

	_bx(kit, wd, la * 0.55, la * 0.55 + 0.3, h, h + 0.12, 0.18, 0.4, _g(Color(0.8, 0.72, 0.6), 1))
	_bx(kit, ir, la * 0.25, la * 0.25 + 0.55, h, h + 0.006, 0.3, 0.44, Color(0.42, 0.42, 0.42))
	_bx(kit, tim, la * 0.25 + 0.55, la * 0.25 + 0.68, h, h + 0.035, 0.32, 0.42, _g(Color(0.7, 0.5, 0.35), 1))
	_bx(kit, ir, la * 0.8, la * 0.8 + 0.12, h, h + 0.16, lc * 0.5, lc * 0.5 + 0.12, RUST)

	var wall: = 0.035 if w0 else lc - 0.035
	var hx: = 0.25
	var tools: = ["fork", "rake", "spade", "scythe"]
	for i in tools.size():
		if hx > la - 0.2:
			break
		var t: String = tools[(i + r.randi() % 4) % 4]
		_tool(kit, tim, ir, t, hx, wall, 1.0 if w0 else -1.0)
		hx += la / float(tools.size()) * r.randf_range(0.85, 1.05)

	_bx(kit, tim, 0.0, la, 1.86, 1.94, wall - 0.03, wall + 0.03, _g(Color.WHITE, 1))



static func _tool(kit: MeshKit, tim: Material, ir: Material, kind: String, x: float, wall: float, out: = -1.0) -> void :
	var foot: = Vector3(x, 0.95, wall + out * 0.04)
	var top: = Vector3(x, 2.25, wall + out * 0.04)
	match kind:
		"scythe":
			BuildingGen._beam(kit, tim, Color(1, 1, 1, 1), foot + Vector3(0.0, 0.1, 0.0), top + Vector3(0.12, 0.0, 0.0), 
				Vector3(0, 0, 1), 0.035, 0.035)
			BuildingGen._beam(kit, ir, Color(0.36, 0.36, 0.37), top + Vector3(0.12, -0.02, 0.0), 
				top + Vector3(-0.55, -0.18, 0.0), Vector3(0, 0, 1), 0.07, 0.01)
		_:
			BuildingGen._beam(kit, tim, Color(1, 1, 1, 1), foot, top, Vector3(0, 0, 1), 0.032, 0.032)
			var head: = top + Vector3(0.0, 0.02, 0.0)
			match kind:
				"fork":
					for t: float in [-0.08, 0.0, 0.08]:
						_bx(kit, ir, head.x + t - 0.006, head.x + t + 0.006, head.y, head.y + 0.3, head.z - 0.006, 
							head.z + 0.006, IRON)
					_bx(kit, ir, head.x - 0.1, head.x + 0.1, head.y - 0.02, head.y + 0.02, head.z - 0.01, 
						head.z + 0.01, IRON)
				"rake":
					_bx(kit, tim, head.x - 0.24, head.x + 0.24, head.y, head.y + 0.05, head.z - 0.02, head.z + 0.02, 
						_g(Color.WHITE, 1))
					for t2 in 9:
						var tx: = head.x - 0.22 + float(t2) * 0.055
						_bx(kit, tim, tx - 0.008, tx + 0.008, head.y + 0.05, head.y + 0.14, head.z - 0.008, 
							head.z + 0.008, Color(1, 1, 1, 1))
				_:
					_bx(kit, ir, head.x - 0.1, head.x + 0.1, head.y, head.y + 0.28, head.z - 0.008, head.z + 0.008, 
						RUST)





static func _sacks(kit: MeshKit, ctx: Dictionary, r: RandomNumberGenerator, la: float, lc: float, h: float) -> void :
	var cloth: Material = BuildingGen.vertex_material(0.96)
	var n: = maxi(2, int(la / 0.5))
	var w: = la / float(n)
	for k in 2:
		var y0: = float(k) * h * 0.48
		var count: = n if k == 0 else n - 1
		for i in count:
			var x0: = float(i) * w + (w * 0.5 if k == 1 else 0.0) + 0.02
			var col: Color = BURLAP[r.randi() % BURLAP.size()]
			var sh: = h * 0.48 + r.randf_range(-0.03, 0.02)
			var z0: = 0.05 + r.randf_range(0.0, 0.08)
			var z1: = lc - 0.03 - r.randf_range(0.0, 0.08)
			_bx(kit, cloth, x0, x0 + w - 0.04, y0, y0 + sh, z0, z1, col)
			_bx(kit, cloth, x0 + 0.04, x0 + w - 0.08, y0 + sh - 0.02, y0 + sh + 0.04, z0 + 0.06, z1 - 0.06, col.darkened(0.08))

			var nz: = (z0 + z1) * 0.5
			_bx(kit, cloth, x0 + w * 0.5 - 0.08, x0 + w * 0.5 + 0.06, y0 + sh + 0.04, y0 + sh + 0.12, nz - 0.07, nz + 0.07, 
				col.darkened(0.15))



static func _barrels(kit: MeshKit, ctx: Dictionary, r: RandomNumberGenerator, la: float, lc: float, h: float) -> void :
	var tim: Material = ctx.timber
	var ir: Material = ctx.iron
	var rad: = minf(lc * 0.5 - 0.03, la * 0.25 - 0.02)
	for i in 2:
		var cx: = la * (0.25 + 0.5 * float(i))
		var cz: = lc * 0.5 + r.randf_range(-0.03, 0.03)
		var bh: = h - r.randf_range(0.0, 0.08)
		_barrel(kit, tim, ir, Vector3(cx, 0.0, cz), rad, bh, r.randf() * TAU)


static func _barrel(kit: MeshKit, tim: Material, ir: Material, c: Vector3, rad: float, h: float, turn: float) -> void :
	var sides: = 10

	var ys: = [0.0, h * 0.5, h]
	var rs: = [rad * 0.88, rad, rad * 0.88]
	for s in 2:
		for k in sides:
			var a0: = turn + TAU * float(k) / float(sides)
			var a1: = turn + TAU * float(k + 1) / float(sides)
			var p0: = c + Vector3(cos(a0) * rs[s], ys[s], sin(a0) * rs[s])
			var p1: = c + Vector3(cos(a1) * rs[s], ys[s], sin(a1) * rs[s])
			var q0: = c + Vector3(cos(a0) * rs[s + 1], ys[s + 1], sin(a0) * rs[s + 1])
			var q1: = c + Vector3(cos(a1) * rs[s + 1], ys[s + 1], sin(a1) * rs[s + 1])
			var mid: = (a0 + a1) * 0.5
			var nrm: = Vector3(cos(mid), 0.0, sin(mid))
			kit.quad(tim, p0, p1, q1, q0, nrm, Color(0.86, 0.74, 0.62, 1.0))

	var lid: = PackedVector3Array()
	for k2 in sides:
		var a: = turn + TAU * float(k2) / float(sides)
		lid.append(c + Vector3(cos(a) * rs[2], h, sin(a) * rs[2]))
	kit.poly(tim, lid, Vector3.UP, Color(0.7, 0.6, 0.5, 0.5))

	for hy: float in [0.06, h * 0.38, h * 0.62, h - 0.06]:
		var rr: float = lerpf(rad * 0.88, rad, 1.0 - absf(hy - h * 0.5) / (h * 0.5)) + 0.006
		for k3 in sides:
			var a0: = turn + TAU * float(k3) / float(sides)
			var a1: = turn + TAU * float(k3 + 1) / float(sides)
			var mid: = (a0 + a1) * 0.5
			var nrm: = Vector3(cos(mid), 0.0, sin(mid))
			var p0: = c + Vector3(cos(a0) * rr, hy - 0.025, sin(a0) * rr)
			var p1: = c + Vector3(cos(a1) * rr, hy - 0.025, sin(a1) * rr)
			kit.quad(ir, p0, p1, p1 + Vector3.UP * 0.05, p0 + Vector3.UP * 0.05, nrm, IRON)
