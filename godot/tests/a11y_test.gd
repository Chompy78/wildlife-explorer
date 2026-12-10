extends Node
## Accessibility checks: shared reduced-motion helper and screen-reader names.

var failed := 0
var checks := 0


func ok(c: bool, msg: String) -> void:
	checks += 1
	if not c:
		failed += 1
		print("FAIL: ", msg)


func _ready() -> void:
	ok(not UI.reduced_motion(), "reduced motion off by default off the web")
	UI.reduced_motion_override = 1
	ok(UI.reduced_motion(), "override turns reduced motion on")
	UI.reduced_motion_override = -1
	ok(UI.spoken("🚐 Enter Wild Camper") == "Enter Wild Camper", "spoken strips emoji")
	ok(UI.spoken("📷\nCamera") == "Camera", "spoken drops emoji line")
	ok(UI.spoken("← Back to biomes") == "Back to biomes", "spoken strips arrow")
	var b := UI.button("🔊 Sound", "secondary")
	ok(b.accessibility_name == "Sound", "button gets spoken name")
	var e := UI.button("❓", "card")
	ok(e.accessibility_name == "", "emoji-only button has empty auto name (caller must set one)")
	UI.set_a11y(e, "Hidden card", "Tap to flip")
	ok(e.accessibility_name == "Hidden card" and e.accessibility_description == "Tap to flip", "set_a11y works")
	var rb := UI.rich_button("🌿 Park", "A calm walk", "card")
	var hit: Button = rb.get_child(rb.get_child_count() - 1)
	ok(hit.accessibility_name == "Park" and hit.accessibility_description == "A calm walk", "rich_button hit target named")
	print("a11y: %d checks, %d failed" % [checks, failed])
	get_tree().quit(1 if failed > 0 else 0)
