class_name CampaignBorder
extends RefCounted





































const STEPS: = [0.0, 100.8, 158.4, 219.6]

static var band: = 0.0




static func snap(m: float) -> float:
	return maxf(0.0, round(m / TrenchNet.CELL)) * TrenchNet.CELL



static func map_half() -> float:
	return CampaignFront.SECTOR * 0.5 + band



static func own(p: Vector3) -> bool:
	var h: = CampaignFront.SECTOR * 0.5
	return absf(p.x) <= h and absf(p.z) <= h






static func neighbours(front, s: int) -> Array:
	var out: Array = []
	if band <= 0.0 or s < 0:
		return out
	var sc = front.sectors[s]
	var k: = maxi(1, int(ceil(band / CampaignFront.SECTOR - 0.001)))
	for dr in range( - k, k + 1):
		for dc in range( - k, k + 1):
			if dr == 0 and dc == 0:
				continue
			var j: int = front.sector_index(sc.c + dc, sc.r + dr)
			if j < 0:
				continue
			var d: Vector2 = front.centre_of(j) - front.centre_of(s)
			out.append({"i": j, "off": Vector3(d.x, 0.0, d.y)})
	return out




static func half_of(rec: Dictionary) -> float:
	return float(rec.get("half", CampaignFront.SECTOR * 0.5))



static func origin_for(half: float) -> float:
	var gn: = int(round(half * 2.0 / TrenchNet.CELL))
	return - float(gn) * TrenchNet.CELL * 0.5



static func cell_world(c: Vector2i, half: float) -> Vector3:
	var o: = origin_for(half)
	return Vector3(o + (float(c.x) + 0.5) * TrenchNet.CELL, 0.0, o + (float(c.y) + 0.5) * TrenchNet.CELL)



static func world_cell(p: Vector3, half: float) -> Vector2i:
	var o: = origin_for(half)
	return Vector2i(int(floor((p.x - o) / TrenchNet.CELL)), int(floor((p.z - o) / TrenchNet.CELL)))






static func works_in_band(rec: Dictionary, nb: Dictionary, to_half: float) -> Dictionary:
	var off: Vector3 = nb.off
	var from_half: = half_of(rec)
	var keep: = func(p: Vector3) -> bool:
		return absf(p.x) <= to_half and absf(p.z) <= to_half
	return _moved(rec, off, from_half, to_half, keep)





static func _moved(rec: Dictionary, off: Vector3, from_half: float, to_half: float, keep: Callable) -> Dictionary:
	var out: = {"half": to_half}
	var strokes: Array = []
	for e in rec.get("strokes", []):
		var line: = _shift2(e[3], off)
		if not keep.call(_mid2(line)):
			continue
		var s: Array = (e as Array).duplicate(true)
		s[3] = line
		strokes.append(s)
	out["strokes"] = strokes
	var lines: Array = []
	for e in rec.get("lines", []):
		var line: = _shift2(e[2], off)
		if not keep.call(_mid2(line)):
			continue
		var l: Array = (e as Array).duplicate(true)
		l[2] = line
		lines.append(l)
	out["lines"] = lines
	var mines: Array = []
	for e in rec.get("mines", []):
		var m: Array = (e as Array).duplicate(true)
		if e[0] is Vector2i:
			var p: Vector3 = cell_world(e[0], from_half) + off
			if not keep.call(p):
				continue
			m[0] = world_cell(p, to_half)
		elif e[0] is Vector2:
			var q: = Vector2(float((e[0] as Vector2).x) + off.x, float((e[0] as Vector2).y) + off.z)
			if not keep.call(Vector3(q.x, 0.0, q.y)):
				continue
			m[0] = q
		else:
			continue
		mines.append(m)
	out["mines"] = mines
	for key in ["cells", "wire", "traps"]:
		var cells: Array = []
		for c in rec.get(key, []):
			if not (c is Vector2i):
				continue
			var p: Vector3 = cell_world(c, from_half) + off
			if keep.call(p):
				cells.append(world_cell(p, to_half))
		out[key] = cells
	var nets: Array = []
	for e in rec.get("nets", []):
		if not (e[0] is Vector2i):
			continue
		var p: Vector3 = cell_world(e[0], from_half) + off
		if keep.call(p):
			nets.append([world_cell(p, to_half), int(e[1])])
	out["nets"] = nets
	var jobs: Array = []
	for e in rec.get("jobs", []):
		if not (e[0] is Vector2i):
			continue
		var p: Vector3 = cell_world(e[0], from_half) + off
		if keep.call(p):
			jobs.append([world_cell(p, to_half), int(e[1]), String(e[2]), float(e[3])])
	out["jobs"] = jobs
	for key in ["nests", "pits", "towers", "bunker_sites"]:
		var items: Array = []
		for e in rec.get(key, []):
			var p: Vector3 = (e[0] as Vector3) + off
			if not keep.call(p):
				continue
			var it: Array = (e as Array).duplicate(true)
			it[0] = p
			items.append(it)
		out[key] = items
	var bunkers: Array = []
	for e in rec.get("bunkers", []):
		var f: Dictionary = Bunker.unpack(e[0])
		if not bool(f.get("ok", false)):
			continue
		var centre: Vector3 = (f.centre as Vector3) + off
		if not keep.call(centre):
			continue
		f["centre"] = centre
		var st: PackedVector3Array = f.stations
		for k in st.size():
			st[k] = st[k] + off
		f["stations"] = st
		var xfs: Array = []
		for x in f.xf:
			var t: Transform3D = x
			t.origin += off
			xfs.append(t)
		f["xf"] = xfs
		bunkers.append([Bunker.pack(f), int(e[1]), bool(e[2])])
	out["bunkers"] = bunkers
	return out


static func _shift2(line: PackedVector2Array, off: Vector3) -> PackedVector2Array:
	var out: = PackedVector2Array()
	out.resize(line.size())
	for k in line.size():
		out[k] = Vector2(line[k].x + off.x, line[k].y + off.z)
	return out


static func _mid2(line: PackedVector2Array) -> Vector3:
	if line.is_empty():
		return Vector3(INF, 0.0, INF)
	var m: = line[line.size() / 2]
	return Vector3(m.x, 0.0, m.y)






static func split_works(front, s: int, rec: Dictionary, map_h: float) -> Dictionary:
	var out: = {"own": _moved(rec, Vector3.ZERO, map_h, map_h, func(p: Vector3) -> bool: return own(p)), 
		"band": {}}
	(out.own as Dictionary)["half"] = map_h
	for nb in neighbours(front, s):
		var off: Vector3 = - (nb.off as Vector3)
		var nh: = CampaignFront.SECTOR * 0.5


		var theirs: = _moved(rec, off, map_h, half_of(front.sectors[int(nb.i)].works), 
			func(p: Vector3) -> bool: return absf(p.x) <= nh and absf(p.z) <= nh)
		(out.band as Dictionary)[int(nb.i)] = theirs
	return out





static func merge_band(rec: Dictionary, off: Vector3, map_h: float, theirs: Dictionary) -> Dictionary:
	var from_half: = half_of(rec)
	var outside: = func(p: Vector3) -> bool:
		return absf(p.x - off.x) > map_h or absf(p.z - off.z) > map_h
	var kept: = _moved(rec, Vector3.ZERO, from_half, from_half, outside)
	var out: = {"half": from_half}
	for key in ["strokes", "lines", "mines", "cells", "wire", "traps", "nets", "jobs", "nests", "pits", 
			"bunkers", "bunker_sites", "towers"]:
		var a: Array = kept.get(key, [])
		var b: Array = theirs.get(key, [])
		out[key] = a + b
	return out






static func scars_in_band(scars: Dictionary, nb: Dictionary, to_half: float) -> Dictionary:
	var off: Vector3 = nb.off
	var craters: = PackedFloat32Array()
	var c: PackedFloat32Array = scars.get("craters", PackedFloat32Array())
	for k in range(0, c.size() - 3, 4):
		var x: = c[k] + off.x
		var z: = c[k + 1] + off.z
		if absf(x) <= to_half and absf(z) <= to_half:
			craters.append_array(PackedFloat32Array([x, z, c[k + 2], c[k + 3]]))
	var wrecks: Array = []
	for w in scars.get("wrecks", []):
		var x: = float(w[1]) + off.x
		var z: = float(w[2]) + off.z
		if absf(x) <= to_half and absf(z) <= to_half:
			var e: Array = (w as Array).duplicate()
			e[1] = x
			e[2] = z
			wrecks.append(e)
	return {"craters": craters, "wrecks": wrecks}



static func split_scars(front, s: int, scars: Dictionary) -> Dictionary:
	var out: = {"own": _scars_where(scars, Vector3.ZERO, func(p: Vector3) -> bool: return own(p)), "band": {}}
	var nh: = CampaignFront.SECTOR * 0.5
	for nb in neighbours(front, s):
		var off: Vector3 = - (nb.off as Vector3)
		(out.band as Dictionary)[int(nb.i)] = _scars_where(scars, off, 
			func(p: Vector3) -> bool: return absf(p.x) <= nh and absf(p.z) <= nh)
	return out


static func _scars_where(scars: Dictionary, off: Vector3, keep: Callable) -> Dictionary:
	var craters: = PackedFloat32Array()
	var c: PackedFloat32Array = scars.get("craters", PackedFloat32Array())
	for k in range(0, c.size() - 3, 4):
		var x: = c[k] + off.x
		var z: = c[k + 1] + off.z
		if keep.call(Vector3(x, 0.0, z)):
			craters.append_array(PackedFloat32Array([x, z, c[k + 2], c[k + 3]]))
	var wrecks: Array = []
	for w in scars.get("wrecks", []):
		var x: = float(w[1]) + off.x
		var z: = float(w[2]) + off.z
		if keep.call(Vector3(x, 0.0, z)):
			var e: Array = (w as Array).duplicate()
			e[1] = x
			e[2] = z
			wrecks.append(e)
	return {"craters": craters, "wrecks": wrecks}




static func merge_scars(scars: Dictionary, off: Vector3, map_h: float, theirs: Dictionary) -> Dictionary:
	var kept: = _scars_where(scars, Vector3.ZERO, 
		func(p: Vector3) -> bool: return absf(p.x - off.x) > map_h or absf(p.z - off.z) > map_h)
	var craters: PackedFloat32Array = kept.craters
	craters.append_array(theirs.get("craters", PackedFloat32Array()))
	var wrecks: Array = kept.wrecks
	wrecks.append_array(theirs.get("wrecks", []))
	return {"craters": craters, "wrecks": wrecks}
