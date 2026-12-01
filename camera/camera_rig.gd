extends Node3D
## Yaw ở root, pitch ở Arm. Giới hạn pitch, auto-recenter nhẹ, shake.

@export var pitch_min := -30.0
@export var pitch_max := 45.0
@export var follow_sharp := 12.0
@export var recenter_delay := 3.0
@export var recenter_speed := 0.9
@export var shoulder := 0.55

var yaw := 0.0
var pitch := -0.18
var _idle := 0.0
var _shake := 0.0
var _shake_t := 0.0
var _player: Node3D
var _target: Marker3D
var _rng := RandomNumberGenerator.new()

@onready var arm: SpringArm3D = $Arm
@onready var cam: Camera3D = $Arm/Camera3D


func _ready() -> void:
	_rng.seed = 1337
	add_to_group(&"camera_rig")
	arm.add_excluded_object(get_parent().get_node_or_null("Player"))
	EventBus.player_spawned.connect(_on_player)
	EventBus.camera_shake_requested.connect(func(s, d): _shake = s; _shake_t = d)
	var p := get_tree().get_first_node_in_group(&"player")
	if p:
		_on_player(p)


func _on_player(p: Node3D) -> void:
	_player = p
	_target = p.get_node("CameraTarget")
	arm.add_excluded_object(p.get_rid())
	global_position = _target.global_position
	if p.has_method("set_camera"):
		p.set_camera(cam)


func _process(dt: float) -> void:
	if not is_instance_valid(_player):
		return
	var look := InputRouter.consume_look()
	if look.length_squared() > 0.000001 and GameManager.is_gameplay_active():
		yaw -= look.x
		pitch -= look.y * (-1.0 if Settings.invert_y else 1.0)
		pitch = clampf(pitch, deg_to_rad(pitch_min), deg_to_rad(pitch_max))
		_idle = 0.0
	else:
		_idle += dt
		if _idle > recenter_delay and InputRouter.move_vector.length() > 0.25:
			# Chỉ recenter khi đang di chuyển -> tránh xoay lúc người chơi đang ngắm cảnh.
			var want := atan2(-_player.get_node("Visual").global_transform.basis.z.x,
				-_player.get_node("Visual").global_transform.basis.z.z)
			yaw = lerp_angle(yaw, want, recenter_speed * dt)

	rotation.y = yaw
	arm.rotation.x = pitch

	var want_pos := _target.global_position + global_transform.basis.x * shoulder
	global_position = global_position.lerp(want_pos, clampf(follow_sharp * dt, 0, 1))

	if _shake_t > 0.0:
		_shake_t -= dt
		var k := _shake * (_shake_t / maxf(_shake_t + dt, 0.001))
		cam.h_offset = _rng.randf_range(-k, k) * 0.05
		cam.v_offset = _rng.randf_range(-k, k) * 0.05
	else:
		cam.h_offset = 0.0
		cam.v_offset = 0.0
