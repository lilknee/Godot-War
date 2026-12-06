class_name HouseFurniture
extends RefCounted





















static var on: bool = not UserArgs.args.has("--oldhousefurniture") and not UserArgs.args.has("--oldhouseinside")

enum Kind{WARDROBE, BOOKCASE, CUPBOARD, SIDEBOARD, COUNTER, TABLE, BED, SOFA, STOVE, CRATES, CHEST}
const KIND_NAME: = ["wardrobe", "bookcase", "cupboard", "sideboard", "counter", "table", "bed", "sofa", "stove", 
	"crates", "chest"]

const WOODS: = [Color(0.36, 0.24, 0.15), Color(0.3, 0.2, 0.13), Color(0.44, 0.31, 0.19), Color(0.25, 0.17, 0.12)]
const CLOTHS: = [Color(0.46, 0.2, 0.18), Color(0.22, 0.33, 0.44), Color(0.27, 0.39, 0.27), Color(0.5, 0.42, 0.27), 
	Color(0.38, 0.3, 0.42)]
const BOOKS: = [Color(0.55, 0.16, 0.14), Color(0.16, 0.3, 0.48), Color(0.2, 0.4, 0.24), Color(0.62, 0.5, 0.22), 
	Color(0.3, 0.22, 0.18), Color(0.7, 0.66, 0.58), Color(0.42, 0.2, 0.36)]
const WHITE: = Color(0.84, 0.83, 0.79)
const ENAMEL: = Color(0.8, 0.81, 0.8)
const STEEL: = Color(0.52, 0.54, 0.55)
const DARK: = Color(0.07, 0.065, 0.06)
const GLASS: = Color(0.12, 0.16, 0.19)


static var made: = 0
static var by_kind: = {}




static func stand(gen, p: Vector3, size: Vector3, front: Vector3, role: = 0) -> int:
	var id: int = gen._arena.add_box(p, size, null, 
		{"dress": false, "frail": true, "breaks": true, "rammable": true, "dry": Vector3.UP})
	if id < 0:
		return id
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(p.x * 20.0), roundi(size.y * 100.0), roundi(p.z * 20.0)))


	var along_x: bool = size.x >= size.z
	var w: float = size.x if along_x else size.z
	var d: float = size.z if along_x else size.x
	var f: = front
	if f.length_squared() < 0.01 or (absf(f.x) > 0.5) == along_x:
		f = (Vector3(0, 0, 1) if along_x else Vector3(1, 0, 0)) * (1.0 if rng.randf() < 0.5 else -1.0)
	var kind: = _kind(w, d, size.y, rng, role)
	var kit: = MeshKit.new()
	var mat: Material = BuildingGen.vertex_material(0.86)
	_build(kit, mat, kind, w, d, size.y, rng)
	var mi: = MeshInstance3D.new()
	mi.mesh = kit.commit()

	var zx: = Vector3(f.x, 0.0, f.z).normalized()
	mi.transform = Transform3D(Basis(Vector3(zx.z, 0.0, - zx.x), Vector3.UP, zx), p)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = HouseInside.always

	mi.set_meta(&"piece", [id, kind, f.normalized(), size, p])
	gen._arena.add_child(mi)
	gen._b.parts.append(mi)
	gen._b.inside_parts.append(mi)
	gen._arena.attach_skin(id, mi, Vector3.ZERO)
	made += 1
	by_kind[kind] = int(by_kind.get(kind, 0)) + 1
	return id





static func _kind(w: float, d: float, h: float, rng: RandomNumberGenerator, role: = 0) -> int:
	if h >= 2.2 and minf(w, d) >= 1.0:
		return Kind.STOVE
	var tall: bool = h >= 1.6
	var long_low: bool = d <= 0.8 and w >= 1.7
	var run: bool = d <= 0.8
	match role:
		1:
			if tall:
				return [Kind.BOOKCASE, Kind.CUPBOARD, Kind.BOOKCASE][rng.randi() % 3]
			if long_low:
				return Kind.SOFA
			if run:
				return Kind.SIDEBOARD
			return Kind.TABLE
		2:
			if tall:
				return Kind.CUPBOARD
			if long_low or run:
				return Kind.COUNTER
			return Kind.TABLE
		3:
			if tall:
				return Kind.WARDROBE
			if long_low:
				return Kind.BED
			if run:
				return Kind.SIDEBOARD
			return [Kind.CHEST, Kind.TABLE][rng.randi() % 2]
		4:
			if tall:
				return Kind.WARDROBE
			if run:
				return Kind.SIDEBOARD
			return [Kind.CHEST, Kind.CRATES][rng.randi() % 2]
	if tall:
		return [Kind.WARDROBE, Kind.BOOKCASE, Kind.CUPBOARD][rng.randi() % 3]
	if long_low:
		return [Kind.BED, Kind.SOFA, Kind.SOFA][rng.randi() % 3]
	if run:
		return [Kind.SIDEBOARD, Kind.COUNTER, Kind.SIDEBOARD][rng.randi() % 3]
	return [Kind.TABLE, Kind.TABLE, Kind.CRATES, Kind.CHEST][rng.randi() % 4]



static func _bx(kit: MeshKit, mat: Material, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, 
		col: Color) -> void :
	if x1 - x0 < 0.004 or y1 - y0 < 0.004 or z1 - z0 < 0.004:
		return
	kit.box(mat, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, y1 - y0, z1 - z0), 
		Basis.IDENTITY, col)


static func _build(kit: MeshKit, mat: Material, kind: int, w: float, d: float, h: float, 
		rng: RandomNumberGenerator) -> void :
	var hw: = w * 0.5
	var hd: = d * 0.5
	var wood: Color = WOODS[rng.randi() % WOODS.size()]
	var cloth: Color = CLOTHS[rng.randi() % CLOTHS.size()]
	match kind:
		Kind.WARDROBE:
			_bx(kit, mat, - hw + 0.02, hw - 0.02, 0.0, 0.09, - hd + 0.02, hd - 0.04, wood.darkened(0.35))
			_bx(kit, mat, - hw + 0.01, hw - 0.01, 0.09, h - 0.07, - hd + 0.01, hd - 0.02, wood)
			_bx(kit, mat, - hw, hw, h - 0.07, h, - hd, hd, wood.darkened(0.18))

			_bx(kit, mat, - hw + 0.05, -0.012, 0.14, h - 0.12, hd - 0.02, hd - 0.006, wood.lightened(0.1))
			_bx(kit, mat, 0.012, hw - 0.05, 0.14, h - 0.12, hd - 0.02, hd - 0.006, wood.lightened(0.1))
			_bx(kit, mat, -0.07, -0.04, h * 0.5, h * 0.5 + 0.05, hd - 0.006, hd + 0.012, STEEL)
			_bx(kit, mat, 0.04, 0.07, h * 0.5, h * 0.5 + 0.05, hd - 0.006, hd + 0.012, STEEL)
		Kind.BOOKCASE:
			_bx(kit, mat, - hw, hw, 0.0, h, - hd, - hd + 0.03, wood.darkened(0.25))
			_bx(kit, mat, - hw, - hw + 0.035, 0.0, h, - hd + 0.03, hd, wood)
			_bx(kit, mat, hw - 0.035, hw, 0.0, h, - hd + 0.03, hd, wood)
			var shelves: = maxi(3, int(h / 0.42))
			var step: = (h - 0.04) / float(shelves)
			for k in shelves + 1:
				var sy: = float(k) * step
				_bx(kit, mat, - hw + 0.035, hw - 0.035, sy, sy + 0.035, - hd + 0.03, hd - 0.01, wood.lightened(0.06))
				if k == shelves:
					break

				var x: = - hw + 0.05
				while x < hw - 0.09:
					var bw: = rng.randf_range(0.035, 0.085)
					if rng.randf() < 0.82:
						var bh: = rng.randf_range(0.6, 0.92) * (step - 0.06)
						_bx(kit, mat, x, minf(x + bw - 0.004, hw - 0.05), sy + 0.035, sy + 0.035 + bh, 
							- hd + 0.06, hd - 0.03 - rng.randf_range(0.0, 0.05), BOOKS[rng.randi() % BOOKS.size()])
					x += bw
		Kind.CUPBOARD:
			var low: = minf(0.92, h * 0.5)
			_bx(kit, mat, - hw, hw, 0.0, low, - hd, hd - 0.01, wood)
			_bx(kit, mat, - hw - 0.015, hw + 0.015, low, low + 0.04, - hd, hd, wood.lightened(0.12))
			_bx(kit, mat, - hw + 0.06, -0.01, 0.1, low - 0.06, hd - 0.01, hd + 0.004, wood.lightened(0.08))
			_bx(kit, mat, 0.01, hw - 0.06, 0.1, low - 0.06, hd - 0.01, hd + 0.004, wood.lightened(0.08))

			_bx(kit, mat, - hw + 0.02, hw - 0.02, low + 0.04, h - 0.05, - hd, hd - 0.14, wood.darkened(0.1))
			_bx(kit, mat, - hw + 0.07, -0.02, low + 0.12, h - 0.13, hd - 0.14, hd - 0.13, GLASS)
			_bx(kit, mat, 0.02, hw - 0.07, low + 0.12, h - 0.13, hd - 0.14, hd - 0.13, GLASS)
			for k in 3:
				var px: = - hw + 0.14 + float(k) * (w - 0.28) * 0.5
				_bx(kit, mat, px - 0.05, px + 0.05, low + 0.2 + float(k % 2) * 0.32, low + 0.3 + float(k % 2) * 0.32, 
					hd - 0.129, hd - 0.122, WHITE)
			_bx(kit, mat, - hw, hw, h - 0.05, h, - hd, hd - 0.1, wood.darkened(0.2))
		Kind.SIDEBOARD:
			_bx(kit, mat, - hw + 0.02, hw - 0.02, 0.0, 0.07, - hd + 0.02, hd - 0.04, wood.darkened(0.35))
			_bx(kit, mat, - hw + 0.01, hw - 0.01, 0.07, h - 0.04, - hd + 0.01, hd - 0.015, wood)
			_bx(kit, mat, - hw, hw, h - 0.04, h, - hd, hd, wood.lightened(0.14))
			var n: = 3 if w > 1.3 else 2
			for k in n:
				var x0: = - hw + 0.05 + float(k) * (w - 0.1) / float(n)
				var x1: = x0 + (w - 0.1) / float(n) - 0.03
				_bx(kit, mat, x0, x1, 0.12, h - 0.1, hd - 0.015, hd - 0.003, wood.lightened(0.08))
				_bx(kit, mat, (x0 + x1) * 0.5 - 0.04, (x0 + x1) * 0.5 + 0.04, h * 0.55, h * 0.55 + 0.025, hd - 0.003, 
					hd + 0.012, STEEL)

			if rng.randf() < 0.55 and h < 1.2:
				_bx(kit, mat, -0.27, 0.27, h, h + 0.38, - hd + 0.06, hd - 0.1, DARK.lightened(0.08))
				_bx(kit, mat, -0.22, 0.14, h + 0.05, h + 0.33, hd - 0.1, hd - 0.094, GLASS.lightened(0.12))
			elif h < 1.2:
				_bx(kit, mat, - hw * 0.5, hw * 0.5, h, h + 0.008, - hd + 0.08, hd - 0.08, WHITE)
				_bx(kit, mat, -0.05, 0.05, h + 0.008, h + 0.2, -0.05, 0.05, cloth)
		Kind.COUNTER:
			var paint: = [Color(0.72, 0.7, 0.62), Color(0.5, 0.58, 0.62), Color(0.56, 0.62, 0.52)][rng.randi() % 3] as Color
			_bx(kit, mat, - hw + 0.02, hw - 0.02, 0.0, 0.1, - hd + 0.02, hd - 0.06, DARK.lightened(0.1))
			_bx(kit, mat, - hw, hw * 0.3, 0.1, h - 0.04, - hd, hd - 0.02, paint)
			_bx(kit, mat, - hw - 0.01, hw * 0.3 + 0.01, h - 0.04, h, - hd, hd, Color(0.62, 0.6, 0.56))
			for k in 2:
				var c0: = - hw + 0.05 + float(k) * (hw * 1.3 - 0.07) * 0.5
				_bx(kit, mat, c0, c0 + (hw * 1.3 - 0.07) * 0.5 - 0.03, 0.16, h - 0.1, hd - 0.02, hd - 0.008, 
					paint.lightened(0.1))

			_bx(kit, mat, - hw + 0.12, - hw + 0.52, h, h + 0.006, - hd + 0.1, hd - 0.12, STEEL.darkened(0.45))
			_bx(kit, mat, - hw + 0.3, - hw + 0.34, h, h + 0.2, - hd + 0.04, - hd + 0.08, STEEL)
			_bx(kit, mat, hw * 0.3 + 0.02, hw, 0.0, h - 0.02, - hd, hd - 0.02, ENAMEL)
			_bx(kit, mat, hw * 0.3 + 0.02, hw, h - 0.02, h, - hd, hd - 0.02, DARK.lightened(0.05))
			var sx: = (hw * 0.3 + 0.02 + hw) * 0.5
			for k in 4:
				var rx: = sx + (0.13 if k % 2 == 0 else -0.13)
				var rz: = -0.01 + (0.13 if k < 2 else -0.13)
				_bx(kit, mat, rx - 0.07, rx + 0.07, h, h + 0.012, rz - 0.07, rz + 0.07, DARK.lightened(0.18))
			_bx(kit, mat, hw * 0.3 + 0.08, hw - 0.06, 0.2, h - 0.2, hd - 0.02, hd - 0.008, DARK.lightened(0.04))
		Kind.TABLE:
			var top: = wood.lightened(0.16)
			_bx(kit, mat, - hw, hw, h - 0.05, h, - hd, hd, top)
			_bx(kit, mat, - hw + 0.07, hw - 0.07, h - 0.14, h - 0.05, - hd + 0.07, hd - 0.07, wood.darkened(0.15))
			for sxn: float in [-1.0, 1.0]:
				for szn: float in [-1.0, 1.0]:
					var lx: = sxn * (hw - 0.11)
					var lz: = szn * (hd - 0.11)
					_bx(kit, mat, lx - 0.04, lx + 0.04, 0.0, h - 0.14, lz - 0.04, lz + 0.04, wood)

			if rng.randf() < 0.6:
				_bx(kit, mat, - hw * 0.62, hw * 0.62, h, h + 0.006, - hd * 0.62, hd * 0.62, 
					WHITE if rng.randf() < 0.5 else cloth.lightened(0.25))

			var spots: Array = []
			for gx in 3:
				for gz in 2:
					spots.append(Vector2((float(gx) - 1.0) * hw * 0.42, (float(gz) - 0.5) * hd * 0.6))
			var jit: float = clampf((hw * 0.42 - 0.19) * 0.5, 0.0, 0.03)
			for k in mini(2 + rng.randi() % 3, spots.size()):
				var si: int = rng.randi() % spots.size()
				var sp: Vector2 = spots[si]
				spots.remove_at(si)
				var ix: = sp.x + rng.randf_range( - jit, jit)
				var iz: = sp.y
				var tall_it: bool = rng.randf() < 0.35
				_bx(kit, mat, ix - (0.04 if tall_it else 0.09), ix + (0.04 if tall_it else 0.09), h + 0.006, 
					h + (0.2 if tall_it else 0.03), iz - (0.04 if tall_it else 0.09), iz + (0.04 if tall_it else 0.09), 
					GLASS.lightened(0.2) if tall_it else WHITE)
		Kind.BED:
			var mh: = minf(0.46, h * 0.56)



			_bx(kit, mat, - hw + 0.05, hw - 0.04, 0.12, mh - 0.14, - hd + 0.006, hd - 0.006, wood)
			for sxn: float in [-1.0, 1.0]:
				for szn: float in [-1.0, 1.0]:
					_bx(kit, mat, sxn * (hw - 0.05) - 0.04, sxn * (hw - 0.05) + 0.04, 0.0, 0.12, 
						szn * (hd - 0.05) - 0.04, szn * (hd - 0.05) + 0.04, wood.darkened(0.2))
			_bx(kit, mat, - hw + 0.03, hw - 0.03, mh - 0.14, mh, - hd + 0.02, hd - 0.02, WHITE)

			_bx(kit, mat, - hw * 0.3, hw - 0.03, mh, mh + 0.05, - hd + 0.015, hd - 0.015, cloth)
			_bx(kit, mat, - hw * 0.42, - hw * 0.3, mh, mh + 0.06, - hd + 0.015, hd - 0.015, cloth.lightened(0.3))
			_bx(kit, mat, - hw + 0.1, - hw * 0.5, mh, mh + 0.1, - hd + 0.1, hd - 0.1, WHITE.lightened(0.1))
			_bx(kit, mat, - hw, - hw + 0.05, 0.0, h, - hd, hd, wood.darkened(0.1))
			_bx(kit, mat, hw - 0.04, hw, 0.0, mh + 0.16, - hd, hd, wood.darkened(0.1))
		Kind.SOFA:
			var sh: = minf(0.42, h * 0.52)
			_bx(kit, mat, - hw + 0.02, hw - 0.02, 0.0, 0.1, - hd + 0.04, hd - 0.06, DARK.lightened(0.08))
			_bx(kit, mat, - hw, hw, 0.1, sh, - hd, hd, cloth.darkened(0.12))
			_bx(kit, mat, - hw, hw, sh, h, - hd, - hd + 0.2, cloth.darkened(0.2))
			_bx(kit, mat, - hw, - hw + 0.16, sh, sh + 0.2, - hd + 0.2, hd, cloth.darkened(0.2))
			_bx(kit, mat, hw - 0.16, hw, sh, sh + 0.2, - hd + 0.2, hd, cloth.darkened(0.2))
			var seats: = 3 if w > 1.7 else 2
			for k in seats:
				var c0: = - hw + 0.18 + float(k) * (w - 0.36) / float(seats)
				_bx(kit, mat, c0, c0 + (w - 0.36) / float(seats) - 0.02, sh, sh + 0.07, - hd + 0.2, hd - 0.02, cloth)
				_bx(kit, mat, c0 + 0.02, c0 + (w - 0.36) / float(seats) - 0.04, sh + 0.07, h - 0.06, - hd + 0.2, 
					- hd + 0.32, cloth.lightened(0.06))
		Kind.STOVE:


			_bx(kit, mat, - hw, hw, 0.0, 0.14, - hd, hd, Color(0.36, 0.33, 0.3))
			_bx(kit, mat, - hw + 0.03, hw - 0.03, 0.14, minf(1.45, h * 0.62), - hd + 0.03, hd - 0.03, WHITE)
			_bx(kit, mat, - hw + 0.01, hw - 0.01, minf(1.45, h * 0.62), minf(1.52, h * 0.65), - hd + 0.01, hd - 0.01, 
				WHITE.darkened(0.12))
			_bx(kit, mat, - hw + 0.03, - hw + 0.03 + w * 0.5, minf(1.52, h * 0.65), h, - hd + 0.03, - hd + 0.03 + d * 0.5, 
				WHITE.darkened(0.04))
			_bx(kit, mat, -0.2, 0.2, 0.3, 0.72, hd - 0.03, hd - 0.012, DARK)
			_bx(kit, mat, -0.26, 0.26, 0.24, 0.3, hd - 0.03, hd + 0.03, Color(0.3, 0.28, 0.26))
			_bx(kit, mat, hw * 0.35, hw - 0.12, 0.9, 1.15, hd - 0.03, hd - 0.015, DARK.lightened(0.05))
		Kind.CRATES:
			var plank: = Color(0.5, 0.41, 0.28)
			var olive: = Color(0.3, 0.34, 0.22)
			var ch: = minf(h * 0.55, 0.62)
			_crate(kit, mat, - hw, 0.0, - hd, w * 0.62, ch, d, plank.darkened(rng.randf() * 0.15))
			_crate(kit, mat, - hw + w * 0.66, 0.0, - hd + d * 0.1, w * 0.34, ch * 0.8, d * 0.7, olive)
			_crate(kit, mat, - hw + w * 0.08, ch, - hd + d * 0.12, w * 0.48, h - ch, d * 0.66, 
				plank.lightened(0.05) if rng.randf() < 0.6 else olive.lightened(0.05))
		Kind.CHEST:
			_bx(kit, mat, - hw, hw, 0.0, h * 0.72, - hd, hd, wood)
			_bx(kit, mat, - hw - 0.01, hw + 0.01, h * 0.72, h, - hd - 0.01, hd + 0.01, wood.darkened(0.12))
			for sxn: float in [-0.62, 0.62]:
				_bx(kit, mat, sxn * hw - 0.03, sxn * hw + 0.03, 0.0, h + 0.004, - hd - 0.014, hd + 0.014, STEEL.darkened(0.4))
			_bx(kit, mat, -0.05, 0.05, h * 0.56, h * 0.72, hd, hd + 0.02, STEEL)



static func _crate(kit: MeshKit, mat: Material, x0: float, y0: float, z0: float, w: float, h: float, d: float, 
		col: Color) -> void :
	_bx(kit, mat, x0 + 0.015, x0 + w - 0.015, y0, y0 + h - 0.03, z0 + 0.015, z0 + d - 0.015, col)
	_bx(kit, mat, x0, x0 + w, y0 + h - 0.03, y0 + h, z0, z0 + d, col.darkened(0.14))
	for fy: float in [0.22, 0.68]:
		_bx(kit, mat, x0, x0 + w, y0 + (h - 0.03) * fy, y0 + (h - 0.03) * fy + 0.05, z0, z0 + d, col.darkened(0.22))
