class_name QuizUI
extends Control
## Panel de pregunta (parte superior) del modo English Challenge.
## J1 responde con 1/2/3 (o tocando la opcion), J2 con 8/9/0. La CPU responde sola segun su dificultad.
## Emite `resolved` cuando ambos respondieron o se acaba el tiempo.

signal resolved(correct0: bool, correct1: bool)

const TIME := 12.0
const PANEL_W := 1040.0
const CPU_RIGHT := [0.40, 0.62, 0.85]    # probabilidad de acierto de la CPU: facil / normal / dificil

var active := false
var vs_cpu := true
var difficulty := 1
var q: Dictionary = {}
var answers := [-1, -1]
var _t := 0.0
var _cpu_at := 0.0
var _cpu_pick := 0
var _w := 1280.0

var _panel: Panel
var _head: Label
var _question: Label
var _btns: Array[Button] = []
var _keys: Label
var _bar: ColorRect
var _chips: Array[Label] = [null, null]
var _result: Label
var _why: Label


func setup(w: float, cpu: bool, level: int) -> void:
	_w = w
	vs_cpu = cpu
	difficulty = level
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(w, 400)
	_build()
	visible = false


func _build() -> void:
	var x := (_w - PANEL_W) / 2.0
	_panel = Panel.new()
	_panel.position = Vector2(x, 112)
	_panel.size = Vector2(PANEL_W, 262)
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

	_head = Game.make_label("QUICK QUIZ - MODAL VERBS", 22, Game.C_SKY, 5)
	_head.position = Vector2(0, 8)
	_head.size = Vector2(PANEL_W, 30)
	_panel.add_child(_head)

	_question = Game.make_label("", 32, Color.WHITE, 6)
	_question.position = Vector2(30, 40)
	_question.size = Vector2(PANEL_W - 60, 74)
	_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel.add_child(_question)

	var bw := 310.0
	var gap := 24.0
	var sx := (PANEL_W - (bw * 3.0 + gap * 2.0)) / 2.0
	for i in 3:
		var b := Game.make_button("", Game.C_YELLOW, Game.C_NAVY, 30, Vector2(bw, 64))
		b.position = Vector2(sx + i * (bw + gap), 122)
		b.size = Vector2(bw, 64)
		b.pressed.connect(func(): _answer(0, i))
		if not vs_cpu:
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.add_child(b)
		_btns.append(b)

	_keys = Game.make_label("", 18, Color(1, 1, 1, 0.85), 4)
	_keys.position = Vector2(0, 190)
	_keys.size = Vector2(PANEL_W, 26)
	_panel.add_child(_keys)

	for i in 2:
		var c := Game.make_label("", 20, Game.C_YELLOW, 5)
		c.size = Vector2(500, 28)
		c.position = Vector2(20, 222) if i == 0 else Vector2(PANEL_W - 520, 222)
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT
		_panel.add_child(c)
		_chips[i] = c

	_bar = ColorRect.new()
	_bar.color = Game.C_YELLOW
	_bar.position = Vector2(26, 250)
	_bar.size = Vector2(PANEL_W - 52, 6)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_bar)

	_result = Game.make_label("", 34, Game.C_GREEN, 6)
	_result.position = Vector2(30, 120)
	_result.size = Vector2(PANEL_W - 60, 44)
	_panel.add_child(_result)
	_why = Game.make_label("", 24, Color.WHITE, 5)
	_why.position = Vector2(30, 162)
	_why.size = Vector2(PANEL_W - 60, 80)
	_why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel.add_child(_why)
	_result.visible = false
	_why.visible = false


## Muestra una pregunta nueva.
func ask(question: Dictionary, overtime: bool) -> void:
	q = question
	answers = [-1, -1]
	_t = TIME
	active = true
	visible = true
	modulate.a = 1.0
	_head.text = "EXTRA TIME - GOLDEN GOAL!" if overtime else "QUICK QUIZ - MODAL VERBS"
	_question.text = String(q["q"])
	_result.visible = false
	_why.visible = false
	_question.visible = true
	_keys.visible = true
	_bar.visible = true
	_bar.size.x = PANEL_W - 52
	var opts: Array = q["opts"]
	for i in 3:
		_btns[i].visible = true
		_btns[i].text = ("%d   %s" % [i + 1, opts[i]]) if vs_cpu else String(opts[i])
		_btns[i].modulate = Color.WHITE
	if vs_cpu:
		_keys.text = "Press 1, 2 or 3  -  or click your answer"
		_chips[0].text = "YOU: thinking..."
		_chips[1].text = "CPU: thinking..."
		var right: bool = randf() < float(CPU_RIGHT[clampi(difficulty, 0, 2)])
		var wrong: Array = [0, 1, 2]
		wrong.erase(int(q["correct"]))
		_cpu_pick = int(q["correct"]) if right else int(wrong[randi() % wrong.size()])
		_cpu_at = randf_range(2.5, 7.0)
		if difficulty == 2:
			_cpu_at = randf_range(2.0, 5.0)
	else:
		_keys.text = "Player 1: keys 1 - 2 - 3        Player 2: keys 8 - 9 - 0"
		_chips[0].text = "PLAYER 1: thinking..."
		_chips[1].text = "PLAYER 2: thinking..."
		_cpu_at = 1e9
	for i in 2:
		_chips[i].add_theme_color_override("font_color", Game.C_YELLOW)


func _process(dt: float) -> void:
	if not active:
		return
	for i in 3:
		if Input.is_action_just_pressed("p1_ans%d" % (i + 1)):
			_answer(0, i)
		if not vs_cpu and Input.is_action_just_pressed("p2_ans%d" % (i + 1)):
			_answer(1, i)
	_t -= dt
	_cpu_at -= dt
	if vs_cpu and answers[1] < 0 and _cpu_at <= 0.0:
		_answer(1, _cpu_pick)
	_bar.size.x = maxf(0.0, (PANEL_W - 52) * _t / TIME)
	_bar.color = Game.C_RED if _t < 4.0 else Game.C_YELLOW
	if _t <= 0.0 or (answers[0] >= 0 and answers[1] >= 0):
		_finish()


func _answer(who: int, pick: int) -> void:
	if not active or answers[who] >= 0:
		return
	answers[who] = pick
	Sfx.play("click")
	_chips[who].text = ("%s: ANSWERED!" % _who(who))
	_chips[who].add_theme_color_override("font_color", Game.C_GREEN)


func _who(i: int) -> String:
	if vs_cpu:
		return "YOU" if i == 0 else "CPU"
	return "PLAYER %d" % (i + 1)


func _finish() -> void:
	active = false
	var correct := int(q["correct"])
	for i in 3:
		_btns[i].modulate = Color(0.55, 1.0, 0.6) if i == correct else Color(1, 1, 1, 0.35)
	resolved.emit(answers[0] == correct, answers[1] == correct)


## Muestra la respuesta correcta, la explicacion y que efecto recibio cada jugador.
func show_result(fx_names: Array, goods: Array) -> void:
	_question.visible = false
	_keys.visible = false
	_bar.visible = false
	for b in _btns:
		b.visible = false
	var opts: Array = q["opts"]
	_result.text = "Answer: %s" % String(opts[int(q["correct"])]).to_upper()
	_result.visible = true
	_why.text = String(q["why"])
	_why.visible = true
	for i in 2:
		var ok: bool = goods[i]
		_chips[i].text = "%s: %s" % [_who(i), fx_names[i]]
		_chips[i].add_theme_color_override("font_color", Effects.GOOD_COLOR if ok else Effects.BAD_COLOR)
		_chips[i].scale = Vector2.ONE
	_panel.pivot_offset = _panel.size / 2.0


func hide_panel() -> void:
	active = false
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.25)
	t.tween_callback(func(): visible = false)
