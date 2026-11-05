extends Node
## Taps every Tutorial Park pin several times and checks the current location follows.

func _ready() -> void:
	var main: Control = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	var s := GameLogic.default_save()
	s["selectedRole"] = "zoologist"
	Save.apply(s)
	main.show_park()
	for i in 3:
		await get_tree().process_frame
	var park = main.get_child(main.get_child_count() - 1)
	var bad := 0
	for loc in GameLogic.visible_park_locations(Save.data):
		if loc["status"] == "hidden":
			continue
		park._go(loc["name"])
		for i in 3:
			await get_tree().process_frame
		var ok: bool = Save.data["currentLocation"] == loc["name"]
		print("tap %s -> %s %s" % [loc["name"], Save.data["currentLocation"], "OK" if ok else "FAILED"])
		if not ok:
			bad += 1
	get_tree().quit(bad)
