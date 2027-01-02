class_name LifeStage
extends Control
## The scene of this part of life, filled with the things the player has gathered.

var game: LifeGame
var _back := {}
var _things := {}
var _shown := ""
var _from := ""
var _fade := 1.0
var _time := 0.0
var _born := {}
var _leaves: Array = []
var _turn := 0.0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	for s in game.cfg.stages:
		_back[s.id] = load("res://assets/scenes/%s.webp" % s.id)
	for f in game.cfg.things:
		_things[f] = load("res://assets/icons/%s.webp" % game.cfg.things[f])
	_shown = game.stage().id
	for i in 16:
		_leaves.append([randf(), randf(), randf_range(0.02, 0.05), randf() * TAU])
	for f in game.flags:
		_born[f] = -9.0

func _process(delta: float) -> void:
	_time += delta
	_turn = maxf(_turn - delta / 1.6, 0.0)
	var now: String = game.stage().id
	if now != _shown:
		_from = _shown
		_shown = now
		_fade = 0.0
	_fade = minf(_fade + delta / 1.4, 1.0) if BT.motion() else 1.0
	for f in _things:
		if game.flags.has(f) and not _born.has(f):
			_born[f] = _time
		elif not game.flags.has(f):
			_born.erase(f)
	queue_redraw()

## The sun crosses the sky when years go by.
func pass_time() -> void:
	_turn = 1.0 if BT.motion() else 0.0

func _scene(id: String, a: float) -> void:
	var t: Texture2D = _back[id]
	var k := maxf(size.x / t.get_width(), size.y / t.get_height()) * (1.07 + 0.03 * sin(_time * 0.3) + 0.06 * sin(_turn * PI) if BT.motion() else 1.0)
	var ts := t.get_size() * k
	var drift := Vector2(sin(_time * 0.23) * 0.5 + 0.5, 0.6) if BT.motion() else Vector2(0.5, 0.6)
	draw_texture_rect(t, Rect2((size - ts) * drift, ts), false, Color(1, 1, 1, a))

func _draw() -> void:
	if _fade < 1.0:
		_scene(_from, 1.0)
	_scene(_shown, _fade)
	if BT.motion():
		var c: Color = {"childhood": Color("fff3a0"), "youth": Color.WHITE, "adult": Color("ffd28a"), "elder": Color("ffb347")}[_shown]
		for l in _leaves:
			var y := fmod(l[1] + _time * l[2], 1.0)
			var p := Vector2(fmod(l[0] + 0.03 * sin(_time + l[3]), 1.0) * size.x, y * size.y)
			draw_circle(p, 3.0 + l[2] * 40.0, Color(c, 0.55 * sin(y * PI)))
	if _turn > 0.0:
		var u := 1.0 - _turn
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.06, 0.22, 0.5 * sin(u * PI)))
		var at := Vector2(lerpf(-60.0, size.x + 60.0, u), size.y * (0.42 - 0.24 * sin(u * PI)))
		for i in 4:
			draw_circle(at, 30.0 + 24.0 * i, Color(1.0, 0.85, 0.4, 0.9 if i == 0 else 0.16))
	var list := _born.keys().filter(func(f: String) -> bool: return _things.has(f))
	if list.is_empty():
		return
	var s := clampf(size.x / maxf(list.size(), 5.0), 60.0, 132.0)
	var left := (size.x - s * list.size()) * 0.5
	for i in list.size():
		var e := clampf((_time - _born[list[i]]) * 2.2, 0.0, 1.0) if BT.motion() else 1.0
		var z := s * 0.92 * (1.0 + 0.5 * sin(e * PI))
		var hop := maxf(sin(_time * 2.2 - i * 0.7) - 0.75, 0.0) * 44.0 if BT.motion() else 0.0
		var base := Vector2(left + s * (i + 0.5), size.y - 44.0 - (i % 2) * 20.0)
		draw_set_transform(base, 0.0, Vector2(1.0, 0.28))
		draw_circle(Vector2.ZERO, s * 0.36, Color(0.1, 0.05, 0.1, 0.34))
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(_things[list[i]], Rect2(base - Vector2(z * 0.5, z * 0.93 + hop), Vector2.ONE * z), false, Color(1, 1, 1, e))
