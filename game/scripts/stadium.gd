class_name Stadium
extends Node2D
## Fondo del estadio dibujado por codigo: cielo, tarimas con publico animado,
## vallas publicitarias, cesped y porterias.

const TIERS := 4
const TIER_H := 100.0
const STAND_TOP := 60.0
const COLS := 70
const BOARD_Y := 540.0

var cheer := 0.0       # 0..1, sube con un gol y decae
var show_goals := true
var _crowd: Array = [] # [x, y, camiseta, fase, piel]
var _time := 0.0


func _ready() -> void:
	z_index = -10
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var shirts := [Color("FFDF00"), Color("0284C7"), Color("EF4444"), Color("FFFFFF"), Color("F59E0B"), Color("38BDF8")]
	for t in TIERS:
		var y := STAND_TOP + t * TIER_H + 62.0
		for c in COLS:
			var x := (c + 0.5) * (Game.W / COLS) + rng.randf_range(-4, 4)
			var skin := Color.from_hsv(rng.randf_range(0.05, 0.1), rng.randf_range(0.3, 0.6), rng.randf_range(0.5, 0.95))
			_crowd.append([x, y + rng.randf_range(-3, 3), shirts[rng.randi() % shirts.size()], rng.randf() * TAU, skin])


func _process(dt: float) -> void:
	_time += dt
	cheer = maxf(0.0, cheer - dt * 0.5)
	queue_redraw()


func _draw() -> void:
	# Cielo
	draw_rect(Rect2(0, 0, Game.W, STAND_TOP + 10), Color("1E6FD9"))
	draw_rect(Rect2(0, 0, Game.W, 30), Color("0B3C8C"))
	# Tarimas (gradas escalonadas)
	for t in TIERS:
		var y := STAND_TOP + t * TIER_H
		var shade := 0.10 + 0.05 * t
		draw_rect(Rect2(0, y, Game.W, TIER_H), Color(0.08 + shade, 0.12 + shade, 0.28 + shade))
		draw_rect(Rect2(0, y + TIER_H - 8, Game.W, 8), Color(0.04, 0.06, 0.16))
	# Publico
	for p in _crowd:
		var bob: float = sin(_time * (3.0 + cheer * 7.0) + float(p[3])) * (1.5 + cheer * 9.0)
		var pos := Vector2(p[0], float(p[1]) + bob)
		draw_rect(Rect2(pos.x - 7, pos.y + 2, 14, 30), p[2])
		draw_circle(pos + Vector2(0, -4), 8.5, p[4])
		if cheer > 0.25 and int(float(p[3]) * 10.0) % 3 == 0:
			draw_line(pos + Vector2(8, 6), pos + Vector2(14, -14 + bob), p[4], 3.0)
	# Focos de luz
	for fx in [70.0, Game.W - 70.0]:
		draw_rect(Rect2(fx - 6, 0, 12, 60), Color("1A2238"))
		draw_rect(Rect2(fx - 40, 6, 80, 40), Color("2B3555"))
		for i in 8:
			draw_circle(Vector2(fx - 28 + (i % 4) * 19, 18 + (i / 4) * 19), 7, Color(1, 0.97, 0.75, 0.9 + 0.1 * sin(_time * 3 + i)))
	# Vallas publicitarias
	draw_rect(Rect2(0, BOARD_Y, Game.W, Game.GROUND_Y - BOARD_Y), Color("0B3C8C"))
	draw_rect(Rect2(0, BOARD_Y, Game.W, 5), Color.WHITE)
	var f := Game.font
	if f:
		for i in 5:
			draw_string(f, Vector2(i * 320.0 + 20.0, BOARD_Y + 44.0), "RUCO GAME", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(1, 0.87, 0))
	# Cesped con franjas
	draw_rect(Rect2(0, Game.GROUND_Y, Game.W, Game.H - Game.GROUND_Y), Color("15803D"))
	for i in 12:
		if i % 2 == 0:
			draw_rect(Rect2(i * (Game.W / 12.0), Game.GROUND_Y, Game.W / 12.0, Game.H - Game.GROUND_Y), Color("1A9148"))
	draw_rect(Rect2(0, Game.GROUND_Y, Game.W, 5), Color.WHITE)
	if show_goals:
		draw_line(Vector2(Game.NET_X, Game.GROUND_Y), Vector2(Game.NET_X, Game.H), Color(1, 1, 1, 0.6), 3.0)
		draw_arc(Vector2(Game.NET_X, Game.GROUND_Y + 40), 70.0, PI, TAU, 40, Color(1, 1, 1, 0.5), 3.0)
		_draw_goal(true)
		_draw_goal(false)
		_draw_center_net()


func _draw_goal(left: bool) -> void:
	var x0 := 0.0 if left else Game.W - Game.GOAL_W
	var r := Rect2(x0, Game.GOAL_TOP, Game.GOAL_W, Game.GROUND_Y - Game.GOAL_TOP)
	draw_rect(r, Color(0, 0, 0, 0.35))
	var netc := Color(1, 1, 1, 0.45)
	var xx := r.position.x
	while xx <= r.end.x:
		draw_line(Vector2(xx, r.position.y), Vector2(xx, r.end.y), netc, 1.5)
		xx += 14.0
	var yy := r.position.y
	while yy <= r.end.y:
		draw_line(Vector2(r.position.x, yy), Vector2(r.end.x, yy), netc, 1.5)
		yy += 14.0
	# larguero y poste frontal
	var px := Game.GOAL_W if left else Game.W - Game.GOAL_W
	draw_rect(Rect2(x0, Game.GOAL_TOP - Game.BAR_H, Game.GOAL_W, Game.BAR_H), Color.WHITE)
	draw_rect(Rect2(px - 5, Game.GOAL_TOP - Game.BAR_H, 10, Game.GROUND_Y - Game.GOAL_TOP + Game.BAR_H), Color.WHITE)


func _draw_center_net() -> void:
	var x := Game.NET_X
	var top := Game.NET_TOP
	var hw := Game.NET_HALF_W
	draw_rect(Rect2(x - hw, top, hw * 2, Game.GROUND_Y - top), Color("0B132B"))
	var yy := top + 12.0
	while yy < Game.GROUND_Y:
		draw_line(Vector2(x - hw, yy), Vector2(x + hw, yy), Color(1, 1, 1, 0.35), 2.0)
		yy += 18.0
	draw_rect(Rect2(x - hw - 3, top - 8, hw * 2 + 6, 12), Color(1, 0.87, 0))
	draw_rect(Rect2(x - hw - 3, top - 8, hw * 2 + 6, 12), Color.WHITE, false, 2.0)
