extends Node
## Router touch: nửa trái = stick động, nửa phải = look.
## Tap phải (ngắn, ít dịch chuyển) = interact. Nút Dodge/Attack là Control riêng.
## Dùng _unhandled_input để UI được ưu tiên trước.

signal interact_tapped

const LEFT_RATIO := 0.42
const TAP_TIME := 0.22
const TAP_DIST := 18.0
const STICK_RADIUS := 110.0
const LOOK_GAIN := 0.0032

var move_vector: Vector2 = Vector2.ZERO
var look_delta: Vector2 = Vector2.ZERO
var stick_origin: Vector2 = Vector2.ZERO
var stick_tip: Vector2 = Vector2.ZERO
var stick_active := false

var _move_id := -1
var _look_id := -1
var _look_start := Vector2.ZERO
var _look_time := 0.0
var _look_travel := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(e: InputEvent) -> void:
	if not GameManager.is_gameplay_active():
		_release_all()
		return
	var w := get_viewport().get_visible_rect().size.x

	if e is InputEventScreenTouch:
		if e.pressed:
			if e.position.x < w * LEFT_RATIO and _move_id == -1:
				_move_id = e.index
				stick_origin = e.position
				stick_tip = e.position
				stick_active = true
				move_vector = Vector2.ZERO
			elif _look_id == -1:
				_look_id = e.index
				_look_start = e.position
				_look_time = 0.0
				_look_travel = 0.0
		else:
			if e.index == _move_id:
				_move_id = -1
				move_vector = Vector2.ZERO
				stick_active = false
			elif e.index == _look_id:
				if _look_time <= TAP_TIME and _look_travel <= TAP_DIST:
					interact_tapped.emit()
				_look_id = -1

	elif e is InputEventScreenDrag:
		if e.index == _move_id:
			var d := e.position - stick_origin
			if d.length() > STICK_RADIUS:
				# stick động: kéo quá bán kính thì tâm đi theo, tay không bị "tuột"
				stick_origin = e.position - d.normalized() * STICK_RADIUS
				d = e.position - stick_origin
			stick_tip = stick_origin + d
			move_vector = d / STICK_RADIUS
		elif e.index == _look_id:
			_look_time += e.relative.length() * 0.0  # thời gian tính ở _process
			_look_travel += e.relative.length()
			look_delta += e.relative * LOOK_GAIN * Settings.look_sensitivity


func _process(d: float) -> void:
	if _look_id != -1:
		_look_time += d


func consume_look() -> Vector2:
	var v := look_delta
	look_delta = Vector2.ZERO
	return v


func _release_all() -> void:
	_move_id = -1
	_look_id = -1
	move_vector = Vector2.ZERO
	look_delta = Vector2.ZERO
	stick_active = false
