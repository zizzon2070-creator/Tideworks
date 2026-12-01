extends Control
## Nút cảm ứng vẽ tay. Vùng chạm >= 96px @1080p (~48dp).

signal pressed

@export var label: String = ""
@export var accent_role: StringName = &"text"
var _down := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(132, 132)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and get_rect().has_point(e.position):
			_down = true
			queue_redraw()
		elif not e.pressed and _down:
			_down = false
			queue_redraw()
			pressed.emit()
			accept_event()


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.45
	var col: Color = ArtDirector.color(accent_role)
	var bg: Color = ArtDirector.color(&"ui_surface")
	bg.a = 0.42 if not _down else 0.70
	draw_circle(c, r, bg)
	draw_arc(c, r, 0, TAU, 36, Color(col.r, col.g, col.b, 0.65), 2.5, true)
	var f := ThemeDB.fallback_font
	var fs := 26
	var tw := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(c.x - tw * 0.5, c.y + fs * 0.35), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
