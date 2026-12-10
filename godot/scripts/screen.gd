class_name Screen
extends Control
## Base for every full-screen view: background, a header with title and buttons, a scrolling content area,
## a message box and a thumb-friendly dock of round action buttons along the bottom.

var main: Node
var content: VBoxContainer
var message_label: Label
var dock: HFlowContainer
var _dock_buttons := {}
var _root: VBoxContainer
var _message_card: Control
var _margin: MarginContainer
var _base_top := 28
var _base_bottom := 24


func build(bg_key: String, eyebrow_text: String, title_text: String, header_buttons: Array = []) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(UI.gradient_bg(bg_key))
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)
	_margin = margin
	_root = UI.vbox(16)
	margin.add_child(_root)

	if eyebrow_text != "" or title_text != "":
		var titles := UI.vbox(0)
		if eyebrow_text != "":
			titles.add_child(UI.eyebrow(eyebrow_text))
		titles.add_child(UI.heading(title_text, 54))
		_root.add_child(titles)
	if header_buttons.size() > 0:
		var row := UI.flow(12)
		for b in header_buttons:
			b.custom_minimum_size = Vector2(0, 76)
			b.add_theme_font_size_override("font_size", 26)
			row.add_child(b)
		_root.add_child(row)

	var sc := UI.scroll()
	_root.add_child(sc)
	content = UI.vbox(18)
	sc.add_child(content)

	_message_card = UI.card(Color(1, 1, 1, 0.88), 24, 20)
	message_label = UI.label("", 26)
	_message_card.add_child(message_label)
	_message_card.visible = false
	_root.add_child(_message_card)

	dock = UI.flow(12)
	dock.alignment = FlowContainer.ALIGNMENT_CENTER
	dock.visible = false
	_root.add_child(dock)
	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)


## Pads the header and dock away from the status bar / camera cutout and the gesture bar (phones only).
func _apply_safe_area() -> void:
	if not is_instance_valid(self) or not is_instance_valid(_margin) or not is_inside_tree():
		return
	var top := 0.0
	var bottom := 0.0
	var win_size := Vector2(get_window().size)
	var safe := Rect2(DisplayServer.get_display_safe_area())
	if win_size.x > 0.0 and win_size.y > 0.0 and safe.size.x > 0.0 and safe.size.y > 0.0:
		var vis := get_viewport().get_visible_rect().size
		var sy := vis.y / win_size.y
		top = maxf(0.0, safe.position.y) * sy
		bottom = maxf(0.0, win_size.y - (safe.position.y + safe.size.y)) * sy
		# a bogus reading must never eat the screen: real cutouts and gesture bars are well under 12%
		top = minf(top, vis.y * 0.12)
		bottom = minf(bottom, vis.y * 0.12)
		if top < 1.0:
			top = 0.0
		if bottom < 1.0:
			bottom = 0.0
	_margin.add_theme_constant_override("margin_top", _base_top + int(ceil(top)))
	_margin.add_theme_constant_override("margin_bottom", _base_bottom + int(ceil(bottom)))


func set_message(text: String) -> void:
	message_label.text = text
	_message_card.visible = text != ""


## Adds a big round-ish dock button with an icon over a label. Returns the Button.
func add_dock_button(key: String, icon: String, caption: String, on_press: Callable) -> Button:
	var b := UI.button("%s\n%s" % [icon, caption], "primary", on_press)
	# Wraps onto extra rows (HFlowContainer) so up to 8 buttons never overflow the 720px width.
	b.custom_minimum_size = Vector2(150, 96)
	b.add_theme_font_size_override("font_size", 24)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	dock.add_child(b)
	dock.visible = true
	_dock_buttons[key] = [b, icon, caption]
	return b


func set_dock_badge(key: String, count: int) -> void:
	if not _dock_buttons.has(key):
		return
	var info: Array = _dock_buttons[key]
	info[0].text = "%s%s\n%s" % [info[1], " %d" % count if count > 0 else "", info[2]]
	info[0].accessibility_name = "%s, %d new" % [UI.spoken(info[2]), count] if count > 0 else UI.spoken(info[2])


func remove_dock_button(key: String) -> void:
	if _dock_buttons.has(key):
		_dock_buttons[key][0].queue_free()
		_dock_buttons.erase(key)


## The shared photo flow for every play screen: record the photo with `photograph_fn(save, animal_id)`,
## then show the reveal (with role bonus facts) and the "where does it belong" quiz for non-native animals.
func handle_photo(animal_id: String, great: bool, photograph_fn: Callable) -> void:
	var animal := Data.animal(animal_id)
	if animal.is_empty():
		return
	var before: Dictionary = Save.data
	var is_new_report: bool = animal.has("nonNative") and not before["reportedInvasiveSpecies"].has(animal_id)
	var prev: Array = before["collectedPhotoVariants"]
	var updated: Dictionary = photograph_fn.call(before, animal_id)
	Save.apply(updated)
	set_message(("Great shot! %s added to your Wildlife Journal." if great else "Great photo! %s added to your Wildlife Journal.") % animal["name"])
	var new_key := ""
	for key in updated["collectedPhotoVariants"]:
		if not prev.has(key):
			new_key = key
	if new_key != "":
		var bonus := ""
		var role = before["selectedRole"]
		if GameLogic.unlocks_bonus_facts(role, animal):
			bonus = Data.bonus_fact_for_key(animal_id, new_key)
		elif GameLogic.bonus_first_photo_fact(role) and Data.count_collected(animal_id, prev) == 0:
			bonus = animal["funFact"]
		Overlays.photo_reveal(self, animal, new_key, updated["collectedPhotoVariants"], great, bonus, Data.count_collected(animal_id, prev) == 0)
	elif Data.photo_count(animal_id) == 0:
		set_message("%s %s" % [message_label.text, animal["funFact"]])
	if is_new_report:
		Overlays.habitat_quiz(self, animal)
