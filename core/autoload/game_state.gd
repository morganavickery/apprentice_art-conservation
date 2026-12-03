extends Node
## Single source of truth for current progress, case state, and player
## decisions (including dialogue choices).
##
## Updated in response to EventBus signals. SaveSystem serializes it;
## nothing else should keep a parallel copy of this state.


## Emitted after each entry is added to [member decision_log]. Telemetry
## writes these, so the log file and the saved state always match.
signal event_recorded(entry: Dictionary)

## The case in progress, or empty between cases.
var current_case_id: StringName = &""

## Every EventBus event, oldest first. Each entry is a Dictionary:
## [code]{ "time": unix seconds, "case_id": ..., "event": ..., "data": {...} }[/code]
## Plain Dictionaries so SaveSystem and Telemetry can write them as-is.
var decision_log: Array[Dictionary] = []


func _ready() -> void:
	EventBus.case_started.connect(_on_case_started)
	EventBus.case_ended.connect(_on_case_ended)
	EventBus.tool_used.connect(_on_tool_used)
	EventBus.condition_identified.connect(_on_condition_identified)
	EventBus.help_requested.connect(_on_help_requested)
	EventBus.dialogue_choice_made.connect(_on_dialogue_choice_made)


## Clears all progress, for a new game or before loading a save.
func reset() -> void:
	current_case_id = &""
	decision_log.clear()


## Everything SaveSystem needs to restore this state, as plain JSON-safe data.
func to_dict() -> Dictionary:
	return {
		"current_case_id": String(current_case_id),
		"decision_log": decision_log.duplicate(true),
	}


## Restores state from to_dict() output. Does not emit event_recorded, so
## loading a save doesn't write old events into this session's log.
func from_dict(data: Dictionary) -> void:
	reset()
	current_case_id = StringName(data.get("current_case_id", ""))
	decision_log.assign(data.get("decision_log", []))


func _record(event: StringName, data: Dictionary = {}) -> void:
	var entry := {
		"time": Time.get_unix_time_from_system(),
		"case_id": current_case_id,
		"event": event,
		"data": data,
	}
	decision_log.append(entry)
	event_recorded.emit(entry)


func _on_case_started(case_id: StringName) -> void:
	current_case_id = case_id
	_record(&"case_started")


func _on_case_ended(case_id: StringName, outcome: StringName) -> void:
	_record(&"case_ended", {"outcome": outcome})
	if case_id == current_case_id:
		current_case_id = &""


func _on_tool_used(tool_id: StringName, target_id: StringName) -> void:
	_record(&"tool_used", {"tool_id": tool_id, "target_id": target_id})


func _on_condition_identified(condition_id: StringName) -> void:
	_record(&"condition_identified", {"condition_id": condition_id})


func _on_help_requested(source_id: StringName, topic_id: StringName) -> void:
	_record(&"help_requested", {"source_id": source_id, "topic_id": topic_id})


func _on_dialogue_choice_made(timeline_id: StringName, choice_id: StringName) -> void:
	_record(&"dialogue_choice_made", {"timeline_id": timeline_id, "choice_id": choice_id})
