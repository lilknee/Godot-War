class_name IndFit
extends RefCounted

























class Spec:

	var size: = Vector3.ONE
	var tough: = 1.0

	var keeps: = false

	var bursts: = false

	var loose: = false



static var packed: = 0


static func _t(n: String) -> Array:
	return [IndTiles.layer(n), IndTiles.size(n)]


static func _spec(size: Vector3, tough: float, keeps: = false, bursts: = false) -> Spec:
	var s: = Spec.new()
	s.size = size
	s.tough = tough
	s.keeps = keeps
	s.bursts = bursts
	return s




static func laid(kind: int) -> Array:
	match kind:
		IndustrialTown.Kind.WAREHOUSE:
			return ["racking", "racking", "racking", "racking", "crates", "crates_high", "container", "container", "pallets", 
				"pallet_stack", "pallet_stack", "box_pile", "box_pile", "crate_stack", "drums", "cable_drum", "tire_pile", "screen"]
		IndustrialTown.Kind.FOUNDRY:
			return ["coils", "coils", "mould", "mould", "ladle", "machine_big", "drums", "steel_beams", "steel_beams", 
				"pipe_bundle", "scrap", "pallet_stack", "screen", "cabin"]
		IndustrialTown.Kind.DEPOT:

			return ["wreck", "wreck", "wreck", "wreck", "tire_pile", "tire_pile", "bench", "bench", "drums", "cabinet", 
				"dumpster", "crate_stack", "machine", "pallet_stack", "racking", "screen", "cabin", "container"]
		IndustrialTown.Kind.BOILER:
			return ["boiler", "boiler", "boiler", "drums", "cabinet", "cabinet", "bench", "cistern", "screen", "pipe_bundle"]
	return ["machine", "machine", "machine", "machine", "machine_big", "machine_big", "bench", "crates", "lockers", "drums", 
		"pallet_stack", "cabinet", "crate_stack", "steel_beams", "box_pile", "screen", "screen", "cabin", "racking"]



static func laid_yard(scrap: bool) -> Array:
	if scrap:
		return ["wreck", "wreck", "wreck", "wreck", "scrap", "scrap", "tire_pile", "tire_pile", "dumpster", "container", 
			"drums", "steel_beams", "wall_panels"]
	return ["conc_pipes", "conc_pipes", "pipe_bundle", "container", "container", "steel_beams", "wall_panels", 
		"pallet_stack", "coils", "cable_drum", "pipes", "crates_high", "cistern", "shed_small"]



static func laid_big() -> Array:
	return ["garages", "conc_bays", "cooling_unit", "silo_small", "cistern", "garages"]



static func laid_kerb() -> Array:
	return ["dumpster", "dumpster", "trash_can", "tire_pile", "pallet_stack", "wreck", "wreck", "cabinet", "crate_stack", 
		"wall_panels", "drums", "cooling_unit", "box_pile", "shed_small"]




static func make(name: String, m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	match name:
		"machine":
			return _machine(m, pid, r, false)
		"machine_big":
			return _machine(m, pid, r, true)
		"bench":
			return _bench(m, pid, r)
		"lockers":
			return _lockers(m, pid, r)
		"crates":
			return _crates(m, pid, r, false)
		"crates_high":
			return _crates(m, pid, r, true)
		"drums":
			return _drums(m, pid, r)
		"container":
			return _container(m, pid, r)
		"pallets":
			return _pallets(m, pid, r)
		"cable_drum":
			return _cable_drum(m, pid, r)
		"coils":
			return _coils(m, pid, r)
		"mould":
			return _mould(m, pid, r)
		"ladle":
			return _ladle(m, pid, r)
		"boiler":
			return _boiler(m, pid, r)
		"pipes":
			return _pipes(m, pid, r)
		"scrap":
			return _scrap(m, pid, r)
		"screen":
			return _screen(m, pid, r)
		"cabin":
			return _cabin(m, pid, r)
		"racking":
			return _racking(m, pid, r)
	return _pack(name, m, pid, r)



static func _screen(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var wall: = _t("brick" if r.randf() < 0.6 else "conc_panel")
	var l: = r.randf_range(3.4, 4.3)
	var h: = r.randf_range(1.9, 2.2)
	var th: = 0.3
	m.box(Vector3( - l * 0.5, 0.0, - th * 0.5), Vector3(l * 0.5, h, th * 0.5), wall[0], IndMesh.Kind.INNER, wall[1], 31, pid, 
		IndMesh.WHOLE, r.randf_range(0.9, 1.0))

	var n: = 5
	for i in n:
		var x0: = lerpf( - l * 0.5, l * 0.5, float(i) / float(n))
		var x1: = lerpf( - l * 0.5, l * 0.5, float(i + 1) / float(n))
		m.box(Vector3(x0, 0.0, - th * 0.5), Vector3(x1, r.randf_range(0.12, 0.75), th * 0.5), wall[0], IndMesh.Kind.RUBBLE, wall[1], 31, 
			pid, IndMesh.BROKEN, r.randf_range(0.7, 0.95))
	_ruin(m, Vector3(l, h, 1.8), wall, pid, r, 6, IndMesh.Kind.RUBBLE)
	return _spec(Vector3(l, h, th), 1.8)



static func _cabin(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var l: = r.randf_range(3.6, 4.4)
	var w: = r.randf_range(2.6, 3.1)
	var h: = 2.7
	var brick: = _t("brick")
	var glass: = _t("window_tall")
	var felt: = _t("roof_felt")
	var sh: = r.randf_range(0.9, 1.0)
	for mode: float in [IndMesh.WHOLE, IndMesh.BROKEN]:
		var burnt: = mode == IndMesh.BROKEN
		var kw: = IndMesh.Kind.CHAR if burnt else IndMesh.Kind.INNER
		m.box(Vector3( - l * 0.5, 0.0, - w * 0.5), Vector3(l * 0.5, 1.0, w * 0.5), brick[0], kw, brick[1], 15, pid, mode, sh)
		m.box(Vector3( - l * 0.5, 1.0, - w * 0.5), Vector3(l * 0.5, 2.0, w * 0.5), glass[0], IndMesh.Kind.CHAR if burnt else IndMesh.Kind.GLASS, 
			Vector2(1.5, 1.0), 15, pid, mode, sh * 0.9)
		m.box(Vector3( - l * 0.5, 2.0, - w * 0.5), Vector3(l * 0.5, h, w * 0.5), brick[0], kw, brick[1], 15, pid, mode, sh * 0.92)
		m.level(Vector2( - l * 0.5 - 0.12, - w * 0.5 - 0.12), Vector2(l * 0.5 + 0.12, w * 0.5 + 0.12), h, felt[0], 
			IndMesh.Kind.CHAR if burnt else IndMesh.Kind.PAINT, felt[1], Vector2.ZERO, pid, mode, 0.8)
	return _spec(Vector3(l, h, w), 2.6, true)



static func _racking(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var steel: = _t("paint_blue" if r.randf() < 0.5 else "plate_yellow")
	var deck: = _t("door_wood")
	var loads: = [_t("door_wood"), _t("plaster"), _t("paint_teal"), _t("rust_panels")]
	var n: = r.randi_range(2, 3)
	var bl: = 2.1
	var l: = float(n) * bl
	var d: = 1.1
	var h: = 2.4
	for i in n + 1:
		var x: = - l * 0.5 + float(i) * bl
		for sz: float in [-1.0, 1.0]:
			var z: = sz * (d * 0.5 - 0.05)
			m.box(Vector3(x - 0.05, 0.0, z - 0.05), Vector3(x + 0.05, h, z + 0.05), steel[0], IndMesh.Kind.PAINT, steel[1], 15, pid, 
				IndMesh.WHOLE, 0.9)
	for lev in 3:
		var y: = 0.2 + float(lev) * 0.78


		m.box(Vector3( - l * 0.5, y, - d * 0.5 + 0.006), Vector3(l * 0.5, y + 0.06, d * 0.5 - 0.006), deck[0], IndMesh.Kind.PAINT, deck[1], 63, pid, 
			IndMesh.WHOLE, 0.8)
		for i in n * 2:
			if r.randf() < 0.28:
				continue
			var cx: = - l * 0.5 + (float(i) + 0.5) * bl * 0.5 + r.randf_range(-0.08, 0.08)
			var bw: = r.randf_range(0.6, 0.98)
			var bh: = r.randf_range(0.32, 0.66)
			var sk: Array = loads[r.randi() % loads.size()]
			m.box(Vector3(cx - bw * 0.5, y + 0.06, - d * 0.5 + 0.08), Vector3(cx + bw * 0.5, y + 0.06 + bh, d * 0.5 - 0.08), sk[0], 
				IndMesh.Kind.PAINT, Vector2(1.0, 0.7), 31, pid, IndMesh.WHOLE, r.randf_range(0.75, 1.0))

	m.box(Vector3( - l * 0.5, 0.0, - d * 0.5), Vector3(l * 0.5, 0.3, d * 0.5 + 1.1), steel[0], IndMesh.Kind.CHAR, steel[1], 31, pid, 
		IndMesh.BROKEN, 0.7)
	_ruin(m, Vector3(l, h, d + 1.3), deck, pid, r, 5)
	return _spec(Vector3(l, h, d), 0.9)



static func _model(m: IndMesh, name: String, pid: int, at: Vector3, yaw: float, flat: bool, shade: float, 
		mode: = IndMesh.ALWAYS, inside: = 0.0) -> void :
	if not m.dry:
		packed += 1
	m.push(Transform3D(Basis(Vector3.UP, yaw), at))
	m.model(IndTiles.prop_arrays(name), IndTiles.prop_layer(name), IndMesh.Kind.MODEL_FLAT if flat else IndMesh.Kind.MODEL, 
		pid, mode, shade, inside)
	m.pop()



static func _row(m: IndMesh, name: String, n: int, pid: int, r: RandomNumberGenerator, flat: bool, gap: = 0.12, 
		mode: = IndMesh.ALWAYS, high: = 1) -> Vector3:
	var z: = IndTiles.prop_size(name)
	var pitch: = z.x + gap
	var size: = Vector3(float(n) * pitch - gap, z.y * float(high), z.z + 0.1)
	for i in n:
		var x: = (float(i) - float(n - 1) * 0.5) * pitch
		for k in high:
			if k > 0 and r.randf() < 0.35:
				continue
			_model(m, name, pid, Vector3(x, z.y * float(k), r.randf_range(-0.04, 0.04)), 
				r.randf_range(-0.07, 0.07) + (PI if r.randf() < 0.5 else 0.0), flat, r.randf_range(0.82, 1.0), mode)
	return size



static func _pack(name: String, m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var model: = name
	if name == "wreck":
		model = "wreck_%d" % (r.randi() % 4)
	elif name == "container":
		model = "container_20" if r.randf() < 0.5 else "container_20b"
	if not IndTiles.has_prop(model):
		match name:
			"wreck", "steel_beams", "wall_panels", "lattice_mast", "conc_bays", "garages", "cooling_unit", "shed_small":
				return _scrap(m, pid, r)
			"container":
				return _container(m, pid, r)
			"pallet_stack", "box_pile", "crate_stack", "trash_can":
				return _crates(m, pid, r, false)
			"tire_pile", "dumpster":
				return _drums(m, pid, r)
			"cabinet":
				return _lockers(m, pid, r)
			"cistern", "silo_small":
				return _boiler(m, pid, r)
		return _pipes(m, pid, r)
	var z: = IndTiles.prop_size(model)
	match name:
		"wreck":

			_model(m, model, pid, Vector3.ZERO, PI if r.randf() < 0.5 else 0.0, false, r.randf_range(0.85, 1.0), IndMesh.ALWAYS, 
				0.22)
			return _spec(z, 3.0, true)
		"container":
			_model(m, model, pid, Vector3.ZERO, PI if r.randf() < 0.5 else 0.0, false, r.randf_range(0.88, 1.0))
			return _spec(z, 3.0, true)
		"pallet_stack":
			var n: = r.randi_range(1, 3)
			var size: = _row(m, model, n, pid, r, true, 0.14, IndMesh.ALWAYS, 2 if r.randf() < 0.45 else 1)
			_ruin(m, size, _t("door_wood"), pid, r, 3)
			return _spec(size, 0.7)
		"tire_pile":
			_model(m, model, pid, Vector3.ZERO, r.randf() * TAU * 0.0, true, r.randf_range(0.85, 1.0))
			_ruin(m, z, _t("rust_deep"), pid, r, 3)
			return _spec(z, 0.9)
		"dumpster":
			var size: = _row(m, model, r.randi_range(1, 2), pid, r, false, 0.2)
			return _spec(size, 1.6, true)
		"box_pile":

			var size: = _row(m, model, r.randi_range(1, 3), pid, r, false, 0.1, IndMesh.WHOLE)
			_ruin(m, size, _t("plaster"), pid, r, 5)
			return _spec(size, 0.5)
		"crate_stack":
			var size: = _row(m, model, r.randi_range(2, 3), pid, r, true, 0.06)
			_ruin(m, size, _t("paint_blue"), pid, r, 3)
			return _spec(size, 0.6)
		"cabinet":
			var size: = _row(m, model, r.randi_range(1, 2), pid, r, false, 0.08)
			return _spec(size, 1.4, true)
		"cistern":
			_model(m, model, pid, Vector3.ZERO, 0.0, false, r.randf_range(0.85, 1.0))
			return _spec(z, 3.0, true, r.randf() < 0.5)
		"trash_can":
			_model(m, model, pid, Vector3.ZERO, r.randf() * TAU, true, 1.0)
			var s: = _spec(z, 0.3)
			s.loose = true
			return s
		"conc_pipes", "wall_panels", "steel_beams", "conc_bays":

			_model(m, model, pid, Vector3.ZERO, PI if r.randf() < 0.5 else 0.0, false, r.randf_range(0.88, 1.0))
			return _spec(z, 5.0, true)

	_model(m, model, pid, Vector3.ZERO, PI if r.randf() < 0.5 else 0.0, false, r.randf_range(0.86, 1.0))
	return _spec(z, 3.0 if z.y > 3.0 else 2.2, true)



static func _ruin(m: IndMesh, size: Vector3, tile: Array, pid: int, r: RandomNumberGenerator, lumps: = 5, 
		kind: = IndMesh.Kind.CHAR) -> void :
	for _k in lumps:
		var c: = Vector3(r.randf_range(-0.5, 0.5) * size.x, 0.02, r.randf_range(-0.5, 0.5) * size.z)
		m.heap(c, r.randf_range(0.25, 0.6) * minf(size.x, size.z) * 0.6 + 0.2, r.randf_range(0.1, 0.35), tile[0], 
			kind, tile[1], pid, IndMesh.BROKEN, r)



static func _part(m: IndMesh, lo: Vector3, hi: Vector3, tile: Array, kind: int, pid: int, shade: float, stays: bool, 
		faces: = 31) -> void :
	m.box(lo, hi, tile[0], kind, tile[1], faces, pid, IndMesh.WHOLE, shade)
	if stays:
		m.box(lo, hi, tile[0], IndMesh.Kind.CHAR, tile[1], faces, pid, IndMesh.BROKEN, shade * 0.8)



static func _machine(m: IndMesh, pid: int, r: RandomNumberGenerator, big: bool) -> Spec:
	var l: = r.randf_range(3.4, 4.6) if big else r.randf_range(2.2, 3.0)
	var w: = r.randf_range(1.5, 1.9) if big else r.randf_range(1.0, 1.3)
	var h: = r.randf_range(1.5, 1.7) if big else r.randf_range(1.15, 1.35)
	var paint: = _t(["paint_teal", "paint_teal", "steel_grey", "plate_yellow", "paint_blue"][r.randi() % 5])
	var steel: = _t("steel_grey")
	var sh: = r.randf_range(0.85, 1.05)
	_part(m, Vector3( - l * 0.5, 0.0, - w * 0.5), Vector3(l * 0.5, h * 0.55, w * 0.5), paint, IndMesh.Kind.PAINT, pid, sh, true)

	var e: = 1.0 if r.randf() < 0.5 else -1.0
	var hl: = l * (0.32 if big else 0.36)
	_part(m, Vector3(minf(e * l * 0.5, e * (l * 0.5 - hl)), h * 0.55, - w * 0.42), 
		Vector3(maxf(e * l * 0.5, e * (l * 0.5 - hl)), h + (0.9 if big else 0.0), w * 0.42), paint, IndMesh.Kind.PAINT, pid, sh * 0.95, 
		true)

	_part(m, Vector3(minf( - e * l * 0.5, e * (l * 0.5 - hl)), h * 0.55, - w * 0.22), 
		Vector3(maxf( - e * l * 0.5, e * (l * 0.5 - hl)), h * 0.78, w * 0.22), steel, IndMesh.Kind.STEEL, pid, 0.8, true)
	_part(m, Vector3(minf( - e * l * 0.5, - e * (l * 0.5 - 0.7)), 0.0, w * 0.5), Vector3(maxf( - e * l * 0.5, - e * (l * 0.5 - 0.7)), h * 0.4, 
		w * 0.5 + 0.45), steel, IndMesh.Kind.STEEL, pid, 0.7, true)
	return _spec(Vector3(l, h + (0.9 if big else 0.0), w + 0.45), 3.2 if big else 2.4, true)


static func _bench(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var l: = r.randf_range(2.2, 3.2)
	var wood: = _t("door_wood")
	var steel: = _t("steel_grey")
	var sh: = r.randf_range(0.85, 1.0)
	m.box(Vector3( - l * 0.5, 0.82, -0.4), Vector3(l * 0.5, 0.92, 0.4), wood[0], IndMesh.Kind.PAINT, wood[1], 63, pid, IndMesh.WHOLE, sh)
	m.box(Vector3( - l * 0.5 + 0.05, 0.0, -0.36), Vector3(l * 0.5 - 0.05, 0.82, 0.36), steel[0], IndMesh.Kind.STEEL, steel[1], 15, pid, 
		IndMesh.WHOLE, 0.7)

	m.box(Vector3(l * 0.2, 0.92, -0.2), Vector3(l * 0.2 + 0.35, 1.15, 0.1), steel[0], IndMesh.Kind.STEEL, steel[1], 31, pid, 
		IndMesh.WHOLE, 0.6)
	_ruin(m, Vector3(l, 0.9, 0.8), wood, pid, r, 4)
	return _spec(Vector3(l, 1.0, 0.8), 0.8)


static func _lockers(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var n: = r.randi_range(4, 7)
	var l: = float(n) * 0.5
	var paint: = _t("paint_blue" if r.randf() < 0.5 else "gate_green")
	for i in n:
		var x: = - l * 0.5 + float(i) * 0.5
		m.box(Vector3(x + 0.01, 0.0, -0.25), Vector3(x + 0.49, 1.85, 0.25), paint[0], IndMesh.Kind.PAINT, Vector2(0.9, 1.9), 31, pid, 
			IndMesh.WHOLE, r.randf_range(0.8, 1.0))

	m.box(Vector3( - l * 0.5, 0.0, 0.3), Vector3(l * 0.5, 0.42, 2.0), paint[0], IndMesh.Kind.CHAR, paint[1], 31, pid, IndMesh.BROKEN, 0.7)
	return _spec(Vector3(l, 1.85, 0.5), 0.9)



static func _crates(m: IndMesh, pid: int, r: RandomNumberGenerator, high: bool) -> Spec:
	var wood: = _t("door_wood")
	var nx: = r.randi_range(2, 3)
	var nz: = r.randi_range(1, 2)
	var s: = r.randf_range(1.0, 1.2)
	var top: = 0.0
	for i in nx:
		for j in nz:
			var levels: = r.randi_range(2, 3) if high else r.randi_range(1, 2)
			for k in levels:
				var j0: = r.randf_range(-0.05, 0.05)
				var lo: = Vector3((float(i) - float(nx) * 0.5) * s + 0.03 + j0, float(k) * s * 0.9, (float(j) - float(nz) * 0.5) * s + 0.03)
				var hi: = lo + Vector3(s - 0.06, s * 0.9 - 0.02, s - 0.06)
				m.box(lo, hi, wood[0], IndMesh.Kind.PAINT, Vector2(s, s), 31, pid, IndMesh.WHOLE, r.randf_range(0.75, 1.0))
				top = maxf(top, hi.y)
	var size: = Vector3(float(nx) * s, top, float(nz) * s)

	for bk in 6:

		var c: = Vector3(r.randf_range(-0.5, 0.5) * size.x, 0.05 + float(bk) * 0.017 + r.randf() * 0.008, r.randf_range(-0.5, 0.5) * size.z)
		var hx: = r.randf_range(0.4, 0.9)
		var hz: = r.randf_range(0.08, 0.3)
		m.box(Vector3(c.x - hx, 0.02, c.z - hz), Vector3(c.x + hx, c.y, c.z + hz), wood[0], IndMesh.Kind.CHAR if r.randf() < 0.5
			else IndMesh.Kind.PAINT, wood[1], 31, pid, IndMesh.BROKEN, r.randf_range(0.5, 0.9))
	_ruin(m, size, wood, pid, r, 3)
	return _spec(size, 0.8 if not high else 1.0)



static func _drums(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var n: = r.randi_range(3, 7)
	var skins: = ["rust_deep", "paint_blue", "plate_yellow", "rust_white", "paint_teal"]
	var cols: = mini(n, 3)
	var rows: = int(ceil(float(n) / float(cols)))
	var size: = Vector3(float(cols) * 0.66, 0.92, float(rows) * 0.66)
	var fuel: = r.randf() < 0.45
	for i in n:
		var cx: = (float(i % cols) - float(cols - 1) * 0.5) * 0.66 + r.randf_range(-0.04, 0.04)
		var cz: = (float(i / cols) - float(rows - 1) * 0.5) * 0.66 + r.randf_range(-0.04, 0.04)
		var sk: = _t(skins[r.randi() % skins.size()] if not fuel else ("plate_yellow" if r.randf() < 0.3 else "rust_deep"))
		var c: = Vector3(cx, 0.0, cz)
		m.shell(c, 0.29, 0.29, 0.9, 8, sk[0], IndMesh.Kind.PAINT, sk[1], pid, IndMesh.WHOLE, r.randf_range(0.8, 1.0))
		m.ring(c, 0.29, 0.88, 0.0, 0.88, 8, sk[0], IndMesh.Kind.STEEL, sk[1], pid, IndMesh.WHOLE, 0.7)

		var o: = Vector3(r.randf_range(-0.5, 0.5), 0.29, r.randf_range(-0.5, 0.5))
		var d: = Vector3(cos(r.randf() * TAU), 0.0, sin(r.randf() * TAU))
		m.pipe(c + o - d * 0.45, c + o + d * 0.45, 0.29, 8, sk[0], IndMesh.Kind.CHAR, sk[1], pid, IndMesh.BROKEN, 0.7)
	return _spec(size, 0.7, false, fuel)



static func _container(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var sk: = _t(["sheet_red", "paint_blue", "rust_panels", "sheet_dark", "paint_teal", "sheet_rust"][r.randi() % 6])
	var size: = Vector3(6.06, 2.59, 2.44)
	var sh: = r.randf_range(0.85, 1.05)
	var lo: = Vector3( - size.x * 0.5, 0.06, - size.z * 0.5)
	var hi: = Vector3(size.x * 0.5, size.y, size.z * 0.5)
	_part(m, lo, hi, sk, IndMesh.Kind.PAINT, pid, sh, true)

	var steel: = _t("steel_grey")
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var c: = Vector3(sx * (size.x * 0.5 - 0.06), 0.0, sz * (size.z * 0.5 - 0.06))
			m.box(Vector3(c.x - 0.09, 0.0, c.z - 0.09), Vector3(c.x + 0.09, size.y + 0.03, c.z + 0.09), steel[0], IndMesh.Kind.STEEL, 
				steel[1], 31, pid, IndMesh.WHOLE, 0.6)
	return _spec(size, 3.0, true)



static func _pallets(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var wood: = _t("door_wood")
	var sack: = _t("plaster")
	var n: = r.randi_range(1, 3)
	var size: = Vector3(float(n) * 1.3, 0.0, 1.1)
	for i in n:
		var x: = (float(i) - float(n - 1) * 0.5) * 1.3
		m.box(Vector3(x - 0.6, 0.0, -0.5), Vector3(x + 0.6, 0.14, 0.5), wood[0], IndMesh.Kind.PAINT, wood[1], 31, pid, IndMesh.WHOLE, 0.8)
		var h: = r.randf_range(0.7, 1.25)
		m.box(Vector3(x - 0.55, 0.14, -0.46), Vector3(x + 0.55, 0.14 + h, 0.46), sack[0], IndMesh.Kind.PAINT, Vector2(1.2, 0.5), 31, 
			pid, IndMesh.WHOLE, r.randf_range(0.8, 1.0))
		size.y = maxf(size.y, 0.14 + h)
	_ruin(m, size, sack, pid, r, 5)
	return _spec(size, 0.9)



static func _cable_drum(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var wood: = _t("door_wood")
	var rr: = r.randf_range(0.8, 1.15)
	var w: = r.randf_range(0.9, 1.2)

	for sz: float in [-1.0, 1.0]:
		var c: = Vector3(0.0, rr, sz * w * 0.5)
		m.pipe(c - Vector3(0, 0, 0.05), c + Vector3(0, 0, 0.05), rr, 10, wood[0], IndMesh.Kind.PAINT, wood[1], pid, IndMesh.WHOLE, 0.9)
		for face: float in [-1.0, 1.0]:
			_disc(m, c + Vector3(0, 0, 0.05 * face), rr, Vector3(0, 0, face), wood, IndMesh.Kind.PAINT, pid, IndMesh.WHOLE, 0.8)
	m.pipe(Vector3(0.0, rr, - w * 0.5), Vector3(0.0, rr, w * 0.5), rr * 0.5, 8, _t("rust_deep")[0], IndMesh.Kind.STEEL, 
		_t("rust_deep")[1], pid, IndMesh.WHOLE, 0.6)
	_ruin(m, Vector3(rr * 2.0, rr, w), wood, pid, r, 4)
	return _spec(Vector3(rr * 2.0, rr * 2.0, w + 0.1), 1.0)



static func _disc(m: IndMesh, c: Vector3, rr: float, nrm: Vector3, tile: Array, kind: int, pid: int, mode: float, shade: float, 
		n: = 10) -> void :
	var ax: = Vector3(1, 0, 0) if absf(nrm.x) < 0.5 else Vector3(0, 0, 1)
	var ay: = nrm.cross(ax).normalized()
	ax = ay.cross(nrm).normalized()
	var sz: Vector2 = tile[1]
	for k in n:
		var a0: = TAU * float(k) / float(n)
		var a1: = TAU * float(k + 1) / float(n)
		var p0: = c + (ax * cos(a0) + ay * sin(a0)) * rr
		var p1: = c + (ax * cos(a1) + ay * sin(a1)) * rr
		m.tri(c, p0, p1, nrm, ax, ay, tile[0], kind, Vector2(0.5, 0.5), Vector2(0.5 + cos(a0) * rr / sz.x, 0.5 + sin(a0) * rr / sz.y), 
			Vector2(0.5 + cos(a1) * rr / sz.x, 0.5 + sin(a1) * rr / sz.y), pid, mode, shade)



static func _coils(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var steel: = _t("steel_grey" if r.randf() < 0.5 else "rust_deep")
	var n: = r.randi_range(2, 4)
	var rr: = r.randf_range(0.7, 0.9)
	var w: = r.randf_range(1.1, 1.5)
	for i in n:
		var c: = Vector3((float(i) - float(n - 1) * 0.5) * rr * 2.05, rr, 0.0)
		m.pipe(c - Vector3(0, 0, w * 0.5), c + Vector3(0, 0, w * 0.5), rr, 10, steel[0], IndMesh.Kind.STEEL, steel[1], pid, 
			IndMesh.WHOLE, r.randf_range(0.8, 1.0))
		for face: float in [-1.0, 1.0]:
			_disc(m, c + Vector3(0, 0, w * 0.5 * face), rr, Vector3(0, 0, face), steel, IndMesh.Kind.STEEL, pid, IndMesh.WHOLE, 0.55)

		m.pipe(c - Vector3(0, 0, w * 0.5), c + Vector3(0, 0, w * 0.5), rr, 10, steel[0], IndMesh.Kind.CHAR, steel[1], pid, 
			IndMesh.BROKEN, 0.8)
	return _spec(Vector3(float(n) * rr * 2.05, rr * 2.0, w), 5.0, true)



static func _mould(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var iron: = _t("rust_deep")
	var sand: = _t("plaster")
	var l: = r.randf_range(2.4, 3.6)
	var w: = r.randf_range(1.6, 2.2)
	var h: = r.randf_range(0.7, 1.0)
	_part(m, Vector3( - l * 0.5, 0.0, - w * 0.5), Vector3(l * 0.5, h, w * 0.5), iron, IndMesh.Kind.STEEL, pid, 0.8, true, 15)
	m.level(Vector2( - l * 0.5 + 0.1, - w * 0.5 + 0.1), Vector2(l * 0.5 - 0.1, w * 0.5 - 0.1), h - 0.08, sand[0], IndMesh.Kind.RUBBLE, 
		sand[1], Vector2.ZERO, pid, IndMesh.WHOLE, 0.8)
	m.level(Vector2( - l * 0.5 + 0.1, - w * 0.5 + 0.1), Vector2(l * 0.5 - 0.1, w * 0.5 - 0.1), h - 0.08, sand[0], IndMesh.Kind.CHAR, 
		sand[1], Vector2.ZERO, pid, IndMesh.BROKEN, 0.8)
	return _spec(Vector3(l, h, w), 4.0, true)



static func _ladle(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var iron: = _t("rust_deep")
	var steel: = _t("steel_grey")
	var rr: = r.randf_range(1.2, 1.6)
	var h: = rr * 1.7
	for mode: float in [IndMesh.WHOLE, IndMesh.BROKEN]:
		var kind: = IndMesh.Kind.STEEL if mode == IndMesh.WHOLE else IndMesh.Kind.CHAR
		m.shell(Vector3(0, 0.5, 0), rr * 0.8, rr, h, 10, iron[0], kind, iron[1], pid, mode, 0.85)
		m.ring(Vector3.ZERO, rr * 0.96, 0.5 + h - 0.2, 0.0, 0.5 + h - 0.2, 10, iron[0], IndMesh.Kind.CHAR, iron[1], pid, mode, 0.5)
		m.box(Vector3( - rr - 0.3, 0.0, -0.35), Vector3(rr + 0.3, 0.5, 0.35), steel[0], kind, steel[1], 31, pid, mode, 0.7)
		m.box(Vector3(-0.35, 0.0, - rr - 0.3), Vector3(0.35, 0.5, rr + 0.3), steel[0], kind, steel[1], 31, pid, mode, 0.7)
	return _spec(Vector3(rr * 2.0 + 0.6, h + 0.5, rr * 2.0 + 0.6), 6.0, true)



static func _boiler(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var sk: = _t("rust_white" if r.randf() < 0.5 else "paint_blue")
	var brick: = _t("brick")
	var l: = r.randf_range(5.0, 7.0)
	var rr: = r.randf_range(1.1, 1.4)
	for mode: float in [IndMesh.WHOLE, IndMesh.BROKEN]:
		var kind: = IndMesh.Kind.PAINT if mode == IndMesh.WHOLE else IndMesh.Kind.CHAR
		m.pipe(Vector3( - l * 0.5 + 1.2, rr + 0.5, 0.0), Vector3(l * 0.5, rr + 0.5, 0.0), rr, 12, sk[0], kind, sk[1], pid, mode, 0.9)
		_disc(m, Vector3(l * 0.5, rr + 0.5, 0.0), rr, Vector3(1, 0, 0), sk, kind, pid, mode, 0.7, 12)
		m.box(Vector3( - l * 0.5, 0.0, - rr - 0.15), Vector3( - l * 0.5 + 1.3, rr * 2.0 + 0.9, rr + 0.15), brick[0], 
			IndMesh.Kind.WALL if mode == IndMesh.WHOLE else IndMesh.Kind.CHAR, brick[1], 31, pid, mode, 0.85)
		for x: float in [ - l * 0.1, l * 0.3]:
			m.box(Vector3(x - 0.2, 0.0, - rr * 0.8), Vector3(x + 0.2, 0.6, rr * 0.8), brick[0], IndMesh.Kind.WALL, brick[1], 15, pid, mode, 0.7)
	return _spec(Vector3(l, rr * 2.0 + 0.9, rr * 2.0 + 0.3), 5.0, true)



static func _pipes(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var concrete: = r.randf() < 0.5
	var sk: = _t("concrete" if concrete else "rust_deep")
	var rr: = r.randf_range(0.5, 0.75)
	var l: = r.randf_range(4.5, 7.5)
	var base: = r.randi_range(2, 4)
	var top: = 0.0
	for row in mini(base, 3):
		for i in base - row:
			var c: = Vector3(0.0, rr + float(row) * rr * 1.74, (float(i) - float(base - row - 1) * 0.5) * rr * 2.02)
			m.pipe(c - Vector3(l * 0.5, 0, 0), c + Vector3(l * 0.5, 0, 0), rr, 10, sk[0], IndMesh.Kind.WALL if concrete
				else IndMesh.Kind.STEEL, sk[1], pid, IndMesh.WHOLE, r.randf_range(0.8, 1.0))

			for face: float in [-1.0, 1.0]:
				_disc(m, c + Vector3(l * 0.5 * face, 0, 0), rr * 0.82, Vector3(face, 0, 0), sk, IndMesh.Kind.CHAR, pid, IndMesh.WHOLE, 0.35)
			top = maxf(top, c.y + rr)

	for i in base:
		var c: = Vector3(r.randf_range(-0.6, 0.6), rr, (float(i) - float(base - 1) * 0.5) * rr * 2.9 + r.randf_range(-0.3, 0.3))
		var half: = l * r.randf_range(0.25, 0.5)
		m.pipe(c - Vector3(half, 0, 0), c + Vector3(half, 0, 0), rr, 10, sk[0], IndMesh.Kind.WALL if concrete else IndMesh.Kind.CHAR, 
			sk[1], pid, IndMesh.BROKEN, 0.75)
	return _spec(Vector3(l, top, float(base) * rr * 2.02), 2.6, true)



static func _scrap(m: IndMesh, pid: int, r: RandomNumberGenerator) -> Spec:
	var rust: = _t("rust_deep")
	var sheet: = _t("sheet_rust")
	var l: = r.randf_range(3.0, 5.5)
	var w: = r.randf_range(2.2, 3.6)
	var h: = r.randf_range(0.9, 1.5)
	for mode: float in [IndMesh.WHOLE, IndMesh.BROKEN]:
		var k: = 1.0 if mode == IndMesh.WHOLE else 0.55
		m.heap(Vector3(0, 0.02, 0), minf(l, w) * 0.55, h * k, rust[0], IndMesh.Kind.STEEL if mode == IndMesh.WHOLE else IndMesh.Kind.CHAR, 
			rust[1], pid, mode, r, 8)
		for _i in 5:
			var c: = Vector3(r.randf_range(-0.4, 0.4) * l, r.randf_range(0.2, h * 0.8) * k, r.randf_range(-0.4, 0.4) * w)
			var d: = Vector3(r.randf_range(-1, 1), r.randf_range(-0.3, 0.5), r.randf_range(-1, 1)).normalized() * r.randf_range(0.8, 1.8)
			m.beam(c - d, c + d, 0.16, 0.2, rust[0], IndMesh.Kind.STEEL if mode == IndMesh.WHOLE else IndMesh.Kind.CHAR, rust[1], pid, 
				mode, r.randf_range(0.6, 0.9))
		var q: = Vector3(r.randf_range(-0.3, 0.3) * l, h * 0.5 * k, r.randf_range(-0.3, 0.3) * w)
		m.quad(q + Vector3(-1.1, 0.3, -0.7), q + Vector3(1.0, 0.5, -0.6), q + Vector3(1.2, -0.2, 0.8), q + Vector3(-0.9, -0.3, 0.7), 
			Vector3(0.1, 1, 0.1).normalized(), Vector3(1, 0, 0), Vector3(0, 0, -1), sheet[0], IndMesh.Kind.WALL, Vector2(0, 0), Vector2(0.3, 0), 
			Vector2(0.3, 0.3), Vector2(0, 0.3), pid, mode, 0.8)
	return _spec(Vector3(l, h, w), 3.5, true)
