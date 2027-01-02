extends BTTest

func _spend(g: LifeGame, order: Array) -> void:
	for a in g.cfg.areas:
		while g.take(a):
			pass
	var i := 0
	while g.time_left() > 0:
		g.give(order[i % order.size()])
		i += 1

func _life(g: LifeGame, order: Array) -> void:
	while not g.over:
		_spend(g, order)
		if not g.live():
			ok(false, "life is stuck at %d" % g.age)
			return
		g.choose(randi() % g.event_data().choices.size())

func test_time() -> void:
	var g := LifeGame.new()
	eq(g.time_left(), 3)
	ok(not g.live(), "time must be planned first")
	ok(not g.give("work"), "no work for a small child")
	ok(g.give("joy") and g.give("joy") and g.give("family"), "three pieces")
	ok(not g.give("joy"), "no fourth piece")
	ok(g.take("joy") and g.give("learning"), "plans can change")
	ok(g.live(), "two years pass")
	eq(g.age, 6)
	ok(not g.live(), "a story waits for an answer")

func test_every_event_is_complete() -> void:
	var g := LifeGame.new()
	var text: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/en.json"))
	var given := {}
	for e in g.cfg.events:
		for c in e.choices:
			given[c.flag] = true
	for e in g.cfg.events:
		ok(text.has("ev." + e.id) and e.lo <= e.hi, e.id)
		ok(ResourceLoader.exists("res://assets/icons/%s.webp" % e.art), e.id + " has a picture")
		for i in e.choices.size():
			ok(text.has("ev.%s.%d" % [e.id, i]) and text.has("ev.%s.%d.r" % [e.id, i]), "%s choice %d" % [e.id, i])
		for f in e.needs:
			ok(given.has(f), "%s can happen: %s" % [e.id, f])

func test_many_lives() -> void:
	seed(3)
	var g := LifeGame.new()
	var quiet := 0
	var stories := 0
	var ages := []
	for n in 60:
		_life(g, [["family", "health", "joy", "friends", "learning"], ["work", "learning", "work", "health"], ["joy", "friends"], ["health", "family"]][n % 4])
		for m in g.album:
			stories += 1
			quiet += 1 if m.id == "quiet" else 0
		ages.append(g.age)
		ok(g.pass_on(g.heirlooms_on_offer()[0]), "next life")
	eq(g.life, 61)
	print("     ages %d to %d, quiet turns %.1f%%, stories seen %d of %d" % [ages.min(), ages.max(), 100.0 * quiet / stories, g.seen.size(), g.cfg.events.size() - 1])
	ok(ages.min() >= 70 and ages.max() <= 97, "between 70 and 97 years")
	ok(ages.max() - ages.min() >= 6, "choices change how long a life is")
	ok(quiet < stories * 0.06, "few quiet turns")
	ok(g.seen.size() == g.cfg.events.size() - 1, "every story can be met")

func test_health_matters() -> void:
	seed(5)
	var well := 0.0
	var tired := 0.0
	for i in 12:
		var a := LifeGame.new()
		_life(a, ["health", "joy", "family"])
		well += a.age
		var b := LifeGame.new()
		_life(b, ["learning", "friends", "family", "learning"])
		tired += b.age
	ok(well > tired + 24.0, "looking after health gives at least two more years on average: %.1f and %.1f" % [well / 12, tired / 12])

func test_heirloom() -> void:
	seed(1)
	var g := LifeGame.new()
	ok(not g.pass_on("joy"), "not before the end")
	_life(g, ["joy"])
	var a: String = g.heirlooms_on_offer()[0]
	g.pass_on(a)
	eq(g.age, 4)
	ok(g.areas[a] > (0.0 if a == "work" else 30.0), "the next life starts with more")
	ok(g.album.is_empty() and g.flags.is_empty(), "and with an empty album")

func test_save() -> void:
	seed(2)
	var g := LifeGame.new()
	for i in 5:
		_spend(g, ["joy", "family"])
		g.live()
		if i < 4:
			g.choose(0)
	var h := LifeGame.new()
	h.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	eq(h.age, g.age)
	eq(h.event, g.event, "the open story is kept")
	eq(h.album.size(), 4)
	near(h.areas.joy, g.areas.joy, 0.001)
	eq(h.time_left(), 0 if g.age < 13 else 1)
	var odd := LifeGame.new()
	odd.from_dict({"age": 900, "event": "nonsense", "album": [{"id": "gone"}], "plan": {"joy": 77}})
	eq(odd.event, "")
	ok(odd.time_left() >= 0, "a broken plan is trimmed")
