extends Node
## Robustness checks: corrupt saves, interrupted writes, missing data/assets, image cache limits, and opening
## every animal's album/photo screens. Backs up and restores the real user:// save.

var failed := 0
var checks := 0
var _backup := PackedByteArray()
var _had_save := false
var _had_tmp := false
var _backup_tmp := PackedByteArray()
const ASSET_DIR := "res://assets/_robust"


func ok(c: bool, msg: String) -> void:
	checks += 1
	if c:
		print("PASS: ", msg)
	else:
		failed += 1
		print("FAIL: ", msg)


func _write(path: String, content) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	if content is PackedByteArray:
		f.store_buffer(content)
	else:
		f.store_string(content)
	f.close()


func _rm(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _ready() -> void:
	_had_save = FileAccess.file_exists(Save.SAVE_PATH)
	if _had_save:
		_backup = FileAccess.get_file_as_bytes(Save.SAVE_PATH)
	_had_tmp = FileAccess.file_exists(Save.TMP_PATH)
	if _had_tmp:
		_backup_tmp = FileAccess.get_file_as_bytes(Save.TMP_PATH)
	var saved_data: Dictionary = Save.data.duplicate(true)
	_test_load_corrupt()
	_test_wrong_types()
	_test_migrations()
	_test_huge_unknown()
	_test_atomic()
	_test_data_lookups()
	_test_assets()
	_test_cache()
	await _test_animal_screens()
	# restore
	Save._dirty = false
	_rm(Save.SAVE_PATH)
	_rm(Save.TMP_PATH)
	if _had_save:
		_write(Save.SAVE_PATH, _backup)
	if _had_tmp:
		_write(Save.TMP_PATH, _backup_tmp)
	Save.data = saved_data
	print("robust: %d checks, %d failed" % [checks, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _valid(d, label: String) -> void:
	var good: bool = typeof(d) == TYPE_DICTIONARY and d.get("schemaVersion") == GameLogic.SCHEMA_VERSION \
		and typeof(d.get("photographedAnimals")) == TYPE_ARRAY and typeof(d.get("questProgress")) == TYPE_DICTIONARY \
		and typeof(d.get("photographCounts")) == TYPE_DICTIONARY and typeof(d.get("collectedPhotoVariants")) == TYPE_ARRAY \
		and typeof(d.get("discoveredLocations")) == TYPE_ARRAY and not d["discoveredLocations"].is_empty()
	ok(good, "%s -> valid save" % label)


func _load_text(text) -> Dictionary:
	_write(Save.SAVE_PATH, text)
	return Save.load_game()


func _test_load_corrupt() -> void:
	_rm(Save.SAVE_PATH)
	_valid(Save.load_game(), "missing file")
	var good := JSON.stringify(GameLogic.default_save())
	var cases := {
		"empty file": "", "whitespace only": "  \n\t ", "garbage text": "not json at all {{{",
		"truncated JSON": good.substr(0, good.length() / 2), "truncated at 1 char": "{",
		"top-level array": "[1,2,3]", "top-level string": "\"hi\"", "top-level number": "42", "null": "null",
		"true": "true", "empty object": "{}", "binary garbage": PackedByteArray([0, 255, 254, 1, 2, 3, 128, 200]),
		"BOM + json": "﻿" + good, "NUL padded": good.to_utf8_buffer() + PackedByteArray([0, 0, 0]),
		"deeply nested": "[".repeat(300) + "]".repeat(300), "valid json then junk": good + "}}}",
	}
	for k in cases:
		_valid(_load_text(cases[k]), "load " + k)


func _mk(overrides: Dictionary) -> Dictionary:
	var d := GameLogic.default_save()
	for k in overrides:
		d[k] = overrides[k]
	return d


func _test_wrong_types() -> void:
	var def := GameLogic.default_save()
	var junk_values := [null, 5, -3, 1.5e300, "str", true, [], [1, "x", null], {}, {"a": 1}, [[]], ""]
	var count := 0
	for key in def.keys():
		for jv in junk_values:
			var d := def.duplicate(true)
			d[key] = jv
			var res = GameLogic.migrate(d)
			count += 1
			if typeof(res) != TYPE_DICTIONARY or res.get("schemaVersion") != GameLogic.SCHEMA_VERSION:
				ok(false, "migrate wrong type %s=%s" % [key, str(jv)])
		# through the real file path too
		var d2 := def.duplicate(true)
		d2[key] = "wrong"
		_valid(_load_text(JSON.stringify(d2)), "file with %s as string" % key)
	ok(true, "migrate survived %d wrong-type field combos" % count)
	# nested quest junk
	for q in [null, 5, "x", [], {"lostPuppy": null}, {"lostPuppy": 5}, {"lostPuppy": []}, {"lostPuppy": {"started": "yes"}}]:
		_valid(GameLogic.migrate({"questProgress": q}), "questProgress=%s" % str(q))
	_valid(GameLogic.migrate({"photographCounts": [1, 2]}), "photographCounts array")
	_valid(GameLogic.migrate({"photographCounts": {"duck": "many", "deer": -4, "nope": 3, "bird": null}}), "photographCounts junk entries")
	_valid(GameLogic.migrate({"wildCamperUnlocked": true, "selectedDestination": {"x": 1}, "lastPlayArea": [1]}), "unlocked with dict destination/array area")
	_valid(GameLogic.migrate({"discoveredAnimals": [[], {}, null, 5, "duck", "duck"]}), "arrays of junk items")
	var m := GameLogic.migrate({"discoveredAnimals": ["duck", "duck", "ghost-animal"]})
	ok(m["discoveredAnimals"].size() <= 1 and not m["discoveredAnimals"].has("ghost-animal"), "unknown animal ids and dupes dropped")
	for bad in [null, 5, "s", [], true]:
		_valid(GameLogic.migrate(bad), "migrate(non-dict %s)" % str(bad))


func _test_migrations() -> void:
	var def := GameLogic.default_save()
	for v in range(-1, GameLogic.SCHEMA_VERSION + 3):
		var d := def.duplicate(true)
		d["schemaVersion"] = v
		_valid(GameLogic.migrate(d), "schemaVersion %d" % v)
	for v in [null, "15", 15.5, 1e30, [], {}]:
		var d := def.duplicate(true)
		d["schemaVersion"] = v
		_valid(GameLogic.migrate(d), "schemaVersion junk %s" % str(v))
	# very old save: only a few early-version fields, missing everything else
	var old := {"schemaVersion": 1, "selectedRole": "zoologist", "photographedAnimals": ["duck"]}
	var m := GameLogic.migrate(old)
	_valid(m, "v1 minimal save")
	ok(m["selectedRole"] == "zoologist" and m["photographedAnimals"].has("duck"), "v1 save keeps known fields")
	var old2 := {"schemaVersion": 5, "discoveredAnimals": ["duck"], "currentLocation": "Duck Pond", "removedFutureField": 1}
	m = GameLogic.migrate(old2)
	ok(m["currentLocation"] == "Duck Pond", "v5 save keeps location")
	ok(not m.has("removedFutureField"), "migrate drops unknown keys")
	var idem := GameLogic.migrate(m)
	ok(JSON.stringify(idem) == JSON.stringify(m), "migrate is idempotent")
	# round trip through file
	var rt := _load_text(JSON.stringify(m))
	ok(JSON.stringify(rt) == JSON.stringify(m), "file round trip preserves migrated save")


func _test_huge_unknown() -> void:
	var d := GameLogic.default_save()
	d["photographCounts"] = {"duck": 1e300, "deer": 9223372036854775807, "bird": 1e18}
	d["extra_unknown"] = {"deep": [1, 2, {"x": "y"}]}
	d["selectedRole"] = "x".repeat(200000)
	var big: Array = []
	for i in 20000:
		big.append("duck")
	d["discoveredAnimals"] = big
	d["achievements"] = big.duplicate()
	var t0 := Time.get_ticks_msec()
	var m := _load_text(JSON.stringify(d))
	_valid(m, "huge/unknown-key save")
	ok(Time.get_ticks_msec() - t0 < 5000, "huge save loads in under 5s")
	ok(m["discoveredAnimals"].size() <= 1, "huge duplicate arrays collapsed")
	ok(not m.has("extra_unknown"), "unknown keys not carried")
	for v in m["photographCounts"].values():
		ok(typeof(v) == TYPE_INT and v >= 0, "huge count stays a non-negative int (%s)" % str(v))
	var f := {"photographCounts": {"duck": 1e300}}
	var r := GameLogic.migrate(f)
	ok(typeof(r) == TYPE_DICTIONARY, "migrate float 1e300 count survives")
	# apply a save with the huge count then record_photo, bump
	var s := GameLogic.record_photo(r, "duck")
	ok(typeof(s) == TYPE_DICTIONARY, "record_photo after huge count")


func _test_atomic() -> void:
	_rm(Save.SAVE_PATH)
	_rm(Save.TMP_PATH)
	var orig := GameLogic.default_save()
	orig["selectedRole"] = "zoologist"
	Save.data = orig
	Save._dirty = true
	Save.flush()
	ok(FileAccess.file_exists(Save.SAVE_PATH), "flush writes save")
	ok(not FileAccess.file_exists(Save.TMP_PATH), "flush leaves no temp file")
	ok(Save.load_game()["selectedRole"] == "zoologist", "saved role reloads")
	# interrupted write: half-written temp file next to a good save
	_write(Save.TMP_PATH, JSON.stringify(orig).substr(0, 40))
	ok(Save.load_game()["selectedRole"] == "zoologist", "leftover truncated temp does not affect load")
	# next flush overwrites the stale temp
	var upd := orig.duplicate(true)
	upd["selectedRole"] = "ranger"
	Save.data = upd
	Save._dirty = true
	Save.flush()
	ok(Save.load_game()["selectedRole"] == "ranger", "flush succeeds with stale temp present")
	ok(not FileAccess.file_exists(Save.TMP_PATH), "stale temp cleaned after flush")
	# interrupted before rename and save also corrupt: load must still be safe
	_write(Save.SAVE_PATH, "{\"schemaVersion\": 15, \"selec")
	_write(Save.TMP_PATH, JSON.stringify(upd))
	_valid(Save.load_game(), "corrupt save + complete temp file")
	# flush with nothing dirty must not touch files
	_rm(Save.SAVE_PATH)
	Save._dirty = false
	Save.flush()
	ok(not FileAccess.file_exists(Save.SAVE_PATH), "flush when clean writes nothing")
	# reset
	Save.apply(upd)
	Save.reset()
	ok(not FileAccess.file_exists(Save.SAVE_PATH), "reset removes save file")
	ok(Save.data["selectedRole"] == null, "reset gives default data")
	_rm(Save.TMP_PATH)


func _test_data_lookups() -> void:
	for id in ["", "nope", "DUCK", "../x", "duck-1", "x".repeat(10000)]:
		ok(Data.animal(id).is_empty(), "animal('%s') empty" % id.left(12))
		ok(Data.photo_count(id) == 0, "photo_count('%s') is 0" % id.left(12))
		ok(Data.biome(id).is_empty() and not Data.is_biome(id), "biome('%s') empty" % id.left(12))
		ok(Data.destination(id).is_empty(), "destination('%s') empty" % id.left(12))
		ok(Data.park_location(id).is_empty(), "park_location('%s') empty" % id.left(12))
		ok(Data.pick_uncollected_variant(id, []) == 0, "pick variant of '%s' is 0" % id.left(12))
		ok(Data.first_collected_variant(id, ["a-1"]) == 0, "first variant of '%s' is 0" % id.left(12))
		ok(not Data.is_collection_complete(id, []), "'%s' not complete" % id.left(12))
		ok(Data.count_collected(id, []) == 0, "count_collected '%s'" % id.left(12))
		ok(Data.learned_facts(id, ["a-1"]).is_empty(), "learned_facts '%s'" % id.left(12))
		ok(Data.total_fact_count(id) == 0, "total_fact_count '%s'" % id.left(12))
	ok(Data.role_name(null) == "No role selected" and Data.role_name("zzz") == "No role selected", "role_name unknown")
	for key in ["", "duck", "duck-", "duck-0", "duck-999", "duck--1", "duck-abc", "nope-1"]:
		var s: String = Data.fact_for_key("duck", key)
		var b: String = Data.bonus_fact_for_key("duck", key)
		ok(typeof(s) == TYPE_STRING and typeof(b) == TYPE_STRING, "fact_for_key('duck','%s') safe" % key)
	ok(Data.fact_for_key("nope", "nope-1") == "", "fact for missing animal is empty")
	ok(Data.load_photo("nope-1") == null, "load_photo missing animal -> null")
	ok(Data.load_photo("duck-999") == null, "load_photo missing variant -> null")
	ok(Data.load_photo("") == null, "load_photo empty key -> null")
	ok(Data.load_photo("../../project.godot") == null, "load_photo path traversal -> null")
	ok(Data.biome_animal_ids({"locations": []}).is_empty(), "biome_animal_ids with no locations")
	ok(Data.photo_path("x") == "animals/x.jpg", "photo_path format")


func _test_assets() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ASSET_DIR))
	ok(Data.load_asset("_robust/missing.jpg") == null, "missing .dat -> null")
	ok(Data.load_asset("") == null, "empty asset path -> null")
	ok(Data.load_asset("_robust/missing.png") == null, "missing png .dat -> null")
	_write(ASSET_DIR + "/zero.jpg.dat", PackedByteArray())
	ok(Data.load_asset("_robust/zero.jpg") == null, "zero-byte .dat -> null")
	_write(ASSET_DIR + "/zero.png.dat", PackedByteArray())
	ok(Data.load_asset("_robust/zero.png") == null, "zero-byte png .dat -> null")
	var junk := PackedByteArray()
	for i in 500:
		junk.append(i % 251)
	_write(ASSET_DIR + "/junk.jpg.dat", junk)
	ok(Data.load_asset("_robust/junk.jpg") == null, "garbage jpg .dat -> null")
	_write(ASSET_DIR + "/junk.png.dat", junk)
	ok(Data.load_asset("_robust/junk.png") == null, "garbage png .dat -> null")
	_write(ASSET_DIR + "/one.jpg.dat", PackedByteArray([0xFF]))
	ok(Data.load_asset("_robust/one.jpg") == null, "1-byte .dat -> null")
	var real := FileAccess.get_file_as_bytes("res://assets/animals/duck-1.jpg.dat")
	ok(real.size() > 100, "have a real photo to truncate")
	_write(ASSET_DIR + "/trunc.jpg.dat", real.slice(0, real.size() / 3))
	var t = Data.load_asset("_robust/trunc.jpg")
	ok(t == null or t is Texture2D, "truncated jpg .dat -> null or texture, no crash")
	_write(ASSET_DIR + "/head.jpg.dat", real.slice(0, 20))
	ok(Data.load_asset("_robust/head.jpg") == null, "jpg header only -> null")
	_write(ASSET_DIR + "/wrongfmt.png.dat", real)
	ok(Data.load_asset("_robust/wrongfmt.png") == null, "jpg bytes under .png name -> null")
	_write(ASSET_DIR + "/wrongfmt2.jpg.dat", real)
	ok(Data.load_asset("_robust/wrongfmt2.jpg") != null, "good jpg .dat loads (control)")
	# odd max_side values
	for ms in [0, -5, 1, 100000]:
		var tx = Data.load_asset("animals/duck-1.jpg", ms)
		ok(tx == null or tx is Texture2D, "max_side %d safe" % ms)
	var small = Data.load_asset("animals/duck-1.jpg", 32)
	ok(small != null and maxi(small.get_width(), small.get_height()) <= 32, "max_side 32 shrinks image")
	# clean up
	var d := DirAccess.open(ASSET_DIR)
	if d:
		for f in d.get_files():
			d.remove(f)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ASSET_DIR))
	ok(not DirAccess.dir_exists_absolute(ASSET_DIR), "temp asset dir removed")


func _test_cache() -> void:
	var keys: Array = Data.all_photo_keys()
	ok(keys.size() > Data.CACHE_MAX_ENTRIES, "more photos (%d) than cache entries" % keys.size())
	var worst_entries := 0
	var worst_bytes := 0
	var loaded := 0
	for k in keys:
		var tx := Data.load_photo(k)
		if tx != null:
			loaded += 1
		worst_entries = maxi(worst_entries, Data._texture_cache.size())
		worst_bytes = maxi(worst_bytes, Data._cache_total_bytes)
	ok(loaded == keys.size(), "all %d photos load (got %d)" % [keys.size(), loaded])
	ok(worst_entries <= Data.CACHE_MAX_ENTRIES, "cache entries peak %d <= %d" % [worst_entries, Data.CACHE_MAX_ENTRIES])
	ok(worst_bytes <= Data.CACHE_MAX_BYTES, "cache bytes peak %d <= %d" % [worst_bytes, Data.CACHE_MAX_BYTES])
	# accounting consistent
	var sum := 0
	for k in Data._texture_bytes:
		sum += Data._texture_bytes[k]
	ok(sum == Data._cache_total_bytes, "cache byte accounting consistent")
	ok(Data._texture_bytes.size() == Data._texture_cache.size(), "cache maps same size")
	# many sizes of same photo
	for ms in range(50, 700, 7):
		Data.load_photo(keys[0], ms)
	ok(Data._texture_cache.size() <= Data.CACHE_MAX_ENTRIES and Data._cache_total_bytes <= Data.CACHE_MAX_BYTES, "cache within limits after many sizes")
	# hit refreshes recency
	var first: String = keys[1]
	Data.load_photo(first)
	var again := Data.load_photo(first)
	ok(again != null, "cache hit returns texture")


func _test_animal_screens() -> void:
	var host := Control.new()
	host.size = Vector2(1280, 720)
	add_child(host)
	await get_tree().process_frame
	var s := GameLogic.default_save()
	s["selectedRole"] = "zoologist"
	s["wildCamperUnlocked"] = true
	for a in Data.animals:
		var n: int = Data.photo_count(a["id"])
		for i in range(1, n + 1):
			s["collectedPhotoVariants"].append("%s-%d" % [a["id"], i])
		s["photographedAnimals"].append(a["id"])
		s["discoveredAnimals"].append(a["id"])
	Save.data = s
	Save._dirty = false
	var opened := 0
	for a in Data.animals:
		# empty save for half, full for the others
		Overlays.album(host, a)
		await get_tree().process_frame
		opened += 1
		Overlays.habitat_quiz(host, a)
		var n: int = Data.photo_count(a["id"])
		for i in range(1, mini(n, 2) + 1):
			Overlays.photo_reveal(host, a, "%s-%d" % [a["id"], i], ["%s-%d" % [a["id"], i]], i % 2 == 0, Data.bonus_fact_for_key(a["id"], "%s-%d" % [a["id"], i]), i == 1)
		await get_tree().process_frame
		for c in host.get_children():
			c.queue_free()
		await get_tree().process_frame
	ok(opened == Data.animals.size() and opened > 0, "opened album/reveal/quiz for all %d animals" % opened)
	# same again with an empty save (no photos collected)
	Save.data = GameLogic.default_save()
	for a in Data.animals:
		Overlays.album(host, a)
		Overlays.photo_reveal(host, a, "%s-1" % a["id"], [], false, "", false)
	await get_tree().process_frame
	ok(true, "album/reveal with empty save for all animals")
	# unknown animal-ish dictionaries
	Overlays.album(host, {"id": "ghost", "name": "Ghost"})
	await get_tree().process_frame
	ok(true, "album for animal with no art")
	Overlays.journal(host)
	await get_tree().process_frame
	ok(true, "journal opens with full save")
	host.queue_free()
