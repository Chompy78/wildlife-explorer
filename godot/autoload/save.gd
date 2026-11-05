extends Node
## Holds the player's save and writes it to user:// (browser storage on the web build).
## Writes are debounced and atomic (tmp file then rename); loading never crashes.

signal changed

const SAVE_PATH := "user://wildlife_explorer_save.json"
const TMP_PATH := "user://wildlife_explorer_save.json.tmp"
const WRITE_DELAY := 0.5

var data: Dictionary = {}
var _dirty := false
var _timer: Timer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().set_auto_accept_quit(false)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.wait_time = WRITE_DELAY
	_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	_timer.timeout.connect(flush)
	add_child(_timer)
	data = load_game()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, \
		NOTIFICATION_WM_GO_BACK_REQUEST:
			flush()
		NOTIFICATION_WM_CLOSE_REQUEST:
			flush()
			get_tree().quit()


func load_game() -> Dictionary:
	var parsed = null
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file != null:
			var text := file.get_as_text()
			file.close()
			if not text.strip_edges().is_empty():
				var json := JSON.new()
				if json.parse(text) == OK:
					parsed = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return GameLogic.default_save()
	# migrate() merges onto default_save() and validates each field.
	var migrated = GameLogic.migrate(parsed)
	if typeof(migrated) != TYPE_DICTIONARY:
		return GameLogic.default_save()
	return migrated


func has_save() -> bool:
	return data["selectedRole"] != null or not data["photographedAnimals"].is_empty() \
		or data["questProgress"]["lostPuppy"]["started"] or data["wildCamperUnlocked"]


func apply(new_data: Dictionary) -> void:
	data = new_data
	write()
	changed.emit()


## Schedules a save (debounced). Call flush() to write immediately.
func write() -> void:
	_dirty = true
	if _timer != null and is_inside_tree():
		if _timer.is_stopped():
			_timer.start()
	else:
		flush()


func flush() -> void:
	if not _dirty:
		return
	_dirty = false
	if _timer != null and not _timer.is_stopped():
		_timer.stop()
	var file := FileAccess.open(TMP_PATH, FileAccess.WRITE)
	if file == null:
		file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)  # fallback: direct write
		if file:
			file.store_string(JSON.stringify(data))
			file.close()
		return
	file.store_string(JSON.stringify(data))
	file.close()
	if DirAccess.rename_absolute(TMP_PATH, SAVE_PATH) != OK:
		DirAccess.remove_absolute(SAVE_PATH)
		if DirAccess.rename_absolute(TMP_PATH, SAVE_PATH) != OK:
			var direct := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
			if direct:
				direct.store_string(JSON.stringify(data))
				direct.close()
			DirAccess.remove_absolute(TMP_PATH)


func reset() -> void:
	_dirty = false
	if _timer != null:
		_timer.stop()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	data = GameLogic.default_save()
	changed.emit()
