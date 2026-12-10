class_name CrashNotice
extends Control
## Shown once at startup when the last run did not exit cleanly. Lets a grown-up copy the report to send on.

var report := ""


static func make(text: String) -> CrashNotice:
	var n := CrashNotice.new()
	n.report = text
	return n


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.75)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 24
	panel.offset_right = -24
	panel.offset_top = 48
	panel.offset_bottom = -48
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var title := Label.new()
	title.text = "The app closed unexpectedly last time"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 30)
	box.add_child(title)
	var intro := Label.new()
	intro.text = "Sorry about that! Your game is safe. A grown-up can tap 'Copy report' and send it to whoever looks after the app, so they can fix the problem. You can also just tap 'Continue' to keep playing."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_font_size_override("font_size", 22)
	box.add_child(intro)
	var body := RichTextLabel.new()
	body.text = report
	body.selection_enabled = true
	body.scroll_active = true
	body.fit_content = false
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.custom_minimum_size = Vector2(0, 200)
	box.add_child(body)
	var copy := Button.new()
	copy.text = "Copy report"
	copy.accessibility_name = "Copy report"
	copy.custom_minimum_size = Vector2(0, 76)
	copy.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(report)
		copy.text = "Copied!"
		copy.accessibility_name = "Copied")
	box.add_child(copy)
	var cont := Button.new()
	cont.text = "Continue"
	cont.accessibility_name = "Continue"
	cont.custom_minimum_size = Vector2(0, 76)
	cont.pressed.connect(queue_free)
	box.add_child(cont)
