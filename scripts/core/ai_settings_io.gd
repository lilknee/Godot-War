class_name AiSettingsIO
extends RefCounted














static func rows() -> Array:
	var out: Array = []
	for e in RtsSettings.SPEC:
		if bool(e.get("cmd", false)):
			out.append(e)
	return out


static func row(id: String) -> Dictionary:
	for e in rows():
		if String(e.id) == id:
			return e
	return {}


static func value(e: Dictionary) -> float:
	return float(RtsSettings.i().get(String(e.id)))


static func default_of(e: Dictionary) -> float:
	return float(RtsSettings.code_value(String(e.id)))



static func set_row(e: Dictionary, v: float) -> void :
	v = clampf(v, float(e.lo), float(e.hi))
	if int(e.kind) == RtsSettings.Kind.INT:
		RtsSettings.i().set(String(e.id), roundi(v))
	else:
		RtsSettings.i().set(String(e.id), v)


static func is_changed(e: Dictionary) -> bool:
	return absf(value(e) - default_of(e)) > 0.0005



static func format(e: Dictionary, v: float) -> String:
	match String(e.get("fmt", "f")):
		"%":
			return "%d%%" % roundi(v * 100.0)
		"s":
			return "%d s" % roundi(v)
		"m":
			return "%d m" % roundi(v)
		"x":
			return "%.2fx" % v
		"n":
			return "%d" % roundi(v)
		"men":
			return "%d men" % roundi(v)
		"sup":
			return "%d" % roundi(v)
		"ms":
			return "AUTO" if v <= 0.0 else "%.1f ms" % v
		"zoom":
			return "OFF" if v <= 0.0 else "%d" % roundi(v)
	return "%.2f" % v
