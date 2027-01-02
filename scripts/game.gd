class_name LifeGame
## All rules of Human Life Simulator. No drawing and no input here, so tests can play it.

signal achievement(id: String)

const SAVE_VERSION := 1
var cfg: Dictionary
var age := 4
var life := 1
var areas := {}
## Pieces of time planned for the coming two years.
var plan := {}
var flags := {}
var album: Array = []
var used := {}
var event := ""
var over := false
var past: Array = []
var heirlooms := {}
var seen := {}
var stats := BTStats.new()
var achievements: BTAchievements
var _events := {}

func _init() -> void:
	cfg = JSON.parse_string(FileAccess.get_file_as_string("res://configurations/game.json"))
	for e in cfg.events:
		_events[e.id] = e
	achievements = BTAchievements.new(cfg.achievements)
	achievements.unlocked.connect(func(id: String) -> void: achievement.emit(id))
	_begin()

func _begin() -> void:
	age = int(cfg.start_age)
	flags = {}
	album = []
	used = {}
	event = ""
	over = false
	plan = {}
	for a in cfg.areas:
		areas[a] = float(cfg.start) + 8.0 * mini(int(heirlooms.get(a, 0)), 3)
		plan[a] = 0
	areas["work"] = 8.0 * mini(int(heirlooms.get("work", 0)), 3)

func stage() -> Dictionary:
	var r: Dictionary = cfg.stages[0]
	for s in cfg.stages:
		if age >= int(s.from):
			r = s
	return r

func is_open(area: String) -> bool:
	return area != "work" or age >= int(cfg.work_age)

func time_left() -> int:
	var n := int(stage().time)
	for a in plan:
		n -= int(plan[a])
	return n

func give(area: String) -> bool:
	if time_left() <= 0 or not is_open(area):
		return false
	plan[area] += 1
	return true

func take(area: String) -> bool:
	if int(plan[area]) <= 0:
		return false
	plan[area] -= 1
	return true

func decay(area: String) -> float:
	var d := float(cfg.decay)
	if area == "health":
		d += maxf(0.0, age - 45) * 0.07
	return d

func _gain(area: String, pieces: int) -> float:
	var v: float = areas[area]
	var sum := 0.0
	for i in pieces:
		sum += float(cfg.gain) * (1.0 - (v + sum) / 125.0) * pow(0.85, i)
	return sum

## Spends the planned time, moves two years on and picks the next event.
func live() -> bool:
	if over or event != "" or time_left() > 0:
		return false
	for a in cfg.areas:
		if is_open(a):
			areas[a] = clampf(areas[a] + _gain(a, plan[a]) - decay(a), 0.0, 100.0)
	age += int(cfg.turn_years)
	event = _pick_event()
	return true

func _pick_event() -> String:
	var urgent := []
	var open := []
	for e in cfg.events:
		if e.id != "quiet" and not used.has(e.id) and _fits(e):
			(urgent if not e.low.is_empty() else open).append(e)
	if not urgent.is_empty() and randf() < 0.7:
		return urgent.pick_random().id
	if open.is_empty():
		return "quiet"
	# Stories that soon will be too late, or follow from earlier choices, come up more often.
	var total := 0.0
	var weights := []
	for e in open:
		var w := 1.0 + (1.5 if not e.needs.is_empty() else 0.0) + (2.5 if int(e.hi) - age <= 6 else 0.0) + (0.6 if not seen.has(e.id) else 0.0)
		weights.append(w)
		total += w
	var r := randf() * total
	for i in open.size():
		r -= weights[i]
		if r <= 0.0:
			return open[i].id
	return open[-1].id

func _fits(e: Dictionary) -> bool:
	if age < int(e.lo) or age > int(e.hi):
		return false
	for f in e.needs:
		if not flags.has(f):
			return false
	for f in e.no:
		if flags.has(f):
			return false
	for a in e.low:
		if areas[a] >= float(e.low[a]):
			return false
	for a in e.high:
		if areas[a] < float(e.high[a]):
			return false
	return true

func event_data() -> Dictionary:
	return _events.get(event, {})

## Returns what really changed, so the screen can show it.
func choose(i: int) -> Dictionary:
	var e := event_data()
	if e.is_empty() or i < 0 or i >= e.choices.size():
		return {}
	var c: Dictionary = e.choices[i]
	var changed := {}
	for a in c.fx:
		if not is_open(a):
			continue
		var before: float = areas[a]
		areas[a] = clampf(before + float(c.fx[a]), 0.0, 100.0)
		changed[a] = roundi(areas[a] - before)
	if c.flag != "":
		flags[c.flag] = true
	used[event] = true
	if event != "quiet" and not seen.has(event):
		seen[event] = true
		stats.raise_to("seen", seen.size())
	album.append({"age": age, "id": event, "choice": i})
	event = ""
	_plan_again()
	stats.raise_to("age", age)
	if age >= life_length():
		over = true
	achievements.check(stats)
	return changed

## Keeps the last plan as far as the new stage of life allows.
func _plan_again() -> void:
	for a in cfg.areas:
		while time_left() < 0 and int(plan[a]) > 0:
			plan[a] -= 1

func life_length() -> int:
	return clampi(roundi(74.0 + (areas["health"] - 25.0) * 0.32 + (areas["joy"] + areas["friends"]) * 0.05), 70, 96)

func best_areas() -> Array:
	var r: Array = cfg.areas.duplicate()
	r.sort_custom(func(a: String, b: String) -> bool: return areas[a] > areas[b])
	return r

## Ends this life. The chosen area makes every later life start a little better.
func pass_on(area: String) -> bool:
	if not over or not heirlooms_on_offer().has(area):
		return false
	past.append({"age": age, "best": best_areas().slice(0, 2), "album": album.size(), "heir": area, "things": flags.keys().filter(func(f: String) -> bool: return cfg.things.has(f))})
	heirlooms[area] = int(heirlooms.get(area, 0)) + 1
	stats.add("lives")
	stats.raise_to("heirlooms", heirlooms.size())
	if cfg.areas.all(func(a: String) -> bool: return areas[a] >= 30.0):
		stats.raise_to("balance", 1)
	life += 1
	_begin()
	achievements.check(stats)
	return true

func heirlooms_on_offer() -> Array:
	return best_areas().slice(0, 3)

func to_dict() -> Dictionary:
	return {"age": age, "life": life, "areas": areas.duplicate(), "plan": plan.duplicate(), "flags": flags.keys(), "album": album.duplicate(true), "event": event, "over": over, "past": past.duplicate(true), "heirlooms": heirlooms.duplicate(), "seen": seen.keys(), "stats": stats.values.duplicate(), "done": achievements.done.duplicate()}

func from_dict(d: Dictionary) -> void:
	heirlooms = {}
	for a in d.get("heirlooms", {}):
		if cfg.areas.has(a):
			heirlooms[a] = int(d.heirlooms[a])
	_begin()
	age = clampi(int(d.get("age", 4)), 4, 99)
	life = maxi(int(d.get("life", 1)), 1)
	for a in cfg.areas:
		areas[a] = clampf(float(d.get("areas", {}).get(a, areas[a])), 0.0, 100.0)
		plan[a] = clampi(int(d.get("plan", {}).get(a, 0)), 0, 5)
	_plan_again()
	for f in d.get("flags", []):
		flags[str(f)] = true
	for m in d.get("album", []):
		if _events.has(m.get("id", "")) and int(m.get("choice", 0)) < _events[m.id].choices.size():
			album.append({"age": int(m.age), "id": m.id, "choice": int(m.choice)})
			used[m.id] = true
	event = str(d.get("event", "")) if _events.has(d.get("event", "")) else ""
	over = bool(d.get("over", false))
	past = d.get("past", [])
	seen = {}
	for s in d.get("seen", []):
		seen[str(s)] = true
	for k in d.get("stats", {}):
		stats.values[k] = float(d.stats[k])
	achievements.from_dict(d.get("done", {}))
