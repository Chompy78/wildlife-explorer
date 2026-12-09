extends Node
## Self-diagnosis without adb: a "running" flag file that is removed on a clean exit. If it is still there on the
## next start, the last run did not end cleanly, so we build a report (log tail + device facts) for the player.
## Everything is synchronous and tiny; nothing here uses threads.

const MAX_CRUMBS := 200
const TAIL_LINES := 60

var flag_path := "user://diag_running.flag"
var crumbs_path := "user://diag_breadcrumbs.txt"
var logs_dir := "user://logs"
var previous_crash_report := ""
var enabled := true  ## false in headless runs so tests never touch the flag unless they ask to


func _ready() -> void:
	enabled = DisplayServer.get_name() != "headless"
	process_mode = Node.PROCESS_MODE_ALWAYS
	if enabled:
		check_previous_run()
		arm()


func check_previous_run() -> void:
	previous_crash_report = ""
	if FileAccess.file_exists(flag_path):
		previous_crash_report = build_report()


func arm() -> void:
	var f := FileAccess.open(flag_path, FileAccess.WRITE)
	if f:
		f.store_string(str(Time.get_unix_time_from_system()))


func disarm() -> void:
	if FileAccess.file_exists(flag_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(flag_path))


func build_report() -> String:
	var lines: PackedStringArray = []
	lines.append("Wildlife Explorer crash report")
	var v := Engine.get_version_info()
	lines.append("Godot: %s" % v.get("string", "?"))
	lines.append("OS: %s %s" % [OS.get_name(), OS.get_version()])
	lines.append("Model: %s" % OS.get_model_name())
	lines.append("GPU: %s | %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version()])
	var m := OS.get_memory_info()
	lines.append("Memory (MB): physical=%d free=%d available=%d" % [
		int(m.get("physical", 0)) / 1048576, int(m.get("free", 0)) / 1048576, int(m.get("available", 0)) / 1048576])
	lines.append("")
	lines.append("Last screens/actions:")
	lines.append_array(_tail_of(crumbs_path, 15))
	lines.append("")
	lines.append("Log tail:")
	var log_file := _newest_log()
	if log_file == "":
		lines.append("(no log file found)")
	else:
		lines.append("[%s]" % log_file.get_file())
		lines.append_array(_tail_of(log_file, TAIL_LINES))
	return "\n".join(lines)


func _newest_log() -> String:
	var best := ""
	var best_t := -1
	for name in DirAccess.get_files_at(logs_dir):
		var p := logs_dir.path_join(name)
		var t := FileAccess.get_modified_time(p)
		if t >= best_t:
			best_t = t
			best = p
	return best


func _tail_of(path: String, n: int) -> PackedStringArray:
	var out: PackedStringArray = []
	if not FileAccess.file_exists(path):
		return out
	var all := FileAccess.get_file_as_string(path).split("\n")
	var start: int = maxi(0, all.size() - n)
	for i in range(start, all.size()):
		if all[i] != "":
			out.append(all[i])
	return out


func crumb(text: String) -> void:
	var lines := PackedStringArray()
	if FileAccess.file_exists(crumbs_path):
		lines = FileAccess.get_file_as_string(crumbs_path).split("\n", false)
	lines.append("%s %s" % [Time.get_time_string_from_system(), text])
	if lines.size() > MAX_CRUMBS:
		lines = lines.slice(lines.size() - MAX_CRUMBS)
	var f := FileAccess.open(crumbs_path, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(lines) + "\n")


func _notification(what: int) -> void:
	if not enabled:
		return
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST, NOTIFICATION_EXIT_TREE:
			disarm()
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			disarm()  # a backgrounded app can be killed by the OS; that is not a crash
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			arm()
