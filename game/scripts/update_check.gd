class_name UpdateCheck
extends Control
## Barra de actualizacion: consulta release.json en la web y, si hay una version mas nueva,
## muestra "A new update is available" con el boton UPDATE (abre la descarga de esta plataforma).
## En la version web no hace nada: la pagina siempre carga la ultima version.

const RELEASE_URL := "https://ruco.newonline.digital/downloads/release.json"
const SITE_URL := "https://ruco.newonline.digital/"

var _http: HTTPRequest
var _bar: PanelContainer
var _label: Label
var _download_url := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if OS.has_feature("web"):
		return
	_http = HTTPRequest.new()
	_http.timeout = 8.0
	add_child(_http)
	_http.request_completed.connect(_on_done)
	_http.request(RELEASE_URL + "?t=%d" % Time.get_unix_time_from_system())


func current_version() -> String:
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
	_show_bar(remote)


func _show_bar(remote: String) -> void:
	_bar = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.05, 0.16, 0.95)
	sb.set_corner_radius_all(18)
	sb.set_border_width_all(3)
	sb.border_color = Game.C_YELLOW
	sb.content_margin_left = 22
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	_bar.add_theme_stylebox_override("panel", sb)
	var top := CenterContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 18.0
	top.offset_bottom = 90.0
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	top.add_child(_bar)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	_bar.add_child(h)
	_label = Game.make_label("A new update is available!  v%s → v%s" % [current_version(), remote], 24, Color.WHITE, 5)
	h.add_child(_label)
	var upd := Game.make_button("UPDATE", Game.C_YELLOW, Game.C_NAVY, 24, Vector2(170, 52))
	upd.pressed.connect(func(): OS.shell_open(_download_url))
	h.add_child(upd)
	var later := Game.make_button("LATER", Game.C_BLUE, Color.WHITE, 20, Vector2(120, 52))
	later.pressed.connect(func(): top.queue_free())
	h.add_child(later)

	_bar.modulate.a = 0.0
	create_tween().tween_property(_bar, "modulate:a", 1.0, 0.4)
	Game.pulse(upd, 0.05, 1.0)
