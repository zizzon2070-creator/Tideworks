extends Node
## Pool SFX 3D + crossfade ambience. Không có asset thì im lặng, không crash.

const POOL := 8
var sfx_bank: Dictionary = {}       # StringName -> AudioStream
var ambience_bank: Dictionary = {}
var _players: Array[AudioStreamPlayer3D] = []
var _idx := 0
var _amb_a: AudioStreamPlayer
var _amb_b: AudioStreamPlayer
var _use_a := true
var _current: StringName = &""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL:
		var p := AudioStreamPlayer3D.new()
		p.bus = &"SFX"
		p.max_distance = 30.0
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p)
		_players.append(p)
	_amb_a = AudioStreamPlayer.new()
	_amb_b = AudioStreamPlayer.new()
	_amb_a.bus = &"Ambience"
	_amb_b.bus = &"Ambience"
	add_child(_amb_a)
	add_child(_amb_b)
	EventBus.sfx_requested.connect(_on_sfx)
	EventBus.ambience_requested.connect(_on_amb)
	_load_banks()


func _load_banks() -> void:
	# Thả file vào res://audio/sfx/<name>.ogg và res://audio/amb/<name>.ogg
	for dir_pair in [["res://audio/sfx", sfx_bank], ["res://audio/amb", ambience_bank]]:
		var d := DirAccess.open(dir_pair[0])
		if d == null:
			continue
		for f in d.get_files():
			if f.get_extension() in ["ogg", "wav"]:
				var s := load(dir_pair[0] + "/" + f)
				if s:
					dir_pair[1][StringName(f.get_basename())] = s


func _on_sfx(id: StringName, pos: Vector3) -> void:
	if not sfx_bank.has(id):
		return
	var p := _players[_idx]
	_idx = (_idx + 1) % POOL
	p.stream = sfx_bank[id]
	p.global_position = pos
	p.pitch_scale = randf_range(0.94, 1.06)   # chống lặp tai
	p.play()


func _on_amb(id: StringName, blend: float) -> void:
	if id == _current or not ambience_bank.has(id):
		return
	_current = id
	var from := _amb_a if _use_a else _amb_b
	var to := _amb_b if _use_a else _amb_a
	_use_a = not _use_a
	to.stream = ambience_bank[id]
	to.volume_db = -40.0
	to.play()
	var t := create_tween().set_parallel(true)
	t.tween_property(to, "volume_db", -6.0, blend)
	t.tween_property(from, "volume_db", -40.0, blend)
	t.chain().tween_callback(from.stop)
