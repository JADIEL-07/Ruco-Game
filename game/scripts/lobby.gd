extends Control
## Lobby: menu a la izquierda, personaje al centro, ficha a la derecha y carrusel de personajes abajo.
## Disenado sobre la referencia de 1672x941 y adaptado a cualquier pantalla.

const REF := Vector2(1672, 941)
const SLOTS := 5                      # casillas del carrusel (las que no tienen personaje salen bloqueadas)
const GOLD := Color("FFC400")
const NAVY := Color("050A1C")

var _bg: TextureRect
var _bg_back: TextureRect
var _fades: Array = []
var _fig: TextureRect                 # personaje de cuerpo entero (si existe)
var _bust: TextureRect                # busto (cuando no hay cuerpo entero)
var _scale := 1.0
var _off := Vector2.ZERO
var _t := 0.0

var _name_lbl: Label
var _crown: LobbyIcon
var _pill_lbl: Label
var _quote: Label
var _swatches: Array = []
var _acc_slots: Array = []
var _slots: Array = []
var _diff: Control
var _settings: Control
var _howto_lbl: Label
var _strip: Control


class Slot:
	extends Control
	signal picked(i: int)
	var index := 0
	var tex: Texture2D
	var locked := true
	var selected := false:
		set(v):
			selected = v
			queue_redraw()
	var _hover := false

	func _init() -> void:
		custom_minimum_size = Vector2(104, 98)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_entered.connect(func(): _set_hover(true))
		mouse_exited.connect(func(): _set_hover(false))
		resized.connect(func(): pivot_offset = size / 2.0)

	func _set_hover(v: bool) -> void:
		_hover = v
		if not locked:
			var t := create_tween()
			t.tween_property(self, "scale", Vector2.ONE * (1.07 if v else 1.0), 0.12)
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not locked:
			picked.emit(index)
		elif e is InputEventScreenTouch and e.pressed and not locked:
			picked.emit(index)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(14)
		sb.bg_color = Color(0.06, 0.1, 0.24, 0.95) if not locked else Color(0.03, 0.05, 0.12, 0.85)
		sb.set_border_width_all(5 if selected else 2)
		sb.border_color = Color("FFC400") if selected else (Color("6E8BFF") if _hover else Color("2C468F"))
		if selected:
			sb.shadow_color = Color(1, 0.77, 0, 0.55)
			sb.shadow_size = 14
		draw_style_box(sb, r)
		if locked or tex == null:
			var c := size / 2.0
			draw_rect(Rect2(c + Vector2(-13, -2), Vector2(26, 20)), Color(0.35, 0.45, 0.75, 0.8))
			draw_arc(c + Vector2(0, -2), 9.0, PI, TAU, 14, Color(0.35, 0.45, 0.75, 0.8), 3.5)
			return
		var h := size.y - 12.0
		var w := h * tex.get_width() / tex.get_height()
		draw_texture_rect(tex, Rect2((size.x - w) / 2.0, 6.0, w, h), false)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Game.fit_field(get_viewport_rect().size)
	_build_bg()
	_build_figures()
	_build_left_menu()
	_build_right_panel()
	_build_strip()
	_build_difficulty()
	_build_settings()
	get_viewport().size_changed.connect(_layout)
	_layout()
	for c in Game.CHARACTERS:
		_tex_cache[String(c["head"])] = load(String(c["head"]))
		if String(c["figure"]) != "":
			_tex_cache[String(c["figure"])] = load(String(c["figure"]))
	_select(Game.selected, false)
	_intro()


func _process(dt: float) -> void:
	_t += dt
	var bob := (sin(_t * 1.6) * 5.0 + _slide) * _scale
	var sway := sin(_t * 0.8) * 0.006
	if _fig:
		_fig.position.y = _off.y + bob
		_fig.rotation = sway
	if _bust:
		_bust.position.y = _bust_base_y + bob
		_bust.rotation = sway


var _bust_base_y := 0.0


# ------------------------------------------------------------------ fondo y personaje
func _build_bg() -> void:
	var tex: Texture2D = load("res://assets/sprites/lobby_bg.jpg")
	# fondo de relleno (pantallas mas anchas que 16:9): la misma imagen, ampliada y oscurecida
	_bg_back = TextureRect.new()
	_bg_back.texture = tex
	_bg_back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_back.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_back.modulate = Color(0.42, 0.42, 0.5)
	_bg_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg_back)
	_bg = TextureRect.new()
	_bg.texture = tex
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	for k in 2:
		var g := Gradient.new()
		g.set_color(0, Color(0.02, 0.03, 0.08, 0.0 if k == 0 else 1.0))
		g.set_color(1, Color(0.02, 0.03, 0.08, 1.0 if k == 0 else 0.0))
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill_from = Vector2(0, 0)
		gt.fill_to = Vector2(1, 0)
		var f := TextureRect.new()
		f.texture = gt
		f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		f.stretch_mode = TextureRect.STRETCH_SCALE
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(f)
		_fades.append(f)


func _build_figures() -> void:
	_fig = TextureRect.new()
	_fig.texture = load("res://assets/sprites/petro_full.png")
	_fig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fig.stretch_mode = TextureRect.STRETCH_SCALE
	_fig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fig.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_fig)
	_bust = TextureRect.new()
	_bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bust.stretch_mode = TextureRect.STRETCH_SCALE
	_bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bust.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_bust)


func _layout() -> void:
	var vs := get_viewport_rect().size
	# pantallas anchas: la imagen se ajusta a la altura (se ve completa) y los lados se rellenan; pantallas altas: cubre
	_scale = vs.y / REF.y if vs.x / vs.y >= REF.x / REF.y else maxf(vs.x / REF.x, vs.y / REF.y)
	_off = (vs - REF * _scale) / 2.0
	_bg.position = _off
	_bg.size = REF * _scale
	var fw := 140.0
	_fades[0].position = Vector2(_off.x, _off.y)
	_fades[0].size = Vector2(fw, REF.y * _scale)
	_fades[0].visible = _off.x > 2.0
	_fades[1].position = Vector2(_off.x + REF.x * _scale - fw, _off.y)
	_fades[1].size = Vector2(fw, REF.y * _scale)
	_fades[1].visible = _off.x > 2.0
	# Petro: imagen de 450x760 colocada en (560,0) de la referencia
	_fig.size = Vector2(450, 760) * _scale
	_fig.position = _off + Vector2(560, 0) * _scale
	_fig.pivot_offset = Vector2(_fig.size.x / 2.0, _fig.size.y)
	# busto centrado sobre la tarima
	if _bust.texture:
		var h := 470.0 * _scale
		var w := h * _bust.texture.get_width() / _bust.texture.get_height()
		_bust.size = Vector2(w, h)
		_bust_base_y = _off.y + (640.0 * _scale) - h
		_bust.position = Vector2(_off.x + 790.0 * _scale - w / 2.0, _bust_base_y)
		_bust.pivot_offset = Vector2(w / 2.0, h)


func _show_character(i: int, animate: bool) -> void:
	var data: Dictionary = Game.CHARACTERS[i]
	var has_body: bool = String(data["figure"]) != ""
	var target: Control = _fig if has_body else _bust
	var other: Control = _bust if has_body else _fig
	if _swap_tween:
		_swap_tween.kill()
	if not animate:
		_apply_bust(data, has_body)
		other.visible = false
		target.visible = true
		target.modulate.a = 1.0
		target.scale = Vector2.ONE
		_slide = 0.0
		return
	# 1) el personaje actual sale (se desvanece y baja un poco)
	_swap_tween = create_tween()
	var cur: Control = _fig if _fig.visible else _bust
	_swap_tween.set_parallel(true)
	_swap_tween.tween_property(cur, "modulate:a", 0.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_swap_tween.tween_property(self, "_slide", 18.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_swap_tween.tween_property(cur, "scale", Vector2(0.97, 0.97), 0.16)
	# 2) cambio de imagen
	_swap_tween.chain().tween_callback(func():
		cur.visible = false
		_apply_bust(data, has_body)
		target.visible = true
		target.modulate.a = 0.0
		target.scale = Vector2(0.96, 0.96))
	# 3) el nuevo entra suave (sube, aparece y crece sin rebotes bruscos)
	_swap_tween.chain().set_parallel(true)
	_swap_tween.tween_property(target, "modulate:a", 1.0, 0.32).from(0.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_swap_tween.tween_property(self, "_slide", 0.0, 0.42).from(18.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_swap_tween.tween_property(target, "scale", Vector2.ONE, 0.42).from(Vector2(0.96, 0.96)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


var _swap_tween: Tween
var _slide := 0.0          # desplazamiento vertical extra durante el cambio de personaje
var _tex_cache := {}


func _apply_bust(data: Dictionary, has_body: bool) -> void:
	if has_body:
		var fp := String(data["figure"])
		if not _tex_cache.has(fp):
			_tex_cache[fp] = load(fp)
		_fig.texture = _tex_cache[fp]
		return
	var path := String(data["head"])
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path)
	_bust.texture = _tex_cache[path]
	_bust.flip_h = int(data["faces"]) == -1      # que mire hacia la derecha
	_layout()


# ------------------------------------------------------------------ estilos
func _glass(bg: Color, border: Color, radius: int, bw: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.set_border_width_all(bw)
	s.border_color = border
	s.shadow_color = Color(0, 0, 0, 0.5)
	s.shadow_size = 10
	return s


func _label(text: String, size: int, color: Color, font := true) -> Label:
	var l := Label.new()
	l.text = text
	if font and Game.font:
		l.add_theme_font_override("font", Game.font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# ------------------------------------------------------------------ menu izquierdo
func _menu_button(text: String, icon_kind: String, active: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(212, 52)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE
	if Game.font:
		b.add_theme_font_override("font", Game.font)
	b.add_theme_font_size_override("font_size", 22)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(c, Color.WHITE)
	var normal := _glass(Color(0.03, 0.06, 0.16, 0.92), GOLD, 12, 2)
	var hover := _glass(Color(0.08, 0.16, 0.38, 0.95), GOLD, 12, 3)
	var act := _glass(Color(0.1, 0.32, 0.95, 0.98), Color("FFDF70"), 12, 3)
	for sb in [normal, hover, act]:
		sb.content_margin_left = 66
		sb.shadow_size = 6
	b.add_theme_stylebox_override("normal", act if active else normal)
	b.add_theme_stylebox_override("hover", act if active else hover)
	b.add_theme_stylebox_override("pressed", act)
	var ic := LobbyIcon.new(icon_kind, Color.WHITE, 32)
	ic.position = Vector2(18, 10)
	b.add_child(ic)
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	b.mouse_entered.connect(func(): create_tween().tween_property(b, "scale", Vector2(1.04, 1.04), 0.1))
	b.mouse_exited.connect(func(): create_tween().tween_property(b, "scale", Vector2.ONE, 0.1))
	b.pressed.connect(func(): Sfx.play("click"))
	return b


func _build_left_menu() -> void:
	var ins := Game.safe_insets()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _glass(Color(0.02, 0.04, 0.12, 0.96), Color("1E3A8A"), 18, 2))
	panel.anchor_left = 0.0
	panel.anchor_right = 0.0
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = 26.0 + ins.x
	panel.offset_top = -180.0
	add_child(panel)
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 10)
	panel.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	var play := _menu_button(Game.T("PLAY"), "gamepad", true)
	var chars := _menu_button(Game.T("CHARACTER"), "shirt", false)
	var cfg := _menu_button(Game.T("SETTINGS"), "gear", false)
	var quit := _menu_button(Game.T("EXIT") if not OS.has_feature("web") else Game.T("HOME"), "exit", false)
	for b in [play, chars, cfg, quit]:
		v.add_child(b)
	play.pressed.connect(func(): _diff.visible = true)
	chars.pressed.connect(_pulse_strip)
	cfg.pressed.connect(func(): _settings.visible = true)
	quit.pressed.connect(_on_quit)
	Game.pulse(play, 0.025, 1.4)


func _on_quit() -> void:
	if OS.has_feature("web") or Game.is_mobile():
		Game.go("res://scenes/cover.tscn")
	else:
		get_tree().quit()


func _pulse_strip() -> void:
	_strip.pivot_offset = _strip.size / 2.0
	var t := create_tween()
	t.tween_property(_strip, "scale", Vector2(1.04, 1.06), 0.12)
	t.tween_property(_strip, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)


# ------------------------------------------------------------------ panel derecho
func _build_right_panel() -> void:
	var ins := Game.safe_insets()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _glass(Color(0.02, 0.05, 0.14, 0.96), Color("1E3A8A"), 20, 2))
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_right = -(26.0 + ins.y)
	panel.offset_left = panel.offset_right - 244.0
	panel.offset_top = -165.0
	add_child(panel)
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 16)
	panel.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 9)
	m.add_child(v)

	var head := HBoxContainer.new()
	_name_lbl = _label("PETRO", 34, Color.WHITE)
	_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_name_lbl)
	_crown = LobbyIcon.new("crown", GOLD, 34)
	head.add_child(_crown)
	v.add_child(head)

	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", _glass(Color(0.04, 0.07, 0.17, 0.9), GOLD, 10, 2))
	_pill_lbl = _label(Game.T("MAIN CHARACTER"), 13, Color("FFDF70"))
	_pill_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var pm := MarginContainer.new()
	pm.add_theme_constant_override("margin_top", 4)
	pm.add_theme_constant_override("margin_bottom", 4)
	pm.add_child(_pill_lbl)
	pill.add_child(pm)
	v.add_child(pill)

	_quote = _label("", 15, Color(0.88, 0.92, 1.0), false)
	_quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quote.custom_minimum_size = Vector2(0, 70)
	v.add_child(_quote)
	v.add_child(_sep())

	v.add_child(_label(Game.T("KIT COLOR"), 16, GOLD))
	var sw := HBoxContainer.new()
	sw.add_theme_constant_override("separation", 12)
	for i in Game.CLOTH_COLORS.size():
		var s := _make_swatch(i)
		sw.add_child(s)
		_swatches.append(s)
	v.add_child(sw)
	v.add_child(_sep())

	v.add_child(_label(Game.T("ACCESSORY"), 16, GOLD))
	var acc := HBoxContainer.new()
	acc.add_theme_constant_override("separation", 10)
	for i in Game.ACCESSORIES.size():
		var a := _make_acc(i)
		acc.add_child(a)
		_acc_slots.append(a)
	v.add_child(acc)
	_refresh_options()


func _sep() -> Control:
	var s := ColorRect.new()
	s.color = Color(0.2, 0.35, 0.8, 0.5)
	s.custom_minimum_size = Vector2(0, 2)
	return s


func _make_swatch(i: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(42, 42)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.draw.connect(func():
		var ctr := c.size / 2.0
		var sel := Game.cloth_color == i
		c.draw_circle(ctr, 18.0, Game.CLOTH_COLORS[i])
		c.draw_arc(ctr, 18.0, 0.0, TAU, 28, Color(1, 1, 1, 0.55), 2.0)
		if sel:
			c.draw_arc(ctr, 21.0, 0.0, TAU, 32, Color("FFC400"), 3.5))
	c.gui_input.connect(func(e: InputEvent):
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			Game.cloth_color = i
			Game.save_prefs()
			Sfx.play("click")
			_refresh_options())
	return c


func _make_acc(i: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(60, 58)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	var ic := LobbyIcon.new(Game.ACCESSORIES[i], Color("FFC400") if i == 0 else Color(0.8, 0.85, 1.0), 38)
	ic.position = Vector2(11, 10)
	c.add_child(ic)
	c.draw.connect(func():
		var sel := Game.accessory == i
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(12)
		sb.bg_color = Color(0.05, 0.09, 0.22, 0.95)
		sb.set_border_width_all(3 if sel else 2)
		sb.border_color = Color("FFC400") if sel else Color("3B4F8F")
		c.draw_style_box(sb, Rect2(Vector2.ZERO, c.size)))
	c.gui_input.connect(func(e: InputEvent):
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			Game.accessory = -1 if Game.accessory == i else i
			Game.save_prefs()
			Sfx.play("click")
			_refresh_options())
	return c


func _refresh_options() -> void:
	for s in _swatches:
		s.queue_redraw()
	for a in _acc_slots:
		a.queue_redraw()


# ------------------------------------------------------------------ carrusel
func _build_strip() -> void:
	_strip = PanelContainer.new()
	_strip.add_theme_stylebox_override("panel", _glass(Color(0.02, 0.05, 0.14, 0.95), Color("2D4FB3"), 24, 2))
	_strip.anchor_left = 0.5
	_strip.anchor_right = 0.5
	_strip.anchor_top = 1.0
	_strip.anchor_bottom = 1.0
	_strip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_strip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_strip.offset_bottom = -26.0
	add_child(_strip)
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 12)
	_strip.add_child(m)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	m.add_child(h)
	h.add_child(_arrow("left", -1))
	for i in SLOTS:
		var s := Slot.new()
		s.index = i
		if i < Game.CHARACTERS.size():
			s.locked = false
			s.tex = load(Game.CHARACTERS[i]["head"])
		s.picked.connect(func(idx: int): _select(idx, true))
		h.add_child(s)
		_slots.append(s)
	h.add_child(_arrow("right", 1))


func _arrow(kind: String, step: int) -> Control:
	var b := Button.new()
	b.custom_minimum_size = Vector2(52, 98)
	b.focus_mode = Control.FOCUS_NONE
	var n := _glass(Color(0.03, 0.06, 0.16, 0.9), Color("2D4FB3"), 14, 2)
	var hv := _glass(Color(0.1, 0.2, 0.5, 0.95), Color("FFC400"), 14, 3)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("pressed", hv)
	var ic := LobbyIcon.new(kind, Color.WHITE, 40)
	ic.position = Vector2(6, 29)
	b.add_child(ic)
	b.pressed.connect(func():
		Sfx.play("click")
		_select(posmod(Game.selected + step, Game.CHARACTERS.size()), true))
	return b


# ------------------------------------------------------------------ seleccion
func _select(i: int, animate: bool) -> void:
	i = clampi(i, 0, Game.CHARACTERS.size() - 1)
	if animate and i == Game.selected and _fig.visible != _bust.visible:
		return
	Game.selected = i
	Game.save_prefs()
	var d: Dictionary = Game.CHARACTERS[i]
	_name_lbl.text = String(d["name"])
	_pill_lbl.text = Game.T(String(d["role"]))
	_quote.text = Game.T(String(d["quote"]))
	_crown.visible = bool(d["principal"])
	for s in _slots:
		s.selected = (s.index == i)
	_show_character(i, animate)
	if animate:
		Sfx.play("hit", -8.0, 1.4)


func _intro() -> void:
	for n in [_strip]:
		n.modulate.a = 0.0
		create_tween().tween_property(n, "modulate:a", 1.0, 0.5).set_delay(0.2)


# ------------------------------------------------------------------ overlays
func _overlay(title: String) -> Array:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.visible = false
	add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.82)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	root.add_child(box)
	box.add_child(Game.make_label(title, 56, Game.C_YELLOW, 10))
	return [root, box]


func _wrap(b: Control) -> CenterContainer:
	var w := CenterContainer.new()
	w.add_child(b)
	return w


func _build_difficulty() -> void:
	var r := _overlay(Game.T("BOT DIFFICULTY"))
	_diff = r[0]
	var box: VBoxContainer = r[1]
	box.add_child(Game.make_label(Game.T("Choose your opponent"), 26, Color.WHITE, 5))
	var defs := [
		["EASY", "Slow to react and misses often", Game.C_GREEN, 0],
		["NORMAL", "A fair match", Game.C_YELLOW, 1],
		["HARD", "Fast, accurate and ruthless", Game.C_RED, 2],
	]
	for d in defs:
		var b := Game.make_button(Game.T(d[0]), d[2], Game.C_NAVY if int(d[3]) < 2 else Color.WHITE, 38, Vector2(440, 74))
		var lvl: int = d[3]
		b.pressed.connect(func(): _start(true, lvl))
		box.add_child(_wrap(b))
		box.add_child(Game.make_label(Game.T(d[1]), 20, Color(1, 1, 1, 0.85), 4))
	if not Game.is_mobile():
		var two := Game.make_button(Game.T("2 PLAYERS (PC)"), Game.C_SKY, Game.C_NAVY, 28, Vector2(440, 64))
		two.pressed.connect(func(): _start(false, 1))
		box.add_child(_wrap(two))
	var back := Game.make_button(Game.T("BACK"), Game.C_BLUE, Color.WHITE, 26, Vector2(300, 56))
	back.pressed.connect(func(): _diff.visible = false)
	box.add_child(_wrap(back))


func _start(vs_cpu: bool, level: int) -> void:
	Game.vs_cpu = vs_cpu
	Game.difficulty = level
	Sfx.play("whistle")
	Game.go("res://scenes/match.tscn")


func _build_settings() -> void:
	var r := _overlay(Game.T("SETTINGS"))
	_settings = r[0]
	var box: VBoxContainer = r[1]
	var snd := Game.make_button(Game.T("SOUND: ON") if Sfx.enabled else Game.T("SOUND: OFF"), Game.C_GREEN, Game.C_NAVY, 30, Vector2(400, 66))
	snd.pressed.connect(func():
		Sfx.enabled = not Sfx.enabled
		snd.text = Game.T("SOUND: ON") if Sfx.enabled else Game.T("SOUND: OFF")
		Game.save_prefs())
	box.add_child(_wrap(snd))
	var lp := LangPicker.new()
	lp.changed.connect(func(): Game.go("res://scenes/lobby.tscn"))
	box.add_child(_wrap(lp))
	var how := Game.make_button(Game.T("HOW TO PLAY"), Game.C_SKY, Game.C_NAVY, 30, Vector2(400, 66))
	how.pressed.connect(func(): _howto_lbl.visible = not _howto_lbl.visible)
	box.add_child(_wrap(how))
	_howto_lbl = Game.make_label(Game.T("HOWTO") if Game.lang > 0 else "Before each kick-off a modal-verb question appears: super jump and kick the box
with your answer. Right = power-up, wrong = penalty.
Hit the ball with your HEAD and kick with your FOOT; score in the rival goal.
Matches last 90 seconds; a draw goes to 30 seconds of golden-goal extra time.

P1: A / D move, W jump, SPACE kick   |   P2: arrows and ENTER
Mobile: on-screen buttons   |   Pause: ESC", 20, Color.WHITE, 4)
	_howto_lbl.visible = false
	box.add_child(_howto_lbl)
	var back := Game.make_button(Game.T("BACK"), Game.C_BLUE, Color.WHITE, 26, Vector2(300, 56))
	back.pressed.connect(func(): _settings.visible = false)
	box.add_child(_wrap(back))
