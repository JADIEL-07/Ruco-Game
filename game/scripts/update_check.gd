class_name UpdateCheck
extends Control
## Ventana "NEW UPDATE!" (replica del arte de referencia). Consulta release.json en la web y,
## si hay una version mas nueva, muestra la ventana a pantalla completa con UPDATE / LATER / X.
## UPDATE abre la descarga de esta plataforma. En la version web no hace nada (siempre esta al dia).
## La ventana se disena en coordenadas de la referencia (1672x941) y se escala junta.

const RELEASE_URL := "https://ruco.newonline.digital/downloads/release.json"
const SITE_URL := "https://ruco.newonline.digital/"
const REF := Vector2(1672, 941)
const PANEL := Rect2(418, 185, 837, 577)

var _http: HTTPRequest
var _download_url := ""
var _bg: TextureRect
var _stage: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 20
	if OS.has_feature("web"):
		return
	var force := OS.get_environment("RUCO_FAKE_UPDATE")       # solo para pruebas
	if force != "":
		_download_url = SITE_URL + "downloads/RucoGame-Setup.exe"
		show_window(force)
		return
	_http = HTTPRequest.new()
	_http.timeout = 8.0
	add_child(_http)
	_http.request_completed.connect(_on_done)
	_http.request(RELEASE_URL + "?t=%d" % Time.get_unix_time_from_system())


static func current_version() -> String:
	return String(ProjectSettings.get_setting("application/config/version", "0.0.0"))


static func is_newer(remote: String, local: String) -> bool:
	var r := remote.split(".")
	var l := local.split(".")
	for i in maxi(r.size(), l.size()):
		var a := int(r[i]) if i < r.size() else 0
		var b := int(l[i]) if i < l.size() else 0
		if a != b:
			return a > b
	return false


func _platform_key() -> String:
	if OS.has_feature("android"):
		return "android"
	if OS.has_feature("linuxbsd"):
		return "linux"
	return "windows"


func _on_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		return
	var data = JSON.parse_string(body.get_string_from_utf8())
	if typeof(data) != TYPE_DICTIONARY or not data.has("version"):
		return
	var remote := String(data["version"])
	if not is_newer(remote, current_version()):
		return
	var file := ""
	if data.has("files") and data["files"].has(_platform_key()):
		file = String(data["files"][_platform_key()].get("file", ""))
	_download_url = SITE_URL + file if file != "" else SITE_URL + "#descargas"
	show_window(remote)


## Construye y muestra la ventana.
func show_window(remote: String) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_bg = TextureRect.new()
	_bg.texture = load("res://assets/sprites/update_bg.jpg")
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	_stage = Control.new()
	_stage.size = REF
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	var win := UpdateWindow.new()
	win.position = PANEL.position
	win.size = PANEL.size
	win.from_v = current_version()
	win.to_v = remote
	_stage.add_child(win)
	win.build()
	win.update_pressed.connect(func(): _start_update(win))
	win.closed.connect(_close)
	get_viewport().size_changed.connect(_layout)
	_layout()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)
	win.pivot_offset = PANEL.size / 2.0
	win.scale = Vector2(0.85, 0.85)
	create_tween().tween_property(win, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Descarga la actualizacion segun el dispositivo:
## - Windows: baja el instalador dentro del juego (con progreso), lo abre y cierra el juego.
## - Android: abre el enlace directo del APK (el sistema lo descarga y pide instalarlo).
## - Linux: abre el enlace directo del paquete .tar.gz.
func _start_update(win: UpdateWindow) -> void:
	if _download_url == "":
		return
	if _platform_key() != "windows":
		OS.shell_open(_download_url)
		win.set_status(Game.T("DOWNLOADING..."))
		return
	var dest := OS.get_cache_dir().path_join("RucoGame-Setup.exe")
	var dl := HTTPRequest.new()
	dl.download_file = dest
	dl.use_threads = true
	add_child(dl)
	win.set_busy(true)
	var tick := func():
		var total := dl.get_body_size()
		if total > 0:
			win.set_status(Game.T("DOWNLOADING %d%%") % int(100.0 * dl.get_downloaded_bytes() / total))
	var timer := Timer.new()
	timer.wait_time = 0.2
	timer.autostart = true
	timer.timeout.connect(tick)
	add_child(timer)
	dl.request_completed.connect(func(result: int, code: int, _h: PackedStringArray, _b: PackedByteArray):
		timer.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code != 200:
			win.set_busy(false)
			win.set_status(Game.T("UPDATE"))
			OS.shell_open(_download_url)      # plan B: descarga desde el navegador
			return
		win.set_status(Game.T("INSTALLING..."))
		OS.shell_open(dest)
		await get_tree().create_timer(1.0).timeout
		get_tree().quit())
	dl.request(_download_url)


func _layout() -> void:
	var vs := get_viewport_rect().size
	var s := maxf(vs.x / REF.x, vs.y / REF.y)
	var off := (vs - REF * s) / 2.0
	# si al cubrir la pantalla la ventana quedaria cortada, se reduce para que quepa entera
	var fit := minf((vs.x - 24.0) / PANEL.size.x, (vs.y - 24.0) / PANEL.size.y)
	if s > fit:
		s = fit
		off = vs / 2.0 - (PANEL.position + PANEL.size / 2.0) * s
	_bg.position = (vs - REF * maxf(vs.x / REF.x, vs.y / REF.y)) / 2.0
	_bg.size = REF * maxf(vs.x / REF.x, vs.y / REF.y)
	_stage.position = off
	_stage.scale = Vector2(s, s)


func _close() -> void:
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.25)
	t.tween_callback(queue_free)


class UpdateWindow:
	extends Control
	signal update_pressed
	signal closed
	var from_v := ""
	var to_v := ""
	var _ball: Texture2D
	var _upd: Button

	func set_status(t: String) -> void:
		if _upd:
			_upd.text = t
			_upd.add_theme_font_size_override("font_size", 40 if t.length() <= 10 else 28)

	func set_busy(b: bool) -> void:
		if _upd:
			_upd.disabled = b

	func build() -> void:
		_ball = load("res://assets/sprites/ball.png")
		var gold := Color("FFD21F")
		var mega := LobbyIcon.new("megaphone", gold, 104)
		mega.position = Vector2(42, 70)
		mega.rotation = deg_to_rad(-12)
		add_child(mega)
		var t1 := _title(Game.T("NEW"), 60, Color.WHITE)
		t1.position = Vector2(176, 24)
		t1.rotation = deg_to_rad(-5)
		add_child(t1)
		var t2 := _title(Game.T("UPDATE!"), 84, gold)
		t2.position = Vector2(166, 74)
		t2.rotation = deg_to_rad(-5)
		add_child(t2)
		var crown := LobbyIcon.new("crown", gold, 64)
		crown.position = Vector2(672, 40)
		add_child(crown)
		var close := Button.new()
		close.flat = true
		close.focus_mode = Control.FOCUS_NONE
		close.position = Vector2(770, 16)
		close.size = Vector2(50, 50)
		var ci := LobbyIcon.new("close", Color.WHITE, 30)
		ci.position = Vector2(10, 10)
		close.add_child(ci)
		close.pressed.connect(func():
			Sfx.play("click")
			closed.emit())
		add_child(close)
		var desc := RichTextLabel.new()
		desc.bbcode_enabled = true
		desc.fit_content = true
		desc.scroll_active = false
		desc.position = Vector2(46, 172)
		desc.size = Vector2(520, 70)
		desc.add_theme_font_size_override("normal_font_size", 22)
		desc.add_theme_font_size_override("bold_font_size", 22)
		desc.add_theme_color_override("default_color", Color(0.8, 0.83, 0.9))
		desc.text = Game.T("UPDATE_DESC") if Game.lang > 0 else "We've improved the game experience with\n[b][color=white]new features, fixes[/color][/b] and more content."
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(desc)
		var wn := _title(Game.T("WHAT'S NEW"), 32, gold)
		wn.position = Vector2(46, 250)
		wn.rotation = deg_to_rad(-2)
		add_child(wn)
		var items := [["gamepad", "New game\nmodes"], ["gear", "Performance\nboosts"], ["bug", "Bug\nfixes"], ["gift", "Special\nrewards"]]
		for i in items.size():
			var x := 46.0 + i * 196.0
			var ic := LobbyIcon.new(items[i][0], gold, 44)
			ic.position = Vector2(x, 306)
			add_child(ic)
			var l := Label.new()
			l.text = Game.T(items[i][1])
			l.position = Vector2(x + 54, 300)
			l.add_theme_font_size_override("font_size", 19)
			l.add_theme_color_override("font_color", Color(0.9, 0.92, 0.97))
			add_child(l)
		var v1 := _title("v" + from_v, 44, Color.WHITE)
		v1.position = Vector2(236, 382)
		add_child(v1)
		var arrow := _title(">>", 38, gold)
		arrow.position = Vector2(392, 386)
		add_child(arrow)
		var v2 := _title("v" + to_v, 44, gold)
		v2.position = Vector2(452, 382)
		add_child(v2)
		var upd := _button(Game.T("UPDATE"), gold, Color("0A0D18"), Vector2(44, 472), Vector2(386, 82), "download")
		upd.pressed.connect(func(): update_pressed.emit())
		_upd = upd
		add_child(upd)
		Game.pulse(upd, 0.03, 1.2)
		var later := _button(Game.T("LATER"), Color("1E8BFF"), Color.WHITE, Vector2(466, 476), Vector2(318, 74), "")
		later.pressed.connect(func(): closed.emit())
		add_child(later)

	func _title(text: String, sz: int, color: Color) -> Label:
		var l := Label.new()
		l.text = text
		if Game.font:
			l.add_theme_font_override("font", Game.font)
		l.add_theme_font_size_override("font_size", sz)
		l.add_theme_color_override("font_color", color)
		l.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07))
		l.add_theme_constant_override("outline_size", 8)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return l

	func _button(text: String, bg: Color, fg: Color, pos: Vector2, sz: Vector2, icon: String) -> Button:
		var b := Button.new()
		b.text = text
		b.focus_mode = Control.FOCUS_NONE
		b.position = pos
		b.size = sz
		b.pivot_offset = sz / 2.0
		if Game.font:
			b.add_theme_font_override("font", Game.font)
		b.add_theme_font_size_override("font_size", 40)
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
			b.add_theme_color_override(c, fg)
		for st in ["normal", "hover", "pressed", "disabled"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = bg if st == "normal" else (bg.lightened(0.12) if st == "hover" else bg.darkened(0.12))
			sb.set_corner_radius_all(14)
			sb.skew = Vector2(-0.08, 0)
			sb.set_border_width_all(3)
			sb.border_color = bg.lightened(0.35)
			sb.shadow_color = Color(0, 0, 0, 0.5)
			sb.shadow_size = 8
			if icon != "":
				sb.content_margin_left = 60
			b.add_theme_stylebox_override(st, sb)
		if icon != "":
			var ic := LobbyIcon.new(icon, fg, 44)
			ic.position = Vector2(54, (sz.y - 44) / 2.0)
			b.add_child(ic)
		b.pressed.connect(func(): Sfx.play("click"))
		return b

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var gold := Color("FFC400")
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.03, 0.04, 0.08, 0.97)
		sb.set_corner_radius_all(6)
		sb.set_border_width_all(5)
		sb.border_color = gold
		sb.shadow_color = Color(1, 0.77, 0, 0.35)
		sb.shadow_size = 18
		draw_style_box(sb, r)
		# trazos de pintura en las esquinas
		draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(70, 0), Vector2(0, 110)]), gold)
		draw_colored_polygon(PackedVector2Array([Vector2(size.x, size.y), Vector2(size.x - 80, size.y), Vector2(size.x, size.y - 120)]), gold)
		draw_colored_polygon(PackedVector2Array([Vector2(size.x, 120), Vector2(size.x - 10, 160), Vector2(size.x, 170)]), gold)
		# subrayado del titulo
		draw_colored_polygon(PackedVector2Array([Vector2(166, 160), Vector2(574, 128), Vector2(578, 136), Vector2(172, 168)]), gold)
		# rafaga detras del balon
		var c := Vector2(700, 166)
		for k in 9:
			var a := deg_to_rad(150 + k * 9)
			draw_line(c + Vector2.from_angle(a) * 70.0, c + Vector2.from_angle(a) * (150.0 + (k % 3) * 25.0), Color("1E6BFF") if k % 2 == 0 else gold, 8.0 - (k % 3) * 2.0)
		if _ball:
			draw_texture_rect(_ball, Rect2(c - Vector2(78, 78), Vector2(156, 156)), false)
		draw_line(Vector2(250, 276), Vector2(530, 268), gold, 3.0)
		for i in 3:
			var x := 230.0 + i * 196.0
			draw_line(Vector2(x, 306), Vector2(x, 352), Color(1, 1, 1, 0.18), 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(190, 378), Vector2(650, 370), Vector2(640, 442), Vector2(180, 448)]), Color(0.1, 0.16, 0.28, 0.92))
