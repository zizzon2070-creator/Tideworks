extends CharacterBody3D

@export var walk_speed := 4.2
@export var accel := 18.0
@export var decel := 22.0
@export var turn_speed := 12.0
@export var dodge_speed := 11.0
@export var dodge_time := 0.26
@export var dodge_cooldown := 0.75

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _cam: Camera3D
var _dodge_t := 0.0
var _dodge_cd := 0.0
var _dodge_dir := Vector3.ZERO
var _locked := false

@onready var visual: Node3D = $Visual
@onready var target: Marker3D = $CameraTarget
@onready var state: Node = $State
@onready var lantern: OmniLight3D = $Lantern


func _ready() -> void:
	add_to_group(&"player")
	for m in [$Visual/Body, $Visual/Head]:
		m.material_override = ArtDirector.mat(&"player")
	lantern.light_color = ArtDirector.color(&"amber")
	_cam = get_viewport().get_camera_3d()
	EventBus.player_spawned.emit(self)
	EventBus.note_opened.connect(func(_a, _b): _locked = true)
	EventBus.note_closed.connect(func(): _locked = false)


func set_camera(c: Camera3D) -> void:
	_cam = c


func dodge() -> void:
	if _dodge_cd > 0.0 or _locked or not is_on_floor():
		return
	var d := _desired_dir()
	_dodge_dir = d if d.length_squared() > 0.01 else -global_transform.basis.z
	_dodge_t = dodge_time
	_dodge_cd = dodge_cooldown
	state.set_invulnerable(dodge_time)
	EventBus.sfx_requested.emit(&"dodge", global_position)


func _desired_dir() -> Vector3:
	var iv := InputRouter.move_vector
	if iv.length_squared() < 0.0004 or _cam == null:
		return Vector3.ZERO
	var fwd := -_cam.global_transform.basis.z
	var right := _cam.global_transform.basis.x
	fwd.y = 0.0
	right.y = 0.0
	fwd = fwd.normalized()
	right = right.normalized()
	# iv.y âm = đẩy lên = đi tới
	var d := right * iv.x - fwd * iv.y
	return d.limit_length(1.0)


func _physics_process(dt: float) -> void:
	if _dodge_cd > 0.0:
		_dodge_cd -= dt

	if not is_on_floor():
		velocity.y -= gravity * dt
	elif velocity.y < 0.0:
		velocity.y = -0.5

	if _dodge_t > 0.0:
		_dodge_t -= dt
		velocity.x = _dodge_dir.x * dodge_speed
		velocity.z = _dodge_dir.z * dodge_speed
	else:
		var d := Vector3.ZERO if _locked else _desired_dir()
		var target_v := d * walk_speed
		var rate := accel if d.length_squared() > 0.001 else decel
		velocity.x = move_toward(velocity.x, target_v.x, rate * dt)
		velocity.z = move_toward(velocity.z, target_v.z, rate * dt)
		if d.length_squared() > 0.001:
			var want := atan2(-d.x, -d.z)
			visual.rotation.y = lerp_angle(visual.rotation.y, want, turn_speed * dt)

	move_and_slide()
