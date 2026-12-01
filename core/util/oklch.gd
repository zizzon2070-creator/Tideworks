class_name OKLCH
extends RefCounted
## Chuyển OKLCH -> sRGB, gamut mapping, và đo WCAG thật.
## L: 0..1 | C: 0..0.37 | H: độ 0..360

static func to_color(l: float, c: float, h: float) -> Color:
	var hr := deg_to_rad(h)
	var a := c * cos(hr)
	var b := c * sin(hr)
	var lin := _oklab_to_linear(l, a, b)

	# Gamut map: nếu tràn sRGB thì hạ chroma, GIỮ L và H.
	# Không clamp từng kênh (sẽ làm lệch hue và sai value).
	if not _in_gamut(lin):
		var lo := 0.0
		var hi := c
		for i in 12:
			var mid := (lo + hi) * 0.5
			var t := _oklab_to_linear(l, mid * cos(hr), mid * sin(hr))
			if _in_gamut(t):
				lo = mid
			else:
				hi = mid
		lin = _oklab_to_linear(l, lo * cos(hr), lo * sin(hr))

	lin = Vector3(clampf(lin.x, 0, 1), clampf(lin.y, 0, 1), clampf(lin.z, 0, 1))
	return Color(lin.x, lin.y, lin.z).linear_to_srgb()


static func _oklab_to_linear(l: float, a: float, b: float) -> Vector3:
	var l_ := l + 0.3963377774 * a + 0.2158037573 * b
	var m_ := l - 0.1055613458 * a - 0.0638541728 * b
	var s_ := l - 0.0894841775 * a - 1.2914855480 * b
	var lc := l_ * l_ * l_
	var mc := m_ * m_ * m_
	var sc := s_ * s_ * s_
	return Vector3(
		4.0767416621 * lc - 3.3077115913 * mc + 0.2309699292 * sc,
		-1.2684380046 * lc + 2.6097574011 * mc - 0.3413193965 * sc,
		-0.0041960863 * lc - 0.7034186147 * mc + 1.7076147010 * sc)


static func _in_gamut(v: Vector3) -> bool:
	return v.x >= -0.0005 and v.x <= 1.0005 and v.y >= -0.0005 and v.y <= 1.0005 and v.z >= -0.0005 and v.z <= 1.0005


## Luminance tương đối theo WCAG (từ màu sRGB của Godot).
static func luminance(c: Color) -> float:
	var l := c.srgb_to_linear()
	return 0.2126 * l.r + 0.7152 * l.g + 0.0722 * l.b


static func contrast(a: Color, b: Color) -> float:
	var la := luminance(a)
	var lb := luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## Grayscale ĐÚNG cảm nhận: dùng luminance, không dùng trung bình RGB.
static func to_gray(c: Color) -> Color:
	var y := luminance(c)
	var g := Color(y, y, y).linear_to_srgb()
	return Color(g.r, g.g, g.b)
