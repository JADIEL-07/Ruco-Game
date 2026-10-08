extends Control
## Menu principal.

var _howto: Control
var _diff: Control
var _stadium: Stadium


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Game.fit_field(get_viewport_rect().size)

	_stadium = Stadium.new()
	_stadium.show_goals = false
	add_child(_stadium)
	_stadium.cheer = 0.35
	get_viewport().size_changed.connect(_layout)
	_layout()

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.04, 0.1, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var conf := Confetti.new()
	conf.ambient = true
	add_child(conf)

	var icon := TextureRect.new()
	icon.texture = load("res://assets/sprites/icon_512.png")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(150, 150)

	var title := Game.make_label("RUCO GAME", 96, Game.C_YELLOW, 14)
	var hello := Game.make_label("Hola, %s" % Game.player_name, 30, Game.C_SKY, 6)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 14)
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(col)
	col.add_child(icon)
	col.add_child(title)
	col.add_child(hello)

	var b_play := Game.make_button("JUGAR", Game.C_YELLOW, Game.C_NAVY, 46, Vector2(460, 96))
	var b_two := Game.make_button("2 JUGADORES (PC)", Game.C_SKY, Game.C_NAVY, 30, Vector2(460, 76))
	var b_how := Game.make_button("COMO JUGAR", Game.C_GREEN, Game.C_NAVY, 30, Vector2(460, 76))
	var b_quit := Game.make_button("SALIR", Game.C_RED, Color.WHITE, 30, Vector2(460, 76))
	var buttons: Array[Button] = [b_play]
	if not Game.is_mobile():
		buttons.append(b_two)
	buttons.append(b_how)
	if not OS.has_feature("web"):
		buttons.append(b_quit)
	for b in buttons:
		var wrap := CenterContainer.new()
		wrap.add_child(b)
		col.add_child(wrap)

	b_play.pressed.connect(func(): _diff.visible = true)
	b_two.pressed.connect(func(): _start(false))
	b_how.pressed.connect(func(): _howto.visible = true)
	b_quit.pressed.connect(func(): get_tree().quit())

	Game.pulse(b_play, 0.035, 1.2)
	_build_howto()
	_build_difficulty()

	# Entrada escalonada
	var i := 0
	for n in col.get_children():
		n.modulate.a = 0.0
		var t := create_tween()
		t.tween_property(n, "modulate:a", 1.0, 0.35).set_delay(0.08 * i)
		i += 1
	title.resized.connect(func(): title.pivot_offset = title.size / 2.0)
	var tt := create_tween().set_loops()
	tt.tween_property(title, "rotation_degrees", 1.5, 1.4).set_trans(Tween.TRANS_SINE)
	tt.tween_property(title, "rotation_degrees", -1.5, 1.4).set_trans(Tween.TRANS_SINE)


func _layout() -> void:
	var vs := get_viewport_rect().size
	_stadium.position = ((vs - Vector2(Game.W, Game.H)) / 2.0).floor()


func _start(vs_cpu: bool, level: int = 1) -> void:
	Game.vs_cpu = vs_cpu
	Game.difficulty = level
	Sfx.play("whistle")
	Game.go("res://scenes/match.tscn")


func _build_howto() -> void:
	_howto = Control.new()
	_howto.set_anchors_preset(Control.PRESET_FULL_RECT)
	_howto.visible = false
	add_child(_howto)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.82)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_howto.add_child(shade)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	_howto.add_child(box)
	box.add_child(Game.make_label("COMO JUGAR", 64, Game.C_YELLOW, 10))
	var lines := [
		"Golpea el balon con tu CABEZA y patea con tu PIE.",
		"Cada uno juega en su mitad: no se puede cruzar la red.",
		"Mete el balon en la porteria rival. El partido dura 90 segundos.",
		"Si hay empate: prorroga de 30 segundos a gol de oro.",
		"",
		"JUGADOR 1:  A / D mover  -  W saltar  -  ESPACIO patear",
		"JUGADOR 2:  Flechas mover/saltar  -  ENTER patear",
		"CELULAR: botones en pantalla.   PAUSA: ESC",
	]
	for l in lines:
		box.add_child(Game.make_label(l, 26, Color.WHITE, 5))
	var ok := Game.make_button("ENTENDIDO", Game.C_YELLOW, Game.C_NAVY, 34, Vector2(320, 76))
	var wrap := CenterContainer.new()
	wrap.add_child(ok)
	box.add_child(wrap)
	ok.pressed.connect(func(): _howto.visible = false)


func _build_difficulty() -> void:
	_diff = Control.new()
	_diff.set_anchors_preset(Control.PRESET_FULL_RECT)
	_diff.visible = false
	add_child(_diff)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.82)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_diff.add_child(shade)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	_diff.add_child(box)
	box.add_child(Game.make_label("DIFICULTAD DEL BOT", 60, Game.C_YELLOW, 10))
	box.add_child(Game.make_label("Elige a tu rival", 28, Color.WHITE, 5))
	var defs := [
		["FACIL", "Reacciona lento y falla seguido", Game.C_GREEN, 0],
		["NORMAL", "Un rival parejo", Game.C_YELLOW, 1],
		["DIFICIL", "Rapido, preciso y sin piedad", Game.C_RED, 2],
	]
	for d in defs:
		var b := Game.make_button(d[0], d[2], Game.C_NAVY if d[3] < 2 else Color.WHITE, 40, Vector2(460, 84))
		var lvl: int = d[3]
		b.pressed.connect(func(): _start(true, lvl))
		var wrap := CenterContainer.new()
		wrap.add_child(b)
		box.add_child(wrap)
		box.add_child(Game.make_label(d[1], 22, Color(1, 1, 1, 0.85), 4))
	var back := Game.make_button("VOLVER", Game.C_SKY, Game.C_NAVY, 30, Vector2(320, 70))
	back.pressed.connect(func(): _diff.visible = false)
	var bw := CenterContainer.new()
	bw.add_child(back)
	box.add_child(bw)
