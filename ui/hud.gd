extends CanvasLayer
## HUD tối giản. Chiếm < 12% màn hình. Không card, không border thừa, không gradient.

const StickScript := preload("res://core/input/virtual_stick.gd")
const BtnScript := preload("res://core/input/touch_button.gd")

var _root: Control
var _prompt: Label
var _hp_dots: HBoxContainer
var _note: PanelContainer
var _note_text: RichTextLabel
var _subtitle: Label


func _ready() -> void:
	_root = $Root
	_build_stick()
	_build_buttons()
	_build_health()
	_build_prompt()
	_build_note()
	_build_subtitle()

	EventBus.interactable_focused.connect(func(_t, p): _show_prompt(p))
	EventBus.interactable_unfocused.connect(func(_t): _show_prompt(""))
	EventBus.player_health_changed.connect(_on_hp)
	EventBus.note_opened.connect(_open_note)
	EventBus.note_closed.connect(_close_note)
	EventBus.subtitle_requested.connect(_on_subtitle)
	_show_prompt("")


func _build_stick() -> void:
	var s := StickScript.new()
	_root.add_child(s)


func _build_buttons() -> void:
	var interact := BtnScript.new()
	interact.label = "CHẠM"
	interact.accent_role = &"amber"
	interact.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	interact.offset_left = -260
	interact.offset_top = -260
	interact.offset_right = -110
	interact.offset_bottom = -110
	interact.pressed.connect(func():
		var p := get_tree().get_first_node_in_group(&"player")
		if p and p.has_node("Interaction"):
			p.get_node("Interaction").force_interact())
	_root.add_child(interact)

	var dodge := BtnScript.new()
	dodge.label = "NÉ"
	dodge.accent_role = &"text"
	dodge.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	dodge.offset_left = -420
	dodge.offset_top = -190
	dodge.offset_right = -288
	dodge.offset_bottom = -58
	dodge.pressed.connect(func():
		var p := get_tree().get_first_node_in_group(&"player")
		if p and p.has_method("dodge"):
			p.dodge())
	_root.add_child(dodge)


func _build_health() -> void:
	_hp_dots = HBoxContainer.new()
	_hp_dots.add_theme_constant_override("separation", 10)
	_hp_dots.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_hp_dots.offset_left = 48
	_hp_dots.offset_top = 40
	_root.add_child(_hp_dots)
	_on_hp(3, 3)


func _on_hp(cur: int, maximum: int) -> void:
	for c in _hp_dots.get_children():
		c.queue_free()
	for i in maximum:
		var d := ColorRect.new()
		d.custom_minimum_size = Vector2(26, 8)
		d.color = ArtDirector.color(&"amber" if i < cur else &"ui_outline")
		_hp_dots.add_child(d)


func _build_prompt() -> void:
	_prompt = Label.new()
	_prompt.add_theme_font_size_override("font_size", 30)
	_prompt.add_theme_color_override("font_color", ArtDirector.color(&"text"))
	_prompt.add_theme_color_override("font_outline_color", ArtDirector.color(&"shadow"))
	_prompt.add_theme_constant_override("outline_size", 8)
	_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.offset_left = -300
	_prompt.offset_right = 300
	_prompt.offset_top = -300
	_prompt.offset_bottom = -250
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(_prompt)


func _show_prompt(t: String) -> void:
	_prompt.text = t
	_prompt.visible = not t.is_empty()


func _build_note() -> void:
	_note = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = ArtDirector.color(&"ui_surface")
	sb.set_content_margin_all(36)
	_note.add_theme_stylebox_override("panel", sb)
	_note.set_anchors_preset(Control.PRESET_CENTER)
	_note.offset_left = -520
	_note.offset_right = 520
	_note.offset_top = -240
	_note.offset_bottom = 240
	_note.visible = false
	_note_text = RichTextLabel.new()
	_note_text.bbcode_enabled = true
	_note_text.fit_content = true
	_note_text.add_theme_font_size_override("normal_font_size", 32)
	_note_text.add_theme_color_override("default_color", ArtDirector.color(&"text"))
	_note.add_child(_note_text)
	_root.add_child(_note)


func _open_note(_id: StringName, body: String) -> void:
	_note_text.text = body
	_note.visible = true
	GameManager.enter_dialogue()


func _close_note() -> void:
	_note.visible = false
	GameManager.exit_dialogue()


func _build_subtitle() -> void:
	_subtitle = Label.new()
	_subtitle.add_theme_font_size_override("font_size", 26)
	_subtitle.add_theme_color_override("font_color", ArtDirector.color(&"text_muted"))
	_subtitle.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_subtitle.offset_top = -180
	_subtitle.offset_left = -600
	_subtitle.offset_right = 600
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.visible = false
	_root.add_child(_subtitle)


func _on_subtitle(t: String, dur: float) -> void:
	_subtitle.text = t
	_subtitle.visible = true
	await get_tree().create_timer(dur).timeout
	_subtitle.visible = false


func _unhandled_input(e: InputEvent) -> void:
	if _note.visible and e is InputEventScreenTouch and not e.pressed:
		EventBus.note_closed.emit()
