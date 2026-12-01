extends Node

@export var save_key: StringName = &"player_state"

const MAX_HP := 3
var hp := MAX_HP
var _invuln := 0.0
var _spawn := Vector3.ZERO
var _parent: Node3D


func _ready() -> void:
	_parent = get_parent()
	_spawn = _parent.global_position
	add_to_group(&"saveable")
	set_physics_process(false)
	EventBus.player_health_changed.emit(hp, MAX_HP)


func set_invulnerable(t: float) -> void:
	_invuln = t
	set_physics_process(true)


func _physics_process(dt: float) -> void:
	_invuln -= dt
	if _invuln <= 0.0:
		set_physics_process(false)


func damage(n: int) -> void:
	if _invuln > 0.0 or hp <= 0:
		return
	hp = maxi(hp - n, 0)
	_invuln = 0.9
	set_physics_process(true)
	EventBus.player_health_changed.emit(hp, MAX_HP)
	EventBus.camera_shake_requested.emit(0.35, 0.25)
	if hp == 0:
		EventBus.player_died.emit()
		respawn()


func respawn() -> void:
	hp = MAX_HP
	_parent.global_position = _spawn
	_parent.velocity = Vector3.ZERO
	EventBus.player_health_changed.emit(hp, MAX_HP)
	EventBus.player_respawned.emit()


func set_checkpoint(p: Vector3) -> void:
	_spawn = p


# --- save contract ---
func get_save_data() -> Dictionary:
	return {"hp": hp, "spawn": [_spawn.x, _spawn.y, _spawn.z], "pos": [
		_parent.global_position.x, _parent.global_position.y, _parent.global_position.z]}


func apply_save_data(d: Dictionary) -> void:
	hp = int(d.get("hp", MAX_HP))
	var s: Array = d.get("spawn", [0, 0, 0])
	_spawn = Vector3(s[0], s[1], s[2])
	var p: Array = d.get("pos", [s[0], s[1], s[2]])
	_parent.global_position = Vector3(p[0], p[1], p[2])
	EventBus.player_health_changed.emit(hp, MAX_HP)
