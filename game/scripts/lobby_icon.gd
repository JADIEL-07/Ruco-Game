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
		"megaphone":
			draw_colored_polygon(PackedVector2Array([P.call(0.12, 0.38), P.call(0.32, 0.38), P.call(0.78, 0.12), P.call(0.78, 0.82), P.call(0.32, 0.6), P.call(0.12, 0.6)]), color)
			draw_colored_polygon(PackedVector2Array([P.call(0.24, 0.6), P.call(0.36, 0.6), P.call(0.42, 0.88), P.call(0.3, 0.88)]), color)
			for k in 3:
				var a := deg_to_rad(-30.0 + k * 30.0)
				draw_line(P.call(0.86, 0.47) + Vector2.from_angle(a) * 0.04 * s, P.call(0.86, 0.47) + Vector2.from_angle(a) * 0.14 * s, color, 0.06 * s)
		"bug":
			draw_circle(P.call(0.5, 0.58), 0.26 * s, color)
			draw_circle(P.call(0.5, 0.28), 0.13 * s, color)
			for k in 3:
				var y := 0.45 + k * 0.14
				draw_line(P.call(0.24, y), P.call(0.06, y - 0.06 + k * 0.06), color, 0.06 * s)
				draw_line(P.call(0.76, y), P.call(0.94, y - 0.06 + k * 0.06), color, 0.06 * s)
			draw_line(P.call(0.5, 0.36), P.call(0.5, 0.84), Color(0.04, 0.05, 0.1), 0.05 * s)
		"gift":
			draw_rect(Rect2(P.call(0.12, 0.4), Vector2(0.76, 0.5) * s), color)
			draw_rect(Rect2(P.call(0.06, 0.28), Vector2(0.88, 0.16) * s), color)
			draw_rect(Rect2(P.call(0.45, 0.28), Vector2(0.1, 0.62) * s), Color(0.04, 0.05, 0.1))
			draw_arc(P.call(0.37, 0.22), 0.1 * s, 0.0, TAU, 16, color, 0.06 * s)
			draw_arc(P.call(0.63, 0.22), 0.1 * s, 0.0, TAU, 16, color, 0.06 * s)
		"download":
			draw_line(P.call(0.5, 0.08), P.call(0.5, 0.62), color, 0.13 * s)
			draw_colored_polygon(PackedVector2Array([P.call(0.24, 0.48), P.call(0.76, 0.48), P.call(0.5, 0.76)]), color)
			draw_polyline(PackedVector2Array([P.call(0.1, 0.66), P.call(0.1, 0.92), P.call(0.9, 0.92), P.call(0.9, 0.66)]), color, 0.11 * s)
		"person":
			draw_circle(P.call(0.5, 0.3), 0.2 * s, color)
			var body := PackedVector2Array()
			for k in 13:
				var a := PI + PI * k / 12.0
				body.append(P.call(0.5 + cos(a) * 0.36, 0.92 + sin(a) * 0.36))
			draw_colored_polygon(body, color)
		"close":
			draw_line(P.call(0.15, 0.15), P.call(0.85, 0.85), color, 0.1 * s)
			draw_line(P.call(0.85, 0.15), P.call(0.15, 0.85), color, 0.1 * s)
		"left":
			draw_polyline(PackedVector2Array([P.call(0.62, 0.15), P.call(0.28, 0.5), P.call(0.62, 0.85)]), color, 0.14 * s)
		"right":
			draw_polyline(PackedVector2Array([P.call(0.38, 0.15), P.call(0.72, 0.5), P.call(0.38, 0.85)]), color, 0.14 * s)
