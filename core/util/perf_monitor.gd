extends Node
## Đo GPU/CPU ms thật, tự điều chỉnh resolution. Hysteresis chống nhấp nháy.

const WINDOW := 0.5
const DROP_MS := 19.0
const RAISE_MS := 12.5
const BAD_N := 4
const GOOD_N := 12
const STEP := 0.05
const COOLDOWN := 3.0

var avg_gpu_ms := 0.0
var avg_cpu_ms := 0.0
var _rid: RID
var _accum := 0.0
var _bad := 0
var _good := 0
var _cd := 2.0
var _eg := 0.0
var _ec := 0.0


func _ready() -> void:
	_rid = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_rid, true)
	set_process(false)
	EventBus.game_state_changed.connect(_on_state)


func _on_state(_o: int, n: int) -> void:
	set_process(n == GameManager.State.PLAYING and Settings.auto_quality)
	_bad = 0
	_good = 0


func _process(d: float) -> void:
	if _cd > 0.0:
		_cd -= d
		return
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(_rid)
	var cpu := RenderingServer.viewport_get_measured_render_time_cpu(_rid)
	if gpu <= 0.0:
		gpu = 1000.0 / maxf(Engine.get_frames_per_second(), 1.0)
	_eg = lerpf(_eg, gpu, 0.15) if _eg > 0.0 else gpu
	_ec = lerpf(_ec, cpu, 0.15) if _ec > 0.0 else cpu
	_accum += d
	if _accum < WINDOW:
		return
	_accum = 0.0
	avg_gpu_ms = _eg
	avg_cpu_ms = _ec
	var w := maxf(_eg, _ec)
	if w > DROP_MS:
		_bad += 1
		_good = 0
	elif w < RAISE_MS:
		_good += 1
		_bad = 0
	else:
		_bad = 0
		_good = 0
	if _bad >= BAD_N:
		_bad = 0
		_cd = COOLDOWN
		Settings.set_resolution_scale(Settings.current_scale - STEP)
	elif _good >= GOOD_N:
		_good = 0
		_cd = COOLDOWN
		Settings.set_resolution_scale(Settings.current_scale + STEP)
