extends Node3D
## Không query physics mỗi frame. Area3D duy trì danh sách ứng viên,
## chấm điểm 10Hz, chỉ raycast occlusion cho ứng viên tốt nhất.

const TICK := 0.1
const VERB_RANGE := {&"pickup": 2.0, &"read": 3.0, &"open": 2.5, &"toggle": 2.5}

var _candidates: Array[Node] = []
var _best: Node = null
var _accum := 0.0

@onready var sensor: Area3D = $Sensor
@onready var occlusion: RayCast3D = $Occlusion
@onready var player: Node3D = get_parent()


func _ready() -> void:
	sensor.body_entered.connect(_on_enter)
	sensor.area_entered.connect(_on_enter)
	sensor.body_exited.connect(_on_exit)
	sensor.area_exited.connect(_on_exit)
	InputRouter.interact_tapped.connect(_try_interact)


func _on_enter(n: Node) -> void:
	if n.has_method("interact") and not _candidates.has(n):
		_candidates.append(n)


func _on_exit(n: Node) -> void:
	_candidates.erase(n)
	if _best == n:
		_set_best(null)


func _process(dt: float) -> void:
	_accum += dt
	if _accum < TICK:
		return
	_accum = 0.0
	_evaluate()


func _evaluate() -> void:
	var best: Node = null
	var best_score := -INF
	var eye := player.global_position + Vector3(0, 1.3, 0)
	var facing: Vector3 = -player.get_node("Visual").global_transform.basis.z
	for c in _candidates:
		if not is_instance_valid(c) or not c.can_interact():
			continue
		var to: Vector3 = c.global_position - eye
		var dist := to.length()
		var verb: StringName = c.verb
		var maxr: float = VERB_RANGE.get(verb, 2.5)
		if dist > maxr:
			continue
		var align := facing.normalized().dot(to.normalized())
		if align < 0.15:
			continue
		var score: float = align * 2.0 + (1.0 - dist / maxr)
		if score > best_score:
			best_score = score
			best = c
	if best != _best:
		if best != null and _blocked(best, eye):
			best = null
		_set_best(best)


func _blocked(n: Node, eye: Vector3) -> bool:
	occlusion.global_position = eye
	occlusion.target_position = occlusion.to_local(n.global_position)
	occlusion.force_raycast_update()
	return occlusion.is_colliding()


func _set_best(n: Node) -> void:
	if _best == n:
		return
	if is_instance_valid(_best):
		_best.set_highlight(false)
		EventBus.interactable_unfocused.emit(_best)
	_best = n
	if is_instance_valid(_best):
		_best.set_highlight(true)
		EventBus.interactable_focused.emit(_best, _best.prompt)


func _try_interact() -> void:
	if not GameManager.is_gameplay_active():
		return
	if not is_instance_valid(_best):
		return
	if _best.can_interact():
		_best.interact()
		EventBus.interaction_performed.emit(_best, _best.verb)
		_evaluate()
	else:
		EventBus.interaction_failed.emit(_best, &"locked")


func force_interact() -> void:
	_try_interact()
