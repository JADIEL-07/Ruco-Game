class_name AIBrain
extends RefCounted
## Cerebro del rival CPU con tres niveles de dificultad.

# nivel -> parametros
const LEVELS := [
	{ # FACIL: lento, distraido y flojo al patear
		"speed": 0.38, "think_min": 0.45, "think_max": 0.85, "error": 150.0, "ignore": 0.3,
		"kick_chance": 0.18, "kick_range": 66.0, "jump_chance": 0.22, "predict": false, "kick_cd": 1.3, "power": 0.5,
	},
	{ # NORMAL: parejo, comete errores
		"speed": 0.55, "think_min": 0.25, "think_max": 0.45, "error": 90.0, "ignore": 0.12,
		"kick_chance": 0.5, "kick_range": 88.0, "jump_chance": 0.55, "predict": false, "kick_cd": 0.7, "power": 0.75,
	},
	{ # DIFICIL: rapido y preciso (antes era el "normal")
		"speed": 0.88, "think_min": 0.08, "think_max": 0.16, "error": 26.0, "ignore": 0.0,
		"kick_chance": 0.88, "kick_range": 106.0, "jump_chance": 0.9, "predict": true, "kick_cd": 0.45, "power": 0.95,
	},
]

var cfg: Dictionary
var _think_t := 0.0
var _error := 0.0
var _kick_cd := 0.0
var _jump_cd := 0.0
var _ignoring := false


func _init(level: int = 1) -> void:
	cfg = LEVELS[clampi(level, 0, LEVELS.size() - 1)]


func decide(p: Player, ball: Ball, dt: float) -> Dictionary:
	_think_t -= dt
	_kick_cd -= dt
	_jump_cd -= dt
	if _think_t <= 0.0:
		_think_t = randf_range(cfg["think_min"], cfg["think_max"])
		_error = randf_range(-cfg["error"], cfg["error"])
		_ignoring = randf() < float(cfg["ignore"])   # a veces se despista

	var side := float(-p.dir)  # hacia donde queda su lado respecto a la mitad
	var my_side := (ball.position.x - Game.NET_X) * side > 0.0
	var target := p.home_x

	if my_side and not _ignoring:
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
