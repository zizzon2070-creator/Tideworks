extends Node
## NGUỒN MÀU DUY NHẤT CỦA PROJECT.
## Không file .gd/.tscn nào được phép viết Color(...) hardcode cho art.
## Muốn màu mới -> thêm role vào ROLES, không tự chế hex tại chỗ.

## Vector3(L, C, H) theo OKLCH.
const ROLES := {
	# --- value structure: nền & nghỉ thị giác (low chroma) ---
	&"sky":         Vector3(0.80, 0.030, 235),
	&"horizon":     Vector3(0.70, 0.035, 225),
	&"far":         Vector3(0.62, 0.028, 225),
	&"shadow":      Vector3(0.11, 0.020, 245),
	# --- content layer (medium chroma) ---
	&"stone":       Vector3(0.52, 0.020, 222),
	&"stone_dark":  Vector3(0.33, 0.018, 228),
	&"stone_wet":   Vector3(0.40, 0.026, 218),
	&"moss":        Vector3(0.46, 0.052, 152),
	&"wood":        Vector3(0.41, 0.042, 68),
	&"brass":       Vector3(0.62, 0.085, 88),
	&"water_deep":  Vector3(0.26, 0.042, 232),
	&"water_shal":  Vector3(0.54, 0.058, 205),
	# --- focal (high chroma, có chọn lọc) ---
	&"amber":       Vector3(0.79, 0.145, 72),   # ánh sáng người / đường đi
	&"beacon":      Vector3(0.70, 0.105, 190),  # tương tác phụ
	# --- semantic ---
	&"danger":      Vector3(0.57, 0.165, 27),
	&"success":     Vector3(0.66, 0.125, 150),
	&"warning":     Vector3(0.70, 0.140, 60),
	# --- UI ---
	&"ui_surface":  Vector3(0.20, 0.018, 228),
	&"ui_outline":  Vector3(0.34, 0.020, 228),
	&"text":        Vector3(0.95, 0.008, 225),
	&"text_muted":  Vector3(0.74, 0.014, 225),
	&"player":      Vector3(0.30, 0.030, 250),
}

## Ngân sách chroma: focal tối đa 8% diện tích màn hình. Kiểm bằng debug panel.
const MATERIAL_KEYS := [&"stone", &"stone_dark", &"stone_wet", &"moss", &"wood", &"brass", &"player"]

var _colors: Dictionary = {}
var _materials: Dictionary = {}
var _water: ShaderMaterial
var environment: Environment
var sun: DirectionalLight3D
var _mood_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for k in ROLES:
		var v: Vector3 = ROLES[k]
		_colors[k] = OKLCH.to_color(v.x, v.y, v.z)
	_build_materials()
	_build_environment()
	_validate_contrast()
	EventBus.mood_requested.connect(_on_mood)


func color(role: StringName) -> Color:
	if _colors.has(role):
		return _colors[role]
	push_error("[Art] Role không tồn tại: %s" % role)
	return Color.MAGENTA  # cố tình chói để lộ lỗi, không im lặng trả màu đại


func mat(key: StringName) -> Material:
	if _materials.has(key):
		return _materials[key]
	push_error("[Art] Material không tồn tại: %s" % key)
	return _materials[&"stone"]


func water_mat() -> ShaderMaterial:
	return _water


# ============================================================
# MATERIAL LIBRARY — 1 instance / 1 loại, dùng chung mọi level
# ============================================================

func _build_materials() -> void:
	var surf: Shader = load("res://art/shaders/stylized_surface.gdshader")
	for key in MATERIAL_KEYS:
		var m := ShaderMaterial.new()
		m.shader = surf
		m.set_shader_parameter("albedo_tint", color(key))
		m.set_shader_parameter("bounce_tint", color(&"water_shal"))
		m.set_shader_parameter("bounce_strength", 0.10)
		m.set_shader_parameter("rim_color", color(&"horizon"))
		# Rim chỉ đủ để tách silhouette trên màn nhỏ. Không phải glow trang trí.
		var is_focal: bool = key == &"player"
		m.set_shader_parameter("rim_strength", 0.16 if is_focal else 0.05)
		m.set_shader_parameter("rim_power", 3.5)
		m.set_shader_parameter("roughness_val", 0.85 if key != &"brass" else 0.35)
		m.set_shader_parameter("metallic_val", 0.85 if key == &"brass" else 0.0)
		_materials[key] = m

	_water = ShaderMaterial.new()
	_water.shader = load("res://art/shaders/water.gdshader")
	_water.set_shader_parameter("deep_color", color(&"water_deep"))
	_water.set_shader_parameter("shallow_color", color(&"water_shal"))
	_water.set_shader_parameter("sky_color", color(&"sky"))
	_water.set_shader_parameter("shore_level", 0.0)


# ============================================================
# ENVIRONMENT — chỉ dùng thứ Mobile renderer hỗ trợ
# ============================================================

func _build_environment() -> void:
	environment = Environment.new()
	var e := environment

	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = color(&"sky")
	sky_mat.sky_horizon_color = color(&"horizon")
	sky_mat.ground_bottom_color = color(&"shadow")
	sky_mat.ground_horizon_color = color(&"horizon")
	sky_mat.sun_angle_max = 12.0
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_64  # đủ cho ambient, rẻ trên mobile

	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_sky_contribution = 1.0
	e.ambient_light_energy = 0.75

	e.tonemap_mode = Environment.TONE_MAPPER_AGX  # nén highlight, giữ hue -> cinematic
	e.tonemap_exposure = 1.0
	e.tonemap_white = 6.0

	# Depth fog, KHÔNG volumetric (Mobile không hỗ trợ volumetric).
	e.fog_enabled = true
	e.fog_light_color = color(&"far")
	e.fog_light_energy = 1.0
	e.fog_sun_tint = color(&"amber")
	e.fog_density = 0.014
	e.fog_aerial_perspective = 0.35
	e.fog_height = -2.0
	e.fog_height_density = 0.06

	e.glow_enabled = true
	e.glow_intensity = 0.35
	e.glow_bloom = 0.0
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	e.glow_hdr_threshold = 1.15

	e.adjustment_enabled = true
	e.adjustment_contrast = 1.03
	e.adjustment_saturation = 0.96

	# TẮT hẳn những thứ Forward+ only, tránh editor đẹp nhưng build xấu.
	e.ssao_enabled = false
	e.ssil_enabled = false
	e.sdfgi_enabled = false
	e.volumetric_fog_enabled = false
	e.glow_levels = [true, true, true, false, false, false, false]


# ============================================================
# MOOD — ánh sáng kể chuyện, đổi theo vùng
# ============================================================

func _on_mood(mood: Dictionary, blend: float) -> void:
	if environment == null:
		return
	if _mood_tween and _mood_tween.is_valid():
		_mood_tween.kill()
	_mood_tween = create_tween().set_parallel(true)
	var e := environment
	if mood.has("fog_color"):
		_mood_tween.tween_property(e, "fog_light_color", color(mood["fog_color"]), blend)
	if mood.has("fog_density"):
		_mood_tween.tween_property(e, "fog_density", float(mood["fog_density"]), blend)
	if mood.has("ambient"):
		_mood_tween.tween_property(e, "ambient_light_energy", float(mood["ambient"]), blend)
	if mood.has("exposure"):
		_mood_tween.tween_property(e, "tonemap_exposure", float(mood["exposure"]), blend)
	if mood.has("sun_energy") and is_instance_valid(sun):
		_mood_tween.tween_property(sun, "light_energy", float(mood["sun_energy"]), blend)
	if mood.has("sun_color") and is_instance_valid(sun):
		_mood_tween.tween_property(sun, "light_color", color(mood["sun_color"]), blend)


## Validation chạy lúc khởi động — số thật, không cảm tính.
func _validate_contrast() -> void:
	var pairs := [
		[&"text", &"ui_surface", 4.5],
		[&"text_muted", &"ui_surface", 4.5],
		[&"amber", &"ui_surface", 3.0],
		[&"danger", &"ui_surface", 3.0],
	]
	for p in pairs:
		var r := OKLCH.contrast(color(p[0]), color(p[1]))
		if r < p[2]:
			push_error("[Art][WCAG FAIL] %s trên %s = %.2f (cần %.1f)" % [p[0], p[1], r, p[2]])
		else:
			print("[Art][WCAG OK] %s/%s = %.2f" % [p[0], p[1], r])


## Dùng cho debug F9. Saturation=0 là grayscale đúng của cả scene 3D, giá 0 đồng.
func set_grayscale(on: bool) -> void:
	environment.adjustment_saturation = 0.0 if on else 0.96
