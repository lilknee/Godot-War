class_name NetNat
extends RefCounted

































const STUN_SERVERS: = [["stun.l.google.com", 19302], ["stun.cloudflare.com", 3478]]




const CHANGE_SERVERS: = [["stun.gmx.net", 3478], ["stun.sip.us", 3478], 
	["stun.counterpath.net", 3478], ["stun.fitauto.ru", 3478]]

const MAGIC: = 554869826
const BINDING_REQUEST: = 1
const BINDING_SUCCESS: = 257
const ATTR_MAPPED: = 1
const ATTR_CHANGE_REQUEST: = 3
const ATTR_XOR_MAPPED: = 32

const ATTR_XOR_MAPPED_OLD: = 32800
const CHANGE_IP: = 4
const CHANGE_PORT: = 2







const PUNCH: = [15, 254, 68, 70, 76, 80]

var udp: PacketPeerUDP = null
var port: = 0

var state: = ""

var public_ip: = ""
var public_port: = 0


var mapping: = ""

var seen: = {}


var keep: Array = []



var inbound: = ""

var _pending: = {}
var _queries: = {}
var _sent_to: = {}
var _resolving: = {}
var _deadline: = 0
var _resend_t: = 0.0
var _plain_from_change: = 0
var _rng: = RandomNumberGenerator.new()



func open(p: int) -> Error:
	close()
	udp = PacketPeerUDP.new()
	var err: = udp.bind(p)
	if err != OK:
		udp = null
		return err
	port = p
	_rng.randomize()
	return OK



func close() -> void :
	if udp != null:
		udp.close()
		udp = null
	for k in _resolving:
		IP.erase_resolve_item(int(_resolving[k][0]))
	_resolving.clear()
	_pending.clear()
	if state == "asking":
		state = "done"
	if inbound == "asking":
		inbound = _door_verdict()


func busy() -> bool:
	return state == "asking" or inbound == "asking"



func ask(servers: Array = STUN_SERVERS, secs: = 2.0) -> void :
	state = "asking"
	_deadline = Time.get_ticks_msec() + int(secs * 1000.0)
	for s in servers:
		_resolve(str(s[0]), int(s[1]), 0)





func probe_inbound(servers: Array = CHANGE_SERVERS, secs: = 1.5) -> void :
	inbound = "asking"
	_plain_from_change = 0
	_deadline = maxi(_deadline, Time.get_ticks_msec() + int(secs * 1000.0))
	for s in servers:
		_resolve(str(s[0]), int(s[1]), CHANGE_IP | CHANGE_PORT)


func _resolve(host: String, p: int, change: int) -> void :
	if host.is_valid_ip_address():
		_query(host, p, change)
		return
	var id: = IP.resolve_hostname_queue_item(host, IP.TYPE_IPV4)
	if id == IP.RESOLVER_INVALID_ID:
		return
	_resolving["%s|%d" % [host, change]] = [id, p, change]


func _query(ip: String, p: int, change: int) -> void :
	_add_query(ip, p, change, change != 0)
	if change != 0:
		_add_query(ip, p, 0, true)


func _add_query(ip: String, p: int, change: int, door: bool) -> void :
	var key: = "%s|%d|%d|%s" % [ip, p, change, door]
	if not _queries.has(key):
		_queries[key] = {"ip": ip, "port": p, "change": change, "door": door, "answered": false}
		_send(_queries[key])


func _send(q: Dictionary) -> void :
	if udp == null:
		return
	var tx: = PackedByteArray()
	for i in 12:
		tx.append(_rng.randi() & 255)
	udp.set_dest_address(str(q.ip), int(q.port))
	udp.put_packet(request(tx, int(q.change)))
	_sent_to[str(q.ip)] = true
	_pending[tx.hex_encode()] = q


func tick(delta: float) -> void :
	if udp == null:
		return
	for key in _resolving.keys():
		var r: Array = _resolving[key]
		var st: = IP.get_resolve_item_status(int(r[0]))
		if st == IP.RESOLVER_STATUS_WAITING:
			continue
		var ip: = IP.get_resolve_item_address(int(r[0])) if st == IP.RESOLVER_STATUS_DONE else ""
		IP.erase_resolve_item(int(r[0]))
		_resolving.erase(key)
		if ip != "" and not ip.contains(":"):
			_query(ip, int(r[1]), int(r[2]))
	while udp.get_available_packet_count() > 0:
		var pkt: = udp.get_packet()
		var from: = udp.get_packet_ip()
		var r: = parse(pkt)
		if r.is_empty():
			continue
		var q: Dictionary = _pending.get((r.tx as PackedByteArray).hex_encode(), {})
		if q.is_empty():
			continue
		q.answered = true
		if int(q.change) != 0:

			if not _sent_to.has(from) and inbound == "asking":
				inbound = "reached"
			continue
		if bool(q.door):
			_plain_from_change += 1
			continue
		seen[str(q.ip)] = "%s:%d" % [r.ip, int(r.port)]
		if public_ip == "":
			public_ip = str(r.ip)
			public_port = int(r.port)
			keep = [str(q.ip), int(q.port)]
	var now: = Time.get_ticks_msec()



	_resend_t -= delta
	if _resend_t <= 0.0 and now < _deadline:
		_resend_t = 0.3
		for key in _queries:
			var q: Dictionary = _queries[key]
			if int(q.change) != 0 and inbound == "asking":
				_send(q)
			elif not bool(q.answered) and ( not bool(q.door) or inbound == "asking"):
				_send(q)
	if seen.size() >= 2:
		var ports: = {}
		for ip in seen:
			ports[str(seen[ip]).get_slice(":", 1)] = true
		mapping = "same" if ports.size() == 1 else "varies"
	if state == "asking":
		var plain_left: = false
		for key in _queries:
			var q: Dictionary = _queries[key]
			if int(q.change) == 0 and not bool(q.door) and not bool(q.answered):
				plain_left = true
		if now >= _deadline or (_resolving.is_empty() and not plain_left and not seen.is_empty()):
			state = "done"
	if inbound == "asking" and now >= _deadline:
		inbound = _door_verdict()


func _door_verdict() -> String:
	if inbound == "reached":
		return "reached"
	return "silent" if _plain_from_change > 0 else "unknown"





static func request(tx: PackedByteArray, change: = 0) -> PackedByteArray:
	var b: = StreamPeerBuffer.new()
	b.big_endian = true
	b.put_u16(BINDING_REQUEST)
	b.put_u16(8 if change != 0 else 0)
	b.put_u32(MAGIC)
	b.put_data(tx.slice(0, 12))
	if change != 0:
		b.put_u16(ATTR_CHANGE_REQUEST)
		b.put_u16(4)
		b.put_u32(change)
	return b.data_array




static func parse(pkt: PackedByteArray) -> Dictionary:
	if pkt.size() < 20:
		return {}
	var b: = StreamPeerBuffer.new()
	b.big_endian = true
	b.data_array = pkt
	if b.get_u16() != BINDING_SUCCESS:
		return {}
	var n: = b.get_u16()
	if b.get_u32() != MAGIC or 20 + n > pkt.size():
		return {}
	var tx: = pkt.slice(8, 20)
	b.seek(20)
	var ip: = ""
	var port: = 0
	var xor: = false
	while b.get_position() + 4 <= 20 + n:
		var at: = b.get_u16()
		var al: = b.get_u16()
		var start: = b.get_position()
		if start + al > pkt.size():
			return {}
		if al >= 8 and (at == ATTR_XOR_MAPPED or at == ATTR_XOR_MAPPED_OLD
				or (at == ATTR_MAPPED and not xor)):
			b.get_u8()
			var family: = b.get_u8()
			var p: = b.get_u16()
			var a: = b.get_u32()
			if family == 1:
				if at != ATTR_MAPPED:
					p ^= MAGIC >> 16
					a ^= MAGIC
					xor = true
				port = p
				ip = "%d.%d.%d.%d" % [(a >> 24) & 255, (a >> 16) & 255, (a >> 8) & 255, a & 255]
		b.seek(start + ((al + 3) & ~ 3))
	if ip == "":
		return {}
	return {"tx": tx, "ip": ip, "port": port}
