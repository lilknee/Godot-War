class_name CrackBack
extends RefCounted

















































const K: = 4.0

const OPEN_ZOOM: = 33.0

const DB_DOUBLING: = 4.5


const PITCH_DOUBLING: = -3.0
const B_REF: = 16.5

static var on: bool = not UserArgs.args.has("--nocrackback")
static var k: float = _arg("--crackback=", K, 1.0, 8.0)


static var deep: float = _arg("--crackbackdeep=", 1.0, 0.0, 1.0)

static var air: bool = not UserArgs.args.has("--nocrackbackair")

static var started: = 0


static func _arg(flag: String, fallback: float, lo: float, hi: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(flag):
			return clampf(float(a.substr(flag.length())), lo, hi)
	return fallback




static func most() -> float:
	return Game.ZOOM_MAX / OPEN_ZOOM



static func factor(zoom: float) -> float:
	if not on or k <= 1.0:
		return 1.0
	var kk: = minf(k, most())
	if zoom <= OPEN_ZOOM:
		return kk
	var t: = clampf(log(zoom / OPEN_ZOOM) / log(Game.ZOOM_MAX / OPEN_ZOOM), 0.0, 1.0)
	return pow(kk, 1.0 - t)





static func dry_db(f: float, over: = 0.0) -> float:
	if f <= 1.0:
		return 0.0
	return - DB_DOUBLING * log(f) / log(2.0) - maxf(over, 0.0)




static func pitch_kept(b: float, f: float) -> float:
	if f <= 1.0 or deep >= 1.0:
		return 0.0
	var now: = minf(PITCH_DOUBLING * log(maxf(b, 1.0) / B_REF) / log(2.0), 0.0)
	var was: = minf(PITCH_DOUBLING * log(maxf(b / f, 1.0) / B_REF) / log(2.0), 0.0)
	return (1.0 - deep) * (was - now)




static func air_zoom(zoom: float) -> float:
	if not air:
		return zoom
	var f: = factor(zoom)
	return zoom if f <= 1.0 else minf(zoom * f, Game.ZOOM_MAX)



static func summary(zoom: float) -> String:
	var f: = factor(zoom)
	return "on=%s k=%.2f zoom=%.0f factor=%.2f (a crack %+.1f dB under where it was heard, %.1f st deeper past 16.5 m, the air of zoom %.0f) set back=%d" % [
		on, k, zoom, f, dry_db(f), deep * 3.0 * log(f) / log(2.0), air_zoom(zoom), started]
