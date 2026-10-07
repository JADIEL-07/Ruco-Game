class_name Stadium
extends Node2D
## Fondo del estadio. Todo lo estatico se dibuja UNA sola vez; solo el publico se anima (a baja frecuencia).
## La arena es de 1280x720; si la pantalla es mas ancha/alta se rellena con paneles oscuros del estadio.

const TIERS := 4
const TIER_H := 120.0
const STAND_TOP := 60.0
const BOARD_Y := 540.0
const EXT := 700.0

var show_goals := true
var cheer := 0.0:
	set(v):
		cheer = v
		if _crowd:
			_crowd.cheer = v

var _crowd: Crowd


class Crowd:
	extends Node2D
	const COLS := 46
	var cheer := 0.0
	var _people: Array = []   # [x, y, camiseta, fase, piel]
	var _time := 0.0
	var _acc := 0.0

	func _ready() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		var shirts := [Color("FFDF00"), Color("0284C7"), Color("EF4444"), Color("FFFFFF"), Color("F59E0B"), Color("38BDF8")]
		for t in Stadium.TIERS:
			var y := Stadium.STAND_TOP + t * Stadium.TIER_H + 82.0
			for c in COLS:
				var x := (c + 0.5) * (Game.W / COLS) + rng.randf_range(-6, 6)
				var skin := Color.from_hsv(rng.randf_range(0.05, 0.1), rng.randf_range(0.3, 0.6), rng.randf_range(0.5, 0.95))
				_people.append([x, y + rng.randf_range(-3, 3), shirts[rng.randi() % shirts.size()], rng.randf() * TAU, skin])

	func _process(dt: float) -> void:
		cheer = maxf(0.0, cheer - dt * 0.5)
		_time += dt
		_acc += dt
		if _acc >= 1.0 / (8.0 + 14.0 * cheer):
			_acc = 0.0
			queue_redraw()

	func _draw() -> void:
		for p in _people:
			var bob: float = sin(_time * (3.0 + cheer * 7.0) + float(p[3])) * (1.5 + cheer * 9.0)
			var x: float = p[0]
			var y: float = float(p[1]) + bob
			draw_rect(Rect2(x - 8, y + 2, 16, 32), p[2])
			draw_circle(Vector2(x, y - 4), 9.0, p[4])
			if cheer > 0.25 and int(float(p[3]) * 10.0) % 3 == 0:
				draw_line(Vector2(x + 8, y + 6), Vector2(x + 15, y - 14 + bob), p[4], 3.0)


func _ready() -> void:
	z_index = -10
	_crowd = Crowd.new()
	_crowd.cheer = cheer
	_crowd.z_index = 1
	add_child(_crowd)
	queue_redraw()


func _draw() -> void:
	var W := Game.W
	var H := Game.H
	# Cielo
	draw_rect(Rect2(-EXT, -EXT, W + EXT * 2.0, STAND_TOP + 10.0 + EXT), Color("1E6FD9"))
	draw_rect(Rect2(0, 0, W, 30), Color("0B3C8C"))
	# Tarimas (gradas escalonadas)
	for t in TIERS:
		var y := STAND_TOP + t * TIER_H
		var shade := 0.10 + 0.05 * t
		draw_rect(Rect2(0, y, W, TIER_H), Color(0.08 + shade, 0.12 + shade, 0.28 + shade))
		draw_rect(Rect2(0, y + TIER_H - 8, W, 8), Color(0.04, 0.06, 0.16))
	# Focos de luz
	for fx in [70.0, W - 70.0]:
		draw_rect(Rect2(fx - 6, 0, 12, 60), Color("1A2238"))
		draw_rect(Rect2(fx - 40, 6, 80, 40), Color("2B3555"))
		for i in 8:
			draw_circle(Vector2(fx - 28 + (i % 4) * 19, 18 + (i / 4) * 19), 7, Color(1, 0.97, 0.75, 0.95))
	# Vallas publicitarias
	draw_rect(Rect2(0, BOARD_Y, W, Game.GROUND_Y - BOARD_Y), Color("0B3C8C"))
	draw_rect(Rect2(0, BOARD_Y, W, 5), Color.WHITE)
	if Game.font:
		for i in 5:
			draw_string(Game.font, Vector2(i * 320.0 + 20.0, BOARD_Y + 44.0), "RUCO GAME", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(1, 0.87, 0))
	# Cesped (se extiende hacia abajo para pantallas altas)
	draw_rect(Rect2(-EXT, Game.GROUND_Y, W + EXT * 2.0, H - Game.GROUND_Y + EXT), Color("15803D"))
	for i in range(-6, 18):
		if i % 2 == 0:
			draw_rect(Rect2(i * (W / 12.0), Game.GROUND_Y, W / 12.0, H - Game.GROUND_Y + EXT), Color("1A9148"))
	draw_rect(Rect2(-EXT, Game.GROUND_Y, W + EXT * 2.0, 5), Color.WHITE)
	if show_goals:
		# Marcas de la cancha (la mitad es solo una linea pintada)
		draw_line(Vector2(Game.NET_X, Game.GROUND_Y), Vector2(Game.NET_X, H), Color(1, 1, 1, 0.55), 3.0)
		draw_arc(Vector2(Game.NET_X, Game.GROUND_Y + 46), 64.0, PI, TAU, 40, Color(1, 1, 1, 0.45), 3.0)
		_draw_goal(true)
		_draw_goal(false)
	# Marco del estadio: paneles oscuros fuera de la arena (arriba y a los lados)
	var wall := Color("070C1C")
	draw_rect(Rect2(-EXT, -EXT, W + EXT * 2.0, EXT), wall)
	draw_rect(Rect2(-EXT, -EXT, EXT, H + EXT * 2.0), wall)
	draw_rect(Rect2(W, -EXT, EXT, H + EXT * 2.0), wall)
	for xx in [-4.0, W]:
		draw_rect(Rect2(xx, 0, 4, H), Color(1, 0.87, 0, 0.9))
	draw_rect(Rect2(0, -4, W, 4), Color(1, 0.87, 0, 0.9))


func _draw_goal(left: bool) -> void:
	var gw := Game.GOAL_W
	var gt := Game.GOAL_TOP
	var gb := Game.GROUND_Y
	var x0 := 0.0 if left else Game.W - gw
	var front := gw if left else Game.W - gw     # borde de la boca de la porteria
	var back := 0.0 if left else Game.W          # fondo
	# Fondo oscuro de la red
	draw_rect(Rect2(x0, gt, gw, gb - gt), Color(0.02, 0.04, 0.1, 0.78))
	# Malla con perspectiva: lineas verticales que convergen hacia el fondo
	var netc := Color(1, 1, 1, 0.42)
	var cols := 7
	for i in cols + 1:
		var fx := lerpf(front, back, float(i) / cols)
		draw_line(Vector2(fx, gt), Vector2(fx, gb), Color(1, 1, 1, 0.22), 1.5)
	var rows := 9
	for j in rows + 1:
		var y := lerpf(gt, gb, float(j) / rows)
		draw_line(Vector2(front, y), Vector2(back, y + 10.0 * (1.0 - float(j) / rows)), netc, 1.5)
	# Diagonales del tejido
	var h := gb - gt
	var d := -gw
	while d < h:
		var xa := 0.0
		var ya := d
		var xb := gw
		var yb := d + gw
		if ya < 0.0:
			xa = -ya
			ya = 0.0
		if yb > h:
			xb = gw - (yb - h)
			yb = h
		if xa < xb:
			draw_line(Vector2(x0 + xa, gt + ya), Vector2(x0 + xb, gt + yb), Color(1, 1, 1, 0.14), 1.2)
		d += 16.0
	# Sombra bajo la porteria
	draw_rect(Rect2(x0, gb, gw, 8), Color(0, 0, 0, 0.25))
	# Larguero con volumen
	draw_rect(Rect2(x0, gt - Game.BAR_H, gw, Game.BAR_H), Color("F2F4F8"))
	draw_rect(Rect2(x0, gt - Game.BAR_H, gw, 3), Color.WHITE)
	draw_rect(Rect2(x0, gt - 3, gw, 3), Color("AEB6C6"))
	# Poste trasero (apoyo)
	draw_rect(Rect2(back - (0.0 if left else 8.0), gt - Game.BAR_H, 8, gb - gt + Game.BAR_H), Color("C9CFDB"))
	# Remate frontal redondeado del larguero
	draw_circle(Vector2(front, gt - Game.BAR_H * 0.5), Game.BAR_H * 0.6, Color.WHITE)
