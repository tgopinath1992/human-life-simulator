class_name LifeStage
extends BTStage3D
## The garden where this life happens, in 3D: a bear that grows up, its family and friends, and
## everything it has gathered. Trees follow the seasons, and the sun goes round when years pass.

signal greeted

## Where the hero goes for each part of life.
const SPOT := {"family": Vector3(-1.5, 0, -0.9), "learning": Vector3(0.75, 0, -1.9), "work": Vector3(3.3, 0, -2.2), "health": Vector3(0, 0, 4.6), "friends": Vector3(1.9, 0, 1.5), "joy": Vector3(-1.3, 0, 2.7)}
const SEASON := [["ffb0cc", "74b04e"], ["5faa3a", "5c9c40"], ["f08a2a", "94984a"], ["c8dce8", "a4b8b0"]]
const DAY := {"childhood": ["3f94e0", "ffe8c8", "ffeecc", 0.72], "youth": ["2f86e0", "cfeeff", "fff2d4", 0.76], "adult": ["4a7ad0", "ffd8a0", "ffdca8", 0.74], "elder": ["4a3f9a", "ff9a7a", "ffb488", 0.62]}
const TREES := [Vector3(-5.6, 0, -2.6), Vector3(5.9, 0, 1.2), Vector3(-6.0, 0, 1.0), Vector3(1.2, 0, -6.0), Vector3(-3.4, 0, -6.2), Vector3(6.4, 0, -2.2), Vector3(-5.4, 0, 4.2), Vector3(5.2, 0, 4.6)]
var game: LifeGame
var _shown := ""
var _born := {}
var _turn := 0.0
var _year := 4.0
var _actors := {}
var _hops := {}
var _doing := "joy"
var _next := 4.0
var _mood := ""
var _here := {}

func _ready() -> void:
	super()
	models("res://assets/models.bin")
	yaw = 0.3
	pitch = 0.36
	idle_turn = 0.045
	fit = Vector2(9.6, 9.0)
	target = Vector3(0, 1.0, -0.5)
	turn_hint_at = 0.28
	_shown = game.stage().id
	_year = game.age
	for f in game.flags:
		_born[f] = -9.0
	slab(Vector3(0, -0.2, 0), Vector3(150, 1, 150), Color(1, 1, 1))
	_ground()

## The sun goes once round the garden when years go by.
func pass_time() -> void:
	_turn = 1.0 if BT.motion() else 0.0

func _season() -> Array:
	# A season lasts for the two years of one turn.
	var s := _year * 0.5
	var i := int(s) % 4
	var k := smoothstep(0.0, 1.0, s - floorf(s))
	return [Color(SEASON[i][0]).lerp(Color(SEASON[(i + 1) % 4][0]), k), Color(SEASON[i][1]).lerp(Color(SEASON[(i + 1) % 4][1]), k)]

func _ground() -> void:
	var s := _season()
	var key := "%s %d %.1f" % [_shown, int(_turn * 24.0), _year]
	if key == _mood:
		return
	_mood = key
	var d: Array = DAY[_shown]
	var night := sin(_turn * PI) if _turn > 0.0 else 0.0
	air(Color(d[0]).lerp(Color("10143c"), night), Color(d[1]).lerp(Color("3a3f7a"), night), Color(s[1]).darkened(0.1), 0.7 * (1.0 - night), maxf(night, 0.5 if _shown == "elder" else 0.0))
	light(Vector3(-46 + 10.0 * night, 34.0 + 360.0 * (1.0 - _turn) * float(_turn > 0.0), 0), Color(d[2]).lerp(Color("8a9aff"), night), float(d[3]) * (1.0 - 0.5 * night), Color("c4d2f0").lerp(Color("7a84c8"), night), 0.45)
	clear_still()
	slab(Vector3(0, -0.2, 0), Vector3(150, 1, 150), (s[1] as Color).darkened(0.12))
	for p in [[7.4, (s[1] as Color), -0.08], [3.0, Color("d0b07a"), -0.02]]:
		still_t("disc", Transform3D(Basis.from_scale(Vector3(p[0], 0.3, p[0])), Vector3(0.3 if p[0] < 4.0 else 0.0, p[2], 0.6 if p[0] < 4.0 else 0.0)), p[1])
	for i in 5:
		still_t("disc", Transform3D(Basis.from_scale(Vector3(0.42, 0.3, 0.34)), Vector3(-1.9 - 0.1 * i, 0.02, -1.1 - i * 0.32)), Color("c0b4a4"))
	for i in 22:
		var a := i * TAU / 22.0
		still("hill", Vector3(sin(a) * (24 + i % 4 * 4), -0.4, cos(a) * (24 + i % 4 * 4)), a, 5.0 + i % 3 * 2.0, (s[1] as Color).lerp(Color("6a8ac8"), 0.25 + 0.1 * (i % 3)))
	keep()

func _process(delta: float) -> void:
	var now: String = game.stage().id
	if now != _shown:
		_shown = now
		if _clock > 0.5:
			burst(Vector3(0, 1.5, 0), Color("ffe08a"), 40, 5.0, 3.0)
	for f in game.cfg.things:
		if game.flags.has(f) and not _born.has(f):
			_born[f] = _clock
		elif not game.flags.has(f):
			_born.erase(f)
	super(delta)

## Something of this life: pops up when it is new.
func _own_thing(flag: String, id: String, at: Vector3, face := 0.0, grow := 1.0, act := Color(0, 0, 0, 0)) -> bool:
	if not _born.has(flag):
		return false
	var e := clampf((_clock - float(_born[flag])) * 1.6, 0.0, 1.0) if BT.motion() else 1.0
	put(id, at + Vector3(0, 0.5 * sin(e * PI) * float(e < 1.0), 0), face, grow * (e + 0.4 * sin(e * PI)), act)
	_here[flag] = at
	return true

func _actor(id: String, model: String, goal: Vector3, pace: float, grow: float, real: float, calm: float, face := INF) -> Vector3:
	if not _actors.has(id):
		_actors[id] = {"p": goal, "yaw": 0.0, "go": 0.0}
	var w: Dictionary = _actors[id]
	if calm == 0.0:
		w.p = goal
	var way: Vector3 = goal - w.p
	way.y = 0.0
	var far := way.length()
	var go := 1.0 if far > 0.12 else 0.0
	w.go = move_toward(w.go, go, real * 5.0)
	if go > 0.0:
		w.p += way / far * minf(real * pace, far)
		w.yaw = lerp_angle(w.yaw, atan2(way.x, way.z), 1.0 - exp(-real * 8.0))
	else:
		w.yaw = lerp_angle(w.yaw, face if face < INF else yaw + 0.3 * sin(_clock * 0.7), 1.0 - exp(-real * 4.0))
	var hop: float = _hops.get(id, 0.0)
	_hops[id] = maxf(hop - real * 1.4, 0.0)
	var p: Vector3 = w.p + Vector3(0, 0.55 * absf(sin(hop * TAU)) * calm + 0.05 * absf(sin(_clock * pace * 4.0)) * w.go * calm, 0)
	put(model, p, w.yaw, grow, Color(_clock * (4.0 + pace * 3.0), calm * (w.go + 0.14 * (1.0 - w.go) + 1.2 * hop), 0.0, 0))
	_here[id] = w.p + Vector3(0, grow * 0.8, 0)
	return w.p

func _scene(real: float) -> void:
	var calm := 1.0 if BT.motion() else 0.0
	_turn = maxf(_turn - real / 2.6, 0.0)
	_year = move_toward(_year, game.age, real * (1.2 if calm > 0.0 else 999.0)) if absf(_year - game.age) < 4.0 else float(game.age)
	_here.clear()
	_ground()
	_garden(calm)
	_things(real, calm)
	_people(real, calm)
	if _turn > 0.0:
		var a := (1.0 - _turn) * PI
		var p := Vector3(-cos(a) * 15.0, sin(a) * 9.0 - 1.0, 0).rotated(Vector3.UP, yaw) - Vector3(sin(yaw), 0, cos(yaw)) * 14.0
		put("sunball", p, 0.0, 1.5, Color(0, 0, 0.4, 0), Color("ffe08a"))
		put("sunball", Vector3(-p.x, 8.0 - p.y, -p.z * 0.2 - 14.0), 0.0, 0.9, Color(0, 0, 0.2, 0), Color("dfe6ff"))

func _garden(calm: float) -> void:
	var s := _season()
	var leaf: Color = s[0]
	var wide := 0.75 + 0.5 * clampf((_year - 4.0) / 60.0, 0.0, 1.0)
	# The old tree grows with the life under it.
	var big := Vector3(4.0, 0, -0.6)
	put("trunk", big, 0.0, wide * 1.15)
	put("crown", big, 0.0, wide * 1.15, Color(0.4, 0, 0, 0), leaf)
	var sw := 0.45 * sin(_clock * 1.8) * calm
	put_t("swing", Transform3D(Basis(Vector3.RIGHT, sw).scaled(Vector3.ONE * wide * 1.15), big + Vector3(1.0, 2.05, 0.2) * wide * 1.15))
	for i in TREES.size():
		var p: Vector3 = TREES[i]
		if p.dot(cam.basis.z) < 1.6:
			put("stem", p, i, 1.5 + 0.12 * (i % 3))
			put("leaves", p, i, 1.5 + 0.12 * (i % 3), Color(i, 0, 0, 0), leaf.lightened(0.06 * (i % 3)))
	for i in 26:
		var a := i * TAU / 26.0
		var p := Vector3(sin(a), 0, cos(a)) * 7.1
		if p.dot(cam.basis.z) < 0.5:
			put("fence", p, a, 1.68)
	for i in 30:
		var a := i * 2.4
		var r := 3.9 + 0.1 * i
		var p := Vector3(sin(a) * r, -0.05, cos(a) * r)
		if p.dot(cam.basis.z) < 3.4:
			var bare := _year * 0.5 - floorf(_year * 0.5 / 4.0) * 4.0 > 2.7
			put("grass" if i % 3 == 0 or bare else ["flower", "flower2", "flower3", "bush"][i % 4], p, a, 0.75, Color(i, 0, 0, 0), leaf if i % 4 == 3 and not bare and i % 3 else Color.WHITE)
	# Petals, leaves or snow come down.
	for i in 34:
		var u := fmod(_clock * (0.10 + 0.01 * (i % 5)) * calm + i * 0.0294, 1.0)
		put_t("leaf", Transform3D((Basis(Vector3.UP, _clock + i) * Basis(Vector3.RIGHT, _clock * 2.0 + i)).scaled(Vector3.ONE * 1.3), Vector3(sin(i * 2.4 + u * 2.0) * (1.0 + 0.16 * i), 5.2 * (1.0 - u), cos(i * 2.4) * (1.0 + 0.16 * i) - 0.8)), Color(0, 0, 0.1, 0), leaf.lightened(0.15))
	put("home" if not _born.has("house") else "villa", Vector3(-2.7, 0, -3.5), 0.35, 1.25)
	for i in 3:
		var u := fmod(_clock * 0.3 * calm + i * 0.33, 1.0)
		put("puff", Vector3(-3.7 + 0.3 * u, (2.95 if not _born.has("house") else 4.2) + 1.3 * u, -3.55), i, 0.35 + 0.9 * u * (1.0 - u) * 2.0)
	if game.age < 25:
		put("school", Vector3(2.2, 0, -5.4), -0.25, 1.15)
	put("box", Vector3(-0.9, 0, -2.2), 0.3, 1.0)
	put("bench", Vector3(0.75, 0, -2.35), 0.0, 1.0)
	put("table", Vector3(2.7, 0, 1.6), 0.3, 1.0)
	put("pond", Vector3(-4.3, 0, 1.9), 0.3, 1.15)
	for i in 3:
		var a := _clock * 0.35 * calm + i * 0.55
		put("duck", Vector3(-4.3 + sin(a) * 0.7, 0.04 + 0.02 * sin(_clock * 3.0 + i), 1.9 + cos(a) * 0.5), a + PI * 0.5, 0.95 if i == 0 else 0.62)
	if _shown in ["youth", "adult"]:
		put("bike", Vector3(-0.1, 0, -3.3), 1.3, 1.0)
	if _shown == "adult":
		# The car goes to town and comes back behind the fence.
		var x := sin(_clock * 0.22 * calm) * 9.0
		put("car", Vector3(x, 0, -8.4), PI * 0.5 if cos(_clock * 0.22) > 0.0 else -PI * 0.5, 1.15, Color(_clock * 6.0, 1, 0, 0))
	if _shown == "elder":
		put("rocker", Vector3(-0.9, 0.0, 0.2), 0.5, 1.0)
	for i in (7 if _shown == "elder" else 0):
		put("lantern", big + Vector3(sin(i * 0.9) * 1.5, 2.1 + 0.3 * sin(i * 2.0), cos(i * 0.9) * 1.5), 0.0, 1.3, Color(0, 0, 0.3 + 0.2 * sin(_clock * 3.0 + i), 0))
	for i in 5:
		var a := _clock * 0.35 * calm + i * 0.5
		var p := Vector3(sin(a) * 6.5, 4.6 + 0.4 * sin(_clock + i), cos(a) * 6.5)
		if not hides(p):
			put("bird", p, a + PI * 0.5, 1.1, Color(_clock * 6.0 + i, 0.8 * calm, 0, 0), [Color("ffffff"), Color("8ac8ff"), Color("ffd28a")][i % 3])
	for i in 6:
		var a := _clock * (0.5 + 0.06 * i) * calm + i * 2.0
		put("fly", Vector3(sin(a) * (2.0 + 0.5 * i), 0.7 + 0.4 * sin(a * 2.3), cos(a * 0.8) * 3.2), a, 1.2, Color(_clock * 9.0 + i, calm, 0.1, 0), [Color("ffc0e0"), Color("ffe08a"), Color("a8d8ff")][i % 3])
	for i in 6:
		var a := i * 1.05 + _clock * 0.01 * calm
		var p := Vector3(sin(a) * 19.0, 8.0 + i % 3 * 1.7, cos(a) * 19.0)
		if not hides(p):
			put("cloud", p, a, 2.6, Color(0, 0, 0, 0), Color("ffe4d8") if _shown == "elder" else Color.WHITE)

func _things(_real: float, calm: float) -> void:
	_own_thing("music", "guitar", Vector3(-2.2, 0, 0.5), 0.6, 1.0)
	_own_thing("science", "telescope", Vector3(4.6, 0, 2.7), 0.6 + 0.3 * sin(_clock * 0.3) * calm, 1.1)
	_own_thing("garden", "bed", Vector3(-4.7, 0, -0.6), 1.2, 1.15)
	_own_thing("shop", "shop", Vector3(2.5, 0, -5.0), -0.2, 1.3)
	if game.flags.has("child") and not _grown():
		_own_thing("child", "cradle", Vector3(-0.5, 0.02, 0.5), 0.6 + 0.08 * sin(_clock * 2.0) * calm, 1.0)
	if _own_thing("sport", "goal", Vector3(4.6, 0, 4.0), -PI * 0.5 - 0.5, 1.1):
		var u := fmod(_clock * 0.55 * calm, 1.0)
		put("ball", Vector3(1.5, 0.2, 4.3).lerp(Vector3(4.3, 0.2, 4.0), 1.0 - absf(u * 2.0 - 1.0)) + Vector3(0, 0.9 * absf(sin(u * TAU)), 0), _clock * 3.0, 1.1)
	if _shown == "childhood" or _doing == "joy":
		var k := Vector3(-3.0 + 0.9 * sin(_clock * 0.8) * calm, 4.3 + 0.4 * sin(_clock * 1.7) * calm, 0.6)
		put_t("kite", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, 0.4 * sin(_clock * 1.1) * calm) * Basis(Vector3.RIGHT, -0.3), k))

## The child of the family walks about by itself from its parents' second turn on.
func _grown() -> bool:
	for m in game.album:
		if game._events.has(m.id) and game._events[m.id].choices[m.choice].flag == "child":
			return game.age - int(m.age) >= 4
	return _shown == "elder"

func _people(real: float, calm: float) -> void:
	_next -= real
	if _next <= 0.0:
		_next = randf_range(5.0, 8.0)
		# What the player plans is what the bear does.
		var bag := []
		for a in game.cfg.areas:
			if game.is_open(a):
				for i in 1 + 3 * int(game.plan.get(a, 0)):
					bag.append(a)
		_doing = bag.pick_random()
	var goal: Vector3 = SPOT[_doing]
	var pace := 1.5
	var look := INF
	if _doing == "health":
		var a := _clock * 0.55 * calm
		goal = Vector3(sin(a) * 3.9, 0, cos(a) * 3.4 + 0.5)
		pace = 2.5
	elif _doing == "friends":
		look = PI * 0.5
	var size_now := clampf(0.72 + (_year - 4.0) * 0.035, 0.72, 1.16)
	var body: String = {"childhood": "child", "youth": "youth", "adult": "adult", "elder": "elder"}[_shown]
	var at := _actor("hero", "reader" if _doing == "learning" and _actors.has("hero") and (_actors.hero.p as Vector3).distance_to(goal) < 0.3 else body, goal, pace, size_now, real, calm, look)
	if _born.has("pet"):
		var a := _clock * 0.7
		_actor("pet", "puppy", at + Vector3(sin(a) * 1.0, 0, cos(a) * 1.0), 2.9, 1.0, real, calm)
	if game.age < 46:
		_actor("mother", "mother", Vector3(-2.9, 0, -0.5) if sin(_clock * 0.25) > 0.0 else Vector3(-0.9, 0, -1.5), 1.1, 1.14, real, calm)
		_actor("father", "father", Vector3(-4.1, 0, 0.5) if sin(_clock * 0.19 + 1.0) > 0.0 else Vector3(-2.6, 0, 1.7), 1.0, 1.2, real, calm)
	if _born.has("partner"):
		_actor("partner", "partner", at + Vector3(0.95, 0, 0.25) if _doing in ["family", "joy"] else Vector3(-0.3, 0, 1.3), 1.5, 1.1, real, calm)
	if game.flags.has("child") and _grown():
		var a := _clock * 0.5 * calm
		_actor("kid", "kid", Vector3(0.6 + sin(a) * 1.9, 0, 2.3 + cos(a) * 1.1), 1.9, 0.72 if _shown == "adult" else 1.1, real, calm)
	for i in clampi(int(float(game.areas.friends) / 20.0), 0, 4):
		var w := i * 1.5 + 0.2
		var spot_at := Vector3(2.7 + sin(w) * 1.15, 0, 1.6 + cos(w) * 1.0)
		if sin(_clock * 0.17 + i * 2.0) < -0.3:
			spot_at = Vector3(1.0 + sin(w) * 2.4, 0, 3.6 + 0.4 * cos(w))
		_actor("friend%d" % i, "friend%d" % (i + 1), spot_at, 1.3, size_now * 0.96, real, calm)

func _tap(at: Vector2) -> void:
	var best := ""
	var far := 75.0
	for id in _here:
		var d := at.distance_to(spot(_here[id]))
		if d < far:
			far = d
			best = id
	if best == "":
		return
	_hops[best] = 1.0
	burst(_here[best] + Vector3(0, 0.6, 0), Color("ff7a9a"), 12, 2.4, 2.0)
	greeted.emit()
