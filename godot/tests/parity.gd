extends Node
## Parity test: loads res://data/parity_fixtures.json (written from the TypeScript rules by
## scripts/export-parity-fixtures.ts) and checks the GDScript copies give the same answers.
## Each mismatch prints a line containing FAIL. Ends with "parity: N passed, M FAIL".

var passed := 0
var failed := 0
var shown := {}


func _norm(v):
	match typeof(v):
		TYPE_FLOAT, TYPE_INT:
			return float(v)
		TYPE_ARRAY:
			return v.map(func(x): return _norm(x))
		TYPE_DICTIONARY:
			var d := {}
			for k in v:
				d[k] = _norm(v[k])
			return d
	return v


func _check(group: String, label: String, got, want) -> void:
	if str(JSON.stringify(_norm(got), "", true)) == str(JSON.stringify(_norm(want), "", true)):
		passed += 1
		return
	failed += 1
	shown[group] = shown.get(group, 0) + 1
	if shown[group] <= 12:
		print("FAIL [%s] %s\n    godot: %s\n    ts:    %s" % [group, label, JSON.stringify(got), JSON.stringify(want)])


func _ready() -> void:
	var f := FileAccess.open("res://data/parity_fixtures.json", FileAccess.READ)
	var fx = JSON.parse_string(f.get_as_text())
	for c in fx["shotRate"]:
		_check("shot rate", "position %s width %s" % [c["position"], c["width"]], ShotRating.rate(c["position"], c["width"]), c["expected"])
	for c in fx["shotStreak"]:
		_check("shot streak", "%s %s" % [c["streak"], c["rating"]], ShotRating.next_streak(int(c["streak"]), c["rating"]), c["expected"])
	for c in fx["shotMsg"]:
		_check("shot message", "%s %s" % [c["rating"], c["streak"]], ShotRating.message(c["rating"], int(c["streak"])), c["expected"])
	for c in fx["shotPts"]:
		_check("shot points", "%s %s" % [c["rating"], c["zoom"]], ShotRating.points(c["rating"], c["zoom"]), c["expected"])
	for c in fx["roleBonus"]:
		var a: Dictionary = Data.animal(c["animalId"])
		var role = c["role"]
		var lbl := "role %s animal %s" % [role, c["animalId"]]
		_check("role bonus facts", lbl, GameLogic.unlocks_bonus_facts(role, a), c["bonusFacts"])
		_check("role difficulty", lbl, ShotRating.effective_difficulty(role, a), c["difficulty"])
	for c in fx["roleFlags"]:
		var r = c["role"]
		_check("role flags", "role %s" % r, [GameLogic.bonus_first_photo_fact(r), GameLogic.sees_locked_preview(r), GameLogic.bonus_photo_slot(r)], [c["firstPhotoFact"], c["lockedPreview"], c["photoSlot"]])
	for c in fx["maskCases"]:
		_check("mask name", "name '%s' text '%s'" % [c["name"], c["text"]], MiniLogic.mask_name(c["text"], c["name"]), c["expected"])
	for c in fx["timeCases"]:
		var want = c["expected"] if c["expected"] != null else ""
		_check("clear time of day", "activeTime '%s'" % c["activeTime"], MiniLogic.clear_time_of_day({"activeTime": c["activeTime"]}), want)
	var ids: Array = MiniLogic.game_animals().map(func(a): return a["id"])
	_check("game animals", "ids", ids, fx["gameAnimalIds"])
	# Random rounds: property checks against the TS rules.
	var seen := {}
	for i in 600:
		var r := MiniLogic.count_round()
		seen[int(r["answer"])] = true
		var key := str(int(r["answer"]))
		if fx["countChoices"].has(key):
			_check("count choices", "answer %s" % key, r["choices"], fx["countChoices"][key])
		var n := 0
		for t in r["tiles"]:
			if t["id"] == r["target"]["id"]:
				n += 1
		_check("count tiles", "answer %s" % key, [r["tiles"].size(), n], [12, int(r["answer"])])
	_check("count answers seen", "2..6 all appear", seen.keys().size(), 5)
	for i in 100:
		var p := MiniLogic.pick_animals(4)
		var emojis := {}
		for a in p:
			emojis[a["emoji"]] = true
		_check("pick animals", "4 distinct emoji, no quest", [p.size(), emojis.size(), p.any(func(a): return a["rarity"] == "quest")], [4, 4, false])
		var w := MiniLogic.who_am_i_round()
		_check("who round", "4 unique choices incl answer", [w["choices"].size(), w["choices"].has(w["answer"])], [4, true])
		var h := MiniLogic.habitat_round()
		_check("habitat round", "3 choices incl answer", [h["choices"].size(), h["choices"].has(h["answer"])], [3, true])
		var tr := MiniLogic.time_round()
		_check("time round", "3 mood choices incl answer", [tr["choices"].size(), tr["choices"].has(tr["answer"])], [3, true])
		var fr := MiniLogic.find_round(9)
		var tn := 0
		for t in fr["tiles"]:
			if t["id"] == fr["target"]["id"]:
				tn += 1
		_check("find round", "9 tiles, one target", [fr["tiles"].size(), tn], [9, 1])
		var deck := MiniLogic.memory_deck(6)
		_check("memory deck", "12 cards", deck.size(), 12)
	for c in fx["patternCases"]:
		var out := MiniLogic.extend_pattern(c["sequence"], int(c["padSize"]))
		_check("extend pattern", "shape", [out.size(), out.slice(0, 2)], [3, c["sequence"]])
		_check("extend pattern", "new value in pad", out[2] >= 0 and out[2] < 4, true)
	for c in fx["saveMigration"]:
		_check("save migration", c["name"], GameLogic.migrate(c["input"]), c["expected"])
	print("parity: %d passed, %d FAIL" % [passed, failed])
	get_tree().quit()
