extends Control
## Vẽ bằng _draw(): 0 texture, 0 atlas, 1 draw call. Không dùng theme.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	set_process(false)


func _process(_d: float) -> void:
	queue_redraw()


func _notification(w: int) -> void:
	if w == NOTIFICATION_VISIBILITY_CHANGED:
		set_process(visible)


func _draw() -> void:
	if not InputRouter.stick_active:
		return
	var o := InputRouter.stick_origin
	var t := InputRouter.stick_tip
	var base: Color = ArtDirector.color(&"ui_outline")
	var knob: Color = ArtDirector.color(&"text")
	base.a = 0.28
	knob.a = 0.55
	draw_arc(o, InputRouter.STICK_RADIUS, 0, TAU, 40, base, 3.0, true)
	draw_circle(o, 8.0, Color(knob.r, knob.g, knob.b, 0.25))
	draw_circle(t, 34.0, knob)
