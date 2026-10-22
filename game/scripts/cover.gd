extends Control
## Pantalla de ingreso (replica del arte de referencia): fondo, version, ajustes y "PLAY AS GUEST".
## Si hay una version nueva, encima aparece la ventana de actualizacion (UpdateCheck).
## Los elementos se colocan en coordenadas de la imagen de referencia (1672x941) y se escalan juntos.

const REF := Vector2(1672, 941)

var _bg: TextureRect
var _stage: Control          # contenedor en coordenadas de la referencia
var _btn: Button
var _settings: Control
var _howto: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	clip_contents = true

	var back := ColorRect.new()
	back.color = Game.C_NAVY
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)

	_bg = TextureRect.new()
	_bg.texture = load("res://assets/sprites/login_bg.jpg")
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)

	var conf := Confetti.new()
	conf.ambient = true
	add_child(conf)

	_stage = Control.new()
	_stage.size = REF
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_build_guest_button()
	_build_corner_ui()
	_build_settings()

	get_viewport().size_changed.connect(_layout)
	_layout()

	# Aviso de actualizacion (Windows, Android y Linux)
	var upd := UpdateCheck.new()
	add_child(upd)


func _layout() -> void:
	var vs := get_viewport_rect().size
	var s := maxf(vs.x / REF.x, vs.y / REF.y)
	var off := (vs - REF * s) / 2.0
	_bg.position = off
	_bg.size = REF * s
	_stage.position = off
	_stage.scale = Vector2(s, s)


# ------------------------------------------------------------------ boton principal
func _build_guest_button() -> void:
	# consola oscura detras del boton (ocupa la zona de los botones de la referencia)
	var pad := Panel.new()
	pad.position = Vector2(470, 660)
	pad.size = Vector2(732, 190)
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.02, 0.03, 0.07, 0.82)
	ps.set_corner_radius_all(22)
	ps.set_border_width_all(2)
	ps.border_color = Color(1, 0.8, 0.1, 0.55)
	ps.shadow_color = Color(0, 0, 0, 0.55)
	ps.shadow_size = 24
	pad.add_theme_stylebox_override("panel", ps)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(pad)
	var hint := Label.new()
	hint.text = Game.T("No sign-up  •  Free  •  90 seconds of glory")
	hint.position = Vector2(470, 800)
	hint.size = Vector2(732, 36)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 22)
	hint.add_theme_color_override("font_color", Color(0.85, 0.88, 0.95))
	_stage.add_child(hint)
	_btn = Button.new()
	_btn.text = Game.T("PLAY AS GUEST")
	_btn.focus_mode = Control.FOCUS_NONE
	_btn.position = Vector2(540, 686)
	_btn.size = Vector2(592, 100)
	_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	if Game.font:
		_btn.add_theme_font_override("font", Game.font)
	_btn.add_theme_font_size_override("font_size", 40)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		_btn.add_theme_color_override(c, Color.WHITE)
	var mk := func(bg: Color, border: Color) -> StyleBoxFlat:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.set_corner_radius_all(12)
		sb.set_border_width_all(3)
		sb.border_color = border
		sb.shadow_color = Color(0, 0, 0, 0.55)
		sb.shadow_size = 12
		sb.content_margin_left = 70
		return sb
	_btn.add_theme_stylebox_override("normal", mk.call(Color(0.05, 0.06, 0.1, 0.94), Color(0.55, 0.6, 0.7)))
	_btn.add_theme_stylebox_override("hover", mk.call(Color(0.1, 0.12, 0.2, 0.96), Game.C_YELLOW))
	_btn.add_theme_stylebox_override("pressed", mk.call(Color(0.02, 0.03, 0.06, 1.0), Game.C_YELLOW))
	var ic := LobbyIcon.new("person", Color.WHITE, 46)
	ic.position = Vector2(56, 24)
	_btn.add_child(ic)
	_stage.add_child(_btn)
	_btn.pivot_offset = _btn.size / 2.0
	_btn.pressed.connect(_on_start)
	_btn.pressed.connect(func(): Sfx.play("click"))
	_btn.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(_btn, "modulate:a", 1.0, 0.5).set_delay(0.3)
	t.tween_callback(func(): Game.pulse(_btn, 0.03, 1.3))


# ------------------------------------------------------------------ esquinas: version y ajustes
func _build_corner_ui() -> void:
	var ver := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.03, 0.08, 0.8)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	ver.add_theme_stylebox_override("panel", sb)
	var vl := Label.new()
	vl.text = "v" + String(ProjectSettings.get_setting("application/config/version", "0.0.0"))
	vl.add_theme_font_size_override("font_size", 20)
	ver.add_child(vl)
	ver.position = Vector2(14, 12)
	add_child(ver)

	var gear := Button.new()
	gear.focus_mode = Control.FOCUS_NONE
	gear.anchor_left = 1.0
	gear.anchor_right = 1.0
	gear.offset_left = -84.0
	gear.offset_right = -16.0
	gear.offset_top = 12.0
	gear.offset_bottom = 80.0
	var gs := StyleBoxFlat.new()
	gs.bg_color = Color(0.03, 0.04, 0.09, 0.9)
	gs.set_corner_radius_all(40)
	gear.add_theme_stylebox_override("normal", gs)
	var gh := gs.duplicate()
	gh.bg_color = Color(0.12, 0.15, 0.3, 0.95)
	gear.add_theme_stylebox_override("hover", gh)
	gear.add_theme_stylebox_override("pressed", gh)
	var gi := LobbyIcon.new("gear", Color.WHITE, 40)
	gi.position = Vector2(14, 14)
	gear.add_child(gi)
	gear.pressed.connect(func():
		Sfx.play("click")
		_settings.visible = true)
	add_child(gear)


func _build_settings() -> void:
	_settings = Control.new()
	_settings.set_anchors_preset(Control.PRESET_FULL_RECT)
	_settings.visible = false
	_settings.z_index = 10
	add_child(_settings)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.82)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_settings.add_child(shade)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	_settings.add_child(box)
	box.add_child(Game.make_label(Game.T("SETTINGS"), 56, Game.C_YELLOW, 10))
	var snd := Game.make_button(Game.T("SOUND: ON") if Sfx.enabled else Game.T("SOUND: OFF"), Game.C_GREEN, Game.C_NAVY, 30, Vector2(400, 66))
	snd.pressed.connect(func():
		Sfx.enabled = not Sfx.enabled
		snd.text = Game.T("SOUND: ON") if Sfx.enabled else Game.T("SOUND: OFF")
		Game.save_prefs())
	box.add_child(_center(snd))
	var lp := LangPicker.new()
	lp.changed.connect(func(): Game.go("res://scenes/cover.tscn"))
	box.add_child(_center(lp))
	var how := Game.make_button(Game.T("HOW TO PLAY"), Game.C_SKY, Game.C_NAVY, 30, Vector2(400, 66))
	how.pressed.connect(func(): _howto.visible = not _howto.visible)
	box.add_child(_center(how))
	_howto = Game.make_label(Game.T("HOWTO") if Game.lang > 0 else "Before each kick-off a modal-verb question appears: super jump and kick the box\nwith your answer. Right = power-up, wrong = penalty.\nHit the ball with your HEAD and kick with your FOOT; score in the rival goal.\nMatches last 90 seconds; a draw goes to 30 seconds of golden-goal extra time.\n\nP1: A / D move, W jump, SPACE kick   |   P2: arrows and ENTER\nMobile: on-screen buttons   |   Pause: ESC", 20, Color.WHITE, 4)
	_howto.visible = false
	box.add_child(_howto)
	var back := Game.make_button(Game.T("BACK"), Game.C_BLUE, Color.WHITE, 26, Vector2(300, 56))
	back.pressed.connect(func(): _settings.visible = false)
	box.add_child(_center(back))


func _center(c: Control) -> CenterContainer:
	var w := CenterContainer.new()
	w.add_child(c)
	return w


func _on_start() -> void:
	Game.player_name = Game.T("Guest")
	Sfx.play("whistle")
	Game.go("res://scenes/lobby.tscn")
