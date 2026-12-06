class_name RenderThread
extends RefCounted
































const OFF: = 0
const SEPARATE: = 1

static var _running: = -1
static var _probe_thread: = -1




static func running() -> int:
	if _running < 0:
		_probe_thread = -1
		RenderingServer.call_on_render_thread(Callable(RenderThread, &"_probe"))
		RenderingServer.get_video_adapter_name()
		_running = SEPARATE if _probe_thread >= 0 and _probe_thread != OS.get_main_thread_id()\
		else OFF
	return _running


static func _probe() -> void :
	_probe_thread = OS.get_thread_caller_id()



static func tag() -> String:
	return "separate" if running() == SEPARATE else "safe"








const ASK_EVERY_MS: = 250
static var _times: = {}


static func _times_of(rid: RID) -> Array:
	var key: = rid.get_id()
	var now: = Time.get_ticks_msec()
	var t: Variant = _times.get(key)
	if t == null or running() != SEPARATE or now - int((t as Array)[0]) >= ASK_EVERY_MS:
		t = [now, RenderingServer.viewport_get_measured_render_time_cpu(rid), 
			RenderingServer.viewport_get_measured_render_time_gpu(rid)]
		_times[key] = t
	return t as Array



static func render_time_cpu(rid: RID) -> float:
	return float(_times_of(rid)[1])



static func render_time_gpu(rid: RID) -> float:
	return float(_times_of(rid)[2])
