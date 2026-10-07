class_name TouchButton
extends Control
## Boton tactil multitoque que dispara una accion del InputMap.

var action := ""
var kind := "circle"   # "left", "right", "up", "text"
var caption := ""
var tint := Color("FFDF00")
var _touches := {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var inside := get_global_rect().has_point(event.position)
		if event.pressed and inside:
			_touches[event.index] = true
		elif not event.pressed:
			_touches.erase(event.index)
		_sync()
	elif event is InputEventScreenDrag:
		var inside := get_global_rect().has_point(event.position)
		if inside:
			_touches[event.index] = true
		else:
			_touches.erase(event.index)
		_sync()


func _sync() -> void:
	var down := not _touches.is_empty()
	if down and not Input.is_action_pressed(action):
		Input.action_press(action)
		queue_redraw()
	elif not down and Input.is_action_pressed(action):
		Input.action_release(action)
		queue_redraw()


func _exit_tree() -> void:
	if action != "" and Input.is_action_pressed(action):
		Input.action_release(action)


func _draw() -> void:
	var c := size / 2.0
	var pressed := not _touches.is_empty()
	var r := minf(size.x, size.y) / 2.0 - 4.0
	draw_circle(c, r, Color(0.02, 0.04, 0.1, 0.55 if not pressed else 0.8))
	draw_arc(c, r, 0.0, TAU, 40, Color(1, 1, 1, 0.85), 4.0)
	var col := tint if not pressed else Color.WHITE
	match kind:
		"left":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-26, 0), c + Vector2(18, -30), c + Vector2(18, 30)]), col)
		"right":
			draw_colored_polygon(PackedVector2Array([c + Vector2(26, 0), c + Vector2(-18, -30), c + Vector2(-18, 30)]), col)
		"up":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -28), c + Vector2(-30, 18), c + Vector2(30, 18)]), col)
		_:
			if Game.font:
				draw_string(Game.font, Vector2(0, c.y + 10.0), caption, HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, col)
