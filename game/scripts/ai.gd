class_name AIBrain
extends RefCounted
## Cerebro del rival CPU con tres niveles de dificultad.

# nivel -> parametros
const LEVELS := [
	{ # FACIL
		"speed": 0.58, "think_min": 0.22, "think_max": 0.40, "error": 85.0,
		"kick_chance": 0.5, "kick_range": 90.0, "jump_chance": 0.55, "predict": false, "kick_cd": 0.8,
	},
	{ # NORMAL
		"speed": 0.86, "think_min": 0.10, "think_max": 0.18, "error": 28.0,
		"kick_chance": 0.85, "kick_range": 106.0, "jump_chance": 0.9, "predict": true, "kick_cd": 0.5,
	},
	{ # DIFICIL
		"speed": 1.0, "think_min": 0.03, "think_max": 0.07, "error": 5.0,
		"kick_chance": 1.0, "kick_range": 120.0, "jump_chance": 1.0, "predict": true, "kick_cd": 0.3,
	},
]

var cfg: Dictionary
var _think_t := 0.0
var _error := 0.0
var _kick_cd := 0.0
var _jump_cd := 0.0


func _init(level: int = 1) -> void:
	cfg = LEVELS[clampi(level, 0, LEVELS.size() - 1)]


func decide(p: Player, ball: Ball, dt: float) -> Dictionary:
	_think_t -= dt
	_kick_cd -= dt
	_jump_cd -= dt
	if _think_t <= 0.0:
		_think_t = randf_range(cfg["think_min"], cfg["think_max"])
		_error = randf_range(-cfg["error"], cfg["error"])

	var side := float(-p.dir)  # hacia donde queda su lado respecto a la mitad
	var my_side := (ball.position.x - Game.NET_X) * side > 0.0
	var target := p.home_x

	if my_side:
		var bx := ball.position.x
		if cfg["predict"]:
			bx = _predict_x(ball, p.rest_y - 30.0)
		# Se coloca detras del balon para mandarlo hacia el rival
		target = bx + side * 46.0
	target = clampf(target + _error, p.x_min, p.x_max)

	var dx := target - p.position.x
	var move := 0.0
	if absf(dx) > 14.0:
		move = signf(dx) * float(cfg["speed"])

	var jump := false
	if my_side and _jump_cd <= 0.0 and p.on_ground:
		var close_x := absf(ball.position.x - p.position.x) < 170.0
		var above := ball.position.y < p.position.y - 70.0 and ball.position.y > p.position.y - 300.0
		if close_x and above and ball.vel.y > -250.0 and randf() < float(cfg["jump_chance"]):
			jump = true
			_jump_cd = 0.7

	var kick := false
	if my_side and _kick_cd <= 0.0:
		if p.foot_pos().distance_to(ball.position) < float(cfg["kick_range"]) and randf() < float(cfg["kick_chance"]):
			kick = true
			_kick_cd = float(cfg["kick_cd"])

	return {"move": move, "jump": jump, "kick": kick}


func _predict_x(ball: Ball, target_y: float) -> float:
	var vy := ball.vel.y
	var disc := vy * vy - 2.0 * Ball.G * (ball.position.y - target_y)
	if disc < 0.0:
		return ball.position.x
	var t := clampf((-vy + sqrt(disc)) / Ball.G, 0.0, 1.6)
	return clampf(ball.position.x + ball.vel.x * t, 60.0, Game.W - 60.0)
