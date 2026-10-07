class_name Ball
extends Node2D
## Balon con fisica propia (circulo) y colisiones con suelo, paredes, larguero y red.

signal bounced(strength: float, kind: String)

const R := 26.0
const G := 1500.0
const MAX_SPEED := 1700.0

var vel := Vector2.ZERO
var spin := 0.0
var angle := 0.0
var frozen := false
var squash := 0.0
var squash_angle := 0.0
var _trail: Array[Vector2] = []


func integrate(dt: float) -> void:
	if frozen:
		return
	vel.y += G * dt
	vel = vel.limit_length(MAX_SPEED)
	position += vel * dt
	angle += spin * dt
	spin = lerpf(spin, clampf(vel.x / R, -30.0, 30.0), minf(1.0, 3.0 * dt))


func collide_static(dt: float) -> void:
	if frozen:
		return
	# Suelo
	if position.y + R > Game.GROUND_Y:
		position.y = Game.GROUND_Y - R
		if vel.y > 0.0:
			if vel.y > 200.0:
				bounced.emit(vel.y, "ground")
				_squash(PI / 2.0, clampf(vel.y / 3000.0, 0.05, 0.28))
				vel.y = -vel.y * 0.74
			else:
				vel.y = 0.0
		vel.x = move_toward(vel.x, 0.0, 70.0 * dt)
	# Techo
	if position.y - R < 0.0:
		position.y = R
		vel.y = absf(vel.y) * 0.6
	# Paredes del fondo
	if position.x - R < 0.0:
		position.x = R
		vel.x = absf(vel.x) * 0.7
		bounced.emit(absf(vel.x), "wall")
	elif position.x + R > Game.W:
		position.x = Game.W - R
		vel.x = -absf(vel.x) * 0.7
		bounced.emit(absf(vel.x), "wall")
	# Largueros
	_circle_rect(Rect2(0.0, Game.GOAL_TOP - Game.BAR_H, Game.GOAL_W, Game.BAR_H), 1.0)
	_circle_rect(Rect2(Game.W - Game.GOAL_W, Game.GOAL_TOP - Game.BAR_H, Game.GOAL_W, Game.BAR_H), -1.0)
	# Red central
	var side := signf(position.x - Game.NET_X)
	if side == 0.0:
		side = 1.0 if randf() < 0.5 else -1.0
	_circle_rect(Rect2(Game.NET_X - Game.NET_HALF_W - 3.0, Game.NET_TOP - 8.0, Game.NET_HALF_W * 2.0 + 6.0, Game.GROUND_Y - Game.NET_TOP + 8.0), side)


func _circle_rect(rect: Rect2, push: float) -> void:
	var cp := Vector2(clampf(position.x, rect.position.x, rect.end.x), clampf(position.y, rect.position.y, rect.end.y))
	var d := position - cp
	var dist := d.length()
	if dist >= R:
		return
	var n := Vector2.UP if dist < 0.001 else d / dist
	position = cp + n * R
	var vn := vel.dot(n)
	if vn < 0.0:
		vel -= 1.55 * vn * n
		bounced.emit(absf(vn), "post")
		_squash(n.angle(), clampf(absf(vn) / 3500.0, 0.03, 0.2))
	# Evita que el balon se quede quieto encima del larguero o de la red
	if n.y < -0.75 and absf(vel.x) < 90.0:
		vel.x += push * 160.0


func _squash(a: float, amount: float) -> void:
	squash_angle = a
	squash = maxf(squash, amount)


func _process(dt: float) -> void:
	squash = move_toward(squash, 0.0, dt * 1.4)
	if vel.length() > 700.0 and not frozen:
		_trail.append(global_position)
		if _trail.size() > 10:
			_trail.pop_front()
	elif _trail.size() > 0:
		_trail.pop_front()
	queue_redraw()


func reset(pos: Vector2) -> void:
	position = pos
	vel = Vector2.ZERO
	spin = 0.0
	_trail.clear()


func _draw() -> void:
	# Sombra en el suelo
	var h := clampf((Game.GROUND_Y - position.y) / 500.0, 0.0, 1.0)
	draw_set_transform(Vector2(0, Game.GROUND_Y - position.y + 6.0), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, R * (1.3 - h * 0.6), Color(0, 0, 0, 0.32 - h * 0.15))
	# Estela de fuego
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for i in _trail.size():
		var k := float(i + 1) / float(_trail.size())
		draw_circle(_trail[i] - global_position, R * k * 0.95, Color(1.0, 0.45 + 0.4 * k, 0.05, 0.35 * k))
	# Cuerpo con squash & stretch
	draw_set_transform(Vector2.ZERO, squash_angle, Vector2(1.0 - squash, 1.0 + squash))
	draw_circle(Vector2.ZERO, R, Color("F4F4F4"))
	draw_set_transform(Vector2.ZERO, angle, Vector2.ONE)
	var dark := Color("141414")
	var pent := PackedVector2Array()
	for i in 5:
		pent.append(Vector2.from_angle(TAU * i / 5.0 - PI / 2.0) * R * 0.42)
	draw_colored_polygon(pent, dark)
	for i in 5:
		var a := TAU * i / 5.0 - PI / 2.0
		var tip := Vector2.from_angle(a) * R * 0.95
		var base := Vector2.from_angle(a) * R * 0.62
		var perp := Vector2.from_angle(a + PI / 2.0) * R * 0.2
		draw_colored_polygon(PackedVector2Array([tip, base + perp, base - perp]), dark)
		draw_line(Vector2.from_angle(a) * R * 0.42, base, dark, 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_arc(Vector2.ZERO, R - 1.0, 0.0, TAU, 32, Color(0.1, 0.1, 0.1), 2.5)
