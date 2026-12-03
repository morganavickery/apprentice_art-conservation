extends Node
## Local session logging for debugging, usability, and accessibility
## troubleshooting. Records structured events drawn from EventBus.
##
## Writes to the player's device only. Never makes network calls; players
## export the log file manually to share it.
##
## One file per session in user://logs/, in JSON Lines format (one JSON
## object per line). The first line describes the session; every line after
## it is a GameState decision_log entry. On web, user:// lives in the
## browser's storage, so export_log() downloads the file instead.

const LOG_DIR := "user://logs"
## Oldest session files beyond this count are deleted at startup.
const MAX_SESSION_FILES := 20

## Path of this session's log file.
var log_path := ""


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(LOG_DIR)
	_prune_old_logs()
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	log_path = "%s/session_%s.jsonl" % [LOG_DIR, stamp]
	_write_line({
		"time": Time.get_unix_time_from_system(),
		"event": "session_started",
		"data": {
			"game": ProjectSettings.get_setting("application/config/name", ""),
			"game_version": ProjectSettings.get_setting("application/config/version", ""),
			"engine_version": Engine.get_version_info().string,
			"platform": OS.get_name(),
			"web": OS.has_feature("web"),
			"renderer": RenderingServer.get_current_rendering_method(),
		},
	})
	GameState.event_recorded.connect(_write_line)


## Lets the player save this session's log somewhere they can share it.
## Web: the browser downloads the file. Desktop: opens the logs folder.
func export_log() -> void:
	if OS.has_feature("web"):
		var bytes := FileAccess.get_file_as_bytes(log_path)
		JavaScriptBridge.download_buffer(bytes, log_path.get_file(), "application/x-ndjson")
	else:
		OS.shell_open(ProjectSettings.globalize_path(LOG_DIR))


# Opens, appends, and closes on every line. Closing is what makes the web
# build copy the file into browser storage, so nothing is lost if the tab
# is closed mid-session.
func _write_line(record: Dictionary) -> void:
	var mode := FileAccess.READ_WRITE if FileAccess.file_exists(log_path) else FileAccess.WRITE
	var file := FileAccess.open(log_path, mode)
	if file == null:
		push_warning("Telemetry: cannot write %s (%s)" % [log_path, error_string(FileAccess.get_open_error())])
		return
	file.seek_end()
	file.store_line(JSON.stringify(record))
	file.close()


func _prune_old_logs() -> void:
	var files := Array(DirAccess.get_files_at(LOG_DIR)).filter(
		func(f: String) -> bool: return f.begins_with("session_") and f.ends_with(".jsonl"))
	files.sort()  # timestamps in the name sort oldest first
	while files.size() >= MAX_SESSION_FILES:
		DirAccess.remove_absolute("%s/%s" % [LOG_DIR, files.pop_front()])
