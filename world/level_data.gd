class_name LevelData
extends RefCounted
## Layout parametric + seeded. Sửa số ở đây là đổi map, không kéo node bằng tay.
## Block: {p: Vector3 tâm, s: Vector3 kích thước, m: StringName material}

const SEED := 20261201

static func build() -> Dictionary:
	var b: Array = []
	var lights: Array = []
	var inter: Array = []
	var regions: Array = []

	# --- R0: bến đổ, spawn ---
	b += _slab(Vector3(0, -0.25, 15), Vector3(14, 0.5, 8), &"stone_wet")
	b += _wall_run(Vector3(-7, 0, 11), Vector3(-7, 0, 19), 2.6, &"stone")

	# --- R1: sân trong ---
	b += _slab(Vector3(0, -0.25, 2), Vector3(22, 0.5, 20), &"stone")
	b += _wall_run(Vector3(-11, 0, -8), Vector3(-11, 0, 12), 4.5, &"stone")
	b += _wall_run(Vector3(11, 0, -8), Vector3(11, 0, 12), 4.5, &"stone")
	b += _wall_run(Vector3(-11, 0, -8), Vector3(11, 0, -8), 4.5, &"stone")
	b += _slab(Vector3(-4, 1.4, -3), Vector3(5, 0.4, 5), &"moss")   # bục cao, đường phụ
	b += _stairs(Vector3(-4, 0, 1.5), Vector3(3, 0, 1), 5, 0.30, 0.55, &"stone_dark")

	# --- R2: nhà bơm (trong nhà, tối, ấm) ---
	b += _slab(Vector3(-17, -0.25, -2), Vector3(12, 0.5, 14), &"stone_dark")
	b += _wall_run(Vector3(-23, 0, -9), Vector3(-23, 0, 5), 5.5, &"stone")
	b += _wall_run(Vector3(-23, 0, -9), Vector3(-11, 0, -9), 5.5, &"stone")
	b += _slab(Vector3(-17, 5.4, -2), Vector3(12, 0.4, 14), &"wood")  # trần
	lights.append({"p": Vector3(-17, 4.2, -2), "c": &"amber", "e": 3.2, "r": 9.0})
	lights.append({"p": Vector3(-20, 2.0, 3), "c": &"amber", "e": 1.6, "r": 5.0})

	# --- R3: tháp đèn, verticality ---
	for i in 4:
		var y := float(i) * 4.0
		b += _slab(Vector3(14, y - 0.2, -12), Vector3(7, 0.4, 7), &"stone")
		b += _wall_run(Vector3(17.5, y, -15.5), Vector3(17.5, y, -8.5), 4.0, &"stone_dark")
		b += _stairs(Vector3(11.6, y, -14.5), Vector3(1, 0, 1), 8, 0.5, 0.42, &"stone_dark")
	lights.append({"p": Vector3(14, 13.4, -12), "c": &"amber", "e": 8.0, "r": 22.0})
	lights.append({"p": Vector3(14, 5.4, -12), "c": &"beacon", "e": 1.2, "r": 6.0})

	# --- R4: hầm ngập (secret, mở bằng lever) ---
	b += _slab(Vector3(0, -4.25, -18), Vector3(16, 0.5, 10), &"stone_wet")
	b += _wall_run(Vector3(-8, -4, -23), Vector3(8, -4, -23), 4.0, &"stone_dark")
	lights.append({"p": Vector3(0, -2.0, -18), "c": &"beacon", "e": 2.0, "r": 10.0})

	# --- nước ---
	var water := [
		{"p": Vector3(0, -0.55, 24), "size": Vector2(60, 30)},
		{"p": Vector3(0, -1.2, -18), "size": Vector2(16, 10)},
	]

	# --- interactable ---
	inter.append({"type": "lever", "p": Vector3(-20, 1.0, -6), "key": &"lever_pump",
		"flag": &"crypt_drained", "prompt": "Kéo cần"})
	inter.append({"type": "door", "p": Vector3(0, 0, -8), "key": &"gate_crypt",
		"requires": &"crypt_drained", "prompt": "Cổng hầm"})
	inter.append({"type": "pickup", "p": Vector3(-4, 1.9, -3), "key": &"lens_shard",
		"prompt": "Nhặt mảnh thấu kính"})
	inter.append({"type": "note", "p": Vector3(14, 1.0, -12), "key": &"note_keeper",
		"prompt": "Đọc nhật ký", "body": "Thuỷ triều lên nhanh hơn dự tính.\nĐèn vẫn cháy. Chưa ai tới."})

	# --- region / mood ---
	regions.append({"id": &"dock", "p": Vector3(0, 1, 15), "s": Vector3(16, 6, 10),
		"mood": {"fog_color": &"far", "fog_density": 0.020, "ambient": 0.85, "exposure": 1.0},
		"ambience": &"shore", "checkpoint": true})
	regions.append({"id": &"yard", "p": Vector3(0, 1, 2), "s": Vector3(24, 6, 22),
		"mood": {"fog_color": &"far", "fog_density": 0.012, "ambient": 0.75, "exposure": 1.0},
		"ambience": &"yard", "checkpoint": true})
	regions.append({"id": &"pump", "p": Vector3(-17, 2, -2), "s": Vector3(12, 6, 14),
		"mood": {"fog_color": &"shadow", "fog_density": 0.045, "ambient": 0.28, "exposure": 1.15,
			"sun_energy": 0.25}, "ambience": &"interior"})
	regions.append({"id": &"tower", "p": Vector3(14, 8, -12), "s": Vector3(9, 20, 9),
		"mood": {"fog_color": &"horizon", "fog_density": 0.006, "ambient": 1.0, "exposure": 0.95,
			"sun_energy": 1.6}, "ambience": &"wind"})
	regions.append({"id": &"crypt", "p": Vector3(0, -3, -18), "s": Vector3(16, 5, 10),
		"mood": {"fog_color": &"water_deep", "fog_density": 0.060, "ambient": 0.20, "exposure": 1.25,
			"sun_energy": 0.05}, "ambience": &"drip"})

	return {"blocks": b, "lights": lights, "interactables": inter,
		"regions": regions, "water": water, "spawn": Vector3(0, 1.0, 16)}


static func _slab(p: Vector3, s: Vector3, m: StringName) -> Array:
	return [{"p": p, "s": s, "m": m}]


static func _wall_run(a: Vector3, b: Vector3, h: float, m: StringName) -> Array:
	var d := b - a
	var len := d.length()
	var mid := (a + b) * 0.5 + Vector3(0, h * 0.5, 0)
	var thick := 0.5
	var s := Vector3(maxf(absf(d.x), thick), h, maxf(absf(d.z), thick))
	return [{"p": mid, "s": s, "m": m}]


static func _stairs(from: Vector3, dir: Vector3, steps: int, rise: float, run: float, m: StringName) -> Array:
	var out: Array = []
	for i in steps:
		out.append({"p": from + Vector3(dir.x * run * i, rise * (i + 0.5), dir.z * run * i),
			"s": Vector3(2.6, rise, run), "m": m})
	return out
