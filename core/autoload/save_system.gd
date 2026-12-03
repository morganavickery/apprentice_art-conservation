extends Node
## Serializes GameState and Settings to disk and restores them.
##
## Uses user:// paths, which Godot maps to browser storage on web exports.
##
## Two kinds of file, both JSON:
## - user://settings.json: player preferences. Loaded automatically at
##   startup, so accessibility options apply before any menu appears.
## - user://saves/<slot>.json: game progress (GameState). Loaded only when
##   the player continues a game.
## Each system owns its own to_dict() / from_dict(); this script only
## reads and writes files.

## Bump when the save layout changes in a way old saves can't be read as-is.
const FORMAT_VERSION := 1
const SETTINGS_PATH := "user://settings.json"
const SAVES_DIR := "user://saves"
const DEFAULT_SLOT := "main"


func _ready() -> void:
	load_settings()


## Saves GameState to a slot. Returns OK or the error.
func save_game(slot := DEFAULT_SLOT) -> Error:
	DirAccess.make_dir_recursive_absolute(SAVES_DIR)
	return _write_json(_slot_path(slot), {
		"format_version": FORMAT_VERSION,
		"saved_at": Time.get_unix_time_from_system(),
		"game_state": GameState.to_dict(),
	})


## Replaces GameState with a saved slot. Returns OK, ERR_FILE_NOT_FOUND, or
## ERR_FILE_CORRUPT (in which case GameState is left unchanged).
func load_game(slot := DEFAULT_SLOT) -> Error:
	var path := _slot_path(slot)
	if not FileAccess.file_exists(path):
		return ERR_FILE_NOT_FOUND
	var saved := _read_json(path)
	if saved.is_empty() or not saved.has("game_state"):
		return ERR_FILE_CORRUPT
	GameState.from_dict(saved["game_state"])
	return OK


func has_save(slot := DEFAULT_SLOT) -> bool:
	return FileAccess.file_exists(_slot_path(slot))


func delete_save(slot := DEFAULT_SLOT) -> Error:
	if not has_save(slot):
		return OK
	return DirAccess.remove_absolute(_slot_path(slot))


func save_settings() -> Error:
	return _write_json(SETTINGS_PATH, {
		"format_version": FORMAT_VERSION,
		"settings": Settings.to_dict(),
	})


## Applies saved settings, if any. Missing or unreadable settings leave the
## defaults in place.
func load_settings() -> Error:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return ERR_FILE_NOT_FOUND
	var saved := _read_json(SETTINGS_PATH)
	if saved.is_empty() or not saved.has("settings"):
		return ERR_FILE_CORRUPT
	Settings.from_dict(saved["settings"])
	return OK


func _slot_path(slot: String) -> String:
	return "%s/%s.json" % [SAVES_DIR, slot]


# Writes to a temporary file first, then swaps it in, so a crash or closed
# tab mid-write can't leave a half-written save behind.
func _write_json(path: String, data: Dictionary) -> Error:
	var tmp_path := path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		var err := FileAccess.get_open_error()
		push_warning("SaveSystem: cannot write %s (%s)" % [tmp_path, error_string(err)])
		return err
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return DirAccess.rename_absolute(tmp_path, path)


# Returns the parsed Dictionary, or an empty one if the file can't be read.
func _read_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed
	push_warning("SaveSystem: %s is not valid save data" % path)
	return {}
