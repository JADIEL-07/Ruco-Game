class_name Ball
extends Node2D
## Balon con fisica propia (circulo). Colisiona con suelo, paredes y largueros; la mitad de la cancha NO lo detiene.
## Visual: sprite pre-renderizado (sin _draw por frame) + sombra + estela.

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

var _body: Node2D
var _sprite: Sprite2D
var _shadow: Sprite2D
var _trail: Line2D


func _ready() -> void:
	_shadow = Sprite2D.new()
	_shadow.texture = load("res://assets/sprites/shadow.png")
	_shadow.top_level = true
	_shadow.z_index = -1
	add_child(_shadow)

	_trail = Line2D.new()
	_trail.top_level = true
	_trail.width = R * 1.6
	_trail.z_index = -1
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.35, 0.05, 0.0))
	g.set_color(1, Color(1.0, 0.8, 0.2, 0.55))
	_trail.gradient = g
	var wc := Curve.new()
	wc.add_point(Vector2(0, 0.1))
	wc.add_point(Vector2(1, 1.0))
	_trail.width_curve = wc
	add_child(_trail)

	_body = Node2D.new()
	add_child(_body)
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/ball.png")
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var tw := float(_sprite.texture.get_width())
	_sprite.scale = Vector2.ONE * (R * 2.0 * 1.06 / tw * 1.0) * (tw / (tw - 8.0))
	_body.add_child(_sprite)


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
	_circle_rect(Rect2(0.0, Game.goal_top[0] - Game.BAR_H, Game.GOAL_W, Game.BAR_H), 1.0)
	_circle_rect(Rect2(Game.W - Game.GOAL_W, Game.goal_top[1] - Game.BAR_H, Game.GOAL_W, Game.BAR_H), -1.0)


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
	# Evita que el balon se quede quieto encima del larguero
	if n.y < -0.75 and absf(vel.x) < 90.0:
		vel.x += push * 160.0


func _squash(a: float, amount: float) -> void:
	squash_angle = a
	squash = maxf(squash, amount)


func _process(dt: float) -> void:
	squash = move_toward(squash, 0.0, dt * 1.4)
	_body.rotation = squash_angle
	_body.scale = Vector2(1.0 - squash, 1.0 + squash)
	_sprite.rotation = angle - squash_angle
	# Sombra
	var h := clampf((Game.GROUND_Y - position.y) / 500.0, 0.0, 1.0)
	_shadow.global_position = Vector2(global_position.x, global_position.y + (Game.GROUND_Y - position.y) + 6.0)
	_shadow.scale = Vector2(1.0 - h * 0.5, 1.0) * (R * 3.0 / 128.0)
	_shadow.modulate.a = 1.0 - h * 0.6
	# Estela de fuego cuando va muy rapido
	if vel.length() > 750.0 and not frozen:
		_trail.add_point(global_position)
		if _trail.get_point_count() > 9:
			_trail.remove_point(0)
	elif _trail.get_point_count() > 0:
		_trail.remove_point(0)


func reset(pos: Vector2) -> void:
	position = pos
	vel = Vector2.ZERO
	spin = 0.0
	if _trail:
		_trail.clear_points()
