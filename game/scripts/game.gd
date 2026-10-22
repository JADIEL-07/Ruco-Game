extends Node
## Autoload "Game": constantes del campo, estado global, entradas, transiciones y helpers de UI.

# --- Campo (viewport 1280x720) ---
var W := 1280.0            # ancho del campo: se adapta a la pantalla (1280..1800)
const H := 720.0
const GROUND_Y := 610.0
var NET_X := 640.0         # mitad de la cancha (barrera invisible solo para los jugadores)
const GOAL_W := 140.0
const GOAL_TOP := 385.0
const BAR_H := 12.0
const MATCH_TIME := 90.0
const OVERTIME := 30.0

# --- Colores de marca ---
const C_NAVY := Color("060B19")
const C_YELLOW := Color("FFDF00")
const C_AMBER := Color("F59E0B")
const C_SKY := Color("38BDF8")
const C_BLUE := Color("0284C7")
const C_GREEN := Color("10B981")
const C_RED := Color("EF4444")

var vs_cpu := true
var english_mode := true  # el juego solo tiene el modo English Challenge
var goal_top := [GOAL_TOP, GOAL_TOP]  # altura del larguero por lado (0 = izquierda, 1 = derecha); cambia con efectos
var difficulty := 1       # 0 facil, 1 normal, 2 dificil
const DIFF_NAMES := ["EASY", "NORMAL", "HARD"]
var player_name := "Guest"
var lang := 0             # indice en Translations.LANGS (0 = ingles)

# --- Personajes (agregar mas aqui: id, nombre, rol, frase, cabeza, hacia donde mira la imagen) ---
const CHARACTERS := [
	{"name": "ABELARDO", "role": "CHARACTER", "quote": "Ready to jump onto the pitch.", "head": "res://assets/sprites/head_p1.png", "faces": 1, "principal": false, "figure": "res://assets/sprites/abelardo_full.png"},
	{"name": "PETRO", "role": "MAIN CHARACTER", "quote": "\"Football is also a way to transform realities.\"", "head": "res://assets/sprites/head_p2.png", "faces": -1, "principal": true, "figure": "res://assets/sprites/petro_full.png"},
]
const CLOTH_COLORS := [Color("F5C400"), Color("1D4ED8"), Color("DC2626"), Color("F1F5F9")]
const CLOTH_NAMES := ["yellow", "blue", "red", "white"]
const ACCESSORIES := ["crown", "glasses", "cap"]
var selected := 1          # indice del personaje elegido (Petro por defecto)
var cloth_color := 0
var accessory := 0         # -1 = ninguno
var font: Font = null

var _fade: ColorRect
var _busy := false


func _ready() -> void:
	_load_prefs()
	if ResourceLoader.exists("res://assets/fonts/LuckiestGuy-Regular.ttf"):
		font = load("res://assets/fonts/LuckiestGuy-Regular.ttf")
		# letras que Luckiest Guy no tiene (polaco, turco) salen de una fuente del sistema
		var fb := SystemFont.new()
		fb.font_names = PackedStringArray(["Arial Black", "Arial", "Noto Sans", "DejaVu Sans", "Roboto", "sans-serif"])
		font.fallbacks = [fb]
	_setup_inputs()
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)


## Texto segun el modo: espanol en el juego clasico, ingles en English Challenge.
func L(_es: String, en: String) -> String:
	return T(en)


## Traduce un texto de la interfaz (clave = texto en ingles) al idioma elegido.
func T(en: String) -> String:
	if lang <= 0 or not Translations.T.has(en):
		return en
	return String(Translations.T[en][lang - 1])


func head_poly(ch: int) -> PackedVector2Array:
	return HeadShapes.P1_POLY if ch == 0 else HeadShapes.P2_POLY


func head_size(ch: int) -> Vector2:
	return HeadShapes.P1_SIZE if ch == 0 else HeadShapes.P2_SIZE


func opponent_of(ch: int) -> int:
	return (ch + 1) % CHARACTERS.size()


func save_prefs() -> void:
	var cf := ConfigFile.new()
	cf.set_value("lobby", "selected", selected)
	cf.set_value("lobby", "color", cloth_color)
	cf.set_value("lobby", "accessory", accessory)
	cf.set_value("ui", "lang", lang)
	cf.set_value("audio", "enabled", Sfx.enabled)
	cf.save("user://ruco.cfg")


func _load_prefs() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://ruco.cfg") != OK:
		return
	selected = clampi(int(cf.get_value("lobby", "selected", 1)), 0, CHARACTERS.size() - 1)
	cloth_color = clampi(int(cf.get_value("lobby", "color", 0)), 0, CLOTH_COLORS.size() - 1)
	accessory = clampi(int(cf.get_value("lobby", "accessory", 0)), -1, ACCESSORIES.size() - 1)
	lang = clampi(int(cf.get_value("ui", "lang", 0)), 0, Translations.LANGS.size() - 1)


## Ajusta el ancho del campo a la proporcion de la pantalla para que no queden bandas vacias.
func fit_field(vs: Vector2) -> void:
	var aspect := vs.x / maxf(vs.y, 1.0)
	W = clampf(roundf(H * aspect), 1280.0, 1800.0)
	NET_X = W / 2.0


## Margen seguro (notch, esquinas redondeadas) en unidades del viewport: x = izquierda, y = derecha.
func safe_insets() -> Vector2:
	if not is_mobile():
		return Vector2.ZERO
	var win := Vector2(DisplayServer.window_get_size())
	var safe := DisplayServer.get_display_safe_area()
	if win.x <= 0.0 or safe.size.x <= 0:
		return Vector2.ZERO
	var k := get_viewport().get_visible_rect().size.x / win.x
	return Vector2(maxf(0.0, safe.position.x * k), maxf(0.0, (win.x - safe.end.x) * k))


func is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


# ---------------------------------------------------------------- entradas
func _setup_inputs() -> void:
	_add_action("p1_left", [KEY_A])
	_add_action("p1_right", [KEY_D])
	_add_action("p1_jump", [KEY_W])
	_add_action("p1_kick", [KEY_SPACE, KEY_F])
	_add_action("p2_left", [KEY_LEFT])
	_add_action("p2_right", [KEY_RIGHT])
	_add_action("p2_jump", [KEY_UP])
	_add_action("p2_kick", [KEY_ENTER, KEY_KP_ENTER, KEY_KP_0])
	_add_action("pause", [KEY_ESCAPE, KEY_P])


func _add_action(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)


# ------------------------------------------------------------ transiciones
func go(path: String) -> void:
	if _busy:
		return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_fade, "modulate:a", 1.0, 0.25)
	await t.finished
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	var t2 := create_tween()
	t2.tween_property(_fade, "modulate:a", 0.0, 0.3)
	await t2.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


# ---------------------------------------------------------------- UI helpers
func make_label(text: String, size: int, color: Color = Color.WHITE, outline: int = 8) -> Label:
	var l := Label.new()
	l.text = text
	if font:
		l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", C_NAVY)
	l.add_theme_constant_override("outline_size", outline)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_y", 4)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func make_button(text: String, bg: Color, fg: Color = C_NAVY, size: int = 34, min_size: Vector2 = Vector2(420, 84)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	if font:
		b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", size)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, fg)
	b.add_theme_stylebox_override("normal", _box(bg, 8))
	b.add_theme_stylebox_override("hover", _box(bg.lightened(0.15), 8))
	b.add_theme_stylebox_override("pressed", _box(bg.darkened(0.15), 2))
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	b.mouse_entered.connect(func(): _tween_scale(b, 1.06))
	b.mouse_exited.connect(func(): _tween_scale(b, 1.0))
	b.button_down.connect(func(): _tween_scale(b, 0.95))
	b.button_up.connect(func(): _tween_scale(b, 1.06))
	b.pressed.connect(func(): Sfx.play("click"))
	return b


func _tween_scale(n: Control, s: float) -> void:
	var t := n.create_tween()
	t.tween_property(n, "scale", Vector2(s, s), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _box(color: Color, depth: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(30)
	s.set_border_width_all(4)
	s.border_color = Color.WHITE
	s.shadow_color = Color(0, 0, 0, 0.55)
	s.shadow_size = 1
	s.shadow_offset = Vector2(0, depth)
	s.content_margin_left = 24
	s.content_margin_right = 24
	return s


func pulse(n: CanvasItem, amount: float = 0.04, time: float = 1.2) -> void:
	if n is Control:
		(n as Control).pivot_offset = (n as Control).size / 2.0
	var t := n.create_tween().set_loops()
	t.tween_property(n, "scale", Vector2.ONE * (1.0 + amount), time / 2.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(n, "scale", Vector2.ONE, time / 2.0).set_trans(Tween.TRANS_SINE)
