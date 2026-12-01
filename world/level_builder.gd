extends Node3D
## Visual: MultiMesh theo material -> 1 draw call / loại.
## Physics: 1 StaticBody3D + N CollisionShape3D, shape cache theo size.
##
## Đánh đổi: MultiMesh không bake LightmapGI được. Project này dùng real-time
## + ambient sky nên chấp nhận. Nếu sau này bake -> đổi sang MeshInstance3D thường.

var _shapes: Dictionary = {}
var _body: StaticBody3D
var _rng := RandomNumberGenerator.new()


func build(data: Dictionary) -> void:
	_rng.seed = LevelData.SEED
	_body = StaticBody3D.new()
	_body.name = "WorldCollision"
	_body.collision_layer = 1
	_body.collision_mask = 0
	add_child(_body)

	var groups: Dictionary = {}
	for blk in data.blocks:
		var m: StringName = blk.m
		if not groups.has(m):
			groups[m] = []
		groups[m].append(blk)
		_add_collision(blk.p, blk.s)

	for m in groups:
		_make_multimesh(m, groups[m])

	for w in data.get("water", []):
		_make_water(w)
	for l in data.get("lights", []):
		_make_light(l)
	for i in data.get("interactables", []):
		_make_interactable(i)
	for r in data.get("regions", []):
		_make_region(r)


func _make_multimesh(key: StringName, blocks: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _unit_box()
	mm.instance_count = blocks.size()
	for i in blocks.size():
		var b: Dictionary = blocks[i]
		var t := Transform3D(Basis().scaled(b.s), b.p)
		mm.set_instance_transform(i, t)
		# Jitter value ±4%: phá sự phẳng phiu mà KHÔNG thêm material mới.
		var v := _rng.randf_range(0.96, 1.04)
		mm.set_instance_color(i, Color(v, v, v, 1.0))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "MM_%s" % key
	mmi.multimesh = mm
	mmi.material_override = ArtDirector.mat(key)
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mmi)


func _unit_box() -> BoxMesh:
	var m := BoxMesh.new()
	m.size = Vector3.ONE
	return m


func _add_collision(p: Vector3, s: Vector3) -> void:
	var k := "%.3f_%.3f_%.3f" % [s.x, s.y, s.z]
	if not _shapes.has(k):
		var sh := BoxShape3D.new()
		sh.size = s
		_shapes[k] = _shapes.get(k, sh)
	var cs := CollisionShape3D.new()
	cs.shape = _shapes[k]
	cs.transform = Transform3D(Basis.IDENTITY, p)
	_body.add_child(cs)


func _make_water(w: Dictionary) -> void:
	var pm := PlaneMesh.new()
	pm.size = w.size
	pm.subdivide_width = 24
	pm.subdivide_depth = 24
	var mi := MeshInstance3D.new()
	mi.name = "Water"
	mi.mesh = pm
	mi.material_override = ArtDirector.water_mat()
	mi.transform = Transform3D(Basis.IDENTITY, w.p)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _make_light(l: Dictionary) -> void:
	var o := OmniLight3D.new()
	o.light_color = ArtDirector.color(l.c)
	o.light_energy = l.e
	o.omni_range = l.r
	o.shadow_enabled = false          # bóng đèn phụ không đổ bóng: tiết kiệm cực lớn
	o.distance_fade_enabled = true
	o.distance_fade_begin = 25.0
	o.distance_fade_length = 8.0
	o.transform = Transform3D(Basis.IDENTITY, l.p)
	add_child(o)


func _make_interactable(d: Dictionary) -> void:
	var root := Node3D.new()
	root.name = String(d.key)
	root.transform = Transform3D(Basis.IDENTITY, d.p)
	add_child(root)

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.5, 0.9, 0.5) if d.type != "note" else Vector3(0.4, 0.05, 0.3)
	mi.mesh = bm
	mi.position.y = 0.45
	# Interactable được cấp material RIÊNG (số lượng ít) để highlight không dây sang vật khác.
	var src := ArtDirector.mat(&"brass" if d.type == "lever" else &"wood")
	mi.material_override = src.duplicate()
	root.add_child(mi)

	var area: Area3D
	match d.type:
		"door":
			area = preload("res://interaction/door.gd").new()
			var hinge := Node3D.new()
			hinge.name = "Hinge"
			root.add_child(hinge)
			var leaf := MeshInstance3D.new()
			var lb := BoxMesh.new()
			lb.size = Vector3(2.4, 3.0, 0.25)
			leaf.mesh = lb
			leaf.position = Vector3(1.2, 1.5, 0)
			leaf.material_override = ArtDirector.mat(&"wood")
			hinge.add_child(leaf)
			var sb := StaticBody3D.new()
			sb.collision_layer = 1
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = lb.size
			cs.shape = sh
			cs.position = leaf.position
			hinge.add_child(cs)
			sb.name = "Body"
			hinge.add_child(sb)
			area.hinge_path = area.get_path_to(hinge)
			area.body_path = area.get_path_to(sb)
			area.requires_flag = d.get("requires", &"")
			area.visual_path = area.get_path_to(leaf)
		_:
			area = Interactable.new()
			area.visual_path = area.get_path_to(mi)
			area.verb = {"pickup": &"pickup", "note": &"read", "lever": &"toggle"}.get(d.type, &"open")

	area.name = "Area"
	area.save_key = d.key
	area.prompt = d.get("prompt", "")
	area.flag = d.get("flag", &"")
	var cs2 := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.9
	cs2.shape = sph
	cs2.position.y = 0.5
	area.add_child(cs2)
	root.add_child(area)

	if d.type == "note":
		area.note_body = d.get("body", "")


func _make_region(r: Dictionary) -> void:
	var a := preload("res://interaction/region_trigger.gd").new()
	a.region_id = r.id
	a.mood = r.get("mood", {})
	a.ambience = r.get("ambience", &"")
	a.checkpoint = r.get("checkpoint", false)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = r.s
	cs.shape = sh
	a.add_child(cs)
	a.transform = Transform3D(Basis.IDENTITY, r.p)
	a.name = "Region_%s" % r.id
	add_child(a)
