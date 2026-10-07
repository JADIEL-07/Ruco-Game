class_name Player
extends Node2D
## Jugador: una cabeza grande (con la cara) y un pie que patea. La posicion del nodo es el centro de la cabeza.

signal landed
signal kicked

const R := 62.0
const FOOT_R := 22.0
const MOVE_SPEED := 430.0
const JUMP_V := -880.0
const GRAV := 2400.0
const KICK_TIME := 0.30
const KICK_POWER := 1050.0

var idx := 0
var dir := 1
var tag := ""
var vel := Vector2.ZERO
var on_ground := true
var kick_t := -1.0
var kick_hit := false
var kick_cd := 0.0
var rest_y := 0.0
var x_min := 0.0
var x_max := 0.0
var home_x := 0.0
var foot_vel := Vector2.ZERO
var squash := 0.0
var head_tex: Texture2D = null
var ring_color := Color.WHITE
var _foot_prev := Vector2.ZERO
var _tilt := 0.0


func setup(i: int) -> void:
	idx = i
	dir = 1 if i == 0 else -1
	rest_y = Game.GROUND_Y - (R + 4.0 + FOOT_R)
	if i == 0:
		x_min = 80.0
		x_max = Game.NET_X - Game.NET_HALF_W - R - 6.0
		home_x = 290.0
		ring_color = Color("38BDF8")
		head_tex = load("res://assets/sprites/head_p1.png")
	else:
		x_min = Game.NET_X + Game.NET_HALF_W + R + 6.0
		x_max = Game.W - 80.0
		home_x = 990.0
		ring_color = Color("FFDF00")
		head_tex = load("res://assets/sprites/head_p2.png")
	reset_pos()


func reset_pos() -> void:
	position = Vector2(home_x, rest_y)
	vel = Vector2.ZERO
	on_ground = true
	kick_t = -1.0
	kick_cd = 0.0
	_foot_prev = foot_pos()
	foot_vel = Vector2.ZERO


func foot_local() -> Vector2:
	var idle := Vector2(dir * 30.0, R + 4.0)
	if kick_t < 0.0:
		return idle
	var t := clampf(kick_t / KICK_TIME, 0.0, 1.0)
	var a := lerpf(deg_to_rad(80.0), deg_to_rad(-25.0), 1.0 - pow(1.0 - t, 2.0))
	var swing := Vector2(dir * cos(a), sin(a)) * 98.0
	var w := clampf(sin(PI * t) * 2.0, 0.0, 1.0)
	return idle.lerp(swing, w)


func foot_pos() -> Vector2:
	return position + foot_local()


func step(dt: float, move: float, jump: bool, kick: bool) -> void:
	vel.x = move_toward(vel.x, move * MOVE_SPEED, 5000.0 * dt)
	if jump and on_ground:
		vel.y = JUMP_V
		on_ground = false
		squash = -0.18  # estiramiento al saltar
	if not on_ground:
		vel.y += GRAV * dt
	position += vel * dt
	if position.x < x_min:
		position.x = x_min
		vel.x = 0.0
	elif position.x > x_max:
		position.x = x_max
		vel.x = 0.0
	if position.y >= rest_y:
		position.y = rest_y
		if not on_ground:
			on_ground = true
			squash = clampf(vel.y / 5000.0, 0.05, 0.28)
			landed.emit()
		vel.y = 0.0
	# Patada
	kick_cd -= dt
	if kick and kick_t < 0.0 and kick_cd <= 0.0:
		kick_t = 0.0
		kick_hit = false
		kicked.emit()
	if kick_t >= 0.0:
		kick_t += dt
		if kick_t >= KICK_TIME:
			kick_t = -1.0
			kick_cd = 0.12
	# Velocidad del pie (para rebotes)
	var fp := foot_pos()
	foot_vel = (fp - _foot_prev) / maxf(dt, 0.0001)
	_foot_prev = fp
	# Animacion
	squash = move_toward(squash, 0.0, dt * 1.6)
	_tilt = lerpf(_tilt, clampf(vel.x / MOVE_SPEED, -1.0, 1.0) * 0.16 * dir + (-0.1 * dir if kick_t >= 0.0 else 0.0), minf(1.0, 14.0 * dt))
	queue_redraw()


## Aplica el golpe del pie si esta en la ventana activa. Devuelve true si impacto.
func try_kick(ball: Ball) -> bool:
	if kick_t < 0.04 or kick_t > KICK_TIME * 0.8 or kick_hit:
		return false
	var fp := foot_pos()
	var to_ball := ball.position - fp
	if to_ball.length() > FOOT_R + Ball.R + 12.0:
		return false
	kick_hit = true
	var n := to_ball.normalized() if to_ball.length() > 0.01 else Vector2(dir, -0.4)
	var d := (n * 0.5 + Vector2(dir * 0.8, -0.5)).normalized()
	ball.vel = d * KICK_POWER + Vector2(vel.x * 0.4, 0.0)
	return true


func _draw() -> void:
	# Sombra
	var s := clampf(1.0 - (rest_y - position.y) / 600.0, 0.45, 1.0)
	draw_set_transform(Vector2(0, Game.GROUND_Y - position.y + 4.0), 0.0, Vector2(1.0, 0.2))
	draw_circle(Vector2.ZERO, 74.0 * s, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var fl := foot_local()
	var w := clampf(sin(PI * clampf(kick_t / KICK_TIME, 0.0, 1.0)) * 2.0, 0.0, 1.0) if kick_t >= 0.0 else 0.0
	# Media (pierna) detras de la cabeza
	draw_line(Vector2(dir * 16.0, R - 14.0), fl + Vector2(-dir * 6.0, -6.0), Color.WHITE, 18.0)
	draw_line(Vector2(dir * 16.0, R - 14.0), fl + Vector2(-dir * 6.0, -6.0), Color("38BDF8") if idx == 0 else Color("FFDF00"), 5.0)

	# Cabeza (squash & stretch + inclinacion)
	draw_set_transform(Vector2.ZERO, _tilt, Vector2(1.0 + squash, 1.0 - squash))
	if head_tex:
		draw_texture_rect(head_tex, Rect2(-R - 4.0, -R - 4.0, (R + 4.0) * 2.0, (R + 4.0) * 2.0), false)
	else:
		draw_circle(Vector2.ZERO, R, Color("E8B890"))
	draw_arc(Vector2.ZERO, R + 2.0, 0.0, TAU, 56, ring_color, 6.0)
	draw_arc(Vector2.ZERO, R + 6.0, 0.0, TAU, 56, Color(0.02, 0.04, 0.1), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Zapato
	draw_set_transform(fl, -0.9 * w * dir, Vector2.ONE)
	var pts := PackedVector2Array([
		Vector2(-22 * dir, -14), Vector2(4 * dir, -18), Vector2(24 * dir, -6),
		Vector2(30 * dir, 8), Vector2(26 * dir, 16), Vector2(-22 * dir, 16),
	])
	draw_colored_polygon(pts, Color("141414"))
	draw_line(Vector2(-22 * dir, 15), Vector2(27 * dir, 15), Color.WHITE, 5.0)
	for i in 3:
		draw_line(Vector2((-8 + i * 7) * dir, -8), Vector2((-2 + i * 7) * dir, 8), Color.WHITE, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Etiqueta sobre la cabeza
	if tag != "" and Game.font:
		draw_string(Game.font, Vector2(-60, -R - 18.0), tag, HORIZONTAL_ALIGNMENT_CENTER, 120, 26, ring_color)
