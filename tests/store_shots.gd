extends Node
## Real gameplay pictures for the website and stores. Needs a window:
## BT_GALLERY=out_folder godot --path . res://tests/store_shots.tscn
const POPUPS := [2, 4, 5]
var main: BTShell

func _ready() -> void:
	var out := OS.get_environment("BT_GALLERY")
	seed(8)
	for s in [["desktop", Vector2i(1600, 1000)], ["phone", Vector2i(720, 1480)]]:
		DisplayServer.window_set_size(s[1])
		for i in 7:
			if main:
				main.queue_free()
				await get_tree().process_frame
			main = load("res://scenes/main.tscn").instantiate()
			add_child(main)
			await get_tree().process_frame
			await scene(i)
			if not (i in POPUPS):
				main._queue.clear()
				main.close_popup()
			main.game.achievements.check(main.game.stats)
			for c in main.hud.get_children():
				if c.get_meta("toast", false):
					c.free()
			await get_tree().create_timer(0.5).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/screen-%s%s.png" % [out, s[0], "" if i == 0 else "-%d" % (i + 1)])
	get_tree().quit()

func scene(i: int) -> void:
	var g: LifeGame = main.game
	var target: int = [34, 8, 20, 66, 14, 99, 4][i]
	while g.age < target and not g.over:
		for n in 20:
			g.give(g.cfg.areas[(n * 2 + g.age / 2 + n / 3) % 6])
		g.live()
		var c := 0
		for k in g.event_data().choices.size():
			if g.event_data().choices[k].flag != "":
				c = k
		g.choose(c)
	if i < 4 and i != 1:
		for n in 20:
			g.give(g.cfg.areas[(n * 5) % 6])
	for f in g.flags:
		main.view._born[f] = -9.0
	main.view._shown = g.stage().id
	main.open_tab(["life", "life", "life", "album", "life", "life", "life"][i])
	if i == 2 or i == 4:
		for n in 20:
			g.give(g.cfg.areas[n % 6])
		g.live()
		main._show_event()
		if i == 4:
			main._choose(0)
	if i == 5:
		main._show_end()
