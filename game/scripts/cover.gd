extends Control
## Portada: imagen oficial + boton "Iniciar como invitado".

var _bg: TextureRect
var _btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	clip_contents = true

	var back := ColorRect.new()
	back.color = Game.C_NAVY
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)

	_bg = TextureRect.new()
	_bg.texture = load("res://assets/sprites/cover.jpg")
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	_bg.resized.connect(func(): _bg.pivot_offset = _bg.size / 2.0)
	_bg.pivot_offset = Vector2(Game.W, Game.H) / 2.0

	# Zoom lento tipo "Ken Burns"
	var kb := create_tween().set_loops()
	kb.tween_property(_bg, "scale", Vector2(1.05, 1.05), 7.0).set_trans(Tween.TRANS_SINE)
	kb.tween_property(_bg, "scale", Vector2.ONE, 7.0).set_trans(Tween.TRANS_SINE)

	# Degradado inferior para que el boton se lea
	var grad := Gradient.new()
	grad.set_color(0, Color(0.02, 0.04, 0.1, 0.0))
	grad.set_color(1, Color(0.02, 0.04, 0.1, 0.85))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	var shade := TextureRect.new()
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.anchor_top = 0.55
	shade.anchor_right = 1.0
	shade.anchor_bottom = 1.0
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var conf := Confetti.new()
	conf.ambient = true
	add_child(conf)

	_btn = Game.make_button("PLAY AS GUEST", Game.C_YELLOW, Game.C_NAVY, 40, Vector2(640, 100))
	_btn.anchor_left = 0.5
	_btn.anchor_right = 0.5
	_btn.anchor_top = 1.0
	_btn.anchor_bottom = 1.0
	_btn.offset_left = -320
	_btn.offset_right = 320
	_btn.offset_top = -170
	_btn.offset_bottom = -70
	add_child(_btn)
	_btn.pressed.connect(_on_start)

	var hint := Game.make_label("No sign-up • Free • 90 seconds of glory", 22, Color.WHITE, 6)
	hint.anchor_left = 0.0
	hint.anchor_right = 1.0
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_top = -56
	hint.offset_bottom = -16
	add_child(hint)

	# Entrada animada del boton
	_btn.modulate.a = 0.0
	_btn.scale = Vector2(0.6, 0.6)
	var t := create_tween().set_parallel(true)
	t.tween_property(_btn, "modulate:a", 1.0, 0.5).set_delay(0.4)
	t.tween_property(_btn, "scale", Vector2.ONE, 0.6).set_delay(0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.chain().tween_callback(func(): Game.pulse(_btn, 0.04, 1.1))


func _enter_tree() -> void:
	# Aviso de actualizacion (Windows, Android y Linux)
	call_deferred("add_child", UpdateCheck.new())


func _on_start() -> void:
	Game.player_name = "Guest"
	Sfx.play("whistle")
	Game.go("res://scenes/lobby.tscn")
