extends Interactable
## Cửa xoay. Mở bằng interact hoặc bằng world flag (lever ở chỗ khác).

@export var open_angle := 95.0
@export var open_time := 0.9
@export var requires_flag: StringName = &""
@export var hinge_path: NodePath
@export var body_path: NodePath

var _hinge: Node3D
var _body: StaticBody3D
var _open := false


func _ready() -> void:
	super()
	verb = &"open"
	_hinge = get_node_or_null(hinge_path)
	_body = get_node_or_null(body_path)
	if not requires_flag.is_empty():
		EventBus.world_flag_changed.connect(_on_flag)
		if SaveSystem.world_flags.get(String(requires_flag), false):
			_open_door(true)


func can_interact() -> bool:
	if _open:
		return false
	if not requires_flag.is_empty() and not SaveSystem.world_flags.get(String(requires_flag), false):
		return false
	return true


func _after_interact() -> void:
	_open_door(false)


func _on_flag(f: StringName, v: bool) -> void:
	if f == requires_flag and v and not _open:
		_open_door(false)


func _open_door(instant: bool) -> void:
	_open = true
	prompt = ""
	if is_instance_valid(_body):
		_body.collision_layer = 0
	if not is_instance_valid(_hinge):
		return
	if instant:
		_hinge.rotation_degrees.y = open_angle
		return
	var t := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(_hinge, "rotation_degrees:y", open_angle, open_time)
	EventBus.camera_shake_requested.emit(0.12, 0.2)


func _apply_done_state() -> void:
	_open_door(true)


func get_save_data() -> Dictionary:
	return {"done": _done, "open": _open}


func apply_save_data(d: Dictionary) -> void:
	super(d)
	if bool(d.get("open", false)):
		_open_door(true)
