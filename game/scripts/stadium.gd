class_name Stadium
extends Node2D
## Estadio basado en la imagen de referencia (arena_bg.jpg): gradas, pancartas, vallas y cesped.
## Encima se dibujan las porterias de neon (azul a la izquierda, amarilla a la derecha) y efectos vivos:
## flashes de camaras, destellos de focos y pulso de luz cuando hay gol.
## Las texturas se precargan (preload): cargarlas dentro de _draw las deja en blanco.

const EXT := 700.0
const IMG := Vector2(1590, 715)
const TEX_ARENA: Texture2D = preload("res://assets/sprites/arena_bg.jpg")
const TEX_GRASS: Texture2D = preload("res://assets/sprites/grass.png")
const TEX_GOAL_L: Texture2D = preload("res://assets/sprites/goal_blue.png")
const TEX_GOAL_R: Texture2D = preload("res://assets/sprites/goal_yellow.png")

var show_goals := true
var cheer := 0.0:
	set(v):
		cheer = v
		if _fx:
			_fx.cheer = v

var _fx: Fx
var _rect := Rect2()     # donde se dibuja la imagen de la arena


class Fx:
	extends Node2D
	## Efectos animados sobre las gradas (se redibuja ~20 veces por segundo).
	var cheer := 0.0
	var rect := Rect2()
	var _time := 0.0
	var _acc := 0.0
	var _flashes: Array = []   # [pos, vida]

	func _process(dt: float) -> void:
		cheer = maxf(0.0, cheer - dt * 0.45)
		_time += dt
		_acc += dt
		if _acc >= 0.05:
			var step := _acc
			_acc = 0.0
			var i := _flashes.size() - 1
			while i >= 0:
				_flashes[i][1] = float(_flashes[i][1]) - step
				if float(_flashes[i][1]) <= 0.0:
					_flashes.remove_at(i)
				i -= 1
			var rate := 0.05 + cheer * 0.9          # probabilidad de nuevo flash por paso
			if randf() < rate:
				for k in (1 + int(cheer * 3.0)):
					_flashes.append([Vector2(rect.position.x + randf() * rect.size.x, rect.position.y + rect.size.y * randf_range(0.14, 0.58)), randf_range(0.1, 0.22)])
			queue_redraw()

	func _draw() -> void:
		# pulso de luz en las gradas tras un gol
		if cheer > 0.02:
			draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, rect.size.y * 0.62), Color(1.0, 0.92, 0.55, 0.16 * cheer * (0.6 + 0.4 * sin(_time * 14.0))))
		for f in _flashes:
			var p: Vector2 = f[0]
			var a := clampf(float(f[1]) / 0.12, 0.0, 1.0)
			draw_circle(p, 4.5, Color(1, 1, 1, a))
			draw_line(p + Vector2(-11, 0), p + Vector2(11, 0), Color(1, 1, 1, a * 0.7), 2.0)
			draw_line(p + Vector2(0, -11), p + Vector2(0, 11), Color(1, 1, 1, a * 0.7), 2.0)


func _ready() -> void:
	z_index = -10
	_compute_rect()
	_fx = Fx.new()
	_fx.cheer = cheer
	_fx.rect = _rect
	_fx.z_index = 1
	add_child(_fx)
	queue_redraw()


## Ajusta la imagen a la arena: llena la altura (se puede estrechar hasta un 12 %) o, si la pantalla es mas ancha, la escala.
func _compute_rect() -> void:
	var W := Game.W
	var H := Game.H
	var base_w := IMG.x * H / IMG.y            # ancho a la altura de la arena
	if W >= base_w:
		var h := IMG.y * W / IMG.x
		_rect = Rect2(0, H - h, W, h)
	else:
		var w := maxf(W, base_w * 0.88)
		_rect = Rect2((W - w) / 2.0, 0, w, H)


func _draw() -> void:
	var W := Game.W
	var H := Game.H
	# Extension para pantallas altas: cesped abajo y techo oscuro arriba
	draw_rect(Rect2(-EXT, -EXT, W + EXT * 2.0, EXT + H + EXT), Color("070C1C"))
	draw_texture_rect(TEX_GRASS, Rect2(-EXT, _rect.end.y - 4, W + EXT * 2.0, EXT), true, Color(0.75, 0.75, 0.75))
	draw_texture_rect(TEX_ARENA, _rect, false)
	if show_goals:
		# La textura (124x204) tiene la boca de 110 px de ancho y 197 px de alto; se escala al tamano real de la porteria.
		var sx := Game.GOAL_W / 110.0
		var sy := (Game.GROUND_Y - Game.GOAL_TOP + Game.BAR_H) / 197.0
		var tw := 124.0 * sx
		for side in 2:
			var top: float = float(Game.goal_top[side]) - Game.BAR_H - 1.0
			var th := 204.0 * sy + (Game.GOAL_TOP - float(Game.goal_top[side])) * 1.035
			if side == 0:
				draw_texture_rect(TEX_GOAL_L, Rect2(5, top, tw, th), false)
			else:
				draw_set_transform(Vector2(W - 5.0, top), 0.0, Vector2(-1, 1))
				draw_texture_rect(TEX_GOAL_R, Rect2(0, 0, tw, th), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Marco del estadio: paneles oscuros fuera de la arena (lados y arriba)
	var wall := Color("070C1C")
	draw_rect(Rect2(-EXT, -EXT, W + EXT * 2.0, EXT), wall)
	draw_rect(Rect2(-EXT, -EXT, EXT, H + EXT * 2.0), wall)
	draw_rect(Rect2(W, -EXT, EXT, H + EXT * 2.0), wall)
	for xx: float in [-4.0, W]:
		draw_rect(Rect2(xx, 0, 4, H), Color(1, 0.87, 0, 0.9))
	draw_rect(Rect2(0, -4, W, 4), Color(1, 0.87, 0, 0.9))
