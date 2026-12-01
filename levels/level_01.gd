extends Node3D

@onready var env: WorldEnvironment = $WorldEnvironment
@onready var sun: DirectionalLight3D = $Sun
@onready var builder: Node3D = $Builder
@onready var player: CharacterBody3D = $Player


func _ready() -> void:
	env.environment = ArtDirector.environment
	ArtDirector.sun = sun
	sun.light_color = OKLCH.to_color(0.93, 0.018, 232)  # nắng lạnh, đèn ấm -> tương phản nóng/lạnh

	var data := LevelData.build()
	builder.build(data)
	player.global_position = data.spawn

	if SaveSystem.has_save(SaveSystem.current_slot):
		SaveSystem.load_game(SaveSystem.current_slot)

	# Debug tools — chỉ trong editor/debug build
	if OS.is_debug_build():
		var dbg := preload("res://debug/palette_debug.gd").new()
		add_child(dbg)

	EventBus.scene_ready.emit("res://levels/level_01.tscn")
