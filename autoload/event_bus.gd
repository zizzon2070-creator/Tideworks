extends Node
## Chỉ khai báo signal. Không logic, không state.
## CẤM signal phát mỗi frame — việc per-frame đi đường reference trực tiếp.

# flow
signal game_state_changed(old_state: int, new_state: int)
signal scene_load_started(path: String)
signal scene_load_progress(path: String, percent: float)
signal scene_ready(path: String)
# player
signal player_spawned(player: Node3D)
signal player_health_changed(current: int, maximum: int)
signal player_died
signal player_respawned
# interaction
signal interactable_focused(target: Node3D, prompt: String)
signal interactable_unfocused(target: Node3D)
signal interaction_performed(target: Node3D, verb: StringName)
signal interaction_failed(target: Node3D, reason: StringName)
# world
signal region_entered(region_id: StringName)
signal region_exited(region_id: StringName)
signal world_flag_changed(flag: StringName, value: bool)
signal checkpoint_reached(checkpoint_id: StringName)
# ui
signal note_opened(note_id: StringName, body: String)
signal note_closed
signal subtitle_requested(text: String, duration: float)
# audio / camera command
signal sfx_requested(sfx_id: StringName, world_position: Vector3)
signal ambience_requested(ambience_id: StringName, blend_time: float)
signal camera_shake_requested(strength: float, duration: float)
signal mood_requested(mood: Dictionary, blend_time: float)
# save
signal save_requested(reason: StringName)
signal save_completed(slot: int)
signal load_completed(slot: int)
