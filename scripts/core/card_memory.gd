class_name CardMemory
extends RefCounted








































const HIGH_NEEDS_MB: = 5500

















const FULL_FX_NEEDS_MB: = 8800
const FULL_FX_NEEDS_MB_OLD: = 7500
static var old_card8: bool = UserArgs.args.has("--oldcard8")
const MAC_FULL_FX_GB: = 20.0

static var old_fit: bool = UserArgs.args.has("--oldfxfit")
const RAM_UNREAD: = -2.0
static var _ram_gb: = RAM_UNREAD


const CLASS_KEY: = "HKLM\\SYSTEM\\CurrentControlSet\\Control\\Class\\{4d36e968-e325-11ce-bfc1-08002be10318}"




const SMALL_CARDS: = [
	"radeon pro (4[56]\\d|5[5-7]\\dx?)(?!\\d)", "radeon pro vega (16|20)(?!\\d)", "radeon pro 5300m", 
	"gtx 16[35]0(?!\\d)", "gtx 1060 3gb", "gtx 1050(?!\\d)", "gtx 9[5-7]0(?!\\d)", "gtx 7[4-8][05](?!\\d)", 
	"gt 10[13]0(?!\\d)", "gt 7[1-4]0(?!\\d)", "\\bmx ?[1-5][1-7]0(?!\\d)", 
	"rtx 3050 (ti )?laptop", "rtx 2050(?!\\d)", 
	"rx 5[56]0(?!\\d)", "rx 460(?!\\d)", "rx 5300(?!\\d)", "rx 6[345]00(?!\\d)", 
]

const UNREAD: = -2
const UNKNOWN: = -1

static var _mb: = UNREAD

static var _source: = ""



static func off() -> bool:
	return UserArgs.args.has("--nocardfit") or OS.get_environment("DEFILADE_ANY_GRAPHICS").strip_edges() == "1"



static func tight() -> bool:
	if off() or old_fit:
		return false
	var m: = mb()
	if m > 0:
		return m < (FULL_FX_NEEDS_MB_OLD if old_card8 else FULL_FX_NEEDS_MB)
	var g: = mac_gb()
	return g > 0.0 and g < MAC_FULL_FX_GB



static func mac_gb() -> float:
	if _ram_gb == RAM_UNREAD:
		_ram_gb = 0.0
		for a: String in UserArgs.args:
			if a.begins_with("--macgb="):
				_ram_gb = maxf(float(a.substr(8)), 0.0)
				return _ram_gb
		if OS.get_name() == "macOS":
			_ram_gb = float(OS.get_memory_info().get("physical", 0)) / 1073741800.0
	return _ram_gb



static func tight_words() -> String:
	if not tight():
		return ""
	if mb() > 0:
		return "a %s card" % words()
	return "a %d GB Mac" % roundi(mac_gb())



static func mb() -> int:
	if _mb == UNREAD:
		_mb = _read()
	return _mb



static func ceiling() -> int:
	if off():
		return Quality.LEVELS - 1
	var m: = mb()
	if m > 0 and m < HIGH_NEEDS_MB:
		return Quality.Preset.MEDIUM
	return Quality.LEVELS - 1



static func fit(preset: int) -> int:
	return mini(preset, ceiling())



static func words() -> String:
	var m: = mb()
	if m <= 0:
		return ""
	return "%d GB" % roundi(float(m) / 1024.0) if m >= 1536 else "%d MB" % m



static func note(preset: int) -> String:

	var older: String = load("res://scripts/core/graphics_fallback.gd").note()
	if older != "":
		return older

	var lost: String = load("res://scripts/core/lost_card.gd").note()
	if lost != "":
		return lost
	var top: = ceiling()
	if top >= Quality.LEVELS - 1 or preset < top:

		if tight() and not bool(Quality.HALF_FX[clampi(preset, 0, Quality.LEVELS - 1)]):
			return "; effects at half size on %s" % tight_words()
		return ""
	return "; the most a %s card holds" % words()



static func line() -> String:
	var m: = mb()
	if m <= 0:
		return "[card] video memory not read: any GRAPHICS level"\
		+ (", effect sheets at half size (%s)" % tight_words() if tight() else "")
	var top: = ceiling()
	return "[card] %d MB of video memory (%s): %s" % [m, _source, 
		"any GRAPHICS level" + (", effect sheets at half size" if tight() else "") if top >= Quality.LEVELS - 1
		else "GRAPHICS up to %s" % Quality.PRESET_NAME[top]]


static func _read() -> int:
	for a: String in UserArgs.args:
		if a.begins_with("--cardmb="):
			_source = "staged"
			return maxi(int(a.substr(9)), UNKNOWN)
	if DisplayServer.get_name() == "headless":
		return UNKNOWN

	var kind: = RenderingServer.get_video_adapter_type()
	if kind == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU or kind == RenderingDevice.DEVICE_TYPE_CPU:
		return UNKNOWN
	var card: = RenderingServer.get_video_adapter_name()
	if OS.get_name() == "Windows":
		var m: = _registry_mb(card)
		if m > 0:
			_source = "registry"
			return m
	if OS.get_name() != "macOS" and small_card(card):
		_source = "by name"
		return 4096
	return UNKNOWN




static func _registry_mb(card: String) -> int:
	var reg: = "reg.exe"
	var root: = OS.get_environment("SystemRoot")
	if root != "" and FileAccess.file_exists(root + "\\System32\\reg.exe"):
		reg = root + "\\System32\\reg.exe"
	var out: Array = []
	var keys: = PackedStringArray()
	var code: = OS.execute(reg, ["query", CLASS_KEY], out)
	if code == -1:
		return UNKNOWN
	if code == 0 and not out.is_empty():
		keys = adapter_keys(String(out[0]))
	if keys.is_empty():
		keys = PackedStringArray(["0000", "0001", "0002", "0003"])
	var cards: Array = []
	for k: String in keys:
		out = []
		if OS.execute(reg, ["query", CLASS_KEY + "\\" + k], out) != 0 or out.is_empty():
			continue
		var got: = parse_adapter(String(out[0]))
		if int(got.mb) > 0:
			cards.append(got)
	return pick(cards, card)



static func adapter_keys(listing: String) -> PackedStringArray:
	var keys: = PackedStringArray()
	for raw: String in listing.split("\n"):
		var l: = raw.strip_edges()
		var cut: = l.rfind("\\")
		if cut < 0 or not l.to_upper().begins_with("HKEY_"):
			continue
		var tail: = l.substr(cut + 1)
		if tail.length() == 4 and tail.is_valid_int() and not keys.has(tail):
			keys.append(tail)
	return keys




static func parse_adapter(dump: String) -> Dictionary:
	var name: = ""
	var alt: = ""
	var wide: = 0
	var narrow: = 0
	for raw: String in dump.split("\n"):
		var v: = _value(raw)
		if v.is_empty():
			continue
		match v[0]:
			"DriverDesc":
				name = v[2]
			"HardwareInformation.AdapterString":
				if v[1] == "REG_SZ":
					alt = v[2]
			"HardwareInformation.qwMemorySize":
				wide = _number(v[1], v[2])
			"HardwareInformation.MemorySize":
				narrow = _number(v[1], v[2])
	var megs: = 0
	if wide > 0:
		megs = wide >> 20
	elif narrow > 0 and (narrow >> 20) < 4000:
		megs = narrow >> 20
	return {"name": name, "alt": alt, "mb": megs}




static func _value(raw: String) -> PackedStringArray:
	var l: = raw.strip_edges()
	var at: = l.find("REG_")
	if at <= 0 or l.to_upper().begins_with("HKEY_"):
		return PackedStringArray()
	var rest: = l.substr(at)
	var cut: = 0
	while cut < rest.length() and rest[cut] != " " and rest[cut] != "\t":
		cut += 1
	return PackedStringArray([l.substr(0, at).strip_edges(), rest.substr(0, cut), 
		rest.substr(cut).strip_edges()])




static func _number(type: String, data: String) -> int:
	if type == "REG_BINARY":
		var n: = 0
		for i in mini(data.length() >> 1, 8):
			n |= data.substr(i * 2, 2).hex_to_int() << (8 * i)
		return maxi(n, 0)
	if data.to_lower().begins_with("0x"):
		return maxi(data.hex_to_int(), 0)
	return maxi(data.to_int(), 0) if data.is_valid_int() else 0












static var old_pick: bool = UserArgs.args.has("--oldcardpick")


static func pick(cards: Array, card: String) -> int:
	if cards.is_empty():
		return UNKNOWN
	if cards.size() == 1:
		return int(cards[0].mb)
	var most: = 0
	if old_pick:
		for c: Dictionary in cards:
			if _same_card_old(String(c.name), card) or _same_card_old(String(c.alt), card):
				return int(c.mb)
			most = maxi(most, int(c.mb))
		return most
	var whole: = 0
	var part: = 0
	var want: = _plain(card)
	for c: Dictionary in cards:
		var m: = int(c.mb)
		most = maxi(most, m)
		for n: String in [String(c.name), String(c.alt)]:
			if want != "" and _plain(n) == want:
				whole = maxi(whole, m)
			elif same_card(n, card):
				part = maxi(part, m)
	if whole > 0:
		return whole
	if part > 0:
		return part
	return most





static func same_card(a: String, b: String) -> bool:
	var x: = _plain(a)
	var y: = _plain(b)
	if x == "" or y == "":
		return false
	if x == y:
		return true
	var short: = x if x.length() <= y.length() else y
	var long: = y if short == x else x
	return _has_model(short) and long.contains(short)


static func _has_model(plain: String) -> bool:
	for ch in plain:
		if ch >= "0" and ch <= "9":
			return true
	return false


static func _same_card_old(a: String, b: String) -> bool:
	var x: = _plain(a)
	var y: = _plain(b)
	return x != "" and y != "" and (x == y or x.contains(y) or y.contains(x))


static func _plain(n: String) -> String:
	var s: = n.to_lower()
	for cut: String in ["(tm)", "(r)", "nvidia", "amd", "intel", "geforce", "graphics", "series"]:
		s = s.replace(cut, " ")
	return " ".join(s.split(" ", false))



static func small_card(card: String) -> bool:
	var n: = card.to_lower()
	var re: = RegEx.new()
	for pattern: String in SMALL_CARDS:
		if re.compile(pattern) == OK and re.search(n) != null:
			return true
	return false
