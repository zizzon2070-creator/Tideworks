extends Node

enum State { BOOT, LOADING, PLAYING, PAUSED, DIALOGUE, CUTSCENE }

const FADE_TIME := 0.28
var state: State = State.BOOT
var current_scene_path: String = ""
var _pending_path := ""
var _transitioning := false
var _fade_layer: CanvasLayer
var _fade_rect: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	Engine.max_fps = 60
	_build_fade()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			EventBus.save_requested.emit(&"app_background")
			if state == State.PLAYING:
				set_paused(true)
		NOTIFICATION_WM_CLOSE_REQUEST:
			EventBus.save_requested.emit(&"quit")
			await get_tree().process_frame
			get_tree().quit()


func _set_state(s: State) -> void:
	if state == s:
		return
	var old := state
	state = s
	get_tree().paused = (s == State.PAUSED)
	EventBus.game_state_changed.emit(old, s)


func set_paused(v: bool) -> void:
	if _transitioning:
		return
	if v and state == State.PLAYING:
		_set_state(State.PAUSED)
	elif not v and state == State.PAUSED:
		_set_state(State.PLAYING)


func enter_dialogue() -> void:
	if state == State.PLAYING:
		_set_state(State.DIALOGUE)


func exit_dialogue() -> void:
	if state == State.DIALOGUE:
		_set_state(State.PLAYING)


func is_gameplay_active() -> bool:
	return state == State.PLAYING


func change_scene(path: String) -> void:
	if _transitioning or path.is_empty():
		return
	_transitioning = true
	_pending_path = path
	_set_state(State.LOADING)
	EventBus.scene_load_started.emit(path)
	await _fade(1.0)
	if ResourceLoader.load_threaded_request(path, "PackedScene", false) != OK:
		push_error("[GM] load request fail: %s" % path)
		await _fade(0.0)
		_transitioning = false
		_set_state(State.PLAYING)
		return
	set_process(true)


func _process(_d: float) -> void:
	var prog: Array = []
	match ResourceLoader.load_threaded_get_status(_pending_path, prog):
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			EventBus.scene_load_progress.emit(_pending_path, float(prog[0]))
		ResourceLoader.THREAD_LOAD_LOADED:
			set_process(false)
			_swap(ResourceLoader.load_threaded_get(_pending_path))
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			set_process(false)
			push_error("[GM] load fail: %s" % _pending_path)
			await _fade(0.0)
			_transitioning = false
			_set_state(State.PLAYING)


func _swap(packed: PackedScene) -> void:
	var tree := get_tree()
	tree.paused = false
	var old := tree.current_scene
	if is_instance_valid(old):
		tree.root.remove_child(old)
		old.queue_free()
	var s := packed.instantiate()
	tree.root.add_child(s)
	tree.current_scene = s
	current_scene_path = _pending_path
	await tree.process_frame
	await tree.process_frame
	await _fade(0.0)
	_transitioning = false
	_set_state(State.PLAYING)
	EventBus.scene_ready.emit(current_scene_path)


func _build_fade() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 128
	add_child(_fade_layer)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.02, 0.03, 0.05)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade_rect)
	_fade_rect.modulate.a = 0.0


func _fade(a: float) -> void:
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP if a > 0.0 else Control.MOUSE_FILTER_IGNORE
	var t := create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_property(_fade_rect, "modulate:a", a, FADE_TIME)
	await t.finished


func request_quit() -> void:
	if _transitioning:
		return
	_transitioning = true
	EventBus.save_requested.emit(&"quit")
	await _fade(1.0)
	get_tree().quit()
