extends Node
## Monkey test: random taps on visible, enabled buttons. Seed via env MONKEY_SEED (default 1), taps via MONKEY_TAPS.

var main: Control
var last := ""


func _ready() -> void:
	var seed_v := int(OS.get_environment("MONKEY_SEED")) if OS.get_environment("MONKEY_SEED") != "" else 1
	var taps := int(OS.get_environment("MONKEY_TAPS")) if OS.get_environment("MONKEY_TAPS") != "" else 600
	print("monkey: seed=%d taps=%d" % [seed_v, taps])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	seed(seed_v)
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _frames(2)
	var s := GameLogic.default_save()
	s["selectedRole"] = "zoologist"
	s["wildCamperUnlocked"] = true
	s["camperIntroductionSeen"] = true
	Save.apply(s)
	var biome_ids: Array = []
	for b in Data.biomes:
		biome_ids.append(b["id"])
	var done := 0
	for i in taps:
		if not is_instance_valid(main):
			break
		if rng.randf() < 0.07:
			var r := rng.randi() % 7
			last = "NAV %d" % r
			match r:
				0: main.show_start()
				1: main.show_role_select()
				2: main.show_park()
				3: main.show_forest()
				4: main.show_camper()
				5: main.show_minigames()
				6: main.open_biome(biome_ids[rng.randi() % biome_ids.size()])
			await _frames(2)
			continue
		var btns: Array = []
		_collect(self, btns)
		if btns.is_empty():
			main.show_park()
			await _frames(2)
			continue
		var b: BaseButton = btns[rng.randi() % btns.size()]
		last = "%s <%s> path=%s" % [b.get_class(), b.get("text") if "text" in b else "", b.get_path()]
		print("tap %d: %s" % [i, last])
		if b.toggle_mode:
			b.button_pressed = not b.button_pressed
		b.emit_signal("pressed")
		done += 1
		await _frames(1 + rng.randi() % 2)
	print("monkey: done %d taps seed=%d last=%s" % [done, seed_v, last])
	get_tree().quit(0)


func _collect(n: Node, out: Array) -> void:
	if n is CanvasItem and not (n as CanvasItem).visible:
		return
	if n is BaseButton and (n as BaseButton).is_visible_in_tree() and not (n as BaseButton).disabled:
		var t := str(n.get("text")) if "text" in n else ""
		var tl := t.to_lower()
		if not ("reset" in tl or "quit" in tl or "exit" in tl):
			out.append(n)
	for c in n.get_children():
		_collect(c, out)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame
