class_name QuizUI
extends Control
## Quiz del modo English Challenge. Arriba sale la pregunta y, en el aire, tres cajas de respuesta (A, B, C) en cada mitad
## de la cancha. Los dos jugadores tienen super salto: se elige una respuesta PATEANDO encima de su caja.
## La CPU camina, salta y patea sola segun su dificultad. Emite `resolved` cuando ambos respondieron o se acaba el tiempo.

signal resolved(correct0: bool, correct1: bool)

const TIME := 14.0
const PANEL_W := 1040.0
const PANEL_H := 104.0
const BOX := Vector2(180, 84)
const BOX_Y := 218.0
const KICK_GRACE := 28.0                  # margen extra alrededor de la caja para que sea facil acertar
const LETTERS := ["A", "B", "C"]
const CPU_RIGHT := [0.40, 0.62, 0.85]     # probabilidad de acierto de la CPU: facil / normal / dificil

var active := false
var vs_cpu := true
var difficulty := 1
var q: Dictionary = {}
var answers := [-1, -1]
var players: Array = []
var _t := 0.0
var _cpu_at := 0.0
var _cpu_pick := 0
var _w := 1280.0

var _panel: Panel
var _head: Label
var _question: Label
var _bar: ColorRect
var _result: Label
var _why: Label
var _chips: Array[Label] = [null, null]
var _boxes: Array = [[], []]               # [jugador][opcion] -> Panel
var _styles: Array = [[], []]
var _rects: Array = [[], []]               # [jugador][opcion] -> Rect2 (coordenadas del mundo)
var _labels: Array = [[], []]


func setup(w: float, cpu: bool, level: int, plist: Array) -> void:
	_w = w
	vs_cpu = cpu
	difficulty = level
	players = plist
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(w, 400)
	_build()
	visible = false


func _build() -> void:
	_panel = Panel.new()
	_panel.position = Vector2((_w - PANEL_W) / 2.0, 108)
	_panel.size = Vector2(PANEL_W, PANEL_H)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.05, 0.14, 0.94)
	sb.set_corner_radius_all(26)
	sb.set_border_width_all(4)
	sb.border_color = Game.C_YELLOW
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_offset = Vector2(0, 6)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	_head = Game.make_label("", 20, Game.C_SKY, 5)
	_head.position = Vector2(0, 6)
	_head.size = Vector2(PANEL_W, 28)
	_panel.add_child(_head)
	_question = Game.make_label("", 32, Color.WHITE, 6)
	_question.position = Vector2(24, 34)
	_question.size = Vector2(PANEL_W - 48, 56)
	_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel.add_child(_question)
	_result = Game.make_label("", 30, Game.C_GREEN, 6)
	_result.position = Vector2(24, 30)
	_result.size = Vector2(PANEL_W - 48, 36)
	_panel.add_child(_result)
	_why = Game.make_label("", 20, Color.WHITE, 4)
	_why.position = Vector2(24, 64)
	_why.size = Vector2(PANEL_W - 48, 30)
	_panel.add_child(_why)
	_bar = ColorRect.new()
	_bar.color = Game.C_YELLOW
	_bar.position = Vector2(26, PANEL_H - 10.0)
	_bar.size = Vector2(PANEL_W - 52, 6)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_bar)

	# Cajas de respuesta: tres por mitad, a la misma altura (en el aire)
	var half := Game.NET_X
	var xs := [half * 0.19, half * 0.5, half * 0.81]
	for i in 2:
		var base := 0.0 if i == 0 else half
		var tint := Color(0.02, 0.38, 0.75, 0.88) if i == 0 else Color(0.72, 0.5, 0.0, 0.88)
		for j in 3:
			var r := Rect2(Vector2(base + xs[j] - BOX.x / 2.0, BOX_Y), BOX)
			var pn := Panel.new()
			pn.position = r.position
			pn.size = BOX
			var st := StyleBoxFlat.new()
			st.bg_color = tint
			st.set_corner_radius_all(22)
			st.set_border_width_all(4)
			st.border_color = Color.WHITE
			st.shadow_color = Color(0, 0, 0, 0.5)
			st.shadow_offset = Vector2(0, 5)
			pn.add_theme_stylebox_override("panel", st)
			pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(pn)
			var lb := Game.make_label("", 30, Color.WHITE, 6)
			lb.set_anchors_preset(Control.PRESET_FULL_RECT)
			pn.add_child(lb)
			_boxes[i].append(pn)
			_styles[i].append(st)
			_rects[i].append(r)
			_labels[i].append(lb)
		var c := Game.make_label("", 24, Game.C_YELLOW, 6)
		c.size = Vector2(half, 32)
		c.position = Vector2(base, BOX_Y + BOX.y + 12.0)
		add_child(c)
		_chips[i] = c


## Muestra una pregunta nueva.
func ask(question: Dictionary, overtime: bool) -> void:
	q = question
	answers = [-1, -1]
	_t = TIME
	active = true
	visible = true
	modulate.a = 1.0
	_head.text = (Game.T("EXTRA TIME - ") if overtime else "") + Game.T("JUMP AND KICK YOUR ANSWER!")
	_question.text = String(q["q"])
	_question.visible = true
	_result.visible = false
	_why.visible = false
	_bar.visible = true
	_bar.size.x = PANEL_W - 52
	var opts: Array = q["opts"]
	for i in 2:
		for j in 3:
			_labels[i][j].text = "%s  %s" % [LETTERS[j], opts[j]]
			_boxes[i][j].modulate = Color.WHITE
			_set_box(i, j, "idle")
		_chips[i].text = "%s: %s" % [_who(i), Game.T("choose!")]
		_chips[i].add_theme_color_override("font_color", Game.C_YELLOW)
	if vs_cpu:
		var right: bool = randf() < float(CPU_RIGHT[clampi(difficulty, 0, 2)])
		var wrong: Array = [0, 1, 2]
		wrong.erase(int(q["correct"]))
		_cpu_pick = int(q["correct"]) if right else int(wrong[randi() % wrong.size()])
		_cpu_at = randf_range(1.5, 4.5) if difficulty < 2 else randf_range(1.0, 3.0)
	else:
		_cpu_at = 1e9


func _process(dt: float) -> void:
	if not active:
		return
	_t -= dt
	_cpu_at -= dt
	for i in 2:
		if answers[i] >= 0 or players.size() < 2:
			continue
		var p: Player = players[i]
		var fp := p.foot_pos()
		for j in 3:
			var near: bool = (_rects[i][j] as Rect2).grow(KICK_GRACE).has_point(fp)
			_set_box(i, j, "hover" if near else "idle")
			if near and p.kick_t >= 0.0 and p.kick_t < 0.26:
				_answer(i, j)
				break
	if vs_cpu and answers[1] < 0 and _cpu_at < -6.0:
		_answer(1, _cpu_pick)          # por si se atasca, responde igual
	_bar.size.x = maxf(0.0, (PANEL_W - 52) * _t / TIME)
	_bar.color = Game.C_RED if _t < 4.0 else Game.C_YELLOW
	if _t <= 0.0 or (answers[0] >= 0 and answers[1] >= 0):
		_finish()


## Controles de la CPU durante la pregunta: camina bajo su respuesta, salta y patea la caja.
func cpu_input(p: Player) -> Dictionary:
	var r := {"move": 0.0, "jump": false, "kick": false}
	if not active or answers[1] >= 0 or _cpu_at > 0.0:
		return r
	var rect: Rect2 = _rects[1][_cpu_pick]
	var dx := rect.get_center().x - p.foot_pos().x
	if absf(dx) > 26.0:
		r["move"] = signf(dx)
	elif p.on_ground:
		r["jump"] = true
	if rect.grow(KICK_GRACE - 6.0).has_point(p.foot_pos()):
		r["kick"] = true
	return r


func _answer(who: int, pick: int) -> void:
	if not active or answers[who] >= 0:
		return
	answers[who] = pick
	Sfx.play("hit", -4.0, 1.3)
	for j in 3:
		_set_box(who, j, "locked" if j == pick else "dim")
	_chips[who].text = "%s: %s" % [_who(who), Game.T("LOCKED IN!")]
	_chips[who].add_theme_color_override("font_color", Game.C_GREEN)


func _set_box(i: int, j: int, state: String) -> void:
	var st: StyleBoxFlat = _styles[i][j]
	var node: Panel = _boxes[i][j]
	if answers[i] >= 0 and state in ["idle", "hover"]:
		return                              # ya respondio: no cambiar su estado
	match state:
		"hover":
			st.border_color = Game.C_YELLOW
			node.modulate = Color(1.25, 1.25, 1.25)
		"locked":
			st.border_color = Game.C_GREEN
			node.modulate = Color(1.3, 1.3, 1.3)
		"dim":
			st.border_color = Color.WHITE
			node.modulate = Color(1, 1, 1, 0.4)
		"good":
			st.border_color = Color.WHITE
			node.modulate = Color(0.5, 1.0, 0.6)
		"bad":
			st.border_color = Color.WHITE
			node.modulate = Color(1, 0.7, 0.7, 0.45)
		_:
			st.border_color = Color.WHITE
			node.modulate = Color.WHITE


func _who(i: int) -> String:
	if vs_cpu:
		return Game.T("YOU") if i == 0 else "CPU"
	return Game.T("PLAYER %d") % (i + 1)


func _finish() -> void:
	active = false
	var correct := int(q["correct"])
	for i in 2:
		for j in 3:
			var st: StyleBoxFlat = _styles[i][j]
			var node: Panel = _boxes[i][j]
			if j == correct:
				st.border_color = Color.WHITE
				node.modulate = Color(0.5, 1.0, 0.6)
			else:
				st.border_color = Color.WHITE
				node.modulate = Color(1, 0.7, 0.7, 0.45)
	resolved.emit(answers[0] == correct, answers[1] == correct)


## Muestra la respuesta correcta, la explicacion y el efecto que recibio cada jugador.
func show_result(fx_names: Array, goods: Array) -> void:
	_question.visible = false
	_bar.visible = false
	var opts: Array = q["opts"]
	_head.text = Game.T("RESULT")
	_result.text = Game.T("ANSWER: %s") % String(opts[int(q["correct"])]).to_upper()
	_result.visible = true
	_why.text = String(q["why"])
	_why.visible = true
	for i in 2:
		var ok: bool = goods[i]
		_chips[i].text = "%s: %s" % [_who(i), fx_names[i]]
		_chips[i].add_theme_color_override("font_color", Effects.GOOD_COLOR if ok else Effects.BAD_COLOR)


func hide_panel() -> void:
	active = false
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.25)
	t.tween_callback(func(): visible = false)
