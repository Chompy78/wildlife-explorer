extends Node
## Diag + CrashNotice checks, using throwaway files so the real flag/logs are untouched.

var failed := 0
var checks := 0


func ok(c: bool, msg: String) -> void:
	checks += 1
	if not c:
		failed += 1
		print("FAIL: ", msg)


func _ready() -> void:
	var d: Node = load("res://autoload/diag.gd").new()
	d.flag_path = "user://test_diag.flag"
	d.crumbs_path = "user://test_diag_crumbs.txt"
	d.logs_dir = "user://test_logs"
	add_child(d)
	d.enabled = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d.logs_dir))
	d.disarm()
	# 1. no flag -> no report
	d.check_previous_run()
	ok(d.previous_crash_report == "", "no flag gives empty report")
	d.arm()
	ok(FileAccess.file_exists(d.flag_path), "arm creates flag")
	# 2. flag + fake log -> report
	var f := FileAccess.open(d.logs_dir + "/godot.log", FileAccess.WRITE)
	f.store_string("line one\nERROR: fake gpu failure\n")
	f = null
	d.crumb("screen TestScreen")
	d.check_previous_run()
	ok(d.previous_crash_report.contains("fake gpu failure"), "report has log tail")
	ok(d.previous_crash_report.contains("TestScreen"), "report has breadcrumbs")
	ok(d.previous_crash_report.contains("Godot:"), "report has version")
	for i in 250:
		d.crumb("c%d" % i)
	ok(FileAccess.get_file_as_string(d.crumbs_path).split("\n", false).size() <= 200, "crumbs capped")
	var n: Control = CrashNotice.make(d.previous_crash_report)
	add_child(n)
	await get_tree().process_frame
	ok(is_instance_valid(n) and n.get_child_count() > 0, "notice instantiates")
	n.queue_free()
	# 3. clean quit removes flag
	d.disarm()
	ok(not FileAccess.file_exists(d.flag_path), "disarm removes flag")
	d.arm()
	d._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ok(not FileAccess.file_exists(d.flag_path), "pause removes flag")
	d._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	ok(FileAccess.file_exists(d.flag_path), "resume re-arms")
	d._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	ok(not FileAccess.file_exists(d.flag_path), "close request removes flag")
	for p in [d.crumbs_path, d.logs_dir + "/godot.log"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(d.logs_dir))
	d.enabled = false
	print("diag: %d checks, %d failed" % [checks, failed])
	get_tree().quit(failed)
