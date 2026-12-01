extends CanvasLayer
## F9 = grayscale (value structure check). F10 = palette panel + WCAG numbers.
## Chỉ tồn tại trong debug build.

var _panel: Control
var _on := false
var _gray := false


func _ready() -> void:
	layer = 200
	_panel = Control.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.visible = false
	add_child(_panel)
	_build()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F9:
			_gray = not _gray
			ArtDirector.set_grayscale(_gray)
		elif e.keycode == KEY_F10:
			_on = not _on
			_panel.visible = _on


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.82)
	bg.size = Vector2(760, 1080)
	_panel.add_child(bg)
	var y := 24.0
	var f := ThemeDB.fallback_font
	for role in ArtDirector.ROLES:
		var c: Color = ArtDirector.color(role)
		var v: Vector3 = ArtDirector.ROLES[role]
		var sw := ColorRect.new()
		sw.color = c
		sw.position = Vector2(24, y)
		sw.size = Vector2(56, 26)
		_panel.add_child(sw)
		var gr := ColorRect.new()
		gr.color = OKLCH.to_gray(c)
		gr.position = Vector2(88, y)
		gr.size = Vector2(56, 26)
		_panel.add_child(gr)
		var l := Label.new()
		l.text = "%-12s L%.2f C%.3f H%3d   Y=%.3f" % [role, v.x, v.y, int(v.z), OKLCH.luminance(c)]
		l.add_theme_font_size_override("font_size", 18)
		l.position = Vector2(160, y + 2)
		_panel.add_child(l)
		y += 30.0
	var info := Label.new()
	info.position = Vector2(24, y + 16)
	info.add_theme_font_size_override("font_size", 18)
	info.text = "F9 grayscale | F10 panel\ntext/surface = %.2f:1\nGPU %.1fms  scale %.2f" % [
		OKLCH.contrast(ArtDirector.color(&"text"), ArtDirector.color(&"ui_surface")),
		Settings.get_node("PerfMonitor").avg_gpu_ms, Settings.current_scale]
	_panel.add_child(info)
