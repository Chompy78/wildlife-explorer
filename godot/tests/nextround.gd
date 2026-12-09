extends Node
## Regression test: the "Next" button in the choice games must start another round (it used to do nothing).

func _buttons(n: Node, out: Array) -> Array:
	for c in n.get_children():
		if c is BaseButton and c.is_visible_in_tree():
			out.append(c)
		_buttons(c, out)
	return out


func _ready() -> void:
	var main: Control = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	var s := GameLogic.default_save()
	s["selectedRole"] = "zoologist"
	Save.apply(s)
	main.show_minigames()
	await get_tree().process_frame
	var screen = main.current
	var bad := 0
	for id in ["who", "find", "habitat", "count", "time"]:
		screen._open(id)
		await get_tree().process_frame
		# try every answer button until one reveals a Next button
		var got_next := false
		for b in _buttons(screen, []):
			if not is_instance_valid(b):
				break
			if b.text.begins_with("Home") or b.text.begins_with("All games") or b.text.contains("Off") or b.text.contains(" On") or b.text.contains("Next"):
				continue
			b.pressed.emit()
			await get_tree().process_frame
			for n in _buttons(screen, []):
				if n.text == "Next":
					got_next = true
					break
			if got_next:
				break
		var ok := got_next
		if got_next:
			for n in _buttons(screen, []):
				if n.text == "Next":
					n.pressed.emit()
					break
			await get_tree().process_frame
			var still_next := false
			for n in _buttons(screen, []):
				if n.text == "Next":
					still_next = true
			ok = not still_next
			print("  after Next: ", _buttons(screen, []).map(func(x): return x.text))  # a fresh round has no Next button until it is solved
		print("%s game '%s': Next %s" % ["PASS" if ok else "FAIL", id, "starts a new round" if ok else "did nothing"])
		if not ok:
			bad += 1
	get_tree().quit(bad)
