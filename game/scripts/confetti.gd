class_name Confetti
extends Node2D
## Confeti dibujado a mano: ambiente suave + explosiones (burst).

const COLORS := [Color("FFDF00"), Color("F59E0B"), Color("38BDF8"), Color("10B981"), Color.WHITE, Color("EF4444")]

var ambient := false
var area := Vector2(Game.W, Game.H)
var _p: Array = []  # cada pieza: [pos, vel, size, rot, rot_speed, color, life, gravity]


func _ready() -> void:
	if ambient:
		area = get_viewport_rect().size
		for i in 30:
			_p.append(_make(Vector2(randf() * area.x, randf() * area.y), false))


func _make(pos: Vector2, burst: bool) -> Array:
	var vel := Vector2(randf_range(-1, 1) * 40.0, randf_range(30, 90))
	var grav := 0.0
	var life := -1.0
	if burst:
		vel = Vector2.from_angle(randf() * TAU) * randf_range(150, 720)
		vel.y -= 260.0
		grav = 900.0
		life = randf_range(1.6, 3.0)
	return [pos, vel, randf_range(6, 14), randf() * TAU, randf_range(-5, 5), COLORS[randi() % COLORS.size()], life, grav]


func burst(pos: Vector2, amount: int = 90) -> void:
	for i in amount:
		_p.append(_make(pos, true))


func _process(dt: float) -> void:
	var i := _p.size() - 1
	while i >= 0:
		var c: Array = _p[i]
		var vel: Vector2 = c[1]
		var pos: Vector2 = c[0]
		vel.y += float(c[7]) * dt
		pos += vel * dt
		c[1] = vel
		c[0] = pos
		c[3] = float(c[3]) + float(c[4]) * dt
		if float(c[6]) > 0.0:
			c[6] = float(c[6]) - dt
			if float(c[6]) <= 0.0:
				_p.remove_at(i)
		elif pos.y > area.y + 20.0:
			c[0] = Vector2(randf() * area.x, -20.0)
		i -= 1
	queue_redraw()


func _draw() -> void:
	for c in _p:
		var col: Color = c[5]
		if c[6] > 0.0 and c[6] < 0.6:
			col.a = c[6] / 0.6
		draw_set_transform(c[0], c[3], Vector2.ONE)
		draw_rect(Rect2(-c[2] * 0.5, -c[2] * 0.33, c[2], c[2] * 0.66), col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
