class_name Player
extends Node2D
## Jugador: la cara (con su silueta real como colision) y un pie que patea.
## La posicion del nodo es el centro de la cara.

signal landed
signal kicked

const FOOT_R := 22.0
const CHAR_SCALE := 0.8          # tamano del personaje respecto al arte original
const MOVE_SPEED := 430.0
const JUMP_V := -880.0
const GRAV := 2400.0
const KICK_TIME := 0.30
const KICK_POWER := 1000.0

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
var shoe_tex: Texture2D = null
var kick_mult := 1.0
# Modificadores del modo English Challenge (se reinician con cada gol)
var kick_buff := 1.0
var speed_mult := 1.0
var jump_mult := 1.0
var grav_mult := 1.0
var size_mult := 1.0
var goal_mult := 1
var freeze_start := 0.0
var freeze_t := 0.0
var base_poly := PackedVector2Array()
var base_head_size := Vector2(140, 150)
var head_size := Vector2(140, 150)
var poly := PackedVector2Array()
var half_h := 75.0
var ring_color := Color.WHITE
var _foot_prev := Vector2.ZERO
var _tilt := 0.0
var _dirty := true


var char_idx := 0
var cloth := 0
var accessory := -1
var flip := false


func setup(i: int, ch: int, color_idx: int, acc: int) -> void:
	idx = i
	dir = 1 if i == 0 else -1
	char_idx = ch
	cloth = color_idx
	accessory = acc
	var data: Dictionary = Game.CHARACTERS[ch]
	head_tex = load(data["head"])
	# botin mirando hacia el rival; la version _l tiene el logo RUCO legible
	shoe_tex = load("res://assets/sprites/shoe_%s%s.png" % [Game.CLOTH_NAMES[color_idx], "" if dir == 1 else "_l"])
	ring_color = Game.CLOTH_COLORS[color_idx]
	base_head_size = Game.head_size(ch)
	flip = int(data["faces"]) != dir            # la imagen mira hacia el rival
	base_poly = Game.head_poly(ch).duplicate()
	if flip:
		for k in base_poly.size():
			base_poly[k] = Vector2(-base_poly[k].x, base_poly[k].y)
	if i == 0:
		home_x = Game.W * 0.23
	else:
		home_x = Game.W * 0.77
	_apply_size()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	reset_pos()


## Recalcula silueta, alto y limites segun size_mult (1.0 = tamano normal).
func _apply_size() -> void:
	head_size = base_head_size * size_mult
	poly = PackedVector2Array()
	poly.resize(base_poly.size())
	for k in base_poly.size():
		poly[k] = base_poly[k] * size_mult
	half_h = head_size.y / 2.0
	scale = Vector2.ONE * CHAR_SCALE
	rest_y = Game.GROUND_Y - (half_h + 2.0 + FOOT_R) * CHAR_SCALE
	var minx := 1e9
	var maxx := -1e9
	for p in poly:
		minx = minf(minx, p.x * CHAR_SCALE)
		maxx = maxf(maxx, p.x * CHAR_SCALE)
	if idx == 0:
		x_min = 8.0 - minx
		x_max = Game.NET_X - 3.0 - maxx          # barrera invisible en la mitad
	else:
		x_min = Game.NET_X + 3.0 - minx
		x_max = Game.W - 8.0 - maxx
	_dirty = true


func set_size_mult(m: float) -> void:
	size_mult = m
	_apply_size()


func clear_modifiers() -> void:
	kick_buff = 1.0
	speed_mult = 1.0
	jump_mult = 1.0
	grav_mult = 1.0
	goal_mult = 1
	freeze_start = 0.0
	freeze_t = 0.0
	modulate = Color.WHITE
	set_size_mult(1.0)


func world_poly() -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(poly.size())
	for k in poly.size():
		out[k] = position + poly[k] * CHAR_SCALE
	return out


func reset_pos() -> void:
	position = Vector2(home_x, rest_y)
	vel = Vector2.ZERO
	on_ground = true
	kick_t = -1.0
	kick_cd = 0.0
	_foot_prev = foot_pos()
	foot_vel = Vector2.ZERO
	_dirty = true
	queue_redraw()


func foot_local() -> Vector2:
	var idle := Vector2(dir * head_size.x * 0.22, half_h + 2.0)
	if kick_t < 0.0:
		return idle
	var t := clampf(kick_t / KICK_TIME, 0.0, 1.0)
	var a := lerpf(deg_to_rad(80.0), deg_to_rad(-25.0), 1.0 - pow(1.0 - t, 2.0))
	var swing := Vector2(dir * cos(a), sin(a)) * (half_h + 24.0)
	var w := clampf(sin(PI * t) * 2.0, 0.0, 1.0)
	return idle.lerp(swing, w)


func foot_pos() -> Vector2:
	return position + foot_local() * CHAR_SCALE


func foot_r() -> float:
	return FOOT_R * CHAR_SCALE


func step(dt: float, move: float, jump: bool, kick: bool) -> void:
	if freeze_t > 0.0:
		freeze_t -= dt
		move = 0.0
		jump = false
		kick = false
		modulate = Color(0.55, 0.8, 1.0) if freeze_t > 0.0 else Color.WHITE
	vel.x = move_toward(vel.x, move * MOVE_SPEED * speed_mult, 5000.0 * dt)
	if jump and on_ground:
		vel.y = JUMP_V * jump_mult
		on_ground = false
		squash = -0.18  # estiramiento al saltar
	if not on_ground:
		vel.y += GRAV * grav_mult * dt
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
	# Animacion (solo se redibuja si algo cambia)
	squash = move_toward(squash, 0.0, dt * 1.6)
	var target_tilt := clampf(vel.x / MOVE_SPEED, -1.0, 1.0) * 0.16 * dir + (-0.1 * dir if kick_t >= 0.0 else 0.0)
	var new_tilt := lerpf(_tilt, target_tilt, minf(1.0, 14.0 * dt))
	if absf(new_tilt - _tilt) > 0.001 or squash != 0.0 or kick_t >= 0.0 or not on_ground or _dirty:
		queue_redraw()
	_tilt = new_tilt
	_dirty = false


## Aplica el golpe del pie si esta en la ventana activa. Devuelve true si impacto.
## - Balon quieto en el piso: sale en parabola (globo), hasta ~46 grados.
## - Balon a la altura del pie: tiro mas tenso.
## - Balon por encima del pie: remate hacia abajo ("en picada").
func try_kick(ball: Ball) -> bool:
	if kick_t < 0.04 or kick_t > KICK_TIME * 0.85 or kick_hit:
		return false
	var fp := foot_pos()
	if (ball.position - fp).length() > foot_r() + Ball.R + 14.0:
		return false
	kick_hit = true
	var gap := (Game.GROUND_Y - Ball.R) - ball.position.y            # 0 = balon en el suelo
	var lift := clampf(1.0 - gap / 130.0, 0.0, 1.0)                  # 1 = pegado al suelo
	var elev := lerpf(deg_to_rad(12.0), deg_to_rad(46.0), lift)
	var above := clampf((fp.y - ball.position.y - 22.0) / 60.0, 0.0, 1.0)   # balon claramente por encima del pie
	elev = lerpf(elev, deg_to_rad(-22.0), above)
	var d := Vector2(dir * cos(elev), -sin(elev))
	var swing := clampf(foot_vel.length() / 1300.0, 0.0, 1.0)
	var power := KICK_POWER * kick_mult * kick_buff * lerpf(0.85, 1.12, swing)
	ball.vel = d * power + Vector2(vel.x * 0.35, vel.y * 0.2)
	ball.spin = -dir * 14.0                                          # efecto hacia atras en el balon
	return true


func _draw() -> void:
	# Sombra
	var s := clampf(1.0 - (rest_y - position.y) / 600.0, 0.45, 1.0)
	draw_set_transform(Vector2(0, (Game.GROUND_Y - position.y + 4.0) / CHAR_SCALE), 0.0, Vector2(1.0, 0.2))
	draw_circle(Vector2.ZERO, head_size.x * 0.55 * s, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var fl := foot_local()
	var w := clampf(sin(PI * clampf(kick_t / KICK_TIME, 0.0, 1.0)) * 2.0, 0.0, 1.0) if kick_t >= 0.0 else 0.0
	# Media (pierna) detras de la cara
	var leg_from := Vector2(dir * head_size.x * 0.12, half_h - 16.0)
	draw_line(leg_from, fl + Vector2(-dir * 14.0, -6.0), Color.WHITE, 18.0)
	draw_line(leg_from, fl + Vector2(-dir * 14.0, -6.0), ring_color, 5.0)
	draw_line(leg_from + Vector2(dir * 6.0, 0), fl + Vector2(-dir * 8.0, -6.0), Color(0, 0, 0, 0.14), 5.0)

	# Cara (squash & stretch + inclinacion)
	draw_set_transform(Vector2.ZERO, _tilt, Vector2((1.0 + squash) * (-1.0 if flip else 1.0), 1.0 - squash))
	if head_tex:
		draw_texture_rect(head_tex, Rect2(-head_size / 2.0 + Vector2(5 * (-1.0 if flip else 1.0), 7), head_size), false, Color(0, 0, 0, 0.32))
		draw_texture_rect(head_tex, Rect2(-head_size / 2.0, head_size), false)
	draw_set_transform(Vector2.ZERO, _tilt, Vector2(1.0 + squash, 1.0 - squash))
	_draw_accessory()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Zapatilla (textura con volumen)
	draw_set_transform(fl, -0.9 * w * dir, Vector2.ONE)
	if shoe_tex:
		draw_texture_rect(shoe_tex, Rect2(-44.0 if dir == 1 else -54.0, -22.0, 98.0, 44.0), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Etiqueta sobre la cabeza
	if tag != "" and Game.font:
		draw_string_outline(Game.font, Vector2(-60, -half_h - 10.0), tag, HORIZONTAL_ALIGNMENT_CENTER, 120, 26, 8, Color(0.02, 0.04, 0.1))
		draw_string(Game.font, Vector2(-60, -half_h - 10.0), tag, HORIZONTAL_ALIGNMENT_CENTER, 120, 26, ring_color)


func _draw_accessory() -> void:
	if accessory < 0:
		return
	var w := head_size.x
	var top := -half_h
	match Game.ACCESSORIES[accessory]:
		"crown":
			var cx := dir * 0.02 * w
			var base := top + 14.0
			var pts := PackedVector2Array([
				Vector2(cx - 26, base), Vector2(cx - 30, base - 30), Vector2(cx - 14, base - 16), Vector2(cx, base - 36),
				Vector2(cx + 14, base - 16), Vector2(cx + 30, base - 30), Vector2(cx + 26, base)])
			draw_colored_polygon(pts, Color("FFC400"))
			draw_polyline(pts + PackedVector2Array([pts[0]]), Color("8A5A00"), 2.5)
			draw_rect(Rect2(cx - 26, base - 7, 52, 8), Color("E09A00"))
			for k in 3:
				draw_circle(Vector2(cx - 14 + k * 14, base - 3), 3.2, [Color("EF4444"), Color("38BDF8"), Color("EF4444")][k])
		"glasses":
			var ex := dir * 0.27 * w
			var ey := -0.08 * head_size.y
			for k in 2:
				var c := Vector2(ex - dir * 24.0 * k, ey)
				draw_circle(c, 11.0, Color(0.05, 0.07, 0.12, 0.88))
				draw_arc(c, 11.0, 0.0, TAU, 20, Color("FFDF00"), 2.5)
			draw_line(Vector2(ex - dir * 11.0, ey), Vector2(ex - dir * 13.0, ey), Color("FFDF00"), 2.5)
		"cap":
			var cx := -dir * 0.02 * w
			var by := top + 30.0
			var dome := PackedVector2Array()
			for k in 13:
				var a := PI + PI * k / 12.0
				dome.append(Vector2(cx + cos(a) * w * 0.34, by + sin(a) * 30.0))
			draw_colored_polygon(dome, Game.CLOTH_COLORS[cloth].darkened(0.1))
			draw_rect(Rect2(minf(cx, cx + dir * w * 0.62), by - 3.0, absf(w * 0.62), 7.0), Color(0.04, 0.06, 0.12))
			draw_circle(Vector2(cx, by - 30.0), 3.0, Color.WHITE)
