class_name RuinApron
extends RefCounted








static var off: = UserArgs.args.has("--noruinapron")

const OUT: = 7.0

const COURT: = 0.5
const COURT_IN: = 8.0

const CELL: = 1.5




static func bind(arena: Node, ts: TerraceSet) -> void :
	if off or arena == null or ts == null or ts.sites.is_empty():
		return
	var half: float = float(arena.get("half"))
	var px: = clampi(int(ceil(half * 2.0 / CELL)), 64, 2048)
	var k: = float(px) / (half * 2.0)
	var data: = PackedByteArray()
	data.resize(px * px)
	data.fill(0)
	for st: HillSites.Site in ts.sites:
		if st.village:
			continue
		var r: Rect2 = st.rect()
		var g: = r.grow(OUT)
		var x0: = clampi(int((g.position.x + half) * k), 0, px - 1)
		var x1: = clampi(int((g.end.x + half) * k), 0, px - 1)
		var z0: = clampi(int((g.position.y + half) * k), 0, px - 1)
		var z1: = clampi(int((g.end.y + half) * k), 0, px - 1)
		for z in range(z0, z1 + 1):
			var pz: = (float(z) + 0.5) / k - half
			var dz: = maxf(maxf(r.position.y - pz, pz - r.end.y), 0.0)
			for x in range(x0, x1 + 1):
				var pxw: = (float(x) + 0.5) / k - half
				var dx: = maxf(maxf(r.position.x - pxw, pxw - r.end.x), 0.0)
				var f: = clampf(1.0 - sqrt(dx * dx + dz * dz) / OUT, 0.0, 1.0)

				if dx <= 0.0 and dz <= 0.0:
					var inner: = minf(minf(pxw - r.position.x, r.end.x - pxw), minf(pz - r.position.y, r.end.y - pz))
					f = lerpf(1.0, COURT, clampf(inner / COURT_IN, 0.0, 1.0))
				var v: = int(f * 255.0)
				var i: = z * px + x
				if v > data[i]:
					data[i] = v
	var tex: = ImageTexture.create_from_image(Image.create_from_data(px, px, false, Image.FORMAT_R8, data))
	for m: ShaderMaterial in arena.deck_materials():
		m.set_shader_parameter("ruin_apron_on", true)
		m.set_shader_parameter("ruin_apron_map", tex)
