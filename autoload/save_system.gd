extends Node
## Ghi nguyên tử. Object muốn lưu -> group "saveable" + save_key + get/apply_save_data().

const SAVE_VERSION := 1
const SAVE_DIR := "user://saves"
const SLOT_COUNT := 3
const GROUP := &"saveable"

var current_slot := 0
var world_flags: Dictionary = {}
var _cache: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	EventBus.save_requested.connect(func(_r): save_game(current_slot))
	EventBus.world_flag_changed.connect(func(f, v): world_flags[String(f)] = v)
	EventBus.scene_load_started.connect(func(_p): capture())
	EventBus.scene_ready.connect(func(_p): if not _cache.is_empty(): _apply(_cache))


func capture() -> Dictionary:
	var objs := {}
	for n in get_tree().get_nodes_in_group(GROUP):
		if not is_instance_valid(n) or not n.has_method("get_save_data"):
			continue
		var k := String(n.get("save_key"))
		if k.is_empty():
			push_warning("[Save] thiếu save_key: %s" % n.name)
			continue
		if objs.has(k):
			push_error("[Save] trùng save_key '%s'" % k)
		objs[k] = n.get_save_data()
	_cache = {
		"version": SAVE_VERSION,
		"timestamp": int(Time.get_unix_time_from_system()),
		"scene": GameManager.current_scene_path,
		"flags": world_flags.duplicate(true),
		"objects": objs,
	}
	return _cache


func save_game(slot: int, _reason: StringName = &"manual") -> bool:
	var data := capture()
	var final := _path(slot)
	var tmp := final + ".tmp"
	var bak := final + ".bak"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("[Save] tmp fail err %d" % FileAccess.get_open_error())
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.flush()
	f.close()
	var dir := DirAccess.open(SAVE_DIR)
	if dir == null:
		return false
	if FileAccess.file_exists(final):
		if FileAccess.file_exists(bak):
			dir.remove(bak)
		dir.rename(final, bak)
	if dir.rename(tmp, final) != OK:
		if FileAccess.file_exists(bak):
			dir.rename(bak, final)
		return false
	EventBus.save_completed.emit(slot)
	return true


func load_game(slot: int) -> bool:
	var d := _read(slot)
	if d.is_empty():
		return false
	d["version"] = SAVE_VERSION
	_cache = d
	world_flags.clear()
	for k in d.get("flags", {}):
		world_flags[k] = d["flags"][k]
	current_slot = slot
	EventBus.load_completed.emit(slot)
	if String(d.get("scene", "")) == GameManager.current_scene_path:
		_apply(d)
	return true


func _apply(d: Dictionary) -> void:
	var objs: Dictionary = d.get("objects", {})
	for n in get_tree().get_nodes_in_group(GROUP):
		if not is_instance_valid(n) or not n.has_method("apply_save_data"):
			continue
		var k := String(n.get("save_key"))
		if objs.has(k):
			n.apply_save_data(objs[k])


func _read(slot: int) -> Dictionary:
	var p := _path(slot)
	if not FileAccess.file_exists(p):
		return {}
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		return {}
	var t := f.get_as_text()
	f.close()
	var j := JSON.new()
	if j.parse(t) == OK and j.data is Dictionary:
		return j.data
	push_error("[Save] JSON hỏng slot %d dòng %d" % [slot, j.get_error_line()])
	var b := p + ".bak"
	if FileAccess.file_exists(b):
		var fb := FileAccess.open(b, FileAccess.READ)
		if fb:
			var bt := fb.get_as_text()
			fb.close()
			var j2 := JSON.new()
			if j2.parse(bt) == OK and j2.data is Dictionary:
				return j2.data
	return {}


func has_save(slot: int) -> bool:
	return FileAccess.file_exists(_path(slot))


func get_saved_scene(slot: int) -> String:
	return String(_read(slot).get("scene", ""))


func get_slot_meta(slot: int) -> Dictionary:
	var d := _read(slot)
	return {} if d.is_empty() else {"timestamp": int(d.get("timestamp", 0)), "scene": d.get("scene", "")}


func delete_slot(slot: int) -> void:
	var dir := DirAccess.open(SAVE_DIR)
	if dir == null:
		return
	for p in [_path(slot), _path(slot) + ".bak", _path(slot) + ".tmp"]:
		if FileAccess.file_exists(p):
			dir.remove(p)


func _path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot]
