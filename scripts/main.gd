extends BTShell
## Screen and controls of Human Life Simulator.

const ICON := {"family": "home", "learning": "book", "work": "bag", "health": "apple", "friends": "mugs", "joy": "kite"}
const TINT := {"family": "c4453d", "learning": "2f6fb0", "work": "8a5a2b", "health": "3c8a3f", "friends": "b8611a", "joy": "8b4bb8"}
var game: LifeGame
var view: LifeStage
var _age: Label
var _stage_name: Label
var _life: Label
var _panel: PanelContainer
var _panel2: PanelContainer

func _ready() -> void:
	tabs = ["life", "album", "family", "more"]
	tab_icons = {"life": "icons/hourglass.webp", "album": "icons/album.webp", "family": "icons/home.webp", "more": "icons/key.webp"}
	save_name = "human_life_simulator"
	save_version = LifeGame.SAVE_VERSION
	stage_share = 0.5
	lively = true
	gift_icon = "icons/album.webp"
	coin_icon = "icons/hourglass.webp"
	goal_defs = [{"stat": "moments", "step": 4, "growth": 1.25}, {"stat": "years", "step": 20, "growth": 1.2}, {"stat": "seen", "step": 6, "growth": 1.2}]
	colors.merge({"paper": Color("f5e9df"), "card": Color("fffaf5"), "ink": Color("2f2233"), "soft": Color("6b5568"), "line": Color("e0cbbf"), "accent": Color("a63d57"), "good": Color("2c7a5a"), "night": Color("251a2e")}, true)
	for s in ["tap", "turn", "story", "good", "end"]:
		BT.audio.register(s, "res://audio/%s.wav" % s)
	BT.audio.register("air", "res://audio/air.wav")
	start()
	BT.audio.music("air")
	_resume()

## A game closed in the middle of a story opens on that story again.
func _resume() -> void:
	if game.event != "":
		later(_show_event)
	elif game.over:
		later(_show_end)

func _new_game() -> void:
	game = LifeGame.new()
	game.achievement.connect(func(id: String) -> void:
		BT.audio.play("good")
		toast(BT.t("ach." + id)))

func _load_game(d: Dictionary) -> void:
	game.from_dict(d)

func _save_game() -> Dictionary:
	return game.to_dict()

func build() -> void:
	super()
	if _started:
		_resume()

func _make_stage() -> Control:
	view = LifeStage.new()
	view.game = game
	view.font = heading
	view.greeted.connect(func() -> void:
		BT.audio.play("tap", 1.4, 0.6)
		BT.haptics.pulse(8))
	return view

func _worth() -> float:
	return 0.05

## A reward is a good moment for the part of life that needs it most.
func _pay(v: float) -> void:
	var low := _lowest()
	if low != "":
		game.areas[low] = minf(float(game.areas[low]) + clampf(v, 1.0, 6.0), 100.0)

func _lowest() -> String:
	var low := ""
	for a in game.cfg.areas:
		if game.is_open(a) and (low == "" or float(game.areas[a]) < float(game.areas[low])):
			low = a
	return low

var _rest := 0.0

## Plans the time and lets the years pass. Every decision in a story stays with the player.
func _auto() -> void:
	if is_busy() or game.over or game.event != "":
		_rest = 0.0
		return
	if game.time_left() > 0:
		var best := ""
		for a in game.cfg.areas:
			if game.is_open(a) and (best == "" or float(game.areas[a]) + 9.0 * float(game.plan.get(a, 0)) < float(game.areas[best]) + 9.0 * float(game.plan.get(best, 0))):
				best = a
		if best != "":
			var left := game.time_left()
			_move(best, true)
			if game.time_left() < left:
				return
	_rest += 0.35
	if _rest > 3.0:
		_rest = 0.0
		_live()

func _make_hud() -> void:
	_panel = dark_panel()
	hud.add_child(_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -10)
	_panel.add_child(v)
	_age = title("", 40, Color.WHITE)
	v.add_child(_age)
	_stage_name = BTUI.label("", 21, Color("f0d9e4"))
	v.add_child(_stage_name)
	_panel2 = dark_panel()
	hud.add_child(_panel2)
	_life = title("", 26, Color.WHITE)
	_panel2.add_child(_life)

func _layout_hud(inset: float) -> void:
	_panel.position = Vector2(14, 14 + inset)
	_panel2.position = Vector2(hud.size.x - _panel2.size.x - 14, 14 + inset)

func _update() -> void:
	var part: String = game.stage().id
	air.kind = {"childhood": "petals", "youth": "motes", "adult": "leaves", "elder": "snow"}.get(part, "motes")
	air.color = {"childhood": Color("ffc2d6"), "youth": Color("fff3b0"), "adult": Color("ffb25a"), "elder": Color("ffffff")}.get(part, Color.WHITE)
	air.rays = 0.5
	_age.text = BT.t("hud.age", {"n": game.age})
	_stage_name.text = BT.t("stage." + game.stage().id)
	_life.text = BT.t("hud.gen", {"n": game.life})
	_panel.reset_size()
	_panel2.reset_size()
	_panel2.position.x = hud.size.x - _panel2.size.x - 14

func _icon(id: String) -> Texture2D:
	return load("res://assets/icons/%s.webp" % id)

func _fill_tab(id: String) -> void:
	match id:
		"life": _tab_life()
		"album": _tab_album()
		"family": _tab_family()
		"more": _tab_more()

func _tab_life() -> void:
	var top := title("", 25, col("ink"), true)
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	list.add_child(top)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.mouse_filter = MOUSE_FILTER_PASS
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	list.add_child(grid)
	for a in game.cfg.areas:
		grid.add_child(_area(a))
	var go := BTUI.button(BT.t("life.go"), col("accent"), Color.WHITE, 28)
	go.custom_minimum_size.y = 84
	go.add_theme_color_override("font_disabled_color", col("soft"))
	go.pressed.connect(_live)
	list.add_child(go)
	live.append(func() -> void:
		var n := game.time_left()
		top.text = BT.t("life.ready") if n == 0 else (BT.t("life.left1") if n == 1 else BT.t("life.left", {"n": n}))
		go.disabled = n != 0 or game.over)

func _area(a: String) -> Control:
	var p := PanelContainer.new()
	p.mouse_filter = MOUSE_FILTER_PASS
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", BTUI.box(col("card"), 20, 8, 2, col("line")))
	var v := VBoxContainer.new()
	v.mouse_filter = MOUSE_FILTER_PASS
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	var h := HBoxContainer.new()
	h.mouse_filter = MOUSE_FILTER_PASS
	h.add_theme_constant_override("separation", 6)
	v.add_child(h)
	h.add_child(BTUI.icon(_icon(ICON[a]), 50))
	var name_label := title(BT.t("area." + a), 23, col("ink"))
	name_label.size_flags_horizontal = SIZE_EXPAND_FILL
	name_label.clip_text = true
	h.add_child(name_label)
	var minus := _round("−", col("line"), col("ink"), BT.t("life.less", {"n": BT.t("area." + a)}), func() -> void: _move(a, false))
	var count := title("0", 27, col("ink"))
	count.custom_minimum_size.x = 24
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var plus := _round("+", Color(TINT[a]), Color.WHITE, BT.t("life.more", {"n": BT.t("area." + a)}), func() -> void: _move(a, true))
	h.add_child(minus)
	h.add_child(count)
	h.add_child(plus)
	var bar := BTUI.bar(Color(TINT[a]), Color(col("line"), 0.7), 14)
	bar.max_value = 100
	v.add_child(bar)
	live.append(func() -> void:
		var open := game.is_open(a)
		p.modulate.a = 1.0 if open else 0.6
		for b in [minus, count, plus]:
			b.visible = open
		name_label.text = BT.t("area." + a) if open else BT.t("life.later", {"n": int(game.cfg.work_age)})
		bar.value = lerpf(bar.value, game.areas[a], 0.5) if BT.motion() else game.areas[a]
		count.text = str(int(game.plan[a]))
		minus.disabled = int(game.plan[a]) == 0
		plus.disabled = game.time_left() <= 0 or not open)
	return p

func _round(text: String, face: Color, ink: Color, spoken: String, action: Callable) -> Button:
	var b := BTUI.button(text, face, ink, 30)
	b.custom_minimum_size = Vector2(62, 62)
	b.accessibility_name = spoken
	b.add_theme_color_override("font_disabled_color", Color(col("soft"), 0.5))
	b.pressed.connect(action)
	return b

func _move(a: String, more: bool) -> void:
	if game.give(a) if more else game.take(a):
		BT.audio.play("tap", 1.1 if more else 0.9, 0.6)
		BT.haptics.pulse(8)
		for f in live:
			f.call()

func _live() -> void:
	if is_busy():
		return
	if game.live():
		BT.audio.play("turn")
		game.stats.add("years", int(game.cfg.turn_years))
		view.pass_time()
		store()
		_show_event()

func _show_event() -> void:
	var e := game.event_data()
	if e.is_empty():
		return
	var buttons := []
	for i in e.choices.size():
		buttons.append([BT.t("ev.%s.%d" % [e.id, i]), ["accent", "night", "good"][i], _choose.bind(i)])
	popup(_icon(e.art), BT.t("hud.age", {"n": game.age}), "", BT.t("ev." + e.id), buttons, 190.0)

func _choose(i: int) -> void:
	var id := game.event
	var changed := game.choose(i)
	BT.audio.play("story")
	game.stats.add("moments")
	fly_coins(view.size * Vector2(0.5, 0.6), 6)
	store()
	open_tab(tab)
	var parts := []
	for a in changed:
		if int(changed[a]) != 0:
			parts.append("%s %s%d" % [BT.t("area." + a), "+" if changed[a] > 0 else "−", absi(changed[a])])
	popup(_icon(_event_art(id)), "  ·  ".join(parts), "", BT.t("ev.%s.%d.r" % [id, i]), [[BT.t("ui.ok"), "good", func() -> void:
		if game.over:
			_show_end()]], 150.0)

func _event_art(id: String) -> String:
	for e in game.cfg.events:
		if e.id == id:
			return e.art
	return "album"

func _show_end() -> void:
	BT.audio.play("end")
	var best := game.best_areas()
	var text := BT.t("sum.and", {"a": BT.t("sum." + best[0]), "b": BT.t("sum." + best[1]), "n": game.album.size()})
	var things := []
	for f in game.flags:
		if game.cfg.things.has(f):
			things.append(BT.t("thing." + f))
	if not things.is_empty():
		text += " " + BT.t("sum.things", {"n": ", ".join(things)})
	popup(_icon("album"), BT.t("end.small"), BT.t("end.title", {"n": game.age}), text, [[BT.t("end.pass"), "accent", _ask_heirloom]], 180.0)

func _ask_heirloom() -> void:
	var buttons := []
	for a in game.heirlooms_on_offer():
		buttons.append(["%s · %s" % [BT.t("heir." + a), BT.t("area." + a)], "accent", func() -> void:
			if game.pass_on(a):
				BT.audio.play("good")
				store()
				open_tab("life")
				popup(_icon(ICON[a]), BT.t("hud.gen", {"n": game.life}), BT.t("end.next"), BT.t("family.heirloom.info", {"n": BT.t("area." + a).to_lower()}) + ".")])
	popup(_icon(ICON[game.heirlooms_on_offer()[0]]), "", BT.t("end.pass"), BT.t("end.pass.info"), buttons, 150.0)

func _tab_album() -> void:
	if game.album.is_empty():
		list.add_child(BTUI.label(BT.t("album.empty"), 24, col("soft"), true))
	for i in range(game.album.size() - 1, -1, -1):
		var m: Dictionary = game.album[i]
		var h := card()
		h.add_child(BTUI.icon(_icon(_event_art(m.id)), 66))
		words(h, BT.t("album.age", {"n": m.age}) + " · " + BT.t("ev.%s.%d" % [m.id, m.choice]), BT.t("ev.%s.%d.r" % [m.id, m.choice]))

func _tab_family() -> void:
	list.add_child(title(BT.t("family.now", {"n": game.life}), 25, col("ink"), true))
	if game.past.is_empty():
		list.add_child(BTUI.label(BT.t("family.none"), 22, col("soft"), true))
		return
	list.add_child(title(BT.t("family.heirlooms"), 23, col("soft")))
	for a in game.heirlooms:
		var h := card()
		h.add_child(BTUI.icon(_icon(ICON[a]), 66))
		words(h, "%s × %d" % [BT.t("heir." + a), game.heirlooms[a]], BT.t("family.heirloom.info", {"n": BT.t("area." + a).to_lower()}))
	for i in range(game.past.size() - 1, -1, -1):
		var p: Dictionary = game.past[i]
		var h := card()
		h.add_child(BTUI.icon(_icon("album"), 66))
		words(h, BT.t("family.line", {"n": i + 1, "a": int(p.age)}), BT.t("sum." + p.best[0]) + ". " + BT.t("sum." + p.best[1]) + ".")

func _tab_more() -> void:
	list.add_child(title("%s  %d/%d" % [BT.t("more.achievements"), game.achievements.count(), game.cfg.achievements.size()], 26, col("ink")))
	var flow := HFlowContainer.new()
	flow.mouse_filter = MOUSE_FILTER_PASS
	list.add_child(flow)
	for a in game.cfg.achievements:
		var got := game.achievements.done.has(a.id)
		var p := PanelContainer.new()
		p.mouse_filter = MOUSE_FILTER_PASS
		p.add_theme_stylebox_override("panel", BTUI.box(col("good") if got else Color(col("line"), 0.6), 22, 12))
		p.add_child(BTUI.label(BT.t("ach." + a.id), 20, Color.WHITE if got else col("soft")))
		flow.add_child(p)
	fill_settings()

func _key(code: Key) -> void:
	if code == KEY_SPACE and tab == "life":
		_live()
