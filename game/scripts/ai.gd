class_name AIBrain
extends RefCounted
## Cerebro simple del rival CPU: persigue el punto de caida, salta y patea.

var _think_t := 0.0
var _error := 0.0
var _kick_cd := 0.0
var _jump_cd := 0.0
var speed_factor := 0.9


func decide(p: Player, ball: Ball, dt: float) -> Dictionary:
	_think_t -= dt
	_kick_cd -= dt
	_jump_cd -= dt
	if _think_t <= 0.0:
		_think_t = randf_range(0.08, 0.16)
		_error = randf_range(-26.0, 26.0)

	var side := float(-p.dir)  # hacia donde queda su lado respecto a la red
	var my_side := (ball.position.x - Game.NET_X) * side > 0.0
	var target := p.home_x

	if my_side:
		var land_x := _predict_x(ball, p.rest_y - 30.0)
		# Se coloca detras del balon para mandarlo hacia el rival
		target = land_x + side * 46.0
	target = clampf(target + _error, p.x_min, p.x_max)

	var dx := target - p.position.x
	var move := 0.0
	if absf(dx) > 14.0:
		move = signf(dx) * speed_factor

	var jump := false
	if my_side and _jump_cd <= 0.0 and p.on_ground:
		var close_x := absf(ball.position.x - p.position.x) < 170.0
		var above := ball.position.y < p.position.y - 70.0 and ball.position.y > p.position.y - 300.0
		if close_x and above and ball.vel.y > -250.0:
			jump = true
			_jump_cd = 0.7

	var kick := false
	if my_side and _kick_cd <= 0.0:
		if p.foot_pos().distance_to(ball.position) < 108.0 and randf() < 0.85:
			kick = true
			_kick_cd = 0.5

	return {"move": move, "jump": jump, "kick": kick}


func _predict_x(ball: Ball, target_y: float) -> float:
	var vy := ball.vel.y
	var disc := vy * vy - 2.0 * Ball.G * (ball.position.y - target_y)
	if disc < 0.0:
		return ball.position.x
	var t := clampf((-vy + sqrt(disc)) / Ball.G, 0.0, 1.6)
	return clampf(ball.position.x + ball.vel.x * t, 60.0, Game.W - 60.0)
