extends Control
## Partido 1 vs 1: 90 segundos, porterias en los extremos. La mitad de la cancha es una barrera invisible
## que solo detiene a los jugadores (el balon pasa libremente).

enum State { COUNTDOWN, PLAY, GOAL, OVER, QUIZ, RESULT }

const SUBSTEPS := 4
const QUIZ_JUMP := 1.55

var state := State.COUNTDOWN
var time_left := Game.MATCH_TIME
var overtime := false
var over_after_goal := false
var score := [0, 0]
var shake := 0.0
var _cd := 3.0
var _cd_last := 4
var _goal_t := 0.0
var _banner_t := 0.0
var _hit_cd := 0.0
var _ai: AIBrain
var _last_scorer := 0
var _arena_off := Vector2.ZERO
var quiz: QuizUI
var lbl_fx: Array[Label] = [null, null]
var pause_btn: Button
var _qr_t := 0.0

var world: Node2D
var hud: Control
var stadium: Stadium
var ball: Ball
var players: Array[Player] = []
var confetti: Confetti

var lbl_time: Label
var lbl_score: Array[Label] = [null, null]
var banner: Label
var sub_banner: Label
var pause_ui: Control
var over_ui: Control
var over_title: Label
var over_sub: Label
var _paused_ui := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Game.fit_field(get_viewport_rect().size)
	_build_world()
	_build_hud()
	_build_overlays()
	if Game.is_mobile():
		_build_touch()
	if Game.english_mode:
		_build_quiz()
	if Game.vs_cpu:
		_ai = AIBrain.new(Game.difficulty)
		players[1].kick_mult = float(_ai.cfg["power"])
	get_viewport().size_changed.connect(_layout)
	_layout()
	_kickoff(randi() % 2)


## Centra la arena de 1280x720 en cualquier tamano/proporcion de pantalla.
func _layout() -> void:
	var vs := get_viewport_rect().size
	_arena_off = ((vs - Vector2(Game.W, Game.H)) / 2.0).floor()
	hud.position = _arena_off


# ------------------------------------------------------------------ construccion
func _build_world() -> void:
	world = Node2D.new()
	add_child(world)

	stadium = Stadium.new()
	world.add_child(stadium)

	ball = Ball.new()
	ball.bounced.connect(_on_ball_bounced)
	world.add_child(ball)

	for i in 2:
		var p := Player.new()
		if i == 0:
			p.setup(0, Game.selected, Game.cloth_color, Game.accessory)
		else:
			p.setup(1, Game.opponent_of(Game.selected), 1 if Game.cloth_color == 0 else 0, -1)
		p.landed.connect(func(): Sfx.play("bounce", -8.0, 1.3))
		p.kicked.connect(func(): Sfx.play("kick", -3.0, randf_range(0.95, 1.1)))
		world.add_child(p)
		players.append(p)
	players[0].tag = Game.L("TU", "YOU") if Game.vs_cpu else "P1"
	players[1].tag = "CPU" if Game.vs_cpu else "P2"

	confetti = Confetti.new()
	confetti.z_index = 20
	world.add_child(confetti)


func _panel(pos: Vector2, sz: Vector2, color: Color) -> Panel:
	var pn := Panel.new()
	pn.position = pos
	pn.size = sz
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(24)
	sb.set_border_width_all(4)
	sb.border_color = Color.WHITE
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_offset = Vector2(0, 5)
	pn.add_theme_stylebox_override("panel", sb)
	pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pn


func _build_hud() -> void:
	var topbar := TextureRect.new()
	var tg := Gradient.new()
	tg.set_color(0, Color(0.01, 0.03, 0.1, 0.82))
	tg.set_color(1, Color(0.01, 0.03, 0.1, 0.0))
	var tgt := GradientTexture2D.new()
	tgt.gradient = tg
	tgt.fill_from = Vector2(0, 0)
	tgt.fill_to = Vector2(0, 1)
	topbar.texture = tgt
	topbar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	topbar.stretch_mode = TextureRect.STRETCH_SCALE
	topbar.anchor_right = 1.0
	topbar.offset_bottom = 150.0
	topbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(topbar)
	hud = Control.new()
	hud.size = Vector2(Game.W, Game.H)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)

	var ins := Game.safe_insets()
	var cx := Game.W / 2.0
	var names := [Game.T(Game.player_name) if Game.vs_cpu else Game.L("Jugador 1", "Player 1"), "CPU" if Game.vs_cpu else Game.L("Jugador 2", "Player 2")]
	if Game.vs_cpu:
		names[1] = "CPU - %s" % Game.T(Game.DIFF_NAMES[Game.difficulty])
	for i in 2:
		var left := i == 0
		var x := 24.0 + ins.x if left else Game.W - 24.0 - ins.y - 84.0
		var face := TextureRect.new()
		face.texture = players[i].head_tex
		face.flip_h = players[i].flip
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(84, 84)
		face.position = Vector2(x, 14)
		face.size = Vector2(84, 84)
		hud.add_child(face)
		var nm := Game.make_label(String(names[i]).to_upper(), 26, players[i].ring_color, 6)
		nm.position = Vector2(x + 94.0, 30) if left else Vector2(x - 304.0, 30)
		nm.size = Vector2(300, 50)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_RIGHT
		hud.add_child(nm)
		if Game.english_mode:
			var fx := Game.make_label("", 24, Effects.GOOD_COLOR, 6)
			fx.position = Vector2(x + 94.0, 78) if left else Vector2(x - 404.0, 78)
			fx.size = Vector2(400, 34)
			fx.horizontal_alignment = nm.horizontal_alignment
			hud.add_child(fx)
			lbl_fx[i] = fx

	var pl := _panel(Vector2(cx - 200.0, 12), Vector2(120, 84), Color(0.01, 0.2, 0.4, 0.9))
	var pt := _panel(Vector2(cx - 70.0, 8), Vector2(140, 92), Color(0.02, 0.04, 0.1, 0.92))
	var pr := _panel(Vector2(cx + 80.0, 12), Vector2(120, 84), Color(0.4, 0.3, 0.0, 0.9))
	hud.add_child(pl)
	hud.add_child(pt)
	hud.add_child(pr)

	lbl_score[0] = Game.make_label("0", 64, Color.WHITE, 8)
	lbl_score[0].set_anchors_preset(Control.PRESET_FULL_RECT)
	pl.add_child(lbl_score[0])
	lbl_score[1] = Game.make_label("0", 64, Color.WHITE, 8)
	lbl_score[1].set_anchors_preset(Control.PRESET_FULL_RECT)
	pr.add_child(lbl_score[1])
	lbl_time = Game.make_label("90", 66, Game.C_YELLOW, 8)
	lbl_time.set_anchors_preset(Control.PRESET_FULL_RECT)
	pt.add_child(lbl_time)

	banner = Game.make_label("", 150, Game.C_YELLOW, 18)
	banner.position = Vector2(0, 190)
	banner.size = Vector2(Game.W, 190)
	banner.pivot_offset = Vector2(Game.W / 2.0, 95)
	banner.modulate.a = 0.0
	hud.add_child(banner)
	sub_banner = Game.make_label("", 44, Color.WHITE, 8)
	sub_banner.position = Vector2(0, 370)
	sub_banner.size = Vector2(Game.W, 70)
	sub_banner.modulate.a = 0.0
	hud.add_child(sub_banner)

	var pb := Game.make_button("II", Game.C_SKY, Game.C_NAVY, 34, Vector2(78, 66))
	pb.position = Vector2(Game.W / 2.0 - 39.0, 110)
	pb.pressed.connect(_toggle_pause)
	hud.add_child(pb)
	pause_btn = pb

	var watcher := Node.new()
	watcher.set_script(load("res://scripts/pause_watcher.gd"))
	add_child(watcher)
	watcher.connect("toggled", _toggle_pause)


func _build_overlays() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 50
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)

	# Pausa
	pause_ui = Control.new()
	pause_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_ui.visible = false
	layer.add_child(pause_ui)
	var sh := ColorRect.new()
	sh.color = Color(0, 0, 0, 0.7)
	sh.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_ui.add_child(sh)
	var pv := VBoxContainer.new()
	pv.set_anchors_preset(Control.PRESET_FULL_RECT)
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.add_theme_constant_override("separation", 18)
	pause_ui.add_child(pv)
	pv.add_child(Game.make_label(Game.L("PAUSA", "PAUSE"), 96, Game.C_YELLOW, 14))
	var b1 := Game.make_button(Game.L("REANUDAR", "RESUME"), Game.C_YELLOW, Game.C_NAVY, 40, Vector2(440, 90))
	var b2 := Game.make_button(Game.L("SALIR AL MENU", "EXIT TO MENU"), Game.C_RED, Color.WHITE, 34, Vector2(440, 80))
	for b in [b1, b2]:
		var w := CenterContainer.new()
		w.add_child(b)
		pv.add_child(w)
	b1.pressed.connect(_toggle_pause)
	b2.pressed.connect(_to_menu)

	# Fin del partido
	over_ui = Control.new()
	over_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	over_ui.visible = false
	layer.add_child(over_ui)
	var sh2 := ColorRect.new()
	sh2.color = Color(0, 0, 0, 0.72)
	sh2.set_anchors_preset(Control.PRESET_FULL_RECT)
	over_ui.add_child(sh2)
	var ov := VBoxContainer.new()
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.alignment = BoxContainer.ALIGNMENT_CENTER
	ov.add_theme_constant_override("separation", 16)
	over_ui.add_child(ov)
	ov.add_child(Game.make_label(Game.L("FIN DEL PARTIDO", "FULL TIME"), 40, Game.C_SKY, 8))
	over_title = Game.make_label("", 96, Game.C_YELLOW, 14)
	ov.add_child(over_title)
	over_sub = Game.make_label("", 64, Color.WHITE, 10)
	ov.add_child(over_sub)
	var b3 := Game.make_button(Game.L("REVANCHA", "REMATCH"), Game.C_YELLOW, Game.C_NAVY, 40, Vector2(440, 90))
	var b4 := Game.make_button(Game.T("MENU"), Game.C_SKY, Game.C_NAVY, 34, Vector2(440, 80))
	for b in [b3, b4]:
		var w2 := CenterContainer.new()
		w2.add_child(b)
		ov.add_child(w2)
	b3.pressed.connect(func(): Game.go("res://scenes/match.tscn"))
	b4.pressed.connect(_to_menu)


func _build_touch() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	# izquierda: mover | derecha: saltar y patear (pegados a los bordes de la pantalla, sea cual sea su tamano)
	var defs := [
		["p1_left", "left", "", true, 24.0],
		["p1_right", "right", "", true, 164.0],
		["p1_jump", "text", Game.T("JUMP"), false, 164.0],
		["p1_kick", "text", Game.T("KICK"), false, 24.0],
	]
	var ins := Game.safe_insets()
	for d in defs:
		var tb := TouchButton.new()
		tb.action = d[0]
		tb.kind = d[1]
		tb.caption = d[2]
		tb.tint = Game.C_YELLOW if d[1] == "text" else Game.C_SKY
		layer.add_child(tb)
		var on_left: bool = d[3]
		var off: float = float(d[4]) + (ins.x if on_left else ins.y)
		tb.anchor_top = 1.0
		tb.anchor_bottom = 1.0
		tb.anchor_left = 0.0 if on_left else 1.0
		tb.anchor_right = tb.anchor_left
		tb.offset_top = -150.0
		tb.offset_bottom = -20.0
		if on_left:
			tb.offset_left = off
			tb.offset_right = off + 130.0
		else:
			tb.offset_right = -off
			tb.offset_left = -off - 130.0


# ------------------------------------------------------------------ flujo
func _kickoff(side: int) -> void:
	if Game.english_mode:
		_clear_effects()
	for p in players:
		p.reset_pos()
	var x := Game.NET_X + (-210.0 if side == 0 else 210.0)
	ball.reset(Vector2(x, 230.0))
	ball.frozen = true
	if Game.english_mode:
		state = State.QUIZ
		pause_btn.visible = false
		for p in players:
			p.jump_mult = QUIZ_JUMP          # super salto para alcanzar las respuestas en el aire
		quiz.ask(QuizData.next_question(), overtime)
		return
	state = State.COUNTDOWN
	_cd = 3.0
	_cd_last = 4
	if overtime:
		_show_banner(Game.L("PRORROGA", "EXTRA TIME"), Game.L("Gol de oro", "Golden goal"), Game.C_RED, 1.6)


# ------------------------------------------------------------------ English Challenge
func _build_quiz() -> void:
	quiz = QuizUI.new()
	quiz.setup(Game.W, Game.vs_cpu, Game.difficulty, players)
	quiz.resolved.connect(_on_quiz_resolved)
	hud.add_child(quiz)


## Quita todas las ventajas/desventajas (se llama en cada saque, o sea despues de cualquier gol).
func _clear_effects() -> void:
	for i in 2:
		players[i].clear_modifiers()
		lbl_fx[i].text = ""
	Game.goal_top = [Game.GOAL_TOP, Game.GOAL_TOP]
	stadium.queue_redraw()


func _on_quiz_resolved(c0: bool, c1: bool) -> void:
	var oks := [c0, c1]
	var fx_names := ["", ""]
	for p in players:
		p.jump_mult = 1.0
	for i in 2:
		var id := Effects.pick(oks[i])
		_apply_effect(i, id)
		fx_names[i] = Game.T(String(Effects.NAMES[id]))
		lbl_fx[i].text = fx_names[i]
		lbl_fx[i].add_theme_color_override("font_color", Effects.GOOD_COLOR if oks[i] else Effects.BAD_COLOR)
	for p in players:
		p.reset_pos()
	stadium.queue_redraw()
	quiz.show_result(fx_names, oks)
	Sfx.play("whistle" if (c0 or c1) else "bounce", -2.0)
	state = State.RESULT
	_qr_t = 3.2


func _apply_effect(i: int, id: String) -> void:
	var p := players[i]
	var o := players[1 - i]
	match id:
		"x2": p.goal_mult = 2
		"x3": p.goal_mult = 3
		"speed": p.speed_mult = 1.45
		"jump": p.jump_mult = 1.3
		"kick": p.kick_buff = 1.6
		"big": p.set_size_mult(1.35)
		"ice": o.freeze_start = 2.0
		"smallgoal": Game.goal_top[i] = Game.GOAL_TOP + 70.0   # el jugador i defiende la porteria i
		"small": p.set_size_mult(0.7)
		"slow": p.speed_mult = 0.6
		"biggoal": Game.goal_top[i] = Game.GOAL_TOP - 100.0
		"floaty": p.grav_mult = 0.5
		"weak": p.kick_buff = 0.55
		"lowjump": p.jump_mult = 0.7


func _begin_countdown() -> void:
	quiz.hide_panel()
	pause_btn.visible = true
	state = State.COUNTDOWN
	_cd = 3.0
	_cd_last = 4


func _show_banner(text: String, sub: String, color: Color, time: float) -> void:
	banner.text = text
	banner.add_theme_color_override("font_color", color)
	sub_banner.text = sub
	_banner_t = time
	banner.modulate.a = 1.0
	sub_banner.modulate.a = 1.0 if sub != "" else 0.0
	banner.scale = Vector2(1.6, 1.6)
	var t := create_tween()
	t.tween_property(banner, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _toggle_pause() -> void:
	if state == State.OVER:
		return
	_paused_ui = not _paused_ui
	get_tree().paused = _paused_ui
	pause_ui.visible = _paused_ui


func _to_menu() -> void:
	get_tree().paused = false
	Game.go("res://scenes/lobby.tscn")


# ------------------------------------------------------------------ bucle
func _read_input(i: int) -> Dictionary:
	var pre := "p1_" if i == 0 else "p2_"
	var mv := Input.get_axis(pre + "left", pre + "right")
	var jp := Input.is_action_just_pressed(pre + "jump")
	var kk := Input.is_action_just_pressed(pre + "kick")
	if Game.vs_cpu and i == 0:
		# Contra la CPU, el jugador 1 tambien puede usar las flechas
		mv = clampf(mv + Input.get_axis("p2_left", "p2_right"), -1.0, 1.0)
		jp = jp or Input.is_action_just_pressed("p2_jump")
		kk = kk or Input.is_action_just_pressed("p2_kick")
	return {"move": mv, "jump": jp, "kick": kk}


## Un solo bucle con paso variable (limitado): fluido a 60, 90 o 120 fps.
func _process(delta: float) -> void:
	var dt := minf(delta, 1.0 / 30.0)
	_hit_cd -= dt
	var active := state == State.COUNTDOWN or state == State.PLAY or state == State.QUIZ
	for i in 2:
		var p := players[i]
		var inp := {"move": 0.0, "jump": false, "kick": false}
		if active:
			if i == 1 and Game.vs_cpu:
				inp = quiz.cpu_input(p) if state == State.QUIZ else _ai.decide(p, ball, dt)
			else:
				inp = _read_input(i)
		p.step(dt, inp["move"], inp["jump"], inp["kick"])

	match state:
		State.COUNTDOWN:
			_cd -= dt
			var n := int(ceil(_cd))
			if n != _cd_last and n > 0:
				_cd_last = n
				_show_banner(str(n), "", Game.C_YELLOW, 0.8)
				Sfx.play("click", 0.0, 1.0 + (3 - n) * 0.15)
			if _cd <= 0.0:
				state = State.PLAY
				ball.frozen = false
				for p in players:
					p.freeze_t = p.freeze_start
				_show_banner(Game.L("YA!", "GO!"), "", Game.C_GREEN, 0.7)
				Sfx.play("whistle")
		State.PLAY:
			time_left -= dt
			_simulate(dt)
			_check_goal()
			if time_left <= 0.0:
				_time_up()
		State.GOAL:
			_simulate(dt)
			_goal_t -= dt
			if _goal_t <= 0.0:
				if over_after_goal:
					_end_match()
				else:
					_kickoff(0 if _last_scorer == 1 else 1)
		State.OVER:
			_simulate(dt)
		State.RESULT:
			_qr_t -= dt
			if _qr_t <= 0.0:
				_begin_countdown()

	# HUD y camara
	if state == State.PLAY:
		var secs := int(ceil(maxf(time_left, 0.0)))
		if lbl_time.text != str(secs):
			lbl_time.text = str(secs)
			lbl_time.add_theme_color_override("font_color", Game.C_RED if (secs <= 10 or overtime) else Game.C_YELLOW)
	if _banner_t > 0.0:
		_banner_t -= dt
		if _banner_t <= 0.0:
			var t := create_tween().set_parallel(true)
			t.tween_property(banner, "modulate:a", 0.0, 0.3)
			t.tween_property(sub_banner, "modulate:a", 0.0, 0.3)
	shake = move_toward(shake, 0.0, dt * 40.0)
	world.position = _arena_off + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake


func _simulate(dt: float) -> void:
	var sub := dt / SUBSTEPS
	for s in SUBSTEPS:
		ball.integrate(sub)
		for p in players:
			_collide_poly(p.world_poly(), p.vel, 0.9, p)
			_collide_circle(p.foot_pos(), p.foot_r(), p.foot_vel * 0.5, 0.7)
		ball.collide_static(sub)
	for p in players:
		if p.try_kick(ball):
			Sfx.play("hit", 0.0, 0.8)
			shake = maxf(shake, 5.0)


## Choque del balon contra la silueta real de la cara (poligono).
func _collide_poly(pts: PackedVector2Array, cvel: Vector2, rest: float, p: Player) -> void:
	if ball.frozen:
		return
	var c := ball.position
	var best := INF
	var q := Vector2.ZERO
	var n_pts := pts.size()
	for i in n_pts:
		var a := pts[i]
		var ab := pts[(i + 1) % n_pts] - a
		var t := clampf((c - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		var cp := a + ab * t
		var d2 := c.distance_squared_to(cp)
		if d2 < best:
			best = d2
			q = cp
	var inside := Geometry2D.is_point_in_polygon(c, pts)
	var dist := sqrt(best)
	var n: Vector2
	if inside:
		n = (q - c).normalized() if dist > 0.001 else Vector2.UP
	else:
		if dist >= Ball.R or dist < 0.001:
			return
		n = (c - q) / dist
	ball.position = q + n * Ball.R
	var rel := ball.vel - cvel
	var vn := rel.dot(n)
	if vn < 0.0:
		ball.vel -= (1.0 + rest) * vn * n
		ball.vel += n * 130.0 + cvel * 0.3
		ball.spin += -n.x * 4.0
		if _hit_cd <= 0.0 and absf(vn) > 160.0:
			_hit_cd = 0.08
			Sfx.play("hit", clampf(-6.0 + absf(vn) / 250.0, -8.0, 2.0), randf_range(0.9, 1.15))
			ball._squash(n.angle(), clampf(absf(vn) / 3000.0, 0.05, 0.25))
			p.squash = clampf(absf(vn) / 6000.0, 0.03, 0.12)
			shake = maxf(shake, clampf(absf(vn) / 140.0, 2.0, 9.0))


func _collide_circle(c: Vector2, r: float, cvel: Vector2, rest: float) -> void:
	if ball.frozen:
		return
	var d := ball.position - c
	var minr := Ball.R + r
	var dist := d.length()
	if dist >= minr or dist < 0.001:
		return
	var n := d / dist
	ball.position = c + n * minr
	var vn := (ball.vel - cvel).dot(n)
	if vn < 0.0:
		ball.vel -= (1.0 + rest) * vn * n
		ball.spin += -n.x * 4.0
		if _hit_cd <= 0.0 and absf(vn) > 160.0:
			_hit_cd = 0.08
			Sfx.play("hit", clampf(-6.0 + absf(vn) / 250.0, -8.0, 2.0), randf_range(0.9, 1.15))
			ball._squash(n.angle(), clampf(absf(vn) / 3000.0, 0.05, 0.25))


func _check_goal() -> void:
	if ball.position.x < Game.GOAL_W - 15.0 and ball.position.y > Game.goal_top[0]:
		_goal(1)
	elif ball.position.x > Game.W - Game.GOAL_W + 15.0 and ball.position.y > Game.goal_top[1]:
		_goal(0)


func _goal(scorer: int) -> void:
	_last_scorer = scorer
	var pts := players[scorer].goal_mult if Game.english_mode else 1
	score[scorer] += pts
	state = State.GOAL
	_goal_t = 2.4
	over_after_goal = overtime
	stadium.cheer = 1.0
	shake = 20.0
	Sfx.play("goal")
	confetti.burst(Vector2(Game.W / 2.0, 300.0), 90)
	confetti.burst(Vector2(Game.W * (0.2 if scorer == 1 else 0.8), 400.0), 40)
	lbl_score[scorer].text = str(score[scorer])
	lbl_score[scorer].pivot_offset = lbl_score[scorer].size / 2.0
	var t := create_tween()
	t.tween_property(lbl_score[scorer], "scale", Vector2(1.6, 1.6), 0.15)
	t.tween_property(lbl_score[scorer], "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_show_banner(Game.L("GOOOL!", "GOAL!") if pts == 1 else Game.T("GOAL x%d!") % pts, _scorer_name(scorer), Game.C_YELLOW, 2.2)


func _scorer_name(i: int) -> String:
	if Game.vs_cpu:
		return Game.T(Game.player_name).to_upper() if i == 0 else "CPU"
	return Game.L("JUGADOR %d", "PLAYER %d") % (i + 1)


func _time_up() -> void:
	if score[0] == score[1] and not overtime:
		overtime = true
		time_left = Game.OVERTIME
		Sfx.play("whistle")
		_kickoff(randi() % 2)
	else:
		_end_match()


func _end_match() -> void:
	state = State.OVER
	time_left = maxf(time_left, 0.0)
	Sfx.play("end")
	var res := ""
	var sub := "%d  -  %d" % [score[0], score[1]]
	if score[0] == score[1]:
		res = Game.L("EMPATE", "DRAW")
	elif Game.vs_cpu:
		res = Game.L("GANASTE!", "YOU WIN!") if score[0] > score[1] else Game.L("PERDISTE", "YOU LOSE")
	else:
		res = Game.L("GANA EL J%d", "PLAYER %d WINS") % (1 if score[0] > score[1] else 2)
	over_title.text = res
	over_sub.text = sub
	over_ui.visible = true
	over_ui.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(over_ui, "modulate:a", 1.0, 0.5)
	var won: bool = score[0] > score[1] or (not Game.vs_cpu and score[0] != score[1])
	if won:
		confetti.burst(Vector2(Game.W / 2.0, 250.0), 120)
		stadium.cheer = 1.0


func _on_ball_bounced(strength: float, kind: String) -> void:
	if kind == "ground" and strength > 350.0:
		Sfx.play("bounce", clampf(-10.0 + strength / 200.0, -10.0, 0.0))
	elif kind == "post" and strength > 250.0:
		Sfx.play("hit", -4.0, 1.5)
		shake = maxf(shake, 6.0)
