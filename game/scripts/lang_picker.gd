class_name LangPicker
extends HBoxContainer
## Selector de idioma para los ajustes: "< IDIOMA: Español >". Guarda la eleccion y avisa con `changed`
## (la pantalla se recarga para mostrar los textos en el nuevo idioma).

signal changed

var _label: Label


func _init() -> void:
	add_theme_constant_override("separation", 10)
	alignment = BoxContainer.ALIGNMENT_CENTER


func _ready() -> void:
	var prev := Game.make_button("<", Game.C_YELLOW, Game.C_NAVY, 30, Vector2(66, 66))
	var next := Game.make_button(">", Game.C_YELLOW, Game.C_NAVY, 30, Vector2(66, 66))
	_label = Game.make_label("", 26, Color.WHITE, 5)
	_label.custom_minimum_size = Vector2(380, 66)
	var title := Game.make_label(Game.T("LANGUAGE"), 22, Game.C_YELLOW, 5)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", -6)
	col.add_child(title)
	col.add_child(_label)
	add_child(prev)
	add_child(col)
	add_child(next)
	prev.pressed.connect(func(): _step(-1))
	next.pressed.connect(func(): _step(1))
	_refresh()


func _step(d: int) -> void:
	Game.lang = posmod(Game.lang + d, Translations.LANGS.size())
	Game.save_prefs()
	_refresh()
	changed.emit()


func _refresh() -> void:
	_label.text = Translations.NAMES[Game.lang]
