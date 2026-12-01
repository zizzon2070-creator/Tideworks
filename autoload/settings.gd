extends Node

enum Tier { LOW, MEDIUM, HIGH }

const CONFIG_PATH := "user://settings.cfg"
const PerfMonitorScript := preload("res://core/util/perf_monitor.gd")
const TIER_MAX := {Tier.LOW: 0.75, Tier.MEDIUM: 0.90, Tier.HIGH: 1.00}
const TIER_MIN := {Tier.LOW: 0.55, Tier.MEDIUM: 0.65, Tier.HIGH: 0.75}

var tier: Tier = Tier.MEDIUM
var auto_quality := true
var look_sensitivity := 1.0
var invert_y := false
var target_fps := 60
var current_scale := 1.0
var _vp: Viewport


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_vp = get_viewport()
	tier = _detect_tier()
	_load_config()
	apply()
	var p := PerfMonitorScript.new()
	p.name = "PerfMonitor"
	add_child(p)


func _detect_tier() -> Tier:
	var gpu := RenderingServer.get_video_adapter_name().to_lower()
	var cores := OS.get_processor_count()
	for t in ["adreno (tm) 5", "adreno (tm) 61", "mali-t", "mali-g5", "powervr", "intel(r) hd"]:
		if t in gpu:
			return Tier.LOW
	for t in ["adreno (tm) 7", "adreno (tm) 8", "immortalis", "mali-g7", "apple m", "rtx", "radeon rx"]:
		if t in gpu:
			return Tier.HIGH
	if cores <= 4:
		return Tier.LOW
	if cores >= 8:
		return Tier.HIGH
	return Tier.MEDIUM


func apply() -> void:
	set_resolution_scale(TIER_MAX[tier])
	match tier:
		Tier.LOW:
			_vp.msaa_3d = Viewport.MSAA_DISABLED
			_vp.positional_shadow_atlas_size = 1024
			RenderingServer.directional_shadow_atlas_set_size(1024, true)
		Tier.MEDIUM:
			_vp.msaa_3d = Viewport.MSAA_2X
			_vp.positional_shadow_atlas_size = 2048
			RenderingServer.directional_shadow_atlas_set_size(2048, true)
		Tier.HIGH:
			_vp.msaa_3d = Viewport.MSAA_4X
			_vp.positional_shadow_atlas_size = 4096
			RenderingServer.directional_shadow_atlas_set_size(4096, true)
	_vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	Engine.max_fps = target_fps


func set_resolution_scale(s: float) -> void:
	s = clampf(s, TIER_MIN[tier], TIER_MAX[tier])
	if is_equal_approx(s, current_scale):
		return
	current_scale = s
	_vp.scaling_3d_scale = s


func set_tier(t: Tier) -> void:
	tier = t
	apply()
	save_config()


func save_config() -> void:
	var c := ConfigFile.new()
	c.set_value("video", "tier", tier)
	c.set_value("video", "auto_quality", auto_quality)
	c.set_value("video", "target_fps", target_fps)
	c.set_value("input", "look_sensitivity", look_sensitivity)
	c.set_value("input", "invert_y", invert_y)
	c.save(CONFIG_PATH)


func _load_config() -> void:
	var c := ConfigFile.new()
	if c.load(CONFIG_PATH) != OK:
		return
	tier = c.get_value("video", "tier", tier) as Tier
	auto_quality = c.get_value("video", "auto_quality", true)
	target_fps = c.get_value("video", "target_fps", 60)
	look_sensitivity = c.get_value("input", "look_sensitivity", 1.0)
	invert_y = c.get_value("input", "invert_y", false)
