class_name LobbyIcon
extends Control
## Iconos vectoriales del lobby (se dibujan por codigo, nitidos a cualquier tamano).

var kind := "crown"
var color := Color("FFC400")


func _init(k: String = "crown", c: Color = Color("FFC400"), sz: float = 40.0) -> void:
	kind = k
	color = c
	custom_minimum_size = Vector2(sz, sz)
	size = Vector2(sz, sz)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var s := minf(size.x, size.y)
	var o := (size - Vector2(s, s)) / 2.0
	var P := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	match kind:
		"crown":
			var pts := PackedVector2Array([P.call(0.08, 0.78), P.call(0.04, 0.28), P.call(0.28, 0.5), P.call(0.5, 0.14), P.call(0.72, 0.5), P.call(0.96, 0.28), P.call(0.92, 0.78)])
			draw_colored_polygon(pts, color)
			draw_rect(Rect2(P.call(0.08, 0.8), Vector2(0.84, 0.1) * s), color.darkened(0.2))
		"glasses":
			draw_arc(P.call(0.28, 0.55), 0.2 * s, 0.0, TAU, 24, color, maxf(2.0, 0.06 * s))
			draw_arc(P.call(0.72, 0.55), 0.2 * s, 0.0, TAU, 24, color, maxf(2.0, 0.06 * s))
			draw_line(P.call(0.47, 0.5), P.call(0.53, 0.5), color, maxf(2.0, 0.06 * s))
			draw_line(P.call(0.08, 0.5), P.call(0.02, 0.38), color, maxf(2.0, 0.06 * s))
			draw_line(P.call(0.92, 0.5), P.call(0.98, 0.38), color, maxf(2.0, 0.06 * s))
		"cap":
			var dome := PackedVector2Array()
			for k in 13:
				var a := PI + PI * k / 12.0
				dome.append(P.call(0.46 + cos(a) * 0.36, 0.62 + sin(a) * 0.42))
			draw_colored_polygon(dome, color)
			draw_rect(Rect2(P.call(0.1, 0.62), Vector2(0.84, 0.1) * s), color.darkened(0.25))
		"gamepad":
			draw_rect(Rect2(P.call(0.08, 0.3), Vector2(0.84, 0.46) * s), color)
			draw_circle(P.call(0.2, 0.5), 0.2 * s, color)
			draw_circle(P.call(0.8, 0.5), 0.2 * s, color)
			var dark := Color(0.03, 0.08, 0.3)
			draw_rect(Rect2(P.call(0.24, 0.42), Vector2(0.2, 0.07) * s), dark)
			draw_rect(Rect2(P.call(0.305, 0.35), Vector2(0.07, 0.21) * s), dark)
			draw_circle(P.call(0.68, 0.4), 0.05 * s, dark)
			draw_circle(P.call(0.78, 0.5), 0.05 * s, dark)
		"shirt":
			var pts := PackedVector2Array([P.call(0.3, 0.12), P.call(0.42, 0.18), P.call(0.58, 0.18), P.call(0.7, 0.12), P.call(0.95, 0.3), P.call(0.82, 0.5), P.call(0.72, 0.42), P.call(0.72, 0.9), P.call(0.28, 0.9), P.call(0.28, 0.42), P.call(0.18, 0.5), P.call(0.05, 0.3)])
			draw_colored_polygon(pts, color)
		"gear":
			var c: Vector2 = P.call(0.5, 0.5)
			for k in 8:
				var a := TAU * k / 8.0
				draw_line(c + Vector2.from_angle(a) * 0.3 * s, c + Vector2.from_angle(a) * 0.46 * s, color, 0.16 * s)
			draw_arc(c, 0.28 * s, 0.0, TAU, 28, color, 0.13 * s)
			draw_circle(c, 0.08 * s, color)
		"exit":
			draw_rect(Rect2(P.call(0.1, 0.12), Vector2(0.4, 0.76) * s), color, false, maxf(2.0, 0.07 * s))
			draw_line(P.call(0.38, 0.5), P.call(0.9, 0.5), color, 0.08 * s)
			draw_colored_polygon(PackedVector2Array([P.call(0.78, 0.34), P.call(0.96, 0.5), P.call(0.78, 0.66)]), color)
		"lock":
			draw_rect(Rect2(P.call(0.22, 0.45), Vector2(0.56, 0.4) * s), color)
			draw_arc(P.call(0.5, 0.45), 0.2 * s, PI, TAU, 16, color, 0.09 * s)
		"left":
			draw_polyline(PackedVector2Array([P.call(0.62, 0.15), P.call(0.28, 0.5), P.call(0.62, 0.85)]), color, 0.14 * s)
		"right":
			draw_polyline(PackedVector2Array([P.call(0.38, 0.15), P.call(0.72, 0.5), P.call(0.38, 0.85)]), color, 0.14 * s)
