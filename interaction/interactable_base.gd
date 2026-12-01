class_name Interactable
extends Area3D

@export var save_key: StringName = &""
@export var verb: StringName = &"open"
@export var prompt: String = "Mở"
@export var flag: StringName = &""
@export var note_body: String = ""
@export var visual_path: NodePath

var _done := false
var _visual: MeshInstance3D
var _base_emission := 0.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true
	add_to_group(&"saveable")
	if save_key.is_empty():
		save_key = StringName("%s_%s" % [get_parent().name, name])
	if visual_path:
		_visual = get_node_or_null(visual_path)
	if not flag.is_empty() and SaveSystem.world_flags.get(String(flag), false):
		_done = true
		_apply_done_state()


func can_interact() -> bool:
	return not _done


func interact() -> void:
	_done = true
	if not flag.is_empty():
		EventBus.world_flag_changed.emit(flag, true)
	_apply_done_state()
	EventBus.sfx_requested.emit(verb, global_position)
	_after_interact()


func _after_interact() -> void:
	match verb:
		&"read":
			EventBus.note_opened.emit(save_key, note_body)
		&"pickup":
			if is_instance_valid(_visual):
				_visual.visible = false


func _apply_done_state() -> void:
	pass


func set_highlight(on: bool) -> void:
	if not is_instance_valid(_visual):
		return
	var m := _visual.material_override as ShaderMaterial
	if m == null:
		return
	# Highlight = đổi rim, KHÔNG đổi albedo -> không phá value structure.
	m.set_shader_parameter("rim_strength", 0.45 if on else 0.05)
	m.set_shader_parameter("rim_color", ArtDirector.color(&"beacon") if on else ArtDirector.color(&"horizon"))


func get_save_data() -> Dictionary:
	return {"done": _done}


func apply_save_data(d: Dictionary) -> void:
	_done = bool(d.get("done", false))
	if _done:
		_apply_done_state()
