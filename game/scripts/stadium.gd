class_name Stadium
extends Node2D
## Estadio con texturas: cielo, gradas con asientos, publico animado (ola, banderas, flashes), vallas, cesped y porterias 3D.
## Lo estatico se dibuja UNA vez; solo el publico se redibuja (12-26 veces por segundo).
## La arena mide Game.W x 720; si la pantalla es mas grande se rellena con paneles oscuros del estadio.
## Las texturas se precargan (preload): cargarlas dentro de _draw las deja en blanco.

const TIERS := 4
const TIER_H := 120.0
const STAND_TOP := 60.0
const BOARD_Y := 540.0
const EXT := 700.0
const TEX_TIER: Texture2D = preload("res://assets/sprites/tier.png")
const TEX_GLOW: Texture2D = preload("res://assets/sprites/glow.png")
const TEX_BOARD: Texture2D = preload("res://assets/sprites/board.png")
const TEX_GRASS: Texture2D = preload("res://assets/sprites/grass.png")
const TEX_GOAL: Texture2D = preload("res://assets/sprites/goal.png")
const TEX_CROWD: Texture2D = preload("res://assets/sprites/crowd.png")

var show_goals := true
var cheer := 0.0:
	set(v):
		cheer = v
		if _crowd:
			_crowd.cheer = v

var _crowd: Crowd


class Crowd:
	extends Node2D
	const CELL := Vector2(56, 80)
	var cheer := 0.0
	var _p: Array = []   # [x, y_bottom, tipo, fase, bandera, escala]
	var _time := 0.0
	var _acc := 0.0

	func _ready() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		var cols := int(Game.W / 26.0)
		for t in Stadium.TIERS:
			var base := Stadium.STAND_TOP + t * Stadium.TIER_H
			for row in 2:
				var yb := base + (80.0 if row == 0 else 116.0)
				var sc := 0.86 if row == 0 else 1.0
				for c in cols:
					var x := (c + (0.25 if row == 0 else 0.75)) * (Game.W / cols) + rng.randf_range(-5, 5)
					_p.append([x, yb + rng.randf_range(-2, 2), rng.randi() % 8, rng.randf() * TAU, rng.randf() < 0.07, sc])

	func _process(dt: float) -> void:
		cheer = maxf(0.0, cheer - dt * 0.45)
		_time += dt
		_acc += dt
		var amp := _wave_amp()
		if _acc >= 1.0 / (12.0 + 14.0 * amp):
			_acc = 0.0
			queue_redraw()

	# "ola" automatica cada cierto tiempo + ola fuerte tras un gol
	func _wave_amp() -> float:
		var ph := fposmod(_time, 26.0)
		var ola := sin(ph / 7.0 * PI) * 0.65 if ph < 7.0 else 0.0
		return maxf(cheer, ola)

	func _draw() -> void:
		var amp := _wave_amp()
		var speed := 2.0 + amp * 7.0
		for p in _p:
			var x: float = p[0]
			var ph: float = p[3]
			var wave := maxf(0.0, sin(x * 0.011 - _time * 4.5))
			var bob := absf(sin(_time * speed + ph)) * (1.5 + amp * 9.0) + wave * amp * 16.0
			var up := (wave > 0.35 and amp > 0.15) or (amp > 0.5 and sin(ph * 3.0 + _time * 5.0) > 0.0) or sin(_time * 1.3 + ph * 3.0) > 0.96
			var sc: float = p[5]
			var w := 44.0 * sc
			var h := 62.8 * sc
			var src := Rect2(int(p[2]) * CELL.x, (1 if up else 0) * CELL.y, CELL.x, CELL.y)
			draw_texture_rect_region(Stadium.TEX_CROWD, Rect2(x - w / 2.0, float(p[1]) - h - bob, w, h), src)
			if p[4] and amp > 0.2:
				_flag(x + 8.0 * sc, float(p[1]) - h - bob + 6.0)
		if amp > 0.4:
			for i in 4:
				var fx := randf() * Game.W
				var fy := Stadium.STAND_TOP + randf() * Stadium.TIERS * Stadium.TIER_H
				draw_circle(Vector2(fx, fy), 5.0, Color(1, 1, 1, 0.95))
				draw_line(Vector2(fx - 11, fy), Vector2(fx + 11, fy), Color(1, 1, 1, 0.7), 2.0)
				draw_line(Vector2(fx, fy - 11), Vector2(fx, fy + 11), Color(1, 1, 1, 0.7), 2.0)

	func _flag(x: float, y: float) -> void:
		draw_line(Vector2(x, y), Vector2(x, y - 46.0), Color("D9D9D9"), 2.5)
		var cols := [Color("FFDF00"), Color("0A3D91"), Color("D7263D")]
		var hs := [10.0, 5.0, 5.0]
		var yy := y - 46.0
		for b in 3:
			var pts := PackedVector2Array()
			for k in 5:
				var u := k / 4.0
				pts.append(Vector2(x + 1.0 + u * 26.0, yy + sin(_time * 9.0 + u * 5.0 + x) * 3.0 * u))
			for k in range(4, -1, -1):
				var u := k / 4.0
				pts.append(Vector2(x + 1.0 + u * 26.0, yy + hs[b] + sin(_time * 9.0 + u * 5.0 + x) * 3.0 * u))
			draw_colored_polygon(pts, cols[b])
			yy += hs[b]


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
	# Cielo con degradado y nubes
	var sky := PackedVector2Array([Vector2(-EXT, -EXT), Vector2(W + EXT, -EXT), Vector2(W + EXT, STAND_TOP + 10), Vector2(-EXT, STAND_TOP + 10)])
	draw_polygon(sky, PackedColorArray([Color("0B3C8C"), Color("0B3C8C"), Color("5BB0F5"), Color("5BB0F5")]))
	for c: Vector2 in [Vector2(180, 24), Vector2(520, 38), Vector2(900, 20), Vector2(1260, 36), Vector2(W - 140, 28)]:
		for k in 3:
			draw_circle(c + Vector2(k * 26 - 26, (k % 2) * 5), 17 - k % 2 * 4, Color(1, 1, 1, 0.55))
	# Gradas con asientos
	for t in TIERS:
		draw_texture_rect(TEX_TIER, Rect2(0, STAND_TOP + t * TIER_H, W, TIER_H), true)
	# Luces: focos con halo y haces de luz
	for fx: float in [70.0, W - 70.0]:
		draw_rect(Rect2(fx - 6, 0, 12, 60), Color("1A2238"))
		draw_rect(Rect2(fx - 42, 4, 84, 44), Color("2B3555"))
		for i in 8:
			draw_circle(Vector2(fx - 28 + (i % 4) * 19, 18 + (i / 4) * 19), 7, Color(1, 0.97, 0.78, 1.0))
		draw_texture_rect(TEX_GLOW, Rect2(fx - 130, -90, 260, 260), false, Color(1, 1, 1, 0.55))
		var dirx := signf(W / 2.0 - fx)
		var b1 := fx + 90.0 * dirx
		var b2 := fx + 190.0 * dirx
		var beam := PackedVector2Array([Vector2(fx - 18, 40), Vector2(fx + 18, 40), Vector2(maxf(b1, b2), 560), Vector2(minf(b1, b2), 560)])
		draw_colored_polygon(beam, Color(1, 0.97, 0.8, 0.06))
	# Vallas publicitarias (textura)
	draw_texture_rect(TEX_BOARD, Rect2(0, BOARD_Y, W, Game.GROUND_Y - BOARD_Y), true)
	# Cesped con textura (se extiende hacia abajo para pantallas altas)
	draw_texture_rect(TEX_GRASS, Rect2(-EXT, Game.GROUND_Y, W + EXT * 2.0, H - Game.GROUND_Y + EXT), true)
	draw_rect(Rect2(-EXT, Game.GROUND_Y, W + EXT * 2.0, 4), Color(1, 1, 1, 0.9))
	draw_rect(Rect2(-EXT, Game.GROUND_Y + 4, W + EXT * 2.0, 10), Color(0, 0, 0, 0.18))
	if show_goals:
		# Marcas de la cancha (la mitad es solo una linea pintada)
		draw_line(Vector2(Game.NET_X, Game.GROUND_Y + 4), Vector2(Game.NET_X, H), Color(1, 1, 1, 0.6), 3.0)
		draw_arc(Vector2(Game.NET_X, Game.GROUND_Y + 50), 64.0, PI, TAU, 40, Color(1, 1, 1, 0.5), 3.0)
		draw_circle(Vector2(Game.NET_X, Game.GROUND_Y + 50), 5.0, Color(1, 1, 1, 0.6))
		var gy := Game.GOAL_TOP - Game.BAR_H
		draw_texture_rect(TEX_GOAL, Rect2(0, gy, 84, 198), false)
		draw_set_transform(Vector2(W, gy), 0.0, Vector2(-1, 1))
		draw_texture_rect(TEX_GOAL, Rect2(0, 0, 84, 198), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Marco del estadio: paneles oscuros fuera de la arena (arriba y a los lados)
	var wall := Color("070C1C")
	draw_rect(Rect2(-EXT, -EXT, W + EXT * 2.0, EXT), wall)
	draw_rect(Rect2(-EXT, -EXT, EXT, H + EXT * 2.0), wall)
	draw_rect(Rect2(W, -EXT, EXT, H + EXT * 2.0), wall)
	for xx: float in [-4.0, W]:
		draw_rect(Rect2(xx, 0, 4, H), Color(1, 0.87, 0, 0.9))
	draw_rect(Rect2(0, -4, W, 4), Color(1, 0.87, 0, 0.9))
