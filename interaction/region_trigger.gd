extends Area3D
## Vùng: đổi mood ánh sáng + ambience. Đây là công cụ "ánh sáng kể chuyện".

@export var region_id: StringName = &""
@export var mood: Dictionary = {}
@export var blend_time := 2.5
@export var ambience: StringName = &""
@export var checkpoint := false


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	monitorable = false
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)


func _on_enter(b: Node) -> void:
	if not b.is_in_group(&"player"):
		return
	EventBus.region_entered.emit(region_id)
	if not mood.is_empty():
		EventBus.mood_requested.emit(mood, blend_time)
	if not ambience.is_empty():
		EventBus.ambience_requested.emit(ambience, blend_time)
	if checkpoint and b.has_node("State"):
		b.get_node("State").set_checkpoint(global_position)
		EventBus.checkpoint_reached.emit(region_id)
		EventBus.save_requested.emit(&"checkpoint")


func _on_exit(b: Node) -> void:
	if b.is_in_group(&"player"):
		EventBus.region_exited.emit(region_id)
